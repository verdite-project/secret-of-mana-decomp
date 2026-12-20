; data/bank_d8_0000.s
; D8:0000-D9:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D8"

.export SetupGfx_Entry36, Shop_Data, RingMenu_EntryGroupOffsets, RingMenu_SpiritSpellGroups
.export RingMenu_Entries, RingMenu_DiscardEntryWord, RingMenu_Angles

Gfx_ObjTiles_Type15:
    .incbin "assets/gfx/sprites/D80000.bin"

Gfx_ObjTiles_Type04:
    .incbin "assets/gfx/sprites/D80540.bin"

Gfx_ObjTiles_Type33:
    .incbin "assets/gfx/sprites/D80C80.bin"

Gfx_ObjTiles_Type45:
    .incbin "assets/gfx/sprites/D81240.bin"

Gfx_ObjTiles_Type0A:
    .incbin "assets/gfx/sprites/D81800.bin"

Gfx_ObjTiles_Type01:
    .incbin "assets/gfx/sprites/D81B80.bin"

Gfx_ObjTiles_Type28:
    .incbin "assets/gfx/sprites/D82540.bin"

Gfx_ObjTiles_Type25:
    .incbin "assets/gfx/sprites/D82E00.bin"

Gfx_ObjTiles_Type18:
    .incbin "assets/gfx/sprites/D83A40.bin"

Gfx_ObjTiles_Type3A:
    .incbin "assets/gfx/sprites/D84300.bin"

Gfx_ObjTiles_Type22:
    .incbin "assets/gfx/sprites/D84B80.bin"

Gfx_ObjTiles_Type21:
    .incbin "assets/gfx/sprites/D85180.bin"

Gfx_ObjTiles_Type07:
    .incbin "assets/gfx/sprites/D85640.bin"

Gfx_ObjTiles_Type13:
    .incbin "assets/gfx/sprites/D85D40.bin"

Gfx_ObjTiles_TypeEA:
    .incbin "assets/gfx/sprites/D86540.bin"
    .res 480, $00

SetupGfx_Entry36:
    .incbin "assets/lz/lz_D877E0.lz"
    .res 734, $00

Gfx_ObjTiles_Type05:
    .incbin "assets/gfx/sprites/D88000.bin"

Gfx_ObjTiles_Type09:
    .incbin "assets/gfx/sprites/D88B00.bin"

Gfx_ObjTiles_Type08:
    .incbin "assets/gfx/sprites/D893C0.bin"

Gfx_ObjTiles_Type06:
    .incbin "assets/gfx/sprites/D89BC0.bin"

Gfx_ObjTiles_Type39:
    .incbin "assets/gfx/sprites/D8AC00.bin"

Gfx_ObjTiles_Type3B:
    .incbin "assets/gfx/sprites/D8B180.bin"

Gfx_ObjTiles_Type26:
    .incbin "assets/gfx/sprites/D8BAC0.bin"

Gfx_ObjTiles_Type3E:
    .incbin "assets/gfx/sprites/D8C6C0.bin"

Gfx_ObjTiles_Type10:
    .incbin "assets/gfx/sprites/D8E040.bin"

Gfx_ObjTiles_Type23:
    .incbin "assets/gfx/sprites/D8EE00.bin"

Gfx_ObjTiles_TypeFC:
    .incbin "assets/gfx/sprites/D8F900.bin"

Shop_Data:
    .incbin "assets/tables/shops.bin"
    .res 83, $00

; 8 words: offsets from here into the ring entry words, the last $FFFF (Icons_LoadEntryWords,
; RingMenu_LoadRingEntries, RingMenu_LoadSpiritEntries, RingMenu_LoadSettingEntries, RingMenu_AddEntry).
RingMenu_EntryGroupOffsets:
    .incbin "assets/tables/ring_offsets.bin"

; 7 words: address of the 6-entry spell group of each spirit in the ring entry words (RingMenu_CollectEntries).
RingMenu_SpiritSpellGroups:
    .incbin "assets/tables/ring_groups.bin"

RingMenu_Entries:
    .incbin "assets/tables/ring_entries.bin"

; The discard entry's ring entry word, the word after RingMenu_Entries: appended to field armour
; rings by RingMenu_RotateToCursor, compared by RingMenu_SetCentre and RingMenu_MarkSelectedEntry.
RingMenu_DiscardEntryWord:
    .incbin "rom/D8FF16.bin"

RingMenu_Angles:
    .incbin "assets/tables/ring_angles.bin"
