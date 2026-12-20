"""Graphics sets, palette rows and graphics entries of the set-up object engine (object_1).

Readers (docs/formats/setup-sprites.md, "Graphics and palettes"):
    Setup_UnpackSetListToRam C2:2476  set n: D0:BAC0[n] * 4 -> list at D0:BADF (bytes to $FF);
                                      each list byte k -> DB:(D0:BB0C[k]), a $400-byte
                                      mask-and-history block -> 7F:7000 + $400 * (position & 3)
    Setup_LoadPaletteRow     C2:26AC  palette id n -> C2:(D0:BB24[n]), 16 colours (32 bytes)
    Setup_CopyPaletteRow     C2:2700  the same table
    Setup_UnpackEntryToRam   C2:24C3  entry n = D0:BC52 + 8 n: source bank, destination bank,
    Setup_UnpackLzEntryToVram C2:2614 source, destination, size
"""

from .listing import fa, hx

PAL_TABLE = 0xD0BB24
PAL_COUNT = 136
PAL_BANK = 0xC2

RANGES = [
    (0xD0BAC0, 0xD0BC34, "gfx_sets", "SetupGfx_Sets",
     "graphics sets (C2:2476): set offsets, block lists, DB block addresses; then palette ids -> C2 (C2:26AC)", "sets"),
    (0xD0BC52, 0xD0BDC1, "gfx_entries", "SetupGfx_Entries",
     "45 graphics entries of 8 bytes and 7 bytes of a 46th (C2:24C3, C2:2614)", "entries"),
    (0xC2F19C, 0xC2FFDC, "palettes", "Setup_PaletteRowData",
     "114 palettes of 16 colours for the set-up objects (Setup_LoadPaletteRow C2:26AC)", "pals"),
]
FILES = [("palettes.txt", [0xD0BAC0, 0xD0BC52, 0xC2F19C])]


def off(a):
    return ((a >> 16) & 0x3F) << 16 | (a & 0xFFFF)


class Writer:
    def __init__(self, rom):
        self.rom = rom
        self.ptrfields = []
        ws = [self.w(PAL_TABLE + 2 * i) for i in range(PAL_COUNT)]
        self.pal_names = {}
        for v in ws:
            a = PAL_BANK << 16 | v
            if 0xC2F19C <= a < 0xC2FFDC and (a - 0xC2F19C) % 32 == 0:
                self.pal_names[a] = "pal_%04X" % v

    def b(self, a):
        return self.rom[off(a)]

    def w(self, a):
        o = off(a)
        return self.rom[o] | self.rom[o + 1] << 8

    def sets(self, s, e):
        L = [".org %s" % fa(s), "; set n -> list offset / 4 (D0:BAC0)"]
        L.append("    .byte " + ", ".join(hx(self.b(a)) for a in range(0xD0BAC0, 0xD0BAD0)))
        L.append("    .byte " + ", ".join(hx(self.b(a)) for a in range(0xD0BAD0, 0xD0BADF)))
        L.append("; block lists, 4 bytes each, $FF ends a list (D0:BADF)")
        for a in range(0xD0BADF, 0xD0BB0C, 16):
            L.append("    .byte " + ", ".join(hx(self.b(q)) for q in range(a, min(a + 16, 0xD0BB0C))))
        L.append("; block k -> address in bank DB of a mask-and-history block (D0:BB0C)")
        L.append("    .word " + ", ".join(hx(self.w(a), 4) for a in range(0xD0BB0C, 0xD0BB24, 2)))
        L.append("; palette id -> 16 colours in bank C2 (D0:BB24)")
        for i in range(0, PAL_COUNT, 4):
            toks = []
            for k in range(i, min(i + 4, PAL_COUNT)):
                q = PAL_TABLE + 2 * k
                v = self.w(q)
                n = self.pal_names.get(PAL_BANK << 16 | v)
                if n:
                    self.ptrfields.append((q, PAL_BANK))
                toks.append(n or hx(v, 4))
            L.append("    .word %s   ; %d" % (", ".join(toks), i))
        return L

    def entries(self, s, e):
        L = [".org %s" % fa(s), "; source bank, destination bank / source, destination, size"]
        a = s
        n = 0
        while a + 8 <= e:
            L.append("    .byte %s, %s   ; entry %d" % (hx(self.b(a)), hx(self.b(a + 1)), n))
            L.append("    .word %s, %s, %s" % (hx(self.w(a + 2), 4), hx(self.w(a + 4), 4), hx(self.w(a + 6), 4)))
            # the source word points into a graphics blob (lz / gfx codec) in the bank of byte +0:
            # reported as a pointer field so that it follows the blob when it moves or grows
            # (the bank byte itself is not; a blob that changes bank needs it written by hand)
            if self.w(a + 6) and 0xC0 <= self.b(a) <= 0xDF:
                self.ptrfields.append((a + 2, self.b(a)))
            a += 8
            n += 1
        if a < e:
            L.append("    ; entry %d is cut short by the next table" % n)
            L.append("    .byte " + ", ".join(hx(self.b(q)) for q in range(a, e)))
        return L

    def pals(self, s, e):
        L = [".org %s" % fa(s)]
        a = s
        while a + 32 <= e:
            name = self.pal_names.get(a, "pal_%04X" % (a & 0xFFFF))
            L.append("%s:" % name)
            for h in (0, 16):
                L.append("    .word " + ", ".join(hx(self.w(a + h + 2 * k), 4) for k in range(8)))
            a += 32
        if a < e:
            L.append("    .byte " + ", ".join(hx(self.b(q)) for q in range(a, e)))
        return L


def extract(rom):
    w = Writer(rom)
    by = {r[0]: r for r in RANGES}
    out = {}
    for fname, starts in FILES:
        L = ["; Set-up object graphics sets, palette rows and graphics entries (object_1).",
             "; Colours are SNES words (0bbbbbgggggrrrrr).  Format: docs/formats/setup-sprites.md"]
        for st in starts:
            s, e, _, _, _, kind = by[st]
            L.append("")
            L += {"sets": w.sets, "entries": w.entries, "pals": w.pals}[kind](s, e)
        out[fname] = "\n".join(L) + "\n"
    return out, {"palettes": len(w.pal_names), "_ptrfields": w.ptrfields}
