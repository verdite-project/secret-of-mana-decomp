"""Modified builds: `python tools/build.py --mod` (docs/modding.md).

The default build accepts a codec's output only when it is byte-identical to the ROM range it
replaces. A modified build takes the asset tree as it is: an edited range may differ in content
and in size. Everything after a range that grew or shrank moves (the linker lays out each memory
area in order), and every reference that the database knows as symbolic follows it.

What this module adds to the normal build:

* `resolve()`: runs the codec build steps with SOM_MOD=1 and SOM_ASSETS=<asset tree>, accepts
  every built file, and records which ranges differ from the ROM (`ModAsset`).
* `ModPlan.plan()` (called by the generator once the layout is known): for each changed range
  works out where the bytes the database points at ended up in the new binary (the offset map),
  checks that size changes happen only where things may move (not in a `fixed` file, not inside
  a `unit`), and that the area has room for the growth (free space at the end of the area, then
  padding runs inside it, as the shifted build does).
* While generating: the changed range is written as `.incbin` of the new file with its labels and
  pointer fields at their new positions; references into a changed range (`Label+N`) are written
  with the new offset.
* `finish()`: the SNES header checksum, the report.

A change that cannot be built correctly is an error naming the range, the area and the numbers;
the build never writes a ROM it knows to be wrong.
"""
import os
import re
import subprocess
import shlex
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(HERE, "dis"))

from c816 import fa, canon, to_off, ROMSIZE   # noqa: E402

LZ_FILL = 0xFF              # bytes after a recompressed LZ stream that came out shorter than its slot
HEADER = 0xFFB0             # HiROM header at C0:FFB0 (file offset $FFB0)
CHECKSUM_COMPLEMENT = 0xFFDC
CHECKSUM = 0xFFDE


class ModError(Exception):
    pass


def snes(off):
    return fa(canon(off))


# ---------------------------------------------------------------------------------------------
# codec outputs

def codec_env(assets_dir):
    env = dict(os.environ)
    env["SOM_MOD"] = "1"
    env["SOM_ASSETS"] = assets_dir
    return env


def default_env():
    """Environment of the codec steps of a normal build: never a modified one."""
    env = dict(os.environ)
    env.pop("SOM_MOD", None)
    env.pop("SOM_ASSETS", None)
    return env


def resolve(prog, build_dir, assets_dir, quiet, boot_blob=None):
    """Run the codec build steps on `assets_dir` and take every built file as it is.
    -> (asset_files {(off, end): include path}, ModPlan)."""
    database = prog.db
    rel_build = os.path.relpath(build_dir, ROOT).replace("\\", "/")
    env = codec_env(assets_dir)
    # the codec outputs in <build>/assets are cached by some codecs (by modification time): when
    # the asset tree changes, start from an empty output directory
    stamp = os.path.join(build_dir, "mod-assets.txt")
    try:
        with open(stamp, encoding="utf-8") as f:
            last = f.read().strip()
    except OSError:
        last = None
    if last != os.path.normcase(assets_dir):
        import shutil
        shutil.rmtree(os.path.join(build_dir, "assets"), ignore_errors=True)
        with open(stamp, "w", encoding="utf-8", newline="\n") as f:
            f.write(os.path.normcase(assets_dir) + "\n")
    errors = []
    for (codec, cmd, path, line) in database.asset_cmds:
        cmdline = cmd.replace("{build}", rel_build).replace("{python}", sys.executable.replace("\\", "/"))
        try:
            r = subprocess.run(shlex.split(cmdline), cwd=ROOT, capture_output=True, text=True, timeout=900, env=env)
        except (OSError, subprocess.TimeoutExpired, ValueError) as e:
            errors.append("codec %s: build step could not run: %s" % (codec, e))
            continue
        if r.returncode != 0:
            msg = (r.stderr or r.stdout).strip().splitlines()
            errors.append("codec %s: build step failed (exit %d):\n        %s" % (
                codec, r.returncode, "\n        ".join(msg[-8:])))
    if errors:
        raise ModError("\n".join(errors))
    img = prog.img
    out = {}
    plan = ModPlan(prog)
    for (o, e, a) in prog.assets:
        if "{build}" in a.path:
            inc = a.path.replace("\\", "/").replace("{build}/", "")
            full = os.path.join(build_dir, inc)
        else:
            inc = a.path.replace("\\", "/")
            full = os.path.join(ROOT, inc)
        try:
            with open(full, "rb") as f:
                data = f.read()
        except OSError:
            raise ModError("%s:%d: %s was not built (range %s-%s)" % (
                os.path.relpath(a.file, ROOT), a.line, a.path, snes(o), snes(e)))
        old = bytes(img[o:e])
        if canon(o) == BOOT_LZ:
            # the boot program's slot is filled by build.py from the assembled program; after a
            # first pass in which it did not fit, the slot is grown to the compressed size
            out[(o, e)] = inc
            if boot_blob is not None and len(boot_blob) > e - o:
                with open(full, "wb") as f:
                    f.write(boot_blob)
                plan.add(ModAsset(prog, o, e, a, inc, old, bytes(boot_blob)))
            continue
        if "/assets/lz/" in "/" + inc and len(data) < e - o:
            # an LZ stream that came out shorter than its slot: the bytes after it are never read
            data = data + bytes([LZ_FILL]) * (e - o - len(data))
            with open(full, "wb") as f:
                f.write(data)
        out[(o, e)] = inc
        if data != old:
            plan.add(ModAsset(prog, o, e, a, inc, old, data))
    return out, plan


BOOT_LZ = 0xC77C00


# ---------------------------------------------------------------------------------------------
# one changed range

class ModAsset:
    def __init__(self, prog, o, e, man, inc, old, new):
        self.p = prog
        self.o, self.e = o, e
        self.man = man
        self.inc = inc
        self.old, self.new = old, new
        self.delta = len(new) - len(old)
        lab = prog.labels.get(o)
        self.name = lab.name if lab is not None else "data_%06X" % canon(o)
        self.window = None          # (start, old end, new end) of the part that differs
        self.corr = {}              # old offset -> new offset, from the range's own pointers
        self.fields = []            # [(new pos, field off, kind, text or None)]
        self.unspliced = 0          # internal pointer fields inside the edited part (left as built)
        self.raw_edited = []        # pointer fields whose value the edit changed (written raw)

    def where(self):
        return "%s (%s-%s, %s:%d)" % (self.name, snes(self.o), snes(self.e),
                                      os.path.relpath(self.man.file, ROOT).replace("\\", "/"), self.man.line)

    # the offset map --------------------------------------------------------------------------
    def align(self):
        """Common prefix and suffix of the old and new bytes, ignoring the bytes of the range's
        pointer fields (their values change when what they point at moves)."""
        p = self.p
        old, new = self.old, self.new
        lo, ln = len(old), len(new)
        mask = bytearray(lo)
        for x in self._field_offs():
            size = p.ptr_fields[x][0]
            for i in range(x - self.o, min(lo, x - self.o + size)):
                mask[i] = 1
        n = min(lo, ln)
        i = 0
        while i < n and (old[i] == new[i] or mask[i]):
            i += 1
        pre = i
        k = 0
        while k < n - pre and (old[lo - 1 - k] == new[ln - 1 - k] or mask[lo - 1 - k]):
            k += 1
        self.window = (pre, lo - k, ln - k)
        if lo == ln and pre == lo:
            self.window = (lo, lo, ln)

    def pos(self, x):
        """New position of the byte at old offset x (relative), or None inside the edited part."""
        if self.delta == 0:
            return x
        a, b, _nb = self.window
        if x < a:
            return x
        if x >= b:
            return x + self.delta
        return None

    def ref(self, x):
        """New offset of an old target offset x (relative): the range's own pointers first."""
        if x == len(self.old):
            return len(self.new)
        if x in self.corr:
            return self.corr[x]
        return self.pos(x)

    def _field_offs(self):
        import bisect
        fo = self.p.ptr_field_offs
        return fo[bisect.bisect_left(fo, self.o):bisect.bisect_left(fo, self.e)]

    def plan_fields(self, errors, warns):
        """Positions of the pointer fields in the new bytes, and what each becomes."""
        p = self.p
        self.align()
        corr_bad = set()
        internal = []
        for x in self._field_offs():
            size, t, a24 = p.ptr_fields[x]
            rel = x - self.o
            np_ = self.pos(rel)
            np2 = self.pos(rel + size - 1)
            if np_ is None or np2 is None or np2 != np_ + size - 1:
                if self.o <= t < self.e:
                    self.unspliced += 1
                    continue
                errors.append("%s: the pointer field at %s (to %s) lies in the edited part; its new "
                              "position is unknown" % (self.where(), snes(x), snes(t)))
                continue
            oldv = self.old[rel:rel + size]
            newv = self.new[np_:np_ + size]
            if self.o <= t < self.e:
                base24 = a24 - (t - self.o)
                v = int.from_bytes(newv, "little")
                nrel = (v - base24) & 0xFFFF if size == 2 else v - base24
                if 0 <= nrel <= len(self.new):
                    internal.append((np_, x, nrel))
                    old_t = t - self.o
                    if old_t in self.corr and self.corr[old_t] != nrel:
                        corr_bad.add(old_t)
                    self.corr[old_t] = nrel
                else:
                    self.fields.append((np_, x, "raw", newv))
                    if newv != oldv:
                        self.raw_edited.append(x)
            else:
                if newv == oldv:
                    self.fields.append((np_, x, "ext", None))
                else:
                    self.fields.append((np_, x, "raw", newv))
                    self.raw_edited.append(x)
        for k in corr_bad:
            del self.corr[k]
        for (np_, x, nrel) in internal:
            self.fields.append((np_, x, "int", nrel))
        self.fields.sort()
        for x in self.raw_edited:
            warns.append("%s: the pointer at %s was edited to a raw value; it is written as built and "
                         "does not follow the link" % (self.where(), snes(x)))


# ---------------------------------------------------------------------------------------------
# the plan for the whole build

class ModPlan:
    def __init__(self, prog):
        self.p = prog
        self.changed = {}           # (off, end) -> ModAsset
        self.errors = []
        self.warns = []
        self.area_growth = {}       # area name -> bytes
        self.area_room = {}         # area name -> (trailing free, padding taken)
        self._starts = []

    def add(self, a):
        self.changed[(a.o, a.e)] = a

    def containing(self, off):
        for (o, e), a in self.changed.items():
            if o <= off < e:
                return a
        return None

    # called by gen.Generator._prepare after plan_layout ---------------------------------------
    def plan(self, g):
        p = self.p
        for a in self.changed.values():
            a.plan_fields(self.errors, self.warns)
            # labels inside a changed range must have a known new position
            import bisect
            lo = g.lab_offs
            for L in lo[bisect.bisect_right(lo, a.o):bisect.bisect_left(lo, a.e)]:
                if a.ref(L - a.o) is None:
                    self.errors.append("%s: label %s at %s lies in the edited part; its new position "
                                       "is unknown" % (a.where(), p.labels[L].name, snes(L)))
        self._check_room(g)
        # every reference into a changed range follows the offset map
        orig = p.ref_text
        plan = self

        def ref_text(target, site):
            rt = orig(target, site)
            if rt is None or not plan.changed:
                return rt
            o_lab, d = p.anchor(target)
            a = plan.containing(o_lab)
            if a is None:
                return rt
            n = plan.remap(a, o_lab, d, "reference from %s" % snes(site))
            if n is None:
                return rt
            lab = p.labels[o_lab]
            return (lab.text if n == 0 else "%s+%d" % (lab.text, n)), rt[1]
        p.ref_text = ref_text

    def remap(self, a, o_lab, d, what):
        r0 = o_lab - a.o
        n0 = a.ref(r0) if r0 else 0
        n1 = a.ref(r0 + d)
        if n0 is None or n1 is None:
            self.errors.append("%s: %s to %s+%d points into the edited part; its new position is unknown" % (
                a.where(), what, self.p.labels[o_lab].name, d))
            return None
        return n1 - n0

    TOKEN = re.compile(r"(?<![\w.:@$])([A-Za-z_]\w*)(?:\+(\$[0-9A-Fa-f]+|0x[0-9A-Fa-f]+|\d+))?(?![\w:(])")

    def remap_expr(self, text, site):
        """An operand expression `Label+N` whose label is in a changed range: the new N."""
        if not self.changed:
            return text
        p = self.p

        def sub(m):
            lab = p.label_by_name.get(m.group(1))
            if lab is None:
                return m.group(0)
            o_lab = lab.off
            a = self.containing(o_lab)
            if a is None:
                return m.group(0)
            ds = m.group(2)
            d = 0 if ds is None else int(ds[1:], 16) if ds.startswith("$") else int(ds, 0)
            n = self.remap(a, o_lab, d, "operand at %s" % snes(site))
            if n is None:
                return m.group(0)
            return m.group(1) if n == 0 else "%s+%d" % (m.group(1), n)
        return self.TOKEN.sub(sub, text)

    # room --------------------------------------------------------------------------------------
    def _check_room(self, g):
        p = self.p
        area_of = {}
        for area in g.areas:
            for r in area[5]:
                area_of[r.off] = area
        growth = {}
        first = {}
        for a in sorted(self.changed.values(), key=lambda a: a.o):
            if a.delta == 0:
                continue
            reg = p.region_of(a.o)
            area = area_of[reg.off]
            if getattr(reg, "fixed", False):
                self.errors.append(
                    "%s: size change of %+d bytes in area %s, but the file %s is `fixed` in db/modules.txt "
                    "(its contents are addressed by computed offsets, see the comment there): an edit "
                    "here must keep the range at %d bytes" % (a.where(), a.delta, area[0], reg.path, len(a.old)))
                continue
            bad = False
            for (us, ue, uf, ul) in p.db.units:
                uo = to_off(us)
                if uo is not None and uo < a.e and a.o < uo + (ue - us):
                    self.errors.append("%s: size change of %+d bytes inside the unit %s-%s (%s:%d), which is "
                                       "addressed by computed offsets and moves only as one piece" % (
                                           a.where(), a.delta, fa(us), fa(ue), os.path.relpath(uf, ROOT), ul))
                    bad = True
            if bad:
                continue
            growth[area[0]] = growth.get(area[0], 0) + a.delta
            first.setdefault(area[0], a)
        for area in g.areas:
            name = area[0]
            if name not in growth:
                continue
            need = growth[name]
            last = area[5][-1]
            trailing = last.offend - g.stop.get(last.off, last.offend)
            taken = 0
            if need > trailing:
                # padding runs inside the area, the ones after the first changed range first
                fills = []
                for r in area[5]:
                    if getattr(r, "fixed", False):
                        continue
                    stop = g.stop.get(r.off, r.offend)
                    for (fo, fe) in g._fill_runs(r):
                        if fe == stop or p.kind[fe] != 0:
                            fills.append((0 if fo >= first[name].o else 1, -(fe - fo), fo, fe))
                for (_after, _neg, fo, fe) in sorted(fills):
                    if trailing + taken >= need:
                        break
                    k = min(fe - fo - 1, need - trailing - taken)
                    if k > 0:
                        g.shrink[fo] = k
                        taken += k
            self.area_growth[name] = need
            self.area_room[name] = (trailing, taken)
            if need > trailing + taken:
                items = ", ".join("%s %+d" % (a.name, a.delta) for a in self.changed.values()
                                  if a.delta and area_of[p.region_of(a.o).off][0] == name)
                self.errors.append(
                    "area %s has no room: the changed ranges (%s) need %d more byte(s); free: %d at the end of "
                    "the area + %d in padding runs = %d" % (name, items, need, trailing, taken, trailing + taken))

    # emission ----------------------------------------------------------------------------------
    def emit_asset(self, g, s, e, inc, out, state):
        a = self.changed[(s, e)]
        p = self.p
        import bisect
        events = {}
        lo = g.lab_offs
        for L in lo[bisect.bisect_right(lo, s):bisect.bisect_left(lo, e)]:
            n = a.ref(L - s)
            if n is not None:
                events.setdefault(n, [[], None])[0].append(L)
        for (np_, x, kind, val) in a.fields:
            events.setdefault(np_, [[], None])[1] = (x, kind, val)
        g._data_label(s, out, state)
        cur = 0
        ln = len(a.new)
        for pos in sorted(events):
            labs, fld = events[pos]
            if pos > cur:
                out.append((None, '    .incbin "%s", $%X, $%X' % (inc, cur, pos - cur)))
                cur = pos
            for L in labs:
                g._data_label(L, out, state)
            if fld is None:
                continue
            x, kind, val = fld
            size = p.ptr_fields[x][0]
            if kind == "ext":
                g._ptr_field(x, out)
            elif kind == "int":
                lab = p.labels[s]
                E = lab.text if val == 0 else "%s+%d" % (lab.text, val)
                if size == 2:
                    out.append((x, "    .addr .loword(%s)" % E))
                else:
                    out.append((x, "    .faraddr %s" % E))
            else:
                out.append((x, "    .byte " + ", ".join("$%02X" % b for b in val)))
            cur = pos + size
        if cur < ln:
            out.append((None, '    .incbin "%s", $%X, $%X' % (inc, cur, ln - cur)))
        g.stats["asset_bytes"] += ln


# ---------------------------------------------------------------------------------------------
# after the link

def fix_checksum(rom):
    """Recompute the internal checksum of the HiROM header (C0:FFDC complement, C0:FFDE sum) in
    place: the 16-bit sum of every byte of the image, computed with the two words set to
    $FFFF / $0000 (which add $1FE, as any complement/checksum pair does). -> (old, new) sums."""
    old = rom[CHECKSUM] | rom[CHECKSUM + 1] << 8
    rom[CHECKSUM_COMPLEMENT:CHECKSUM_COMPLEMENT + 4] = b"\xFF\xFF\x00\x00"
    total = sum(rom) & 0xFFFF
    rom[CHECKSUM_COMPLEMENT:CHECKSUM_COMPLEMENT + 2] = (total ^ 0xFFFF).to_bytes(2, "little")
    rom[CHECKSUM:CHECKSUM + 2] = total.to_bytes(2, "little")
    return old, total


def read_labels(path):
    """ld65 VICE label file -> {name: address}."""
    out = {}
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            for ln in f:
                t = ln.split()
                if len(t) >= 3 and t[0] == "al":
                    out[t[2].lstrip(".")] = int(t[1], 16)
    except OSError:
        pass
    return out


def read_segments(path):
    """ld65 map file -> {segment name: size}."""
    out = {}
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            text = f.read()
    except OSError:
        return out
    m = re.search(r"Segment list:\s*\n-+\n.*?\n-+\n(.*?)(?:\n\s*\n|\Z)", text, re.S)
    if not m:
        return out
    for ln in m.group(1).splitlines():
        t = ln.split()
        if len(t) >= 4:
            try:
                out[t[0]] = int(t[3], 16)
            except ValueError:
                pass
    return out


def report(plan, g, build_dir, built):
    """Lines of the --mod report, and errors found after the link."""
    p = plan.p
    lines = []
    errors = []
    labels = read_labels(os.path.join(build_dir, "som.labels"))
    segs = read_segments(os.path.join(build_dir, "som.map"))
    ch = sorted(plan.changed.values(), key=lambda a: a.o)
    lines.append("changed ranges: %d" % len(ch))
    for a in ch:
        new_at = labels.get(a.name)
        at = ("now at %s" % fa(canon(to_off(new_at)) if to_off(new_at) is not None else new_at)) if new_at is not None else "address unknown"
        moved = new_at is not None and new_at != p.value(a.o)
        sz = "%d -> %d bytes (%+d)" % (len(a.old), len(a.new), a.delta) if a.delta else "%d bytes, same size" % len(a.old)
        ndiff = sum(1 for i in range(min(len(a.old), len(a.new))) if a.old[i] != a.new[i]) if not a.delta else None
        extra = []
        if ndiff is not None:
            extra.append("%d byte(s) differ" % ndiff)
        else:
            w = a.window
            extra.append("edited part %s-%s -> %d bytes" % (snes(a.o + w[0]), snes(a.o + w[1]), w[2] - w[0]))
        if a.unspliced:
            extra.append("%d internal pointer(s) in the edited part left as built" % a.unspliced)
        lines.append("  %-28s %s-%s  %s, %s%s; %s" % (
            a.name, snes(a.o), snes(a.e), sz, at, " (moved)" if moved else "", "; ".join(extra)))
        if moved and a.unspliced:
            errors.append("%s moved, but %d of its internal pointers lie in the edited part and were not "
                          "relocated" % (a.where(), a.unspliced))
    # areas
    used = {}
    for (name, start, size, image, fill, regs) in g.areas:
        used[name] = segs.get(name, 0) + segs.get(name + "_ROT", 0)
    touched = set(plan.area_growth)
    for a in ch:
        for area in g.areas:
            if any(r.off <= a.o < r.offend for r in area[5]):
                touched.add(area[0])
    if touched:
        lines.append("areas with changes (bytes free at the end of the area, before -> after):")
    for (name, start, size, image, fill, regs) in g.areas:
        if name not in touched:
            continue
        last = regs[-1]
        before = last.offend - g.stop.get(last.off, last.offend)
        after = size - used[name] if name in segs else None
        tr, taken = plan.area_room.get(name, (before, 0))
        note = (", %d taken from padding runs" % taken) if taken else ""
        lines.append("  %-10s %s: %d -> %s%s" % (name, "fixed" if any(getattr(r, "fixed", False) for r in regs) else "     ",
                                             before, after if after is not None else "?", note))
    # what else moved
    moved = 0
    for (o, e, man) in p.assets:
        lab = p.labels.get(o)
        if lab is None or lab.name not in labels:
            continue
        if labels[lab.name] != p.value(o) and (o, e) not in plan.changed:
            moved += 1
    lines.append("unchanged codec ranges that moved: %d" % moved)
    return lines, errors
