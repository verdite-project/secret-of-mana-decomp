"""mkcover2.py -- job lists for boss fights, spell casts and monsters from the forced state, see docs/emulator-harness.md.

    python tools/emu/mkcover2.py bosses NAME [--frames 7000] [--seeds 1]
    python tools/emu/mkcover2.py spells NAME [--frames 20000] [--seeds 1] [--maps 169,198,...]
    python tools/emu/mkcover2.py monsters NAME [--frames 3000]
    python tools/emu/mkcover2.py list-bosses

Everything starts from build/emu/states/partyF.mss (forced: hp 999, weapon / magic levels 8,
every spell known, MP 99) and adds, per job:

- MAGIC8: magicExp ($1D8-$1DF of the girl and the sprite) = $FF, so a level-8 caster really
  casts at level 8 (Spell_SetCastLevel drops a character at level 8 to 7 unless a random
  number is below magicExp; partyF has magicExp 0, so jobs without this poke never cast at level 8:
  the only level whose effect blocks select the Fx kinds $0C-$0E, Fx_RunSpellEffect)
- KEEP_ALIVE: hp of the three characters and MP of the two casters rewritten every frame.

bosses: one job per (boss monster type $57-$7F, map entity that places it): the entity's
event flag (7E:CF00 + flag) is poked into its [min, max] range before the warp, then the party
warps through a door record into that map and plays `fight`; monster hp is cut to 60 / 30 /
10 / 1 percent at fixed times so the boss goes through its phases and its death sequence.
spells: `cast2` (every character x spirit x spell through the ring menu) in maps with monsters,
at magic levels 8 (MAGIC8) and, with --levels, lower levels.
monsters: one job per map that places a monster type (< $57), `fight` for --frames.
Door records (C8:3000 + 4 n, map = byte 0 + bit 0 of byte 1) and map entities
(assets/maps/maps/NNN.json, written by tools/formats/maps) are read at generation time.
"""
import argparse
import glob
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

STATE = "build/emu/states/partyF.mss"
MAGIC8 = [["7EE3D8", "FF" * 8], ["7EE5D8", "FF" * 8]]
KEEP_ALIVE = [["7EE182", "E703"], ["7EE382", "E703"], ["7EE582", "E703"], ["7EE386", "63"], ["7EE586", "63"]]
HP_STEPS = [[1500, 60], [3000, 30], [4500, 10], [5600, 0]]
SLOW_HP_STEPS = [[3000, 50], [6000, 20], [8000, 5], [9000, 0]]


def doors_by_map():
    d = open(os.path.join(ROOT, "baserom.sfc"), "rb").read()
    out = {}
    for n in range(1024):
        o = 0x083000 + 4 * n
        out.setdefault(d[o] | ((d[o + 1] & 1) << 8), []).append(n)
    return out


def entities():
    """(map, entity dict) of every map entity."""
    for p in sorted(glob.glob(os.path.join(ROOT, "assets", "maps", "maps", "*.json"))):
        mp = int(os.path.basename(p)[:3], 16)
        for e in json.load(open(p, encoding="utf-8"))["entities"]:
            yield mp, e


def boss_targets():
    seen, out = set(), []
    for mp, e in entities():
        t = int(e["type"][1:], 16)
        if not 0x57 <= t < 0x80:
            continue
        key = (t, mp, e["flag"], e["min"], e["max"])
        if key in seen:
            continue
        seen.add(key)
        out.append(key)
    return out


def job(jid, warp, frames, seed, profile, pokes=(), opt=None, **kw):
    j = {"id": jid, "state": STATE, "pokes": MAGIC8 + list(pokes), "action": {"warp": warp},
         "frames": frames, "seed": seed, "profile": profile, "profile_opt": opt or {},
         "input_after": 240, "set": "forced", "repoke": KEEP_ALIVE}
    j.update(kw)
    return j


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("kind", choices=("bosses", "spells", "monsters", "flight", "weapons", "list-bosses"))
    ap.add_argument("name", nargs="?")
    ap.add_argument("--frames", type=int)
    ap.add_argument("--seeds", type=int, default=1)
    ap.add_argument("--seed0", type=int, default=1)
    ap.add_argument("--maps", default="")
    ap.add_argument("--levels", default="8")
    ap.add_argument("--door-index", type=int, default=0, help="which door record into the map (bosses)")
    ap.add_argument("--slow", action="store_true", help="bosses: hp cuts at 3000/6000/8000/9000 frames")
    args = ap.parse_args(argv)
    dm = doors_by_map()
    jobs_out = []
    if args.kind == "list-bosses":
        for t, mp, fl, lo, hi in boss_targets():
            print("type %02X map %03X flag %s %d-%d doors %s" % (t, mp, fl, lo, hi, dm.get(mp, [])[:6]))
        return
    if args.kind == "bosses":
        fr = args.frames or 7000
        for t, mp, fl, lo, hi in boss_targets():
            ds = dm.get(mp, [])
            if not ds:
                print("no door into map %03X (type %02X)" % (mp, t))
                continue
            for s in range(args.seeds):
                door = ds[(args.door_index + s) % len(ds)]
                v = lo if s % 2 == 0 else hi
                pokes = [["%06X" % (0x7ECF00 + int(fl[1:], 16)), "%02X" % v]] if fl != "$00" else []
                jobs_out.append(job("%s_t%02X_m%03X_f%d_s%d" % (args.name, t, mp, v, args.seed0 + s), door, fr,
                                    1000 * (args.seed0 + s) + t, "fight", pokes, {"fight_cast": 0.06},
                                    monster_hp=SLOW_HP_STEPS if args.slow else HP_STEPS))
    elif args.kind == "spells":
        fr = args.frames or 20000
        maps = [int(m, 16) for m in args.maps.split(",") if m] or [0x169, 0x03C, 0x136, 0x0D5, 0x06F, 0x1AE]
        levels = [int(v) for v in args.levels.split(",")]
        i = 0
        for lv in levels:
            lvpoke = [["7EE3C4", ("%X%X" % (lv, lv)) * 4], ["7EE5C4", ("%X%X" % (lv, lv)) * 4]]
            for mp in maps:
              for s in range(args.seeds):
                i += 1
                ds = dm.get(mp, [])
                jobs_out.append(job("%s_L%d_m%03X_s%d" % (args.name, lv, mp, args.seed0 + s), ds[0], fr,
                                    7000 + 31 * i + s, "cast2", lvpoke, {"rounds": 1}))
    elif args.kind == "monsters":
        # greedy: maps that together place every monster type < $57, most new types first;
        # the event flags of that map's monster entities are poked into their ranges
        fr = args.frames or 3000
        bymap = {}
        for mp, e in entities():
            t = int(e["type"][1:], 16)
            if t < 0x57 and dm.get(mp):
                bymap.setdefault(mp, []).append((t, e))
        left = set(t for v in bymap.values() for t, _ in v)
        while left:
            mp = max(bymap, key=lambda k: (len(left & set(t for t, _ in bymap[k])), -k))
            new = left & set(t for t, _ in bymap[mp])
            if not new:
                break
            left -= new
            pokes, seen = [], set()
            for t, e in bymap[mp]:
                if e["flag"] != "$00" and e["flag"] not in seen:
                    seen.add(e["flag"])
                    pokes.append(["%06X" % (0x7ECF00 + int(e["flag"][1:], 16)), "%02X" % e["min"]])
            for s in range(args.seeds):
                jobs_out.append(job("%s_m%03X_s%d" % (args.name, mp, args.seed0 + s), dm[mp][s % len(dm[mp])], fr,
                                    500 + mp + 97 * s, "fight", pokes, {"fight_cast": 0.03}))
            print("map %03X: types %s" % (mp, " ".join("%02X" % t for t in sorted(new))))
    elif args.kind == "weapons":
        # every weapon of the weapon ring equipped in turn, charged attacks, in monster maps;
        # then the item ring entry by entry
        fr = args.frames or 8000
        maps = [int(m, 16) for m in args.maps.split(",") if m] or [0x0F9, 0x193, 0x01E, 0x028]
        for i, mp in enumerate(maps):
            jobs_out.append(job("%s_w_m%03X" % (args.name, mp), dm[mp][0], fr, 300 + i, "weapons", (),
                                {"per": 700}))
        for i, mp in enumerate(maps[:2]):
            jobs_out.append(job("%s_i_m%03X" % (args.name, mp), dm[mp][0], 4000, 400 + i, "items", ()))
    elif args.kind == "flight":
        # party3w (legit: its inventory came from give_item) uses the Flammie Drum (item ring
        # entry 7) in the first area, then flies at random: flight, altitude, the globe and
        # flat-map overview screens, landing; plus the spot-2 triggers $D00-$D1F (scripted
        # auto flight to 32 places of the world map, then the landing map)
        fr = args.frames or 6000
        for s in range(args.seeds):
            jobs_out.append({"id": "%s_drum_s%d" % (args.name, args.seed0 + s), "state": "build/emu/states/party3w.mss",
                             "pokes": [], "action": None, "frames": fr, "seed": 4000 + 13 * s, "profile": "drum",
                             "profile_opt": {"entry": 7}, "input_after": 0, "set": "legit"})
        for i in range(0, 0x20, 2):
            jobs_out.append({"id": "%s_spot%03X" % (args.name, 0xD00 + i),
                             "state": "build/emu/states/party3w.mss", "pokes": [],
                             "action": {"trigger": 0xD00 + i}, "frames": 2400, "seed": 900 + 7 * i,
                             "profile": "fly", "input_after": 60, "set": "legit"})
    base = os.path.join(ROOT, "build", "emu", "batch", args.name)
    os.makedirs(base, exist_ok=True)
    with open(os.path.join(base, "jobs.jsonl"), "w", encoding="utf-8", newline="\n") as f:
        for j in jobs_out:
            f.write(json.dumps(j) + "\n")
    print("%s: %d jobs -> %s" % (args.name, len(jobs_out), os.path.join(base, "jobs.jsonl")))


if __name__ == "__main__":
    main()
