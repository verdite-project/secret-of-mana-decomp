"""Secret of Mana sound data: extract to editable files, rebuild, verify.

    python tools/formats/sound/cli.py extract [--rom baserom.sfc] [--assets assets/sound] [--no-wav]
    python tools/formats/sound/cli.py build   [--build-dir build/sound] [--assets assets/sound]
    python tools/formats/sound/cli.py verify  [--build-dir build/sound] [--rom baserom.sfc]
    python tools/formats/sound/cli.py gen-driver [--rom baserom.sfc]

extract     cuts everything audio out of the ROM into assets/sound/ (gitignored): song and
            sound-effect sequences as text, samples as .brr (+ .wav preview), tables as text.
build       assembles the SPC700 driver from src/sound/spc/ and encodes assets/sound/ into
            the binaries listed in db/assets/sound.txt, under <build-dir>/assets/sound/.
            Quiet on success.  Only writes below <build-dir>, except on a fresh checkout:
            if the asset directory is missing or empty it is extracted from the ROM first
            (without .wav previews); an existing one is never changed.
verify      extracts into <build-dir>/verify/, builds from that copy, and compares every
            range of db/assets/sound.txt with the ROM.  Does not touch assets/.
gen-driver  maintenance: regenerates src/sound/spc/ from the ROM and
            tools/formats/sound/driver.map (see tools/spc700/gensrc.py).

The formats are described in docs/formats/sound.md.
"""
import argparse
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, HERE)
sys.path.append(os.path.join(ROOT, "tools"))

from snesdis.codec import brr      # noqa: E402
import layout as L   # noqa: E402
import seq      # noqa: E402

MANIFEST = os.path.join(ROOT, "db", "assets", "sound.txt")
DRIVER_SOURCE = os.path.join(ROOT, "src", "sound", "spc", "driver.s")
DRIVER_MAP = os.path.join(HERE, "driver.map")


class SoundError(Exception):
    pass


# ----------------------------------------------------------------------------------------
# small helpers

def word(data, o):
    return data[o] | (data[o + 1] << 8)


def le16(v):
    return bytes((v & 0xFF, (v >> 8) & 0xFF))


def write_text(path, lines):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")


def write_bin(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(data)


def read_rows(path):
    """Data lines of a table file: comments (;) and blank lines removed, split on blanks."""
    rows = []
    with open(path, "r", encoding="utf-8") as f:
        for no, raw in enumerate(f, 1):
            line = raw.split(";", 1)[0].strip()
            if line:
                rows.append(("%s:%d" % (os.path.basename(path), no), line.split()))
    return rows


def num(text, where):
    try:
        if text.startswith("$"):
            return int(text[1:], 16)
        if text.startswith("-$"):
            return -int(text[2:], 16)
        return int(text, 10)
    except ValueError:
        raise SoundError("%s: bad number %r" % (where, text)) from None


def keyvals(tokens, where):
    out = {}
    for t in tokens:
        if "=" not in t:
            raise SoundError("%s: expected key=value, got %r" % (where, t))
        k, v = t.split("=", 1)
        out[k] = v
    return out


def adsr_text(a1, a2):
    """ADSR1/ADSR2 register bytes -> text.  The decoded form needs the enable bit set."""
    if a1 & 0x80:
        return "adsr=%d,%d,%d,%d" % (a1 & 15, (a1 >> 4) & 7, a2 >> 5, a2 & 31)
    return "adsr_raw=$%02X,$%02X" % (a1, a2)


def adsr_bytes(kv, where):
    if "adsr" in kv:
        p = [num(x, where) for x in kv["adsr"].split(",")]
        if len(p) != 4 or not (0 <= p[0] <= 15 and 0 <= p[1] <= 7 and 0 <= p[2] <= 7 and 0 <= p[3] <= 31):
            raise SoundError("%s: adsr=attack(0-15),decay(0-7),sustain_level(0-7),sustain_rate(0-31)" % where)
        return bytes((0x80 | (p[1] << 4) | p[0], (p[2] << 5) | p[3]))
    if "adsr_raw" in kv:
        p = [num(x, where) for x in kv["adsr_raw"].split(",")]
        if len(p) != 2:
            raise SoundError("%s: adsr_raw=$xx,$yy" % where)
        return bytes(p)
    raise SoundError("%s: missing adsr=" % where)


def tuning_bytes(kv, where):
    p = [num(x, where) for x in kv.get("tuning", "").split(",") if x]
    if len(p) != 2 or not (-128 <= p[0] <= 127 and 0 <= p[1] <= 255):
        raise SoundError("%s: tuning=fine(-128..127),scale(0..255)" % where)
    return bytes((p[0] & 0xFF, p[1]))


def tuning_text(lo, hi):
    return "tuning=%d,%d" % (lo - 256 if lo >= 128 else lo, hi)


def tuning_ratio(lo, hi):
    """Frequency ratio the driver applies for these two bytes (see Note_CalcPitch)."""
    if lo >= 128:
        return lo / 256.0 * (1 + hi / 256.0)
    return 1 + lo / 256.0 * (1 + hi / 256.0)


# ----------------------------------------------------------------------------------------
# extract

def extract(rom, out, wav=True):
    def rd(addr, n):
        o = L.rom_offset(addr)
        return rom[o:o + n]

    def block(addr):
        """An upload block: length word + data."""
        n = word(rom, L.rom_offset(addr))
        return rd(addr + 2, n)

    driver = block(L.DRIVER)
    seq.check_lengths(driver[L.DRIVER_COMMAND_LENGTHS - L.ARAM_DRIVER:][:46])
    counts = {}

    # -- command macros and echo presets
    lines = ["; Sound command macros (C3:06C8).  A sound command $70+n sent by the game is replaced",
             "; by entry n: the four bytes are the command and its three operands ($1E00-$1E03).",
             "; n: command, operand 1, operand 2, operand 3"]
    d = rd(L.COMMAND_MACROS, 4 * L.MACRO_COUNT)
    for i in range(L.MACRO_COUNT):
        lines.append("%d: %s" % (i, ", ".join("$%02X" % b for b in d[4 * i:4 * i + 4])))
    write_text(os.path.join(out, "command_macros.txt"), lines)
    lines = ["; Echo presets (C3:0708), chosen by the low nibble of operand 2 of the play-song command.",
             "; n: echo delay (EDL, x16 ms), echo volume (EVOLL/EVOLR), feedback (EFB), FIR filter set (0-3)"]
    d = rd(L.ECHO_PRESETS, 4 * L.ECHO_COUNT)
    for i in range(L.ECHO_COUNT):
        lines.append("%d: %s" % (i, ", ".join("%d" % b for b in d[4 * i:4 * i + 4])))
    write_text(os.path.join(out, "echo_presets.txt"), lines)

    # -- static (sound-effect) samples: BRR block + directory + ADSR + tuning
    sbrr = block(L.SFX_BRR)
    sdir = block(L.SFX_DIR)
    sadsr = block(L.STATIC_ADSR)
    stune = block(L.STATIC_TUNING)
    if len(sdir) % 4 or len(sadsr) != 2 * L.STATIC_SLOTS or len(stune) != 2 * L.STATIC_SLOTS:
        raise SoundError("unexpected static table sizes")
    ndir = len(sdir) // 4
    starts = [word(sdir, 4 * i) for i in range(ndir)]
    if starts != sorted(starts) or starts[0] != L.ARAM_SFX_BRR:
        raise SoundError("static sample directory is not in address order")
    lines = ["; Instrument slots 0-%d: the samples uploaded once at boot (used by sound effects)." % (L.STATIC_SLOTS - 1),
             "; slot  file  loop=<bytes from sample start>  tuning=<fine>,<scale>  adsr=<attack>,<decay>,<sustain level>,<sustain rate>",
             "; A slot without a sample has '-' for the file (it still has tuning and ADSR entries)."]
    for i in range(L.STATIC_SLOTS):
        extra = "%s  %s" % (tuning_text(stune[2 * i], stune[2 * i + 1]), adsr_text(sadsr[2 * i], sadsr[2 * i + 1]))
        if i < ndir:
            end = starts[i + 1] if i + 1 < ndir else L.ARAM_SFX_BRR + len(sbrr)
            data = sbrr[starts[i] - L.ARAM_SFX_BRR:end - L.ARAM_SFX_BRR]
            name = "sample_%02d.brr" % i
            brr.check(data, name)
            write_bin(os.path.join(out, "sfx", name), data)
            if wav:
                brr.write_wav(os.path.join(out, "sfx", name[:-4] + ".wav"), data)
            lines.append("%-2d  %s  loop=%d  %s" % (i, name, word(sdir, 4 * i + 2) - starts[i], extra))
        else:
            lines.append("%-2d  -  %s" % (i, extra))
    write_text(os.path.join(out, "sfx", "samples.txt"), lines)
    counts["static samples"] = ndir

    # -- sound-effect sequences
    sq = block(L.SFX_SEQ)
    ptrs = [(word(sq, 4 * i), word(sq, 4 * i + 2)) for i in range(L.SFX_COUNT)]
    used = [i for i in range(L.SFX_COUNT) if ptrs[i][0] or ptrs[i][1]]
    firsts = [min(p for p in ptrs[i] if p) for i in used]
    if firsts != sorted(firsts) or firsts[0] != L.ARAM_SFX_SEQ + L.SFX_TABLE_SIZE:
        raise SoundError("sound-effect sequences are not in id order")
    end = len(sq)
    fill = sq[-1]
    while end > 0 and sq[end - 1] == fill:
        end -= 1
    # keep one terminator if the data itself ends in the fill value
    lines = ["; Sound-effect sequence block: uploaded to ARAM $%04X at boot." % L.ARAM_SFX_SEQ,
             "; 256 x 2 voice pointers followed by the sequences in the order listed here.",
             "; id  file            (ids not listed have no sequence)",
             "size %d" % len(sq),
             "fill $%02X" % fill]
    for k, i in enumerate(used):
        a = firsts[k]
        b = firsts[k + 1] if k + 1 < len(used) else L.ARAM_SFX_SEQ + end
        data = sq[a - L.ARAM_SFX_SEQ:b - L.ARAM_SFX_SEQ]
        entries = [p or None for p in ptrs[i]]
        header, body = seq.decode(data, a, entries, False, ["a", "b"])
        name = "sfx_%03d.txt" % i
        write_text(os.path.join(out, "sfx", name),
                   ["; sound effect %d ($%02X)" % (i, i), "voices: " + " ".join(header), ""] + body)
        lines.append("%-3d %s" % (i, name))
    write_text(os.path.join(out, "sfx", "index.txt"), lines)
    counts["sound effects"] = len(used)

    # -- instrument samples
    lines = ["; Instruments: the samples a song can load.  Numbers are 1-based (0 ends a song's list).",
             "; number  file  loop=<bytes from sample start>  tuning=<fine>,<scale>  adsr=<attack>,<decay>,<sustain level>,<sustain rate>"]
    cursor = L.SAMPLE_DATA
    for i in range(L.SAMPLE_COUNT):
        o = L.rom_offset(L.SAMPLE_POINTERS) + 3 * i
        p = rom[o] | (rom[o + 1] << 8) | (rom[o + 2] << 16)
        if p != cursor:
            raise SoundError("instrument %d is not stored where the previous one ends" % (i + 1))
        data = block(p)
        cursor = p + 2 + len(data)
        name = "inst_%02d.brr" % (i + 1)
        brr.check(data, name)
        write_bin(os.path.join(out, "samples", name), data)
        if wav:
            brr.write_wav(os.path.join(out, "samples", name[:-4] + ".wav"), data)
        lo, hi = rd(L.SAMPLE_TUNING + 2 * i, 2)
        a1, a2 = rd(L.SAMPLE_ADSR + 2 * i, 2)
        lines.append("%-2d  samples/%s  loop=%d  %s  %s   ; %d blocks, pitch x%.4f" % (
            i + 1, name, word(rom, L.rom_offset(L.SAMPLE_LOOPS) + 2 * i), tuning_text(lo, hi),
            adsr_text(a1, a2), len(data) // 9, tuning_ratio(lo, hi)))
    write_text(os.path.join(out, "instruments.txt"), lines)
    counts["instruments"] = L.SAMPLE_COUNT

    # -- songs
    song_at = {}
    ids = {}
    for i in range(L.SONG_COUNT):
        o = L.rom_offset(L.SONG_POINTERS) + 3 * i
        p = rom[o] | (rom[o + 1] << 8) | (rom[o + 2] << 16)
        ids.setdefault(p, []).append(i)
    order = sorted(ids)
    if order[0] != cursor:
        raise SoundError("song data does not follow the samples")
    file_of = {}
    for p in order:
        if p != cursor:
            raise SoundError("song at %06X is not stored where the previous one ends" % p)
        data = block(p)
        cursor = p + 2 + len(data)
        base = word(data, 0)
        tracks = [word(data, 2 + 2 * k) for k in range(8)]
        endp = word(data, 18)
        body = data[L.SONG_HEADER_SIZE:]
        if base != (p + 2 + L.SONG_HEADER_SIZE) & 0xFFFF or endp != (base + len(body)) & 0xFFFF:
            raise SoundError("song at %06X: header base/end words are not the ROM addresses" % p)
        entries = [None if t == endp else t for t in tracks]
        header, text = seq.decode(body, base, entries, True, ["track%d" % k for k in range(8)])
        name = "song_%02d.txt" % ids[p][0]
        for i in ids[p]:
            file_of[i] = name
        write_text(os.path.join(out, "songs", name),
                   ["; song %s" % ", ".join("%d ($%02X)" % (i, i) for i in ids[p]),
                    "tracks: " + " ".join(header), ""] + text)
        song_at[p] = name
    lines = ["; Songs.  One line per row of the song tables:",
             "; id  sequence file  instruments (numbers from instruments.txt, loaded to slots $20, $21, ...)",
             "; Ids past the last song (%d) only have an instrument row; their file is '-'." % (L.SONG_COUNT - 1)]
    for i in range(L.SONG_INSTRUMENT_ROWS):
        row = [word(rom, L.rom_offset(L.SONG_INSTRUMENTS) + 32 * i + 2 * k) for k in range(L.SONG_INSTRUMENT_SLOTS)]
        n = 0
        while n < len(row) and row[n]:
            n += 1
        if any(row[n:]):
            raise SoundError("song %d: instrument list has entries after the terminator" % i)
        lines.append("%-2d  %-12s  %s" % (i, file_of.get(i, "-"), " ".join("%d" % v for v in row[:n])))
    lines.append("")
    lines.append("; Order of the sequence files in the ROM.")
    for p in order:
        lines.append("order %s" % song_at[p])
    write_text(os.path.join(out, "songs", "index.txt"), lines)
    counts["songs"] = len(order)

    # -- what follows the last song
    tail = rom[L.rom_offset(cursor):L.rom_offset(L.SOUND_END - 1) + 1]
    fill = tail[-1]
    n = len(tail)
    while n > 0 and tail[n - 1] == fill:
        n -= 1
    lines = ["; Bytes between the end of the last song and the padding that fills the bank.",
             "; Nothing points here: it reads as the tail of an older, longer copy of the last song",
             "; in the ROM (its jumps target addresses inside that song).  Delete the .byte lines",
             "; to free the space.",
             "fill $%02X" % fill]
    for o in range(0, n, 16):
        lines.append(".byte " + ", ".join("$%02X" % b for b in tail[o:o + 16]))
    write_text(os.path.join(out, "songs", "trailing.txt"), lines)
    counts["stale bytes after the songs"] = n
    counts["padding bytes"] = len(tail) - n
    return counts


# ----------------------------------------------------------------------------------------
# build

def assemble_driver(source):
    from snesdis.spc700 import asm
    try:
        image, org, _symbols, _listing = asm.assemble(source)
    except asm.AsmError as e:
        raise SoundError("driver: %s" % e) from None
    if org != L.ARAM_DRIVER:
        raise SoundError("driver: .org is $%04X, the loader uploads it to $%04X" % (org or 0, L.ARAM_DRIVER))
    return image


def table4(path, count):
    out = bytearray()
    rows = read_rows(path)
    if len(rows) != count:
        raise SoundError("%s: %d entries, expected %d" % (os.path.basename(path), len(rows), count))
    for i, (where, toks) in enumerate(rows):
        text = " ".join(toks)
        head, _, rest = text.partition(":")
        if num(head.strip(), where) != i:
            raise SoundError("%s: entries must be numbered 0..%d in order" % (where, count - 1))
        vals = [num(v.strip(), where) for v in rest.split(",")]
        if len(vals) != 4 or any(not 0 <= v <= 255 for v in vals):
            raise SoundError("%s: expected four byte values" % where)
        out += bytes(vals)
    return bytes(out)


def read_file(path):
    try:
        with open(path, "rb") as f:
            return f.read()
    except OSError as e:
        raise SoundError(str(e)) from None


def read_seq(path):
    return read_file(path).decode("utf-8")


def build(assets, driver_source):
    """Encode everything.  Returns dict: output name -> bytes."""
    out = {}
    driver = assemble_driver(driver_source)
    seq.check_lengths(driver[L.DRIVER_COMMAND_LENGTHS - L.ARAM_DRIVER:][:46])
    out["driver.bin"] = le16(len(driver)) + driver
    out["command_macros.bin"] = table4(os.path.join(assets, "command_macros.txt"), L.MACRO_COUNT)
    out["echo_presets.bin"] = table4(os.path.join(assets, "echo_presets.txt"), L.ECHO_COUNT)

    # -- static samples
    rows = read_rows(os.path.join(assets, "sfx", "samples.txt"))
    if len(rows) != L.STATIC_SLOTS:
        raise SoundError("sfx/samples.txt: %d slots, the boot upload has %d" % (len(rows), L.STATIC_SLOTS))
    sbrr, sdir, sadsr, stune = bytearray(), bytearray(), bytearray(), bytearray()
    ended = False
    for i, (where, toks) in enumerate(rows):
        if num(toks[0], where) != i:
            raise SoundError("%s: slots must be numbered in order" % where)
        kv = keyvals(toks[2:], where)
        if toks[1] == "-":
            ended = True
        else:
            if ended:
                raise SoundError("%s: a slot with a sample follows one without" % where)
            data = read_file(os.path.join(assets, "sfx", toks[1]))
            brr.check(data, toks[1])
            start = L.ARAM_SFX_BRR + len(sbrr)
            sdir += le16(start) + le16(start + num(kv.get("loop", "0"), where))
            sbrr += data
        sadsr += adsr_bytes(kv, where)
        stune += tuning_bytes(kv, where)
    out["sfx_brr.bin"] = le16(len(sbrr)) + sbrr
    out["sfx_dir.bin"] = le16(len(sdir)) + sdir
    out["static_adsr.bin"] = le16(len(sadsr)) + sadsr
    out["static_tuning.bin"] = le16(len(stune)) + stune

    # -- sound-effect sequences
    size, fill = None, 0xFF
    table = bytearray(L.SFX_TABLE_SIZE)
    body = bytearray()
    last = -1
    for where, toks in read_rows(os.path.join(assets, "sfx", "index.txt")):
        if toks[0] == "size":
            size = num(toks[1], where)
            continue
        if toks[0] == "fill":
            fill = num(toks[1], where)
            continue
        i = num(toks[0], where)
        if not last < i < L.SFX_COUNT:
            raise SoundError("%s: ids must be ascending and below %d" % (where, L.SFX_COUNT))
        last = i
        base = L.ARAM_SFX_SEQ + L.SFX_TABLE_SIZE + len(body)
        data, addrs = seq.encode(read_seq(os.path.join(assets, "sfx", toks[1])), base, toks[1])
        if addrs is None or len(addrs) != 2:
            raise SoundError("%s: needs a 'voices: a b' line" % toks[1])
        for k in range(2):
            table[4 * i + 2 * k:4 * i + 2 * k + 2] = le16(addrs[k] or 0)
        body += data
    if size is None:
        raise SoundError("sfx/index.txt: missing 'size'")
    blockdata = bytes(table) + bytes(body)
    if len(blockdata) > size:
        raise SoundError("sound-effect sequences: %d bytes, the block holds %d" % (len(blockdata), size))
    blockdata += bytes([fill]) * (size - len(blockdata))
    out["sfx_seq.bin"] = le16(size) + blockdata

    # -- bulk data: instrument samples, then songs, then the trailing bytes
    bulk = bytearray()
    sptr, sloop, stun, sads = bytearray(), bytearray(), bytearray(), bytearray()
    rows = read_rows(os.path.join(assets, "instruments.txt"))
    if len(rows) != L.SAMPLE_COUNT:
        raise SoundError("instruments.txt: %d instruments, the tables hold %d" % (len(rows), L.SAMPLE_COUNT))
    for i, (where, toks) in enumerate(rows):
        if num(toks[0], where) != i + 1:
            raise SoundError("%s: instruments must be numbered from 1 in order" % where)
        kv = keyvals(toks[2:], where)
        data = read_file(os.path.join(assets, toks[1]))
        brr.check(data, toks[1])
        p = L.SAMPLE_DATA + len(bulk)
        sptr += bytes((p & 0xFF, (p >> 8) & 0xFF, p >> 16))
        bulk += le16(len(data)) + data
        sloop += le16(num(kv.get("loop", "0"), where))
        stun += tuning_bytes(kv, where)
        sads += adsr_bytes(kv, where)
    out["sample_pointers.bin"] = bytes(sptr)
    out["sample_loops.bin"] = bytes(sloop)
    out["sample_tuning.bin"] = bytes(stun)
    out["sample_adsr.bin"] = bytes(sads)

    rows = read_rows(os.path.join(assets, "songs", "index.txt"))
    files = {}
    inst = bytearray()
    order = []
    n = 0
    for where, toks in rows:
        if toks[0] == "order":
            order.append(toks[1])
            continue
        if num(toks[0], where) != n:
            raise SoundError("%s: song rows must be numbered from 0 in order" % where)
        row = [num(t, where) for t in toks[2:]]
        if len(row) > L.SONG_INSTRUMENT_SLOTS or any(not 1 <= v <= L.SAMPLE_COUNT for v in row):
            raise SoundError("%s: at most %d instruments, numbered 1..%d" % (
                where, L.SONG_INSTRUMENT_SLOTS, L.SAMPLE_COUNT))
        row += [0] * (L.SONG_INSTRUMENT_SLOTS - len(row))
        for v in row:
            inst += le16(v)
        if toks[1] != "-":
            if n >= L.SONG_COUNT:
                raise SoundError("%s: only ids 0..%d can have a sequence" % (where, L.SONG_COUNT - 1))
            files[n] = toks[1]
        elif n < L.SONG_COUNT:
            raise SoundError("%s: song %d needs a sequence file" % (where, n))
        n += 1
    if n != L.SONG_INSTRUMENT_ROWS:
        raise SoundError("songs/index.txt: %d rows, the table holds %d" % (n, L.SONG_INSTRUMENT_ROWS))
    out["song_instruments.bin"] = bytes(inst)
    if sorted(set(files.values())) != sorted(order) or len(set(order)) != len(order):
        raise SoundError("songs/index.txt: the 'order' lines must list every sequence file once")
    where_is = {}
    for name in order:
        p = L.SAMPLE_DATA + len(bulk)
        where_is[name] = p
        base = (p + 2 + L.SONG_HEADER_SIZE) & 0xFFFF
        data, addrs = seq.encode(read_seq(os.path.join(assets, "songs", name)), base, name)
        if addrs is None or len(addrs) != 8:
            raise SoundError("%s: needs a 'tracks:' line with 8 entries" % name)
        endp = (base + len(data)) & 0xFFFF
        head = le16(base) + b"".join(le16(endp if a is None else a) for a in addrs) + le16(endp)
        if len(head) + len(data) > 0xFFFF:
            raise SoundError("%s: song too long" % name)
        bulk += le16(len(head) + len(data)) + head + data
    ptrs = bytearray()
    for i in range(L.SONG_COUNT):
        p = where_is[files[i]]
        ptrs += bytes((p & 0xFF, (p >> 8) & 0xFF, p >> 16))
    out["song_pointers.bin"] = bytes(ptrs)

    fill = 0xFF
    for where, toks in read_rows(os.path.join(assets, "songs", "trailing.txt")):
        if toks[0] == "fill":
            fill = num(toks[1], where)
        elif toks[0] == ".byte":
            bulk += bytes(num(t.strip(), where) for t in " ".join(toks[1:]).split(","))
        else:
            raise SoundError("%s: expected fill or .byte" % where)
    room = L.SOUND_END - L.SAMPLE_DATA
    if len(bulk) > room:
        raise SoundError("samples and songs: %d bytes, %d available up to the end of bank $C5" % (len(bulk), room))
    bulk += bytes([fill]) * (room - len(bulk))
    a = L.SAMPLE_DATA
    while a < L.SOUND_END:
        b = min((a | 0xFFFF) + 1, L.SOUND_END)
        out["bulk_%02X.bin" % (a >> 16)] = bytes(bulk[a - L.SAMPLE_DATA:b - L.SAMPLE_DATA])
        a = b
    return out


def write_outputs(outputs, build_dir):
    d = os.path.join(build_dir, "assets", "sound")
    for name, data in outputs.items():
        write_bin(os.path.join(d, name), data)


# ----------------------------------------------------------------------------------------
# manifest / verify

def read_manifest():
    """db/assets/sound.txt -> list of (start address, end address, path with {build})."""
    out = []
    with open(MANIFEST, "r", encoding="utf-8") as f:
        for raw in f:
            line = raw.split("#", 1)[0].strip()
            if not line or line.startswith("!"):
                continue
            toks = line.split()
            start = int(toks[0].replace(":", "").lstrip("$"), 16)
            if toks[1].startswith("+"):
                end = start + num(toks[1][1:], MANIFEST)
            else:
                end = int(toks[1].replace(":", "").lstrip("$"), 16)
            out.append((start, end, toks[2]))
    return out


def verify(rom, build_dir, driver_source):
    root = os.path.join(build_dir, "verify")
    assets = os.path.join(root, "extracted")
    counts = extract(rom, assets, wav=False)
    outputs = build(assets, driver_source)
    write_outputs(outputs, root)
    ok = True
    total = 0
    seen = set()
    print("range                 bytes  result  file")
    for start, end, path in read_manifest():
        name = os.path.basename(path)
        seen.add(name)
        want = rom[L.rom_offset(start):L.rom_offset(end - 1) + 1]
        got = outputs.get(name)
        if got is None:
            res = "MISSING"
        elif got == want:
            res = "ok"
            total += len(want)
        else:
            n = next((i for i, (x, y) in enumerate(zip(got, want)) if x != y), min(len(got), len(want)))
            res = "MISMATCH at +$%X (built %d bytes)" % (n, len(got))
        ok = ok and res == "ok"
        print("%02X:%04X-%02X:%04X  %7d  %-6s  %s" % (start >> 16, start & 0xFFFF, (end - 1) >> 16,
                                                    (end - 1) & 0xFFFF, len(want), res, name))
    extra = sorted(set(outputs) - seen)
    if extra:
        ok = False
        print("built but not in the manifest: " + ", ".join(extra))
    print("extracted: " + ", ".join("%d %s" % (v, k) for k, v in counts.items()))
    print("%s: %d bytes identical to the ROM" % ("PASS" if ok else "FAIL", total))
    return ok


def gen_driver(rom):
    from snesdis.spc700 import gensrc
    n = word(rom, L.rom_offset(L.DRIVER))
    image = rom[L.rom_offset(L.DRIVER) + 2:L.rom_offset(L.DRIVER) + 2 + n]
    from snesdis.spc700 import asm
    try:
        mp = gensrc.Map(DRIVER_MAP)
        labels, locs = gensrc.write(image, mp, os.path.dirname(DRIVER_SOURCE), header=DRIVER_HEADER)
    except (gensrc.MapError, asm.AsmError) as e:
        raise SoundError("driver map: %s" % e) from None
    names = list(labels.values()) + list(locs.values())
    auto = [x for x in names if x.startswith(("sub_", "loc_", "data_"))]
    print("driver source written: %d global labels, %d locals, %d of them automatic" % (
        len(labels), len(locs), len(auto)))


DRIVER_HEADER = [
    "; Secret of Mana (USA) sound driver: the SPC700 program the game uploads to ARAM $0200.",
    ";",
    "; Assemble with  python tools/spc700/asm.py src/sound/spc/driver.s -o build/<name>/driver.bin",
    "; (tools/formats/sound/cli.py build does it and adds the length word the loader expects).",
    "; docs/formats/sound.md describes the memory map, the command protocol and the sequence",
    "; format.",
    "",
]


def ensure_assets(rom_path, assets):
    """build on a fresh checkout: if the asset directory does not exist (or is empty),
    extract it from the ROM first.  An existing directory is never touched.  The
    extraction goes to a private directory that is renamed into place, so two builds
    started at the same time cannot mix their files; the one that loses the rename
    discards its copy.  Silent, like the rest of build."""
    if os.path.isdir(assets) and os.listdir(assets):
        return
    try:
        with open(rom_path, "rb") as f:
            rom = f.read()
    except OSError as e:
        raise SoundError("%s is missing and the ROM cannot be read to extract it (%s)" % (assets, e)) from None
    tmp = "%s.tmp-%d" % (assets.rstrip("\\/"), os.getpid())
    shutil.rmtree(tmp, ignore_errors=True)
    os.makedirs(os.path.dirname(os.path.abspath(tmp)), exist_ok=True)
    try:
        extract(rom, tmp, wav=False)
        try:
            os.rmdir(assets)                # only succeeds on an empty directory
        except OSError:
            pass
        try:
            os.rename(tmp, assets)
        except OSError:
            if not (os.path.isdir(assets) and os.listdir(assets)):
                raise
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("command", choices=["extract", "build", "verify", "gen-driver"])
    ap.add_argument("--rom", default=os.path.join(ROOT, "baserom.sfc"))
    ap.add_argument("--assets", default=os.path.join(os.environ.get("SOM_ASSETS") or os.path.join(ROOT, "assets"), "sound"))
    ap.add_argument("--build-dir", default=os.path.join(ROOT, "build", "sound"))
    ap.add_argument("--driver", default=DRIVER_SOURCE, help="top-level driver source file")
    ap.add_argument("--no-wav", action="store_true", help="extract: skip the .wav previews")
    args = ap.parse_args()
    try:
        if args.command == "build":
            ensure_assets(args.rom, args.assets)
            write_outputs(build(args.assets, args.driver), args.build_dir)
            return
        with open(args.rom, "rb") as f:
            rom = f.read()
        if args.command == "extract":
            counts = extract(rom, args.assets, wav=not args.no_wav)
            print("extracted to %s: %s" % (args.assets, ", ".join("%d %s" % (v, k) for k, v in counts.items())))
        elif args.command == "verify":
            if not verify(rom, args.build_dir, args.driver):
                sys.exit(1)
        else:
            gen_driver(rom)
    except (SoundError, seq.SeqError, ValueError) as e:
        sys.exit("sound: %s" % e)


if __name__ == "__main__":
    main()
