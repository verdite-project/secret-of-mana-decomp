"""The title picture at D2:E536: Huffman-coded 8x8 DCT blocks (decoder task 7E:968D of the
boot/title program).  Lossy, so the stored asset is the stream itself; this module models
the container exactly (where it ends) and decodes a preview.

Container (all found in the decoder, see docs/formats/graphics.md):

    +0      byte   start value of the luminance predictor
    +1      byte   N = number of internal tree nodes (the tree has N+1 leaves)
    +2      N x 2  child links of node k: two bytes c0, c1 (bit 0, bit 1).  The child is
                   node k + 1 + c; a result of 255 or more is leaf number k + 1 + c - 255
                   (builder 7E:A090: nodes are 4 bytes, the leaves start $3FC after the root)
    +2+2N   N+1    one value byte per leaf
    +3N+3   ...    bit stream, read as big-endian 16-bit words, most significant bit first

Symbols (7E:A1A7): $80+k = k+1 zero values, otherwise a signed 7-bit value.  The run state
carries over from one block to the next.

Values, in order:
    palette   3 passes (one per colour component) of 232 values, each a delta to the previous
              value of the pass (8-bit wrap)
    picture   12 rows of 16 macroblocks, bottom row first; a macroblock is 4 luminance
              blocks (top left, bottom left, bottom right, top right) and 2 colour blocks
              of 64 values in zig-zag order; the first value of a block is a delta to the
              previous block of the same component (8-bit)

The transform is an 8x8 Walsh-Hadamard transform (sequency order), not a cosine transform:
the decoder (7E:9AD4) only adds and subtracts.

The quantisation table is not in the stream: 64 bytes at 7E:5FCA of the program's data
segment (LZ blob C7:B480, offset $FCA), in row order.
"""
import os
import struct
import sys
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "lz"))

START = 0x12E536          # file offset of D2:E536
ZIGZAG = [0, 1, 8, 16, 9, 2, 3, 10, 17, 24, 32, 25, 18, 11, 4, 5, 12, 19, 26, 33, 40, 48, 41, 34, 27, 20, 13, 6, 7, 14, 21,
          28, 35, 42, 49, 56, 57, 50, 43, 36, 29, 22, 15, 23, 30, 37, 44, 51, 58, 59, 52, 45, 38, 31, 39, 46, 53, 60, 61,
          54, 47, 55, 62, 63]


class Reader:
    def __init__(self, rom, start=START):
        self.rom = rom
        n = rom[start + 1]
        self.nodes = [(rom[start + 2 + 2 * k], rom[start + 3 + 2 * k]) for k in range(n)]
        self.leaves = rom[start + 2 + 2 * n:start + 3 + 3 * n]
        self.n = n
        self.pos = self.stream = start + 3 * n + 3
        self.buf = 0
        self.bits = 0
        self.run = 0

    def symbol(self):
        k = 0
        while True:
            if self.bits == 0:
                self.buf = self.rom[self.pos] << 8 | self.rom[self.pos + 1]
                self.pos += 2
                self.bits = 16
            self.bits -= 1
            bit = (self.buf >> 15) & 1
            self.buf = (self.buf << 1) & 0xFFFF
            target = k + 1 + self.nodes[k][bit]
            if target >= 255:
                return self.leaves[target - 255]
            k = target

    def value(self):
        if self.run:
            self.run -= 1
            return 0
        s = self.symbol()
        if s & 0x80:
            self.run = s & 0x7F
            return 0
        return s - 0x80 if s & 0x40 else s


def parse(rom):
    """Decode every value.  Returns (palette [232 x (c0, c1, c2)], blocks, end offset)."""
    rd = Reader(rom)
    comps = []
    for _ in range(3):
        acc = 0
        vals = []
        for _ in range(232):
            acc = (acc + rd.value()) & 0xFF
            vals.append(acc)
        comps.append(vals)
    palette = list(zip(*comps))
    blocks = []
    dc = [rom[START], 0, 0]       # header byte 0 starts the luminance predictor (7E:A027)
    for _ in range(12 * 16):
        mb = []
        for comp in (0, 0, 0, 0, 1, 2):
            co = [0] * 64
            dc[comp] = (dc[comp] + rd.value() + 0x80) % 0x100 - 0x80      # only the low byte is used
            co[0] = dc[comp]
            for i in range(1, 64):
                co[ZIGZAG[i]] = rd.value()
            mb.append(co)
        blocks.append(mb)
    return palette, blocks, rd.pos, rd


def quant_table(rom):
    import somlz
    data, _, _ = somlz.decompress(rom, 0x07B480)
    return list(data[0xFCA:0xFCA + 64])


# Sign matrix of the transform (7E:9AD4): a sequency-ordered Walsh-Hadamard matrix.
_WALSH = ["++++++++", "++++----", "++----++", "++--++--", "+--++--+", "+--+-++-", "+-+--+-+", "+-+-+-+-"]
_SIGN = [[1 if c == "+" else -1 for c in row] for row in _WALSH]


def _s8(v):
    return (v + 0x80 & 0xFF) - 0x80


def _s16(v):
    return (v + 0x8000 & 0xFFFF) - 0x8000


def inverse_transform(co, q):
    """One block as the game computes it: dequantise (7E:9AA4, low byte of the value times
    the table byte), two passes of the 8-point Walsh-Hadamard matrix (7E:9AD4), the second
    one with rounding and an arithmetic shift by 3.  Returns 64 signed values in row order."""
    f = [_s16(_s8(co[i]) * q[i]) for i in range(64)]
    tmp = [0] * 64
    for c in range(8):
        for j in range(8):
            tmp[c * 8 + j] = _s16(sum(_SIGN[j][u] * f[u * 8 + c] for u in range(8)))
    out = [0] * 64
    for c in range(8):
        for j in range(8):
            out[c * 8 + j] = _s16(4 + sum(_SIGN[j][u] * tmp[u * 8 + c] for u in range(8))) >> 3
    return out


def _fit(comps):
    """Range fitting of 7E:9E3D: the three 6-bit components are processed blue, green, red;
    the worst out-of-range one sets a correction applied to all three."""
    worst = 0
    for a in reversed(comps):
        if a < 0 and a < worst:
            worst = a
        if a > 0x3F and a > worst:
            worst = a
    if worst == 0:
        return comps
    out = []
    if worst > 0x3F:
        d = worst - 0x3F
        for a in comps:
            out.append(a - d if a > 0x3F else min(a + d, 0x3F))
    else:
        for a in comps:
            out.append(a - worst if a < 0 else max(a + worst, 0))
    return out


# Luminance block of each quadrant [row][column]: the four blocks of a macroblock come in the
# order top left, bottom left, bottom right, top right (7E:9F74 pairs them with the colour
# quadrants +$00, +$80, +$90, +$10).
_QUADRANT = [[0, 3], [1, 2]]


def decode_rgb(rom, gain=1):
    """The picture before the game maps it to its 232-colour palette: 256x192 list of
    (r, g, b), each 0..31, following the game's integer arithmetic (7E:9DB6, 7E:9DF5,
    7E:9E3D).  The palette mapping (nearest-colour table at 7F:8000) is not reproduced."""
    palette, blocks, end, _ = parse(rom)
    q = quant_table(rom)
    w, h = 256, 192
    img = [(0, 0, 0)] * (w * h)
    for m, mb in enumerate(blocks):
        mx, my = (m % 16) * 16, (11 - m // 16) * 16       # rows come bottom to top
        ys = [inverse_transform(b, q) for b in mb[:4]]
        c1, c2 = inverse_transform(mb[4], q), inverse_transform(mb[5], q)
        for py in range(16):
            for px in range(16):
                yv = _s8(ys[_QUADRANT[py // 8][px // 8]][(py % 8) * 8 + px % 8] >> 2)
                i = (py // 2) * 8 + px // 2
                r = _s8(c2[i] >> 1)
                g = _s8(-((c2[i] >> 2) + (c1[i] >> 3)))
                b = _s8(c1[i] >> 1)
                comps = _fit([_s8(r + yv), _s8(g + yv), _s8(b + yv)])
                img[(my + py) * w + mx + px] = tuple(min(31, ((c & 0xFF) >> 1 & 31) * gain) for c in comps)
    return w, h, img, palette, end


def write_rgb_png(path, w, h, img):
    raw = bytearray()
    for y in range(h):
        raw.append(0)
        for px in img[y * w:(y + 1) * w]:
            raw += bytes(px)

    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF)
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b""))


def decode_to_png(rom, path, gain=1):
    w, h, img, palette, end = decode_rgb(rom, gain)
    write_rgb_png(path, w, h, img)
    return "picture %dx%d, stream D2:E536-D2:%04X (%d bytes), preview %s" % (w, h, end & 0xFFFF, end - START, path)


if __name__ == "__main__":
    rom = open(sys.argv[1], "rb").read()
    palette, blocks, end, rd = parse(rom)
    print("tree: %d nodes; stream starts D2:%04X; ends D2:%04X; bits left in last word %d; pending run %d" % (
        rd.n, rd.stream & 0xFFFF, end & 0xFFFF, rd.bits, rd.run))
