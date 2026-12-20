"""Sprite scripts, sprite frames and BG frame blocks of the set-up object engine (object_1).

Readers (bank C2, docs/formats/setup-sprites.md):
    SetupObj_SetAnimation  C2:1394   animScript = n, frame bank = $CA
    SetupObj_StepAnimScript C2:13EB  script address = DB:F9A8[n] (bank C1); odd byte = command
                                     (ObjAnim_CommandHandlers C2:142E), even = frame entry
    SetupObj_BuildFrame    C2:1C37   frame at framePtr (bank from the script, default CA)
    SetupObj_BuildPieceList C2:1E80  4-byte pieces
    SetupObj_LoadFrameBoxes C2:1E06  three boxes after the pieces
    SetupObj_DrawBgFrameBlocks C2:1CA4, SetupObj_DrawBgBlock C2:1CCF   BG frames and their blocks
    SetupObj_LoadCellTable C2:0E6A   77-byte cell tables in bank C1 (setupCellTableSource)

This module holds the statements of the text form and the packed-block coder.
"""

from .listing import Expr, Format, ListingError, byte_val, num, word_bytes

# command byte -> (mnemonic, operand kinds); kinds: b byte, s signed byte, w word,
# J jump target (label relative to the script start)
COMMANDS = {
    0x01: ("toggle_hflip", ""),
    0x03: ("toggle_vflip", ""),
    0x05: ("clear_hflip", ""),
    0x07: ("set_hflip", ""),
    0x09: ("clear_vflip", ""),
    0x0B: ("set_vflip", ""),
    0x0D: ("move", "ss"),
    0x0F: ("nop", ""),
    0x11: ("jump", "J"),
    0x13: ("param", "ww"),
    0x15: ("start", "w"),
    0x17: ("sound", "w"),
    0x19: ("bank", "b"),
    0x1B: ("restart", ""),
    0x1D: ("link_byte", "b"),
    0x1F: ("link_place", "ss"),
    0x21: ("link_step", "bb"),
    0x23: ("link_speed", "bbb"),
    0x25: ("child", "wss"),
    0x27: ("clear_bg", ""),
    0x29: ("flicker", ""),
    0x2B: ("no_flicker", ""),
    0x2D: ("anim_cmd", "w"),
    0x2F: ("screen_y", "w"),
    0x31: ("piece_offset", "w"),
    0x33: ("child_flags", "wwss"),
}
BY_NAME = {v[0]: (k, v[1]) for k, v in COMMANDS.items()}
KIND_SIZE = {"b": 1, "s": 1, "w": 2, "J": 2}
END_COMMANDS = (0x11, 0x15, 0x1B)      # jump, start, restart: no fall-through


def cmd_size(code):
    return 1 + sum(KIND_SIZE[k] for k in COMMANDS[code][1])


# ---------------------------------------------------------------------------------------
# packed BG blocks (SetupObj_DrawBgBlock): first byte 0 = raw cells follow; otherwise a
# stream of mask bytes, MSB first: bit set = a literal byte follows, clear = repeat the byte
# output two positions earlier (both history bytes start at 0).  Exactly N bytes come out
# (N = width * height * cell size); the stream stops in the middle of a mask when N is reached.
# ---------------------------------------------------------------------------------------

def unpack_block(data, pos, n):
    """-> (decoded bytes, stream length incl. the first byte, the mask bytes)."""
    start = pos
    if data[pos] == 0:
        return bytes(data[pos + 1:pos + 1 + n]), 1 + n, None
    pos += 1
    out = bytearray()
    h1 = h2 = 0
    masks = []
    while len(out) < n:
        m = data[pos]
        masks.append(m)
        pos += 1
        for _ in range(8):
            if m & 0x80:
                v = data[pos]
                pos += 1
            else:
                v = h2
            m = (m << 1) & 0xFF
            h2, h1 = h1, v
            out.append(v)
            if len(out) == n:
                break
    return bytes(out), pos - start, masks


def pack_block(flag, cells):
    """Canonical encoder: literal exactly where the byte differs from the one two back;
    unused bits of the last mask are 0."""
    if flag == 0:
        return b"\x00" + bytes(cells)
    out = bytearray([flag])
    h1 = h2 = 0
    i = 0
    while i < len(cells):
        mpos = len(out)
        out.append(0)
        m = 0
        for bit in range(8):
            if i >= len(cells):
                break
            v = cells[i]
            if v != h2:
                m |= 0x80 >> bit
                out.append(v)
            h2, h1 = h1, v
            i += 1
        out[mpos] = m
    return bytes(out)


class SpriteFormat(Format):
    STATEMENTS = set(BY_NAME) | {"show", ".script", "frame", "piece", "bgframe", "block", "boxes",
                                 "bgdata", "data"}

    # -- grouping: counts of frames / BG frames, script bases, block contents ---------------
    def group(self, items):
        base = None
        out = []
        i = 0
        while i < len(items):
            it = items[i]
            if it.op == ".org":
                base = None
            if it.op == ".script":
                if len(it.args) != 1:
                    raise ListingError("%s: .script NAME" % it.where)
                base = it.args[0]
                it.op = "@label"
                it.args = [base]
            elif it.op in BY_NAME or it.op == "show":
                it.ctx["base"] = base
            elif it.op in ("frame", "bgframe"):
                want = "piece" if it.op == "frame" else "block"
                j = i + 1
                while j < len(items) and items[j].op == want:
                    j += 1
                it.aux = j - i - 1
                if it.aux > 255:
                    raise ListingError("%s: more than 255 %ss" % (it.where, want))
            elif it.op in ("piece", "block"):
                prev = items[i - 1] if i else None
                if prev is None or prev.op not in (it.op, "frame" if it.op == "piece" else "bgframe"):
                    raise ListingError("%s: %s outside a frame" % (it.where, it.op))
            elif it.op == "bgdata":
                if len(it.args) != 4:
                    raise ListingError("%s: bgdata MODE, width, height, cell" % it.where)
                mode = it.args[0]
                flag = 0 if mode == "raw" else num(mode, it.where, 1, 255)
                w = num(it.args[1], it.where, 0, 255)
                h = num(it.args[2], it.where, 0, 255)
                cell = num(it.args[3], it.where, 1, 2)
                cells = bytearray()
                j = i + 1
                while j < len(items) and items[j].op == "data":
                    for a in items[j].args:
                        for tok in a.split():
                            cells.append(byte_val(num(tok, items[j].where), items[j].where, False))
                    j += 1
                if len(cells) != w * h * cell:
                    raise ListingError("%s: block holds %d bytes, width * height * cell = %d"
                                       % (it.where, len(cells), w * h * cell))
                it.aux = pack_block(flag, cells)
            elif it.op == "data":
                prev = items[i - 1] if i else None
                if prev is None or prev.op not in ("data", "bgdata"):
                    raise ListingError("%s: data outside a bgdata block" % it.where)
            out.append(it)
            i += 1
        items[:] = out

    def size(self, it):
        op = it.op
        if op in BY_NAME:
            return cmd_size(BY_NAME[op][0])
        if op == "show":
            return 3
        if op == "frame":
            return 2
        if op == "piece":
            return 4
        if op == "bgframe":
            return 6
        if op == "block":
            return 6
        if op == "boxes":
            if len(it.args) != 3:
                raise ListingError("%s: boxes HURT, WEAPON, GUARD" % it.where)
            return sum(2 if a.strip() in ("0", "$0000") else 4 for a in it.args)
        if op == "bgdata":
            return len(it.aux)
        if op == "data":
            return 0
        raise ListingError("%s: no size for %s" % (it.where, op))

    def encode(self, it, labels):
        op, a, w = it.op, it.args, it.where
        if op in BY_NAME:
            code, kinds = BY_NAME[op]
            if len(a) != len(kinds):
                raise ListingError("%s: %s takes %d operand(s)" % (w, op, len(kinds)))
            out = bytearray([code])
            for k, tok in zip(kinds, a):
                if k == "b":
                    out.append(byte_val(num(tok, w), w))
                elif k == "s":
                    out.append(byte_val(num(tok, w, -128, 127), w))
                elif k == "w":
                    out += word_bytes(Expr(tok, w).word(labels), w)
                else:   # jump: offset from the script start
                    e = Expr(tok, w)
                    if e.label is None:
                        v = e.value
                    else:
                        if it.ctx.get("base") is None:
                            raise ListingError("%s: jump to a label outside a .script" % w)
                        v = e.resolve(labels) - labels[it.ctx["base"]]
                    out += word_bytes(v, w)
            return bytes(out)
        if op == "show":
            if len(a) != 2:
                raise ListingError("%s: show FRAME, DELAY" % w)
            v = Expr(a[0], w).resolve(labels) & 0xFFFF
            if v & 1:
                raise ListingError("%s: frame address $%04X is odd (an odd byte is a command)" % (w, v))
            return word_bytes(v, w) + bytes([byte_val(num(a[1], w, 0, 255), w)])
        if op == "frame":
            if len(a) != 1:
                raise ListingError("%s: frame FLAGS" % w)
            f = byte_val(num(a[0], w, 0, 255), w)
            if f & 0x80:
                raise ListingError("%s: frame flags with bit 7 make a BG frame (use bgframe)" % w)
            return bytes([it.aux, f])
        if op == "piece":
            if len(a) != 3:
                raise ListingError("%s: piece X, Y, ATTR" % w)
            return bytes([byte_val(num(a[0], w, -128, 255), w), byte_val(num(a[1], w, -128, 255), w)]) + \
                word_bytes(num(a[2], w, 0, 0xFFFF), w)
        if op == "bgframe":
            if len(a) != 3:
                raise ListingError("%s: bgframe FLAGS, X, Y" % w)
            f = byte_val(num(a[0], w, 0, 255), w)
            if not f & 0x80:
                raise ListingError("%s: bgframe flags need bit 7" % w)
            return bytes([it.aux, f]) + word_bytes(num(a[1], w), w) + word_bytes(num(a[2], w), w)
        if op == "block":
            if len(a) != 5:
                raise ListingError("%s: block COL, ROW, WIDTH, HEIGHT, DATA" % w)
            vals = [byte_val(num(t, w, 0, 255), w) for t in a[:4]]
            return bytes(vals) + word_bytes(Expr(a[4], w).resolve(labels) & 0xFFFF, w)
        if op == "boxes":
            out = bytearray()
            for tok in a:
                tok = tok.strip()
                if tok in ("0", "$0000"):
                    out += b"\x00\x00"
                    continue
                if "@" not in tok:
                    raise ListingError("%s: box %r: SIZE@OFFSET or 0" % (w, tok))
                s, o = tok.split("@", 1)
                sv = num(s, w, 1, 0xFFFF)
                out += word_bytes(sv, w) + word_bytes(num(o, w, 0, 0xFFFF), w)
            return bytes(out)
        if op == "bgdata":
            return it.aux
        raise ListingError("%s: cannot encode %s" % (w, op))
