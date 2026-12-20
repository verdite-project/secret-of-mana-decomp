"""Small fixed-layout tables read by the engine: ROM <-> listing text.

Each range of RANGES is cut into the tables of LAYOUT (start, end, kind, columns, label,
comment); every table is written as rows of numbers under its label.  Kinds:

    b     bytes (hex)            sb    signed bytes (decimal)
    w     words (hex)            sw    signed words (decimal)
    p     words that are addresses of a table in the same bank (written as its label)

The text uses the listing statements of tools/formats/setup/listing.py (.org, labels, .byte,
.word, .fill).  Readers and formats: docs/formats/tables.md ("Engine tables").
No game data here: addresses, kinds and names only.
"""

from setup.listing import Assembler, fa, hx

# (start, end, bin name, label, note)
RANGES = [
    (0xC80340, 0xC803E0, "split_screen", "SplitScreen_Tables",
     "split-screen set-up (SplitScreen_Setup C2:CE97): line table C8:0340, 96 bytes of tiles DMA'd from C8:0380"),
    (0xC80400, 0xC804B7, "tile_anim_sets", "TileAnim_Sets",
     "list-mode tile animation: 65 start offsets, then entry bytes (TileAnim_Setup C1:B0EC)"),
    (0xC80682, 0xC806C2, "tile_anim2_frames", "TileAnim2_Frames",
     "generated tile animation: frame words addressed by the table at C8:0600 (TileAnim2_Setup C1:B17E)"),
    (0xC80800, 0xC80CFE, "palette_anim", "PaletteAnim_Data",
     "palette animation: colour base, offsets by map, entry bytes, colour rows (PaletteAnim_Setup C2:BC7E)"),
    (0xC646EA, 0xC64840, "mode7_tables", "Mode7Scene_Sine",
     "mode 7 scene sine table, 72 words + 3 (Mode7Scene_SetMatrix C6:44DB); globe gradient 192 bytes (C0:A841)"),
    (0xC67600, 0xC67A80, "world_landing", "WorldMap_LandingBits",
     "world map: landing bits, 1 per tile (WorldMap_TryLand C0:81B8); 256 destination records of 3 bytes (WorldMap_SetDestination C0:8223)"),
]

LAYOUT = {
    0xC80340: [(0xC80340, 0xC80380, "b", 16, "SplitScreen_Lines", "line table: count, then (lines, flag) pairs"),
               (0xC80380, 0xC803E0, "b", 16, "SplitScreen_Tiles", "96 bytes of tiles DMA'd to VRAM")],
    0xC80400: [(0xC80400, 0xC80441, "b", 16, "TileAnim_SetOffsets", "map set n (header byte 0 & $3F): entries from 2*[n] to 2*[n+1]"),
               (0xC80441, 0xC804B7, "b", 16, "TileAnim_Entries", "entry bytes (TileAnim_AddEntry C1:B147)")],
    0xC80682: [(0xC80682, 0xC806C2, "w", 8, "TileAnim2_FrameWords", "frame words of the C8:0600 table")],
    0xC80800: [(0xC80800, 0xC80802, "p", 1, "PaletteAnim_ColourBase", "address of the colour rows (+ entry * 30)"),
               (0xC80802, 0xC8087B, "b", 16, "PaletteAnim_Offsets", "map n (header byte 0 & $7F): entries [n] to [n+1]"),
               (0xC8087B, 0xC808E4, "b", 16, "PaletteAnim_Entries", "entry byte: bits 0-2 colour row, 3-4 speed, 5-7 kind; bit 7 = a row number byte follows"),
               (0xC808E4, 0xC80CFE, "w", 15, "PaletteAnim_Colours", "colour rows of 15 words (30 bytes)")],
    0xC67600: [(0xC67600, 0xC67780, "b", 16, "WorldMap_LandingBitmap", "byte = row base + (n >> 3), bit n & 7 tested (WorldMap_TryLand); bit set = landing allowed (not checked in play)"),
               (0xC67780, 0xC67A80, "b", 12, "WorldMap_Destinations", "3 bytes each: map id (9 bits, little-endian word), byte 1 >> 1 = door x, byte 2 = door y")],
    0xC646EA: [(0xC646EA, 0xC64780, "sw", 12, "Mode7Scene_SineWords", "sine * 256 in 5-degree steps (cosine = index + 18)"),
               (0xC64780, 0xC64840, "b", 16, "Globe_Gradient", "192 bytes read by Globe_InitPpu / FlatMap_InitPpu")],
}

FILES = [("tables.txt", [r[0] for r in RANGES])]


def off(a):
    return ((a >> 16) & 0x3F) << 16 | (a & 0xFFFF)


def make_assembler():
    return Assembler([])


def extract(rom):
    labels = {}
    for st, tabs in LAYOUT.items():
        for s, e, kind, cols, label, _ in tabs:
            labels[s] = label
    L = ["; Engine tables (tools/formats/misc/).  Format and readers: docs/formats/tables.md."]
    for s0, e0, _, _, note in RANGES:
        L += ["", "; " + note, ".org %s" % fa(s0)]
        for s, e, kind, cols, label, comment in LAYOUT[s0]:
            L.append("%s:   ; %s" % (label, comment))
            if kind in ("b", "sb"):
                vals = [rom[off(a)] for a in range(s, e)]
                toks = [str(v - 256 if v >= 128 else v) if kind == "sb" else hx(v) for v in vals]
                for k in range(0, len(toks), cols):
                    L.append("    .byte " + ", ".join(toks[k:k + cols]))
                continue
            n = (e - s) // 2
            vals = [rom[off(s + 2 * k)] | rom[off(s + 2 * k) + 1] << 8 for k in range(n)]
            if kind == "sw":
                toks = [str(v - 0x10000 if v >= 0x8000 else v) for v in vals]
            elif kind == "p":
                toks = [labels.get((s & 0xFF0000) | v, hx(v, 4)) for v in vals]
            else:
                toks = [hx(v, 4) for v in vals]
            for k in range(0, len(toks), cols):
                L.append("    .word " + ", ".join(toks[k:k + cols]))
            if (e - s) % 2:
                L.append("    .byte " + hx(rom[off(e - 1)]))
    return {"tables.txt": "\n".join(L) + "\n"}, {}
