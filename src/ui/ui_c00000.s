; ui/ui_c00000.s
; C0:0000-C0:0FFA
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Stub_Ui_Init, Stub_Dialogue_Update, Stub_Dialogue_UploadVram, Stub_Title_RunFileSelect
.export Stub_Menu_RunSaveScreen, Stub_Menu_RunScreen, Stub_RingMenu_Init, Stub_RingMenu_Run
.export Stub_Random_Next, Stub_Spell_BeginCast, Stub_Spell_HandleOrbOrManaMagic
.export Stub_Party_ResetCombatState, Stub_Treasure_TriggerTrap, Stub_BattleMsg_QueueAttackName
.export Stub_Item_ApplyEffect, Stub_Combat_UpdateActor, Stub_Party_InitNewGame, Stub_Combat_NoOp
.export Stub_Stats_Recalculate, Stub_Character_Init, Stub_Stats_RecalculateMonster
.export Stub_Stats_InitActor, Stub_Combat_InitWorkArea, Stub_Shop_OpenBuy, Stub_Shop_OpenSell
.export Stub_Shop_OpenForge, Stub_Inventory_AddItem, Stub_Spell_HitTarget, Stub_Gold_AddOrSubtract
.export Stub_Party_ReequipWeapons, Stub_BattleMsg_Update, Stub_Combat_ClearTransientState
.export Stub_Stats_SkillExpPercent, Stub_Treasure_Open, Stub_Stats_LoadAttackRecord
.export Stub_Combat_KillMonster, Stub_Party_SaveTriggerPosition, Stub_Boot_ReloadProgram
.export Jump_Dialogue_UpdateSingleLine, Jump_Dialogue_ResetState, Jump_Dialogue_Reset
.export Jump_Dialogue_BindWindowObjectFar, Jump_Ui_NoOp, Dialogue_CodeOpen, SpriteWindow_OpenStart
.export SpriteWindow_DrawEdgeRow, SpriteWindow_DrawInnerRow, Window_AdvanceOpenStep
.export SpriteWindow_ExpandTilePlain, SpriteWindow_ExpandTileVFlip, SpriteWindow_ExpandTileHFlip
.export SpriteWindow_ExpandTileHVFlip, Dialogue_CodeClose, Window_ClearFromOrigin
.export Window_ClearFromCursor, Window_FinishClear, SpriteWindow_Close, Window_CloseCollapseRows
.export Window_CloseDrawBar, Window_CloseShrinkBar, Window_CloseClearCenter, Window_CloseFinish
.export Window_OpenStart, Window_LoadColours, Window_OpenDrawSeed, Window_OpenWiden
.export Window_OpenDrawEdges, Window_OpenGrowHeight, Window_OpenFinish, Dialogue_ResetState
.export Dialogue_RestoreStream, Dialogue_CodeCloseGold, Dialogue_CodeOpenGold, Dialogue_CodeGold

; Public JMP stub table of bank C0 (C0:0000-0077). Each entry is reached with JSL; the
; final target returns with RTL. The entries from Stub_RingMenu_Init on lead through the
; stub tables of module_b_1 (Random_NextEntry...) and module_c_1 (RingMenu_InitEntry...).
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

; -> RingMenu_RunEntry -> RingMenu_Run (field ring menu, Menu_CallAndApply).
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

; -> Party_ResetCombatStateEntry -> Party_ResetCombatState (Save_LoadSlot).
Stub_Party_ResetCombatState:
    jmp Party_ResetCombatStateEntry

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

; -> Character_InitEntry -> Character_Init.
Stub_Character_Init:
    jmp Character_InitEntry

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

; -> Party_ReequipWeaponsEntry -> Party_ReequipWeapons.
Stub_Party_ReequipWeapons:
    jmp Party_ReequipWeaponsEntry

; -> BattleMsg_UpdateEntry -> BattleMsg_Update (Dialogue_RunFrame, when no text and no event).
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
; Jump_Ui_Init...Jump_Menu_RunScreen; the entries from Jump_Dialogue_UpdateSingleLine on are
; called directly from other banks.
Jump_Ui_Init:
    jmp Ui_Init

Jump_Dialogue_Update:
    jmp Dialogue_Update

Jump_Dialogue_UploadVram:
    jmp Dialogue_UploadVram

Jump_Title_RunFileSelect:
    jmp Title_RunFileSelect

Jump_Menu_RunSaveScreen:
    jmp Menu_RunSaveScreen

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

Jump_Boot_ReloadProgram:
    jml Boot_ResetToAlternateFar

; -> Dialogue_BindWindowObjectFar (DialogueAnchor_Update).
Jump_Dialogue_BindWindowObjectFar:
    jmp Dialogue_BindWindowObjectFar

; -> Ui_NoOp. Called every frame by DialogueAnchor_Update (JSL); does nothing.
Jump_Ui_NoOp:
    jmp Ui_NoOp

; Far wrapper of Dialogue_BindWindowObject: saves DB, X, A and P, sets DB = $7E, 8-bit A and
; 16-bit X for the call. Entered with 16-bit A and X (DialogueAnchor_Update), so the pushes
; are words (forced by `setmx` in ui_1/trace.txt). A and X are preserved.
Dialogue_BindWindowObjectFar:
    phb
    phx
    pha
    php
    rep #$10
    .i16
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    jsr Dialogue_BindWindowObject
    plp
    pla
    plx
    plb
    rtl

; RTL. Target of Jump_Ui_NoOp.
Ui_NoOp:
    rtl

; Runs the save screen: stores A (16-bit, the current entrance) in menuEntrance and
; enters Menu_RunScreen with A = 7 (MENU_MODE_SAVE). Ends with JML; returns RTL from there.
Menu_RunSaveScreen:
    php
    rep #$20
    .a16
    sta f:menuEntrance
    lda #$0007
    plp
    jml Menu_RunScreen

; Title hand-off, entered by JML from the boot program; never returns. Clears menuController
; and eventFlags+246, sets menuModeFlags bit 4 (skip fades), clears the party RAM, sets
; mapHeaderByte4 = $FF and runs the file screen (Menu_RunScreen mode 6). If the screen was
; left by the idle timeout (titleIdleFrames = $0707) it restarts through Boot_ResetFar;
; otherwise it sends the music volume, calls Setup_InitGameFar with A = loadedSaveChecksum
; and jumps to Field_StartFromFileSelect with A = menuEntrance.
Title_RunFileSelect:
    php
    sep #$20
    .a8
    lda #$00
    sta f:menuController
    sta f:eventFlags+246
    lda f:menuModeFlags
    ora #$10
    sta f:menuModeFlags
    jsr Title_ClearPartyRam
    lda #$FF
    sta f:mapHeaderByte4
    ; file screen
    lda #$06
    jsl Menu_RunScreen
    rep #$20
    .a16
    lda f:titleIdleFrames
    cmp #$0707
    beq @restartTitle
    jsr Title_SendMusicVolume
    lda f:loadedSaveChecksum
    jsl Setup_InitGameFar
    lda f:menuEntrance
    plp
    jml Field_StartFromFileSelect
@restartTitle:
    ; idle timeout: back to the title program
    plp
    jml Boot_ResetFar

; Dialogue_Update for the one-line window: unless the gold window is current, selects
; WINDOW_KIND_SINGLE_LINE and sets dialogueSingleLine bit 0, then continues in
; Dialogue_UpdateBody (its PHP is pulled there). JSL (via Jump_Dialogue_UpdateSingleLine);
; returns RTL. Used by the battle messages, the shop and the ring menu.
Dialogue_UpdateSingleLine:
    php
    sep #$20
    .a8
    rep #$10
    .i16
    lda f:windowKind
    cmp #WINDOW_KIND_GOLD
    beq Dialogue_UpdateBody
    lda #WINDOW_KIND_SINGLE_LINE
    sta f:windowKind
    sta f:dialogueSingleLine
    bra Dialogue_UpdateBody

; Runs the dialogue engine for one frame (JSL, returns RTL; any M/X, P/D/DB preserved).
; Unless the gold window is current: sets dialogueUpdating = 2 and, when dialogueSingleLine
; bit 0 was left set, clears it and restarts the window (Dialogue_ForceReopen) if the code in
; progress is [close] or request bit 5 was logged; then selects WINDOW_KIND_DIALOGUE.
; Body (Dialogue_UpdateBody): sets D = 0, dialogueBgMode = bgModeShadow & 7 (mode 7 forces
; the one-line window), skips the frame while a tile upload is pending (dialogueRequests
; bit 1), else takes the stream (bit 0) and continues dialogueCode or fetches the byte at
; textStreamPtr: $7D (or code $7D in progress) runs Credits_Update, $50-$5F go through
; Dialogue_CodeHandlers, $60+ are printed as code $53. A byte below $50 ends the text:
; continues at choiceSlotPtr if a choice was made, gives the stream back, and when the page
; ended (dialogueFlags bit 7) clears the end flags (and the single-line state unless the
; gold window is open). Handlers run with DB = $7E, Y = stream offset.
Dialogue_Update:
    php
    sep #$20
    .a8
    rep #$10
    .i16
    lda f:windowKind
    cmp #WINDOW_KIND_GOLD
    beq Dialogue_UpdateBody
    lda #$02
    sta f:dialogueUpdating
    lda f:dialogueSingleLine
    bit #$01
    beq @clearKind
    lda #$00
    sta f:dialogueSingleLine
    lda f:dialogueCode
    cmp #TEXT_CODE_CLOSE
    beq @forceReopen
    lda a:$1D12
    bit #$20
    beq @clearKind
@forceReopen:
    jsr Dialogue_ForceReopen
@clearKind:
    lda #WINDOW_KIND_DIALOGUE
    sta f:windowKind

; Common body of Dialogue_Update and Dialogue_UpdateSingleLine (A 8-bit, X 16-bit).
Dialogue_UpdateBody:
    phb
    phd
    .i16
    ldx #$0000
    phx
    pld
    .a8
    lda #$00
    pha
    plb
    lda z:bgModeShadow
    and #$07
    sta a:dialogueBgMode
    cmp #$07
    bne @checkStreamOwner
    lda #WINDOW_KIND_SINGLE_LINE
    sta f:windowKind
@checkStreamOwner:
    lda #$00
    xba
    lda a:dialogueRequests
    and #$02
    beq @fetchByte
    brl @done
@fetchByte:
    lda #$01
    tsb a:dialogueRequests
    lda a:textStreamPtr+2
    ldy a:textStreamPtr
    pha
    plb
    lda f:dialogueCode
    cmp #$7D
    bne @checkPending
    jsl Credits_Update                  ; continue a staff-roll block
    bra @done
@checkPending:
    cmp #$00
    bne @runCode
    lda a:$0000,y
    cmp #$7D
    bne @classifyByte
    jsl Credits_Update
    bra @done
@classifyByte:
    cmp #$50
    bcc @endOfText
    cmp #$60
    bcc @runCode
    ; $60+ is text: print it
    lda #$53
@runCode:
    pha
    sec
    sbc #$50
    asl a
    tax
    lda #$7E
    pha
    plb
    pla
    sta a:.loword(dialogueCode)
    jsr (.loword(Dialogue_CodeHandlers),x)
    bra @done
@endOfText:
    lda #$00
    pha
    plb
    lda a:dialogueRequests
    and #$80
    beq @releaseStream
    ; a choice was made: continue at its slot
    rep #$20
    .a16
    lda f:choiceSlotPtr
    sta a:textStreamPtr
    sep #$20
    .a8
@releaseStream:
    lda #$00
    sta f:printStep
    lda #$01
    trb a:dialogueRequests
    lda #$04
    trb a:dialogueFlags
    lda #$80
    bit a:dialogueFlags
    beq @done
    trb a:dialogueFlags
    trb a:dialogueRequests
    lda f:dialogueWindowFlags
    bit #$01
    bne @done
    lda #$20
    trb a:dialogueRequests
    trb a:dialogueRequestLog
    lda #$01
    trb a:dialogueSingleLine
@done:
    lda #$00
    sta f:dialogueUpdating
    pld
    plb
    plp
    rtl

; Control code $50 [open]: runs one step (windowOpenStep) of the window-open sequence
; per frame: Window_OpenSteps, or in BG mode 7 SpriteWindow_OpenSteps (window kind 0 is
; turned into the one-line window, spriteWindowClearing cleared, upload request $20).
; In: Y = stream offset of the code. DB = $7E.
Dialogue_CodeOpen:
    tyx
    inx
    lda f:textStreamPtr+2
    phb
    pha
    plb
    lda a:$0000,x
    plb
    .a8
    lda #$00
    xba
    lda a:.loword(windowOpenStep)
    asl a
    tax
    lda f:dialogueBgMode
    cmp #$07
    beq @spriteWindow
    jsr (.loword(Window_OpenSteps),x)
    bra @done
@spriteWindow:
    lda a:.loword(windowKind)
    bne @haveKind
    lda #WINDOW_KIND_SINGLE_LINE
    sta a:.loword(windowKind)
@haveKind:
    stz a:.loword(spriteWindowClearing)
    jsr (.loword(SpriteWindow_OpenSteps),x)
    lda #$20
    jsr Dialogue_RequestUpload
@done:
    rts

; Sprite window (BG mode 7) open, step 0: loads the geometry (Window_LoadGeometry), sets
; printTileCount = $100 and textVramAddr ($6480, or $6580 while clearing), the border-tile
; offset of windowStyle (swPatternRow = style * 30 into Window_EdgeTiles) and swPatternBase
; (windowPatterns[style] * $80), loads the colours and requests uploads $49. Advances
; windowOpenStep.
SpriteWindow_OpenStart:
    jsr Window_LoadGeometry
    .a8
    lda #$04
    sta a:.loword(windowOpenUnused)
    rep #$20
    .a16
    lda #$0100
    sta a:.loword(printTileCount)
    .i16
    ldx #$6480
    lda a:.loword(spriteWindowClearing)
    and #$00FF
    beq @setVramAddr
    ldx #$6580
@setVramAddr:
    stx a:.loword(textVramAddr)
    lda a:.loword(windowStyle)
    and #$00FF
    asl a
    sta a:.loword(uiScratch)
    asl a
    asl a
    asl a
    asl a
    sec
    sbc a:.loword(uiScratch)
    sta a:.loword(swPatternRow)
    lda a:.loword(windowStyle)
    and #$00FF
    tax
    lda a:.loword(windowPatterns),x
    and #$00FF
    xba
    lsr a
    sta a:.loword(swPatternBase)
    sep #$20
    .a8
    jsr SpriteWindow_LoadColours
    lda #$49
    jsr Dialogue_RequestUpload
    stz a:.loword(swRowFlags)
    stz a:.loword(swTileFlags)
    inc a:.loword(windowOpenStep)
    rts

; Sprite window: draws one top/bottom edge row of the window into uiTileStaging
; (SpriteWindow_DrawBorderTiles, swPlane1Mask = $FF) and queues its upload to
; SpriteWindow_RowVramAddrs[step-1] (row step $180). Advances windowOpenStep.
SpriteWindow_DrawEdgeRow:
    lda a:.loword(windowWidth)
    lsr a
    .a8
    adc #$00
    inc a
    sta a:.loword(loopColumns)
    ldx a:.loword(swPatternRow)
    stx a:.loword(swPatternIndex)
    .i16
    ldx #$0000
    ldy #$0000
    lda a:.loword(windowKind)
    cmp #WINDOW_KIND_SINGLE_LINE
    bne @setRowFlag
    lda a:.loword(windowOpenStep)
    cmp #$05
    bcs @setRowFlag
    jsr SpriteWindow_ClearTileBuffer
@setRowFlag:
    lda #$00
    xba
    lda a:.loword(windowOpenStep)
    cmp #$01
    beq @storeRowFlag
    cmp #$05
    beq @storeRowFlag
    lda #$02
    xba
@storeRowFlag:
    xba
    tsb a:.loword(swRowFlags)
    lda #$FF
    sta a:.loword(swPlane1Mask)
    jsr SpriteWindow_DrawBorderTiles
    lda a:.loword(windowOpenStep)
    cmp #$05
    bcc @uploadRow
    tyx
    jsr SpriteWindow_ClearTileBuffer
@uploadRow:
    jsr Window_SetRowUploadSize
    rep #$20
    .a16
    lda #$0180
    sta f:dialogueTileRowStep
    lda a:.loword(windowOpenStep)
    and #$00FF
    dec a
    asl a
    tax
    lda f:SpriteWindow_RowVramAddrs,x
    sta f:dialogueTileVram
    sep #$20
    .a8
    lda #$07
    jsr Dialogue_RequestUpload
    lda a:.loword(windowOpenStep)
    cmp #$04
    bne @nextStep
    ldx a:.loword(swPatternIndex)
    dex
    dex
    stx a:.loword(swPatternRow)
    lda #$01
    sta a:.loword(swRowFlags)
@nextStep:
    inc a:.loword(windowOpenStep)
    rts

; Sprite window: draws one inner row (side tile, interior pattern with swPlane1Mask = 0, side
; tile) and queues its upload like SpriteWindow_DrawEdgeRow. While clearing, uses
; SpriteWindow_ClearRowVramAddrs.
SpriteWindow_DrawInnerRow:
    .i16
    ldx #$0000
    ldy #$0000
    lda a:.loword(windowKind)
    .a8
    cmp #WINDOW_KIND_SINGLE_LINE
    bne @leftSide
    lda a:.loword(spriteWindowClearing)
    beq @openingRow
    lda a:.loword(windowOpenStep)
    cmp #$03
    bcs @leftSide
    bra @clearBuffer
@openingRow:
    lda a:.loword(windowOpenStep)
    cmp #$05
    bcs @leftSide
@clearBuffer:
    jsr SpriteWindow_ClearTileBuffer
@leftSide:
    ldx a:.loword(swPatternIndex)
    phx
    lda a:.loword(spriteWindowClearing)
    beq @openingSide
    lda a:.loword(windowOpenStep)
    cmp #$03
    bcs @interior
    bra @drawLeftSide
@openingSide:
    lda a:.loword(windowOpenStep)
    cmp #$05
    bcs @interior
@drawLeftSide:
    jsr SpriteWindow_DrawSideTile
@interior:
    lda a:.loword(windowWidth)
    lsr a
    adc #$00
    sta a:.loword(loopColumns)
    ldx a:.loword(swInteriorIndex)
    stx a:.loword(swPatternIndex)
    stz a:.loword(swTileFlags)
    stz a:.loword(swPlane1Mask)
    jsr SpriteWindow_DrawInteriorTiles
    lda a:.loword(spriteWindowClearing)
    beq @openingRightSide
    lda a:.loword(windowOpenStep)
    cmp #$03
    bcc @uploadRow
    bra @drawRightSide
@openingRightSide:
    lda a:.loword(windowOpenStep)
    cmp #$05
    bcc @uploadRow
@drawRightSide:
    jsr SpriteWindow_DrawSideTile
    tyx
    jsr SpriteWindow_ClearTileBuffer
@uploadRow:
    plx
    stx a:.loword(swPatternIndex)
    jsr Window_SetRowUploadSize
    rep #$20
    .a16
    lda a:.loword(windowOpenStep)
    and #$00FF
    dec a
    asl a
    tax
    lda f:SpriteWindow_RowVramAddrs,x
    sta f:dialogueTileVram
    sep #$20
    .a8
    lda a:.loword(spriteWindowClearing)
    beq @requestUpload
    lda a:.loword(windowOpenStep)
    cmp #$02
    bne @clearingVramAddr
    lda #$01
    tsb a:.loword(swRowFlags)
@clearingVramAddr:
    rep #$20
    .a16
    lda a:.loword(windowOpenStep)
    and #$00FF
    dec a
    asl a
    tax
    lda f:SpriteWindow_ClearRowVramAddrs,x
    sta f:dialogueTileVram
    lda #$0180
    sta f:dialogueTileRowStep
@requestUpload:
    sep #$20
    .a8
    lda #$07
    jsr Dialogue_RequestUpload
    inc a:.loword(windowOpenStep)
    rts

; Advances windowOpenStep (an open step that does nothing else).
Window_AdvanceOpenStep:
    inc a:.loword(windowOpenStep)
    rts

; Sprite window: expands the side-edge tile of windowStyle (entry $F0 + 8 * style of
; Window_EdgeTiles) with swPlane1Mask = $FF. In: Y = staging offset. Out: Y advanced.
SpriteWindow_DrawSideTile:
    rep #$20
    .a16
    lda a:.loword(windowStyle)
    and #$00FF
    asl a
    asl a
    asl a
    clc
    adc #$00F0
    sta a:.loword(swPatternIndex)
    sep #$20
    .a8
    lda #$FF
    sta a:.loword(swPlane1Mask)
    lda #$01
    sta a:.loword(loopColumns)
    jsr SpriteWindow_DrawBorderTiles
    rts

; Sprite window: zeroes $20 bytes of uiTileStaging at X ($60 for window kind 3).
; Out: X = Y = end of the cleared bytes.
SpriteWindow_ClearTileBuffer:
    .a8
    lda #$20
    xba
    lda a:.loword(windowKind)
    cmp #$03
    bne @haveCount
    lda #$60
    xba
@haveCount:
    xba
@clearLoop:
    stz a:.loword(uiTileStaging),x
    inx
    dec a
    bne @clearLoop
    txy
    rts

; Sprite window: expands loopColumns interior tiles, all the tile at $0400 + swPatternBase in
; Gfx_SpriteWindowTiles (the style's background pattern), two per pass. In: Y = staging
; offset; swTileFlags (flips) and swPlane1Mask set by the caller.
SpriteWindow_DrawInteriorTiles:
    rep #$20
    .a16
    lda #$0400
    clc
    adc a:.loword(swPatternBase)
    tax
    sep #$20
    .a8
    jsr SpriteWindow_ExpandTile
    lda #$00
    xba
    dec a:.loword(loopColumns)
    beq @done
    rep #$20
    .a16
    lda #$0400
    clc
    adc a:.loword(swPatternBase)
    tax
    sep #$20
    .a8
    jsr SpriteWindow_ExpandTile
    dec a:.loword(loopColumns)
    bne SpriteWindow_DrawInteriorTiles
@done:
    rts

; Sprite window: expands loopColumns border tiles listed in Window_EdgeTiles (tile,
; attribute pairs) from entry swPatternIndex, forwards before open step 5 and backwards
; after; the flip is attribute bits 6-7 XOR swRowFlags. Tile n is source (n - $10 + 8 *
; style) * 16 in Gfx_SpriteWindowTiles. In: Y = staging offset.
SpriteWindow_DrawBorderTiles:
    lda a:.loword(swRowFlags)
    sta a:.loword(swTileFlags)
    ldx a:.loword(swPatternIndex)
    lda f:Window_EdgeTiles+1,x
    clc
    rol a
    rol a
    rol a
    .a8
    and #$03
    eor a:.loword(swTileFlags)
    sta a:.loword(swTileFlags)
    lda #$00
    xba
    lda f:Window_EdgeTiles,x
    pha
    lda a:.loword(windowOpenStep)
    cmp #$05
    bcs @backwards
    inx
    inx
    bra @storeIndex
@backwards:
    dex
    dex
@storeIndex:
    stx a:.loword(swPatternIndex)
    pla
    rep #$20
    .a16
    sec
    sbc #$0010
    sta a:.loword(uiScratch)
    lda a:.loword(windowStyle)
    and #$00FF
    asl a
    asl a
    asl a
    clc
    adc a:.loword(uiScratch)
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    jsr SpriteWindow_ExpandTile
    dec a:.loword(loopColumns)
    bne SpriteWindow_DrawBorderTiles
    rts

; Expands one 2bpp window tile (X = source offset in Gfx_SpriteWindowTiles, passed on in A)
; to a 4bpp tile at uiTileStaging+Y through SpriteWindow_TileExpanders, index = swTileFlags
; (0 none, 1 H, 2 V, 3 both). Out: Y += $20.
SpriteWindow_ExpandTile:
    .a8
    lda #$00
    xba
    lda a:.loword(swTileFlags)
    asl a
    rep #$20
    .a16
    phx
    tax
    pla
    sep #$20
    .a8
    jsr (.loword(SpriteWindow_TileExpanders),x)
    rts

; Expands one 2bpp tile from Gfx_SpriteWindowTiles+A to 4bpp at uiTileStaging+Y: planes 0/1
; copied, plane 2 = plane 0 | (plane 1 & swPlane1Mask), plane 3 = 0. Out: Y += $20.
; A 8-bit (its 16-bit value is the source offset), X/Y 16-bit.
SpriteWindow_ExpandTilePlain:
    tax
    .a8
    lda #$08
@nextRow:
    xba
    lda f:Gfx_SpriteWindowTiles,x
    sta a:.loword(uiTileStaging),y
    lda f:Gfx_SpriteWindowTiles+1,x
    sta a:.loword(uiTileStaging+1),y
    and a:.loword(swPlane1Mask)
    ora a:.loword(uiTileStaging),y
    sta a:.loword(uiTileStaging+16),y
    lda #$00
    sta a:.loword(uiTileStaging+17),y
    inx
    inx
    iny
    iny
    xba
    dec a
    bne @nextRow
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    rts

; As SpriteWindow_ExpandTilePlain, rows taken bottom to top (vertical flip), and plane 2 =
; plane 0 | plane 1 (no mask).
SpriteWindow_ExpandTileVFlip:
    rep #$20
    .a16
    clc
    adc #$000E
    tax
    sep #$20
    .a8
    lda #$08
@nextRow:
    xba
    lda f:Gfx_SpriteWindowTiles,x
    sta a:.loword(uiTileStaging),y
    lda f:Gfx_SpriteWindowTiles+1,x
    sta a:.loword(uiTileStaging+1),y
    ora a:.loword(uiTileStaging),y
    sta a:.loword(uiTileStaging+16),y
    lda #$00
    sta a:.loword(uiTileStaging+17),y
    dex
    dex
    iny
    iny
    xba
    dec a
    bne @nextRow
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    rts

; As SpriteWindow_ExpandTilePlain, every byte bit-reversed by Ui_ReverseBits (horizontal
; flip), and plane 2 = plane 0 | plane 1 (no mask).
SpriteWindow_ExpandTileHFlip:
    tax
    .a8
    lda #$08
@nextRow:
    xba
    lda f:Gfx_SpriteWindowTiles,x
    jsr Ui_ReverseBits
    sta a:.loword(uiTileStaging),y
    lda f:Gfx_SpriteWindowTiles+1,x
    jsr Ui_ReverseBits
    sta a:.loword(uiTileStaging+1),y
    ora a:.loword(uiTileStaging),y
    sta a:.loword(uiTileStaging+16),y
    lda #$00
    sta a:.loword(uiTileStaging+17),y
    inx
    inx
    iny
    iny
    xba
    dec a
    bne @nextRow
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    rts

; As SpriteWindow_ExpandTilePlain with both flips, and plane 2 = plane 0 | plane 1 (no mask).
SpriteWindow_ExpandTileHVFlip:
    tax
    rep #$20
    .a16
    txa
    clc
    adc #$000E
    tax
    sep #$20
    .a8
    lda #$08
@nextRow:
    xba
    lda f:Gfx_SpriteWindowTiles,x
    jsr Ui_ReverseBits
    sta a:.loword(uiTileStaging),y
    lda f:Gfx_SpriteWindowTiles+1,x
    jsr Ui_ReverseBits
    sta a:.loword(uiTileStaging+1),y
    ora a:.loword(uiTileStaging),y
    sta a:.loword(uiTileStaging+16),y
    lda #$00
    sta a:.loword(uiTileStaging+17),y
    dex
    dex
    iny
    iny
    xba
    dec a
    bne @nextRow
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    rts

; Sprite window: loads the two colour sets of windowStyle (Window_StyleColoursA / B, 6 bytes
; each in Pal_WindowColourSets) into colours 1-3 and 5-7 of sprite palette 7
; (spritePaletteShadow+$E2 and +$EA) and the style colour into spritePaletteShadow+$E4.
; Window_LoadPaletteColours also sets bgPaletteShadow entries 2 and 10 on each call.
SpriteWindow_LoadColours:
    .a8
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    phx
    lda f:Window_StyleColoursA,x
    rep #$20
    .a16
    asl a
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    tay
    .i16
    ldx #$01E0
    sep #$20
    .a8
    jsr Window_LoadPaletteColours
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda f:Window_StyleColoursB,x
    rep #$20
    .a16
    asl a
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    tay
    ldx #$01E8
    sep #$20
    .a8
    jsr Window_LoadPaletteColours
    rep #$20
    .a16
    pla
    asl a
    tax
    lda a:.loword(windowColours),x
    sta f:spritePaletteShadow+228
    sep #$20
    .a8
    rts

; Control code $51 [close]: runs one step (windowCloseStep) of the close sequence per frame:
; Window_CloseSteps, or SpriteWindow_CloseSteps in BG mode 7.
Dialogue_CodeClose:
    .a8
    lda #$00
    xba
    lda a:.loword(windowCloseStep)
    asl a
    tax
    lda f:dialogueBgMode
    cmp #$07
    beq @spriteWindow
    jsr (.loword(Window_CloseSteps),x)
    bra @done
@spriteWindow:
    jsr (.loword(SpriteWindow_CloseSteps),x)
@done:
    rts

; Control code $52 [clear], step 0: blanks the text area from the window origin. Branches
; into Window_ClearRows.
Window_ClearFromOrigin:
    lda a:.loword(windowOriginColumn)
    sta a:.loword(tileColumn)
    lda a:.loword(windowOriginRow)
    sta a:.loword(tileRow)
    bra Window_ClearRows

; [clear] step 1: blanks the rest of the text area from where step 0 stopped.
Window_ClearFromCursor:
    lda a:.loword(textCursorColumn)
    sta a:.loword(tileColumn)
    lda a:.loword(textCursorRow)
    sta a:.loword(tileRow)

; Blanks windowHeight/2 rows of the text area with tile $0118 (0 when event flag $F8 is
; set), saves the position in textCursorRow/Column and advances windowClearStep.
Window_ClearRows:
    lda a:.loword(windowHeight)
    lsr a
    sta a:.loword(loopRows)
@nextRow:
    lda a:.loword(windowWidth)
    lsr a
    bcc @storeColumns
    inc a
@storeColumns:
    sta a:.loword(loopColumns)
@nextCell:
    .i16
    ldx #$0118
    lda a:.loword(eventFlags+248)
    beq @putLeftTile
    ldx #$0000
@putLeftTile:
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    lda a:.loword(loopColumns)
    .a8
    cmp #$01
    bne @secondTile
    lda a:.loword(windowWidth)
    lsr a
    bcs @nextColumn
@secondTile:
    ldx #$0118
    lda a:.loword(eventFlags+248)
    beq @putRightTile
    ldx #$0000
@putRightTile:
    jsr Window_PutTile
@nextColumn:
    iny
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @nextCell
    lda a:.loword(windowOriginColumn)
    sta a:.loword(tileColumn)
    inc a:.loword(tileRow)
    dec a:.loword(loopRows)
    bne @nextRow
    lda a:.loword(tileColumn)
    sta a:.loword(textCursorColumn)
    lda a:.loword(tileRow)
    sta a:.loword(textCursorRow)
    inc a:.loword(windowClearStep)
    rts

; [clear] last step: resets the print cursor, ends the code, steps the stream past it unless
; dialogueFlags bit 4 was set, and clears all of dialogueFlags (the AND keeps only bits the
; bit-4 test left, so it stores 0), windowClearStep, windowOpenStep and spriteWindowClearing.
Window_FinishClear:
    jsr Print_ResetCursor
    stz a:.loword(windowClearStep)
    .a8
    lda #$00
    stz a:.loword(dialogueCode)
    lda f:dialogueFlags
    and #$10
    pha
    bne @clearFlags
    rep #$20
    .a16
    lda f:textStreamPtr
    inc a
    sta f:textStreamPtr
    sep #$20
    .a8
@clearFlags:
    pla
    and #$EE
    sta f:dialogueFlags
    stz a:.loword(windowClearStep)
    stz a:.loword(windowOpenStep)
    stz a:.loword(spriteWindowClearing)
    rts

; Sprite window close, step 0: removes the window object (byte 0 of the record at
; windowObjectPtr = 0) and advances windowCloseStep.
SpriteWindow_Close:
    rep #$20
    .a16
    lda f:windowObjectPtr
    tax
    sep #$20
    .a8
    stz a:$0000,x
    inc a:.loword(windowCloseStep)
    rts

; Close step 0: on the first call (swTileFlags = 0, then set to 1) reads the window rectangle
; (Window_LoadGeometry; the one-line window also sets dialogueDmaFlags bit 3 and requests
; bits 0 and 2). Every call moves the top and bottom rows one row towards the centre
; (Window_ClearTile / Window_PutTile move a cell). When the rows meet, stages a blank tile
; whose last row is $00FF, uploads it to VRAM $4900 and advances windowCloseStep.
; In: Y = stream offset of the code.
Window_CloseCollapseRows:
    lda a:.loword(swTileFlags)
    bne @collapse
    lda a:.loword(windowKind)
    .a8
    cmp #WINDOW_KIND_SINGLE_LINE
    bne @loadGeometry
    lda f:dialogueDmaFlags
    ora #$08
    sta f:dialogueDmaFlags
    lda f:dialogueRequests
    ora #$05
    sta f:dialogueRequests
    lda f:dialogueRequestLog
    and #$DF
    sta f:dialogueRequestLog
@loadGeometry:
    lda f:textStreamPtr+2
    iny
    phb
    pha
    plb
    lda a:$0000,y
    plb
    sep #$20
    jsr Window_LoadGeometry
    pha
    lda #$01
    sta a:.loword(swTileFlags)
    pla
    sta a:.loword(windowLeft)
    clc
    adc a:.loword(loopColumns)
    sta a:.loword(windowRight)
    xba
    sta a:.loword(windowTop)
    clc
    adc a:.loword(loopRows)
    inc a
    sta a:.loword(windowBottom)
    inc a:.loword(windowWidth)
    inc a:.loword(windowWidth)
@collapse:
    lda a:.loword(windowWidth)
    sta a:.loword(loopColumns)
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
@collapseTop:
    jsr Window_ClearTile
    inc a:.loword(tileRow)
    jsr Window_PutTile
    dec a:.loword(tileRow)
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @collapseTop
    lda a:.loword(windowWidth)
    sta a:.loword(loopColumns)
    dec a:.loword(loopRows)
    beq @collapsed
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    lda a:.loword(windowBottom)
    sta a:.loword(tileRow)
@collapseBottom:
    jsr Window_ClearTile
    dec a:.loword(tileRow)
    jsr Window_PutTile
    inc a:.loword(tileRow)
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @collapseBottom
    inc a:.loword(windowTop)
    dec a:.loword(windowBottom)
    dec a:.loword(loopRows)
    bne @done
@collapsed:
    stz a:.loword(uiTileStaging)
    .i16
    ldx #$9400
    ldy #$9401
    rep #$20
    .a16
    lda #$001F
    mvn $7E0000,$7E0000
    lda #$00FF
    sta a:.loword(uiTileStaging+14)
    ldx #$4900
    txa
    sta f:dialogueTileVram
    lda #$0020
    sta f:dialogueTileSize
    sep #$20
    .a8
    lda #$07
    jsr Dialogue_RequestUpload
    inc a:.loword(windowCloseStep)
    lda a:.loword(windowWidth)
    dec a
    dec a
    sta a:.loword(loopColumns)
    inc a:.loword(windowRight)
@done:
    rts

; Close step 1: draws the collapsed window as a two-row bar (tiles $0120/$8120). With event
; flag $F8 set, skips to step 4 and puts back the style's pattern (savedWindowPattern).
Window_CloseDrawBar:
    lda a:.loword(eventFlags+248)
    beq @drawBar
    .a8
    lda #$04
    sta a:.loword(windowCloseStep)
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda a:.loword(savedWindowPattern)
    sta a:.loword(windowPatterns),x
    bra @done
@drawBar:
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    pha
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    lda a:.loword(windowWidth)
    sta a:.loword(loopColumns)
    pha
@topRow:
    .i16
    ldx #$0120
    phx
    jsr Window_PutTile
    plx
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @topRow
    pla
    sta a:.loword(loopColumns)
    pla
    sta a:.loword(tileColumn)
    inc a:.loword(tileRow)
@bottomRow:
    ldx #$8120
    phx
    jsr Window_PutTile
    plx
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @bottomRow
    inc a:.loword(windowCloseStep)
    lda a:.loword(windowWidth)
    dec a
    dec a
    sta a:.loword(loopColumns)
@done:
    rts

; Close step 2: shortens the bar from both ends, two columns from each end per frame
; (Window_ShiftCellsRight / Window_ShiftCellsLeft).
Window_CloseShrinkBar:
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    jsr Window_ShiftCellsRight
    inc a:.loword(windowLeft)
    dec a:.loword(loopColumns)
    beq @nextStep
    lda a:.loword(windowRight)
    sta a:.loword(tileColumn)
    dec a:.loword(tileRow)
    jsr Window_ShiftCellsLeft
    dec a:.loword(windowRight)
    dec a:.loword(loopColumns)
    beq @nextStep
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    jsr Window_ShiftCellsRight
    inc a:.loword(windowLeft)
    dec a:.loword(loopColumns)
    beq @nextStep
    lda a:.loword(windowRight)
    sta a:.loword(tileColumn)
    dec a:.loword(tileRow)
    jsr Window_ShiftCellsLeft
    dec a:.loword(windowRight)
    dec a:.loword(loopColumns)
    bne @done
@nextStep:
    inc a:.loword(windowCloseStep)
@done:
    rts

; Close step 3: blanks the last 2x2 cells.
Window_CloseClearCenter:
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    jsr Window_ClearTile
    inc a:.loword(tileRow)
    jsr Window_ClearTile
    inc a:.loword(tileColumn)
    jsr Window_ClearTile
    dec a:.loword(tileRow)
    jsr Window_ClearTile
    inc a:.loword(windowCloseStep)
    rts

; Close step 4: clears the first $2C bytes of windowTilemap (not for the gold window), resets
; the close state, steps the stream past the code (unless a choice was made), sets
; dialogueFlags bit 7 and, for the gold window, clears dialogueWindowFlags bit 0; then
; Dialogue_RestoreStream (returns to the saved stream when the gold window is current).
Window_CloseFinish:
    lda a:.loword(windowKind)
    .a8
    cmp #WINDOW_KIND_GOLD
    beq @resetState
    .i16
    ldy #$002C
    ldx #$0000
@clearTilemap:
    stz a:.loword(windowTilemap),x
    inx
    dey
    bne @clearTilemap
@resetState:
    stz a:.loword(windowCloseStep)
    stz a:.loword(swTileFlags)
    stz a:.loword(dialogueCode)
    lda f:dialogueRequests
    bit #$80
    bne @markClosed
    rep #$20
    .a16
    lda f:textStreamPtr
    inc a
    sta f:textStreamPtr
    sep #$20
    .a8
@markClosed:
    lda f:dialogueFlags
    ora #$80
    sta f:dialogueFlags
    lda a:.loword(windowKind)
    cmp #WINDOW_KIND_GOLD
    bne @restoreStream
    lda #$01
    trb a:.loword(dialogueWindowFlags)
@restoreStream:
    jsr Dialogue_RestoreStream
    rts

; Open step 0: clears uiTileStaging ($700 bytes), sets windowTilemapPtr, loads the window
; tiles and (except for the one-line window) colours, takes over the stream
; (dialogueRequests = $0F) and requests upload $20. With event flag $F8 set, forces pattern 4
; for the style (old value kept in savedWindowPattern) and jumps to step 5 (no animation).
Window_OpenStart:
    .a8
    lda #$02
    sta a:.loword(windowOpenUnused)
    .i16
    ldx #$9C00
    stx a:.loword(windowTilemapPtr)
    stz a:.loword(uiTileStaging)
    rep #$20
    .a16
    lda #$06FF
    ldx #$9400
    ldy #$9401
    mvn $7E0000,$7E0000
    sep #$20
    .a8
    jsr Window_LoadTileGraphics
    lda a:.loword(windowKind)
    cmp #WINDOW_KIND_SINGLE_LINE
    beq @takeStream
    jsr Window_LoadColours
@takeStream:
    lda #$0F
    sta f:dialogueRequests
    inc a:.loword(windowOpenStep)
    lda a:.loword(eventFlags+248)
    beq @requestUpload
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda a:.loword(windowPatterns),x
    sta a:.loword(savedWindowPattern)
    lda #$04
    sta a:.loword(windowPatterns),x
    lda #$05
    sta a:.loword(windowOpenStep)
    jsr Window_LoadGeometry
@requestUpload:
    lda #$20
    jsr Dialogue_RequestUpload
    rts

; Loads the colours of windowStyle (Window_StyleColoursA, B, A) into bgPaletteShadow entries
; 1-3, 5-7 and 9-11 (Window_LoadPaletteColours, which also sets entries 2 and 10 to the
; style colour) and sets bgPaletteShadow+$16 (entry 11) = $7C1F.
Window_LoadColours:
    .a8
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda f:Window_StyleColoursA,x
    rep #$20
    .a16
    asl a
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    tay
    sep #$20
    .a8
    .i16
    ldx #$0000
    phy
    jsr Window_LoadPaletteColours
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda f:Window_StyleColoursB,x
    rep #$20
    .a16
    asl a
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    tay
    ldx #$0008
    sep #$20
    .a8
    jsr Window_LoadPaletteColours
    ply
    ldx #$0010
    jsr Window_LoadPaletteColours
    rep #$20
    .a16
    lda #$7C1F
    sta f:bgPaletteShadow+22
    sep #$20
    .a8
    rts

; Copies the 8 border tiles of windowStyle (Gfx_SpriteWindowTiles + style * $80) and the 8
; tiles of its pattern (Gfx_TextBlendMasks + pattern * $80) to uiTileStaging, sets the last
; row of the following tile to $00FF and queues the $110 bytes for VRAM $4880.
; textRowVramStep is set to 0 and used as the gap between tiles.
Window_LoadTileGraphics:
    .i16
    ldy #$0000
    sty a:.loword(textRowVramStep)
    ldy #$9400
    rep #$20
    .a16
    lda a:.loword(windowStyle)
    and #$00FF
    xba
    lsr a
    clc
    adc #.loword(Gfx_SpriteWindowTiles)
    tax
    lda #$0008
    sta a:.loword(windowTilesLeft)
@copyBorderTiles:
    lda #$000F
    mvn Gfx_SpriteWindowTiles,$7E0000
    tya
    clc
    adc a:.loword(textRowVramStep)
    tay
    lda a:.loword(windowTilesLeft)
    dec a
    sta a:.loword(windowTilesLeft)
    bne @copyBorderTiles
    sep #$20
    .a8
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda a:.loword(windowPatterns),x
    rep #$20
    .a16
    xba
    lsr a
    clc
    adc #.loword(Gfx_TextBlendMasks)
    tax
    lda #$0008
    sta a:.loword(windowTilesLeft)
@copyPatternTiles:
    lda #$000F
    mvn Gfx_TextBlendMasks,$7E0000
    tya
    clc
    adc a:.loword(textRowVramStep)
    tay
    lda a:.loword(windowTilesLeft)
    dec a
    sta a:.loword(windowTilesLeft)
    bne @copyPatternTiles
    tyx
    lda #$00FF
    sta a:$000E,x
    lda #$4880
    sta f:dialogueTileVram
    lda #$0110
    jsr Window_SetUploadSize
    sep #$20
    .a8
    rts

; Open step 1: draws the 2x2 seed of the window (tile $0120 in the four flips) at the open
; position from Window_LoadGeometry. The one-line window skips to step 3 with the rectangle
; at the text origin.
Window_OpenDrawSeed:
    jsr Window_LoadGeometry
    sta a:.loword(tileColumn)
    sta a:.loword(windowLeft)
    inc a
    sta a:.loword(windowRight)
    xba
    sta a:.loword(tileRow)
    sta a:.loword(windowTop)
    inc a
    sta a:.loword(windowBottom)
    .i16
    ldx #$0120
    jsr Window_PutTile
    inc a:.loword(tileRow)
    ldx #$8120
    jsr Window_PutTile
    dec a:.loword(tileRow)
    inc a:.loword(tileColumn)
    ldx #$4120
    jsr Window_PutTile
    inc a:.loword(tileRow)
    ldx #$C120
    jsr Window_PutTile
    inc a:.loword(windowOpenStep)
    lda a:.loword(windowKind)
    .a8
    cmp #WINDOW_KIND_SINGLE_LINE
    bne @done
    lda #$03
    sta a:.loword(windowOpenStep)
    lda a:.loword(windowOriginRow)
    sta a:.loword(windowTop)
    lda a:.loword(windowOriginColumn)
    dec a
    sta a:.loword(windowLeft)
@done:
    rts

; Open step 2: moves the left and right edges outwards, up to four columns per frame.
Window_OpenWiden:
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    .i16
    ldx #$0120
    jsr Window_PutTile
    inc a:.loword(tileRow)
    ldx #$8120
    jsr Window_PutTile
    dec a:.loword(tileColumn)
    lda a:.loword(tileColumn)
    sta a:.loword(windowLeft)
    dec a:.loword(loopColumns)
    beq @nextStep
    ldx #$8120
    jsr Window_PutTile
    dec a:.loword(tileRow)
    ldx #$0120
    jsr Window_PutTile
    dec a:.loword(tileColumn)
    lda a:.loword(tileColumn)
    sta a:.loword(windowLeft)
    dec a:.loword(loopColumns)
    beq @nextStep
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    lda a:.loword(windowRight)
    sta a:.loword(tileColumn)
    ldx #$0120
    jsr Window_PutTile
    inc a:.loword(tileRow)
    ldx #$8120
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    lda a:.loword(tileColumn)
    sta a:.loword(windowRight)
    dec a:.loword(loopColumns)
    beq @nextStep
    ldx #$8120
    jsr Window_PutTile
    dec a:.loword(tileRow)
    ldx #$0120
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    lda a:.loword(tileColumn)
    sta a:.loword(windowRight)
    dec a:.loword(loopColumns)
    bne @done
@nextStep:
    inc a:.loword(windowOpenStep)
@done:
    rts

; Moves the two cells at (tileRow, tileColumn) and the row below one column to the left
; (Window_ClearTile returns the old entry, Window_PutTile stores it). Out: tileRow + 1,
; tileColumn - 1.
Window_ShiftCellsLeft:
    jsr Window_ClearTile
    dec a:.loword(tileColumn)
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    inc a:.loword(tileRow)
    jsr Window_ClearTile
    dec a:.loword(tileColumn)
    jsr Window_PutTile
    rts

; Moves the two cells at (tileRow, tileColumn) and the row below one column to the right.
; Out: tileRow + 1, tileColumn + 1.
Window_ShiftCellsRight:
    jsr Window_ClearTile
    inc a:.loword(tileColumn)
    jsr Window_PutTile
    dec a:.loword(tileColumn)
    inc a:.loword(tileRow)
    jsr Window_ClearTile
    inc a:.loword(tileColumn)
    jsr Window_PutTile
    rts

; Open step 3: draws the full-width top and bottom edges as two adjacent rows from the
; style's edge tiles in Window_EdgeTiles (mirrored for the right half and the bottom row);
; resets windowSideTileOffset for step 4.
Window_OpenDrawEdges:
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    lda a:.loword(windowWidth)
    inc a
    inc a
    lsr a
    bcc @leftHalfColumns
    inc a
@leftHalfColumns:
    sta a:.loword(loopColumns)
    .a8
    lda #$00
    xba
    lda a:.loword(windowStyle)
    rep #$20
    .a16
    asl a
    sta a:.loword(uiScratch)
    asl a
    asl a
    asl a
    asl a
    sec
    sbc a:.loword(uiScratch)
    tax
    sep #$20
    .a8
    phx
@topLeftHalf:
    lda f:Window_EdgeTiles,x
    xba
    inx
    lda f:Window_EdgeTiles,x
    inx
    xba
    txy
    tax
    jsr Window_PutTile
    tyx
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @topLeftHalf
    lda a:.loword(windowWidth)
    inc a
    inc a
    lsr a
    sta a:.loword(loopColumns)
    bcc @mirrorStart
    dex
    dex
@mirrorStart:
    dex
@topRightHalf:
    lda f:Window_EdgeTiles,x
    eor #$40
    xba
    dex
    lda f:Window_EdgeTiles,x
    dex
    txy
    tax
    jsr Window_PutTile
    tyx
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @topRightHalf
    lda a:.loword(windowWidth)
    inc a
    inc a
    lsr a
    bcc @bottomColumns
    inc a
@bottomColumns:
    sta a:.loword(loopColumns)
    inc a:.loword(tileRow)
    .i16
    ldx #$0000
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    plx
@bottomLeftHalf:
    lda f:Window_EdgeTiles,x
    xba
    inx
    lda f:Window_EdgeTiles,x
    inx
    eor #$80
    txy
    xba
    tax
    jsr Window_PutTile
    tyx
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @bottomLeftHalf
    lda a:.loword(windowWidth)
    inc a
    inc a
    lsr a
    sta a:.loword(loopColumns)
    bcc @bottomMirrorStart
    dex
    dex
@bottomMirrorStart:
    dex
@bottomRightHalf:
    lda f:Window_EdgeTiles,x
    eor #$C0
    xba
    dex
    lda f:Window_EdgeTiles,x
    dex
    txy
    tax
    jsr Window_PutTile
    tyx
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @bottomRightHalf
    stz a:.loword(windowSideTileOffset)
    stz a:.loword(windowSideTileOffset+1)
    inc a:.loword(windowOpenStep)
    rts

; Open step 4: moves the top edge up and the bottom edge down by one row per frame,
; filling the side tiles (Window_SideTiles[style * 8 + windowSideTileOffset], offset +2
; per frame) and the interior (tile $0118).
Window_OpenGrowHeight:
    lda a:.loword(windowWidth)
    lsr a
    bcc @topColumns
    inc a
@topColumns:
    sta a:.loword(loopColumns)
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    .a8
    lda #$00
    xba
    lda a:.loword(windowStyle)
    rep #$20
    .a16
    asl a
    asl a
    asl a
    clc
    adc a:.loword(windowSideTileOffset)
    tax
    sep #$20
    .a8
    lda f:Window_SideTiles,x
    inx
    xba
    lda f:Window_SideTiles,x
    xba
    tax
    phx
    jsr Window_PutTile
    dec a:.loword(tileRow)
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    inc a:.loword(tileRow)
@topInterior:
    .i16
    ldx #$0118
    jsr Window_PutTile
    dec a:.loword(tileRow)
    jsr Window_PutTile
    lda a:.loword(loopColumns)
    cmp #$01
    bne @topSecondCell
    lda a:.loword(windowWidth)
    lsr a
    bcs @topNextPair
@topSecondCell:
    inc a:.loword(tileColumn)
    inc a:.loword(tileRow)
    ldx #$0118
    jsr Window_PutTile
    dec a:.loword(tileRow)
    jsr Window_PutTile
@topNextPair:
    inc a:.loword(tileColumn)
    inc a:.loword(tileRow)
    dec a:.loword(loopColumns)
    bne @topInterior
    rep #$20
    .a16
    pla
    pha
    eor #$4000
    tax
    sep #$20
    .a8
    jsr Window_PutTile
    dec a:.loword(tileRow)
    jsr Window_PutTile
    lda a:.loword(tileRow)
    sta a:.loword(windowTop)
    dec a:.loword(loopRows)
    bne @growBottom
    brl @nextStep
@growBottom:
    lda a:.loword(windowWidth)
    lsr a
    bcc @bottomColumnCount
    inc a
@bottomColumnCount:
    sta a:.loword(loopColumns)
    lda a:.loword(windowBottom)
    sta a:.loword(tileRow)
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    rep #$20
    .a16
    pla
    eor #$8000
    tax
    phx
    sep #$20
    .a8
    jsr Window_PutTile
    inc a:.loword(tileRow)
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    dec a:.loword(tileRow)
@bottomInterior:
    ldx #$0118
    jsr Window_PutTile
    inc a:.loword(tileRow)
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    dec a:.loword(tileRow)
    lda a:.loword(loopColumns)
    cmp #$01
    bne @bottomSecondCell
    lda a:.loword(windowWidth)
    lsr a
    bcs @bottomNextPair
@bottomSecondCell:
    ldx #$0118
    jsr Window_PutTile
    inc a:.loword(tileRow)
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    dec a:.loword(tileRow)
@bottomNextPair:
    dec a:.loword(loopColumns)
    bne @bottomInterior
    rep #$20
    .a16
    pla
    eor #$4000
    tax
    sep #$20
    .a8
    jsr Window_PutTile
    inc a:.loword(tileRow)
    jsr Window_PutTile
    lda a:.loword(tileRow)
    sta a:.loword(windowBottom)
    dec a:.loword(loopRows)
    bne @nextSideTile
@nextStep:
    inc a:.loword(windowOpenStep)
@nextSideTile:
    inc a:.loword(windowSideTileOffset)
    inc a:.loword(windowSideTileOffset)
    rts

; Open last step: resets the print cursor, ends the code, clears dialogueFlags bits 0 and 2
; and dialogueSingleLine bits 0-1, steps the stream past the code, then
; Dialogue_RestoreStream (back to the saved stream when the gold window is current).
Window_OpenFinish:
    stz a:.loword(windowOpenStep)
    jsr Print_ResetCursor
    stz a:.loword(dialogueCode)
    lda f:dialogueFlags
    .a8
    and #$FA
    sta f:dialogueFlags
    lda f:dialogueSingleLine
    and #$FC
    sta f:dialogueSingleLine
    rep #$20
    .a16
    lda f:textStreamPtr
    inc a
    sta f:textStreamPtr
    sep #$20
    .a8
    jsr Dialogue_RestoreStream
    rts

; dialogueTileSize = $0100.
Window_SetRowUploadSize:
    rep #$20
    .a16
    lda #$0100
    sta f:dialogueTileSize
    sep #$20
    .a8
    rts

; Loads the geometry of windowKind from Window_Tables: windowHeight/Width (and
; loopRows/Columns), dialogueTilemapSize ($0500 for the gold window), and unless closing
; windowTextRows/Columns and windowOriginRow/Column.
; Out: A = left column, B = top row of the window (of the closed position for [close]).
; Switches DB to $C7 while reading; X and Y clobbered.
Window_LoadGeometry:
    phb
    .a8
    lda #$C7
    pha
    plb
    lda #$00
    xba
    lda f:windowKind
    asl a
    tax
    lda a:Window_Size,x
    xba
    lda a:Window_Size+1,x
    tay
    lda a:Window_TilemapSize,x
    sta f:dialogueTilemapSize
    lda a:Window_TilemapSize+1,x
    sta f:dialogueTilemapSize+1
    lda f:windowKind
    cmp #WINDOW_KIND_GOLD
    bne @checkClosing
    rep #$20
    .a16
    lda #$0500
    sta f:dialogueTilemapSize
    sep #$20
    .a8
@checkClosing:
    lda f:dialogueCode
    cmp #TEXT_CODE_CLOSE
    beq @closePosition
    rep #$20
    .a16
    lda a:Window_TextSize,x
    sta f:windowTextRows
    lda a:Window_Origin,x
    sta f:windowOriginRow
    sep #$20
    .a8
    lda a:Window_OpenPosition,x
    xba
    lda a:Window_OpenPosition+1,x
    bra @setSize
@closePosition:
    lda a:Window_ClosePosition,x
    xba
    lda a:Window_ClosePosition+1,x
@setSize:
    plb
    rep #$20
    .a16
    pha
    tya
    xba
    sta a:.loword(loopRows)
    sta a:.loword(windowHeight)
    pla
    sep #$20
    .a8
    rts

; Copies 3 colours (6 bytes) from Pal_WindowColourSets+Y to bgPaletteShadow+2+X and sets
; bgPaletteShadow entries 2 and 10 (fixed, not X-relative) to the colour of windowStyle.
; In: X, Y byte offsets; DB = $7E. Out: X, Y advanced by 6.
Window_LoadPaletteColours:
    phb
    .a8
    lda #$D2
    pha
    plb
    lda #$06
@copyColour:
    xba
    lda a:Pal_WindowColourSets,y
    sta f:bgPaletteShadow+2,x
    xba
    inx
    iny
    dec a
    bne @copyColour
    plb
    rep #$20
    .a16
    lda a:.loword(windowStyle)
    and #$00FF
    asl a
    tax
    lda a:.loword(windowColours),x
    sta f:bgPaletteShadow+4
    sta f:bgPaletteShadow+20
    sep #$20
    .a8
    rts

; Reverses the bit order of A (8-bit) into A, using bitReverseAcc. B preserved.
Ui_ReverseBits:
    xba
    pha
    stz a:.loword(bitReverseAcc)
    .a8
    lda #$08
@nextBit:
    xba
    asl a
    ror a:.loword(bitReverseAcc)
    xba
    dec a
    bne @nextBit
    pla
    xba
    lda a:.loword(bitReverseAcc)
    rts

; Initialises the UI: clears 256 bytes of page $1D from $1D00 + X (X is not set: the count
; is overwritten, see the inline note), sets dialogueTilemapSize low byte = 1, clears
; 7E:9000-A25F, builds windowColours, sets windowTilemapPtr, textLineFullEnds = 1,
; creditsStep = 6 and the window styles' patterns to 0-7. JSL, returns RTL.
Ui_Init:
    php
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$00
    pha
    plb
    lda #$30
    lda #$00                            ; original bug: overwrites the count, so 256 bytes from $1D00+X are cleared
@clearPage:
    stz a:dialogueFlags,x
    inx
    dec a
    bne @clearPage
    lda #$01
    sta a:dialogueTilemapSize
    lda #$7E
    pha
    plb
    ldy #$1260
    ldx #$0000
@clearUiRam:
    stz a:.loword(textGlyphRows),x
    inx
    dey
    bne @clearUiRam
    jsr Window_InitColourTable
    ldx #$9C00
    stx a:.loword(windowTilemapPtr)
    lda #$01
    sta a:.loword(textLineFullEnds)
    lda #$06
    sta a:.loword(creditsStep)
    ldx #$0008
    lda #$07
@setPattern:
    sta a:.loword(windowStyle),x
    dec a
    dex
    bne @setPattern
    plb
    plp
    rtl

; Builds windowColours: for each of the 8 styles the colour at Pal_WindowColourSets + 2 +
; 6 * Window_StyleColoursA[style].
Window_InitColourTable:
    .a8
    lda #$08
    sta a:.loword(uiLoopCount)
    .i16
    ldx #$0000
    ldy #$0000
@nextStyle:
    phx
    lda #$00
    xba
    lda f:Window_StyleColoursA,x
    asl a
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    tax
    rep #$20
    .a16
    lda f:Pal_WindowColourSets+2,x
    sta a:.loword(windowColours),y
    plx
    sep #$20
    .a8
    iny
    iny
    inx
    dec a:.loword(uiLoopCount)
    bne @nextStyle
    rts

; Resets the print state: cursor to the window origin, first text tile $122, all step
; counters, swTileFlags, dialogueCode and the line counters to 0, clears dialogueSingleLine
; bit 0. JSL, returns RTL; A, P and DB preserved.
Dialogue_ResetState:
    pha
    phb
    php
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$7E
    pha
    plb
    lda a:.loword(windowOriginRow)
    sta a:.loword(textCursorRow)
    lda a:.loword(windowOriginColumn)
    sta a:.loword(textCursorColumn)
    ldx #$0122
    stx a:.loword(textNextTile)
    stz a:.loword(windowOpenStep)
    stz a:.loword(printStep)
    stz a:.loword(windowCloseStep)
    stz a:.loword(windowClearStep)
    stz a:.loword(swTileFlags)
    stz a:.loword(choiceStep)
    stz a:.loword(dialogueCode)
    stz a:.loword(textPlaceIndex)
    stz a:.loword(textCharsPlaced)
    stz a:.loword(textLineBuffer)
    lda f:dialogueSingleLine
    and #$FE
    sta f:dialogueSingleLine
    plp
    plb
    pla
    rtl

; Saves textStreamPtr+1 in textSavedStream and windowKind in savedWindowKind, unless the
; gold window is already the current one.
Dialogue_SaveStream:
    lda f:windowKind
    .a8
    cmp #WINDOW_KIND_GOLD
    beq @done
    rep #$20
    .a16
    lda f:textStreamPtr
    inc a
    sta a:.loword(textSavedStream)
    sep #$20
    .a8
    lda f:textStreamPtr+2
    sta a:.loword(textSavedStream+2)
    lda f:windowKind
    sta f:savedWindowKind
@done:
    rts

; If the gold window is current: restores windowKind and the stream saved by
; Dialogue_SaveStream and reloads the geometry and print cursor.
Dialogue_RestoreStream:
    phb
    .a8
    lda #$7E
    pha
    plb
    lda a:.loword(windowKind)
    cmp #WINDOW_KIND_GOLD
    bne @done
    lda a:.loword(savedWindowKind)
    sta f:windowKind
    jsr Window_LoadGeometry
    jsr Print_ResetCursor
    rep #$20
    .a16
    lda a:.loword(textSavedStream)
    sta f:textStreamPtr
    sep #$20
    .a8
    lda a:.loword(textSavedStream+2)
    sta f:textStreamPtr+2
@done:
    plb
    rts

; Control code $5E [close_gold]: if the gold window is open, switches to it (saving the
; stream) and lets the close sequence run on it; otherwise jumps to close step 4.
Dialogue_CodeCloseGold:
    .a8
    lda #TEXT_CODE_CLOSE
    sta a:.loword(dialogueCode)
    lda a:.loword(dialogueWindowFlags)
    and #$01
    bne Dialogue_SwitchToGoldWindow
    lda #$04
    sta a:.loword(windowCloseStep)
    bra Dialogue_GoldCodeDone

; Control code $5D [open_gold]: unless already open, marks the gold window open and switches
; to it, so the open sequence draws it.
Dialogue_CodeOpenGold:
    .a8
    lda #TEXT_CODE_OPEN
    sta a:.loword(dialogueCode)
    lda a:.loword(dialogueWindowFlags)
    and #$01
    bne Dialogue_GoldCodeDone
    lda #$01
    tsb a:.loword(dialogueWindowFlags)

Dialogue_SwitchToGoldWindow:
    jsr Dialogue_SaveStream
    .a8
    lda #WINDOW_KIND_GOLD
    sta f:windowKind

Dialogue_GoldCodeDone:
    rts

; Control code $5F [gold]: switches to the gold window (saving the stream), builds the gold
; string, loads the geometry and print cursor and prints it (dialogueCode = $53);
; sets dialogueFlags bit 2 and clears bit 6.
Dialogue_CodeGold:
    jsr Dialogue_SaveStream
    .a8
    lda #WINDOW_KIND_GOLD
    sta a:.loword(windowKind)
    jsr Text_BuildGoldString
    jsr Window_LoadGeometry
    jsr Print_ResetCursor
    lda #TEXT_CODE_PRINT
    sta a:.loword(dialogueCode)
    lda f:dialogueFlags
    ora #$04
    and #$BF
    sta f:dialogueFlags
    rts

; Clears the direct page, the three character records (actors 0-2) and characterNames,
; then stores 1 in z:$D9 (controllerCharMask when D = 0: controller 1 has character 0)
; and in actor 0's slotState. DB saved.
Title_ClearPartyRam:
    .i16
    ldx #$0000
@clearDirectPage:
    stz z:$00,x
    inx
    cpx #$0100
    bne @clearDirectPage
    phb
    .a8
    lda #$7E
    pha
    plb
    ldx #$0600
@clearCharacters:
    stz a:.loword(actors-1),x
    dex
    bne @clearCharacters
    ldx #$0080
@clearNames:
    stz a:.loword(characterNames-1),x
    dex
    bne @clearNames
    lda #$01
    sta z:$D9
    sta a:.loword(actors+Actor::slotState)
    plb
    rts

; Sends sound command $80 (music volume) with operand $20. A 16-bit.
Title_SendMusicVolume:
    .a16
    lda #$2080
    sta f:soundCommand
    jsl Sound_Command
    rts

; Restarts the window: resets the print state, window kind 0, dialogueCode = [open], and
; clears the window (Dialogue_Reset).
Dialogue_ForceReopen:
    phb
    .a8
    lda #$7E
    pha
    plb
    jsl Dialogue_ResetState
    lda #WINDOW_KIND_DIALOGUE
    sta a:.loword(windowKind)
    lda #TEXT_CODE_OPEN
    sta a:.loword(dialogueCode)
    jsl Dialogue_Reset
    plb
    rts
