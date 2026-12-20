"""ca65 source generator: Program (analysis.py) -> text of every source file.

    g = Generator(prog)
    files = g.generate()          # {relative path: text}; includes, linker config, sources
    g.slices                      # {relative .bin path: (image offset, length)} to cut from the ROM

Each source line is produced as (image offset or None, text) so that tools/show.py can print
the same text with addresses in the margin.
"""
import bisect
import os
import re

import c816
from c816 import OPS, to_off, canon, fa, ROMSIZE
import analysis
from analysis import DP_MODES, ABS_MODES, LONG_MODES, AUTO_TOKEN_RE
import expr as exprmod
import hardware

COMMENT_COL = 40
RAW_INLINE_MAX = 16          # an untyped run this short inside a code file is written as .byte
# Typed data (bytes/words/longs/struct) is listed in the source only when it is a small table
# next to code; anything larger, or in a file without code, stays an .incbin so that no game
# content ends up in git (CLAUDE.md). Pointer tables are always written as label references.
TYPED_INLINE_MAX = 256
FILL_MIN = 8                 # a run of one repeated $00/$FF byte at least this long is written as .res


def _hex(v, digits):
    return "$%0*X" % (digits, v)


class Generator:
    def __init__(self, prog, asset_files=None):
        """asset_files: {(start off, end off): include path} for asset ranges whose built file
        is usable; ranges missing from it fall back to the ROM slice. None = trust every manifest."""
        self.p = prog
        self.db = prog.db
        self.asset_files = asset_files
        self.slices = {}
        self.problems = prog.problems
        self.lab_offs = sorted(prog.labels)
        self.used_comments = set()
        self.used_operands = set()
        self._emitted = set()
        self.stats = {"insn_bytes": 0, "insn": 0, "table_bytes": 0, "typed_bytes": 0, "inline_bytes": 0,
                      "fill_bytes": 0, "incbin_bytes": 0, "asset_bytes": 0, "sym_operands": 0}
        self._segments()

    # ------------------------------------------------------------------ layout
    def _segments(self):
        """Group consecutive regions with the same bank and run bank into one segment/memory area."""
        self.areas = []           # (segment name, run start, size, image)
        counts = {}
        prev = None
        for r in self.p.regions:
            key = (r.start >> 16, r.run, r.image)
            if prev is not None and prev[0] == key and prev[1] == r.off:
                r.segment = self.areas[-1][0]
                self.areas[-1][2] += r.offend - r.off
            else:
                n = counts.get((r.run, r.image), 0) + 1
                counts[(r.run, r.image)] = n
                base = "BANK_%02X" % r.run if r.image == "rom" else r.image.upper()
                name = base if n == 1 else "%s_%d" % (base, n)
                r.segment = name
                self.areas.append([name, r.off + r.delta, r.offend - r.off, r.image])
            prev = (key, r.offend)

    def linker_config(self):
        out = ["# Linker configuration -- generated from db/modules.txt by tools/build.py.",
               "# One memory area per run of source files that share a ROM bank and a run bank.",
               "# Banks $00-$02 are the mirrors of the upper halves of $C0-$C2: code placed there",
               "# is assembled with the address it executes at.", "", "MEMORY {"]
        for (name, start, size, image) in self.areas:
            f = "%O" if image == "rom" else '"%s.bin"' % image
            out.append("    %-12s start = $%06X, size = $%05X, type = ro, file = %s, fill = yes, fillval = $FF;" % (
                name + ":", start, size, f))
        out += ["}", "", "SEGMENTS {"]
        for (name, start, size, image) in self.areas:
            out.append("    %-12s load = %s, type = ro;" % (name + ":", name))
        out += ["}", ""]
        return "\n".join(out)

    # ------------------------------------------------------------------ operands
    def _check_override(self, ins, mode, text):
        """Return the override expression if it evaluates to the operand in the ROM, else None."""
        p = self.p
        addr = canon(ins.off)
        ent = self.db.operands[addr]

        def retarget(m):
            if m.group(1) == "ram":
                return m.group(0)
            o = to_off(int(m.group(2), 16))
            lab = p.labels.get(o) if o is not None else None
            return lab.name if lab is not None and not lab.cheap else m.group(0)

        text = AUTO_TOKEN_RE.sub(retarget, text)
        try:
            val, syms = exprmod.evaluate(text, p.lookup)
        except exprmod.ExprError as e:
            p.problem("error", "operand override at %s: %s" % (fa(addr), e), ent[1], ent[2])
            return None
        reloc = any(s in p.label_by_name for s in syms)
        want = ins.val
        if mode in ("im", "ix", "i8") or mode in DP_MODES or mode in ("sr", "sry"):
            bits = 8 * (ins.ln - 1)
            ok = val == want or (val < 0 and val >= -(1 << (bits - 1)) and (val & ((1 << bits) - 1)) == want)
        elif mode in ABS_MODES and ins.op != 0xF4:
            ok = (val & 0xFFFF) == want if reloc else val == want
        elif mode in ("a", "ai", "axi", "ail"):
            ok = val == want
        elif mode in LONG_MODES:
            ok = val == want
        else:
            p.problem("error", "operand override at %s: this instruction takes no expression" % fa(addr), ent[1], ent[2])
            return None
        if not ok:
            p.problem("error", "operand override at %s: %s = $%X but the ROM has $%X" % (fa(addr), text, val, want),
                      ent[1], ent[2])
            return None
        return text

    def _ram_expr(self, ins, mode, addr):
        """Expression for a RAM / hardware operand, or None."""
        p = self.p
        P = ins.val
        b, a = addr >> 16, addr & 0xFFFF
        key = p.ram_key(addr)
        if key is None:
            if (b & 0x7F) < 0x40 and a in hardware.REGS:
                name = hardware.REGS[a]
                if mode in ABS_MODES and P == a:
                    return name
                if mode in LONG_MODES and P == a:
                    return name
            return None
        hit = p.ram_lookup(key, p.ctx["scope"].get(ins.off))
        if hit is None:
            return None
        sym, k = hit
        E = sym.name if k == 0 else "%s+%d" % (sym.name, k)
        V = p.ram_value(sym.addr) + k
        if mode in ABS_MODES or mode in ("ai", "ail"):
            if V == P:
                return E
            if (V & 0xFFFF) == P:
                return ".loword(%s)" % E
        elif mode in LONG_MODES:
            if V == P:
                return E
            if V < 0x10000 and P == (0x7E0000 | V):
                return "$7E0000+%s" % E
        elif mode in DP_MODES:
            if V == P:
                return E
            d = p.ctx["D"].get(ins.off)
            if d is not None and d[0] == "const":
                if (d[1] & 0xFF) == 0 and (V & 0xFF) == P:
                    return "<%s" % E if k == 0 else "<(%s)" % E
                if V - d[1] == P:
                    return "%s-$%04X" % (E, d[1])
        return None

    def _struct_expr(self, ins, mode):
        p = self.p
        P = ins.val
        st = None
        if mode in DP_MODES:
            d = p.ctx["D"].get(ins.off)
            if d is not None and d[0] == "struct":
                st = self.db.structs[d[1]]
        if st is None and mode in ("dx", "ax", "alx"):
            x = p.ctx["X"].get(ins.off)
            if x is not None and x[0] == "struct":
                st = self.db.structs[x[1]]
        if st is None and mode in ("dy", "ay"):
            y = p.ctx["Y"].get(ins.off)
            if y is not None and y[0] == "struct":
                st = self.db.structs[y[1]]
        if st is None or P >= st.size:
            return None
        best = None
        for (o, z, name) in st.fields:
            if o <= P < o + z and (best is None or o > best[0]):
                best = (o, name)
        if best is None:
            return None
        k = P - best[0]
        return "%s::%s" % (st.name, best[1]) + ("+%d" % k if k else "")

    def operand(self, ins):
        """-> (expression text, symbolic?) for the value part of the operand."""
        p = self.p
        mode = OPS[ins.op][1]
        P = ins.val
        addr = canon(ins.off)
        if addr in self.db.operands:
            self.used_operands.add(addr)
            t = self._check_override(ins, mode, self.db.operands[addr][0])
            if t is not None:
                return t, True
        if mode in ("im", "ix"):
            t = p.immptr.get(ins.off)
            if t is not None:
                rt = p.ref_text(t, ins.off)
                if rt is not None and (rt[1] & 0xFFFF) == P:
                    return ".loword(%s)" % rt[0], True
            return _hex(P, 2 * (ins.ln - 1)), False
        if mode == "i8":
            return _hex(P, 2), False
        if mode in ("r", "rl"):
            if ins.tgt is not None:
                rt = p.ref_text(ins.tgt, ins.off)
                if rt is not None:
                    return rt[0], True
            return None, False
        if ins.op in (0x20, 0x4C):
            if ins.tgt is not None:
                rt = p.ref_text(ins.tgt, ins.off)
                if rt is not None and (rt[1] & 0xFFFF) == P:
                    return rt[0], True
            return _hex(P, 4), False
        if ins.op in (0x22, 0x5C):
            if ins.tgt is not None:
                rt = p.ref_text(ins.tgt, ins.off)
                if rt is not None and rt[1] == P:
                    return rt[0], True
            return _hex(P, 6), False
        if ins.op == 0xF4:
            return _hex(P, 4), False
        digits = 2 if mode in DP_MODES or mode in ("sr", "sry") else (6 if mode in LONG_MODES else 4)
        if mode in ("sr", "sry", "bm"):
            return _hex(P, digits), False
        if ins.tgt is not None:
            rt = p.ref_text(ins.tgt, ins.off)
            if rt is not None:
                E, V = rt
                if mode in ABS_MODES and (V & 0xFFFF) == P:
                    return E, True
                if mode in ("ai", "axi", "ail") and (V & 0xFFFF) == P:
                    return ".loword(%s)" % E, True
                if mode in LONG_MODES:
                    if V == P:
                        return E, True
                    if (V | 0xC00000) == P:
                        return "%s | $C00000" % E, True
                    if (V & 0x3FFFFF) == P:
                        return "%s & $3FFFFF" % E, True
        else:
            maddr, _assumed = p.mem_address(ins)
            if maddr is not None:
                e = self._ram_expr(ins, mode, maddr)
                if e is not None:
                    return e, True
        e = self._struct_expr(ins, mode)
        if e is not None:
            return e, True
        return _hex(P, digits), False

    FORMS = {"d": "z:%s", "dx": "z:%s,x", "dy": "z:%s,y", "di": "(%s)", "dxi": "(%s,x)", "diy": "(%s),y",
             "dil": "[%s]", "dily": "[%s],y", "sr": "%s,s", "sry": "(%s,s),y",
             "a": "a:%s", "ax": "a:%s,x", "ay": "a:%s,y", "ai": "(%s)", "axi": "(%s,x)", "ail": "[%s]",
             "al": "f:%s", "alx": "f:%s,x", "im": "#%s", "ix": "#%s", "i8": "#%s", "r": "%s", "rl": "%s"}

    def insn_text(self, ins):
        mn, mode = OPS[ins.op]
        mn = mn.lower()
        if mode == "imp":
            return mn
        if mode == "acc":
            return mn + " a"
        if mode == "bm":
            # ca65 2.19: `mvn src,dst`, each operand a full address whose bank byte is used
            return "%s $%02X0000,$%02X0000" % (mn, ins.val >> 8, ins.val & 0xFF)
        if ins.op in (0x00, 0x02, 0x42):
            # BRK / COP / WDM with their signature byte, kept as data so the byte count is explicit
            return ".byte $%02X, $%02X" % (ins.op, ins.val) + "    ; %s" % mn
        e, sym = self.operand(ins)
        if e is None:
            # a branch whose target has no usable label: keep the bytes
            return ".byte " + ", ".join("$%02X" % b for b in self.p.img[ins.off:ins.off + ins.ln]) + "    ; %s" % mn
        if sym:
            self.stats["sym_operands"] += 1
        if ins.op in (0x20, 0x4C, 0x22, 0x5C, 0xF4):
            return "%s %s" % (mn, e)
        return "%s %s" % (mn, self.FORMS[mode] % e)

    # ------------------------------------------------------------------ comments
    def _comment(self, addr, tag):
        c = self.db.comments.get(addr)
        if c and tag in c:
            self.used_comments.add((addr, tag))
            return c[tag]
        return ()

    @staticmethod
    def _with_eol(text, eol):
        if not eol:
            return text
        return "%-*s; %s" % (COMMENT_COL, text, " / ".join(eol)) if len(text) < COMMENT_COL else "%s ; %s" % (text, " / ".join(eol))

    # ------------------------------------------------------------------ region body
    def _label_lines(self, off, out, state):
        lab = self.p.labels.get(off)
        addr = canon(off)
        head = self._comment(addr, "head")
        if lab is None:
            for h in head:
                out.append((off, "; " + h if h else ";"))
            return
        self._emitted.add(off)
        if lab.cheap:
            for h in head:
                out.append((off, "    ; " + h if h else "    ;"))
            out.append((off, "@%s:" % lab.name))
            return
        if out and out[-1][1] != "":
            out.append((None, ""))
        for h in head:
            out.append((off, "; " + h if h else ";"))
        out.append((off, "%s:" % lab.name))
        state[0] = state[1] = None           # restate the register widths after a global label

    def emit_region(self, reg):
        """-> [(offset or None, text)] for the body of one source file."""
        p = self.p
        kind = p.kind
        out = []
        state = [None, None]                 # assembler's idea of (m, x)
        o = reg.off
        end = reg.offend
        while o < end:
            if kind[o] == 1:
                ins = p.insn[o]
                self._label_lines(o, out, state)
                # .a8/.a16/.i8/.i16 are written where the width matters (before an immediate
                # operand) and right after the REP/SEP that changes it
                mode = OPS[ins.op][1]
                if mode == "im" and state[0] != ins.m:
                    out.append((o, "    .a8" if ins.m else "    .a16"))
                    state[0] = ins.m
                elif mode == "ix" and state[1] != ins.x:
                    out.append((o, "    .i8" if ins.x else "    .i16"))
                    state[1] = ins.x
                addr = canon(o)
                for c in self._comment(addr, "pre"):
                    out.append((o, "    ; " + c if c else ""))
                out.append((o, self._with_eol("    " + self.insn_text(ins), self._comment(addr, "eol"))))
                if ins.op == 0xC2 or ins.op == 0xE2:
                    v = 1 if ins.op == 0xE2 else 0
                    if ins.val & 0x20 and state[0] != v:
                        out.append((None, "    .a8" if v else "    .a16"))
                        state[0] = v
                    if ins.val & 0x10 and state[1] != v:
                        out.append((None, "    .i8" if v else "    .i16"))
                        state[1] = v
                self.stats["insn_bytes"] += ins.ln
                self.stats["insn"] += 1
                o += ins.ln
                continue
            # a run of non-code bytes
            e = o
            while e < end and kind[e] == 0:
                e += 1
            self._emit_data(reg, o, e, out, state)
            o = e
        return out

    def _next_label(self, o, e):
        """First label offset in (o, e), or e."""
        i = bisect.bisect_right(self.lab_offs, o)
        if i < len(self.lab_offs) and self.lab_offs[i] < e:
            return self.lab_offs[i]
        return e

    def _emit_data(self, reg, s, e, out, state):
        p = self.p
        # cut the run into: tracer tables, typed definitions, assets, and raw runs in between
        marks = []
        i = bisect.bisect_left(self._special_offs, s)
        while i < len(self._special_offs) and self._special_offs[i] < e:
            marks.append(self._special[self._special_offs[i]])
            i += 1
        o = s
        for (ms, me, what, obj) in marks:
            if ms > o:
                self._emit_raw(reg, o, ms, out, state)
            if what == "table":
                self._emit_table(ms, me, obj.entries, 2, out, state)
            elif what == "asset":
                self._emit_asset(ms, me, obj, out, state)
            else:
                self._emit_typed(reg, ms, me, obj, out, state)
            o = me
        if o < e:
            self._emit_raw(reg, o, e, out, state)

    def _data_label(self, o, out, state):
        self._label_lines(o, out, state)
        for c in self._comment(canon(o), "pre"):
            out.append((o, "    ; " + c if c else ""))

    def _emit_table(self, s, e, ents, size, out, state):
        p = self.p
        img = p.img
        for n, o in enumerate(range(s, e, size)):
            self._data_label(o, out, state)
            for inner in range(o + 1, o + size):
                lab = p.labels.get(inner)
                if lab is not None:            # a label in the middle of a pointer
                    out.append((inner, "%s = * + %d" % (lab.name, inner - o)))
                    self._emitted.add(inner)
            v = int.from_bytes(img[o:o + size], "little")
            t = ents[n] if ents else None
            text = None
            if t is not None:
                rt = p.ref_text(t, o)
                if rt is not None:
                    E, V = rt
                    if size == 2 and (V & 0xFFFF) == v:
                        text = "    .addr .loword(%s)" % E
                    elif size == 3:
                        if V == v:
                            text = "    .faraddr %s" % E
                        elif (V | 0xC00000) == v:
                            text = "    .faraddr %s | $C00000" % E
                        elif (V & 0x3FFFFF) == v:
                            text = "    .faraddr %s & $3FFFFF" % E
            if text is None:
                text = "    .word $%04X" % v if size == 2 else "    .faraddr $%06X" % v
            out.append((o, self._with_eol(text, self._comment(canon(o), "eol"))))
        self.stats["table_bytes"] += e - s

    def _rows(self, s, e, width, cols, directive, out, state):
        """Emit values of `width` bytes, `cols` per line, breaking lines at labels."""
        img = self.p.img
        o = s
        while o < e:
            self._data_label(o, out, state)
            stop = min(e, o + cols * width, self._next_label(o, e))
            if (stop - o) % width:
                # a label in the middle of a value: fall back to bytes up to it
                out.append((o, "    .byte " + ", ".join("$%02X" % b for b in img[o:stop])))
                o = stop
                continue
            vals = [int.from_bytes(img[i:i + width], "little") for i in range(o, stop, width)]
            text = "    %s %s" % (directive, ", ".join("$%0*X" % (2 * width, v) for v in vals))
            out.append((o, self._with_eol(text, self._comment(canon(o), "eol"))))
            o = stop

    def _emit_typed(self, reg, s, e, d, out, state):
        t = d.type
        img = self.p.img
        if t in ("bytes", "words", "longs", "struct") and (
                e - s > TYPED_INLINE_MAX or not self._reg_has_code[reg.off]):
            out.append((None, "    ; %s%s, %d bytes: not listed (see docs/database.md, \"Data\")" % (
                t, " of " + d.args["of"] if t == "struct" else "", e - s)))
            self._emit_slice(s, e, s, e, out, state)
            return
        if t == "bytes":
            self._rows(s, e, 1, self._cols(d, 16), ".byte", out, state)
        elif t == "words":
            self._rows(s, e, 2, self._cols(d, 8), ".word", out, state)
        elif t == "longs":
            self._rows(s, e, 3, self._cols(d, 4), ".faraddr", out, state)
        elif t in ("ptr16", "ptr24"):
            self._emit_table(s, e, d.args["_ents"], d.args["_size"], out, state)
            return
        elif t == "struct":
            self._rows(s, e, 1, d.args["_size"], ".byte", out, state)
        elif t == "fill":
            if len(set(img[s:e])) == 1:
                self._emit_fill(s, e, out, state)
                return
            self.p.problem("error", "data %s-%s: 'fill' but the bytes are not all the same" % (fa(d.start), fa(d.end)),
                           d.file, d.line)
            self._emit_slice(s, e, s, e, out, state)
            return
        elif t == "asset":
            path = d.args.get("path") or (d.args["_pos"][0] if d.args["_pos"] else None)
            if not path:
                self.p.problem("error", "data %s: asset needs path=<file>" % fa(d.start), d.file, d.line)
                self._emit_slice(s, e, s, e, out, state)
                return
            self._emit_incbin_file(s, e, self._asset_path(s, e, path), out, state, "asset_bytes")
            return
        else:                                   # text and anything else that must stay out of the source
            self._emit_slice(s, e, s, e, out, state)
            return
        self.stats["typed_bytes"] += e - s

    @staticmethod
    def _cols(d, default):
        try:
            return max(1, min(64, int(d.args.get("cols", default))))
        except ValueError:
            return default

    def _emit_fill(self, s, e, out, state):
        img = self.p.img
        o = s
        while o < e:
            self._data_label(o, out, state)
            stop = self._next_label(o, e)
            out.append((o, self._with_eol("    .res %d, $%02X" % (stop - o, img[o]), self._comment(canon(o), "eol"))))
            o = stop
        self.stats["fill_bytes"] += e - s

    def _asset_path(self, s, e, path):
        """Include path for a built asset, or None to fall back to the ROM slice."""
        inc = path.replace("{build}/", "").replace("{build}\\", "").replace("\\", "/")
        if self.asset_files is None:
            return inc
        return self.asset_files.get((s, e))

    def _emit_asset(self, s, e, a, out, state):
        self._emit_incbin_file(s, e, self._asset_path(s, e, a.path), out, state, "asset_bytes")

    def _emit_incbin_file(self, s, e, inc, out, state, stat):
        if inc is None:
            self._emit_slice(s, e, s, e, out, state)
            return
        o = s
        while o < e:
            self._data_label(o, out, state)
            stop = self._next_label(o, e)
            if o == s and stop == e:
                text = '    .incbin "%s"' % inc
            else:
                text = '    .incbin "%s", $%X, $%X' % (inc, o - s, stop - o)
            out.append((o, self._with_eol(text, self._comment(canon(o), "eol"))))
            o = stop
        self.stats[stat] += e - s

    def _emit_slice(self, s, e, rs, re_, out, state):
        """Emit [s, e) as .incbin of the ROM slice [rs, re_)."""
        name = "rom/%06X.bin" % canon(rs)
        old = self.slices.get(name)
        if old is None or old[1] < re_ - rs:
            self.slices[name] = (rs, re_ - rs)
        o = s
        while o < e:
            self._data_label(o, out, state)
            stop = self._next_label(o, e)
            if o == rs and stop == re_:
                text = '    .incbin "%s"' % name
            else:
                text = '    .incbin "%s", $%X, $%X' % (name, o - rs, stop - o)
            out.append((o, self._with_eol(text, self._comment(canon(o), "eol"))))
            o = stop
        self.stats["incbin_bytes"] += e - s

    def _emit_raw(self, reg, s, e, out, state):
        img = self.p.img
        has_code = self._reg_has_code[reg.off]
        # split off long runs of one repeated $00/$FF byte (padding)
        segs = []                              # (start, end, is_fill)
        o = nf = s
        while o < e:
            b = img[o]
            if b == 0x00 or b == 0xFF:
                j = o + 1
                while j < e and img[j] == b:
                    j += 1
                if j - o >= 32 or (o == s and j == e and j - o >= FILL_MIN):
                    if o > nf:
                        segs.append((nf, o, False))
                    segs.append((o, j, True))
                    nf = j
                o = j
            else:
                o += 1
        if nf < e:
            segs.append((nf, e, False))
        for (a, b, fill) in segs:
            if fill:
                self._emit_fill(a, b, out, state)
            elif has_code and e - s <= RAW_INLINE_MAX:
                self._rows(a, b, 1, 16, ".byte", out, state)
                self.stats["inline_bytes"] += b - a
            else:
                self._emit_slice(a, b, a, b, out, state)

    # ------------------------------------------------------------------ files
    def _prepare(self):
        p = self.p
        self._special = {}
        for o, tb in p.table_at.items():
            self._special[o] = (o, o + (tb.end - tb.start), "table", tb)
        for d in p.datadefs:
            self._special[d.args["_off"]] = (d.args["_off"], d.args["_end"], "typed", d)
        for (o, e, a) in p.assets:
            self._special[o] = (o, e, "asset", a)
        self._special_offs = sorted(self._special)
        self._reg_has_code = {}
        for r in p.regions:
            i = bisect.bisect_left(p.insn_offs, r.off)
            self._reg_has_code[r.off] = i < len(p.insn_offs) and p.insn_offs[i] < r.offend

    def source(self, reg, body=None):
        if body is None:
            body = self.emit_region(reg)
        p = self.p
        exports = [p.labels[o].name for o in self.lab_offs[bisect.bisect_left(self.lab_offs, reg.off):
                                                             bisect.bisect_left(self.lab_offs, reg.offend)]
                   if p.labels[o].exported]
        out = ["; %s" % reg.path,
               "; %s-%s%s" % (fa(reg.start), fa(reg.end),
                              "" if reg.run == reg.start >> 16 else "  (runs in bank $%02X)" % reg.run),
               "; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.",
               "",
               '.include "common.inc"',
               "",
               '.segment "%s"' % reg.segment]
        if exports:
            out.append("")
            line = ".export "
            for name in exports:
                if len(line) + len(name) > 100 and line != ".export ":
                    out.append(line.rstrip(", "))
                    line = ".export "
                line += name + ", "
            out.append(line.rstrip(", "))
        if body and body[0][1] != "":
            out.append("")
        out.extend(t for (_o, t) in body)
        return "\n".join(out) + "\n"

    def includes(self):
        p = self.p
        files = {}
        files["include/common.inc"] = "\n".join([
            "; Included at the top of every source file.",
            ".p816",
            ".autoimport +",
            '.include "macros.inc"',
            '.include "hardware.inc"',
            '.include "constants.inc"',
            '.include "structs.inc"',
            '.include "ram.inc"',
            ""])
        files["include/macros.inc"] = "\n".join([
            "; Shared macros.",
            ";",
            "; A label has the address its code runs at. The upper half of ROM banks $C0-$FF is also",
            "; visible in banks $00-$3F, and a few long operands name the other view of a label:",
            ";     Label | $C00000     the $C0-$FF view of a label that runs in $00-$3F",
            ";     Label & $3FFFFF     the $00-$3F view of a label that runs in $C0-$FF",
            ""])
        hw = ["; SNES hardware registers."]
        for a in sorted(hardware.REGS):
            hw.append("%-12s = $%04X" % (hardware.REGS[a], a))
        files["include/hardware.inc"] = "\n".join(hw) + "\n"
        cs = ["; Constants (db/**/consts.txt)."]
        group = object()
        for c in sorted(self.db.consts.values(), key=lambda c: (c.group or "", c.value, c.name)):
            if c.group != group:
                group = c.group
                cs.append("")
                if group:
                    cs.append("; %s" % group)
            cs.append("%-28s = $%02X" % (c.name, c.value))
        files["include/constants.inc"] = "\n".join(cs) + "\n"
        st = ["; Structures (db/**/structs.txt)."]
        for s in sorted(self.db.structs.values(), key=lambda s: s.name):
            st.append("")
            fields = sorted(s.fields)
            flat = all(a[0] + a[1] <= b[0] for a, b in zip(fields, fields[1:])) and (not fields or fields[-1][0] + fields[-1][1] <= s.size)
            if flat:
                st.append(".struct %s" % s.name)
                pos = 0
                for (o, z, name) in fields:
                    if o > pos:
                        st.append("    %-20s .res %d" % ("", o - pos))
                    st.append("    %-20s .res %d" % (name, z))
                    pos = o + z
                if s.size > pos:
                    st.append("    %-20s .res %d" % ("", s.size - pos))
                st.append(".endstruct")
            else:
                st.append("; %s has overlapping fields: written as offsets" % s.name)
                st.append(".scope %s" % s.name)
                for (o, z, name) in fields:
                    st.append("    %-20s = $%02X" % (name, o))
                st.append(".endscope")
        files["include/structs.inc"] = "\n".join(st) + "\n"
        rm = ["; RAM variables (db/**/ram.txt). Low RAM ($0000-$1FFF) symbols have 16-bit values,",
              "; the rest of work RAM has 24-bit values ($7E2000-$7FFFFF)."]
        for r in p.ram_syms:
            v = p.ram_value(r.addr)
            rm.append("%-28s = $%0*X%s" % (r.name, 4 if v < 0x10000 else 6, v, "" if r.size == 1 else "    ; %d bytes" % r.size))
        files["include/ram.inc"] = "\n".join(rm) + "\n"
        return files

    def generate(self, only=None):
        """-> {path relative to the output directory: text}."""
        self._prepare()
        files = {}
        for reg in self.p.regions:
            if only is not None and reg.path not in only:
                continue
            files["src/" + reg.path] = self.source(reg)
        if only is None:
            for o in self.lab_offs:
                if o not in self._emitted:
                    self.p.problem("error", "internal: label %s at %s was not emitted" % (
                        self.p.labels[o].name, fa(canon(o))))
        for k, v in self.includes().items():
            files["src/" + k] = v
        files["src/som.cfg"] = self.linker_config()
        return files

    def unused(self):
        """Database entries that did not attach to anything (after generate())."""
        out = []
        for addr, tags in self.db.comments.items():
            for tag in tags:
                if (addr, tag) not in self.used_comments:
                    out.append("comment (%s) at %s is not at the start of an instruction or data item" % (tag, fa(addr)))
        for addr, ent in self.db.operands.items():
            if addr not in self.used_operands:
                self.p.problem("error", "operand override at %s: no instruction with an operand starts there" % fa(addr),
                               ent[1], ent[2])
        return out
