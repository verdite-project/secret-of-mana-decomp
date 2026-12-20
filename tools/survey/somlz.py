"""Secret of Mana LZ decompressor (routine at $C1:4C30), reimplemented from the disassembly.

Header: [0]=type t (0..5), [1]=?, [2..3]=decompressed size big-endian.
Stream: c<0x80 -> copy c+1 literal bytes;  c>=0x80 -> v=c&0x7F, len=(v>>(5-t))+3,
        dist=((v & (0x1F>>t))<<8 | next)+1, copy len bytes from dst-dist.
CLI: somlz.py ROM file_offset_hex [out.bin]
"""
import sys


def decompress(rom, off):
    t = rom[off]
    size = (rom[off + 2] << 8) | rom[off + 3]
    if t > 5:
        raise ValueError("bad type %d" % t)
    mask = 0x1F >> t
    shift = 5 - t
    out = bytearray()
    p = off + 4
    while len(out) < size:
        c = rom[p]; p += 1
        if c < 0x80:
            out += rom[p:p + c + 1]
            p += c + 1
        else:
            v = c & 0x7F
            ln = (v >> shift) + 3
            dist = (((v & mask) << 8) | rom[p]) + 1
            p += 1
            if dist > len(out):
                raise ValueError("bad distance at %X (out %d, dist %d)" % (p, len(out), dist))
            for _ in range(ln):
                out.append(out[-dist])
    return bytes(out), p - off


if __name__ == "__main__":
    rom = open(sys.argv[1], "rb").read()
    off = int(sys.argv[2], 16)
    data, used = decompress(rom, off)
    print("type %d, decompressed %d bytes from %d compressed (ends at file %06X)" % (rom[off], len(data), used, off + used))
    if len(sys.argv) > 3:
        open(sys.argv[3], "wb").write(data)
    for i in range(0, min(len(data), 0x60), 16):
        print("%04X: %s" % (i, data[i:i + 16].hex(" ")))
