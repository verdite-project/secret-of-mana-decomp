"""Set-up object data: ROM <-> listing text (extract side, ranges, files).

Sections (see docs/formats/setup-sprites.md and docs/formats/action-scripts.md):

    C1:4D80-61BA  BG frame blocks (raw or packed cell data, SetupObj_DrawBgBlock)
    C1:651A-664E  four 77-byte cell tables (SetupObj_LoadCellTable)
    C1:664E-8000  sprite scripts (SetupObj_StepAnimScript), unreferenced frame lists at the end
    DB:F9A8-FCA0  sprite script table (380 addresses in bank C1)
    DB:FCA0-FF8A  sprite frames of bank DB
    CA:BE58-FF70  sprite frames of bank CA (the default frame bank)
    C7:C4F5-FA22  sprite frames of bank C7

Every byte of a section is written out: what a reader reaches is decoded; bytes nobody
reaches are decoded in the form of their area when they parse cleanly, else kept as .byte.
"""

import bisect
import collections

from .listing import Assembler, ListingError, fa, hx, raw_lines
from .sprite import COMMANDS, END_COMMANDS, KIND_SIZE, SpriteFormat, cmd_size, pack_block, unpack_block

SCRIPT_TABLE = 0xDBF9A8
SCRIPT_COUNT = 380
SCRIPT_BANK = 0xC1
DEFAULT_FRAME_BANK = 0xCA
CELL_TABLES = (0xC1651A, 0xC1664E)
CELL_TABLE_SIZE = 77

# (start, end, bin name, label, note, kind)
RANGES = [
    (0xC14D80, 0xC161BA, "bg_blocks", "SetupBg_Blocks",
     "BG frame blocks: raw or packed cells (SetupObj_DrawBgBlock C2:1CCF)", "bg"),
    (0xC1651A, 0xC1664E, "cell_tables", "Setup_CellTables",
     "4 x 77-byte cell tables (SetupObj_LoadCellTable C2:0E6A, setupCellTableSource)", "cells"),
    (0xC1664E, 0xC18000, "sprite_scripts", "SetupAnim_Scripts",
     "sprite scripts (SetupObj_StepAnimScript C2:13EB), unreferenced frame lists at the end", "scripts"),
    (0xDBF9A8, 0xDBFCA0, "script_table", "SetupAnim_ScriptTable",
     "380 sprite script addresses in bank C1 (SetupObj_StepAnimScript)", "table"),
    (0xDBFCA0, 0xDBFF8A, "frames_db", "SetupFrames_DB",
     "sprite frames of bank DB (SetupObj_BuildFrame C2:1C37)", "frames"),
    (0xCAB57C, 0xCABE00, "frames_ca_old", "SetupFrames_CA_Unused",
     "sprite frames no script refers to (the start repeats CA:BE58); decoded where they parse", "frames"),
    (0xCABE58, 0xCAFF70, "frames_ca", "SetupFrames_CA",
     "sprite frames of bank CA, the default frame bank (SetupObj_BuildFrame C2:1C37)", "frames"),
    (0xC7C4F5, 0xC7FA22, "frames_c7", "SetupFrames_C7",
     "sprite frames of bank C7 (SetupObj_BuildFrame C2:1C37); 11 bytes of $FF first", "frames"),
]

FILES = [
    ("scripts.txt", [0xDBF9A8, 0xC1664E]),
    ("frames_ca.txt", [0xCABE58, 0xCAB57C]),
    ("frames_c7.txt", [0xC7C4F5]),
    ("frames_db.txt", [0xDBFCA0]),
    ("bg_blocks.txt", [0xC14D80]),
    ("cell_tables.txt", [0xC1651A]),
]


def off(a):
    return ((a >> 16) & 0x3F) << 16 | (a & 0xFFFF)


def make_assembler():
    return Assembler([SpriteFormat()])


class Rom:
    def __init__(self, rom):
        self.rom = rom

    def b(self, a):
        return self.rom[off(a)]

    def w(self, a):
        o = off(a)
        return self.rom[o] | self.rom[o + 1] << 8

    def bytes(self, a, n):
        o = off(a)
        return self.rom[o:o + n]


def section_of(a, kind=None):
    for r in RANGES:
        if r[0] <= a < r[1] and (kind is None or r[5] == kind):
            return r
    return None


def s8(v):
    return v - 256 if v >= 128 else v


# =======================================================================================
# analysis
# =======================================================================================

class Model:
    def __init__(self, rom):
        self.r = Rom(rom)
        self.table = [self.r.w(SCRIPT_TABLE + 2 * i) for i in range(SCRIPT_COUNT)]
        self.instrs = {}                       # address -> (code or 'show', bases set)
        self.frame_refs = collections.defaultdict(set)   # frame address -> script instr addrs
        self.foreign = []                      # (instr addr, frame address) outside a frame section
        self.frames = {}                       # address -> ('sprite'|'bg', size w/o boxes)
        self.blocks = {}                       # C1 address -> set of (w, h)
        self.issues = []
        self.held = []                         # delay-0 entries the script goes on after
        self._walk_scripts()
        self._parse_frames()

    # -- scripts ------------------------------------------------------------------------
    def _walk_scripts(self):
        # A frame entry with delay 0 holds its frame: SetupObj_UpdateAnimation steps no further
        # while animDelay is 0, but the script goes on with the next entry once something sets
        # animDelay again (an action script `poke` of the object's +$9E, ActionOp at C2:3931).
        # So the walk goes on after a delay-0 entry while the next byte is still inside the
        # script, i.e. before the next script start of the table; a delay-0 entry right before
        # another script (or after the last one) ends the script.
        r = self.r
        starts = sorted((SCRIPT_BANK << 16) | t for t in set(self.table) if t)
        for t in sorted(set(self.table)):
            if not t:
                continue
            base = (SCRIPT_BANK << 16) | t
            todo = [(0, DEFAULT_FRAME_BANK)]
            seen = set()
            while todo:
                pos, bank = todo.pop()
                while (pos, bank) not in seen:
                    seen.add((pos, bank))
                    a = base + pos
                    if a >= 0xC18000:
                        self.issues.append("script C1:%04X runs off the bank" % t)
                        break
                    c = r.b(a)
                    if c & 1:
                        if c not in COMMANDS:
                            self.issues.append("bad command $%02X at %s" % (c, fa(a)))
                            break
                        self.instrs.setdefault(a, [c, set()])[1].add(base)
                        if c == 0x19:
                            bank = r.b(a + 1)
                        if c == 0x11:
                            todo.append((r.w(a + 1), bank))
                            break
                        if c in END_COMMANDS:
                            break
                        pos += cmd_size(c)
                    else:
                        self.instrs.setdefault(a, ["show", set()])[1].add(base)
                        fp = (bank << 16) | r.w(a)
                        if section_of(fp, "frames"):
                            self.frame_refs[fp].add(a)
                        else:
                            self.foreign.append((a, fp))
                        pos += 3
                        if r.b(a + 2) == 0:
                            nxt = a + 3
                            k = bisect.bisect_right(starts, a)
                            if k >= len(starts) or nxt >= starts[k]:
                                break
                            self.held.append(a)

    # -- frames -------------------------------------------------------------------------
    def frame_size(self, a):
        r = self.r
        c, f = r.b(a), r.b(a + 1)
        if f & 0x80:
            return "bg", 6 + 6 * c
        return "sprite", 2 + 4 * c

    def _parse_frames(self):
        for fp in sorted(self.frame_refs):
            kind, n = self.frame_size(fp)
            self.frames[fp] = (kind, n)
            if kind == "bg":
                for k in range(self.r.b(fp)):
                    e = fp + 6 + 6 * k
                    p = (SCRIPT_BANK << 16) | self.r.w(e + 4)
                    self.blocks.setdefault(p, set()).add((self.r.b(e + 2), self.r.b(e + 3)))


# =======================================================================================
# text output
# =======================================================================================

def parse_boxes(r, a, end):
    """Box triple at a if it fits exactly before end, else None."""
    p = a
    toks = []
    for _ in range(3):
        if p + 2 > end:
            return None
        s = r.w(p)
        p += 2
        if s == 0:
            toks.append("0")
            continue
        if p + 2 > end:
            return None
        toks.append("%s@%s" % (hx(s, 4), hx(r.w(p), 4)))
        p += 2
    return toks if p == end else None


class Writer:
    def __init__(self, model):
        self.m = model
        self.r = model.r
        self.names = {}          # address -> label
        self.report = collections.Counter()
        self.notes = []
        self.ptrfields = []      # (address of a pointer word written as a label, bank)
        self._make_names()

    def _make_names(self):
        m = self.m
        for i, t in enumerate(m.table):
            if t:
                a = (SCRIPT_BANK << 16) | t
                self.names.setdefault(a, "anim_%03d" % i)
        for fp in m.frames:
            self.names[fp] = "frame_%06X" % fp
        for p in m.blocks:
            if section_of(p, "bg"):
                self.names[p] = "bg_%04X" % (p & 0xFFFF)
        # jump targets inside scripts
        for a, (c, bases) in m.instrs.items():
            if c == 0x11:
                for b in bases:
                    t = b + self.r.w(a + 1)
                    if t not in self.names:
                        self.names[t] = "%s.at_%04X" % (self.names.get(b, "s_%04X" % (b & 0xFFFF)), t & 0xFFFF)

    def label_or_num(self, a, digits=4):
        n = self.names.get(a)
        return n if n else hx(a & 0xFFFF, digits)

    # -- one script instruction ---------------------------------------------------------
    def instr_text(self, a, base, known):
        """(text, size) for the instruction at a; base = the .script label address in force."""
        r = self.r
        c = r.b(a)
        if not c & 1:
            fp = r.w(a)
            bank = None
            if known:
                # the bank the walk used: any frame ref from this instruction
                for fpa, srcs in self.m.frame_refs.items():
                    if a in srcs and (fpa & 0xFFFF) == fp:
                        bank = fpa >> 16
                        break
            tgt = self.names.get((bank << 16) | fp) if bank is not None else None
            if tgt:
                self.ptrfields.append((a, bank))
            return "    show %s, %d" % (tgt or hx(fp, 4), r.b(a + 2)), 3
        name, kinds = COMMANDS[c]
        ops = []
        p = a + 1
        for k in kinds:
            if k in "bs":
                v = r.b(p)
                ops.append(str(s8(v)) if k == "s" else hx(v))
                p += 1
            elif k == "w":
                ops.append(hx(r.w(p), 4))
                p += 2
            else:
                v = r.w(p)
                info = self.m.instrs.get(a)
                tok = hx(v, 4)
                if info and base is not None and base in info[1] and (base + v) in self.names:
                    tok = self.names[base + v]
                elif info:
                    self.report["jumps kept as numbers"] += 1
                ops.append(tok)
                p += 2
        return "    %s%s" % (name, (" " + ", ".join(ops)) if ops else ""), cmd_size(c)

    def heuristic_script(self, a, end):
        """Instructions decoded greedily from a: (addresses, where decoding stopped)."""
        r = self.r
        out = []
        p = a
        while p < end:
            c = r.b(p)
            if c & 1:
                if c not in COMMANDS:
                    break
                n = cmd_size(c)
            else:
                n = 3
            if p + n > end:
                break
            out.append(p)
            p += n
        return out, p

    # -- sections -----------------------------------------------------------------------
    def section_scripts(self, s, e):
        lines = []
        starts = sorted(a for a in self.m.instrs if s <= a < e)
        script_labels = {a for a in self.names if s <= a < e and a in self.m.instrs
                         and (a & 0xFFFF) in self.m.table}
        p = s
        base = None
        idx = 0
        while p < e:
            nxt = starts[idx] if idx < len(starts) else e
            if nxt < p:
                idx += 1
                continue
            if p < nxt:
                # unreached bytes
                h, stop = self.heuristic_script(p, nxt)
                if h:
                    lines.append("    ; not reached from the script table (decoded as script)")
                    for q in h:
                        if q in self.names:
                            lines.append("%s:" % self.names[q])
                        lines.append(self.instr_text(q, None, False)[0])
                    self.report["unreached script bytes, decoded"] += stop - p
                if stop < nxt:
                    lines.append("    ; not reached from the script table")
                    lines += raw_lines(self.r.bytes(stop, nxt - stop))
                    self.report["unreached script bytes, raw"] += nxt - stop
                p = nxt
                continue
            if p in script_labels:
                lines.append("")
                lines.append(".script %s" % self.names[p])
                base = p
            elif p in self.names:
                lines.append("%s:" % self.names[p])
            t, n = self.instr_text(p, base, True)
            lines.append(t)
            p += n
            idx += 1
        return lines

    def section_table(self, s, e):
        lines = []
        for i in range((e - s) // 2):
            t = self.r.w(s + 2 * i)
            a = (SCRIPT_BANK << 16) | t
            if t and a in self.names:
                self.ptrfields.append((s + 2 * i, SCRIPT_BANK))
            lines.append("    .word %-14s ; %d" % (self.names.get(a, hx(t, 4)) if t else "0", i))
        return lines

    def frame_lines(self, a):
        r = self.r
        c, f = r.b(a), r.b(a + 1)
        lines = []
        if f & 0x80:
            lines.append("    bgframe %s, %s, %s" % (hx(f), hx(r.w(a + 2), 4), hx(r.w(a + 4), 4)))
            for k in range(c):
                q = a + 6 + 6 * k
                p = (SCRIPT_BANK << 16) | r.w(q + 4)
                if p in self.names:
                    self.ptrfields.append((q + 4, SCRIPT_BANK))
                lines.append("    block %d, %d, %d, %d, %s" % (r.b(q), r.b(q + 1), r.b(q + 2), r.b(q + 3),
                                                            self.label_or_num(p)))
            return lines, 6 + 6 * c
        lines.append("    frame %s" % hx(f))
        for k in range(c):
            q = a + 2 + 4 * k
            lines.append("    piece %d, %d, %s" % (s8(r.b(q)), s8(r.b(q + 1)), hx(r.w(q + 2), 4)))
        return lines, 2 + 4 * c

    def heuristic_frames(self, a, end):
        """Frames (with optional boxes) filling a..end exactly, or None."""
        r = self.r
        out = []
        p = a
        while p < end:
            c, f = r.b(p), r.b(p + 1) if p + 1 < end else 0
            if p + 2 > end or c == 0 or c > 64 or (f & 0x7F):
                return None
            n = (6 + 6 * c) if f & 0x80 else (2 + 4 * c)
            if f & 0x80 or p + n > end:
                return None
            out.append(("frame", p))
            p += n
            # optional boxes: the longest box triple that leaves a parseable rest
            for bl in (12, 10, 8, 6):
                if p + bl <= end and parse_boxes(r, p, p + bl):
                    rest = self.heuristic_frames(p + bl, end) if p + bl < end else []
                    if rest is not None:
                        out.append(("boxes", p, p + bl))
                        return out + rest
            # no boxes
        return out

    def template_frames(self, s, e):
        """Frame starts for a section no script refers to: where its bytes repeat a stretch of
        the CA frames (CA:BE58-FF6F), the frames of that stretch are taken over."""
        import difflib
        ts, te = 0xCABE58, 0xCAFF70
        a = self.r.bytes(s, e - s)
        b = self.r.bytes(ts, te - ts)
        sm = difflib.SequenceMatcher(None, a, b, autojunk=False)
        out = []
        for blk in sm.get_matching_blocks():
            if blk.size < 16:
                continue
            for fp, (kind, n) in self.m.frames.items():
                if not ts + blk.b <= fp < ts + blk.b + blk.size:
                    continue
                g = s + blk.a + (fp - ts - blk.b)
                if g + n <= s + blk.a + blk.size:
                    out.append(g)
        return sorted(out)

    def section_frames(self, s, e):
        r = self.r
        lines = []
        frames = sorted(a for a in self.m.frames if s <= a < e)
        if not frames:
            frames = self.template_frames(s, e)
            for g in frames:
                self.names.setdefault(g, "frame_%06X" % g)
            if frames:
                lines.append("    ; no sprite script refers to these frames; where the bytes repeat the frames")
                lines.append("    ; of CA:BE58 that layout is used")
        p = s
        for i, fp in enumerate(frames + [e]):
            if p < fp:
                lines += self.gap_lines(p, fp)
                p = fp
            if fp == e:
                break
            lines.append("%s:" % self.names[fp])
            fl, n = self.frame_lines(fp)
            lines += fl
            p = fp + n
        return lines

    def gap_lines(self, p, end):
        r = self.r
        b = parse_boxes(r, p, end)
        if b:
            self.report["box triples"] += 1
            return ["    boxes %s" % ", ".join(b)]
        # boxes then an unreferenced frame chain
        for bl in (12, 10, 8, 6, 0):
            if bl and not (p + bl <= end and parse_boxes(r, p, p + bl)):
                continue
            h = self.heuristic_frames(p + bl, end) if p + bl < end else []
            if h:
                out = []
                if bl:
                    out.append("    boxes %s" % ", ".join(parse_boxes(r, p, p + bl)))
                out.append("    ; not referenced by a sprite script (decoded as frames)")
                for item in h:
                    if item[0] == "frame":
                        self.names.setdefault(item[1], "frame_%06X" % item[1])
                        out.append("%s:" % self.names[item[1]])
                        out += self.frame_lines(item[1])[0]
                    else:
                        out.append("    boxes %s" % ", ".join(parse_boxes(r, item[1], item[2])))
                self.report["unreferenced frame bytes, decoded"] += end - p
                return out
        self.report["unreferenced frame bytes, raw"] += end - p
        return ["    ; not referenced"] + raw_lines(r.bytes(p, end - p))

    def section_bg(self, s, e):
        r = self.r
        lines = []
        blocks = sorted(a for a in self.m.blocks if s <= a < e)
        p = s
        for i, b in enumerate(blocks):
            if p < b:
                lines.append("    ; not referenced")
                lines += raw_lines(r.bytes(p, b - p))
                self.report["bg bytes not referenced"] += b - p
                p = b
            if p > b:
                raise ListingError("BG block %s overlaps the previous one" % fa(b))
            nxt = blocks[i + 1] if i + 1 < len(blocks) else e
            lines.append("")
            lines.append("%s:" % self.names[b])
            done = False
            for (w, h) in sorted(self.m.blocks[b]):
                # cell size: the one whose stream fits before the next block (prefer the one
                # that ends exactly there)
                cands = []
                for cell in (2, 1):
                    data = r.rom
                    try:
                        cells, n, _ = unpack_block(data, off(b), w * h * cell)
                    except IndexError:
                        continue
                    if b + n <= nxt:
                        cands.append((b + n != nxt, cell, cells, n))
                cands.sort(key=lambda x: (x[0], -x[1]))
                for _, cell, cells, n in cands:
                    flag = r.b(b)
                    if pack_block(flag, cells) != r.bytes(b, n):
                        continue
                    lines.append("    bgdata %s, %d, %d, %d" % ("raw" if flag == 0 else hx(flag), w, h, cell))
                    row = w * cell
                    for y in range(h):
                        lines.append("    data " + " ".join(hx(v) for v in cells[y * row:(y + 1) * row]))
                    p = b + n
                    done = True
                    self.report["bg blocks decoded"] += 1
                    break
                if done:
                    break
            if not done:
                lines.append("    ; block does not re-encode exactly: kept as bytes")
                lines += raw_lines(r.bytes(b, nxt - b))
                self.report["bg blocks raw"] += 1
                p = nxt
        if p < e:
            lines.append("    ; not referenced")
            lines += raw_lines(r.bytes(p, e - p))
            self.report["bg bytes not referenced"] += e - p
        return lines

    def section_cells(self, s, e):
        lines = []
        p = s
        n = 0
        while p + CELL_TABLE_SIZE <= e:
            lines.append("")
            lines.append("cells_%d:   ; C1:%04X" % (n, p & 0xFFFF))
            data = self.r.bytes(p, CELL_TABLE_SIZE)
            for k in range(0, CELL_TABLE_SIZE, 16):
                lines.append("    .byte " + ", ".join(hx(v) for v in data[k:k + 16]))
            p += CELL_TABLE_SIZE
            n += 1
        if p < e:
            lines += raw_lines(self.r.bytes(p, e - p))
        return lines

    def section(self, rng):
        s, e, _, _, _, kind = rng
        head = [".org %s" % fa(s)]
        body = {"scripts": self.section_scripts, "table": self.section_table, "frames": self.section_frames,
                "bg": self.section_bg, "cells": self.section_cells}[kind](s, e)
        return head + body


HEADERS = {
    "scripts.txt": [
        "; Sprite scripts of the set-up objects (SetupObj_StepAnimScript C2:13EB).",
        "; Table DB:F9A8: script n -> address in bank C1.  `show FRAME, DELAY` shows a frame for",
        "; DELAY update frames (0 = stop here); frames are in the frame bank (default CA, `bank`).",
        "; `jump` targets are relative to the `.script` they are in.  Format: docs/formats/setup-sprites.md",
    ],
    "frames_ca.txt": ["; Sprite frames, bank CA.  frame FLAGS + pieces (x, y, tile/attribute word); then",
                      "; `boxes` hurt, weapon, guard (SIZE@OFFSET words or 0) when they are stored."],
    "frames_c7.txt": ["; Sprite frames, bank C7 (see frames_ca.txt)."],
    "frames_db.txt": ["; Sprite frames, bank DB (see frames_ca.txt)."],
    "bg_blocks.txt": ["; BG frame blocks (SetupObj_DrawBgBlock): bgdata raw|FLAG, width, height, cell size;",
                      "; the data rows are the decoded cells.  A nonzero FLAG = packed in the ROM."],
    "cell_tables.txt": ["; Cell tables (SetupObj_LoadCellTable): 77 bytes copied to cellSlotTiles."],
}


def extract(rom):
    """-> ({file name: text}, report dict)."""
    m = Model(rom)
    w = Writer(m)
    texts = {}
    by_start = {r[0]: r for r in RANGES}
    # frames and gaps first (heuristic frames add names), then the rest
    order = sorted(FILES, key=lambda f: 0 if f[0].startswith("frames") else 1)
    out = {}
    for fname, starts in order:
        lines = list(HEADERS.get(fname, []))
        for st in starts:
            lines.append("")
            lines += w.section(by_start[st])
        out[fname] = "\n".join(lines) + "\n"
    for fname, _ in FILES:
        texts[fname] = out[fname]
    rep = dict(w.report)
    rep["issues"] = m.issues
    rep["foreign"] = m.foreign
    rep["scripts"] = len(set(t for t in m.table if t))
    rep["frames"] = len(m.frames)
    rep["blocks"] = len(m.blocks)
    rep["_ptrfields"] = w.ptrfields
    return texts, rep


def assemble(texts):
    image, labels, _ = make_assembler().assemble(texts)
    return image, labels
