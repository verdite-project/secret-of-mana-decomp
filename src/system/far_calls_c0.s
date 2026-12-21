; system/far_calls_c0.s
; C0:0000-C0:00A5
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Stub_Ui_Init, Stub_Dialogue_Update, Stub_Dialogue_UploadVram, Stub_Title_RunFileSelect
.export Stub_Menu_RunSaveScreen, Stub_Menu_RunScreen, Stub_RingMenu_Init, Stub_RingMenu_Run
.export Stub_Random_Next, Stub_Spell_BeginCast, Stub_Spell_HandleOrbOrManaMagic
.export Stub_Combat_ResetPartyState, Stub_Treasure_TriggerTrap, Stub_BattleMsg_QueueAttackName
.export Stub_Item_ApplyEffect, Stub_Combat_UpdateActor, Stub_Party_InitNewGame, Stub_Combat_NoOp
.export Stub_Stats_Recalculate, Stub_Stats_InitCharacter, Stub_Stats_RecalculateMonster
.export Stub_Stats_InitActor, Stub_Combat_InitWorkArea, Stub_Shop_OpenBuy, Stub_Shop_OpenSell
.export Stub_Shop_OpenForge, Stub_Inventory_AddItem, Stub_Spell_HitTarget, Stub_Gold_AddOrSubtract
.export Stub_Stats_ReequipPartyWeapons, Stub_BattleMsg_Update, Stub_Combat_ClearTransientState
.export Stub_Stats_SkillExpPercent, Stub_Treasure_Open, Stub_Stats_LoadAttackRecord
.export Stub_Combat_KillMonster, Stub_Party_SaveTriggerPosition, Stub_Boot_ReloadProgram
.export Jump_Dialogue_UpdateSingleLine, Jump_Dialogue_ResetState, Jump_Dialogue_Reset
.export Jump_Dialogue_BindWindowObjectFar, Jump_Ui_NoOp

; Public JMP stub table of bank C0 (C0:0000-0077). Each entry is reached with JSL; the
; final target returns with RTL. The entries from Stub_RingMenu_Init on lead through the
; stub tables of combat (Random_NextEntry...) and ringmenu (RingMenu_InitEntry...).
; -> Jump_Ui_Init -> Ui_Init. Called once by the boot program (Title_WaitForMessage).
Stub_Ui_Init:
    jmp Jump_Ui_Init

; -> Jump_Dialogue_Update -> Dialogue_Update (one frame of the dialogue engine).
Stub_Dialogue_Update:
    jmp Jump_Dialogue_Update

; -> Jump_Dialogue_UploadVram -> Dialogue_UploadVram (vblank uploads, Field_NmiDialogueWindow).
Stub_Dialogue_UploadVram:
    jmp Jump_Dialogue_UploadVram

; -> Jump_Title_RunFileSelect -> Title_RunFileSelect. Entered with JML by the boot program.
Stub_Title_RunFileSelect:
    jmp Jump_Title_RunFileSelect

; -> Jump_Menu_RunSaveScreen -> Menu_RunSaveScreen. In: A (16-bit) = entrance number.
Stub_Menu_RunSaveScreen:
    jmp Jump_Menu_RunSaveScreen

; -> Jump_Menu_RunScreen -> Menu_RunScreen. In: A = menu mode, X = argument.
Stub_Menu_RunScreen:
    jmp Jump_Menu_RunScreen

; -> RingMenu_InitEntry -> RingMenu_Init (boot program).
Stub_RingMenu_Init:
    jmp RingMenu_InitEntry

; -> RingMenu_RunEntry -> RingMenu_Run (field ring menu, Field_RunRingMenu).
Stub_RingMenu_Run:
    jmp RingMenu_RunEntry

; -> Random_NextEntry -> Random_NextFar (Random_Next with D = $0300).
Stub_Random_Next:
    jmp Random_NextEntry

; -> Spell_BeginCastEntry -> Spell_BeginCastFar -> Spell_BeginCast.
Stub_Spell_BeginCast:
    jmp Spell_BeginCastEntry

; -> Spell_HandleOrbOrManaMagicEntry -> Spell_HandleOrbOrManaMagicFar -> Spell_HandleOrbOrManaMagic.
Stub_Spell_HandleOrbOrManaMagic:
    jmp Spell_HandleOrbOrManaMagicEntry

; -> Combat_ResetPartyStateEntry -> Combat_ResetPartyState (Save_LoadSlot).
Stub_Combat_ResetPartyState:
    jmp Combat_ResetPartyStateEntry

; -> Treasure_TriggerTrapEntry -> Treasure_TriggerTrapFar -> Treasure_TriggerTrap.
Stub_Treasure_TriggerTrap:
    jmp Treasure_TriggerTrapEntry

; -> BattleMsg_QueueAttackNameEntry -> BattleMsg_QueueAttackName (A = attack name number).
Stub_BattleMsg_QueueAttackName:
    jmp BattleMsg_QueueAttackNameEntry

; -> Item_ApplyEffectEntry -> Item_ApplyEffect.
Stub_Item_ApplyEffect:
    jmp Item_ApplyEffectEntry

; -> Combat_UpdateActorEntry -> Combat_UpdateActor.
Stub_Combat_UpdateActor:
    jmp Combat_UpdateActorEntry

; -> Party_InitNewGameEntry -> Party_InitNewGame.
Stub_Party_InitNewGame:
    jmp Party_InitNewGameEntry

; -> Combat_NoOpEntry -> Combat_NoOp (a bare RTL): a slot of the public table with no body.
; Called by Effect_RestoreTargetState.
Stub_Combat_NoOp:
    jmp Combat_NoOpEntry

; -> Stats_RecalculateEntry -> Stats_Recalculate.
Stub_Stats_Recalculate:
    jmp Stats_RecalculateEntry

; -> Stats_InitCharacterEntry -> Stats_InitCharacter.
Stub_Stats_InitCharacter:
    jmp Stats_InitCharacterEntry

; -> Stats_RecalculateMonsterEntry -> Stats_RecalculateMonster.
Stub_Stats_RecalculateMonster:
    jmp Stats_RecalculateMonsterEntry

; -> Stats_InitActorEntry -> Stats_InitActor.
Stub_Stats_InitActor:
    jmp Stats_InitActorEntry

; -> Combat_NoOpEntryB -> Combat_NoOp (a bare RTL); unused slot, no caller.
Stub_Combat_NoOpB:
    jmp Combat_NoOpEntryB

; -> Combat_InitWorkAreaEntry -> Combat_InitWorkArea.
Stub_Combat_InitWorkArea:
    jmp Combat_InitWorkAreaEntry

; -> Shop_OpenBuyEntry -> Shop_OpenBuy (event op shop_buy; In: see Shop_OpenBuy).
Stub_Shop_OpenBuy:
    jmp Shop_OpenBuyEntry

; -> Shop_OpenSellEntry -> Shop_OpenSell (event op shop_sell).
Stub_Shop_OpenSell:
    jmp Shop_OpenSellEntry

; -> Shop_OpenForgeEntry -> Shop_OpenForge (event op shop_forge).
Stub_Shop_OpenForge:
    jmp Shop_OpenForgeEntry

; -> Inventory_AddItemEntry -> Inventory_AddItem: gives item A (Event_OpGiveItem, Shop_GiveItem).
Stub_Inventory_AddItem:
    jmp Inventory_AddItemEntry

; -> Spell_HitTargetEntry -> Spell_HitTargetFar -> Spell_HitTarget.
Stub_Spell_HitTarget:
    jmp Spell_HitTargetEntry

; -> Gold_AddOrSubtractEntry -> Gold_AddOrSubtract (Event_OpAddSubGold).
Stub_Gold_AddOrSubtract:
    jmp Gold_AddOrSubtractEntry

; -> Stats_ReequipPartyWeaponsEntry -> Stats_ReequipPartyWeapons.
Stub_Stats_ReequipPartyWeapons:
    jmp Stats_ReequipPartyWeaponsEntry

; -> BattleMsg_UpdateEntry -> BattleMsg_Update (Field_RunDialogueFrame, when no text and no event).
Stub_BattleMsg_Update:
    jmp BattleMsg_UpdateEntry

; -> Combat_ClearTransientStateEntry -> Combat_ClearTransientState.
Stub_Combat_ClearTransientState:
    jmp Combat_ClearTransientStateEntry

; -> Stats_SkillExpPercentEntry -> Stats_SkillExpPercent.
Stub_Stats_SkillExpPercent:
    jmp Stats_SkillExpPercentEntry

; -> Treasure_OpenEntry -> Treasure_OpenFar -> Treasure_Open.
Stub_Treasure_Open:
    jmp Treasure_OpenEntry

; -> Combat_NoOpEntryG -> Combat_NoOp (a bare RTL); unused slot, no caller.
Stub_Combat_NoOpC:
    jmp Combat_NoOpEntryG

; -> Stats_LoadAttackRecordEntry -> Stats_LoadAttackRecord.
Stub_Stats_LoadAttackRecord:
    jmp Stats_LoadAttackRecordEntry

; -> Combat_KillMonsterEntry -> Combat_KillMonster.
Stub_Combat_KillMonster:
    jmp Combat_KillMonsterEntry

; -> Party_SaveTriggerPositionEntry -> Party_SaveTriggerPosition.
Stub_Party_SaveTriggerPosition:
    jmp Party_SaveTriggerPositionEntry

; -> Jump_Boot_ReloadProgram -> Boot_ResetToAlternateFar: decompresses the boot program again
; and runs its second entry. Entered with JML from Event_OpSystem; does not return.
Stub_Boot_ReloadProgram:
    jmp Jump_Boot_ReloadProgram
    ; Lone RTL after the routine's last instruction; nothing branches, jumps or points here.
@unreachedRtl:
    rtl
    .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF

; Second stub table (C0:0080-00A4): JMPs to the bodies. Only the public table calls
; Jump_Ui_Init...Jump_Menu_RunScreen and Jump_Boot_ReloadProgram; the other entries from Jump_Dialogue_UpdateSingleLine on are
; called directly with JSL (from banks C0, C2 and D0).
Jump_Ui_Init:
    jmp Ui_Init

; -> Dialogue_Update (reached from Stub_Dialogue_Update).
Jump_Dialogue_Update:
    jmp Dialogue_Update

; -> Dialogue_UploadVram (reached from Stub_Dialogue_UploadVram).
Jump_Dialogue_UploadVram:
    jmp Dialogue_UploadVram

; -> Title_RunFileSelect (reached from Stub_Title_RunFileSelect).
Jump_Title_RunFileSelect:
    jmp Title_RunFileSelect

; -> Menu_RunSaveScreen (reached from Stub_Menu_RunSaveScreen).
Jump_Menu_RunSaveScreen:
    jmp Menu_RunSaveScreen

; -> Menu_RunScreen (reached from Stub_Menu_RunScreen).
Jump_Menu_RunScreen:
    jmp Menu_RunScreen

; -> Dialogue_UpdateSingleLine. Callers: BattleMsg_Update, Shop_ShowMessage and the ring menu.
Jump_Dialogue_UpdateSingleLine:
    jmp Dialogue_UpdateSingleLine

; -> Dialogue_ResetState.
Jump_Dialogue_ResetState:
    jmp Dialogue_ResetState

; -> Dialogue_Reset.
Jump_Dialogue_Reset:
    jmp Dialogue_Reset

; -> Boot_ResetToAlternateFar by jml (reached from Stub_Boot_ReloadProgram); does not return.
Jump_Boot_ReloadProgram:
    jml Boot_ResetToAlternateFar

; -> Dialogue_BindWindowObjectFar (DialogueAnchor_Update).
Jump_Dialogue_BindWindowObjectFar:
    jmp Dialogue_BindWindowObjectFar

; -> Ui_NoOp. Called every frame by DialogueAnchor_Update (JSL); does nothing.
Jump_Ui_NoOp:
    jmp Ui_NoOp
