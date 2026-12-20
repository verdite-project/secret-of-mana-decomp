; module_c/module_c_c06400.s
; C0:6400-C0:73DB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export RingMenu_InitEntry, RingMenu_RunEntry, Icons_UploadListEntry, RingMenu_EntrySpritesAddr
.export Shop_OpenBuyEntry, Shop_OpenSellEntry, Shop_OpenForgeEntry, RingMenu_DimPaletteEntry
.export RingMenu_RestorePaletteEntry, Inventory_AddItemEntry, Inventory_AddEquippedItemEntry
.export Inventory_GetWeaponIdEntry, RingMenu_ReturnFar, Inventory_GetWeaponId
.export RingMenu_ZeroDpAndBank, RingMenu_ReopenFar, RingMenu_AnimateUntilIdle
.export RingMenu_LeaveSpellListAndReopen, RingMenu_ResetResult, RingMenu_WaitFrameFar
.export RingMenu_WaitFrame, RingMenu_NextFrameFar, RingMenu_NextFrame, RingMenu_GetSelectedIndex
.export RingMenu_Animate, RingMenu_SetOwnerMarker, RingMenu_GetSpriteAttrFar
.export RingMenu_GetPaletteIndexFar, RingMenu_Refuse, RingMenu_CancelSelection
.export RingMenu_CheckSpellCost

; Public jump table of the module, one JMP per entry (JSL from other banks, or JMP from the
; ui_1 stubs). This entry: RingMenu_Init (from Stub_RingMenu_Init).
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
; pointer (uiTemp2).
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
    stx a:ringTemp+1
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
    stz a:ringTemp+1

; Common tail of the two add-item entries: ringTemp = A, D = DB = 0, Inventory_StoreItem,
; RingMenu_ReturnFar.
Inventory_AddItemForOwner:
    sta a:ringTemp
    jsl RingMenu_ZeroDpAndBank
    jsr Inventory_StoreItem
    bra RingMenu_ReturnFar

; Stores item ringTemp (owner character + 1 in ringTemp+1) in its inventory list:
; armour 1-20 / 22-41 / 43-62 into the first $FF slot of inventoryHead / Body / Accessory
; (11 slots looked at) with the owner in bits 6-7; armour 0, 21, 42 (the "none" pieces)
; are ignored; items $40-$4B add one to the count (bits 5-7, at most 4) of their slot in
; inventoryItems or take a new slot; weapons $80-$C7 set weaponGrades[id / 9] to the grade
; (id mod 9), keeping its owner bits. Out: event flag $0F as Inventory_AddItem.
Inventory_StoreItem:
    rep #$10
    .i16
    sep #$20
    .a8
    ldy #$0000
    lda a:ringTemp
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
    sta a:ringTemp
    ldx #$0048
    cmp #$0C
    bcc @findItemSlot
    sec
    sbc #$40
    sta a:ringTemp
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
    lda a:ringTemp
    bra @storeWithOwner
@findItemSlot:
    stz a:ringTemp+1
    lda f:inventoryHead-$24,x
    cmp #$FF
    beq @newItemSlot
    and #$1F
    cmp a:ringTemp
    beq @addToStack
    inx
    iny
    cpy #$000C
    bcc @findItemSlot
@itemsFull:
    lda #$02
    bra @setResult
@newItemSlot:
    lda a:ringTemp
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
    sta a:ringTemp
    lda f:inventoryHead-$24,x
    cmp #$FF
    beq @storeNew
    and #$C0
    ora a:ringTemp
@storeWithOwner:
    pha
    lda a:ringTemp+1
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    ora $01,s
    sta $01,s
    pla
    sta f:inventoryHead-$24,x
@success:
    lda #$00
@setResult:
    sta f:eventFlags+15
    rts

; Field ring menu. Far (through Stub_RingMenu_Run), runs until it is closed.
; In: A = ringTemp argument (0 selects the second icon palette set), X = actor whose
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
    sta a:ringTemp
    tsc
    sta a:ringSavedStack
    lda a:ringTemp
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
    cmp #$02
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

; Starts a session: ringTemp = A, clears ringFlags / ringModeFlags / ringResultFlags /
; ringRunning, resets the result, ringArgX = X, ringArgY = Y. Also sets D = 0, DB = 0.
RingMenu_BeginSession:
    jsl RingMenu_ZeroDpAndBank
    sep #$20
    .a8
    sta a:ringTemp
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
; starts the opening animation (state 5, direction -1), clears ram_7E1830, copies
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
    stz a:ram_7E1830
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
    bit #$01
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
    bit #$80
    bne @done
    rep #$10
    .i16
    lda a:ringPad+1
    ldx #$0001
    ldy #$0002
    bit #$08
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
    bit #$40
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
    and #$40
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
    bit #$40
    bne @toCheckB
    lda #$08
    trb a:ringResultFlags
@checkY:
    rep #$30
    .a16
    .i16
    lda a:ringPad
    bit #$4000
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
    bit #$88
    beq @checkOwner
    jsl RingMenu_SaveCursor
    sep #$20
    lda a:ringModeFlags
    bit #$08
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
    bit #$8000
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
    and #$C000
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
    bit #$40
    bne @checkScreen
    bit #$02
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
    sep #$30
    .a8
    .i8
    stz a:ringTemp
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
    lda a:ringTemp
    inc a:ringTemp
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
    adc #$E000
    tax
    lda f:$7E0000,x
    and #$00FF
    cmp #$0001
    bne @nextSlot
    lda f:$7E0000+Actor::status,x
    and #$8000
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
    and $01,s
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
    adc #$1870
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
    and #$8000
    rts

; Sets ringFlags bit 0 when ringTemp is 0, clears it otherwise. Preserves X.
RingMenu_SetPaletteBank:
    sep #$30
    .a8
    .i8
    phx
    lda a:ringFlags
    ldx a:ringTemp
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
; Compares it with controllerCharMask 0-2 (default controller 2); sets ringFlags bits 5-7
; to the controller bit and ringController = 0-2.
RingMenu_FindController:
    sep #$30
    .a8
    .i8
    pha
    ldx #$01
    lda z:controllerCharMask
    and #$07
    cmp $01,s
    beq @setController
    ldx #$02
    lda z:controllerCharMask+1
    and #$07
    cmp $01,s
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
    ora $01,s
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
    lda f:$D80000,x
    sta a:shopListPtr
    rts

; When the shown character (X) is not the owner (Y), shows ringLastCharacter or the next
; one if free (RingMenu_TestFreeCharacter), else the mask at RingMenu_CharacterMasks +
; ringLastCharacter + 2 unchecked. In: X, Y = characters 0-2. Out: ringCharacter.
RingMenu_PickShownCharacter:
    sep #$30
    .a8
    .i8
    txa
    sta a:ringTemp
    tya
    cmp a:ringTemp
    bne @showOther
    rts
@showOther:
    lda a:ringLastCharacter
    tax
    jsr RingMenu_TestFreeCharacter
    bne @storeCharacter
    inx
    jsr RingMenu_TestFreeCharacter
    bne @storeCharacter
    lda f:RingMenu_CharacterMasks+1,x
@storeCharacter:
    lsr a
    sta a:ringCharacter
    rts

; Out: A = controllerCharMask 0 | 1 | 2 (characters some controller drives). A 8-bit.
RingMenu_GetDrivenMask:
    lda z:controllerCharMask
    ora z:controllerCharMask+1
    ora z:controllerCharMask+2
    rts

; Tests character RingMenu_CharacterMasks[X]: Out: A = its bit (non-zero) when no controller
; drives it, its actor byte 0 is 1 and it is not dead (status bit 15, read back through
; ringTemp+1); else A = 0.
RingMenu_TestFreeCharacter:
    jsr RingMenu_GetDrivenMask
    .a8
    eor #$FF
    and f:RingMenu_CharacterMasks,x
    beq @notFree
    pha
    phx
    rep #$30
    .a16
    .i16
    and #$0006
    xba
    clc
    adc #$E000
    tax
    lda f:$7E0000,x
    tay
    lda f:$7E0000+Actor::status,x
    and #$8000
    sta a:ringTemp
    sep #$30
    .a8
    .i8
    plx
    pla
    cpy #$01
    bne @notFree
    ldy a:ringTemp+1
    cpy #$00
    bne @notFree
    ora #$00
    rts
@notFree:
    lda #$00
    rts

; Character bits 1, 2, 4, then 1, 2, 4 again (index 0-5, wraps the character order).
RingMenu_CharacterMasks:
    .byte $01, $02, $04, $01, $02, $04

; Remembers the menu position: ringLastRing[ringCharacter] = ringIndex and, for rings 0-2,
; ringCursors[ring] = ringSelectedIndex (the magic ring per character; in a spell list
; the spell index goes into spellCursors[spirit]); both skipped on the equipment rings
; (ringModeFlags bit 3). ringLastCharacter = ringCharacter unless it is the owner. Far
; (RTL), called with JSL from this bank.
RingMenu_SaveCursor:
    rep #$30
    .a16
    .i16
    lda a:ringCharacter
    and #$00FF
    clc
    adc #$1870
    tax
    sep #$20
    .a8
    lda #$08
    bit a:ringModeFlags
    beq @saveRing
    jmp @checkOwner
@saveRing:
    lda a:ringIndex
    sta z:$00,x
    jsl RingMenu_GetSelectedIndex
    lda a:ringIndex
    cmp #$03
    bcs @checkOwner
    ldx #$1873
    ora #$00
    beq @storeRingCursor
    ldx #$1876
    dec a
    bne @storeRingCursor
    lda a:ringCharacter
    cmp #$01
    bne @character2
    ldx #$1874
    lda a:ringModeFlags
    bpl @storeRingCursor
    rep #$20
    .a16
    jsl Magic_FindSpiritOfSlot1
    sep #$20
    .a8
    lda a:ringSelectedIndex
    and #$03
    asl a
    asl a
    asl a
    asl a
    pha
    lda a:spellCursors,x
    and #$03
    bra @storeSpellCursor
@character2:
    ldx #$1875
    lda a:ringModeFlags
    bpl @storeRingCursor
    rep #$20
    .a16
    jsl Magic_FindSpiritOfSlot2
    sep #$20
    .a8
    lda a:ringSelectedIndex
    and #$03
    pha
    lda a:spellCursors,x
    and #$30
@storeSpellCursor:
    ora $01,s
    sta a:spellCursors,x
    pla
    bra @checkOwner
@storeRingCursor:
    lda a:ringSelectedIndex
    sta z:$00,x
@checkOwner:
    sep #$20
    lda a:ringCharacter
    cmp a:ringOwnerCharacter
    beq @done
    sta a:ringLastCharacter
@done:
    rep #$20
    .a16
    rtl

; Out: A = ringSelectedIndex = (ringCursor + ringFirstEntry) mod ringEntryCount. Far (RTL).
RingMenu_GetSelectedIndex:
    sep #$20
    .a8
    lda a:ringCursor
    clc
    adc a:ringFirstEntry
    cmp a:ringEntryCount
    bcc @store
    sec
    sbc a:ringEntryCount
@store:
    sta a:ringSelectedIndex
    rtl

; One frame of the ring animation: runs the handler of ringAnimState from
; RingMenu_AnimationStates with A = ringRadius. Sets ringEntriesHidden / ringStepActive to 1
; first (the drawing clears them).
RingMenu_Animate:
    sep #$30
    .a8
    .i8
    lda #$01
    sta a:ringEntriesHidden
    sta a:ringStepActive
    lda a:ringAnimState
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda a:ringRadius
    jmp (.loword(RingMenu_AnimationStates),x)

; Handlers of ringAnimState: 0 idle, 1 open, 2 fly out, 3 fly in, 4 shrink, 5 fly in, 6 fly out.
RingMenu_AnimationStates:
    .addr .loword(RingMenu_StateIdle)
    .addr .loword(RingMenu_StateOpen)
    .addr .loword(RingMenu_StateFlyOut)
    .addr .loword(RingMenu_StateFlyIn)
    .addr .loword(RingMenu_StateShrink)
    .addr .loword(RingMenu_StateFlyIn)
    .addr .loword(RingMenu_StateFlyOut)

; State 4: radius - 10 per frame down to $10, then RingMenu_EndAnimationState.
RingMenu_StateShrink:
    .a16
    cmp #$0010
    bcc RingMenu_StateDone
    clc
    adc #$FFF6
    bra RingMenu_SetRadiusAndDraw

; State 1: radius + 10 per frame up to $24, then the ring settles (idle).
RingMenu_StateOpen:
    .a16
    cmp #$0024
    bcs RingMenu_SettleRing
    clc
    adc #$000A
    bra RingMenu_SetRadiusAndDraw

; States 2 and 6: radius + 10 per frame up to $FE, then RingMenu_EndAnimationState.
RingMenu_StateFlyOut:
    .a16
    cmp #$00FE
    bcs RingMenu_StateDone
    clc
    adc #$000A
    bra RingMenu_SetRadiusAndDraw

; States 3 and 5: radius - 10 per frame down to $24, then the ring settles (idle).
RingMenu_StateFlyIn:
    .a16
    cmp #$0024
    bcc RingMenu_SettleRing
    clc
    adc #$FFF6

; ringRadius = A, then draws the ring (RingMenu_StateIdle).
RingMenu_SetRadiusAndDraw:
    sta a:ringRadius
    bra RingMenu_StateIdle

; Animation finished: jumps to RingMenu_EndAnimationState.
RingMenu_StateDone:
    jmp RingMenu_EndAnimationState

; Ring settled: state 0, direction 0, radius $24, Left/Right dropped from ringPad, help line
; redraw requested (ringFlags bit 2), no rotation; falls into RingMenu_StateIdle.
RingMenu_SettleRing:
    stz a:ringAnimState
    stz a:ringAnimDir
    .a16
    lda #$0024
    sta a:ringRadius
    sep #$20
    .a8
    lda a:ringPad+1
    and #$FC
    sta a:ringPad+1
    lda #$04
    tsb a:ringFlags
    stz a:ringRotateDir

; State 0 (and the drawing of every state): copies centre and radius to the polar inputs,
; ringTurnSpeed $12, ringOamPtr = oamBuffer + $48; places the cursor sprites (oamBuffer +
; $38) above the ring centre (below it in the buy shop; hidden while animating), shortens
; the last rotation step so the turn stops on an entry, draws the entries and jumps to
; RingMenu_EndAnimationState; while ringRepeatDelay runs it goes to
; RingMenu_DrawWithRepeatDelay instead.
RingMenu_StateIdle:
    rep #$30
    .a16
    .i16
    lda a:ringCentreY
    sta a:polarY
    lda a:ringRadius
    sta a:polarRadius
    lda #$0012
    sta a:ringTurnSpeed
    lda #$0848
    sta a:ringOamPtr
    sep #$20
    .a8
    ldx #$0838
    lda a:ringAnimState
    bne @cursorHidden
    lda a:shopMode
    dec a
    bne @cursorAbove
    lda a:ringCentreY
    clc
    adc a:polarRadius
    bra @setCursorY
@cursorAbove:
    lda a:ringCentreY
    sec
    sbc a:polarRadius
@setCursorY:
    sec
    sbc #$08
    sta z:$01,x
    sta z:$05,x
    clc
    adc #$10
    bra @setLowerY
@cursorHidden:
    lda #$E8
    sta z:$01,x
    sta z:$05,x
@setLowerY:
    sta z:$09,x
    sta z:$0D,x
    sep #$30
    .i8
    lda a:ringAnimState
    bne @drawAll
    lda a:ringRotateDir
    beq @drawAll
    lda a:ringPad+1
    and #$03
    bne @drawAll
    jsr RingMenu_GetNeighbourIndex
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$18C0
    tax
    sep #$20
    .a8
    lda a:ringRotateDir
    bmi @turnForward
    rep #$20
    .a16
    lda z:RingEntrySprite::angle,x
    sec
    sbc #$0012
    and #$FC00
    beq @drawAll
    lda z:RingEntrySprite::angle,x
    bra @setTurnSpeed
@turnForward:
    rep #$20
    lda z:RingEntrySprite::angle,x
    clc
    adc #$0012
    cmp #$0400
    bcc @drawAll
    lda #$0400
    sec
    sbc z:RingEntrySprite::angle,x
@setTurnSpeed:
    sta a:ringTurnSpeed
    sep #$20
    .a8
    lda a:ringRepeatDelay
    bne RingMenu_DrawWithRepeatDelay
@drawAll:
    jsr RingMenu_DrawEntries
    jmp RingMenu_EndAnimationState

; Draws all ringEntryCount entries (RingMenu_DrawEntry on each ringEntrySprites record).
RingMenu_DrawEntries:
    rep #$30
    .a16
    .i16
    ldx #$18C0
    lda a:ringEntryCount
    and #$00FF
@nextEntry:
    pha
    phx
    jsr RingMenu_DrawEntry
    pla
    clc
    adc #$0010
    tax
    pla
    dec a
    bne @nextEntry
    rts

; Out: A = index of the entry next to the cursor in the direction of ringRotateDir (wraps).
RingMenu_GetNeighbourIndex:
    sep #$30
    .a8
    .i8
    ldx a:ringCursor
    dex
    lda a:ringRotateDir
    bmi @checkWrap
    inx
    inx
@checkWrap:
    txa
    cpx a:ringEntryCount
    bcc @done
    php
    lda #$00
    plp
    bpl @done
    lda a:ringEntryCount
    dec a
@done:
    rts

; Draws the ring and holds the next rotation step for ringRepeatDelay frames while
; Left/Right stays held.
RingMenu_DrawWithRepeatDelay:
    rep #$20
    .a16
    jsr RingMenu_DrawEntries
@holdDelay:
    sep #$20
    .a8
    lda a:ringRepeatDelay
    beq @done
    dec a:ringRepeatDelay
    jsr RingMenu_NextFrame
    sep #$20
    lda a:ringPad+1
    bit #$03
    bne @holdDelay
    stz a:ringRepeatDelay
@done:
    rts

; Moves and draws one entry. In: X = its RingEntrySprite. Turns its angle by ringTurnSpeed
; (by ringRotateDir, or by the animation direction); when the turn reaches an entry
; position updates ringCursor and plays the rotate sound. Converts angle and radius to a
; screen position (RingMenu_PolarToScreen; the buy ring is drawn turned by $200), hides
; it when off screen; an entry with state bit 7 blinks (entryBlinkTimer: hidden on counts
; 5-8, tile + timer). Writes its OAM entry at ringOamPtr and, outside the buy shop, its owner
; marker 5 pixels down-right (hidden with the entry or at X >= $FB).
RingMenu_DrawEntry:
    sep #$20
    .a8
    lda a:ringAnimState
    beq @checkRotate
    cmp #$03
    bcs @turnForward
    bra @turnBackward
@checkRotate:
    lda a:ringRotateDir
    beq @place
    bmi @turnForward
@turnBackward:
    rep #$20
    .a16
    lda z:RingEntrySprite::angle,x
    tay
    sec
    sbc a:ringTurnSpeed
    bra @storeAngle
@turnForward:
    rep #$20
    lda z:RingEntrySprite::angle,x
    tay
    clc
    adc a:ringTurnSpeed
@storeAngle:
    pha
    and #$03FF
    sta z:RingEntrySprite::angle,x
    beq @stepFinished
    pla
    and #$FC00
    beq @place
    tya
    cmp #$0000
    beq @place
    bra @moveCursor
@stepFinished:
    pla
    sep #$20
    .a8
    stz a:ringStepActive
@moveCursor:
    sep #$20
    lda a:ringRotateDir
    clc
    adc a:ringCursor
    stz a:ringCursor
    cmp a:ringEntryCount
    bcc @storeCursor
    bpl @checkSound
    lda a:ringEntryCount
    dec a
@storeCursor:
    sta a:ringCursor
@checkSound:
    sep #$20
    lda a:ringAnimState
    bne @place
    rep #$20
    .a16
    jsl RingMenu_SoundRotate
@place:
    rep #$30
    .i16
    phx
    lda a:ringCentreX
    sta a:polarX
    lda z:RingEntrySprite::angle,x
    pha
    lda a:shopMode
    and #$00FF
    dec a
    bne @setAngle
    lda $01,s
    clc
    adc #$0200
    sta $01,s
@setAngle:
    pla
    sta a:polarAngle
    jsl RingMenu_PolarToScreen
    plx
    sta z:RingEntrySprite::screenY,x
    sty z:RingEntrySprite::screenX,x
    jsr RingMenu_IsOffScreen
    bcc @visible
    lda #$00E8
    sta z:RingEntrySprite::screenY,x
    bra @checkBlink
@visible:
    stz a:ringEntriesHidden
@checkBlink:
    ldy a:ringOamPtr
    sep #$20
    .a8
    lda z:RingEntrySprite::state,x
    bpl @writeOam
    inc a:entryBlinkTimer
    lda a:entryBlinkTimer
    cmp #$05
    bcc @writeOam
    cmp #$09
    bcc @hideBlink
    stz a:entryBlinkTimer
@hideBlink:
    lda #$E8
    sta z:RingEntrySprite::screenY,x
@writeOam:
    lda z:RingEntrySprite::screenY,x
    xba
    lda z:RingEntrySprite::screenX,x
    rep #$20
    .a16
    sta a:$0000,y
    iny
    iny
    lda a:entryBlinkTimer
    beq @plainTile
    lda z:RingEntrySprite::state,x
    bpl @plainTile
    lda z:RingEntrySprite::tileAttr,x
    clc
    adc a:entryBlinkTimer
    bra @storeTile
@plainTile:
    lda z:RingEntrySprite::tileAttr,x
@storeTile:
    sta a:$0000,y
    iny
    iny
    sty a:ringOamPtr
    lda z:RingEntrySprite::markerOam,x
    beq @done
    tay
    sep #$20
    .a8
    lda a:shopMode
    dec a
    beq @done
    lda z:RingEntrySprite::screenY,x
    cmp #$E8
    beq @hideMarker
    xba
    lda z:RingEntrySprite::screenX,x
    rep #$20
    .a16
    clc
    adc #$0505
    sta a:$0000,y
    lda z:RingEntrySprite::screenX,x
    cmp #$00FB
    bcc @done
@hideMarker:
    sep #$20
    .a8
    lda #$E8
    sta a:$0001,y
@done:
    rep #$30
    .a16
    rts

; Out: carry set when the entry's screenX >= $100 or screenY >= $E8.
RingMenu_IsOffScreen:
    lda z:RingEntrySprite::screenX,x
    .a16
    cmp #$0100
    bcs @offScreen
    lda z:RingEntrySprite::screenY,x
    cmp #$00E8
    bcs @offScreen
    clc
    rts
@offScreen:
    sec
    rts

; When every entry left the screen (ringEntriesHidden): saves the cursor; state 3 then does
; nothing more; state 6 hides the sprites, sets state 0 and jumps to RingMenu_WaitFrame (no
; palette animation); state 5 goes on only at radius $24; otherwise the state becomes its
; RingMenu_NextAnimationState entry and RingMenu_SwitchRing runs. Then animates the icon
; palettes.
RingMenu_EndAnimationState:
    lda a:ringEntriesHidden
    beq @done
    jsl RingMenu_SaveCursor
    lda a:ringAnimState
    rep #$10
    .i16
    .a16
    cmp #$0003
    beq @done
    tay
    clc
    adc #.loword(RingMenu_NextAnimationState)
    tax
    lda f:RingMenu_NextAnimationState & $FF0000,x
    and #$00FF
    tax
    lda a:ringRadius
    cpy #$0005
    bne @checkExit
    cmp #$0024
    beq @nextState
    bra @done
@checkExit:
    cpy #$0006
    bne @nextState
    jsl RingMenu_HideSprites
    stz a:ringAnimState
    jmp RingMenu_WaitFrame
@nextState:
    stx a:ringAnimState
    jsr RingMenu_SwitchRing
@done:
    jsl RingMenu_AnimatePalettes
    rts

; Next ringAnimState after states 0-6.
RingMenu_NextAnimationState:
    .byte $00, $02, $01, $04, $03, $00, $00

; ringIndex += ringAnimDir: rings 0-3 wrap; the equipment rings (ringModeFlags bit 3) are
; 4-6; the sell shop cycles rings 0, 4, 5, 6; for character 0 a backward step onto ring 1
; (the magic ring) lands on ring 0 instead.
RingMenu_StepRingIndex:
    sep #$30
    .a8
    .i8
    lda #$08
    bit a:ringModeFlags
    beq @checkSellShop
    lda a:ringAnimDir
    ldx #$06
    clc
    adc a:ringIndex
    cmp #$04
    bcc @store
    tax
    cmp #$07
    bcc @store
    ldx #$04
    bra @store
@checkSellShop:
    lda a:shopMode
    cmp #$02
    bne @normalRings
@nextSellRing:
    lda a:ringIndex
    ldx #$06
    clc
    adc a:ringAnimDir
    bmi @storeSellRing
    tax
    cmp #$07
    bcc @storeSellRing
    ldx #$00
@storeSellRing:
    stx a:ringIndex
    cpx #$00
    beq @store
    cpx #$04
    bcc @nextSellRing
    bra @store
@normalRings:
    lda a:ringIndex
    ldx #$03
    clc
    adc a:ringAnimDir
    bmi @checkCharacter0
    tax
    cmp #$04
    bcc @checkCharacter0
    ldx #$00
@checkCharacter0:
    lda a:ringCharacter
    bne @store
    cpx #$01
    bne @store
    lda a:ringAnimDir
    bpl @store
    ldx #$00
@store:
    txa
    sta a:ringIndex
    rep #$20
    .a16
    rts

; Plays the ring-switch sound (RingMenu_SoundSwitchRingBack in state 3, else
; RingMenu_SoundSwitchRing).
RingMenu_PlaySwitchSound:
    sep #$20
    .a8
    lda a:ringAnimState
    cmp #$03
    bne @forward
    jsl RingMenu_SoundSwitchRingBack
    bra @done
@forward:
    jsl RingMenu_SoundSwitchRing
@done:
    rts

; Sound, then RingMenu_Layout of the current ring.
RingMenu_Rebuild:
    jsr RingMenu_PlaySwitchSound
    bra RingMenu_Layout

; Sound, then the next ring in ringAnimDir that is not empty, then RingMenu_Layout.
RingMenu_SwitchRing:
    jsr RingMenu_PlaySwitchSound

; Entry: RingMenu_StepRingIndex, then falls into RingMenu_Layout (which comes back here while
; the ring is empty).
RingMenu_SwitchToNonEmptyRing:
    jsr RingMenu_StepRingIndex

; Lays a ring out: hides the sprites, loads its entries (RingMenu_LoadEntries), centre and
; count (RingMenu_MeasureRing), uploads icons and palettes, radius 0 for state 1 (else $E8)
; and start angle $48 (else -$168), owner marker and cursor sprites, and one
; ringEntrySprites record per entry (tile, palette: three icons per palette row, angle
; from the angle table + ringRotation).
RingMenu_Layout:
    sep #$20
    .a8
    stz a:ringRepeatDelay
    stz a:ringRotateDir
    jsr RingMenu_SetCharacterRecord
    jsl RingMenu_HideSprites
    jsl RingMenu_LoadEntries
    jsr RingMenu_MeasureRing
    beq RingMenu_SwitchToNonEmptyRing
    jsr RingMenu_UploadIconsAndPalettes
    rep #$30
    .a16
    .i16
    ldx #$0000
    ldy #$0048
    lda a:ringAnimState
    cmp #$0001
    beq @setRadius
    ldx #$00E8
    ldy #$FE98
@setRadius:
    stx a:ringRadius
    sty a:ringRotation
    stz a:entryBlinkTimer
    jsl RingMenu_HideMarkerSprites
    ldx #$082C
    lda #$0001
    jsr RingMenu_GetSpriteAttr
    clc
    adc #$010A
    sta z:$02,x
    lda #$0002
    jsr RingMenu_GetSpriteAttr
    clc
    adc #$010C
    sta z:$06,x
    lda #$0003
    jsr RingMenu_GetSpriteAttr
    clc
    adc #$010E
    sta z:$0A,x
    ldx #$0838
    lda a:ringCentreX
    and #$00FF
    ora #$E800
    sec
    sbc #$0008
    sta z:$00,x
    sta z:$08,x
    clc
    adc #$0010
    sta z:$04,x
    sta z:$0C,x
    lda a:ringCharacter
    and #$00FF
    inc a
    jsr RingMenu_GetSpriteAttr
    clc
    adc #$0108
    sta z:$02,x
    ora #$4000
    sta z:$06,x
    ora #$8000
    sta z:$0E,x
    and #$BFFF
    sta z:$0A,x
    ldx #$18C0
    ldy #$0000
    lda a:ringEntryCount
    and #$00FF
@nextEntry:
    pha
    stz z:RingEntrySprite::state,x
    stz z:RingEntrySprite::screenX,x
    lda #$00E8
    sta z:RingEntrySprite::screenY,x
    jsr RingMenu_SetOwnerMarker
    tya
    asl a
    cpy #$0008
    bcc @tileBase
    clc
    adc #$0010
@tileBase:
    clc
    adc #$00E0
    pha
    lda a:ringFlags
    and #$0001
    beq @addPaletteBank
    lda #$0800
@addPaletteBank:
    clc
    adc $01,s
    ora #$3000
    cpy #$0003
    jsr RingMenu_NextPaletteIfCarry
    cpy #$0006
    jsr RingMenu_NextPaletteIfCarry
    cpy #$0009
    jsr RingMenu_NextPaletteIfCarry
    sta z:RingEntrySprite::tileAttr,x
    lda a:rlEntryFlags
    bpl @setAngle
    lda z:RingEntrySprite::state,x
    ora #$8000
    sta z:RingEntrySprite::state,x
@setAngle:
    pla
    tya
    asl a
    clc
    adc a:ringAngleTable
    phx
    tax
    lda f:$D80000,x
    plx
    clc
    adc a:ringRotation
    and #$03FF
    sta z:RingEntrySprite::angle,x
    txa
    clc
    adc #$0010
    tax
    iny
    pla
    dec a
    beq RingMenu_GetSpriteAttrDone
    jmp @nextEntry

; A + $200 (next palette in the OAM attribute word) when carry is set.
RingMenu_NextPaletteIfCarry:
    bcc @done
    clc
    .a16
    adc #$0200
@done:
    rts

; Owner marker of entry Y: copies ringEntryFlags[Y] to rlEntryFlags; when its owner (bits 0-1)
; names a character whose actor slotState is 1, markerOam = that character's marker OAM
; entry (oamBuffer + $2C + 4 * (owner - 1)), else 0. In: X = RingEntrySprite record.
RingMenu_SetOwnerMarker:
    rep #$30
    .a16
    .i16
    stz z:RingEntrySprite::markerOam,x
    phx
    tya
    asl a
    tax
    lda a:ringEntryFlags,x
    sta a:rlEntryFlags
    and #$0003
    plx
    ora #$0000
    beq @done
    dec a
    asl a
    pha
    xba
    phx
    tax
    lda f:actors+Actor::slotState,x
    plx
    and #$00FF
    dec a
    beq @ownerPresent
    lda #$0000
    bra @storeMarker
@ownerPresent:
    lda $01,s
    asl a
    clc
    adc #$082C
@storeMarker:
    sta z:RingEntrySprite::markerOam,x
    pla
@done:
    rts

; JSL form of RingMenu_GetSpriteAttr.
RingMenu_GetSpriteAttrFar:
    jsr RingMenu_GetSpriteAttr
    rtl

; JSL form of RingMenu_GetPaletteIndex.
RingMenu_GetPaletteIndexFar:
    jsr RingMenu_GetPaletteIndex
    rtl

; Out: A = (palette index of A) << 9 | $3000 (OAM attribute word, priority 3).
RingMenu_GetSpriteAttr:
    jsr RingMenu_GetPaletteIndex
    xba
    asl a
    .a16
    ora #$3000

; Shared RTS (end of RingMenu_Layout's entry loop).
RingMenu_GetSpriteAttrDone:
    rts

; Out: A = A + 4, or A unchanged when ringFlags bit 0 is set; 0-7, A 16-bit.
RingMenu_GetPaletteIndex:
    sep #$20
    .a8
    pha
    lda a:ringFlags
    and #$01
    beq @addFour
    lda #$00
    bra @addIndex
@addFour:
    lda #$04
@addIndex:
    clc
    adc $01,s
    sta $01,s
    pla
    rep #$20
    .a16
    and #$0007
    rts

; Measures the ring: centre from ringCharacter's actor (screenX - 8, screenY - $15 / - $12;
; buy shop: the shopkeeper ringArgX, y - $31, and ringCharRecord = its actor + $180; sell /
; forge: y - 8), then RingMenu_CountEntries.
RingMenu_MeasureRing:
    rep #$30
    .a16
    .i16
    ldy #$FFEB
    lda a:ringCharacter
    and #$000F
    xba
    asl a
    tax
    cpx #$0400
    bcc @setCentre
    ldy #$FFEE
@setCentre:
    jsr RingMenu_SetCentre
    lda a:shopMode
    and #$00FF
    beq RingMenu_CountEntries
    dec a
    beq RingMenu_CentreOnShopkeeper
    ldy #$FFF8
    jsr RingMenu_SetCentre
    bra RingMenu_CountEntries

; ringCentreX = screenX - 8 and ringCentreY = screenY + Y of the actor at X (actor offset).
RingMenu_SetCentre:
    lda f:actors+Actor::screenX,x
    sec
    .a16
    sbc #$0008
    sta a:ringCentreX
    phy
    lda f:actors+Actor::screenY,x
    clc
    adc $01,s
    sta a:ringCentreY
    ply
    rts

; Buy shop: ringCharRecord = actor ringArgX + $180, centre on that actor (y - $31), then falls
; into RingMenu_CountEntries.
RingMenu_CentreOnShopkeeper:
    ldx a:ringArgX
    txa
    clc
    .a16
    adc #.loword(actors+Actor::typeId)
    sta a:ringCharRecord
    .i16
    ldy #$FFCF
    jsr RingMenu_SetCentre

; ringEntryCount from the $FFFF end of ringEntryWords, ringAngleTable = RingMenu_Angles[count -
; 1], ringCharOffset = ringCharacter * $200. Out: zero flag set when the ring is empty (first
; word $FFFF, or the first entry is RingMenu_DiscardEntryWord).
RingMenu_CountEntries:
    .i16
    ldx #$0000
@countEntries:
    lda a:ringEntryWords,x
    .a16
    cmp #$FFFF
    beq @storeCount
    inx
    inx
    bra @countEntries
@storeCount:
    txa
    lsr a
    sep #$20
    .a8
    sta a:ringEntryCount
    rep #$20
    .a16
    and #$00FF
    dec a
    asl a
    tax
    lda f:RingMenu_Angles,x
    sta a:ringAngleTable
    lda a:ringCharacter
    and #$00FF
    asl a
    xba
    and #$0600
    sta a:ringCharOffset
    lda a:ringEntryWords
    sec
    sbc #$FFFF
    beq @done
    lda a:ringEntryWords
    sec
    sbc f:RingMenu_DiscardEntryWord
@done:
    rts

; Selection with B: clears ringModeFlags bit 1 and ringResultFlags bits 4-7; shops go to
; Shop_Confirm; a disabled entry (ringEntryFlags $4000) goes to RingMenu_RefuseEquip; on
; rings 3-6 the confirm sound plays and the first press only picks the entry (ringModeFlags
; bit 6, pickedCursor / pickedOwner). Else ringRunning = 0, menuResultKind = ring (rings
; 0-3 only) and jumps through RingMenu_SelectHandlers.
RingMenu_ConfirmSelection:
    sep #$30
    .a8
    .i8
    lda #$02
    trb a:ringModeFlags
    lda #$F0
    trb a:ringResultFlags
    lda a:shopMode
    beq @checkDisabled
    jmp Shop_Confirm
@checkDisabled:
    sep #$30
    lda a:ringCursor
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda a:ringEntryFlags,x
    and #$4000
    bne @disabled
    sep #$20
    .a8
    lda a:ringIndex
    cmp #$03
    bcc @dispatch
    jsl RingMenu_SoundConfirm
    lda #$40
    bit a:ringModeFlags
    bne @dispatch
    tsb a:ringModeFlags
    lda a:ringCursor
    sta a:pickedCursor
    jsr RingMenu_MarkSelectedEntry
    sta a:pickedOwner
    rts
@disabled:
    jmp RingMenu_RefuseEquip
@dispatch:
    sep #$30
    .i8
    stz a:ringRunning
    lda a:ringIndex
    cmp #$04
    bcs @callHandler
    sta a:menuResultKind
@callHandler:
    asl a
    tax
    rep #$30
    .a16
    .i16
    jmp (.loword(RingMenu_SelectHandlers),x)

; Handlers per ring for RingMenu_ConfirmSelection: item, spell, setting, weapon, armour x3.
RingMenu_SelectHandlers:
    .addr .loword(RingMenu_UseItem)
    .addr .loword(RingMenu_CastSpell)
    .addr .loword(RingMenu_SelectSetting)
    .addr .loword(RingMenu_SelectWeapon)
    .addr .loword(RingMenu_SelectEquipment)
    .addr .loword(RingMenu_SelectEquipment)
    .addr .loword(RingMenu_SelectEquipment)

; Uses the item under the cursor (ringCursors entry of the item ring): menuResultCharacters =
; ringCharacter, menuResultId = item. Items 6 and 7 go to RingMenu_UseFieldItem; others pick a
; target (Target_FindCandidates: none -> RingMenu_Refuse; Target_Choose: cancel ->
; RingMenu_CancelSelection), apply the effect (Stub_Item_ApplyEffect with A = item, X =
; target actor) and take one from the stack (items 8 and 9 stay).
RingMenu_UseItem:
    sep #$30
    .a8
    .i8
    lda a:ringCharacter
    sta a:menuResultCharacters
    ldx a:ringCursors
    lda f:inventoryItems,x
    and #$1F
    sta a:menuResultId
    cmp #$06
    beq RingMenu_UseFieldItem
    cmp #$07
    beq RingMenu_UseFieldItem
    sep #$30
    lda #$00
    sta a:menuTargeting
    jsl Target_FindCandidates
    beq RingMenu_Refuse
    jsl Target_Choose
    bne RingMenu_CancelSelection
    jsl RingMenu_SoundConfirm
    jsr RingMenu_GetTargetResult
    rep #$30
    .a16
    .i16
    ldx a:targetCursor
    lda z:$00,x
    and #$0E00
    tax
    lda a:menuResultId
    jsl Stub_Item_ApplyEffect
    sep #$30
    .a8
    .i8
    lda a:menuResultId
    cmp #$08
    beq @done
    cmp #$09
    beq @done
    ldx a:ringCursors
    lda #$FF
    jsl Inventory_AdjustItemCount
@done:
    rts

; Refuse sound, then RingMenu_CancelSelection.
RingMenu_Refuse:
    jsl RingMenu_SoundRefuse

; ringResultFlags bit 4 (refused) and RingMenu_ResetResult.
RingMenu_CancelSelection:
    sep #$20
    .a8
    lda #$10
    tsb a:ringResultFlags
    jmp RingMenu_ResetResult

; Items 6 and 7: allowed only with mapHeaderByte4 bit 6 / 7 set (confirm sound, return);
; else prints the item's message (pointer table at EventScripts_High+2946, bank CA) and
; branches to RingMenu_Refuse.
RingMenu_UseFieldItem:
    sep #$30
    .a8
    .i8
    ldx a:menuResultId
    lda #$80
    cpx #$07
    beq @checkAllowed
    lsr a
    cpx #$06
    beq @checkAllowed
    bra @allowed
@checkAllowed:
    bit a:mapHeaderByte4
    beq @notAllowed
@allowed:
    jsl RingMenu_SoundConfirm
    rts
@notAllowed:
    lda a:menuResultId
    clc
    adc #$38
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda f:EventScripts_High+2946,x
    tax
    lda #$00CA
    jsl RingMenu_PrintText
    bra RingMenu_Refuse

; Casts the spell under the cursor: RingMenu_SaveCursor, spell id from the spirit and index
; (RingMenu_GetSelectedSpell, also to ringHelpText+3), MP check (RingMenu_CheckSpellCost;
; fails: refuse sound, result reset), target choice (none: refuse sound, wait for B
; released; none or cancel -> RingMenu_CancelSelection); then menuResultId = ringCharacter,
; RingMenu_WriteSpellCast and Stub_Spell_BeginCast with X = caster actor.
RingMenu_CastSpell:
    jsl RingMenu_SaveCursor
    jsl RingMenu_GetSelectedSpell
    sep #$20
    .a8
    sta a:ringHelpText+3
    rep #$30
    .a16
    .i16
    jsl RingMenu_CheckSpellCost
    bcs @chooseTarget
    jsl RingMenu_SoundRefuse
    jmp RingMenu_ResetResult
@chooseTarget:
    sep #$20
    .a8
    sta a:shopkeeperType
    stx a:inventoryEntry
    jsl Target_FindCandidates
    beq @noTarget
    jsl Target_Choose
    beq @cast
    jmp RingMenu_CancelSelection
@noTarget:
    jsl RingMenu_SoundRefuse
@waitRelease:
    rep #$20
    .a16
    jsr RingMenu_NextFrame
    jsr RingMenu_Animate
    lda a:ringPad
    and #$8000
    bne @waitRelease
    jmp RingMenu_CancelSelection
@cast:
    jsl RingMenu_SoundConfirm
    sep #$20
    .a8
    lda a:ringCharacter
    sta a:menuResultId
    jsr RingMenu_GetTargetResult
    jsr RingMenu_WriteSpellCast
    rep #$30
    .a16
    lda a:ringCharacter
    and #$0003
    xba
    asl a
    tax
    jsl Stub_Spell_BeginCast
    rts

; Writes the cast into the caster's actor (ringCharRecord - $10 = actor + $170): spellId,
; spellSpirit, spellTargetCount and spellTargets (slot + 1 of one target, or of every
; candidate in targetCandidates, enemies + 3).
RingMenu_WriteSpellCast:
    rep #$30
    .a16
    .i16
    lda a:ringCharRecord
    clc
    adc #$FFF0
    tax
    sep #$20
    .a8
    lda a:ringSelectedId
    sta f:$7E0000+Actor::spellId-Actor::spellId,x
    lda a:ringSubIndex
    sta f:$7E0000+Actor::spellSpirit-Actor::spellId,x
    lda #$00
    sta f:$7E0000+Actor::spellTargets-Actor::spellId,x
    sta f:$7E0000+Actor::spellTargets+1-Actor::spellId,x
    sta f:$7E0000+Actor::spellTargets+2-Actor::spellId,x
    sta a:ringTemp
    phx
    ldx a:targetCursor
    lda z:$01,x
    plx
    cmp #$FF
    beq @allTargets
    and #$0E
    lsr a
    inc a
    sta f:$7E0000+Actor::spellTargets-Actor::spellId,x
    lda #$01
    sta f:$7E0000+Actor::spellTargetCount-Actor::spellId,x
    rts
@allTargets:
    ldy #$0000
    lda a:menuTargeting
    bpl @firstTarget
    iny
    iny
    iny
@firstTarget:
    tya
    phx
    inc a
    ldy a:targetCandidates
    cpy #$0000
    beq @secondTarget
    sta f:$7E0000+Actor::spellTargets-Actor::spellId,x
    inc a:ringTemp
    inx
@secondTarget:
    inc a
    ldy a:targetCandidates+2
    cpy #$0000
    beq @thirdTarget
    sta f:$7E0000+Actor::spellTargets-Actor::spellId,x
    inc a:ringTemp
    inx
@thirdTarget:
    inc a
    ldy a:targetCandidates+4
    cpy #$0000
    beq @storeCount
    sta f:$7E0000+Actor::spellTargets-Actor::spellId,x
    inc a:ringTemp
@storeCount:
    plx
    lda a:ringTemp
    sta f:$7E0000+Actor::spellTargetCount-Actor::spellId,x
    rts

; Out: carry set when the caster may cast: actor byte $60 is 0 or $40 and the mp of the
; casting character (actor 1 for character 1, else actor 2) >= menuSpellCost. Far (RTL).
RingMenu_CheckSpellCost:
    rep #$30
    .a16
    .i16
    lda a:ringCharRecord
    clc
    adc #$FEE0
    tax
    sep #$20
    .a8
    lda f:$7E0000,x
    beq @checkMp
    cmp #$40
    bne @cannotCast
@checkMp:
    ldx #$0186
    lda a:ringCharacter
    and #$01
    bne @compareMp
    ldx #$0386
@compareMp:
    lda f:actors+.sizeof(Actor),x
    sec
    sbc a:menuSpellCost
    bcs @done
@cannotCast:
    clc
@done:
    rtl
