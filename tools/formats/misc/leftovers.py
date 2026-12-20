"""Effect (Fx) data in bank DC, ring menu messages and tables in bank D9, and text and tables that
nothing reads any more (data5).

Readers and formats: docs/formats/effects.md (Fx), docs/formats/text.md (strings),
docs/formats/tables.md ("Engine tables").  No game data here: addresses, kinds, names and the
routines that read them.
"""

from misc.layout import TablePart

FX = TablePart("fx_effects.txt", "Effect definitions, VRAM block lists, sprite frames and register tables in bank DC (tools/formats/misc/leftovers.py).  Format: docs/formats/effects.md.", [
    (0xDCF800, 0xDCF907, "fx_effects_f800", "Fx_EffectData",
     "effect data read with X - $F800 as the index of DC:F800 (Fx_LoadEffect C1:37E7, Fx_QueueVramBlocks C1:302E, Fx_SetSpriteFromFrame C1:386F): Dark Force, fireball and Evil Gate definitions, block lists and frames, the DMA kind tables (Fx_AllocDmaDescriptor)"),
    (0xDCFA91, 0xDCFBE1, "fx_effects_fa91", "Fx_BurstData",
     "VRAM block list of the target bursts from its third entry (the list starts at DC:FA8B inside module_e's code file), the four burst definitions (Fx_StartTargetBursts C1:2C19) and the burst frames (Fx_DrawBurstFrame C1:2D63)"),
    (0xDCFC05, 0xDCFE8A, "fx_effects_fc05", "Fx_EffectData2",
     "Fire Bouquet, Lucent Beam and streak definitions, block lists and frames, the VRAM save lists (Fx_SaveVramBlocks / Fx_RestoreVramBlocks), the register tables (Fx_WriteRegisterTable C1:445D; Fx_NewRegisterWrite, Fx_WriteQueuedRegisters, Fx_CommitRegisterShadows)"),
], {
    0xDCF800: [
        (0xDCF800, 0xDCF81E, "vblocks", 0, "Fx_DarkForceBlocks", "10 blocks"),
        (0xDCF81E, 0xDCF82E, "fxeffect", 0, "Fx_DarkForceEffect", "loaded by Fx_StartDarkForce (D3:EA04)"),
        (0xDCF82E, 0xDCF838, "pieces", 1, "Fx_DarkForceFrames", "5 one-piece frames, frame = age^2 / 37 (Fx_StepDarkForceParticle D3:EC44)"),
        (0xDCF838, 0xDCF83D, "b", 5, "Fx_DmaKindDmap", "DMAPx by DMA kind 1-5 (Fx_AllocDmaDescriptor C1:2900)"),
        (0xDCF83D, 0xDCF842, "b", 5, "Fx_DmaKindVmain", "VMAIN by kind 1-5"),
        (0xDCF842, 0xDCF847, "b", 5, "Fx_DmaKindBbad", "BBADx by kind 1-5 (VRAM $18, CGRAM $22, WRAM $80, OAM $04, HDMA $2C)"),
        (0xDCF847, 0xDCF859, "vblocks", 0, "Fx_FireballBlocks", "6 blocks"),
        (0xDCF859, 0xDCF88F, "pieces", 3, "Fx_FireballTrailFrames", "27 one-piece frames, index 3 * frame + frameBase (Fx_DrawFireballTrailSprite D3:EF74)"),
        (0xDCF88F, 0xDCF899, "b", 10, "Fx_FireballTrailFrameBases", "frameBase of trail sprite 9..0 (Fx_AllocFireball D3:EDEB, index count - 1)"),
        (0xDCF899, 0xDCF8A3, "sb", 10, "Fx_FireballTrailHistory", "historyIndex of trail sprite 9..0 (D3:EDF2)"),
        (0xDCF8A3, 0xDCF8B3, "fxeffect", 0, "Fx_FireballEffect", "loaded by Fx_StartFireball"),
        (0xDCF8B3, 0xDCF8D7, "vblocks", 0, "Fx_EvilGateBlocks", "12 blocks"),
        (0xDCF8D7, 0xDCF8E7, "fxeffect", 0, "Fx_EvilGateEffect", "loaded by Fx_StartEvilGate (DC:F92B)"),
        (0xDCF8E7, 0xDCF907, "pieces", 16, "Fx_EvilGateFrames", "phase 0: 16 pieces (Fx_DrawEvilGateFrame DC:FA25, phase * 32); phase 1 reads the 32 $FF bytes that follow (all hidden)"),
    ],
    0xDCFA91: [
        (0xDCFA91, 0xDCFAFD, "vblocks", 0, "Fx_BurstBlocksFrom3", "blocks 3-38 of the 38-block list at DC:FA8B"),
        (0xDCFAFD, 0xDCFB3D, "fxeffect", 0, "Fx_BurstEffects", "4 definitions: spell kind 1, kind 3, repeat rounds, others (Fx_StartTargetBursts)"),
        (0xDCFB3D, 0xDCFBE1, "pieces", 10, "Fx_BurstFrames", "10 pieces a frame, frame * 20 (Fx_DrawBurstFrame C1:2D63); frame 8 continues into the $FF bytes that follow"),
    ],
    0xDCFC05: [
        (0xDCFC05, 0xDCFC32, "vblocks", 0, "Fx_FireBouquetBlocks", "15 blocks"),
        (0xDCFC32, 0xDCFC42, "fxeffect", 0, "Fx_FireBouquetEffect", "loaded by Fx_StartFireBouquet"),
        (0xDCFC42, 0xDCFC6A, "pieces", 4, "Fx_BouquetFlowerFrames", "5 frames of 4 pieces (Fx_DrawBouquetFlower, frame * 8)"),
        (0xDCFC6A, 0xDCFC7C, "vblocks", 0, "Fx_VramSaveBlocks", "6 blocks with bit 7: VRAM read back into fxVramSave (Fx_SaveVramBlocks C1:39A1)"),
        (0xDCFC7C, 0xDCFC8E, "vblocks", 0, "Fx_VramRestoreBlocks", "the same 6 blocks written back (Fx_RestoreVramBlocks C1:39BA)"),
        (0xDCFC8E, 0xDCFCC2, "b", 16, "Fx_RegisterHighTargets", "by PPU register $2100-$2133: where the high byte of a queued value goes (FxRegWrite::value; Fx_NewRegisterWrite, Fx_WriteQueuedRegisters, Fx_CommitRegisterShadows)"),
        (0xDCFCC2, 0xDCFD0E, "b", 2, "Fx_RegisterInitTable", "38 (register, value) pairs queued by Fx_WriteRegisterTable C1:445D"),
        (0xDCFD0E, 0xDCFD4A, "vblocks", 0, "Fx_LucentBeamBlocks", "20 blocks"),
        (0xDCFD4A, 0xDCFD5A, "fxeffect", 0, "Fx_LucentBeamEffect", "loaded by Fx_StartLucentBeam"),
        (0xDCFD5A, 0xDCFE1A, "pieces", 6, "Fx_BeamSegmentFrames", "16 segment kinds of 6 pieces drawn one after another, kind = direction (and turn) * 12 (Fx_AdvanceLucentBeam D3:FB3F, Fx_AnimateLucentBeam)"),
        (0xDCFE1A, 0xDCFE3A, "pieces", 4, "Fx_BeamEndFramesA", "4 directions of 4 pieces (Fx_EndLucentBeam)"),
        (0xDCFE3A, 0xDCFE5A, "pieces", 4, "Fx_BeamEndFramesB", "4 directions of 4 pieces, the other approach side (Fx_EndLucentBeam)"),
        (0xDCFE5A, 0xDCFE72, "vblocks", 0, "Fx_StreakBlocks", "8 blocks"),
        (0xDCFE72, 0xDCFE82, "fxeffect", 0, "Fx_StreakEffect", "loaded by Fx_StartStreaks"),
        (0xDCFE82, 0xDCFE8A, "pieces", 1, "Fx_StreakFrames", "4 one-piece frames (Fx_MoveStreaks D3:FE71)"),
    ],
})

# ring_messages_v2.txt (codecnames): the items of the runs carry names (itemnames.py) instead of <table>_XXXX labels
RING = TablePart("ring_messages_v2.txt", "Ring menu tables and shop messages in bank D9 (tools/formats/misc/leftovers.py).  Format: docs/formats/text.md, docs/formats/tables.md.", [
    (0xD9FE12, 0xD9FF08, "ring_messages", "RingMenu_SettingStatusMasks",
     "settings-ring status masks (RingMenu_DisableSettingsByStatus D9:FDE4, inside RingMenu_DisableByStatus), the shop messages (Shop_ShowMessage C0:7E95, X = address in bank D9), the spirit icon colour cycle (RingMenu_PulseSpiritColours D0:CC11)"),
], {
    0xD9FE12: [
        (0xD9FE12, 0xD9FE20, "w", 7, "RingMenu_SettingStatusMasks", "by settings entry 0-6: status bits that disable it"),
        (0xD9FE20, 0xD9FEF4, "tz", 1, "Shop_Messages", "9 messages, each address loaded as an immediate (ldx #$FExx) in module_c_1 before Shop_ShowMessage / Shop_ShowMessageNear"),
        (0xD9FEF4, 0xD9FF08, "w", 10, "RingMenu_SpiritPulseColours", "10 colours (BGR555), one every third frame"),
    ],
})

LEFT = TablePart("leftovers.txt", "Text and tables nothing reads (tools/formats/misc/leftovers.py).  Format: docs/formats/text.md.", [
    (0xC036A2, 0xC037AD, "old_status_names", "Unused_OldStatusNames",
     "unused: zero-terminated status names in the dialogue set with letter-pair codes of an older pair table (written [$XX]), then repeated copies; no reference, no coverage read"),
    (0xC0637D, 0xC06400, "battle_window_codes", "BattleMsg_WindowCodes",
     "[open] and [close] codes for the battle message window (BattleMsg_OpenWindow C0:5BEA / BattleMsg_CloseWindow C0:5BF8), then unused strings in an older encoding"),
    (0xC77BB7, 0xC77C00, "weapon_type_ptrs", "WeaponLevels_TypeNamePtrs",
     "weapon type name pointers (WeaponLevels_ShowDetail C7:643E), then unused pointer words and strings in an older encoding"),
    (0xCC0B79, 0xCC0BF3, "old_naming_help", "Unused_OldNamingHelp",
     "unused: a help text in the dialogue set with letter-pair codes of an older pair table (written [$XX]), after the credits character handlers; no reference, no coverage read"),
    (0xD28200, 0xD2839A, "old_ring_entries", "Unused_OldRingEntries",
     "unused: an older copy of RingMenu_Entries (D8:FD7E): 205 entry words (icon, palette); 37 bytes differ from the table in use; no reference, no coverage read"),
], {
    0xC036A2: [(0xC036A2, 0xC037AD, "tz", 0, "Unused_OldStatusNames", "34 strings")],
    0xC0637D: [(0xC0637D, 0xC06381, "tz", 0, "BattleMsg_WindowCodes", "[open] and [close], each ended by $00 (the end of text for the line builder)"),
               (0xC06381, 0xC06400, "zb", 0, "Unused_OldBattleStrings", "unused: an event-opcode pair $28 $04, zero-terminated strings whose character bytes are not the USA set, and the start of a second copy of C0:637D (byte for byte the first 6 bytes)")],
    0xC77BB7: [(0xC77BB7, 0xC77BC7, "w", 8, "WeaponLevels_TypeNamePtrs", "by weapon type (menuCursor): address of the type name in status_text (event codec)"),
               (0xC77BC7, 0xC77BD4, "b", 13, "Unused_OldTypeNamePtrs", "unused: a byte $7B and 6 words $7Bxx that point at no string start of status_text (an older layout)"),
               (0xC77BD4, 0xC77C00, "zb", 0, "Unused_OldTypeNames", "unused: 9 zero-terminated strings whose character bytes are not the USA set")],
    0xCC0B79: [(0xCC0B79, 0xCC0BF3, "tz", 0, "Unused_OldNamingHelp", "one string")],
    0xD28200: [(0xD28200, 0xD2839A, "b", 2, "Unused_OldRingEntries", "entry n: icon, icon palette (as RingMenu_Entries, item id n + 1)")],
})

PARTS = [FX, RING, LEFT]
