"""Names for informational columns, read from the string table of the event block `ca`.

The string table is the part of the `$CA` script block reached by event ids `$800-$9FF`
(pointer at CA:0000 + 2 * (id - $400), offset in bank $CA; docs/formats/event-script.md).
Its groups mirror the stat tables (docs/formats/text.md, "Sub-strings"):

    $800 + n  spell n (n < $2A), then the eight elemental spirits
    $832 + n  weapon n (n < $48: 8 weapon types x 9)
    $87A + n  armour n (n < $40: head, body, accessory, as in D0:3ED0)
    $8BA + n  item n (n < $0C)
    $8CF + n  monster / object type n (n < $80)
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from event import text as T     # noqa: E402

CA = 0x0A0000

SPELL, WEAPON, ARMOR, ITEM, MONSTER = 0x800, 0x832, 0x87A, 0x8BA, 0x8CF

_cache = {}


def string(rom, sid):
    """String `sid` ($800-$9FF) as plain text ('' when it does not decode as text)."""
    key = (id(rom), sid)
    if key in _cache:
        return _cache[key]
    p = CA + 2 * (sid - 0x400)
    off = CA + (rom[p] | rom[p + 1] << 8)
    end = off
    while end < len(rom) and rom[end] != 0 and rom[end] >= 0x50:
        end += T.token_length(rom, end)
    res = ""
    if rom[end] == 0:
        try:
            res = T.decode_tokens(rom[off:end])
        except Exception:      # noqa: BLE001 - informational only
            res = ""
    res = res.replace("\t", " ").replace("\n", " ").strip()
    _cache[key] = res
    return res


def group(base, count):
    """-> fn(rom, i): name of entry i of a string-table group, '' past its end."""
    def fn(rom, i):
        return string(rom, base + i) if i < count else ""
    return fn


# Types $80-$FF have no name string; these are named from what the code or the set-up data shows
# them to be (pool agent, docs/handoff/pool.md).  Evidence:
#   $99  the shop code treats it specially: Shop_AdjustPrice C0:7CD4 doubles the buying price when
#        shopkeeperType (= typeId of the actor the shop was opened on, RingMenu_LoadShopkeeperPalette)
#        is $99; and the map entities of type $99 run events that reach shop_buy / shop_sell in 9
#        entity records (map entity lists C8:7000, event scripts followed through call/jump)
#   $CF  map entities of type $CF reach shop_buy / shop_sell in 10 entity records
#   $EA  Spell_ApplyToTarget C8:E6D4 lets spells hit it even when dead (cmp #$EA at C8:E774), Spell_Analyzer C8:EC00
#        opens it (hpMax = $FF) when its drop byte 1 low nibble <= the caster's skill level, menu
#        targeting bit 5 selects it (menuTargeting): the magic-locked object
EVIDENCE_TYPE_NAMES = {
    0x99: "ShopkeeperDoublePrice",
    0xCF: "Shopkeeper",
    0xEA: "MagicLock",
}


def type_label_names(rom):
    """{object type: identifier} for the monster types ($00-$7F) whose name string is unique and
    has letters: `Mantis Ant` -> `MantisAnt`, `Doom's Wall` -> `DoomsWall`.  Used for labels that
    were named by type number (`AnimTable_Type57` -> `AnimTable_MantisAnt`): the stats table and
    this string group are both indexed by the object type (docs/formats/tables.md).  Types whose
    name is shared (the three `Mech Rider` types) or empty keep their number."""
    import collections
    import re
    out = dict(EVIDENCE_TYPE_NAMES)
    raw = {n: string(rom, MONSTER + n) for n in range(0x80)}
    count = collections.Counter(raw.values())
    for n, s in raw.items():
        words = re.findall(r"[A-Za-z0-9]+", s.replace("'", ""))
        if not words or count[s] > 1 or not words[0][0].isalpha():
            continue
        out[n] = "".join(w[0].upper() + w[1:] for w in words)
    return out
