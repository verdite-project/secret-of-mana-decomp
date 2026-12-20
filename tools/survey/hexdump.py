"""hexdump.py ROM offset_hex length_hex  -- plain hex dump of a file range (file offsets)."""
import sys
rom = open(sys.argv[1], "rb").read()
o = int(sys.argv[2], 16)
n = int(sys.argv[3], 16)
for i in range(o, o + n, 16):
    row = rom[i:i + 16]
    print("%06X: %-48s %s" % (i, row.hex(" "), "".join(chr(c) if 32 <= c < 127 else "." for c in row)))
