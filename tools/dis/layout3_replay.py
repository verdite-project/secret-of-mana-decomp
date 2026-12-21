"""Replay the layout3 placement pass (docs/handoff/layout3.md) on a newer main.

    git checkout <REF> -- tools/dis/layout3_replay.py tools/dis/layout3_docs.py \\
        tools/dis/layout3_renames.tsv docs/handoff/layout3.md
    python tools/dis/layout3_replay.py --spec-from <REF> [--build-dir build/layout3-replay]

<REF> is the branch or commit of the pass (layout/placement). Run it from the root of a clean
checkout of the newer main with baserom.sfc and tools/ext/ in place. It commits as it goes:

  1. spec     db/layout.txt from <REF>, merged three-way with main's (base: the main the pass
              started from, BASE below); stops on a conflict. Commits it with the files above.
  2. base     builds main as it is (MATCH required) and keeps its generated source for step 7.
  3. apply    tools/dis/relayout.py --check, then relayout.py, trace.py, reloc.py, layoutdoc.py.
  4. renames  tools/dis/layout3_renames.tsv through tools/formats/apply_label_renames.py on db/,
              docs/ (not docs/handoff/), tools/ and README.md; reports old names main no longer
              has and new names main already uses.
  5. docs     tools/dis/layout3_docs.py (files tables, text edits), layoutdoc.py.
  6. src      build --strict-assets --write-src (MATCH), lint; commit "Regenerate src from the database".
  7. gates    the label definitions of the generated source equal main's with the renames
              applied; --shift rotate; --mod; relayout.py --check; layoutdoc.py --check;
              codeclabels.py check; layout3_docs.py --check; the rename map --check.

--from-step N starts at step N (after fixing what stopped an earlier run by hand and committing).
Exit status 0 when every gate passed.
"""

import argparse
import collections
import glob
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BASE = "73067da"            # main when the pass was made: the base of the three-way merge of db/layout.txt
CARRIED = ["tools/dis/layout3_replay.py", "tools/dis/layout3_docs.py", "tools/dis/layout3_renames.tsv",
           "docs/handoff/layout3.md"]
TRAILER = "\n\nCo-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>\n"
PY = sys.executable


def run(cmd, ok=(0,), quiet=False):
    r = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True, encoding="utf-8", errors="replace")
    out = (r.stdout or "") + (r.stderr or "")
    if not quiet:
        tail = out.strip().splitlines()[-6:]
        print("  $ %s\n%s" % (" ".join(cmd), "\n".join("    " + l for l in tail)))
    if r.returncode not in ok:
        raise SystemExit("layout3_replay: stopped: %s exited %d" % (" ".join(cmd), r.returncode))
    return out


def git(*args, ok=(0,), quiet=True):
    return run(["git"] + list(args), ok=ok, quiet=quiet)


def commit(msg):
    git("add", "-A", "db", "docs", "tools", "README.md", "src")
    if git("status", "--porcelain").strip():
        os.makedirs(os.path.join(ROOT, "build"), exist_ok=True)
        path = os.path.join(ROOT, "build", "layout3-commit-msg.txt")
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(msg.rstrip("\n") + TRAILER)
        git("commit", "-q", "-F", path)
        print("  committed: %s" % msg.splitlines()[0])
    else:
        print("  nothing to commit for: %s" % msg.splitlines()[0])


def need(text, pattern, what):
    if not re.search(pattern, text):
        raise SystemExit("layout3_replay: stopped: %s" % what)


def labels_of(src):
    c = collections.Counter()
    for f in glob.glob(os.path.join(src, "**", "*.s"), recursive=True):
        with open(f, encoding="utf-8", errors="replace") as fh:
            for line in fh:
                m = re.match(r"^(@?[A-Za-z_][A-Za-z0-9_]*):", line)
                if m:
                    c[m.group(1)] += 1
    return c


def renames():
    out = {}
    with open(os.path.join(ROOT, "tools", "dis", "layout3_renames.tsv"), encoding="utf-8") as f:
        for line in f:
            if line.strip() and not line.startswith("#"):
                t = line.rstrip("\n").split("\t")
                out[t[0]] = t[1]
    return out


def db_names():
    names = set()
    for f in glob.glob(os.path.join(ROOT, "db", "**", "labels.txt"), recursive=True):
        with open(f, encoding="utf-8") as fh:
            for line in fh:
                t = line.split("#")[0].split()
                if len(t) >= 3:
                    names.add(t[2])
    return names


def step_spec(ref):
    print("1. spec")
    dirty = [l[3:].strip() for l in git("status", "--porcelain", "-uall").splitlines() if l.strip()]
    other = [p for p in dirty if p not in CARRIED]
    if other:
        raise SystemExit("layout3_replay: stopped: the tree has changes besides the carried files: %s" % other[:5])
    theirs = git("show", "%s:db/layout.txt" % ref)
    base = git("show", "%s:db/layout.txt" % BASE)
    ours_path = os.path.join(ROOT, "db", "layout.txt")
    with open(ours_path, encoding="utf-8") as f:
        ours = f.read()
    if ours == base:
        merged = theirs
        print("  db/layout.txt: main has not changed it since %s; taken from %s" % (BASE, ref))
    else:
        tmp = os.path.join(ROOT, "build", "layout3-merge")
        os.makedirs(tmp, exist_ok=True)
        for name, text in (("base", base), ("theirs", theirs)):
            with open(os.path.join(tmp, name), "w", encoding="utf-8", newline="\n") as f:
                f.write(text)
        r = subprocess.run(["git", "merge-file", "-p", ours_path, os.path.join(tmp, "base"), os.path.join(tmp, "theirs")],
                           cwd=ROOT, capture_output=True, text=True, encoding="utf-8")
        merged = r.stdout
        if r.returncode != 0:
            with open(ours_path, "w", encoding="utf-8", newline="\n") as f:
                f.write(merged)
            raise SystemExit("layout3_replay: stopped: db/layout.txt changed on main and the merge has %d "
                             "conflict(s); resolve the markers in db/layout.txt, commit, rerun with --from-step 2"
                             % r.returncode)
        print("  db/layout.txt: merged three-way with main's changes since %s" % BASE)
    with open(ours_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(merged)
    commit("Layout: place routines with their subsystem; give bosses its own directory\n\n"
           "db/layout.txt of the layout3 placement pass (docs/handoff/layout3.md), with its replay\n"
           "tools: tools/dis/layout3_replay.py, layout3_docs.py, layout3_renames.tsv.")


def step_base(bdir):
    print("2. base build")
    out = run([PY, "tools/build.py", "--build-dir", bdir + "/base", "--strict-assets"])
    need(out, r"MATCH", "main does not build to the original ROM")


def step_apply():
    print("3. apply")
    out = run([PY, "tools/dis/relayout.py", "--check"])
    need(out, r"label list identical", "relayout.py --check did not prove the label list")
    out = run([PY, "tools/dis/relayout.py"])
    need(out, r"label list identical", "relayout.py did not prove the label list")
    m = re.search(r"(\d+) source files in", out)
    if m and int(m.group(1)) > 255:
        print("  WARNING: %s source files: ld65 2.18 links at most 255 objects (docs/naming-guide.md)" % m.group(1))
    commit("Apply the layout: move the database (tools/dis/relayout.py)")
    run([PY, "tools/dis/trace.py"], ok=(0, 1))
    run([PY, "tools/dis/reloc.py"])
    run([PY, "tools/dis/layoutdoc.py"])
    commit("Apply the layout: trace, contexts, docs/layout.md")


def step_renames():
    print("4. renames")
    rn = renames()
    have = db_names()
    gone = sorted(o for o in rn if o not in have)
    taken = sorted(n for n in rn.values() if n in have)
    for o in gone:
        print("  NOTE: %s is not a label on this main (renamed or removed there): rename skipped" % o)
    for n in taken:
        print("  WARNING: %s already names a label on this main" % n)
    if taken:
        raise SystemExit("layout3_replay: stopped: new names collide; edit tools/dis/layout3_renames.tsv")
    excl = ["--exclude", "*docs/handoff/*", "--exclude", "*layout3_renames.tsv"]
    run([PY, "tools/formats/apply_label_renames.py", "tools/dis/layout3_renames.tsv", "db", "docs", "tools",
         "README.md"] + excl)
    commit("Rename routines whose prefix named the wrong subsystem\n\n"
           "tools/dis/layout3_renames.tsv (old, new, evidence) through tools/formats/apply_label_renames.py.")


def step_docs():
    print("5. docs")
    run([PY, "tools/dis/layout3_docs.py"], ok=(0, 1))
    run([PY, "tools/dis/layoutdoc.py"])
    commit("Docs: files tables, bosses directory, shop session, prefix rule (tools/dis/layout3_docs.py)")


def step_src(bdir):
    print("6. src")
    out = run([PY, "tools/build.py", "--build-dir", bdir + "/full", "--strict-assets", "--write-src"])
    need(out, r"MATCH", "the build after the pass is not byte-identical")
    out = run([PY, "tools/lint.py"], ok=(0, 1))
    need(out, r"lint: 0 error\(s\)", "lint reports errors")
    commit("Regenerate src from the database")


def step_gates(bdir):
    print("7. gates")
    failed = []
    before = labels_of(os.path.join(ROOT, bdir, "base", "src"))
    after = labels_of(os.path.join(ROOT, bdir, "full", "src"))
    rn = renames()
    expect = collections.Counter()
    for n, k in before.items():
        expect[rn.get(n, n)] += k
    used = sum(1 for o in rn if before.get(o))
    if expect == after:
        print("  label definitions: %d before, %d after, identical apart from %d renames" % (
            sum(before.values()), sum(after.values()), used))
    else:
        failed.append("label definitions")
        print("  label definitions DIFFER: missing %s, extra %s" % (
            sorted((expect - after).items())[:10], sorted((after - expect).items())[:10]))
    for name, cmd, pat in (
            ("rotate", [PY, "tools/build.py", "--build-dir", bdir + "/rot", "--shift", "rotate"], r"SHIFTED BUILD OK"),
            ("mod", [PY, "tools/build.py", "--build-dir", bdir + "/full", "--mod"], r"identical to baserom"),
            ("relayout --check", [PY, "tools/dis/relayout.py", "--check"], r"label list identical"),
            ("layoutdoc --check", [PY, "tools/dis/layoutdoc.py", "--check"], r"up to date"),
            ("codeclabels check", [PY, "tools/formats/codeclabels.py", "check"], r"up to date"),
            ("layout3_docs --check", [PY, "tools/dis/layout3_docs.py", "--check"], r"up to date"),
            ("renames --check", [PY, "tools/formats/apply_label_renames.py", "tools/dis/layout3_renames.tsv", "db",
                                 "docs", "tools", "README.md", "--exclude", "*docs/handoff/*", "--exclude",
                                 "*layout3_renames.tsv", "--check"], r"stale: 0 ")):
        out = run(cmd, ok=(0, 1, 2))
        if not re.search(pat, out):
            failed.append(name)
        if name == "relayout --check" and "nothing moved" not in out:
            failed.append("relayout --check moves something")
    print("layout3_replay: %s" % ("all gates passed" if not failed else "FAILED: " + ", ".join(failed)))
    return 1 if failed else 0


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--spec-from", required=True, help="branch or commit of the pass (layout/placement)")
    ap.add_argument("--build-dir", default="build/layout3-replay")
    ap.add_argument("--from-step", type=int, default=1)
    args = ap.parse_args()
    s = args.from_step
    if s <= 1:
        step_spec(args.spec_from)
    if s <= 2:
        step_base(args.build_dir)
    if s <= 3:
        step_apply()
    if s <= 4:
        step_renames()
    if s <= 5:
        step_docs()
    if s <= 6:
        step_src(args.build_dir)
    return step_gates(args.build_dir)


if __name__ == "__main__":
    sys.exit(main())
