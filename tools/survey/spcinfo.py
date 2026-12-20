"""spcinfo.py ROM -- decode the SPC700 upload table used by the transfer routine at $C3:007E
(6 blocks: source pointers at $C3:0008, ARAM destinations at $C3:0014, each source has a 2-byte length prefix)."""
import sys
rom = open(sys.argv[1], "rb").read()
B = 0x30000
tot = 0
for i in range(6):
    src = rom[B + 8 + 2 * i] | (rom[B + 9 + 2 * i] << 8)
    dst = rom[B + 0x14 + 2 * i] | (rom[B + 0x15 + 2 * i] << 8)
    ln = rom[B + src] | (rom[B + src + 1] << 8)
    tot += ln + 2
    print("block %d: source $C3:%04X (file %06X) length %5d (0x%04X) -> ARAM $%04X..$%04X   first bytes: %s" % (
        i, src, B + src, ln, ln, dst, dst + ln - 1, rom[B + src + 2:B + src + 18].hex(" ")))
print("total uploaded at boot: %d bytes (+ length prefixes)" % (tot - 12))
print("C3:0000-002B:", rom[B:B + 0x2C].hex(" "))

# song table: 24-bit pointers at C3:3D39 .. C3:3DF8 (64 entries); each song has a 2-byte length prefix
songs = []
for i in range((0x3DF9 - 0x3D39) // 3):
    o = B + 0x3D39 + 3 * i
    p = rom[o] | (rom[o + 1] << 8) | (rom[o + 2] << 16)
    f = p & 0x1FFFFF
    ln = rom[f] | (rom[f + 1] << 8)
    songs.append((p, ln))
print("songs: %d entries; pointer range %06X..%06X; sum of length words %d bytes; last end %06X" % (
    len(songs), min(s[0] for s in songs), max(s[0] for s in songs), sum(s[1] + 2 for s in set(songs)),
    max(s[0] + s[1] + 2 for s in songs)))
# instrument BRR table: 24-bit pointers at C3:3DF9 .. C3:3E5B (33 entries); each sample has a 2-byte length prefix
ins = []
for i in range((0x3E5C - 0x3DF9) // 3):
    o = B + 0x3DF9 + 3 * i
    p = rom[o] | (rom[o + 1] << 8) | (rom[o + 2] << 16)
    f = p & 0x1FFFFF
    ln = rom[f] | (rom[f + 1] << 8)
    ins.append((p, ln))
print("instrument samples: %d entries; range %06X..%06X; sum of length words %d bytes; last end %06X; all lengths multiple of 9: %s" % (
    len(ins), min(s[0] for s in ins), max(s[0] for s in ins), sum(s[1] + 2 for s in set(ins)),
    max(s[0] + s[1] + 2 for s in ins), all(s[1] % 9 == 0 for s in ins)))
