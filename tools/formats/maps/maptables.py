"""The per-map record tables of bank C8 (and two small tables in C6).

ROM layout (readers: see docs/formats/maps.md):

    C8:0000  32 layer scroll presets, 4 bytes                           (C2:A6C9)
    C8:0100  64 display setting records, 9 bytes                        (C2:AA60)
    C8:2E00  128 NPC palette sets, 4 sprite palette numbers each        (C0:C524)
    C8:3000  1,024 door records, 4 bytes                                (C1:E77B)
    C8:4000  512 words: trigger list of each map                        (C0:B630, C0:BEAA)
    C8:4400  trigger words, first area; C8:8A00 second area
    C8:5000  512 words + $FFFF: frame list of each map                  (C0:CB90)
    C8:5402  frames, first area; C8:7408 second area
    C8:7000  512 words + 4 x $FFFF: object block of each map            (C0:C481)
    C8:9000  object blocks: 8-byte map header, then 8-byte entity records
    CC:E270  4 three-byte base addresses of the tile graphics pools     (C1:F456)
    CC:E27E  65 words: tile graphics run list of each set, and the end  (C1:F413)
    CC:E300  run lists, 3 bytes per run
    C6:7A80  256 two-byte positions, trigger ids $C00-$CFF              (C1:E77B)
    C6:7C80  four-byte records, trigger ids $D00-$D7F                   (C1:E77B)

Editable form, under assets/maps/:

    maps/NNN.json           one per map (NNN = map id, hex): header, entities, triggers, frames
    doors.json              the door records
    display_settings.json   the display setting records
    scroll_presets.json     the layer scroll presets
    npc_palette_sets.json
    tile_graphics.json      which 8x8 tiles each tile graphics set is made of
    world_spots.json        the two C6 tables
    layout.json             which map starts the second trigger / frame area
    raw/*.bin               left-over bytes behind the frame data of each area

Every pointer table is rebuilt from the lists; nothing stores an address.
"""
import json
import os

from common import off

NMAPS = 512
BANK = 0xC80000

SCROLL = 0xC80000
NSCROLL = 32
DISPLAY = 0xC80100
NDISPLAY = 64
NPCPAL = 0xC82E00
NNPCPAL = 128
DOORS = 0xC83000
NDOORS = 1024
TRIG_PTR = 0xC84000
TRIG_AREAS = [(0xC84400, 0xC85000), (0xC88A00, 0xC89000)]
FRAME_PTR = 0xC85000
FRAME_AREAS = [(0xC85402, 0xC87000), (0xC87408, 0xC88A00)]
OBJ_PTR = 0xC87000
OBJ_AREA = (0xC89000, 0xC8E0B0)
TILEGFX = 0xCCE270
TILEGFX_PTR = 0xCCE27E
TILEGFX_DATA = 0xCCE300
TILEGFX_END = 0xCCF000
NTILEGFX = 64
SPOTS = 0xC67A80
NSPOTS = 256
SPOTS2 = 0xC67C80
NSPOTS2 = 48

# ROM ranges rebuilt (start, end, file name, label, note)
RANGES = [
    (0xC80000, 0xC80080, "scroll_presets.bin", "Map_ScrollPresets",
     "32 x 4 bytes, index = map header byte 4 & $1F (C2:A6C9)"),
    (0xC80100, 0xC80340, "display_settings.bin", "Map_DisplaySettings",
     "64 x 9 bytes, index = map header byte 5 & $3F (C2:AA60)"),
    (0xC82E00, 0xC83000, "npc_palette_sets.bin", "Map_NpcPaletteSets",
     "128 x 4 sprite palette numbers, index = map header byte 7 & $7F (C0:C524)"),
    (0xC83000, 0xC84000, "doors.bin", "Map_Doors",
     "1024 x 4 bytes, trigger ids $800-$BFF (C1:E77B)"),
    (0xC84000, 0xC84400, "trigger_pointers.bin", "Map_TriggerPointers",
     "512 words, bank C8 (C0:B630)"),
    (0xC84400, 0xC85000, "triggers_1.bin", "Map_Triggers", "trigger words"),
    (0xC85000, 0xC85402, "frame_pointers.bin", "Map_FramePointers",
     "512 words + $FFFF, bank C8 (C0:CB90)"),
    (0xC85402, 0xC87000, "frames_1.bin", "Map_Frames", "5-byte frames with layer markers"),
    (0xC87000, 0xC87408, "object_pointers.bin", "Map_ObjectPointers",
     "512 words + 4 x $FFFF, bank C8 (C0:C481)"),
    (0xC87408, 0xC88A00, "frames_2.bin", "Map_Frames_Added", "frames, second area"),
    (0xC88A00, 0xC89000, "triggers_2.bin", "Map_Triggers_Added", "trigger words, second area"),
    (0xC89000, 0xC8E0B0, "objects.bin", "Map_Objects",
     "per map: 8-byte header + 8-byte entity records"),
    (0xCCE270, 0xCCF000, "tile_graphics.bin", "Map_TileGraphicsLists",
     "4 pool addresses, 65 list pointers, run lists: which 8x8 tiles a map loads (C1:F413)"),
    (0xC67A80, 0xC67C80, "world_spots_1.bin", "Map_SpotsC00",
     "256 x 2 bytes, trigger ids $C00-$CFF (C1:E77B)"),
    (0xC67C80, 0xC67D40, "world_spots_2.bin", "Map_SpotsD00",
     "48 x 4 bytes, trigger ids $D00-$D7F (C1:E77B)"),
]


def lin(addr):
    return off(addr)


def w16(rom, o):
    return rom[o] | rom[o + 1] << 8


def hx(v, digits):
    return "$%0*X" % (digits, v)


def unhx(s, what, limit):
    if not isinstance(s, str) or not s.startswith("$"):
        raise ValueError("%s: expected a $hex number, got %r" % (what, s))
    v = int(s[1:], 16)
    if not 0 <= v <= limit:
        raise ValueError("%s: %s is out of range (max $%X)" % (what, s, limit))
    return v


def need(v, limit, what):
    if isinstance(v, bool):
        v = int(v)
    if not isinstance(v, int) or not 0 <= v <= limit:
        raise ValueError("%s: %r is out of range 0..%d" % (what, v, limit))
    return v


# ------------------------------------------------------------------ JSON, one record per line

def dump_doc(d):
    lines = ["{"]
    items = list(d.items())
    for k, (key, val) in enumerate(items):
        comma = "," if k < len(items) - 1 else ""
        if isinstance(val, list) and val:
            lines.append(' %s: [' % json.dumps(key))
            for j, it in enumerate(val):
                lines.append("  " + json.dumps(it) + ("," if j < len(val) - 1 else ""))
            lines.append(" ]" + comma)
        elif isinstance(val, dict) and val:
            lines.append(' %s: {' % json.dumps(key))
            sub = list(val.items())
            for j, (sk, sv) in enumerate(sub):
                lines.append("  %s: %s%s" % (json.dumps(sk), json.dumps(sv),
                                              "," if j < len(sub) - 1 else ""))
            lines.append(" }" + comma)
        else:
            lines.append(' %s: %s%s' % (json.dumps(key), json.dumps(val), comma))
    lines.append("}")
    return "\n".join(lines) + "\n"


def write_doc(path, d):
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(dump_doc(d))


def read_doc(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


# ------------------------------------------------------------------ action words

def action_text(v):
    """12-bit id handed to C1:E77B."""
    if v < 0x800:
        return "event " + hx(v, 3)
    if v < 0xC00:
        return "door " + hx(v & 0x3FF, 3)
    if v < 0xD00:
        return "spot " + hx(v & 0xFF, 2)
    if v < 0xD80:
        return "spot2 " + hx(v & 0x7F, 2)
    return "raw " + hx(v, 3)


def action_value(s, what):
    f = s.split()
    if len(f) != 2:
        raise ValueError("%s: expected `event $nnn`, `door $nnn`, `spot $nn`, `spot2 $nn` or "
                         "`raw $nnn`, got %r" % (what, s))
    kind, num = f
    if kind == "event":
        return unhx(num, what, 0x7FF)
    if kind == "door":
        return 0x800 | unhx(num, what, 0x3FF)
    if kind == "spot":
        return 0xC00 | unhx(num, what, 0xFF)
    if kind == "spot2":
        return 0xD00 | unhx(num, what, 0x7F)
    if kind == "raw":
        return unhx(num, what, 0xFFFF)
    raise ValueError("%s: unknown action %r" % (what, s))


def trigger_text(v):
    return action_text(v) if v < 0x1000 else "raw " + hx(v, 4)


# ------------------------------------------------------------------ map header

def header_fields(h):
    return {
        "tile_graphics": h[0] & 0x3F,
        "b0_bit6": bool(h[0] & 0x40),
        "animated_tiles": bool(h[0] & 0x80),
        "palette_set": h[1] & 0x7F,
        "palette_animation": bool(h[1] & 0x80),
        "tileset": h[2] & 0x3F,
        "layer1_second_set": bool(h[2] & 0x40),
        "layer2_second_set": bool(h[2] & 0x80),
        "shared_trigger_tiles": h[3] & 3,
        "entry_trigger": bool(h[3] & 4),
        "b3_bit3": bool(h[3] & 8),
        "b3_high": h[3] >> 4,
        "scroll_preset": h[4] & 0x1F,
        "remember_entry_door": bool(h[4] & 0x20),
        "b4_bit6": bool(h[4] & 0x40),
        "b4_bit7": bool(h[4] & 0x80),
        "display_settings": h[5] & 0x3F,
        "b5_high": h[5] >> 6,
        "b6": h[6],
        "npc_palette_set": h[7],
    }


def header_bytes(d, what):
    def g(key, limit):
        if key not in d:
            raise ValueError("%s: header field %s is missing" % (what, key))
        return need(d[key], limit, "%s header %s" % (what, key))
    return bytes((
        g("tile_graphics", 0x3F) | g("b0_bit6", 1) << 6 | g("animated_tiles", 1) << 7,
        g("palette_set", 0x7F) | g("palette_animation", 1) << 7,
        g("tileset", 0x3F) | g("layer1_second_set", 1) << 6 | g("layer2_second_set", 1) << 7,
        g("shared_trigger_tiles", 3) | g("entry_trigger", 1) << 2 | g("b3_bit3", 1) << 3
        | g("b3_high", 15) << 4,
        g("scroll_preset", 0x1F) | g("remember_entry_door", 1) << 5 | g("b4_bit6", 1) << 6
        | g("b4_bit7", 1) << 7,
        g("display_settings", 0x3F) | g("b5_high", 3) << 6,
        g("b6", 0xFF),
        g("npc_palette_set", 0xFF),
    ))


# ------------------------------------------------------------------ entities

def entity_fields(r):
    v = r[6] | r[7] << 8
    return {
        "type": hx(r[5], 2),
        "x": r[2] & 0x7F,
        "y": r[3] & 0x7F,
        "flag": hx(r[0], 2),
        "min": r[1] >> 4,
        "max": r[1] & 15,
        "spawn_offscreen": bool(r[2] & 0x80),
        "y_bit7": bool(r[3] & 0x80),
        "variant": r[4] & 7,
        "on_layer2": bool(r[4] & 8),
        "palette_slot": r[4] >> 4 & 3,
        "facing": r[4] >> 6,
        "action": action_text(v & 0xFFF),
        "interaction": v >> 12,
    }


def entity_bytes(d, what):
    def g(key, limit):
        if key not in d:
            raise ValueError("%s: field %s is missing" % (what, key))
        return need(d[key], limit, "%s %s" % (what, key))
    v = action_value(d["action"], what)
    if v > 0xFFF:
        raise ValueError("%s: action must fit in 12 bits" % what)
    v |= g("interaction", 15) << 12
    return bytes((
        unhx(d["flag"], what + " flag", 0xFF),
        g("min", 15) << 4 | g("max", 15),
        g("x", 0x7F) | g("spawn_offscreen", 1) << 7,
        g("y", 0x7F) | g("y_bit7", 1) << 7,
        g("variant", 7) | g("on_layer2", 1) << 3 | g("palette_slot", 3) << 4 | g("facing", 3) << 6,
        unhx(d["type"], what + " type", 0xFF),
        v & 0xFF, v >> 8,
    ))


# ------------------------------------------------------------------ frames

def parse_frames(data):
    """Frame list of one map -> list of dicts. Raises ValueError if it does not parse."""
    out = []
    p = 0
    while p < len(data):
        layer = 0
        if data[p] >= 0xFE:
            layer = 1 if data[p] == 0xFE else 2
            p += 1
        if p + 5 > len(data):
            raise ValueError("frame list ends inside a frame")
        f = data[p:p + 5]
        p += 5
        out.append({
            "layer": layer,
            "piece": hx(f[2] | (f[3] & 1) << 8 | (f[4] & 1) << 9, 3),
            "x": f[3] >> 1,
            "y": f[4] >> 1,
            "flag": hx(f[0], 2),
            "min": f[1] >> 4,
            "max": f[1] & 15,
        })
    return out


def frame_bytes(d, what):
    def g(key, limit):
        if key not in d:
            raise ValueError("%s: field %s is missing" % (what, key))
        return need(d[key], limit, "%s %s" % (what, key))
    layer = g("layer", 2)
    piece = unhx(d["piece"], what + " piece", 0x3FF)
    flag = unhx(d["flag"], what + " flag", 0xFD)
    out = bytearray()
    if layer:
        out.append(0xFE if layer == 1 else 0xFF)
    out += bytes((flag, g("min", 15) << 4 | g("max", 15), piece & 0xFF,
                  g("x", 0x7F) << 1 | piece >> 8 & 1, g("y", 0x7F) << 1 | piece >> 9))
    return bytes(out)


# ------------------------------------------------------------------ extract

def area_of(areas, addr):
    for k, (a0, a1) in enumerate(areas):
        if a0 <= addr <= a1:
            return k
    raise ValueError("address %06X is outside the data areas" % addr)


def split_lists(rom, table, areas, data_ends):
    """Pointer table -> (list of bytes per map, first map of the second area).

    A map's list runs to the next map's pointer; the last map of an area runs to the end
    of that area's data.
    """
    ptrs = [BANK | w16(rom, lin(table) + 2 * i) for i in range(NMAPS)]
    where = [area_of(areas, p) for p in ptrs]
    lists = []
    second = None
    for i in range(NMAPS):
        if where[i] == 1 and second is None:
            second = i
        if i + 1 < NMAPS and where[i + 1] == where[i]:
            end = ptrs[i + 1]
        else:
            end = data_ends[where[i]]
        if end < ptrs[i]:
            raise ValueError("map %03X: pointer table runs backwards" % i)
        lists.append(rom[lin(ptrs[i]):lin(end)])
    for k, (a0, a1) in enumerate(areas):
        first = [p for p, wh in zip(ptrs, where) if wh == k][0]
        if first != a0:
            raise ValueError("data area %d starts at %06X, expected %06X" % (k, first, a0))
    return lists, second


def data_end(rom, a0, a1):
    """End of data in an area whose unused part is $FF."""
    o = lin(a1 - 1) + 1
    lo = lin(a0)
    while o > lo and rom[o - 1] == 0xFF:
        o -= 1
    return BANK | (o & 0xFFFF)


def extract(rom, outdir, layout):
    """Write assets/maps/{maps,raw}/ and the table files. Returns a report dict."""
    os.makedirs(os.path.join(outdir, "maps"), exist_ok=True)
    os.makedirs(os.path.join(outdir, "raw"), exist_ok=True)
    rep = {}

    # triggers: an odd byte count cannot happen, the unused part of each area is $FF
    t_ends = []
    for a0, a1 in TRIG_AREAS:
        e = data_end(rom, a0, a1)
        t_ends.append(e + ((e - a0) & 1))
    trig, t_second = split_lists(rom, TRIG_PTR, TRIG_AREAS, t_ends)

    # frames: the data of an area ends where its last map's list starts (the last map of each
    # area has no frames; what follows is left over from an earlier build of the game)
    fp = [BANK | w16(rom, lin(FRAME_PTR) + 2 * i) for i in range(NMAPS)]
    f_where = [area_of(FRAME_AREAS, p) for p in fp]
    f_ends = [max(p for p, wh in zip(fp, f_where) if wh == k) for k in range(2)]
    frames, f_second = split_lists(rom, FRAME_PTR, FRAME_AREAS, f_ends)
    for k, (a0, a1) in enumerate(FRAME_AREAS):
        with open(os.path.join(outdir, "raw", "frames_tail_%d.bin" % (k + 1)), "wb") as f:
            f.write(rom[lin(f_ends[k]):lin(a1 - 1) + 1])
        rep["frames_tail_%d" % (k + 1)] = lin(a1 - 1) + 1 - lin(f_ends[k])

    # objects
    op = [w16(rom, lin(OBJ_PTR) + 2 * i) for i in range(NMAPS + 1)]
    obj_end = data_end(rom, *OBJ_AREA) & 0xFFFF
    pos = OBJ_AREA[0] & 0xFFFF
    counts = {"maps": 0, "headers": 0, "entities": 0, "triggers": 0, "frames": 0,
              "frames_raw": []}
    for i in range(NMAPS):
        d = {"map": hx(i, 3)}
        a = op[i]
        b = op[i + 1] if op[i + 1] != 0xFFFF else a
        if a != pos:
            raise ValueError("map %03X: object block at %04X, expected %04X" % (i, a, pos))
        if b == a:
            d["header"] = None
            d["entities"] = []
        else:
            if (b - a) % 8 or b - a < 8:
                raise ValueError("map %03X: object block of %d bytes" % (i, b - a))
            blk = rom[lin(BANK | a):lin(BANK | b)]
            d["header"] = header_fields(blk[:8])
            d["entities"] = [entity_fields(blk[e:e + 8]) for e in range(8, len(blk), 8)]
            counts["headers"] += 1
            counts["entities"] += len(d["entities"])
            pos = b
        t = trig[i]
        d["triggers"] = [trigger_text(w16(t, k)) for k in range(0, len(t), 2)]
        counts["triggers"] += len(d["triggers"])
        try:
            d["frames"] = parse_frames(frames[i])
            counts["frames"] += len(d["frames"])
        except ValueError:
            d["frames_raw"] = frames[i].hex()
            counts["frames_raw"].append(i)
        write_doc(os.path.join(outdir, "maps", "%03X.json" % i), d)
        counts["maps"] += 1
    if pos != obj_end:
        raise ValueError("object data ends at %04X, last block ends at %04X" % (obj_end, pos))
    rep.update(counts)
    layout["triggers_second_area_first_map"] = hx(t_second, 3)
    layout["frames_second_area_first_map"] = hx(f_second, 3)

    # doors
    o = lin(DOORS)
    doors = []
    for i in range(NDOORS):
        r = rom[o + 4 * i:o + 4 * i + 4]
        doors.append({
            "door": hx(i, 3),
            "map": hx(r[0] | (r[1] & 1) << 8, 3),
            "x": r[1] >> 1,
            "y": r[2] >> 1,
            "on_layer2": bool(r[2] & 1),
            "transition": r[3] & 0x1F,
            "facing": r[3] >> 5 & 3,
            "set_facing": bool(r[3] & 0x80),
        })
    write_doc(os.path.join(outdir, "doors.json"), {"doors": doors})

    # display settings
    o = lin(DISPLAY)
    disp = []
    for i in range(NDISPLAY):
        r = rom[o + 9 * i:o + 9 * i + 9]
        disp.append({"index": i, "mosaic": hx(r[0], 2), "main_screen": hx(r[1], 2),
                     "sub_screen": hx(r[2], 2), "color_math": hx(r[3], 2),
                     "b4": hx(r[4], 2), "b5": hx(r[5], 2), "b6": hx(r[6], 2),
                     "backdrop": hx(r[7] | r[8] << 8, 4)})
    write_doc(os.path.join(outdir, "display_settings.json"), {"display_settings": disp})

    # layer scroll presets
    o = lin(SCROLL)
    pres = [{"index": i, "modes": hx(rom[o + 4 * i], 2), "layer1": hx(rom[o + 4 * i + 1], 2),
             "layer2": hx(rom[o + 4 * i + 2], 2), "special": hx(rom[o + 4 * i + 3], 2)}
            for i in range(NSCROLL)]
    write_doc(os.path.join(outdir, "scroll_presets.json"), {"scroll_presets": pres})

    # NPC palette sets
    o = lin(NPCPAL)
    sets = [{"index": i, "palettes": [hx(b, 2) for b in rom[o + 4 * i:o + 4 * i + 4]]}
            for i in range(NNPCPAL)]
    write_doc(os.path.join(outdir, "npc_palette_sets.json"), {"npc_palette_sets": sets})

    # tile graphics run lists
    o = lin(TILEGFX)
    doc = {"bases": [hx(rom[o + 3 * i] | rom[o + 3 * i + 1] << 8 | rom[o + 3 * i + 2] << 16, 6)
                     for i in range(4)],
           "pad": hx(w16(rom, o + 12), 4)}
    ptrs = [w16(rom, lin(TILEGFX_PTR) + 2 * i) for i in range(NTILEGFX + 1)]
    if ptrs[0] != TILEGFX_DATA & 0xFFFF or any(b < a or (b - a) % 3 for a, b in zip(ptrs, ptrs[1:])):
        raise ValueError("tile graphics list pointers are not in order")
    for i in range(NTILEGFX):
        runs = []
        for a in range(ptrs[i], ptrs[i + 1], 3):
            oo = lin(0xCC0000 | a)
            v = w16(rom, oo)
            runs.append({"type": v >> 13, "tile": hx(v & 0x1FFF, 4), "count": rom[oo + 2] + 1})
        doc["%02X" % i] = runs
    if rom[lin(0xCC0000 | ptrs[-1]):lin(TILEGFX_END - 1) + 1].strip(b"\xFF"):
        raise ValueError("data behind the tile graphics lists")
    write_doc(os.path.join(outdir, "tile_graphics.json"), doc)

    # the two C6 tables
    o = lin(SPOTS)
    spots = [{"spot": hx(i, 2), "x": rom[o + 2 * i], "y": rom[o + 2 * i + 1]}
             for i in range(NSPOTS)]
    o = lin(SPOTS2)
    spots2 = [{"spot2": hx(i, 2), "x": rom[o + 4 * i], "y": rom[o + 4 * i + 1],
               "value": hx(w16(rom, o + 4 * i + 2), 4)} for i in range(NSPOTS2)]
    write_doc(os.path.join(outdir, "world_spots.json"), {"spots": spots, "spots2": spots2})
    return rep


# ------------------------------------------------------------------ build

def fit(blob, tail, room, what):
    """Data, then free space as $FF, then as much of the old tail as still fits at the end."""
    if len(blob) > room:
        raise ValueError("%s: %d bytes, room for %d" % (what, len(blob), room))
    free = room - len(blob)
    if free >= len(tail):
        return bytes(blob) + b"\xFF" * (free - len(tail)) + tail
    return bytes(blob) + tail[len(tail) - free:]


def build_lists(lists, areas, second, tails, what):
    """-> (pointer words, [area bytes])"""
    ptrs = []
    out = []
    for k, (a0, a1) in enumerate(areas):
        members = range(0, second) if k == 0 else range(second, NMAPS)
        blob = bytearray()
        for i in members:
            ptrs.append((a0 + len(blob)) & 0xFFFF)
            blob += lists[i]
        out.append(fit(blob, tails[k], lin(a1 - 1) + 1 - lin(a0), "%s area %d" % (what, k + 1)))
    return ptrs, out


def words_bytes(words):
    b = bytearray()
    for v in words:
        b += v.to_bytes(2, "little")
    return bytes(b)


def build(srcdir, layout):
    """-> {file name: bytes} for RANGES."""
    out = {}
    trig, frames, blocks = [], [], []
    for i in range(NMAPS):
        what = "map %03X" % i
        d = read_doc(os.path.join(srcdir, "maps", "%03X.json" % i))
        tb = bytearray()
        for k, s in enumerate(d.get("triggers", [])):
            f = s.split()
            if len(f) == 2 and f[0] == "raw":
                v = unhx(f[1], what + " trigger", 0xFFFF)
            else:
                v = action_value(s, "%s trigger %d" % (what, k))
            tb += v.to_bytes(2, "little")
        trig.append(bytes(tb))
        if "frames_raw" in d:
            frames.append(bytes.fromhex(d["frames_raw"]))
        else:
            fb = bytearray()
            for k, fr in enumerate(d.get("frames", [])):
                fb += frame_bytes(fr, "%s frame %d" % (what, k))
            frames.append(bytes(fb))
        if d.get("header") is None:
            if d.get("entities"):
                raise ValueError("%s: entities without a header (a map without a header uses "
                                 "the block of the next map)" % what)
            blocks.append(b"")
        else:
            blk = bytearray(header_bytes(d["header"], what))
            for k, e in enumerate(d.get("entities", [])):
                blk += entity_bytes(e, "%s entity %d" % (what, k))
            blocks.append(bytes(blk))

    t_second = unhx(layout["triggers_second_area_first_map"], "layout", NMAPS - 1)
    f_second = unhx(layout["frames_second_area_first_map"], "layout", NMAPS - 1)
    ptrs, areas = build_lists(trig, TRIG_AREAS, t_second, [b"", b""], "trigger")
    out["trigger_pointers.bin"] = words_bytes(ptrs)
    out["triggers_1.bin"], out["triggers_2.bin"] = areas
    tails = []
    for k in range(2):
        with open(os.path.join(srcdir, "raw", "frames_tail_%d.bin" % (k + 1)), "rb") as f:
            tails.append(f.read())
    ptrs, areas = build_lists(frames, FRAME_AREAS, f_second, tails, "frame")
    out["frame_pointers.bin"] = words_bytes(ptrs + [0xFFFF])
    out["frames_1.bin"], out["frames_2.bin"] = areas
    ptrs = []
    blob = bytearray()
    for i in range(NMAPS):
        ptrs.append((OBJ_AREA[0] + len(blob)) & 0xFFFF)
        blob += blocks[i]
    out["object_pointers.bin"] = words_bytes(ptrs + [0xFFFF] * 4)
    out["objects.bin"] = fit(blob, b"", lin(OBJ_AREA[1] - 1) + 1 - lin(OBJ_AREA[0]), "object data")

    doors = read_doc(os.path.join(srcdir, "doors.json"))["doors"]
    if len(doors) != NDOORS:
        raise ValueError("doors.json: %d records, must be %d" % (len(doors), NDOORS))
    b = bytearray()
    for i, d in enumerate(doors):
        what = "door %03X" % i
        m = unhx(d["map"], what + " map", NMAPS - 1)
        b += bytes((m & 0xFF, need(d["x"], 0x7F, what + " x") << 1 | m >> 8,
                    need(d["y"], 0x7F, what + " y") << 1 | need(d["on_layer2"], 1, what),
                    need(d["transition"], 0x1F, what + " transition")
                    | need(d["facing"], 3, what + " facing") << 5
                    | need(d["set_facing"], 1, what) << 7))
    out["doors.bin"] = bytes(b)

    disp = read_doc(os.path.join(srcdir, "display_settings.json"))["display_settings"]
    if len(disp) != NDISPLAY:
        raise ValueError("display_settings.json: %d records, must be %d" % (len(disp), NDISPLAY))
    b = bytearray()
    for i, d in enumerate(disp):
        what = "display setting %d" % i
        b += bytes(unhx(d[k], what + " " + k, 0xFF)
                   for k in ("mosaic", "main_screen", "sub_screen", "color_math", "b4", "b5", "b6"))
        b += unhx(d["backdrop"], what + " backdrop", 0xFFFF).to_bytes(2, "little")
    out["display_settings.bin"] = bytes(b)

    pres = read_doc(os.path.join(srcdir, "scroll_presets.json"))["scroll_presets"]
    if len(pres) != NSCROLL:
        raise ValueError("scroll_presets.json: %d records, must be %d" % (len(pres), NSCROLL))
    b = bytearray()
    for i, d in enumerate(pres):
        b += bytes(unhx(d[k], "scroll preset %d %s" % (i, k), 0xFF)
                   for k in ("modes", "layer1", "layer2", "special"))
    out["scroll_presets.bin"] = bytes(b)

    sets = read_doc(os.path.join(srcdir, "npc_palette_sets.json"))["npc_palette_sets"]
    if len(sets) != NNPCPAL:
        raise ValueError("npc_palette_sets.json: %d records, must be %d" % (len(sets), NNPCPAL))
    b = bytearray()
    for i, d in enumerate(sets):
        if len(d["palettes"]) != 4:
            raise ValueError("NPC palette set %d: must list 4 palettes" % i)
        b += bytes(unhx(p, "NPC palette set %d" % i, 0xFF) for p in d["palettes"])
    out["npc_palette_sets.bin"] = bytes(b)

    doc = read_doc(os.path.join(srcdir, "tile_graphics.json"))
    if len(doc["bases"]) != 4:
        raise ValueError("tile_graphics.json: must list 4 bases")
    b = bytearray()
    for x in doc["bases"]:
        b += unhx(x, "tile graphics base", 0xFFFFFF).to_bytes(3, "little")
    b += unhx(doc["pad"], "tile graphics pad", 0xFFFF).to_bytes(2, "little")
    lists = bytearray()
    ptrs = []
    for i in range(NTILEGFX):
        ptrs.append((TILEGFX_DATA + len(lists)) & 0xFFFF)
        for k, r in enumerate(doc["%02X" % i]):
            what = "tile graphics set %02X run %d" % (i, k)
            v = need(r["type"], 7, what + " type") << 13 | unhx(r["tile"], what + " tile", 0x1FFF)
            lists += v.to_bytes(2, "little") + bytes((need(r["count"], 256, what + " count") - 1 & 0xFF,))
            if r["count"] < 1:
                raise ValueError(what + ": count must be 1..256")
    ptrs.append((TILEGFX_DATA + len(lists)) & 0xFFFF)
    b += words_bytes(ptrs)
    out["tile_graphics.bin"] = fit(b + lists, b"", lin(TILEGFX_END - 1) + 1 - lin(TILEGFX),
                                   "tile graphics lists")

    doc = read_doc(os.path.join(srcdir, "world_spots.json"))
    if len(doc["spots"]) != NSPOTS or len(doc["spots2"]) != NSPOTS2:
        raise ValueError("world_spots.json: must hold %d spots and %d spots2" % (NSPOTS, NSPOTS2))
    b = bytearray()
    for i, d in enumerate(doc["spots"]):
        b += bytes((need(d["x"], 0xFF, "spot %d x" % i), need(d["y"], 0xFF, "spot %d y" % i)))
    out["world_spots_1.bin"] = bytes(b)
    b = bytearray()
    for i, d in enumerate(doc["spots2"]):
        b += bytes((need(d["x"], 0xFF, "spot2 %d x" % i), need(d["y"], 0xFF, "spot2 %d y" % i)))
        b += unhx(d["value"], "spot2 %d value" % i, 0xFFFF).to_bytes(2, "little")
    out["world_spots_2.bin"] = bytes(b)
    return out
