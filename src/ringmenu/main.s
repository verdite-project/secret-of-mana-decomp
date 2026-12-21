; ringmenu/main.s
; C0:6400-C0:6ADE
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export RingMenu_InitEntry, RingMenu_RunEntry, Icons_UploadListEntry, RingMenu_EntrySpritesAddr
.export Shop_OpenBuyEntry, Shop_OpenSellEntry, Shop_OpenForgeEntry, RingMenu_DimPaletteEntry
.export RingMenu_RestorePaletteEntry, Inventory_AddItemEntry, Inventory_AddEquippedItemEntry
.export Inventory_GetWeaponIdEntry, RingMenu_ReturnFar, Inventory_GetWeaponId
.export RingMenu_ZeroDpAndBank, RingMenu_ReopenFar, RingMenu_AnimateUntilIdle
.export RingMenu_LeaveSpellListAndReopen, RingMenu_ResetResult, RingMenu_WaitFrameFar
.export RingMenu_WaitFrame, RingMenu_NextFrameFar, RingMenu_NextFrame
.export RingMenu_UploadIconsAndPalettes, RingMenu_SetCharacterRecord

; Public jump table of the module, one JMP per entry (JSL from other banks, or JMP from the
; system stubs). This entry: RingMenu_Init (from Stub_RingMenu_Init).
RingMenu_InitEntry:
    jmp RingMenu_Init

; Jump-table entry: RingMenu_Run (from Stub_RingMenu_Run).
RingMenu_RunEntry:
    jmp RingMenu_Run

; Jump-table entry: Inventory_AdjustItemCount (no static caller).
Inventory_AdjustItemCountEntry:
    jmp Inventory_AdjustItemCount

; Jump-table entry: Icons_UploadListFar (from LevelsPage_FinishSprites).
Icons_UploadListEntry:
    jmp Icons_UploadListFar

; Word $18C0, the address of ringEntrySprites; LevelsPage_InitSprites loads it as its sprite list
; pointer (levelsIconListPtr).
RingMenu_EntrySpritesAddr:
    .byte $C0, $18

; Jump-table entry: Icons_ExpandTileFar (no static caller).
Icons_ExpandTileEntry:
    jmp Icons_ExpandTileFar

; Jump-table entry: Shop_OpenBuy (from Stub_Shop_OpenBuy).
Shop_OpenBuyEntry:
    jmp Shop_OpenBuy

; Jump-table entry: Shop_OpenSell (from Stub_Shop_OpenSell).
Shop_OpenSellEntry:
    jmp Shop_OpenSell

; Jump-table entry: Shop_OpenForge (from Stub_Shop_OpenForge).
Shop_OpenForgeEntry:
    jmp Shop_OpenForge

; Jump-table entry: RingMenu_DimPaletteFar (from Unused_Fx_DimRingMenuPalette).
RingMenu_DimPaletteEntry:
    jmp RingMenu_DimPaletteFar

; Jump-table entry: RingMenu_RestorePaletteFar (from Unused_Fx_RestoreRingMenuPalette).
RingMenu_RestorePaletteEntry:
    jmp RingMenu_RestorePaletteFar

; Jump-table entry: Inventory_AddItem (from Stub_Inventory_AddItem and Treasure_GiveDrop).
Inventory_AddItemEntry:
    jmp Inventory_AddItem

; Jump-table entry: Inventory_AddEquippedItem (from Character_Init).
Inventory_AddEquippedItemEntry:
    jmp Inventory_AddEquippedItem

; Jump-table entry: Inventory_GetWeaponId (from the WeaponLevels screens).
Inventory_GetWeaponIdEntry:
    jmp Inventory_GetWeaponId

; JSL form of Icons_UploadList. In: X = VRAM word address, 12 icon ids at ringEntrySprites,
; $FF = blank.
Icons_UploadListFar:
    jsl Icons_UploadList
    rtl

; JSL form of Icons_ExpandTile; reached only from the unreferenced entry Icons_ExpandTileEntry.
Icons_ExpandTileFar:
    jsl Icons_ExpandTile
    rtl

; Resets the ring menu memory: ringRotateDir, ringStepActive and the 16 bytes from ringLastRing,
; then ringLastRing of all three characters = RING_WEAPONS. Far, through Stub_RingMenu_Init;
; falls through into RingMenu_ReturnFar.
RingMenu_Init:
    php
    phb
    phd
    jsl RingMenu_ZeroDpAndBank
    rep #$30
    .a16
    .i16
    lda #$0000
    tax
    sep #$20
    .a8
    sta a:ringRotateDir
    sta a:ringStepActive
@clearLastRings:
    sta a:ringLastRing,x
    inx
    cpx #$0010
    bcc @clearLastRings
    lda #$03
    sta a:ringLastRing
    sta a:ringLastRing+1
    sta a:ringLastRing+2

; Shared exit of the far entries: PLD / PLB / PLP / RTL (they all start PHP / PHB / PHD).
RingMenu_ReturnFar:
    pld
    plb
    plp
    rtl

; Dims the background palette as the ring menu does (RingMenu_DimPalette) and sets
; ringModeFlags bit 0 (no text window). Far; only caller Unused_Fx_DimRingMenuPalette.
RingMenu_DimPaletteFar:
    php
    phb
    phd
    jsl RingMenu_ZeroDpAndBank
    sep #$20
    .a8
    lda #$01
    tsb a:ringModeFlags
    jsl RingMenu_DimPalette
    bra RingMenu_ReturnFar

; Restores the palette saved by RingMenu_DimPalette. Far; only caller
; Unused_Fx_RestoreRingMenuPalette.
RingMenu_RestorePaletteFar:
    php
    phb
    phd
    jsl RingMenu_ZeroDpAndBank
    jsl RingMenu_RestorePalette
    bra RingMenu_ReturnFar

; Weapon record of the owned weapon of one type. In: Y = weapon type 0-7. Out: A = type * 9
; + grade (RingMenu_GetEntryItemId on weaponGrades+Y); ringIndex = RING_WEAPONS. Far;
; preserves X, Y, D, DB. Callers: the WeaponLevels screens (through the entry), Shop_Forge.
Inventory_GetWeaponId:
    phx
    phy
    php
    phb
    phd
    jsl RingMenu_ZeroDpAndBank
    sep #$30
    .a8
    .i8
    lda #RING_WEAPONS
    sta a:ringIndex
    tya
    clc
    adc #$54
    tax
    lda f:inventoryHead-$24,x
    jsl RingMenu_GetEntryItemId
    pld
    plb
    plp
    ply
    plx
    rtl

; Sets D = 0 and DB = 0 without changing A. Far (JSL); leaves A and index 16-bit.
RingMenu_ZeroDpAndBank:
    rep #$30
    .a16
    .i16
    pha
    lda #$0000
    tcd
    sep #$20
    .a8
    pha
    plb
    rep #$30
    .a16
    pla
    rtl

; Adds an item to the inventory already marked as worn by a character. In: A = item (see
; Inventory_StoreItem), X = character + 1, both stored with the caller's DB. Far; result in
; eventFlags+15 as Inventory_AddItem.
Inventory_AddEquippedItem:
    php
    phb
    phd
    sep #$30
    .a8
    .i8
    stx a:newItemOwner
    bra Inventory_AddItemForOwner

; Adds an item to the inventory. In: A = item: armour 0-62, item $40 + n, weapon $80 + n
; (type * 9 + grade), stored with the caller's DB. Far. Out: eventFlags+15 = 0 stored, 1
; armour list full, 2 item list full or the stack already holds 4.
Inventory_AddItem:
    php
    phb
    phd
    sep #$20
    .a8
    stz a:newItemOwner

; Common tail of the two add-item entries: newItemId = A, D = DB = 0, Inventory_StoreItem,
; RingMenu_ReturnFar.
Inventory_AddItemForOwner:
    sta a:newItemId
    jsl RingMenu_ZeroDpAndBank
    jsr Inventory_StoreItem
    bra RingMenu_ReturnFar

; Stores item newItemId (owner character + 1 in newItemOwner) in its inventory list:
; armour 1-20 / 22-41 / 43-62 into the first $FF slot of inventoryHead / Body / Accessory
; (11 slots looked at) with the owner in bits 6-7; armour 0, 21, 42 (the "none" pieces)
; are ignored; items $40-$4B add one to the count (bits 5-7, at most 4) of their slot in
; inventoryItems or take a new slot; weapons $80-$C7 set weaponGrades[id / 9] to the grade
; (id mod 9), keeping its owner bits. Out: event flag $0F as Inventory_AddItem.
Inventory_StoreItem:
@entryByte = $01                        ; stack: inventory byte: owner (bits 7-6) and item id; the new owner is ored in
    rep #$10
    .i16
    sep #$20
    .a8
    ldy #$0000
    lda a:newItemId
    beq @done
    cmp #$15
    beq @done
    cmp #$2A
    beq @done
    ldx #$0024
    cmp #$15
    bcc @findFreeArmorSlot
    ldx #$0030
    cmp #$2A
    bcc @findFreeArmorSlot
    ldx #$003C
    cmp #$3F
    bcc @findFreeArmorSlot
    sec
    sbc #$40
    sta a:newItemId
    ldx #$0048
    cmp #$0C
    bcc @findItemSlot
    sec
    sbc #$40
    sta a:newItemId
    ldx #$0054
    cmp #$48
    bcc @divideByNine
@done:
    bra @success
@findFreeArmorSlot:
    lda f:inventoryHead-$24,x
    cmp #$FF
    beq @storeNew
    inx
    iny
    cpy #$000B
    bcc @findFreeArmorSlot
    lda #$01
    bra @setResult
@storeNew:
    lda a:newItemId
    bra @storeWithOwner
@findItemSlot:
    stz a:newItemOwner
    lda f:inventoryHead-$24,x
    cmp #$FF
    beq @newItemSlot
    and #$1F
    cmp a:newItemId
    beq @addToStack
    inx
    iny
    cpy #$000C
    bcc @findItemSlot
@itemsFull:
    lda #$02
    bra @setResult
@newItemSlot:
    lda a:newItemId
    ora #$20
    bra @storeWithOwner
@addToStack:
    lda f:inventoryHead-$24,x
    clc
    adc #$20
    cmp #$9F
    bcs @itemsFull
    bra @storeWithOwner
@divideByNine:
    sec
    sbc #$09
    bmi @storeGrade
    inx
    bra @divideByNine
@storeGrade:
    clc
    adc #$09
    sta a:newItemId
    lda f:inventoryHead-$24,x
    cmp #$FF
    beq @storeNew
    and #$C0
    ora a:newItemId
@storeWithOwner:
    pha
    lda a:newItemOwner
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    ora @entryByte,s
    sta @entryByte,s
    pla
    sta f:inventoryHead-$24,x
@success:
    lda #$00
@setResult:
    sta f:eventFlags+15
    rts

; Field ring menu. Far (through Stub_RingMenu_Run), runs until it is closed.
; In: A = ringPaletteArg (0 selects the second icon palette set), X = actor whose
; rings are shown first, Y = actor whose controller opened the menu.
; Out: menuResultKind / Id / Characters / Target for Menu_ApplyResult. If
; RingMenu_SetupCharacters fails (non-zero) returns at once; else falls into RingMenu_Close.
; Saves S in ringSavedStack: a full-screen menu chosen from the settings ring returns
; through RingMenu_SelectSetting, which reloads S and leaves by RingMenu_ReturnFar.
RingMenu_Run:
    php
    phb
    phd
    rep #$20
    .a16
    sta a:ringPaletteArg
    tsc
    sta a:ringSavedStack
    lda a:ringPaletteArg
    sep #$20
    .a8
    stz a:shopMode
    jsr RingMenu_BeginSession
    jsr RingMenu_SetupCharacters
    bne RingMenu_Return
    jsl Debug_ShowLeaderPosition
    jsr RingMenu_OpenScreen
    jsr RingMenu_MainLoop
    jsl RingMenu_AnimateSwap

; Closing of a menu session: with shopMode 0 calls Setup_FlagNumberObjectsFar; unless a
; full-screen menu was opened (MENU_RESULT_SCREEN) resets the dialogue engine. Then leaves
; through RingMenu_ReturnFar.
RingMenu_Close:
    sep #$20
    .a8
    lda a:shopMode
    bne @checkScreen
    jsl Setup_FlagNumberObjectsFar
@checkScreen:
    lda a:menuResultKind
    cmp #MENU_RESULT_SCREEN
    beq RingMenu_Return
    jsl Jump_Dialogue_ResetState

; Leaves the session: jumps to RingMenu_ReturnFar.
RingMenu_Return:
    jmp RingMenu_ReturnFar

; Main loop of the field ring menu: one frame (RingMenu_NextFrame, RingMenu_Animate), and
; while the ring is idle the switch-ring, rotate and character handlers, until ringRunning
; is 0 or a full-screen result appears. Then closes the text window and restores the palette
; (skipped for a full-screen result with menuResultId bit 7; one with bit 7 clear is reset
; by RingMenu_ResetResult); always clears controllerNewButtons.
RingMenu_MainLoop:
    jsr RingMenu_NextFrame
    jsr RingMenu_Animate
    sep #$30
    .a8
    .i8
    lda a:ringAnimState
    bne @checkResult
    jsr RingMenu_HandleSwitchInput
    jsr RingMenu_HandleRotateInput
    jsr RingMenu_HandleCharacterInput
@checkResult:
    sep #$20
    lda a:menuResultKind
    cmp #MENU_RESULT_SCREEN
    beq @screenOpened
    lda a:ringRunning
    beq RingMenu_EndLoop
    bra RingMenu_MainLoop
@screenOpened:
    lda a:menuResultId
    bmi RingMenu_ClearNewButtons
    jsr RingMenu_ResetResult
    stz a:ringRunning

; End of the menu loops: closes the text window, restores the palette, then falls into
; RingMenu_ClearNewButtons.
RingMenu_EndLoop:
    jsl RingMenu_CloseTextWindow
    jsl RingMenu_RestorePalette

; Clears controllerNewButtons (both bytes) so the field does not see the press; RTS.
RingMenu_ClearNewButtons:
    rep #$20
    .a16
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    rts

; Buy shop. Far (through Stub_Shop_OpenBuy). In: X = shopkeeper actor, Y = shop id.
; Sets shopMode 1, Shop_Setup, opens the ring and runs Shop_MainLoop, then falls into
; Shop_Close: ringLastRing (4 bytes) back from savedLastRings, then RingMenu_Close.
Shop_OpenBuy:
    php
    phb
    phd
    jsr RingMenu_BeginSession
    sep #$20
    .a8
    lda #SHOP_MODE_BUY
    sta a:shopMode

; Shop_Setup, then falls into Shop_Open.
Shop_SetupAndOpen:
    jsr Shop_Setup

; Opens the ring screen and runs Shop_MainLoop, then falls into Shop_Close.
Shop_Open:
    jsr RingMenu_OpenScreen
    jsr Shop_MainLoop

; ringLastRing (4 bytes) back from savedLastRings, then jumps to RingMenu_Close.
Shop_Close:
    rep #$30
    .a16
    .i16
    lda a:savedLastRings
    sta a:ringLastRing
    lda a:savedLastRings+2
    sta a:ringLastRing+2
    jmp RingMenu_Close

; Sell shop (through Stub_Shop_OpenSell). As Shop_OpenBuy with shopMode 2; when
; Inventory_HasEntries finds nothing to sell it goes straight to Shop_Close (ringLastRing
; reloaded from savedLastRings, RingMenu_Close).
Shop_OpenSell:
    php
    phb
    phd
    jsr RingMenu_BeginSession
    jsl Inventory_HasEntries
    beq Shop_Close
    sep #$20
    .a8
    lda #SHOP_MODE_SELL
    sta a:shopMode
    bra Shop_SetupAndOpen

; Weapon forge (through Stub_Shop_OpenForge). As Shop_OpenBuy with shopMode 3 and
; ringSubIndex 0, starting on the weapon ring (RING_WEAPONS).
Shop_OpenForge:
    php
    phb
    phd
    jsr RingMenu_BeginSession
    sep #$20
    .a8
    lda #SHOP_MODE_FORGE
    sta a:shopMode
    stz a:ringSubIndex
    jsr Shop_Setup
    sep #$20
    lda #RING_WEAPONS
    sta a:ringIndex
    bra Shop_Open

; Main loop of a shop: one frame, then while idle the switch-ring input (sell only), rotate
; input and button handler, until ringRunning is 0; then jumps to RingMenu_EndLoop.
Shop_MainLoop:
    jsr RingMenu_NextFrame
    jsr RingMenu_Animate
    sep #$30
    .a8
    .i8
    lda a:ringAnimState
    bne @checkRunning
    lda a:shopMode
    cmp #SHOP_MODE_SELL
    bne @rotateInput
    jsr RingMenu_HandleSwitchInput
@rotateInput:
    jsr RingMenu_HandleRotateInput
    jsr RingMenu_HandleButtons
@checkRunning:
    rep #$30
    .a16
    .i16
    lda a:ringRunning
    bne Shop_MainLoop
    jmp RingMenu_EndLoop

; Starts a session: ringPaletteArg = A, clears ringFlags / ringModeFlags / ringResultFlags /
; ringRunning, resets the result, ringArgX = X, ringArgY = Y. Also sets D = 0, DB = 0.
RingMenu_BeginSession:
    jsl RingMenu_ZeroDpAndBank
    sep #$20
    .a8
    sta a:ringPaletteArg
    stz a:ringFlags
    stz a:ringModeFlags
    stz a:ringResultFlags
    jsr RingMenu_ResetResult
    stz a:ringRunning
    stx a:ringArgX
    sty a:ringArgY
    rts

; Opens the ring screen: sprite palette and dimmed background (RingMenu_DimScreen), text
; window, frame tiles, result reset, reads the pad (Y already held -> ringResultFlags bit 3),
; starts the opening animation (state 5, direction -1), clears ringOpenClearedWord, copies
; ringLastRing (4 bytes) to savedLastRings and jumps to RingMenu_Rebuild.
RingMenu_OpenScreen:
    jsl RingMenu_DimScreen
    jsl RingMenu_OpenTextWindow
    jsl RingMenu_UploadFrameTiles
    jsr RingMenu_ResetResult
    jsr RingMenu_ReadPad
    sep #$20
    .a8
    xba
    bit #$40
    beq @startOpening
    lda #$08
    tsb a:ringResultFlags
@startOpening:
    rep #$30
    .a16
    .i16
    lda #RING_STATE_ENTER
    sta a:ringAnimState
    lda #$FFFF
    sta a:ringAnimDir
    stz a:ringOpenClearedWord
    lda a:ringLastRing
    sta a:savedLastRings
    lda a:ringLastRing+2
    sta a:savedLastRings+2
    jmp RingMenu_Rebuild

; Left / Right (ringPad+1 bits 1 / 0) start a rotation step: ringRotateDir = +1 / -1 and a
; 30-frame repeat delay on the first press. With no direction held a pending rotation
; is finished (cursor saved, help line redrawn). Only while the ring is idle.
RingMenu_HandleRotateInput:
    sep #$30
    .a8
    .i8
    lda a:ringAnimDir
    bne @done
    lda a:ringPad+1
    ldx #$FF
    bit #.hibyte(JOY_RIGHT)
    bne @directionPressed
    ldx #$01
    bit #$02
    bne @directionPressed
    lda a:ringStepActive
    bne @done
    lda a:ringRotateDir
    beq @noRotation
    lda #$04
    tsb a:ringFlags
    stz a:ringRotateDir
    jsl RingMenu_SaveCursor
    rts
@directionPressed:
    lda a:ringRotateDir
    beq @startRotation
    cpx a:ringRotateDir
    beq @noRotation
    lda a:ringStepActive
    bne @noRotation
    bra @setDirection
@startRotation:
    lda #$1E
    sta a:ringRepeatDelay
@setDirection:
    txa
    sta a:ringRotateDir
@noRotation:
    lda #$04
    trb a:ringFlags
@done:
    rts

; Up / Down (ringPad+1 bits 3 / 2) switch to the next / previous ring: animation state 2
; with direction +1, or state 4 with direction -1, and drop a pending pick (ringModeFlags
; bit 6). Not during a rotation or in a spell list (ringModeFlags bit 7).
RingMenu_HandleSwitchInput:
    sep #$30
    .a8
    .i8
    lda a:ringRotateDir
    bne @done
    lda a:ringModeFlags
    bit #RING_SPIRIT_SPELLS
    bne @done
    rep #$10
    .i16
    lda a:ringPad+1
    ldx #$0001
    ldy #$0002
    bit #.hibyte(JOY_UP)
    bne @startSwitch
    ldx #$FFFF
    ldy #$0004
    bit #$04
    beq @done
@startSwitch:
    tya
    sta a:ringAnimState
    txa
    sta a:ringAnimDir
    lda #$40
    trb a:ringModeFlags
@done:
    rts

; X (ringPad bit 6), with the ring idle, shows the rings of the next character
; (RingMenu_NextCharacter): reloads that character's ring, flies the ring in again and waits
; for X to be released. Always falls through into RingMenu_HandleButtons.
RingMenu_HandleCharacterInput:
    sep #$30
    .a8
    .i8
    lda a:ringAnimState
    bne RingMenu_HandleButtons
    lda a:ringPad
    bit #JOY_X
    beq RingMenu_HandleButtons
    jsl RingMenu_SaveCursor
    jsr RingMenu_NextCharacter
    beq RingMenu_HandleButtons
    jsr RingMenu_LoadCharacterRing
    jsr RingMenu_LeaveSpellListAndReopen
    sep #$20
    lda #$48
    trb a:ringModeFlags
@waitRelease:
    jsr RingMenu_NextFrame
    jsr RingMenu_Animate
    sep #$20
    lda a:ringPad
    and #JOY_X
    bne @waitRelease

; Y and B. A Y held since the ring opened (ringResultFlags bit 3) counts only after release.
; Y (ringPad bit 14): cancels a pick, leaves the spell list or the equipment rings (back to
; RING_SETTINGS), switches back to the owner's character, or closes the ring (state 6,
; ringRunning 0). B (bit 15), with the ring still: on the magic ring opens the spell list of
; the spirit, otherwise RingMenu_HandleSelect. Ends through RingMenu_ClearSelectPending.
RingMenu_HandleButtons:
    sep #$20
    .a8
    lda a:ringResultFlags
    bit #$08
    beq @checkY
    lda a:ringPad+1
    bit #.hibyte(JOY_Y)
    bne @toCheckB
    lda #$08
    trb a:ringResultFlags
@checkY:
    rep #$30
    .a16
    .i16
    lda a:ringPad
    bit #JOY_Y
    beq @toCheckB
    jsl RingMenu_SaveCursor
    sep #$20
    .a8
    lda #$40
    bit a:ringModeFlags
    beq @checkSubRing
    trb a:ringModeFlags
    jsr RingMenu_ClearHighlight
    rep #$20
    .a16
    stz a:ringPad
    jsr RingMenu_Animate
    bra @waitYRelease
@checkSubRing:
    sep #$20
    .a8
    lda a:ringModeFlags
    bit #RING_EQUIPMENT|RING_SPIRIT_SPELLS
    beq @checkOwner
    jsl RingMenu_SaveCursor
    sep #$20
    lda a:ringModeFlags
    bit #RING_EQUIPMENT
    beq @leaveSubRing
    lda #$C8
    trb a:ringModeFlags
    lda #RING_SETTINGS
    sta a:ringIndex
@leaveSubRing:
    jsr RingMenu_LeaveSpellListAndReopen
    jsr RingMenu_AnimateUntilIdle
    jsr RingMenu_WaitButtonsReleased
@toCheckB:
    bra @checkB
@checkOwner:
    lda a:ringOwnerCharacter
    cmp a:ringCharacter
    beq @closeRing
    sta a:ringCharacter
    jsr RingMenu_LoadCharacterRing
    jsr RingMenu_Reopen
    jsr RingMenu_AnimateUntilIdle
@waitYRelease:
    rep #$20
    .a16
    jsr RingMenu_NextFrame
    and #$4000
    bne @waitYRelease
    bra @checkB
@closeRing:
    rep #$20
    jsl RingMenu_SoundSwitchRing
    lda #RING_STATE_EXIT
    sta a:ringAnimState
    lda #$0001
    sta a:ringAnimDir
    jsr RingMenu_AnimateUntilIdle
    stz a:ringRunning
@checkB:
    sep #$20
    .a8
    lda a:ringRotateDir
    bne RingMenu_HandleButtonsDone
    lda a:ringAnimState
    bne RingMenu_HandleButtonsDone
    rep #$20
    .a16
    lda a:ringPad
    bit #JOY_B
    beq RingMenu_HandleButtonsDone
    jsl RingMenu_SaveCursor
    sep #$20
    .a8
    lda a:ringIndex
    dec a
    bne RingMenu_HandleSelect
    lda #$80
    bit a:ringModeFlags
    bne RingMenu_HandleSelect
    tsb a:ringModeFlags
    bra RingMenu_ReopenAndWait

; After a pick on the equipment rings: when Inventory_HasEntries finds nothing left, back to
; RING_SETTINGS (ringModeFlags bits 1, 3, 6, 7 cleared); then RingMenu_ReopenAndWait.
RingMenu_LeaveEquipmentRings:
    jsl Inventory_HasEntries
    bne RingMenu_ReopenAndWait
    sep #$20
    .a8
    lda #RING_SETTINGS
    sta a:ringIndex
    lda #$CA
    trb a:ringModeFlags

; Reopens the ring, sets ringFlags bit 2, waits for B and Y to be released.
RingMenu_ReopenAndWait:
    jsr RingMenu_Reopen
    sep #$20
    .a8
    lda #$04
    tsb a:ringFlags
    jsr RingMenu_WaitButtonsReleased

; Exit of RingMenu_HandleButtons through RingMenu_ClearSelectPending.
RingMenu_HandleButtonsDone:
    bra RingMenu_ClearSelectPending

; Runs frames (with the ring animation) until B and Y are released.
RingMenu_WaitButtonsReleased:
    jsr RingMenu_NextFrame
    jsr RingMenu_Animate
    rep #$20
    .a16
    lda a:ringPad
    and #JOY_Y|JOY_B
    bne RingMenu_WaitButtonsReleased
    rts

; B on an entry: RingMenu_ConfirmSelection. If that ended the menu (ringRunning 0) hides the
; sprites and returns; else waits for release when needed and clears the pending selection.
RingMenu_HandleSelect:
    jsr RingMenu_ConfirmSelection
    sep #$30
    .a8
    .i8
    lda a:ringRunning
    bne @checkPending
    jsl RingMenu_HideSprites
    rts
@checkPending:
    lda #$40
    bit a:ringResultFlags
    bne RingMenu_ClearSelectPending
    lda #$10
    bit a:ringResultFlags
    bne @checkScreen
    lda a:ringModeFlags
    bit #RING_ENTRY_PICKED
    bne @checkScreen
    bit #RING_SELECTION_DONE
    beq RingMenu_LeaveEquipmentRings
    jsr RingMenu_WaitButtonsReleased
    bra RingMenu_ClearSelectPending
@checkScreen:
    sep #$20
    lda a:menuResultKind
    cmp #MENU_RESULT_SCREEN
    beq RingMenu_ClearSelectPending
    jsr RingMenu_WaitButtonsReleased

; Clears ringModeFlags bit 1 (selection finished); returns with A and index 16-bit.
RingMenu_ClearSelectPending:
    sep #$20
    .a8
    lda #$02
    trb a:ringModeFlags
    rep #$30
    .a16
    .i16
    rts

; JSL form of RingMenu_Reopen + RingMenu_AnimateUntilIdle (after a target selection).
RingMenu_ReopenFar:
    jsr RingMenu_Reopen
    jsr RingMenu_AnimateUntilIdle
    rtl

; Runs frames (RingMenu_WaitFrame, RingMenu_Animate) until ringAnimState is 0.
RingMenu_AnimateUntilIdle:
    jsr RingMenu_WaitFrame
    jsr RingMenu_Animate
    rep #$30
    .a16
    .i16
    lda a:ringAnimState
    bne RingMenu_AnimateUntilIdle
    rts

; Clears ringModeFlags bit 7 (spell list) and falls into RingMenu_Reopen.
RingMenu_LeaveSpellListAndReopen:
    sep #$20
    .a8
    lda #$80
    trb a:ringModeFlags

; Starts the opening animation of the current ring (state 1, direction 1) and lays it out.
RingMenu_Reopen:
    rep #$20
    .a16
    lda #RING_STATE_GROW
    sta a:ringAnimState
    sta a:ringAnimDir
    jmp RingMenu_Rebuild

; ringIndex = ringLastRing of ringCharacter.
RingMenu_LoadCharacterRing:
    sep #$30
    .a8
    .i8
    ldx a:ringCharacter
    lda a:ringLastRing,x
    sta a:ringIndex
    rep #$30
    .a16
    .i16
    rts

; Runs frames until Y (ringPad bit 14) is released. No static caller.
RingMenu_WaitYReleased:
    rep #$20
    .a16
    jsr RingMenu_NextFrame
    and #$4000
    bne RingMenu_WaitYReleased
    rts

; ringRunning = 1, menuResultKind .. menuResultTarget = $80 (nothing chosen).
RingMenu_ResetResult:
    rep #$20
    .a16
    lda #$0001
    sta a:ringRunning
    lda #MENU_RESULT_NONE * $101
    sta a:menuResultKind
    sta a:menuResultCharacters
    rts

; JSL form of RingMenu_WaitFrame.
RingMenu_WaitFrameFar:
    jsr RingMenu_WaitFrame
    rtl

; Waits for the start of the next vertical blank (HVBJOY bit 7), requests the OAM upload
; (nmiRequest bit 3) and refreshes the help line (RingMenu_UpdateHelpText). Returns A 16-bit.
RingMenu_WaitFrame:
    sep #$20
    .a8
@waitVblankEnd:
    lda a:HVBJOY
    bmi @waitVblankEnd
@waitVblankStart:
    lda a:HVBJOY
    bpl @waitVblankStart
    lda #$08
    tsb z:nmiRequest
    jsl RingMenu_UpdateHelpText
    rep #$20
    .a16
    rts

; JSL form of RingMenu_NextFrame.
RingMenu_NextFrameFar:
    jsr RingMenu_NextFrame
    rtl

; One frame: RingMenu_WaitFrame, then falls into RingMenu_ReadPad.
RingMenu_NextFrame:
    jsr RingMenu_WaitFrame

; Reads the pads (Joy_PollFar) and copies joypadHeld of ringController to ringPad.
; Out: A = ringPad, X = ringController * 2, A and index 16-bit.
RingMenu_ReadPad:
    rep #$30
    .a16
    .i16
    jsl Joy_PollFar
    lda a:ringController
    and #$00FF
    asl a
    tax
    lda f:joypadHeld,x
    sta a:ringPad
    rts

; Uploads the icons of the ring (RingMenu_UploadIconsFar) and builds their palettes
; (RingMenu_BuildPalettes), each after a vertical blank.
RingMenu_UploadIconsAndPalettes:
    jsr RingMenu_WaitFrame
    jsl RingMenu_UploadIconsFar
    jsr RingMenu_WaitFrame
    jsl RingMenu_BuildPalettes
    rts

; Next character for the X button: from ringLastCharacter onward, the first slot other
; than ringCharacter whose actor byte 0 is 1 (present), that is not dead (status bit 15)
; and that no controller drives (RingMenu_GetDrivenMask). Out: A = 1 and ringCharacter
; set when one was found, else A = 0 (16-bit, zero flag).
RingMenu_NextCharacter:
@characterBit = $01                     ; stack: 1, 2 or 4 for character Y
    sep #$30
    .a8
    .i8
    stz a:slotsTried
    ldy a:ringLastCharacter
    dey
@nextSlot:
    sep #$30
    iny
    cpy #$03
    bcc @checkCount
    ldy #$00
@checkCount:
    ldx #$00
    lda a:slotsTried
    inc a:slotsTried
    cmp #$03
    beq @done
    cpy a:ringCharacter
    beq @nextSlot
    rep #$30
    .a16
    .i16
    tya
    xba
    asl a
    clc
    adc #.loword(actors)
    tax
    lda f:$7E0000+Actor::slotState,x
    and #$00FF
    cmp #$0001
    bne @nextSlot
    lda f:$7E0000+Actor::status,x
    and #STATUS_DEAD
    bne @nextSlot
    sep #$30
    .a8
    .i8
    lda #$01
    cpy #$00
    beq @checkDriven
    asl a
    cpy #$01
    beq @checkDriven
    asl a
@checkDriven:
    pha
    jsr RingMenu_GetDrivenMask
    and @characterBit,s
    tax
    pla
    txa
    ora #$00
    bne @nextSlot
    ldx #$01
    tya
    sta a:ringCharacter
@done:
    rep #$30
    .a16
    .i16
    txa
    and #$00FF
    rts

; Session set-up from ringArgX / ringArgY (actor offsets, high byte 0/2/4):
; RingMenu_SetPaletteBank; ringCharacter = character of X, ringOwnerCharacter = character of
; Y; RingMenu_PickShownCharacter; RingMenu_FindController with Y's character bit; ringIndex
; from ringLastRing; falls into RingMenu_SetCharacterRecord. Out: zero flag clear when
; ringCharacter is dead.
RingMenu_SetupCharacters:
    rep #$30
    .a16
    .i16
    lda a:ringArgX
    xba
    tax
    lda a:ringArgY
    xba
    tay
    jsr RingMenu_SetPaletteBank
    sep #$30
    .a8
    .i8
    lda #$00
    cpx #$00
    beq @storeCharacter
    inc a
    cpx #$02
    beq @storeCharacter
    inc a
@storeCharacter:
    sta a:ringCharacter
    phx
    ldx #$00
    lda #$01
    cpy #$00
    beq @storeOwner
    inx
    asl a
    cpy #$02
    beq @storeOwner
    inx
    asl a
@storeOwner:
    stx a:ringOwnerCharacter
    plx
    pha
    jsr RingMenu_PickShownCharacter
    pla
    jsr RingMenu_FindController
    rep #$30
    .a16
    .i16
    lda a:ringCharacter
    and #$00FF
    clc
    adc #.loword(ringLastRing)
    tax
    sep #$20
    .a8
    lda z:$00,x
    sta a:ringIndex

; ringCharRecord = actor + $180 of ringCharacter. Out: A = status & $8000 (dead), 16-bit.
RingMenu_SetCharacterRecord:
    rep #$30
    .a16
    .i16
    lda a:ringCharacter
    and #$00FF
    xba
    asl a
    clc
    adc #.loword(actors+Actor::typeId)
    sta a:ringCharRecord
    tax
    lda f:$7E0000+Actor::status-Actor::typeId,x
    and #STATUS_DEAD
    rts

; Sets ringFlags bit 0 when ringPaletteArg is 0, clears it otherwise. Preserves X.
RingMenu_SetPaletteBank:
    sep #$30
    .a8
    .i8
    phx
    lda a:ringFlags
    ldx a:ringPaletteArg
    cpx #$00
    bne @clearBit
    ora #$01
    bra @storeFlags
@clearBit:
    and #$FE
@storeFlags:
    sta a:ringFlags
    plx
    rts

; Finds the controller that drives a character. In: A = character bit (1, 2, 4).
; Compares it with controllerCharMask 0 and 1 (no match: controller 2, the third byte is not
; read); sets ringFlags bits 5-7
; to the controller bit and ringController = 0-2.
RingMenu_FindController:
@characterBit = $01                     ; stack: A at entry: 1, 2 or 4
@controllerBit = $01                    ; stack: controller bit << 5: ringFlags bits 5-7
    sep #$30
    .a8
    .i8
    pha
    ldx #$01
    lda z:controllerCharMask
    and #$07
    cmp @characterBit,s
    beq @setController
    ldx #$02
    lda z:controllerCharMask+1
    and #$07
    cmp @characterBit,s
    beq @setController
    ldx #$04
@setController:
    pla
    txa
    asl a
    asl a
    asl a
    asl a
    asl a
    pha
    lda a:ringFlags
    and #$1F
    ora @controllerBit,s
    sta a:ringFlags
    pla
    txa
    lsr a
    sta a:ringController
    rts

; Shop set-up: ringIndex 0, RingMenu_SetPaletteBank; the character of the first
; controllerCharMask entry with bit 7 set (else the third entry) becomes ringCharacter /
; ringOwnerCharacter, ringController from it (RingMenu_FindController); shopListPtr = the
; word at D8:(word at Shop_Data + 2 * shop id (ringArgY)).
Shop_Setup:
    sep #$30
    .a8
    .i8
    stz a:ringIndex
    jsr RingMenu_SetPaletteBank
    lda z:controllerCharMask
    bmi @haveCharacter
    lda z:controllerCharMask+1
    bmi @haveCharacter
    lda z:controllerCharMask+2
@haveCharacter:
    and #$07
    lsr a
    sta a:ringCharacter
    sta a:ringOwnerCharacter
    asl a
    bne @findController
    inc a
@findController:
    jsr RingMenu_FindController
    rep #$30
    .a16
    .i16
    lda a:ringArgY
    and #$00FF
    asl a
    clc
    adc f:Shop_Data
    tax
    lda f:^Shop_Data << 16,x
    sta a:shopListPtr
    rts
