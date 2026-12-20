"""Secret of Mana LZ codec (decompressor routine at $C1:4C30). See docs/formats/lz.md.

Stream layout
    +0  type t, 0..5            (selects the length/distance split of a back-reference)
    +1  unused by the game      (always 00 in the ROM)
    +2  decompressed size, big-endian 16 bit
    +4  tokens until `size` bytes have been written:
          c < $80 : copy c+1 literal bytes (1..128)
          c >= $80: v = c & $7F, next byte n
                    length   = (v >> (5-t)) + 3
                    distance = ((v & ($1F >> t)) << 8 | n) + 1
                    copy `length` bytes from `distance` bytes back, byte by byte

The compressor reproduces the two parsers found in the ROM bit-exactly:
    greedy: at every position take the longest match (ties: the nearest), minimum 3.
    lazy  : the same, but if the longest match at position+1 is strictly longer than the
            one at the current position, emit the current byte as a literal instead.
The type is the one that gives the smallest stream, the lowest type winning ties.
"""

HEADER = 4
MIN_MATCH = 3
MAX_LITERAL = 128
TYPES = range(6)


def limits(t):
    """(max match length, max distance) for type t."""
    return (0x7F >> (5 - t)) + MIN_MATCH, (((0x1F >> t) << 8) | 0xFF) + 1


def decompress(buf, off=0):
    """Decode the blob at buf[off:]. Returns (data, compressed_length, type).

    Mirrors the game routine: tokens are read until the output reaches the size in the
    header (the game checks `dst >= end` before each token; no stream in the ROM overshoots).
    """
    t = buf[off]
    if t > 5:
        raise ValueError("LZ type %d out of range" % t)
    size = (buf[off + 2] << 8) | buf[off + 3]
    shift = 5 - t
    mask = 0x1F >> t
    out = bytearray()
    p = off + HEADER
    while len(out) < size:
        c = buf[p]
        p += 1
        if c < 0x80:
            out += buf[p:p + c + 1]
            p += c + 1
        else:
            v = c & 0x7F
            length = (v >> shift) + MIN_MATCH
            dist = (((v & mask) << 8) | buf[p]) + 1
            p += 1
            if dist > len(out):
                raise ValueError("LZ distance %d reaches before the output start at +%X" % (dist, p - off))
            for _ in range(length):
                out.append(out[-dist])
    if len(out) != size:
        raise ValueError("LZ stream overshoots its size (%d > %d)" % (len(out), size))
    return bytes(out), p - off, t


class _Matcher:
    """Longest previous match at each position, nearest candidate winning ties.

    Candidates are chained by their first three bytes, newest first, so the first
    candidate that reaches a given length is the nearest one with that length.
    """

    def __init__(self, data, t):
        self.data = data
        self.n = len(data)
        self.maxlen, self.maxdist = limits(t)
        self.head = {}
        self.prev = [-1] * self.n
        self.inserted = 0
        self.cache = {}

    def _insert_upto(self, pos):
        data, head, prev = self.data, self.head, self.prev
        i = self.inserted
        last = min(pos, self.n - 2)
        while i < last:
            key = data[i:i + 3]
            prev[i] = head.get(key, -1)
            head[key] = i
            i += 1
        self.inserted = max(self.inserted, i)

    def longest(self, pos):
        """(length, distance) of the longest match starting at pos; length 0 if none >= 3."""
        hit = self.cache.get(pos)
        if hit is not None:
            return hit
        data, n = self.data, self.n
        best, bdist = 0, 0
        if pos + MIN_MATCH <= n:
            self._insert_upto(pos)
            limit = min(self.maxlen, n - pos)
            lowest = pos - self.maxdist
            cand = self.head.get(data[pos:pos + 3], -1)
            # positions >= pos may already be chained (lazy look-ahead); skip them
            while cand >= pos:
                cand = self.prev[cand]
            while cand >= 0 and cand >= lowest:
                length = 3
                while length < limit and data[cand + length] == data[pos + length]:
                    length += 1
                if length > best:
                    best, bdist = length, pos - cand
                    if length == limit:
                        break
                cand = self.prev[cand]
        self.cache[pos] = (best, bdist)
        return best, bdist


def parse(data, t, lazy):
    """Tokenise `data` for type t. Returns a list of ('L', start, count) / ('M', length, distance)."""
    m = _Matcher(data, t)
    n = len(data)
    toks = []
    pos = 0
    run_start = -1
    while pos < n:
        length, dist = m.longest(pos)
        if length >= MIN_MATCH and not (lazy and pos + 1 < n and m.longest(pos + 1)[0] > length):
            run_start = -1
            toks.append(("M", length, dist))
            pos += length
            continue
        if run_start < 0 or pos - run_start == MAX_LITERAL:
            run_start = pos
            toks.append(["L", pos, 0])
        toks[-1][2] += 1
        pos += 1
    return toks


def encode(data, t, toks):
    out = bytearray([t, 0, (len(data) >> 8) & 0xFF, len(data) & 0xFF])
    shift = 5 - t
    for tok in toks:
        if tok[0] == "L":
            out.append(tok[2] - 1)
            out += data[tok[1]:tok[1] + tok[2]]
        else:
            d = tok[2] - 1
            out.append(0x80 | ((tok[1] - MIN_MATCH) << shift) | (d >> 8))
            out.append(d & 0xFF)
    return bytes(out)


def compress(data, lazy, t=None):
    """Compress `data` (at most 65,535 bytes). lazy=False/True selects the parser.

    With t=None every type is tried and the smallest stream is kept (lowest type on a tie),
    which is what the original tool did for all 22 blobs in the ROM.
    """
    data = bytes(data)
    if len(data) > 0xFFFF:
        raise ValueError("LZ input too large (%d bytes)" % len(data))
    best = None
    for tt in (TYPES if t is None else (t,)):
        cand = encode(data, tt, parse(data, tt, lazy))
        if best is None or len(cand) < len(best):
            best = cand
    return best
