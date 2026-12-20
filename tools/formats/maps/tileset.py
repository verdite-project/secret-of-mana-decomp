"""Metatile definitions ("16x16 tilesets"), loader C2:A000 / C2:A069.

A tileset is two sets of 192 metatiles. A metatile is four BG tilemap words (top-left,
top-right, bottom-left, bottom-right; vhopppcc cccccccc). Bits 6 and 7 of map header byte 2
pick which of the two sets layer 1 and layer 2 use.

The 1,536 words of a tileset are stored as one MSB-first bit stream of codes that change a
running 16-bit value (start 0); after every code the value is emitted:

    00                      same value
    01                      low byte + 1 (no carry into the high byte)
    10                      low byte - 1 (no borrow)
    1100 nnnnnn             value + n            (0..63)
    1101 nnnnnn             value - (64 - n)     (-64..-1)
    1110 0ppp nnnnnn        palette bits (10-12) = ppp, then value + n (n < 32) or
                            value - (64 - n) (n >= 32)
    1110 1fff nnnnnn        bits 13-15 = fff (priority, h-flip, v-flip), then the same
    1111 + 16 bits          value = the 16 bits

`decode` and `encode` are exact inverses on the ROM data; the encoder takes the first
shortest code in the order listed, which is what the original tool did.
"""


class BitReader:
    def __init__(self, src, pos):
        self.src, self.pos, self.bit = src, pos, 0

    def read(self, n):
        v = 0
        for _ in range(n):
            byte = self.src[self.pos]
            v = v << 1 | (byte >> (7 - self.bit)) & 1
            self.bit += 1
            if self.bit == 8:
                self.bit = 0
                self.pos += 1
        return v

    def end(self):
        """Offset of the first byte the stream does not touch."""
        return self.pos + (1 if self.bit else 0)


class BitWriter:
    def __init__(self):
        self.out = bytearray()
        self.acc = 0
        self.n = 0

    def write(self, v, n):
        for k in range(n - 1, -1, -1):
            self.acc = self.acc << 1 | (v >> k) & 1
            self.n += 1
            if self.n == 8:
                self.out.append(self.acc)
                self.acc = 0
                self.n = 0

    def finish(self):
        if self.n:
            self.out.append(self.acc << (8 - self.n))
            self.acc = 0
            self.n = 0
        return bytes(self.out)


def step(value, code, arg=0, extra=0):
    """Apply one code to the running value. code: 0 same, 1 inc, 2 dec, 3 add (arg = 6-bit
    field with sign in bit 6), 4 attribute (extra = 4 bits, arg = 6 bits), 5 raw."""
    if code == 0:
        return value
    if code == 1:
        return (value & 0xFF00) | ((value + 1) & 0xFF)
    if code == 2:
        return (value & 0xFF00) | ((value - 1) & 0xFF)
    if code == 3:
        return (value + arg) & 0xFFFF if arg < 64 else (value - (128 - arg)) & 0xFFFF
    if code == 4:
        if extra < 8:
            value = (value & 0xE3FF) | extra << 10
        else:
            value = (value & 0x1FFF) | (extra & 7) << 13
        return (value + arg) & 0xFFFF if arg < 32 else (value - (64 - arg)) & 0xFFFF
    return arg


def decode(src, pos, nwords=1536, codes=None):
    """-> (list of words, end offset)."""
    r = BitReader(src, pos)
    value = 0
    out = []
    while len(out) < nwords:
        c = r.read(2)
        if c == 3:
            s = r.read(2)
            if s < 2:
                arg = s << 6 | r.read(6)
                value = step(value, 3, arg)
                rec = (3, arg, 0)
            elif s == 2:
                extra = r.read(4)
                arg = r.read(6)
                value = step(value, 4, arg, extra)
                rec = (4, arg, extra)
            else:
                value = r.read(16)
                rec = (5, value, 0)
        else:
            value = step(value, c)
            rec = (c, 0, 0)
        out.append(value)
        if codes is not None:
            codes.append(rec)
    return out, r.end()


def choose(prev, value):
    """The code the original tool used to get from prev to value: (code, arg, extra)."""
    if value == prev:
        return (0, 0, 0)
    if value == step(prev, 1):
        return (1, 0, 0)
    if value == step(prev, 2):
        return (2, 0, 0)
    d = (value - prev) & 0xFFFF
    if d < 64:
        return (3, d, 0)
    if d >= 0x10000 - 64:
        return (3, 64 + (d - (0x10000 - 64)), 0)
    for extra in list(range(8)) + list(range(8, 16)):
        if extra < 8:
            base = (prev & 0xE3FF) | extra << 10
        else:
            base = (prev & 0x1FFF) | (extra & 7) << 13
        d = (value - base) & 0xFFFF
        if d < 32:
            return (4, d, extra)
        if d >= 0x10000 - 32:
            return (4, 32 + (d - (0x10000 - 32)), extra)
    return (5, value, 0)


def encode(words, codes=None):
    w = BitWriter()
    prev = 0
    for k, value in enumerate(words):
        code, arg, extra = codes[k] if codes is not None else choose(prev, value)
        if code < 3:
            w.write(code, 2)
        elif code == 3:
            w.write(0b11, 2)
            w.write(arg >> 6, 2)
            w.write(arg & 63, 6)
        elif code == 4:
            w.write(0b1110, 4)
            w.write(extra, 4)
            w.write(arg, 6)
        else:
            w.write(0b1111, 4)
            w.write(value, 16)
        prev = value
    return w.finish()
