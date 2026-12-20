"""Tile-layer piece codec (piece loader C0:CC72, token decoder C0:CD93).

A piece is a rectangle of 8-bit metatile numbers ($00-$BF):

    +0  (width-1) << 1 | f0          width 1..128
    +1  (height-1) << 1 | f1         height 1..128
    if f0 or f1: stamp definitions, each
        size byte (height-1) << 4 | (width-1), token stream, one byte >= $F8
        ($FF after the last definition, anything else >= $F8 = another follows)
    token stream of the piece itself

Three things live here:

* `GameDecoder` / `game_decode_piece`: the game's routine, operation for operation, including
  its 8-bit index arithmetic. Reference for what the console really does with a stream.
* `parse_piece`: the structural ("linear") decode used for the editable form. Cells are
  numbered row by row; a token refers to cells by distance in that order.
* `build_piece`: the compressor. It reproduces the choices of the original tool; see
  docs/formats/maps.md for how they were recovered.
"""

STRIDE = 0x80           # the layer buffers in bank 7F are 128 cells wide
STAMP = 0x100           # cell value STAMP + n in a base grid: "stamp n is placed here"
MAX_TILE = 0xBF


class Token:
    __slots__ = ("kind", "arg", "count", "size")

    def __init__(self, kind, arg, count, size):
        self.kind, self.arg, self.count, self.size = kind, arg, count, size

    def key(self):
        return (self.kind, self.arg, self.count)

    def __repr__(self):
        return "%s(%s)x%d" % (self.kind, self.arg, self.count)


# ---------------------------------------------------------------------------- game decoder

class GameDecoder:
    """Runs one token stream into `buf` (64 KB image of bank 7F) the way C0:CD93 does."""

    def __init__(self, src, pos, buf, base, w, h):
        self.src, self.pos, self.buf = src, pos, buf
        self.P, self.w, self.h = base, w, h
        self.x = 0
        self.placements = []          # (stamp number, address) from codes F8-FF
        self.done = False

    def fetch(self):
        b = self.src[self.pos]
        self.pos += 1
        return b

    def put(self, y, v):
        self.buf[(self.P + y) & 0xFFFF] = v

    def advance(self, y):
        y += 1
        if y >= self.w:
            y -= self.w
            self.P = (self.P + STRIDE) & 0xFFFF
            self.h -= 1
            if self.h == 0:
                self.done = True
        return y

    def run(self):
        buf, w = self.buf, self.w
        while not self.done:
            b = self.fetch()
            y = self.x
            if b < 0xC0:                                  # literal
                self.put(y, b)
                self.x = self.advance(y)
            elif b < 0xE0:                                # repeat the cell d back
                count = (b & 7) + 1
                d = ((b >> 3) & 3) + 1
                yy = self.x - d
                if yy >= 0:
                    v = buf[(self.P + yy) & 0xFFFF]
                else:
                    yy = (yy + w) & 0xFF
                    v = buf[(self.P - STRIDE + yy) & 0xFFFF]
                for _ in range(count):
                    self.put(y, v)
                    y = self.advance(y)
                    if self.done:
                        break
                self.x = y
            elif b < 0xE8:                                # copy from one or two rows up
                if b == 0xE0:
                    n = self.fetch()
                    count = (n & 0x7F) + 1
                    rows = 2 if n & 0x80 else 1
                else:
                    count = (b & 7) + 1
                    rows = 1
                S = (self.P - STRIDE * rows) & 0xFFFF
                for _ in range(count):
                    self.put(y, buf[(S + y) & 0xFFFF])
                    y += 1
                    if y >= w:
                        y -= w
                        S = (S + STRIDE) & 0xFFFF
                        self.P = (self.P + STRIDE) & 0xFFFF
                        self.h -= 1
                        if self.h == 0:
                            self.done = True
                            break
                self.x = y
            elif b < 0xF0:                                # copy from d cells back
                n = self.fetch()
                d = ((b & 7) << 1 | n >> 7) + 1
                count = (n & 0x7F) + 1
                S = self.P
                sy = self.x - d
                if sy < 0:
                    sy = (sy + w) & 0xFF
                    S = (S - STRIDE) & 0xFFFF
                for _ in range(count):
                    self.put(y, buf[(S + sy) & 0xFFFF])
                    sy += 1
                    if sy >= w:
                        sy -= w
                        S = (S + STRIDE) & 0xFFFF
                    y = self.advance(y)
                    if self.done:
                        break
                self.x = y
            elif b < 0xF8:                                # counting run
                if b == 0xF0:
                    n = self.fetch()
                    count = (n & 0x7F) + 1
                    step = -1 if n & 0x80 else 1
                else:
                    count = (b & 7) + 1
                    step = 1
                yy = (self.x - 1) & 0xFF
                v = buf[(self.P + yy) & 0xFFFF]
                if yy >= 0x80:
                    yy = (yy + w) & 0xFF
                    v = buf[(self.P - STRIDE + yy) & 0xFFFF]
                for _ in range(count):
                    v = (v + step) & 0xFF
                    self.put(y, v)
                    y = self.advance(y)
                    if self.done:
                        break
                self.x = y
            else:                                         # a stamp goes here
                lo = ((self.P & 0xFF) + self.x) & 0xFF    # 8-bit add, as in the game
                self.placements.append((b & 7, (self.P & 0xFF00) | lo))
                self.x = self.advance(y)
        return self.pos


def parse_header(src, pos):
    """-> (width, height, [(size byte, stream offset)], offset of the main stream)."""
    b0, b1 = src[pos], src[pos + 1]
    w, h = (b0 >> 1) + 1, (b1 >> 1) + 1
    pos += 2
    subs = []
    if (b0 | b1) & 1:
        while True:
            size = src[pos]
            pos += 1
            subs.append((size, pos))
            while src[pos] < 0xF8:
                pos += 1
            pos += 1
            if src[pos - 1] == 0xFF:
                break
    return w, h, subs, pos


def game_decode_piece(src, pos, buf, dest):
    """Decode the piece at src[pos:] into buf at address dest the way C0:CC72 does.
    Returns (end offset of the main stream, width, height)."""
    w, h, subs, mp = parse_header(src, pos)
    d = GameDecoder(src, mp, buf, dest, w, h)
    end = d.run()
    queue = list(d.placements)
    k = 0
    while k < len(queue):
        n, addr = queue[k]
        k += 1
        if n >= len(subs):
            raise ValueError("placement of undefined stamp %d" % n)
        size, so = subs[n]
        sd = GameDecoder(src, so, buf, addr, (size & 15) + 1, (size >> 4) + 1)
        sd.run()
        queue += sd.placements
    return end, w, h


# ---------------------------------------------------------------------------- linear decode

def decode_stream(src, pos, width, ncells, tokens=None):
    """Structural decode of one token stream: cells in row order, `width` cells per row.
    Returns (cells, end offset). A stamp placement becomes the cell value STAMP + n."""
    g = []
    while len(g) < ncells:
        start = pos
        b = src[pos]
        pos += 1
        c = len(g)
        if b < 0xC0:
            g.append(b)
            kind, arg, n = "lit", b, 1
        elif b < 0xE0:
            n = (b & 7) + 1
            d = ((b >> 3) & 3) + 1
            if c - d < 0:
                raise ValueError("repeat reaches before the stream start")
            g += [g[c - d]] * n
            kind, arg = "rep", d
        elif b < 0xE8:
            if b == 0xE0:
                m = src[pos]
                pos += 1
                n = (m & 0x7F) + 1
                rows = 2 if m & 0x80 else 1
            else:
                n = (b & 7) + 1
                rows = 1
            if c - width * rows < 0:
                raise ValueError("row copy reaches before the stream start")
            for _ in range(n):
                g.append(g[len(g) - width * rows])
            kind, arg = "up", rows
        elif b < 0xF0:
            m = src[pos]
            pos += 1
            d = ((b & 7) << 1 | m >> 7) + 1
            n = (m & 0x7F) + 1
            if c - d < 0:
                raise ValueError("copy reaches before the stream start")
            for _ in range(n):
                g.append(g[len(g) - d])
            kind, arg = "back", d
        elif b < 0xF8:
            if b == 0xF0:
                m = src[pos]
                pos += 1
                n = (m & 0x7F) + 1
                step = -1 if m & 0x80 else 1
            else:
                n = (b & 7) + 1
                step = 1
            if c < 1:
                raise ValueError("counting run at the stream start")
            for _ in range(n):
                g.append((g[-1] + step) & 0xFF)
            kind, arg = "seq", step
        else:
            g.append(STAMP + (b & 7))
            kind, arg, n = "stamp", b & 7, 1
        if tokens is not None:
            tokens.append(Token(kind, arg, n, pos - start))
    if len(g) != ncells:
        raise ValueError("token overruns the end of the piece by %d cells" % (len(g) - ncells))
    return g, pos


class Piece:
    """width, height, cells (row order, STAMP+n marks a placement), stamps [(w, h, cells)]."""

    def __init__(self, width, height, cells, stamps=()):
        self.width, self.height, self.cells = width, height, cells
        self.stamps = list(stamps)

    def flattened(self):
        """Cells with the stamps applied, clipped to the piece."""
        g = list(self.cells)
        w, h = self.width, self.height
        for i, v in enumerate(self.cells):
            if v >= STAMP:
                sw, sh, sc = self.stamps[v - STAMP]
                r0, c0 = divmod(i, w)
                for r in range(sh):
                    for c in range(sw):
                        if r0 + r < h and c0 + c < w:
                            g[(r0 + r) * w + c0 + c] = sc[r * sw + c]
        return g


def parse_piece(src, pos):
    """-> (Piece, end offset). The stamp streams are decoded with the piece width as row
    length, which is how the original tool wrote them (docs/formats/maps.md)."""
    w, h, subs, mp = parse_header(src, pos)
    stamps = []
    for size, so in subs:
        sw, sh = (size & 15) + 1, (size >> 4) + 1
        cells, end = decode_stream(src, so, w, sw * sh)
        if any(v >= STAMP for v in cells):
            raise ValueError("stamp inside a stamp")
        if src[end] < 0xF8:
            raise ValueError("stamp stream does not end at its terminator")
        stamps.append((sw, sh, cells))
    cells, end = decode_stream(src, mp, w, w * h)
    return Piece(w, h, cells, stamps), end


# ---------------------------------------------------------------------------- compressor

def encode_stream(g, width, safe_tail=False):
    """Compress cells (row order) the way the original tool did. `width` is the row length
    used for the two row-copy tokens and the upper limit of the copy distance."""
    n = len(g)
    # run of equal cells starting at i; runs of +1 / -1 steps starting at i
    same = [1] * (n + 1)
    inc = [1] * (n + 1)
    dec = [1] * (n + 1)
    for i in range(n - 2, -1, -1):
        a, b = g[i], g[i + 1]
        if a < STAMP and b < STAMP:
            if a == b:
                same[i] = same[i + 1] + 1
            if b == a + 1:
                inc[i] = inc[i + 1] + 1
            if b == a - 1:
                dec[i] = dec[i + 1] + 1
    # match[o][i]: number of cells from i on that equal the cell o before them
    back_d = [d for d in range(1, 17) if d <= width]
    match = {}
    for o in set([width, 2 * width] + back_d):
        m = [0] * (n + 1)
        for i in range(n - 1, o - 1, -1):
            if g[i] == g[i - o] and g[i] < STAMP:
                m[i] = m[i + 1] + 1
        match[o] = m
    cap = 120 if safe_tail else 128
    out = bytearray()
    i = 0
    while i < n:
        v = g[i]
        if v >= STAMP:
            out.append(0xF8 + (v - STAMP))
            i += 1
            continue
        if v > MAX_TILE:
            raise ValueError("tile number $%02X at cell %d is above $BF" % (v, i))
        best, kind, arg = 1, None, 0
        for d in (1, 2, 3, 4):                       # repeat, 1 byte
            if i - d >= 0 and g[i - d] == v:
                c = min(same[i], 8)
                if c > best:
                    best, kind, arg = c, "rep", d
        if i >= 1 and g[i - 1] < STAMP:              # counting runs
            if v == g[i - 1] + 1:
                c = min(inc[i], cap)
                if c > best:
                    best, kind, arg = c, "seq", 1
            elif v == g[i - 1] - 1:
                c = min(dec[i], cap)
                if c > best:
                    best, kind, arg = c, "seq", -1
        if i >= width:                               # row above, two rows above
            c = min(match[width][i], 128)
            if c > best:
                best, kind, arg = c, "up", 1
            if i >= 2 * width:
                c = min(match[2 * width][i], cap)
                if c > best:
                    best, kind, arg = c, "up", 2
        for d in back_d:                             # copy from d cells back
            if i >= d:
                c = min(match[d][i], cap)
                if c > best:
                    best, kind, arg = c, "back", d
        if kind is None:
            out.append(v)
            i += 1
        elif best == 2 and (kind == "back" or (kind == "seq" and arg < 0)):
            out.append(v)                            # a 2-byte token for 2 cells: two literals
            out.append(g[i + 1])
            i += 2
        else:
            c = best - 1
            if kind == "rep":
                out.append(0xC0 | (arg - 1) << 3 | c)
            elif kind == "seq":
                if arg > 0 and best <= 8:
                    out.append(0xF0 + c)
                else:
                    out += bytes((0xF0, (0x80 if arg < 0 else 0) | c))
            elif kind == "up":
                if arg == 1 and best <= 8:
                    out.append(0xE0 + c)
                else:
                    out += bytes((0xE0, (0x80 if arg == 2 else 0) | c))
            else:
                out += bytes((0xE8 | (arg - 1) >> 1, ((arg - 1) & 1) << 7 | c))
            i += best
    return bytes(out)


def build_piece(piece):
    """Piece -> bytes."""
    w, h = piece.width, piece.height
    if not (1 <= w <= 128 and 1 <= h <= 128):
        raise ValueError("piece size %dx%d out of range" % (w, h))
    if len(piece.cells) != w * h:
        raise ValueError("piece has %d cells, expected %d" % (len(piece.cells), w * h))
    if len(piece.stamps) > 8:
        raise ValueError("more than 8 stamps")
    for v in piece.cells:
        if v >= STAMP and v - STAMP >= len(piece.stamps):
            raise ValueError("placement of undefined stamp %d" % (v - STAMP))
    out = bytearray(((w - 1) << 1 | (1 if piece.stamps else 0), (h - 1) << 1))
    for k, (sw, sh, sc) in enumerate(piece.stamps):
        if not (1 <= sw <= 16 and 1 <= sh <= 16) or len(sc) != sw * sh:
            raise ValueError("stamp %d: bad size" % k)
        if any(v >= STAMP for v in sc):
            raise ValueError("stamp %d: a stamp cannot place another stamp" % k)
        out.append((sh - 1) << 4 | (sw - 1))
        body = encode_stream(sc, w, safe_tail=True)
        if any(b >= 0xF8 for b in body):
            raise ValueError("stamp %d: stream contains a byte >= $F8" % k)
        out += body
        out.append(0xFF if k == len(piece.stamps) - 1 else 0xFE)
    out += encode_stream(piece.cells, w)
    return bytes(out)


def game_view(data, row=2, col=0):
    """What the console's decoder makes of piece bytes when the piece is placed at
    (row, col) of an otherwise unset layer buffer: the piece rectangle after stamps.
    Cells that depend on buffer contents the piece did not write itself come back as
    values >= $100."""
    unset = 0x1000
    buf = [unset] * 0x10000
    base = row * STRIDE + col
    end, w, h = game_decode_piece(data, 0, buf, base)
    return [buf[base + r * STRIDE + c] for r in range(h) for c in range(w)]
