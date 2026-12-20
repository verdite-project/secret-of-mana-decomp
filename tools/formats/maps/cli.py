"""Secret of Mana map data: extract, rebuild, verify.

    python tools/formats/maps/cli.py extract                      ROM -> assets/maps/
    python tools/formats/maps/cli.py build  [--build-dir build/x] assets/maps/ -> <build>/assets/maps/*.bin
    python tools/formats/maps/cli.py verify [--build-dir build/x] MATCH/MISMATCH per ROM range
    python tools/formats/maps/cli.py manifest                     rewrite db/assets/maps.txt
    python tools/formats/maps/cli.py selftest                     decoders against the game's own routines
    python tools/formats/maps/cli.py render MAP [--flags N=V,..] [--build-dir build/x]
                                                                  assemble one map's two layers as text
                                                                  (MAP and flag numbers N in hex)

Formats: docs/formats/maps.md. `build` is quiet on success and writes only under the build
directory, so several builds can run at once; on a fresh checkout it extracts assets/maps/
from the ROM first (files that are already there are never overwritten by `build`).
`verify` does the whole round trip from the ROM in a scratch directory under the build
directory (extract, build, compare) and, when the build directory holds built files, compares
those with the ROM too. Exit status 1 if anything mismatches.
"""
import json
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import maptables  # noqa: E402
import pieces  # noqa: E402
import tilesets  # noqa: E402
import worldmap  # noqa: E402
from common import ASSETS, ROM_PATH, ROOT, off, read_rom, word  # noqa: E402

MANIFEST = os.path.join(ROOT, "db", "assets", "maps.txt")
DONE = "layout.json"          # written last by extract
# if one of these is missing, assets/maps/ is not whole and `build` fills in what is missing
SENTINELS = [DONE, "doors.json", "world_spots.json", "tile_graphics.json",
             "scroll_presets.json", os.path.join("pieces", "index.txt"),
             os.path.join("tilesets", "properties.json"), os.path.join("world", "tilemap.txt"),
             os.path.join("raw", "world_tail.bin"), os.path.join("maps", "1FF.json")]


def assets_whole():
    return all(os.path.exists(os.path.join(ASSETS, s)) for s in SENTINELS)


def opt(argv, name, default=None):
    if name in argv:
        return argv[argv.index(name) + 1]
    return default


def build_root(argv):
    d = opt(argv, "--build-dir") or opt(argv, "--out")
    if d is None:
        d = os.path.join(ROOT, "build", "maps")
    if not os.path.isabs(d):
        d = os.path.join(ROOT, d)
    return d


def all_ranges():
    """(start, end, file name, label, note) of every ROM range this codec rebuilds."""
    out = []
    notes = {
        "pieces_CD.bin": "piece pointer table (C0:CC72) and compressed tile-layer pieces",
        "pieces_CE.bin": "compressed tile-layer pieces, continued",
        "pieces_CF.bin": "compressed tile-layer pieces, continued",
        "pieces_CC_low.bin": "compressed tile-layer pieces $300-$376",
        "pieces_CC_high.bin": "compressed tile-layer pieces $37F-$387",
        "tilesets_CB.bin": "tile properties, property numbers, pointers, compressed metatiles (C2:A000)",
        "tilesets_CC.bin": "compressed metatiles, continued",
        "tilesets_C8.bin": "compressed metatiles of the last two tilesets",
    }
    for start, end, fname, label in tilesets.RANGES + pieces.RANGES:
        out.append((start, end, fname, label, notes[fname]))
    out += maptables.RANGES
    out += worldmap.RANGES
    return sorted(out)


# ------------------------------------------------------------------ extract / build

def extract_to(rom, outdir):
    layout = {}
    rep = {}
    rep["pieces"] = pieces.extract(rom, os.path.join(outdir, "pieces"))
    rep["tilesets"] = tilesets.extract(rom, os.path.join(outdir, "tilesets"), layout)
    rep["tables"] = maptables.extract(rom, outdir, layout)
    rep["world"] = worldmap.extract(rom, outdir)
    with open(os.path.join(outdir, DONE), "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps(layout, indent=1) + "\n")
    return rep


def build_from(srcdir):
    with open(os.path.join(srcdir, DONE), encoding="utf-8") as f:
        layout = json.load(f)
    out = {}
    out.update(pieces.build(os.path.join(srcdir, "pieces")))
    out.update(tilesets.build(os.path.join(srcdir, "tilesets"), layout))
    out.update(maptables.build(srcdir, layout))
    out.update(worldmap.build(srcdir))
    return out


def fill_missing(rom):
    """Fresh checkout: put what is missing into assets/maps/ without touching existing files.

    The extract goes to a private directory first, so two builds started at the same time
    do not read each other's half-written files.
    """
    tmp = "%s.tmp-%d" % (ASSETS, os.getpid())
    shutil.rmtree(tmp, ignore_errors=True)
    extract_to(rom, tmp)
    try:
        if not os.path.exists(ASSETS):
            try:
                os.rename(tmp, ASSETS)
                return
            except OSError:
                pass                      # another build got there first
        done = None
        for base, dirs, files in os.walk(tmp):
            rel = os.path.relpath(base, tmp)
            os.makedirs(os.path.join(ASSETS, rel), exist_ok=True)
            for name in files:
                dst = os.path.join(ASSETS, rel, name)
                if rel == "." and name == DONE:
                    done = dst
                    continue
                if not os.path.exists(dst):
                    os.replace(os.path.join(base, name), dst)
        if done and not os.path.exists(done):
            os.replace(os.path.join(tmp, DONE), done)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def cmd_extract(argv):
    rom = read_rom()
    rep = extract_to(rom, ASSETS)
    p, t, m = rep["pieces"], rep["tilesets"], rep["tables"]
    print("pieces:   %d (%d bytes), %d empty slots, %d unused numbers; original stream kept for %d"
          % (p["pieces"], p["bytes"], p["empty"], p["none"], len(p["fallback"])))
    print("tilesets: %d (%d bytes); original stream kept for %d"
          % (t["tilesets"], t["bytes"], len(t["fallback"])))
    print("maps:     %d files, %d headers, %d entities, %d triggers, %d frames; raw frame lists: %d"
          % (m["maps"], m["headers"], m["entities"], m["triggers"], m["frames"],
             len(m["frames_raw"])))
    w = rep["world"]
    print("world:    %d rows of %d tiles (%d distinct rows, %d bytes)"
          % (w["rows"], worldmap.WIDTH, w["distinct"], w["bytes"]))
    return 0


def cmd_build(argv):
    out = os.path.join(build_root(argv), "assets", "maps")
    if not assets_whole():
        if not os.path.exists(ROM_PATH):
            sys.stderr.write("maps build: assets/maps/ is missing or incomplete and there is no "
                             "ROM at %s to extract it from\n" % os.path.relpath(ROM_PATH, ROOT))
            return 1
        fill_missing(read_rom())
    try:
        files = build_from(ASSETS)
    except (ValueError, KeyError, OSError) as e:
        sys.stderr.write("maps build: %s\n" % e)
        return 1
    os.makedirs(out, exist_ok=True)
    for name, data in files.items():
        with open(os.path.join(out, name), "wb") as f:
            f.write(data)
    return 0


def cmd_verify(argv):
    rom = read_rom()
    root = build_root(argv)
    scratch = os.path.join(root, "verify-%d" % os.getpid())
    shutil.rmtree(scratch, ignore_errors=True)
    try:
        rep = extract_to(rom, scratch)
        files = build_from(scratch)
    finally:
        shutil.rmtree(scratch, ignore_errors=True)
    built_dir = os.path.join(root, "assets", "maps")
    bad = 0
    total = 0
    for start, end, fname, label, note in all_ranges():
        s, e = off(start), off(end - 1) + 1
        orig = rom[s:e]
        mine = files[fname]
        status = "MATCH" if mine == orig else "MISMATCH"
        detail = ""
        if mine != orig:
            n = next((i for i in range(min(len(mine), len(orig))) if mine[i] != orig[i]),
                     min(len(mine), len(orig)))
            detail = "  first difference at +$%X (rebuilt %d bytes)" % (n, len(mine))
        built = os.path.join(built_dir, fname)
        if os.path.exists(built):
            with open(built, "rb") as f:
                same = f.read() == orig
            detail += "  built file %s" % ("MATCH" if same else "MISMATCH")
            if not same:
                status = "MISMATCH"
        if status != "MATCH":
            bad += 1
        else:
            total += e - s
        print("%-8s  %02X:%04X-%02X:%04X %6d  %-24s%s" % (
            status, start >> 16, start & 0xFFFF, (end - 1) >> 16, (end - 1) & 0xFFFF, e - s,
            fname, detail))
    n = len(all_ranges())
    print("%d of %d ranges rebuilt exactly, %d bytes; %d of %d pieces, %d of %d tilesets and "
          "%d of %d frame lists needed their original bytes kept"
          % (n - bad, n, total, len(rep["pieces"]["fallback"]), rep["pieces"]["pieces"],
             len(rep["tilesets"]["fallback"]), rep["tilesets"]["tilesets"],
             len(rep["tables"]["frames_raw"]), rep["tables"]["maps"]))
    return 1 if bad else 0


def cmd_manifest(argv):
    lines = [
        "# db/assets/maps.txt -- ROM ranges rebuilt by the map codec (tools/formats/maps/).",
        "# Written by `python tools/formats/maps/cli.py manifest`. Formats: docs/formats/maps.md.",
        "# Source: assets/maps/ (gitignored), written by `python tools/formats/maps/cli.py extract`;",
        "# the build step extracts it from the ROM first when it is missing.",
        "!build {python} tools/formats/maps/cli.py build --build-dir {build}",
        "# start    length     path of the built binary",
    ]
    head = len(lines)
    for start, end, fname, label, note in all_ranges():
        e = "+$%X" % (off(end - 1) + 1 - off(start))
        lines.append("%02X:%04X    %-9s  {build}/assets/maps/%-22s label=%-28s note=%s" % (
            start >> 16, start & 0xFFFF, e, fname, label, note))
    os.makedirs(os.path.dirname(MANIFEST), exist_ok=True)
    with open(MANIFEST, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print("wrote %s (%d ranges)" % (os.path.relpath(MANIFEST, ROOT), len(lines) - head))
    return 0


# ------------------------------------------------------------------ selftest

def cmd_selftest(argv):
    """Run the game's decoders in the 65816 interpreter and compare with the Python ones."""
    import random
    import cpu816
    import tilecodec as tc
    import tileset as ts
    rom = read_rom()
    bad = 0

    # tile-layer pieces: routine C0:CC72 writes piece `$00` at `$12` into bank 7F
    rnd = random.Random(1)
    states = pieces.slot_states(rom)
    last_of_area = {}
    for name, first, last, start, end in pieces.AREAS:
        nums = [n for n in range(first, last + 1) if states[n][0] != "none"]
        last_of_area[name] = states[nums[-1]][1]
    tested = 0
    for n in range(1, pieces.NPIECES):
        st, addr = states[n]
        if st != "piece" or addr in last_of_area.values():
            continue
        w, h, _, _ = tc.parse_header(rom, off(addr))
        for trial in range(2):
            init = bytes(rnd.randrange(256) for _ in range(0x10000))
            row = rnd.randrange(0, 128 - h + 1) if trial else 2
            col = rnd.randrange(0, 128 - w + 1) if trial else 0
            dest = row * 128 + col
            cpu = cpu816.CPU(rom)
            cpu.ram[0x10000:0x20000] = init
            for i in range(0xFF00, 0x10000):
                cpu.ram[0x10000 + i] = 0
            cpu.DB, cpu.D, cpu.P = 0x7F, 0, 0x30
            cpu.ram[0x00], cpu.ram[0x01] = n & 0xFF, n >> 8
            cpu.ram[0x12], cpu.ram[0x13] = dest & 0xFF, dest >> 8
            cpu.ram[0x16] = cpu.ram[0x17] = cpu.ram[0xB9] = 0
            cpu.ram[0x9C] = 1
            cpu.call(0xC0CC72)
            buf = list(init)
            tc.game_decode_piece(rom, off(addr), buf, dest)
            tested += 1
            if bytes(buf[:0xFF00]) != bytes(cpu.ram[0x10000:0x1FF00]):
                bad += 1
                print("piece %03X at row %d column %d: MISMATCH" % (n, row, col))
    print("pieces: %d decodes compared with C0:CC72, %d differ" % (tested, bad))

    # metatiles: routine C2:A069 unpacks tileset `$1C` & $3F; with bit 7 set and bit 6 clear
    # the first set goes to 7F:C000 (layer 1) and the second to 7F:C800 (layer 2)
    tbad = 0
    tested = 0
    for t in range(tilesets.NSETS):
        start, nxt = tilesets.pointer(rom, t), tilesets.pointer(rom, t + 1)
        if not start < nxt <= start + 0x4000:
            continue
        words, end = ts.decode(rom, start, tilesets.NWORDS)
        cpu = cpu816.CPU(rom)
        cpu.DB, cpu.D, cpu.P = 0x7F, 0, 0x30
        cpu.ram[0x1C] = t | 0x80
        cpu.call(0xC2A069)
        got = []
        for base in (0x1C000, 0x1C800):
            got += [cpu.ram[base + 2 * i] | cpu.ram[base + 2 * i + 1] << 8 for i in range(768)]
        tested += 1
        if got != words:
            tbad += 1
            print("tileset %d: MISMATCH" % t)
    print("tilesets: %d decodes compared with C2:A069, %d differ" % (tested, tbad))

    # world map rows: routine C0:99F3 (bank $00) unpacks row A through WMDATA with the
    # unpacker it expects at $0B00 (a copy of C0:9A60-9A90)
    wbad = 0
    for n in range(worldmap.NROWS):
        row, _ = worldmap.decode_row(rom, worldmap.row_offset(rom, n))
        cpu = cpu816.CPU(rom)
        cpu.ram[0x0B00:0x0B31] = rom[0x9A60:0x9A91]
        got = []
        addr = [0]

        def hook(c, reg, v, got=got, addr=addr):
            if reg == 0x2180:
                got.append((addr[0], v))
                addr[0] += 1
            elif 0x2181 <= reg <= 0x2183:
                sh = 8 * (reg - 0x2181)
                addr[0] = (addr[0] & ~(0xFF << sh)) | v << sh
        cpu.write_hook = hook
        cpu.DB, cpu.D, cpu.P = 0, 0, 0x00
        cpu.A = n
        cpu.call(0x0099F3)
        want = [(0x10000 | ((n << 9) & 0xFE00)) + i for i in range(worldmap.WIDTH)]
        if [a for a, v in got] != want or [v for a, v in got] != row:
            wbad += 1
            print("world map row %d: MISMATCH" % n)
    print("world map: %d rows compared with C0:99F3, %d differ" % (worldmap.NROWS, wbad))
    return 1 if bad or tbad or wbad else 0


# ------------------------------------------------------------------ render

def assemble(srcdir, m, flags):
    """Do what C0:CB90 does for map m.

    -> two layers as (cells, x, y, width, height): cells is a 128x128 list (None = never
    written); the origin is where the layer's marked frame sits and the size is that of the
    first piece drawn into the layer, as in the game.
    """
    d = maptables.read_doc(os.path.join(srcdir, "maps", "%03X.json" % m))
    layers = [[[None] * 0x4000, 0, 0, 0, 0], [[None] * 0x4000, 0, 0, 0, 0]]
    cur = 0
    for fr in d.get("frames", []):
        if fr["layer"]:
            cur = fr["layer"] - 1
            layers[cur][1], layers[cur][2] = fr["x"], fr["y"]
        v = flags.get(int(fr["flag"][1:], 16), 0)
        if not fr["min"] <= v <= fr["max"]:
            continue
        n = int(fr["piece"][1:], 16)
        with open(os.path.join(srcdir, "pieces", "%03X.json" % n), encoding="utf-8") as f:
            piece = pieces.piece_from_json(json.load(f))
        if not layers[cur][3]:
            layers[cur][3], layers[cur][4] = piece.width, piece.height
        cells = piece.flattened()
        for r in range(piece.height):
            for c in range(piece.width):
                o = ((fr["y"] + r) * 128 + fr["x"] + c) & 0x3FFF
                layers[cur][0][o] = cells[r * piece.width + c]
    return layers


def cmd_render(argv):
    m = int(argv[0].lstrip("$"), 16)
    flags = {}
    for item in (opt(argv, "--flags") or "").split(","):
        if item:
            k, v = item.split("=")
            flags[int(k, 16)] = int(v)
    if not assets_whole():
        fill_missing(read_rom())
    out = os.path.join(build_root(argv), "render")
    os.makedirs(out, exist_ok=True)
    for k, (cells, x0, y0, w, h) in enumerate(assemble(ASSETS, m, flags)):
        path = os.path.join(out, "%03X_layer%d.txt" % (m, k + 1))
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            for r in range(y0, y0 + h):
                row = [cells[(r * 128 + c) & 0x3FFF] for c in range(x0, x0 + w)]
                f.write(" ".join(".." if v is None else "%02X" % v for v in row) + "\n")
        print("%s  %d x %d at (%d, %d)" % (os.path.relpath(path, ROOT), w, h, x0, y0))
    return 0


COMMANDS = {"extract": cmd_extract, "build": cmd_build, "verify": cmd_verify,
            "manifest": cmd_manifest, "selftest": cmd_selftest, "render": cmd_render}

if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] not in COMMANDS:
        sys.stderr.write(__doc__)
        sys.exit(2)
    sys.exit(COMMANDS[sys.argv[1]](sys.argv[2:]))
