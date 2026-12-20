"""q.py -- ad-hoc queries on trace.pkl: q.py acc | diag NAME | bank"""
import sys, os, pickle, collections
d = pickle.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "trace.pkl"), "rb"))
cmd = sys.argv[1]
if cmd == "acc":
    for (pc, m, x, nb, bad, ov, fc) in d["accepted"]:
        if len(sys.argv) < 3 or bad or ov or fc:
            print("%06X m%d x%d  +%d bytes  bad %d overlap %d conflicts %d" % (pc, m, x, nb, bad, ov, fc))
elif cmd == "diag":
    c = collections.Counter(tuple(e) if isinstance(e, (list, tuple)) else e for e in d["diag"][sys.argv[2]])
    for e, n in sorted(c.items(), key=lambda kv: str(kv[0]))[:int(sys.argv[3]) if len(sys.argv) > 3 else 100]:
        print(n, ["%06X" % q if isinstance(q, int) else q for q in e] if isinstance(e, tuple) else "%06X" % e)
elif cmd == "bank":
    k = d["kind"]; tr = d["tier"]
    for b in range(32):
        t1 = sum(1 for o in range(b << 16, (b + 1) << 16) if k[o] and tr[o] == 1)
        t2 = sum(1 for o in range(b << 16, (b + 1) << 16) if k[o] and tr[o] == 2)
        t3 = sum(1 for o in range(b << 16, (b + 1) << 16) if k[o] and tr[o] == 3)
        if t1 + t2 + t3:
            print("%02X: tier1 %6d tier2 %6d tier3 %6d" % (0xC0 + b, t1, t2, t3))
if cmd == "kind":
    a = int(sys.argv[2], 16) & 0x1FFFFF
    n = int(sys.argv[3], 16)
    k = d["kind"]; tr = d["tier"]
    for o in range(a, a + n, 32):
        print("%06X: %s" % (0xC00000 | o, "".join(".Oo"[k[q]] if tr[q] != 2 else ".Pp"[k[q]] for q in range(o, o + 32))))
if cmd == "xref":
    a = int(sys.argv[2], 16) & 0x1FFFFF
    print("JSR from", ["%06X" % (0xC00000 | q) for q in d["jsr"].get(a, [])][:30])
    print("JSL from", ["%06X" % (0xC00000 | q) for q in d["jsl"].get(a, [])][:30])
    print("JMP from", ["%06X" % (0xC00000 | q) for q in d["jmp"].get(a, [])][:30])
    print("flags", d["iflags"].get(a), "func_tier", d["func_tier"].get(a))
if cmd == "map":
    k = d["kind"]; tr = d["tier"]
    try:
        cc = pickle.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "crosscheck.pkl"), "rb"))
        like = set()
        for (a, b, sc, calls) in cc["hits"]:
            like.update(range(a >> 8, ((b - 1) >> 8) + 1))
    except Exception:
        like = set()
    for b in [int(q, 16) & 0x1F for q in sys.argv[2:]]:
        print("bank %02X  (each char = 256 bytes; # >90%% code, + >50%%, - some, ? code-like but unreached, . none)" % (0xC0 + b))
        for row in range(0, 256, 64):
            s = ""
            for blk in range(row, row + 64):
                o = (b << 16) | (blk << 8)
                n = sum(1 for q in range(o, o + 256) if k[q])
                c = "#" if n > 230 else "+" if n > 128 else "-" if n else "."
                if c in ".-" and (o >> 8) in like:
                    c = "?"
                s += c
            print("  %04X: %s" % (row << 8, s))
if cmd == "gaps":
    k = d["kind"]
    lo = int(sys.argv[2], 16) & 0x1FFFFF; hi = int(sys.argv[3], 16) & 0x1FFFFF
    minlen = int(sys.argv[4]) if len(sys.argv) > 4 else 16
    o = lo
    while o < hi:
        if k[o] == 0:
            s = o
            while o < hi and k[o] == 0:
                o += 1
            if o - s >= minlen:
                print("gap %06X-%06X len %d" % (0xC00000 | s, 0xC00000 | o, o - s))
        else:
            o += 1
if cmd == "misc":
    print("ram_calls", {("%06X" % k): v for k, v in d["ram_calls"].items()})
    for name in ("jml_ram", "jmp_ind", "jml_ind", "ran_into_ram", "push_ret_trick", "rts_after_push", "plp_unknown", "bank_overrun"):
        v = d["diag"].get(name, [])
        s = sorted(set(tuple(e) if isinstance(e, (list, tuple)) else (e,) for e in v))
        print(name, len(s), [" ".join("%06X" % q for q in e) for e in s][:40])
    print("tables:", len(d["tables"]), "entries", sum(len(v[1]) for v in d["tables"].values()))
if cmd == "tables":
    for site, (tab, ents, call) in sorted(d["tables"].items()):
        if len(ents) >= (int(sys.argv[2]) if len(sys.argv) > 2 else 1):
            print("site %06X %s table %06X entries %3d distinct %3d  range %04X-%04X" % (0xC00000 | site, "JSR" if call else "JMP", tab, len(ents), len(set(ents)), min(e & 0xFFFF for e in ents), max(e & 0xFFFF for e in ents)))
