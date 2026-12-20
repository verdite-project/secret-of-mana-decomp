"""rawfind.py ROM hexpattern [hexpattern...]  -- raw byte-pattern search over the ROM (?? = wildcard byte).
Prints SNES address and 12 bytes before / 8 after."""
import sys, re
rom = open(sys.argv[1], "rb").read()
for pat in sys.argv[2:]:
    toks = pat.split()
    rx = b"".join(b"." if t == "??" else re.escape(bytes([int(t, 16)])) for t in toks)
    hits = [m.start() for m in re.finditer(b"(?s)(?=" + rx + b")", rom)]
    print("pattern [%s]: %d hits" % (pat, len(hits)))
    for h in hits[:200]:
        print("  %06X: %s | %s | %s" % (0xC00000 | h, rom[max(0, h - 12):h].hex(" "), rom[h:h + len(toks)].hex(" "), rom[h + len(toks):h + len(toks) + 8].hex(" ")))
