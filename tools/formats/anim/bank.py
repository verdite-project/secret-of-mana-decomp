"""Bank $D1 animation data (and the pointer words at D0:FFD0): ROM <-> listing text.

The bank is described by readers in the code (docs/formats/animation-scripts.md):

    D1:0000-1040  attack animation choice (AttackAnim_Choose): four byte tables
    D1:1040-2040  weapon offsets per frame of characters 1 and 2 (typeRecord+14 -> +$25)
    D1:2040-3040  character frame lists (D0:FFD0 words -> animListPtr)
    D1:3040-3F00  character attack tables, then the animation tables of other types
    D1:3F00-49B6  frame lists of the monster types (type record +$B / +$D)
    D1:49B6-5C00  animation and attack tables of the monster types (type record +5 / +7)
    D1:5C00-F100  actor animation scripts, effect scripts (85C6-97C7), more actor scripts
    D0:FFD0-0000  24 frame list addresses (Actor_LoadAttackRecord, Entity spawn)

The rest of the bank belongs to the graphics codec: D1:F100 (the 50 digit tiles that
Effect_LoadDigitTiles expands), D1:F5B0 (1bpp tiles) and D1:F600 (colour sets).

Text form: a listing (one file per part, see FILES) of directives, labels and data lines;
see `assemble` for the grammar.  Labels are names only: addresses are regenerated.
"""

import re

from .script import ScriptError, cmd_len, decode as decode_cmd, encode as encode_cmd

BANK = 0xD1
BANK_OFF = 0x110000                     # file offset of D1:0000


class AnimError(Exception):
    pass


# ---------------------------------------------------------------------------------------
# ranges claimed in db/assets/anim.txt: (start, end, bin name, label, note)
# ---------------------------------------------------------------------------------------

RANGES = [
    (0xD0FFD0, 0xD10000, "frame_list_ptrs", "Anim_FrameListPointers",
     "24 frame-list addresses: [0-7] = character weapon sets (Actor_LoadAttackRecord), [16] = default (Entity spawn)"),
    (0xD10000, 0xD10240, "select_char", "AttackAnim_CharChoice",
     "4 x 9 x 16 bytes: attack animation choice of a character (AttackAnim_Choose)"),
    (0xD10240, 0xD10480, "select_monster", "AttackAnim_MonsterChoice",
     "4 x 9 x 16 bytes: attack animation choice of a monster (AttackAnim_Choose)"),
    (0xD10480, 0xD105C0, "by_weapon", "AttackAnim_ByWeaponType",
     "8 x 40 bytes: animId by weapon type and choice (AttackAnim_Choose)"),
    (0xD105C0, 0xD11040, "by_monster", "AttackAnim_ByMonsterType",
     "84 x 32 bytes: animId by monster type and choice (AttackAnim_Choose); types $54-$56 run on into D1:1040"),
    (0xD11040, 0xD12040, "weapon_offsets", "Anim_WeaponOffsets",
     "16 x 256 bytes: weapon piece offset per frame number, characters 1 and 2 (x / y nibbles)"),
    (0xD12040, 0xD13040, "frame_lists_char", "Anim_CharFrameLists",
     "8 x 256 words: character frame lists (frame number -> frame table entry, flips)"),
    (0xD13040, 0xD13F00, "tables_a", "Anim_CharAttackTables",
     "character attack tables (8 weapon types x 40 animations), then animation tables of object types"),
    (0xD13F00, 0xD149B6, "frame_lists", "Anim_FrameLists",
     "frame lists of the monster types (type record +$B / +$D)"),
    (0xD149B6, 0xD15C00, "tables_b", "Anim_MonsterTables",
     "animation (type +5) and attack (type +7) tables of the monster types"),
    (0xD15C00, 0xD1F100, "scripts", "Anim_Scripts",
     "actor animation scripts, effect scripts (D1:85C6-97C7), actor scripts"),
]

FILES = [   # file name, sections (start, end) it holds
    ("frame_lists.txt", [(0xD0FFD0, 0xD10000), (0xD12040, 0xD13040), (0xD13F00, 0xD149B6)]),
    ("attack_choice.txt", [(0xD10000, 0xD11040)]),
    ("weapon_offsets.txt", [(0xD11040, 0xD12040)]),
    ("tables.txt", [(0xD13040, 0xD13F00), (0xD149B6, 0xD15C00)]),
    ("scripts_v2.txt", [(0xD15C00, 0xD1F100)]),
]

WEAPON_TYPES = ["glove", "sword", "axe", "spear", "whip", "bow", "boomerang", "javelin"]
DIRS = ["up", "down", "side"]
EFFECT_LO, EFFECT_HI = 0x85C6, 0x9800   # effect-dialect part of the script section
CHAR_ATTACK = 0x3040                    # Actor_LoadAttackRecord: +7 + weapon type * 240
CHAR_ATTACK_SIZE = 240
WEAPON_OFFSETS = 0x1040                 # Actor_LoadAttackRecord: $1040 + set * $100 (+$800)
SPELLS = 0xD02AA0                       # Stats_Spells, 64-byte records
N_SPELLS = 42
ITEMS = 0xD04150                        # Stats_Items, 16-byte records
N_ITEMS = 12
TYPES = 0xD00000


def off(a):
    return ((a >> 16) & 0x3F) << 16 | (a & 0xFFFF)


def fa(a):
    return "%02X:%04X" % (a >> 16, a & 0xFFFF)


# =======================================================================================
# analysis of the ROM
# =======================================================================================

class Model:
    """Everything the extractor learns from the ROM: references into the bank by kind."""

    def __init__(self, rom):
        self.rom = rom
        self.d1 = rom[BANK_OFF:BANK_OFF + 0x10000]
        self.tables = {}        # bank offset -> [source]
        self.flists = {}        # bank offset -> [source]
        self.entries = {}       # script start -> [source]
        self.dialect = {}       # script start -> effect?
        self.excluded = []      # (what, address, reason)
        self.names = {}         # bank offset -> label
        self.ins = {}           # instruction start -> effect?
        self.calls = {}         # target -> [caller instruction address]
        self._collect()
        self._walk_all()
        self._claim_gaps()

    def w(self, a):
        o = off(a)
        return self.rom[o] | self.rom[o + 1] << 8

    def dw(self, a):
        return self.d1[a] | self.d1[a + 1] << 8

    def type_ok(self, t):
        rec = self.rom[off(TYPES + 16 * t):off(TYPES + 16 * t) + 16]
        return rec != b"\xff" * 16 and self.w(TYPES + 16 * t + 5) != 0xFFFF

    def _collect(self):
        types = [t for t in range(256) if self.type_ok(t)]
        self.types = types
        for t in types:
            base = TYPES + 16 * t
            a5, a7 = self.w(base + 5), self.w(base + 7)
            self.tables.setdefault(a5, []).append("type $%02X +5" % t)
            if 0x2040 <= a7 < 0x3040:
                self.excluded.append(("type $%02X +7" % t, a7, "inside the character frame lists"))
            else:
                self.tables.setdefault(a7, []).append("type $%02X +7" % t)
            for f in (0xB, 0xD):
                v = self.w(base + f)
                if v < 0x1040:
                    self.excluded.append(("type $%02X +$%X" % (t, f), v, "inside the attack choice tables"))
                    continue
                src = "type $%02X +$%X" % (t, f)
                lst = self.flists.setdefault(v, [])
                if not lst or lst[-1] != "type $%02X +$B" % t:
                    lst.append(src)
        for k in range(8):
            self.tables.setdefault(CHAR_ATTACK + CHAR_ATTACK_SIZE * k, []).insert(
                0, "characters, weapon type %d (%s)" % (k, WEAPON_TYPES[k]))
        for i in range(24):
            self.flists.setdefault(self.w(0xD0FFD0 + 2 * i), []).append("D0:FFD0[%d]" % i)
        for s in range(N_SPELLS):
            a = SPELLS + 64 * s
            self._entry(self.w(a), True, "spell $%02X +0 (caster)" % s)
            for blk in range(1, 7):
                for o, what in ((4, "missile"), (6, "target")):
                    v = self.w(a + 8 * blk + o)
                    if v:
                        self._entry(v, True, "spell $%02X block %d %s" % (s, blk, what))
        for i in range(N_ITEMS):
            self._entry(self.w(ITEMS + 16 * i + 12), True, "item $%02X +$C" % i)
        self.table_ends = {}
        bounds = sorted(set(self.tables) | set(self.flists) | {0x3EB6, 0x5B3E, 0x10000})
        for t in sorted(self.tables):
            end = min(x for x in bounds if x > t)
            self.table_ends[t] = end
            for i, a in enumerate(range(t, end, 2)):
                self._entry(self.dw(a), False, "%s %d %s" % ("@%04X" % t, i // 3, DIRS[i % 3]))

    def _entry(self, a, effect, src):
        self.entries.setdefault(a, []).append(src)
        if self.dialect.setdefault(a, effect) != effect:
            raise AnimError("D1:%04X is reached as an actor and as an effect script" % a)

    def _claim_gaps(self, lo=0x5C00, hi=0xF100):
        """Bytes of the script section that no reference reaches: a stretch that decodes
        cleanly up to its end becomes an unreferenced script (its calls are followed);
        repeat until nothing changes.  Runs of 8+ $FF stay fill, the rest raw bytes."""
        self.raw_gaps = []
        while True:
            new = False
            for g0, g1 in self.gaps(lo, hi):
                gap = self.d1[g0:g1]
                if len(gap) >= 8 and gap == b"\xff" * len(gap):
                    continue
                effect = EFFECT_LO <= g0 < EFFECT_HI
                a = g0
                while a < g1:
                    n = cmd_len(self.d1[a], effect)
                    if a + n > g1:
                        break
                    a += n
                if a != g1:
                    continue
                self._entry(g0, effect, "unreferenced")
                self._walk_all()
                new = True
                break
            if not new:
                break

    def gaps(self, lo, hi):
        out = []
        a = lo
        while a < hi:
            if a in self.covered:
                a += 1
                continue
            b = a
            while b < hi and b not in self.covered:
                b += 1
            out.append((a, b))
            a = b
        return out

    def _walk_all(self):
        work = list(self.entries)
        done = set()
        while work:
            p = work.pop()
            if p in done:
                continue
            done.add(p)
            effect = self.dialect[p]
            a = p
            while True:
                if a in self.ins:
                    if self.ins[a] != effect:
                        raise AnimError("D1:%04X decoded in both dialects" % a)
                    break
                c = self.d1[a]
                self.ins[a] = effect
                if c == 0xF1:
                    t = self.dw(a + 1)
                    self.calls.setdefault(t, []).append(a)
                    if t not in self.entries:
                        self.entries[t] = []
                        self.dialect[t] = effect
                    self.entries[t].append("call from D1:%04X" % a)
                    work.append(t)
                a += cmd_len(c, effect)
                if c == 0xFF:
                    break
        # coverage: bytes inside walked instructions
        self.covered = set()
        for a, e in self.ins.items():
            self.covered.update(range(a, a + cmd_len(self.d1[a], e)))

    def unref_bytes(self):
        """Bytes reached only from unreferenced scripts."""
        reached = set()
        for start, srcs in self.entries.items():
            if srcs == ["unreferenced"]:
                continue
            reached |= self._span(start)
        return len(self.covered - reached)

    def _span(self, p):
        out = set()
        seen = set()
        work = [p]
        while work:
            a = work.pop()
            if a in seen:
                continue
            seen.add(a)
            while True:
                c = self.d1[a]
                n = cmd_len(c, self.dialect.get(a, self.ins[a]))
                out.update(range(a, a + n))
                if c == 0xF1:
                    work.append(self.dw(a + 1))
                if c == 0xFF:
                    break
                a += n
        return out


# =======================================================================================
# names
# =======================================================================================

def _make_names(m):
    names = {}
    used = set()

    def put(a, name, space="x"):
        if (space, a) in names:
            return
        base, n = name, 2
        while name in used:
            name = "%s_%d" % (base, n)
            n += 1
        used.add(name)
        names[(space, a)] = name

    # frame lists
    for k in range(8):
        put(m.w(0xD0FFD0 + 2 * k), "frames_set%d" % k, "f")
    for a, srcs in sorted(m.flists.items()):
        types = [s for s in srcs if s.startswith("type")]
        put(a, "frames_t%s" % types[0][6:8] if types else "frames_%04X" % a, "f")
    # tables
    for k in range(8):
        put(CHAR_ATTACK + CHAR_ATTACK_SIZE * k, "attack_" + WEAPON_TYPES[k], "t")
    for a, srcs in sorted(m.tables.items()):
        five = [s for s in srcs if s.endswith("+5")]
        seven = [s for s in srcs if s.endswith("+7")]
        if five:
            put(a, "anim_t%s" % five[0][6:8], "t")
        elif seven:
            put(a, "attack_t%s" % seven[0][6:8], "t")
    # scripts: effect sources first, then tables in address order, then calls
    tab_name = {a: names[("t", a)] for a in m.tables}

    def script_name(src):
        if src.startswith("spell"):
            s = int(src[7:9], 16)
            if "caster" in src:
                return "spell%02X.cast" % s
            blk = src.split("block ")[1]
            return "spell%02X.b%s.%s" % (s, blk[0], blk.split()[1])
        if src.startswith("item"):
            return "item%02X.effect" % int(src[6:8], 16)
        if src.startswith("@"):
            t = int(src[1:5], 16)
            _, n, d = src.split()
            return "%s.%02d.%s" % (tab_name[t], int(n), d)
        return None

    pending_calls = []
    order = sorted(m.entries, key=lambda a: (0 if m.dialect[a] else 1, a))
    # effect scripts named from spell/item order, actor scripts from table order
    effect_src = []
    actor_src = []
    for a in m.entries:
        for i, s in enumerate(m.entries[a]):
            nm = script_name(s)
            if nm is None:
                continue
            if s.startswith("@"):
                t = int(s[1:5], 16)
                _, n, d = s.split()
                actor_src.append(((t, int(n), DIRS.index(d)), a, nm))
            else:
                effect_src.append(((0 if s.startswith("spell") else 1, i, s), a, nm))
    for _, a, nm in sorted(effect_src, key=lambda x: (x[0][0], x[2])):
        put(a, nm, "s")
    for _, a, nm in sorted(actor_src):
        put(a, nm, "s")
    # called scripts without another name: named after the script that calls them first
    changed = True
    while changed:
        changed = False
        for a in order:
            if ("s", a) in names:
                continue
            callers = sorted(m.calls.get(a, []))
            for c in callers:
                owner = _owner(m, names, c)
                if owner is not None:
                    put(a, owner + ".sub", "s")
                    changed = True
                    break
    for a in order:
        if ("s", a) not in names:
            put(a, ("unref_%04X" if m.entries[a] == ["unreferenced"] else "script_%04X") % a, "s")
    del pending_calls
    return names


def _owner(m, names, a):
    """Name of the labelled script whose body contains instruction a, or None."""
    best = None
    for (sp, s), n in names.items():
        if sp == "s" and s <= a and (best is None or s > best[0]):
            best = (s, n)
    if best is None:
        return None
    # the label must reach a without an intervening end
    p = best[0]
    while p < a:
        if p not in m.ins:
            return None
        c = m.d1[p]
        if c == 0xFF:
            return None
        p += cmd_len(c, m.ins[p])
    return best[1] if p == a else None


# =======================================================================================
# extraction: ROM -> listing text
# =======================================================================================

_TABLE_NAMES = {}


def _src_text(src):
    if src.startswith("@"):
        t = int(src[1:5], 16)
        _, n, d = src.split()
        return "%s %s %s" % (_TABLE_NAMES.get(t, src[:5]), n, d)
    return src


def _refs_comment(srcs, limit=6):
    s = [_src_text(x) for x in srcs]
    txt = ", ".join(s[:limit])
    if len(s) > limit:
        txt += ", ... (%d in all)" % len(s)
    return txt


def _word_token(v, names, space):
    n = names.get((space, v))
    return n if n is not None else "$%04X" % v


def _fl_token(v):
    lo, hi = v & 0xFF, v >> 8
    if lo & 0x3F:
        return "$%04X" % v
    return "%d%s%s" % (hi, "h" if lo & 0x40 else "", "v" if lo & 0x80 else "")


def _offset_token(b):
    x, y = b & 15, b >> 4
    x -= 16 if x >= 8 else 0
    y -= 16 if y >= 8 else 0
    return "%d,%d" % (x, y)


HEADER = {
    "frame_lists.txt": """\
# Frame lists (bank $D1) and the frame-list addresses at D0:FFD0.
# A frame entry of an animation script names a frame number n; the actor's frame list
# (animListPtr) word n gives the frame: `12` = entry 12 of the type's part of the sprite
# frame pointer table (type record +2), `h` / `v` = flip bits 6 / 7 of the low byte.
# Lists are cut where the next list starts; a list may run on into the next one.
""",
    "attack_choice.txt": """\
# Attack animation choice (AttackAnim_Choose, called by Actor_StartAttack / Actor_StartSwing).
# Index = choice * 144 + attackLevel * 16 + status kind * 4 + ($1B1 & 2) + ($F4 & 1);
# choice comes from AttackAnim_GetTargetRange.  Characters: attack_choice_char -> n, then
# attack_anim_by_weapon[weapon type * 40 + n] = animId.  Monsters: attack_choice_monster
# (+$10 when the far weapon is in use) -> n, then attack_anim_by_type[type * 32 + n].
""",
    "weapon_offsets.txt": """\
# Weapon piece offsets per frame number for characters 1 and 2 (Actor_LoadAttackRecord sets
# typeRecord+14 = $1040 + set * $100, + $800 for character 2; Actor_UpdateAnimation copies
# the byte of the current frame number to actor +$25).  `x,y` = signed nibbles (low, high).
""",
    "tables.txt": """\
# Animation tables: entry (anim * 3 + direction) is the script for direction up, down,
# side (Actor_UpdateAnimation).  `anim UP DOWN SIDE` per animation.  Type record +5 = the
# type's table; +7 = its attack table (characters: attack_<weapon type>).
# Tables are cut where the next table starts; a table may run on into the next one.
""",
    "scripts_v2.txt": """\
# Animation scripts (.actor, AnimScript_Run) and effect scripts (.effect, Effect_StepScript).
# frame N [d=0-7] [m=0-3] [h] [v]: two-byte frame entry; commands: see
# docs/formats/animation-scripts.md.  Labels are names only.
""",
}


def extract(rom):
    """ROM -> {file name: listing text}, plus a report dict."""
    m = Model(rom)
    names = _make_names(m)
    m.names = names
    _TABLE_NAMES.clear()
    _TABLE_NAMES.update({a: names[("t", a)] for a in m.tables})
    out = {}
    report = {"scripts": 0, "effect_scripts": 0, "tables": 0, "flists": 0, "inside": [],
              "raw": [], "excluded": m.excluded,
              "unreferenced": sorted(a for a, v in m.entries.items() if v == ["unreferenced"]),
              "unreferenced_bytes": m.unref_bytes()}
    sections = {}

    # ---- D0:FFD0 -------------------------------------------------------------------
    lines = ["", ".org D0:FFD0", "frame_list_ptrs:"]
    vals = [m.w(0xD0FFD0 + 2 * i) for i in range(24)]
    for i in range(0, 24, 8):
        lines.append("  .word " + " ".join(_word_token(v, names, "f") for v in vals[i:i + 8])
                     + "   # %d-%d" % (i, i + 7))
    sections[0xD0FFD0] = lines

    # ---- frame lists ---------------------------------------------------------------
    for lo, hi in ((0x2040, 0x3040), (0x3F00, 0x49B6)):
        lines = ["", ".org D1:%04X" % lo]
        starts = sorted(a for a in m.flists if lo <= a < hi)
        if not starts or starts[0] != lo:
            raise AnimError("frame list section D1:%04X has no list at its start" % lo)
        for i, s in enumerate(starts):
            e = starts[i + 1] if i + 1 < len(starts) else hi
            report["flists"] += 1
            lines.append("")
            lines.append("%s:   # %s" % (names[("f", s)], _refs_comment(m.flists[s])))
            vals = [m.dw(a) for a in range(s, e, 2)]
            for j in range(0, len(vals), 8):
                lines.append("  frames " + " ".join(_fl_token(v) for v in vals[j:j + 8])
                             + "   # %d" % j)
            if (e - s) % 2:
                raise AnimError("odd frame list length at D1:%04X" % s)
        sections[0xD10000 | lo] = lines

    # ---- attack choice tables ------------------------------------------------------
    lines = ["", ".org D1:0000"]
    d1 = m.d1
    for (a, e, name, cols, what) in ((0x0000, 0x0240, "attack_choice_char", 16, "choice"),
                                     (0x0240, 0x0480, "attack_choice_monster", 16, "choice"),
                                     (0x0480, 0x05C0, "attack_anim_by_weapon", 20, "weapon"),
                                     (0x05C0, 0x1040, "attack_anim_by_type", 32, "type")):
        lines.append("")
        lines.append(name + ":")
        for r, p in enumerate(range(a, e, cols)):
            if what == "choice":
                cm = "choice %d level %d" % (r // 9, r % 9)
            elif what == "weapon":
                cm = "%s %d-%d" % (WEAPON_TYPES[r // 2], (r % 2) * 20, (r % 2) * 20 + 19)
            else:
                cm = "type $%02X" % r
            lines.append("  .byte " + " ".join("$%02X" % b for b in d1[p:p + cols]) + "   # " + cm)
    sections[0xD10000] = lines

    # ---- weapon offsets ------------------------------------------------------------
    lines = ["", ".org D1:1040"]
    for half, who in ((0, 1), (0x800, 2)):
        for k in range(8):
            a = WEAPON_OFFSETS + half + 0x100 * k
            lines.append("")
            lines.append("weapon_offsets_c%d_set%d:   # character %d, weapon set %d" % (who, k, who, k))
            for j in range(0, 256, 16):
                lines.append("  offsets " + " ".join(_offset_token(b) for b in d1[a + j:a + j + 16])
                             + "   # %d" % j)
    sections[0xD11040] = lines

    # ---- animation tables ----------------------------------------------------------
    for lo, hi in ((0x3040, 0x3F00), (0x49B6, 0x5C00)):
        lines = ["", ".org D1:%04X" % lo]
        starts = sorted(a for a in m.tables if lo <= a < hi)
        if starts[0] != lo:
            raise AnimError("table section D1:%04X has no table at its start" % lo)
        for s in starts:
            e = m.table_ends[s]
            report["tables"] += 1
            lines.append("")
            lines.append("%s:   # %s" % (names[("t", s)], _refs_comment(m.tables[s])))
            vals = [m.dw(a) for a in range(s, e, 2)]
            for j in range(0, len(vals), 3):
                lines.append("  anim " + " ".join(_word_token(v, names, "s") for v in vals[j:j + 3])
                             + "   # %d" % (j // 3))
            if (e - s) % 2:
                raise AnimError("odd table length at D1:%04X" % s)
        end = max(m.table_ends[s] for s in starts)
        if end < hi:
            fill = d1[end:hi]
            if fill != bytes([fill[0]]) * len(fill):
                raise AnimError("D1:%04X-%04X after the tables is not a fill" % (end, hi))
            lines.append("")
            lines.append("  .fill %d $%02X" % (len(fill), fill[0]))
        sections[0xD10000 | lo] = lines

    # ---- scripts -------------------------------------------------------------------
    lo, hi = 0x5C00, 0xF100
    lines = ["", ".org D1:%04X" % lo]
    dialect = None

    def lab(a):
        n = names.get(("s", a))
        if n is None:
            raise AnimError("call to unlabelled D1:%04X" % a)
        return n

    p = lo
    while p < hi:
        if p in m.ins:
            eff = m.ins[p]
            if eff != dialect:
                lines.append("")
                lines.append(".effect" if eff else ".actor")
                dialect = eff
            n = names.get(("s", p))
            if n is not None:
                report["scripts"] += 1
                report["effect_scripts"] += 1 if eff else 0
                lines.append("%s:   # %s" % (n, _refs_comment(m.entries.get(p, []))))
            text, ln = decode_cmd(d1, p, eff, lab)
            lines.append("  " + text)
            # entries that start inside this instruction: another reading of the same bytes
            for k in range(1, ln):
                n2 = names.get(("s", p + k))
                if n2 is not None:
                    report["scripts"] += 1
                    report["inside"].append(p + k)
                    lines.append("%s = %s + %d   # starts inside the command above; %s" % (
                        n2, _label_at(names, lines, p), k, _refs_comment(m.entries.get(p + k, []))))
            if d1[p] == 0xFF:
                lines.append("")
            p += ln
            continue
        if p in m.covered:
            raise AnimError("D1:%04X: the main reading lands inside another reading's command" % p)
        q = p
        while q < hi and q not in m.covered:
            q += 1
        gap = d1[p:q]
        if len(gap) >= 8 and gap == b"\xff" * len(gap):
            lines.append("")
            lines.append("  .fill %d $FF" % len(gap))
        else:
            lines.append("")
            lines.append("  .byte " + " ".join("$%02X" % b for b in gap)
                         + "   # unreferenced, does not decode")
            report["raw"].append((p, q))
        p = q
    sections[0xD15C00] = lines

    for fname, secs in FILES:
        if fname == _pieces.FILE:
            out[fname], report["pieces"] = _pieces.extract(rom)
            continue
        body = [HEADER[fname].rstrip("\n")]
        for s, _ in secs:
            body.extend(sections[s])
        out[fname] = "\n".join(_squeeze(body)) + "\n"
    return out, report


def _label_at(names, lines, p):
    """A label that addresses p: the script label there, else an anonymous one is made."""
    n = names.get(("s", p))
    if n is not None:
        return n
    n = "at_%04X" % p
    # insert it in front of the command just written
    lines.insert(len(lines) - 1, "%s:" % n)
    names[("s", p)] = n
    return n


def _squeeze(lines):
    res = []
    for ln in lines:
        if ln == "" and res and res[-1] == "":
            continue
        res.append(ln)
    return res


# =======================================================================================
# assembly: listing text -> bytes
# =======================================================================================
#
#   .org BB:XXXX           start a segment at a ROM address
#   NAME:                  a label (letters, digits, `_` and `.`), may share a line with data
#   .byte V ...            bytes ($hex or decimal)
#   .word V ...            words: a number or a label
#   .fill N V              N bytes of value V
#   .actor / .effect       script dialect of the commands that follow
#   anim L L L             1-3 words of an animation table (labels or numbers)
#   frames T ...           frame-list words: N[h][v] (frame number, flips) or $XXXX
#   offsets X,Y ...        weapon offset bytes (signed nibbles)
#   <command>              a script command (script.py)
#   # ...                  comment

_LABEL_RE = re.compile(r"^([A-Za-z_][A-Za-z0-9_.]*):(.*)$")
_ALIAS_RE = re.compile(r"^([A-Za-z_][A-Za-z0-9_.]*)\s*=\s*([A-Za-z_][A-Za-z0-9_.]*)\s*\+\s*(\d+)$")
_FL_RE = re.compile(r"^(\d+)(h?)(v?)$")


def _num(tok, where, bits=8):
    try:
        v = int(tok[1:], 16) if tok.startswith("$") else int(tok, 0)
    except ValueError:
        raise AnimError("%s: not a number: %s" % (where, tok))
    if not 0 <= v < (1 << bits):
        raise AnimError("%s: value out of range: %s" % (where, tok))
    return v


def _parse_addr(tok, where):
    t = tok.replace(":", "").lstrip("$")
    try:
        v = int(t, 16)
    except ValueError:
        raise AnimError("%s: bad address %s" % (where, tok))
    return v


def _item_size(words, effect, where):
    op = words[0]
    if op == ".byte":
        return len(words) - 1
    if op == ".word":
        return 2 * (len(words) - 1)
    if op == ".fill":
        if len(words) != 3:
            raise AnimError("%s: .fill N V" % where)
        return _num(words[1], where, 24)
    if op == "anim":
        if not 2 <= len(words) <= 4:
            raise AnimError("%s: anim takes 1-3 words" % where)
        return 2 * (len(words) - 1)
    if op == "frames":
        return 2 * (len(words) - 1)
    if op == "offsets":
        return len(words) - 1
    if op == "piece":
        return len(_pieces.encode(words, where))
    if effect is None:
        raise AnimError("%s: script command before .actor / .effect" % where)
    try:
        return len(encode_cmd(words, effect, where, lambda n: 0))
    except ScriptError as e:
        raise AnimError(str(e))


def _offset_byte(tok, where):
    try:
        x, y = (int(v) for v in tok.split(","))
    except ValueError:
        raise AnimError("%s: offset is X,Y: %s" % (where, tok))
    if not (-8 <= x <= 7 and -8 <= y <= 7):
        raise AnimError("%s: offset nibbles are -8..7: %s" % (where, tok))
    return (y & 15) << 4 | (x & 15)


def _parse(texts):
    """[(file, text)] -> list of (where, words, effect, segment start) and labels."""
    items = []
    for fname, text in texts:
        effect = None
        seg = None
        for ln, raw in enumerate(text.splitlines(), 1):
            where = "%s:%d" % (fname, ln)
            line = raw.split("#", 1)[0].strip()
            if not line:
                continue
            m = _ALIAS_RE.match(line)
            if m:
                items.append((where, ["@alias", m.group(1), m.group(2), int(m.group(3))], effect, seg))
                continue
            m = _LABEL_RE.match(line)
            if m:
                items.append((where, ["@label", m.group(1)], effect, seg))
                line = m.group(2).strip()
                if not line:
                    continue
            words = line.split()
            if words[0] == ".org":
                if len(words) != 2:
                    raise AnimError("%s: .org ADDRESS" % where)
                seg = _parse_addr(words[1], where)
                items.append((where, ["@org", seg], effect, seg))
                continue
            if words[0] in (".actor", ".effect"):
                effect = words[0] == ".effect"
                continue
            if seg is None:
                raise AnimError("%s: data before .org" % where)
            items.append((where, words, effect, seg))
    return items


def layout(texts):
    """-> (labels {name: ROM address}, items with addresses)."""
    items = _parse(texts)
    labels = {}
    aliases = []
    pc = None
    placed = []
    for where, words, effect, seg in items:
        if words[0] == "@alias":
            aliases.append((where, words[1], words[2], words[3]))
            continue
        if words[0] == "@org":
            pc = words[1]
            continue
        if words[0] == "@label":
            if words[1] in labels:
                raise AnimError("%s: label %s defined twice" % (where, words[1]))
            labels[words[1]] = pc
            continue
        n = _item_size(words, effect, where)
        placed.append((pc, where, words, effect))
        pc += n
    for where, name, target, k in aliases:
        if name in labels:
            raise AnimError("%s: label %s defined twice" % (where, name))
        if target not in labels:
            raise AnimError("%s: unknown label %s" % (where, target))
        labels[name] = labels[target] + k
    return labels, placed


def pointer_fields(texts):
    """[(file name, text)] -> [(ROM address, target ROM address)] of every 16-bit word the listing
    writes from a label (`.word` / `anim` tokens, `call` operands): the pointers inside the
    animation data, for the relocation tools (tools/dis/reloc.py writes them as pointer fields so
    that they follow the link in a shifted build)."""
    labels, placed = layout(texts)
    out = []
    for pc, where, words, effect in placed:
        op = words[0]
        if op in (".word", "anim"):
            for i, t in enumerate(words[1:]):
                if t[0] not in "$0123456789" and t in labels:
                    out.append((pc + 2 * i, labels[t]))
        elif op == "call" and len(words) == 2 and words[1] in labels:
            out.append((pc + 1, labels[words[1]]))
    return out


def assemble(texts):
    """[(file name, text)] -> ({ROM address: byte}, labels)."""
    labels, placed = layout(texts)
    image = {}

    def resolve(name, where):
        if name not in labels:
            raise AnimError("%s: unknown label %s" % (where, name))
        return labels[name]

    def word(tok, where):
        if tok[0] in "$0123456789":
            return _num(tok, where, 16)
        a = resolve(tok, where)
        return a & 0xFFFF

    for pc, where, words, effect in placed:
        op = words[0]
        if op == ".byte":
            data = bytes(_num(t, where) for t in words[1:])
        elif op in (".word", "anim"):
            data = b"".join(word(t, where).to_bytes(2, "little") for t in words[1:])
        elif op == ".fill":
            data = bytes([_num(words[2], where)]) * _num(words[1], where, 24)
        elif op == "frames":
            out = bytearray()
            for t in words[1:]:
                if t.startswith("$"):
                    out += _num(t, where, 16).to_bytes(2, "little")
                    continue
                mm = _FL_RE.match(t)
                if not mm or int(mm.group(1)) > 255:
                    raise AnimError("%s: frame-list entry is N[h][v] or $XXXX: %s" % (where, t))
                out += bytes([(0x40 if mm.group(2) else 0) | (0x80 if mm.group(3) else 0),
                              int(mm.group(1))])
            data = bytes(out)
        elif op == "offsets":
            data = bytes(_offset_byte(t, where) for t in words[1:])
        elif op == "piece":
            data = _pieces.encode(words, where)
        else:
            def res(name):
                a = resolve(name, where)
                if a >> 16 != BANK:
                    raise AnimError("%s: call target %s is not in bank $D1" % (where, name))
                return a & 0xFFFF
            try:
                data = encode_cmd(words, effect, where, res)
            except ScriptError as e:
                raise AnimError(str(e))
        for i, b in enumerate(data):
            a = pc + i
            if a in image:
                raise AnimError("%s: %s is written twice" % (where, fa(a)))
            image[a] = b
    return image, labels


def range_bytes(image, start, end):
    missing = [a for a in range(start, end) if a not in image]
    if missing:
        raise AnimError("%s-%s: %d byte(s) not produced (first %s)" % (
            fa(start), fa(end), len(missing), fa(missing[0])))
    return bytes(image[a] for a in range(start, end))


def check_coverage(image):
    inside = set()
    for s, e, *_ in RANGES:
        inside.update(range(s, e))
    extra = sorted(a for a in image if a not in inside)
    if extra:
        raise AnimError("bytes outside the claimed ranges, first %s" % fa(extra[0]))


# sprite piece lists (banks $D0/$D3/$D4) share the listing grammar: pieces.py
from . import pieces as _pieces  # noqa: E402

RANGES.extend(_pieces.RANGES)
FILES.append((_pieces.FILE, [(r[0], r[1]) for r in _pieces.RANGES]))
