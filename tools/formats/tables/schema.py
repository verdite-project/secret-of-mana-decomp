"""The record tables: where they are and what their columns are.

Every column name is backed by the code that reads it; the reader addresses and the
evidence are in docs/formats/tables.md.  Columns whose reader was not found, or whose
effect is not understood, are `unk_NN` (NN = offset in the record, hex).

Object record fields mentioned below are offsets into the $200-byte record at
7E:E000 + $200 * slot (characters in slots 0-2, monsters and other objects after them).
"""

from .codec import Table, Field, Sub, u8, u16, u24, flags, bits, raw, unk
from . import names as N
from .shops import Shops
from .ring import RingAngles

# ---- enums and bit names ---------------------------------------------------------------

# Weapon type = weapon record byte 0 for the players' weapons; it selects the weapon-level
# nibble (C0:48E6) and the order matches the weapon groups of the string table and the
# weapon type names of the status screen (C7:784C).
WEAPON_TYPES = ["glove", "sword", "axe", "spear", "whip", "bow", "boomerang", "javelin"]

# Element bits (spell byte $3C, armour byte 6, monster byte $0F): bit n is the element of
# the spells of one elemental spirit (spell table order: Gnome 0-5, Undine 6-11,
# Salamando 12-17, Sylphid 18-23, Luna 24-29, Dryad 30-35, Shade 36-38, Lumina 39-41).
# C0:4A2D / C0:4A53 swap the pairs (0,1) (2,3) (4,5) to build the opposite-element mask.
ELEMENTS = ["earth", "wind", "water", "fire", "dark", "light", "moon", "tree"]

# Armour byte 0, stat bonuses of C0:4B7D/C0:4B90 (+5 each to the stat in RAM order
# $188-$18B); bit 7 is returned by C0:7A02 together with the wearer bits.
ARMOR_FLAGS = [None, "int_bonus", "con_bonus", "agi_bonus", "str_bonus", None, None, None]

# Armour byte 5 bits 5-7, returned by C0:7A02 (bit 7 of byte 0 >> 0, byte 5 & $E0 >> 1)
# to the equip menu; which bit is which character is not shown by the code read so far.
# Kept as a 3-bit number.

# Monster byte $19 (C0:5697 and C0:4278): bit 0 -> $1B1 bit 0, bit 7 -> $1B1 bit 1,
# bit 6 -> $1B1 bit 2; bits 1-4 select the object type $F9 + n the monster turns into
# when it dies (C0:4278).
# Monster byte $1A (C0:56C3): low nibble -> magicLevels ($1C4, read by Spell_GetMagicLevel),
# high nibble -> weaponLevels ($1C0, read by Stats_GetWeaponLevel for monsters).
# Monster byte $0E -> absorbFlags ($192): bit 5 / bit 6 reverse HP / MP absorption.
ABSORB_FLAGS = [None, None, None, None, None, "reverse_hp_absorb", "reverse_mp_absorb", None]


def pieces(off, name, bank):
    """A piece table address (bank $D3 or $D0) as a label of the anim codec (pieces.txt)."""
    return Field(off, 2, [Sub(name, 0, 16, "pieces_d%X" % (bank & 0xF))])


def script(off, name):
    """A word that addresses an animation / effect script in bank $D1 (anim codec label)."""
    return Field(off, 2, [Sub(name, 0, 16, "script")])


def spell_block(n):
    """Spell record block n (1-6) at +8n: chosen by the cast level (Spell_GetEffectBlockOffset
    C1:86DA: levels 0-1 -> 1, 2-3 -> 2, 4-5 -> 3, 6-7 -> 4, 8 -> 5, 8 on several targets -> 6)."""
    o = 8 * n
    return [u8(o, "b%d_colors" % n, "hex"),          # effectColorSet (C1:879A, C1:8802)
            u8(o + 1, "b%d_kind" % n, "hex"),        # missile kind $110/$120/$130 (C1:8BB6)
            pieces(o + 2, "b%d_pieces" % n, 0xD3),     # piece table, actor +$6A (C1:87A8, C1:885A)
            script(o + 4, "b%d_missile" % n),        # missile effect script (C1:87AF)
            script(o + 6, "b%d_target" % n)]         # effect script on the target (C1:8853)

# Drop byte 2 bits 6-7 (C8:E12C): which of drop_a / drop_b is paid as gold (C0:39CF)
# and which is given as an item (C0:58DB, or C8:E199 for values >= $80).
DROP_KINDS = ["gold", "item", "a_gold_b_item", "a_item_b_gold"]

CHARS = ["char0", "char1", "char2"]

# ---- tables ----------------------------------------------------------------------------

T = []

# D0:1000  weapons and monster attacks: 256 x 12 (index = object field $1E3 / $1E8)
T.append(Table(
    "weapons", 0xD01000, 12, 256,
    [
        u8(0, "weapon_type", "enum", WEAPON_TYPES),
        bits(1, 1, ("wis_bonus", 0, 2, "bonus"), ("int_bonus", 2, 2, "bonus"),
             ("con_bonus", 4, 2, "bonus"), ("agi_bonus", 6, 2, "bonus")),
        bits(2, 1, ("str_bonus", 0, 2, "bonus"), ("unk_02_bits", 2, 6, "hex")),
        u8(3, "gfx_set", "hex"),
        u8(4, "color_set", "hex"),
        flags(5, 1, "species", None),
        u8(6, "critical"),
        u8(7, "hit_pct"),
        u8(8, "attack"),
        u16(9, "status", "hex"),
        u8(11, "status_chance"),
    ],
    "Stats_Weapons", "weapons (rows $00-$47) and monster attacks",
    row_names=N.group(N.WEAPON, 0x48),
    doc=["rows $00-$47: the players' weapons, 9 per weapon type; the other rows are used",
         "through monster bytes $17/$18 (object fields $1E8/$1E9)"]))

# D0:1C00  monsters: 128 x 29 (index = object type, C0:55EC)
T.append(Table(
    "monsters", 0xD01C00, 29, 128,
    [
        u8(0x00, "level"),
        u16(0x01, "hp"),
        u8(0x03, "mp"),
        u8(0x04, "strength"),
        u8(0x05, "agility"),
        u8(0x06, "intelligence"),
        u8(0x07, "wisdom"),
        u8(0x08, "evade_pct"),
        u16(0x09, "defense"),
        u8(0x0B, "magic_evade_pct"),
        u16(0x0C, "magic_defense"),
        flags(0x0E, 1, "absorb_flags", ABSORB_FLAGS),
        flags(0x0F, 1, "elements", ELEMENTS),
        u16(0x10, "exp"),
        u8(0x12, "spell_power_lo"),
        u8(0x13, "spell_power_hi"),
        u16(0x14, "status_protect", "hex"),
        unk(0x16),
        u8(0x17, "weapon", "hex"),
        u8(0x18, "weapon_far", "hex"),
        bits(0x19, 1, ("flag_0", 0, 1, "dec"), ("death_type", 1, 4, "dec"),
             ("unk_19_bit5", 5, 1, "dec"), ("flag_6", 6, 1, "dec"), ("flag_7", 7, 1, "dec")),
        bits(0x1A, 1, ("magic_level", 0, 4, "dec"), ("weapon_level", 4, 4, "dec")),
        u16(0x1B, "gold"),
    ],
    "Stats_Monsters", "monster stats",
    row_names=N.group(N.MONSTER, 0x80)))

# D0:2A80  8 x 4, index = object field $177 & 7 (C1:8707)
T.append(Table(
    "spell_2a80", 0xD02A80, 4, 8,
    [bits(0, 1, ("colors_c01", 0, 4, "hex"), ("colors_c2", 4, 4, "hex")), unk(1),
     pieces(2, "pieces", 0xD0)],
    "Spell_SpiritCasterTable", "by spellSpirit (Spell_StartEffect C1:8707): caster colour-set nibbles, piece table"))

# D0:2AA0  spells: 42 x 64 (index & $7F, C1:8654 ...), then $FF filler to D0:3A30
T.append(Table(
    "spells", 0xD02AA0, 64, 42,
    [
        script(0x00, "cast_script"),                 # caster's effect script (Spell_StartEffect)
        u16(0x02, "tiles", "hex"),                   # effect tiles, levels 0-7 (Spell_LoadEffectTiles)
        u16(0x04, "tiles_l8", "hex"),                # level 8, one target
        u16(0x06, "tiles_l8_multi", "hex"),          # level 8, several targets
    ] + spell_block(1) + spell_block(2) + spell_block(3) + spell_block(4) + spell_block(5)
      + spell_block(6) + [
        u8(0x38, "targeting", "hex"),
        unk(0x39),
        u8(0x3A, "char_power"),
        u8(0x3B, "hit_pct"),
        flags(0x3C, 1, "element", ELEMENTS),
        u16(0x3D, "status", "hex"),
        u8(0x3F, "mp_cost"),
    ],
    "Stats_Spells", "spells", fill=0x3A30 - 0x3520,
    row_names=N.group(N.SPELL, 0x2A)))

# D0:3A30  32 bytes, no reader found
T.append(Table(
    "unref_3a30", 0xD03A30, 2, 16, [unk(0, 2)],
    "Unused_Stats_FlagWords", "16 words between the spell filler and the drop table; no reader found"))

# D0:3A50  drops: 128 x 5 (index = object type: C0:56FE byte 0, C8:E0B0 bytes 1-4)
T.append(Table(
    "drops", 0xD03A50, 5, 128,
    [
        bits(0, 1, ("chest_chance", 0, 6, "dec"), ("chest_always", 6, 1, "dec"),
             ("unk_00_bit7", 7, 1, "dec")),
        bits(1, 1, ("unk_01_lo", 0, 4, "hex"), ("agility_check", 4, 4, "dec")),
        bits(2, 1, ("unk_02_lo", 0, 3, "hex"), ("drop_b_chance", 3, 3, "dec"),
             ("kind", 6, 2, "enum", DROP_KINDS)),
        u8(3, "drop_a", "hex"),
        u8(4, "drop_b", "hex"),
    ],
    "Stats_MonsterDrops", "monster treasure (chest) table",
    row_names=N.group(N.MONSTER, 0x80)))

# D0:3CD0  256 increasing words, no reader found
T.append(Table(
    "unref_3cd0", 0xD03CD0, 2, 256, [u16(0, "unk_00")],
    "Unused_Stats_RisingWords", "256 increasing words; no reader found"))

# D0:3ED0  armour: 64 x 10 (index & $3F, C0:7A02 / C0:4860), record 63 all $FF
T.append(Table(
    "armor", 0xD03ED0, 10, 64,
    [
        flags(0, 1, "flags", ARMOR_FLAGS),
        u8(1, "defense"),
        u8(2, "evade_pct"),
        u8(3, "magic_defense"),
        u8(4, "magic_evade_pct"),
        bits(5, 1, ("unk_05_lo", 0, 5, "hex"), ("wearers", 5, 3, "hex")),
        flags(6, 1, "elements", ELEMENTS),
        u16(7, "status_protect", "hex"),
        unk(9),
    ],
    "Stats_Armor", "armour (head, body, accessory)",
    row_names=N.group(N.ARMOR, 0x40)))

# D0:4150  items: 12 x 16 (index * 16, C1:DC48 / C0:54E7)
T.append(Table(
    "items", 0xD04150, 16, 12,
    [
        unk(0x00), unk(0x01),
        u8(0x02, "amount"),
        unk(0x03), unk(0x04), unk(0x05), unk(0x06),
        u8(0x07, "color_set", "hex"),                # effectColorSet (C2:B49E)
        u16(0x08, "tiles", "hex"),                   # effect tiles (Item_LoadEffectTiles C1:86C6)
        pieces(0x0A, "pieces", 0xD3),                # piece table, actor +$6A (C2:B4F6)
        script(0x0C, "effect_script"),               # effect script, bank $D1 (C2:B4EF)
        unk(0x0E, 2),
    ],
    "Stats_Items", "items",
    row_names=N.group(N.ITEM, 0x0C)))

# D0:4210  character stats per level: 3 characters x 99 levels x 8 (C0:464F)
T.append(Table(
    "levels", 0xD04210, 8, 3 * 99,
    [
        u16(0, "max_hp"),
        u8(2, "max_mp"),
        u8(3, "strength"),
        u8(4, "agility"),
        u8(5, "constitution"),
        u8(6, "intelligence"),
        u8(7, "wisdom"),
    ],
    "Stats_CharacterLevels", "character stats by level (index (type - $80) * 99 + level)",
    info_cols=[("(character)", lambda rom, i: CHARS[i // 99]),
               ("(level)", lambda rom, i: str(i % 99))]))

# D0:4B58  experience to next level: 99 x 3 (C0:464F), then one $FF byte
T.append(Table(
    "exp", 0xD04B58, 3, 99,
    [u24(0, "exp_next")],
    "Stats_ExpToNextLevel", "experience for the next level, by level", fill=1,
    info_cols=[("(level)", lambda rom, i: str(i))]))

# D0:BDC1  attack stats of non-weapon attackers: 115 x 7 (index = object field $1E3, C0:45D6)
T.append(Table(
    "attacks", 0xD0BDC1, 7, 115,
    [
        u8(0, "species", "hex"),
        flags(1, 1, "element", ELEMENTS),
        u8(2, "hit_pct"),
        u8(3, "attack"),
        u16(4, "status", "hex"),
        u8(6, "status_chance"),
    ],
    "Stats_SpecialAttacks", "attack stats loaded by C0:45D6 in place of weapon stats"))

T.append(Shops())


def _shop_id_name(rom, i):
    """ring_entries row i = item id i + 1 (D0:CF61: `DEC A / ASL A / LDA D8:FD7E,X`)."""
    iid = i + 1
    if 0x7B <= iid < 0xBA:
        return N.string(rom, 0x7FF + iid)
    if 0xBA <= iid < 0xC6:
        return N.string(rom, 0x800 + iid)
    return ""


# D8:FD60  8 words: offsets from D8:FD60 into the entry table (D0:C893 uses +2 as the base
# for the ids of the list at $18C0; D0:CFA5 reads entry $1809); last word $FFFF
T.append(Table(
    "ring_offsets", 0xD8FD60, 2, 8, [u16(0, "offset", "hex")],
    "RingMenu_EntryGroupOffsets", "offsets from D8:FD60 into the ring entry words (D0:C893, D0:CFA5)"))

# D8:FD70  7 words: addresses of 6-word groups of the entry table (D0:D047, index X)
T.append(Table(
    "ring_groups", 0xD8FD70, 2, 7, [u16(0, "address", "hex")],
    "RingMenu_SpiritSpellGroups", "addresses (bank $D8) of the 6-entry spell groups of the ring entry words, one per spirit (D0:D047)"))

# D8:FD7E  204 words, index = item id - 1 (D0:CF61 for shop lists; also reached through
# ring_offsets / ring_groups).  Low byte = icon number (96-byte icons of Gfx_MenuIcons,
# Icons_Build), high byte = icon palette (5 colours at D2:C900 + 10 * n,
# RingMenu_BuildPalettes); bit 7 of the low byte of a spell entry is split off as a flag
# (RingMenu_AddSpellEntry, D0:D058).
T.append(Table(
    "ring_entries", 0xD8FD7E, 2, 204,
    [bits(0, 2, ("icon", 0, 8, "dec"), ("icon_palette", 8, 8, "dec"))],
    "RingMenu_Entries", "ring menu entry word per item id (index id - 1)",
    row_names=_shop_id_name,
    doc=["row n = item id n + 1 ($7B + k = armour k, $BA + k = item k, as in shops.txt)"]))

T.append(RingAngles())

TABLES = T
BY_NAME = {t.name: t for t in T}
