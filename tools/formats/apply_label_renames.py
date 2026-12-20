"""Apply a label rename map to text files: whole identifiers only.

    python tools/formats/apply_label_renames.py MAP PATH... [--check] [--exclude GLOB ...]

MAP is a tab-separated file, one rename a line: `old<TAB>new[<TAB>anything]`; lines starting
with `#` and blank lines are ignored.  PATH is a file or a directory (searched recursively for
*.txt, *.md, *.inc, *.s, *.py, *.tsv).  An occurrence is replaced only when it is a whole
identifier: not preceded or followed by a letter, digit or `_` (so `data_C2D0A2` does not
touch `data_C2D0A20` or `Xdata_C2D0A2`).

Each file is read again immediately before it is written and written only when something
changed, so files that other agents edit at the same time lose nothing but a race of a few
milliseconds; run it when they have finished if you can.  Line endings and encoding (UTF-8)
are kept.

--check   write nothing; print the number of stale references per file and in total
          (exit status 1 when there are any).
--exclude GLOB   skip paths matching the glob (fnmatch on the path with `/` separators,
          e.g. `*/db/modules/object_4/*`); may be repeated.

Written for the codecnames rename (build/codecnames/renames.tsv: codec interior labels and
type-number labels); reusable for any later rename map.
"""

import argparse
import fnmatch
import os
import re
import sys

EXTS = (".txt", ".md", ".inc", ".s", ".py", ".tsv")


def load_map(path):
    renames = {}
    with open(path, encoding="utf-8") as f:
        for n, line in enumerate(f, 1):
            line = line.rstrip("\r\n")
            if not line.strip() or line.startswith("#"):
                continue
            cols = line.split("\t")
            if len(cols) < 2 or not cols[0] or not cols[1]:
                raise SystemExit("%s:%d: expected old<TAB>new" % (path, n))
            old, new = cols[0].strip(), cols[1].strip()
            if renames.get(old, new) != new:
                raise SystemExit("%s:%d: %s renamed twice (%s, %s)" % (path, n, old, renames[old], new))
            renames[old] = new
    return renames


def files_under(paths, excludes):
    for p in paths:
        if os.path.isdir(p):
            for dp, dn, fn in os.walk(p):
                dn.sort()
                for f in sorted(fn):
                    if f.endswith(EXTS):
                        yield os.path.join(dp, f)
        elif os.path.isfile(p):
            yield p
        else:
            sys.stderr.write("not found: %s\n" % p)


def excluded(path, excludes):
    q = os.path.abspath(path).replace("\\", "/")
    return any(fnmatch.fnmatch(q, g) or fnmatch.fnmatch(path.replace("\\", "/"), g) for g in excludes)


def main(argv):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("map")
    ap.add_argument("paths", nargs="+")
    ap.add_argument("--check", action="store_true", help="count stale references, write nothing")
    ap.add_argument("--exclude", action="append", default=[], metavar="GLOB")
    args = ap.parse_args(argv)
    renames = load_map(args.map)
    if not renames:
        return 0
    pat = re.compile(r"(?<![A-Za-z0-9_])(%s)(?![A-Za-z0-9_])"
                     % "|".join(re.escape(k) for k in sorted(renames, key=len, reverse=True)))
    total = nfiles = 0
    for path in files_under(args.paths, args.exclude):
        if excluded(path, args.exclude):
            continue
        try:
            with open(path, encoding="utf-8", newline="") as f:
                text = f.read()
        except UnicodeDecodeError:
            continue
        hits = len(pat.findall(text))
        if not hits:
            continue
        total += hits
        nfiles += 1
        if args.check:
            print("%5d  %s" % (hits, path))
            continue
        # re-read right before writing: another agent may have changed the file meanwhile
        with open(path, encoding="utf-8", newline="") as f:
            text = f.read()
        new, n = pat.subn(lambda m: renames[m.group(1)], text)
        if new != text:
            with open(path, "w", encoding="utf-8", newline="") as f:
                f.write(new)
        print("%5d  %s" % (n, path))
    print("%s: %d reference(s) in %d file(s)" % ("stale" if args.check else "replaced", total, nfiles))
    return 1 if args.check and total else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
