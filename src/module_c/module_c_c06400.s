; module_c/module_c_c06400.s
; C0:6400-C0:73DB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export RingMenu_InitEntry, RingMenu_RunEntry, Icons_UploadListEntry, data_C0640C, Shop_OpenBuyEntry
.export Shop_OpenSellEntry, Shop_OpenForgeEntry, RingMenu_DimPaletteEntry
.export RingMenu_RestorePaletteEntry, Inventory_AddItemEntry, Inventory_AddEquippedItemEntry
.export Inventory_GetWeaponIdEntry, RingMenu_ReturnFar, Inventory_GetWeaponId
.export RingMenu_ZeroDpAndBank, RingMenu_ReopenFar, RingMenu_AnimateUntilIdle
.export RingMenu_LeaveSpellListAndReopen, RingMenu_ResetResult, RingMenu_WaitFrameFar
.export RingMenu_WaitFrame, RingMenu_NextFrameFar, RingMenu_NextFrame, RingMenu_GetSelectedIndex
.export RingMenu_Animate, RingMenu_SetOwnerMarker, RingMenu_GetSpriteAttrFar
.export RingMenu_GetPaletteIndexFar, RingMenu_Refuse, RingMenu_CancelSelection
.export RingMenu_CheckSpellCost

; Public jump table of the module (JSL from other banks or JMP from the ui_1 stubs):
; 6400 RingMenu_Init (C0:0012, boot program 7E:AF20); 6403 RingMenu_Run (C0:0015,
; from C1:CB38); 6406 Inventory_AdjustItemCount (no static caller); 6409
; Icons_UploadListFar (C7:703B); 640E Icons_ExpandTileFar (no caller); 6411/6414/6417
; shops (C0:0048/004B/004E, event ops shop_buy/sell/forge); 641A/641D palette dim and
; restore (C1:3318, C1:3325); 6420 Inventory_AddItem (C0:0051, Treasure_GiveDrop);
; 6423 Inventory_AddEquippedItem (Character_Init); 6426 Inventory_GetWeaponId (ui_2).
RingMenu_InitEntry:
    jmp RingMenu_Init

RingMenu_RunEntry:
    jmp RingMenu_Run

Inventory_AdjustItemCountEntry:
    jmp Inventory_AdjustItemCount

Icons_UploadListEntry:
    jmp Icons_UploadListFar

data_C0640C:
    .byte $C0, $18

Icons_ExpandTileEntry:
    jmp Icons_ExpandTileFar

Shop_OpenBuyEntry:
    jmp Shop_OpenBuy

Shop_OpenSellEntry:
    jmp Shop_OpenSell

Shop_OpenForgeEntry:
    jmp Shop_OpenForge

RingMenu_DimPaletteEntry:
    jmp RingMenu_DimPaletteFar

RingMenu_RestorePaletteEntry:
    jmp RingMenu_RestorePaletteFar

Inventory_AddItemEntry:
    jmp Inventory_AddItem

Inventory_AddEquippedItemEntry:
    jmp Inventory_AddEquippedItem

Inventory_GetWeaponIdEntry:
    jmp Inventory_GetWeaponId

; JSL form of Icons_UploadList (D0:C856). In: X = VRAM word address, 12 icon ids at
; ringEntrySprites (7E:18C0), $FF = blank.
Icons_UploadListFar:
    jsl Icons_UploadList
    rtl

; JSL form of Icons_ExpandTile (D0:CA10); reached only from the unreferenced stub C0:640E.
Icons_ExpandTileFar:
    jsl Icons_ExpandTile
    rtl

; Resets the ring menu memory: ringRotateDir, ringStepActive and 7E:1870-187F (saved
; cursors), then sets ringLastRing of all three characters to RING_WEAPONS. Far, JSL
; through C0:0012 / C0:6400 (boot program, new game or load).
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
@loc_C06448:
    sta a:ringLastRing,x
    inx
    cpx #$0010
    bcc @loc_C06448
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
; ringModeFlags bit 0 (no text window). Far; callers C1:3318 (unreferenced code).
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

; Restores the palette saved by RingMenu_DimPalette. Far; caller C1:3325 (unreferenced code).
RingMenu_RestorePaletteFar:
    php
    phb
    phd
    jsl RingMenu_ZeroDpAndBank
    jsl RingMenu_RestorePalette
    bra RingMenu_ReturnFar

; Weapon record of the owned weapon of one type.
; In: Y = weapon type 0-7. Out: A = type * 9 + grade (RingMenu_GetEntryItemId on
; weaponGrades+Y). Far; preserves X, Y, D, DB. Callers ui_2 (status / forge screens).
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

; Adds an item to the inventory already marked as worn by a character.
; In: A = item (see Inventory_StoreItem), X = character + 1. Far; result in event flag $0F.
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
; (type * 9 + grade). Far. Out: event flag $0F (7E:CF0F) = 0 stored, 1 armour list full,
; 2 item list full or the stack already holds 4 (Treasure_GiveDrop then says "won't fit").
Inventory_AddItem:
    php
    phb
    phd
    sep #$20
    .a8
    stz a:ringTemp+1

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
    bmi @loc_C06567
    inx
    bra @divideByNine
@loc_C06567:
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

; Field ring menu. Far (JSL through C0:0015 from C1:CB38), runs until it is closed.
; In: A = ringTemp argument (0 selects the second icon palette set), X = actor whose
; rings are shown first, Y = actor whose controller opened the menu.
; Out: menuResultKind / Id / Characters / Target (7E:19F0-19F3) for Menu_ApplyResult.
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

; Closing of a menu session: outside shops calls C2:0018; unless a full-screen menu was
; opened ($C0) resets the dialogue engine. Then leaves through RingMenu_ReturnFar.
RingMenu_Close:
    sep #$20
    .a8
    lda a:shopMode
    bne @loc_C065C9
    jsl Setup_FlagNumberObjectsFar
@loc_C065C9:
    lda a:menuResultKind
    cmp #MENU_RESULT_SCREEN
    beq RingMenu_Return
    jsl Jump_Dialogue_ResetState

RingMenu_Return:
    jmp RingMenu_ReturnFar

; Main loop of the field ring menu: one frame (RingMenu_NextFrame, RingMenu_Animate), and
; while the ring is idle the rotate, switch-ring, character and button handlers, until
; ringRunning is 0 or a full-screen menu was opened. Then closes the text window and
; restores the palette; clears controllerNewButtons so the field does not see the press.
RingMenu_MainLoop:
    jsr RingMenu_NextFrame
    jsr RingMenu_Animate
    sep #$30
    .a8
    .i8
    lda a:ringAnimState
    bne @loc_C065ED
    jsr RingMenu_HandleSwitchInput
    jsr RingMenu_HandleRotateInput
    jsr RingMenu_HandleCharacterInput
@loc_C065ED:
    sep #$20
    lda a:menuResultKind
    cmp #MENU_RESULT_SCREEN
    beq @loc_C065FD
    lda a:ringRunning
    beq RingMenu_EndLoop
    bra RingMenu_MainLoop
@loc_C065FD:
    lda a:menuResultId
    bmi RingMenu_ClearNewButtons
    jsr RingMenu_ResetResult
    stz a:ringRunning

RingMenu_EndLoop:
    jsl RingMenu_CloseTextWindow
    jsl RingMenu_RestorePalette

RingMenu_ClearNewButtons:
    rep #$20
    .a16
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    rts

; Buy shop. Far (C0:0048 / C0:6411, event op shop_buy). In: X = shopkeeper actor, Y = shop id.
; Sets shopMode 1, Shop_Setup, opens the ring and runs Shop_MainLoop; ringLastRing is
; saved over the visit (savedLastRings).
Shop_OpenBuy:
    php
    phb
    phd
    jsr RingMenu_BeginSession
    sep #$20
    .a8
    lda #SHOP_MODE_BUY
    sta a:shopMode

Shop_SetupAndOpen:
    jsr Shop_Setup

Shop_Open:
    jsr RingMenu_OpenScreen
    jsr Shop_MainLoop

Shop_Close:
    rep #$30
    .a16
    .i16
    lda a:savedLastRings
    sta a:ringLastRing
    lda a:savedLastRings+2
    sta a:ringLastRing+2
    jmp RingMenu_Close

; Sell shop (C0:004B / C0:6414). Does nothing unless Inventory_HasEntries finds something to
; sell; then as Shop_OpenBuy with shopMode 2.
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

; Weapon forge (C0:004E / C0:6417). As Shop_OpenBuy with shopMode 3, starting on the weapon
; ring (RING_WEAPONS).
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
; input and button handler, until ringRunning is 0.
Shop_MainLoop:
    jsr RingMenu_NextFrame
    jsr RingMenu_Animate
    sep #$30
    .a8
    .i8
    lda a:ringAnimState
    bne @loc_C0668C
    lda a:shopMode
    cmp #$02
    bne @loc_C06686
    jsr RingMenu_HandleSwitchInput
@loc_C06686:
    jsr RingMenu_HandleRotateInput
    jsr RingMenu_HandleButtons
@loc_C0668C:
    rep #$30
    .a16
    .i16
    lda a:ringRunning
    bne Shop_MainLoop
    jmp RingMenu_EndLoop

; Starts a session: ringTemp = A, clears ringFlags / ringModeFlags / ringResultFlags, resets
; the result, ringArgX = X, ringArgY = Y. Also sets D = 0, DB = 0.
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
; window, frame tiles, reads the pad (Y already held -> ringResultFlags bit 3), starts the
; opening animation (state 5, direction -1) and lays the ring out (RingMenu_Rebuild).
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
    beq @loc_C066D3
    lda #$08
    tsb a:ringResultFlags
@loc_C066D3:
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
    bne @loc_C0673F
    lda a:ringPad+1
    ldx #$FF
    bit #$01
    bne @directionPressed
    ldx #$01
    bit #$02
    bne @directionPressed
    lda a:ringStepActive
    bne @loc_C0673F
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
    bra @loc_C06736
@startRotation:
    lda #$1E
    sta a:ringRepeatDelay
@loc_C06736:
    txa
    sta a:ringRotateDir
@noRotation:
    lda #$04
    trb a:ringFlags
@loc_C0673F:
    rts

; Up / Down (ringPad+1 bits 3 / 2) switch to the next / previous ring: animation state 2
; with direction +1, or state 4 with direction -1. Not during a rotation or a pick.
RingMenu_HandleSwitchInput:
    sep #$30
    .a8
    .i8
    lda a:ringRotateDir
    bne @loc_C06774
    lda a:ringModeFlags
    bit #$80
    bne @loc_C06774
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
    beq @loc_C06774
@startSwitch:
    tya
    sta a:ringAnimState
    txa
    sta a:ringAnimDir
    lda #$40
    trb a:ringModeFlags
@loc_C06774:
    rts

; X (ringPad bit 6) shows the rings of the next character (RingMenu_NextCharacter):
; reloads that character's ring, flies the ring in again and waits for X to be released.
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

; Y and B. Y (ringPad bit 14): cancels a pick, leaves the spell list or the equipment
; rings, switches back to the owner's character, or closes the ring (state 6). B (bit 15)
; on the magic ring opens the spell list of the spirit, otherwise selects the entry
; (RingMenu_HandleSelect -> RingMenu_ConfirmSelection). Waits for the buttons to be released.
RingMenu_HandleButtons:
    sep #$20
    .a8
    lda a:ringResultFlags
    bit #$08
    beq @checkY
    lda a:ringPad+1
    bit #$40
    bne @loc_C0680D
    lda #$08
    trb a:ringResultFlags
@checkY:
    rep #$30
    .a16
    .i16
    lda a:ringPad
    bit #$4000
    beq @loc_C0680D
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
    beq @loc_C06804
    lda #$C8
    trb a:ringModeFlags
    lda #RING_SETTINGS
    sta a:ringIndex
@loc_C06804:
    jsr RingMenu_LeaveSpellListAndReopen
    jsr RingMenu_AnimateUntilIdle
    jsr RingMenu_WaitButtonsReleased
@loc_C0680D:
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
    bne loc_C06894
    lda a:ringAnimState
    bne loc_C06894
    rep #$20
    .a16
    lda a:ringPad
    bit #$8000
    beq loc_C06894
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
    bra loc_C06887

RingMenu_LeaveEquipmentRings:
    jsl Inventory_HasEntries
    bne loc_C06887
    sep #$20
    .a8
    lda #RING_SETTINGS
    sta a:ringIndex
    lda #$CA
    trb a:ringModeFlags

loc_C06887:
    jsr RingMenu_Reopen
    sep #$20
    .a8
    lda #$04
    tsb a:ringFlags
    jsr RingMenu_WaitButtonsReleased

loc_C06894:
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

RingMenu_HandleSelect:
    jsr RingMenu_ConfirmSelection
    sep #$30
    .a8
    .i8
    lda a:ringRunning
    bne @loc_C068B6
    jsl RingMenu_HideSprites
    rts
@loc_C068B6:
    lda #$40
    bit a:ringResultFlags
    bne RingMenu_ClearSelectPending
    lda #$10
    bit a:ringResultFlags
    bne @loc_C068D4
    lda a:ringModeFlags
    bit #$40
    bne @loc_C068D4
    bit #$02
    beq RingMenu_LeaveEquipmentRings
    jsr RingMenu_WaitButtonsReleased
    bra RingMenu_ClearSelectPending
@loc_C068D4:
    sep #$20
    lda a:menuResultKind
    cmp #MENU_RESULT_SCREEN
    beq RingMenu_ClearSelectPending
    jsr RingMenu_WaitButtonsReleased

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

; One frame: RingMenu_WaitFrame, then RingMenu_ReadPad.
RingMenu_NextFrame:
    jsr RingMenu_WaitFrame

; Reads the pads (Joy_ReadPadsFar) and copies joypadHeld of ringController to ringPad.
; Out: A = X = ..., A 16-bit.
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
    bcc @loc_C06998
    ldy #$00
@loc_C06998:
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
    lda f:$7E0000+ram_7E0000,x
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
    beq @loc_C069D6
    asl a
    cpy #$01
    beq @loc_C069D6
    asl a
@loc_C069D6:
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

; Session set-up from ringArgX / ringArgY (actor offsets): ringCharacter = character of X,
; ringOwnerCharacter = character of Y, ringController = controller driving Y
; (RingMenu_FindController); RingMenu_PickShownCharacter; ringIndex from ringLastRing;
; then RingMenu_SetCharacterRecord. Out: zero flag clear when ringCharacter is dead.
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
    beq @loc_C06A0D
    inc a
    cpx #$02
    beq @loc_C06A0D
    inc a
@loc_C06A0D:
    sta a:ringCharacter
    phx
    ldx #$00
    lda #$01
    cpy #$00
    beq @loc_C06A21
    inx
    asl a
    cpy #$02
    beq @loc_C06A21
    inx
    asl a
@loc_C06A21:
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
    lda z:ram_7E0000,x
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
    adc #$E180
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
    bne @loc_C06A6C
    ora #$01
    bra @loc_C06A6E
@loc_C06A6C:
    and #$FE
@loc_C06A6E:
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
    beq @loc_C06A8C
    ldx #$02
    lda z:controllerCharMask+1
    and #$07
    cmp $01,s
    beq @loc_C06A8C
    ldx #$04
@loc_C06A8C:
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

; Shop set-up: the character of controller 0 (first controllerCharMask entry with bit 7
; set, else the third) becomes ringCharacter / ringOwnerCharacter, ringController from
; it, ringIndex 0, shopListPtr = word D8:[Shop_Data] + 2 * shop id (ringArgY).
Shop_Setup:
    sep #$30
    .a8
    .i8
    stz a:ringIndex
    jsr RingMenu_SetPaletteBank
    lda z:controllerCharMask
    bmi @loc_C06AB7
    lda z:controllerCharMask+1
    bmi @loc_C06AB7
    lda z:controllerCharMask+2
@loc_C06AB7:
    and #$07
    lsr a
    sta a:ringCharacter
    sta a:ringOwnerCharacter
    asl a
    bne @loc_C06AC4
    inc a
@loc_C06AC4:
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
; free character instead (RingMenu_TestFreeCharacter), else the third mask of the table.
; In: X, Y = characters 0-2. Out: ringCharacter.
RingMenu_PickShownCharacter:
    sep #$30
    .a8
    .i8
    txa
    sta a:ringTemp
    tya
    cmp a:ringTemp
    bne @loc_C06AEB
    rts
@loc_C06AEB:
    lda a:ringLastCharacter
    tax
    jsr RingMenu_TestFreeCharacter
    bne @loc_C06AFE
    inx
    jsr RingMenu_TestFreeCharacter
    bne @loc_C06AFE
    lda f:RingMenu_CharacterMasks+1,x
@loc_C06AFE:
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
    lda f:$7E0000+ram_7E0000,x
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
; the spell index goes into spellCursors[spirit]). ringLastCharacter = ringCharacter unless
; it is the owner. Far (RTL), called with JSL from this bank.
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
    beq @loc_C06B65
    jmp @loc_C06BD2
@loc_C06B65:
    lda a:ringIndex
    sta z:ram_7E0000,x
    jsl RingMenu_GetSelectedIndex
    lda a:ringIndex
    cmp #$03
    bcs @loc_C06BD2
    ldx #$1873
    ora #$00
    beq @loc_C06BCD
    ldx #$1876
    dec a
    bne @loc_C06BCD
    lda a:ringCharacter
    cmp #$01
    bne @loc_C06BAA
    ldx #$1874
    lda a:ringModeFlags
    bpl @loc_C06BCD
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
    bra @loc_C06BC5
@loc_C06BAA:
    ldx #$1875
    lda a:ringModeFlags
    bpl @loc_C06BCD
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
@loc_C06BC5:
    ora $01,s
    sta a:spellCursors,x
    pla
    bra @loc_C06BD2
@loc_C06BCD:
    lda a:ringSelectedIndex
    sta z:ram_7E0000,x
@loc_C06BD2:
    sep #$20
    lda a:ringCharacter
    cmp a:ringOwnerCharacter
    beq @loc_C06BDF
    sta a:ringLastCharacter
@loc_C06BDF:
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
    bcc @loc_C06BF4
    sec
    sbc a:ringEntryCount
@loc_C06BF4:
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

RingMenu_SetRadiusAndDraw:
    sta a:ringRadius
    bra RingMenu_StateIdle

RingMenu_StateDone:
    jmp RingMenu_EndAnimationState

; Ring settled: state 0, radius $24, no rotation, help line redraw requested.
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
; places the cursor sprites (OAM $0838) above the ring centre (hidden while animating),
; shortens the last rotation step so the turn stops on an entry, and draws the entries.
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
    bne @loc_C06CA0
    lda a:ringCentreY
    clc
    adc a:polarRadius
    bra @loc_C06CA7
@loc_C06CA0:
    lda a:ringCentreY
    sec
    sbc a:polarRadius
@loc_C06CA7:
    sec
    sbc #$08
    sta z:ram_7E0001,x
    sta z:ram_7E0005,x
    clc
    adc #$10
    bra @loc_C06CB9
@cursorHidden:
    lda #$E8
    sta z:ram_7E0001,x
    sta z:ram_7E0005,x
@loc_C06CB9:
    sta z:ram_7E0009,x
    sta z:ram_7E000D,x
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
    bmi @loc_C06CF9
    rep #$20
    .a16
    lda z:RingEntrySprite::angle,x
    sec
    sbc #$0012
    and #$FC00
    beq @drawAll
    lda z:RingEntrySprite::angle,x
    bra @loc_C06D0C
@loc_C06CF9:
    rep #$20
    lda z:RingEntrySprite::angle,x
    clc
    adc #$0012
    cmp #$0400
    bcc @drawAll
    lda #$0400
    sec
    sbc z:RingEntrySprite::angle,x
@loc_C06D0C:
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
    bmi @loc_C06D44
    inx
    inx
@loc_C06D44:
    txa
    cpx a:ringEntryCount
    bcc @loc_C06D54
    php
    lda #$00
    plp
    bpl @loc_C06D54
    lda a:ringEntryCount
    dec a
@loc_C06D54:
    rts

; Draws the ring and holds the next rotation step for ringRepeatDelay frames while
; Left/Right stays held.
RingMenu_DrawWithRepeatDelay:
    rep #$20
    .a16
    jsr RingMenu_DrawEntries
@loc_C06D5A:
    sep #$20
    .a8
    lda a:ringRepeatDelay
    beq @loc_C06D73
    dec a:ringRepeatDelay
    jsr RingMenu_NextFrame
    sep #$20
    lda a:ringPad+1
    bit #$03
    bne @loc_C06D5A
    stz a:ringRepeatDelay
@loc_C06D73:
    rts

; Moves and draws one entry. In: X = its RingEntrySprite. Turns its angle by ringTurnSpeed
; (by ringRotateDir, or by the animation direction); when the turn reaches an entry
; position updates ringCursor and plays the rotate sound. Converts angle and radius to a
; screen position (RingMenu_PolarToScreen; the buy ring is drawn turned by $200), hides
; it when off screen, bobs a highlighted entry, writes its OAM entry at ringOamPtr and
; places its owner marker 5 pixels down-right.
RingMenu_DrawEntry:
    sep #$20
    .a8
    lda a:ringAnimState
    beq @loc_C06D81
    cmp #$03
    bcs @turnForward
    bra @turnBackward
@loc_C06D81:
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
    bra @loc_C06D9C
@turnForward:
    rep #$20
    lda z:RingEntrySprite::angle,x
    tay
    clc
    adc a:ringTurnSpeed
@loc_C06D9C:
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
    bra @loc_C06DB8
@stepFinished:
    pla
    sep #$20
    .a8
    stz a:ringStepActive
@loc_C06DB8:
    sep #$20
    lda a:ringRotateDir
    clc
    adc a:ringCursor
    stz a:ringCursor
    cmp a:ringEntryCount
    bcc @loc_C06DCF
    bpl @loc_C06DD2
    lda a:ringEntryCount
    dec a
@loc_C06DCF:
    sta a:ringCursor
@loc_C06DD2:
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
    bne @loc_C06DFC
    lda $01,s
    clc
    adc #$0200
    sta $01,s
@loc_C06DFC:
    pla
    sta a:polarAngle
    jsl RingMenu_PolarToScreen
    plx
    sta z:RingEntrySprite::screenY,x
    sty z:RingEntrySprite::screenX,x
    jsr RingMenu_IsOffScreen
    bcc @loc_C06E15
    lda #$00E8
    sta z:RingEntrySprite::screenY,x
    bra @loc_C06E18
@loc_C06E15:
    stz a:ringEntriesHidden
@loc_C06E18:
    ldy a:ringOamPtr
    sep #$20
    .a8
    lda z:RingEntrySprite::state,x
    bpl @loc_C06E36
    inc a:ram_7E1822
    lda a:ram_7E1822
    cmp #$05
    bcc @loc_C06E36
    cmp #$09
    bcc @loc_C06E32
    stz a:ram_7E1822
@loc_C06E32:
    lda #$E8
    sta z:RingEntrySprite::screenY,x
@loc_C06E36:
    lda z:RingEntrySprite::screenY,x
    xba
    lda z:RingEntrySprite::screenX,x
    rep #$20
    .a16
    sta a:ram_7E0000,y
    iny
    iny
    lda a:ram_7E1822
    beq @loc_C06E53
    lda z:RingEntrySprite::state,x
    bpl @loc_C06E53
    lda z:RingEntrySprite::tileAttr,x
    clc
    adc a:ram_7E1822
    bra @loc_C06E55
@loc_C06E53:
    lda z:RingEntrySprite::tileAttr,x
@loc_C06E55:
    sta a:ram_7E0000,y
    iny
    iny
    sty a:ringOamPtr
    lda z:RingEntrySprite::markerOam,x
    beq @loc_C06E8A
    tay
    sep #$20
    .a8
    lda a:shopMode
    dec a
    beq @loc_C06E8A
    lda z:RingEntrySprite::screenY,x
    cmp #$E8
    beq @loc_C06E83
    xba
    lda z:RingEntrySprite::screenX,x
    rep #$20
    .a16
    clc
    adc #$0505
    sta a:ram_7E0000,y
    lda z:RingEntrySprite::screenX,x
    cmp #$00FB
    bcc @loc_C06E8A
@loc_C06E83:
    sep #$20
    .a8
    lda #$E8
    sta a:ram_7E0001,y
@loc_C06E8A:
    rep #$30
    .a16
    rts

; Out: carry set when the entry's screenX >= $100 or screenY >= $E8.
RingMenu_IsOffScreen:
    lda z:RingEntrySprite::screenX,x
    .a16
    cmp #$0100
    bcs @loc_C06E9D
    lda z:RingEntrySprite::screenY,x
    cmp #$00E8
    bcs @loc_C06E9D
    clc
    rts
@loc_C06E9D:
    sec
    rts

; When every entry left the screen (ringEntriesHidden): saves the cursor and moves to the
; next state (RingMenu_NextAnimationState), switching ring for states 2 and 4; state 5
; waits for the radius $24; state 6 hides the sprites and ends the animation. Then animates
; the icon palettes.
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
    bne @loc_C06ECF
    cmp #$0024
    beq @loc_C06EDE
    bra @done
@loc_C06ECF:
    cpy #$0006
    bne @loc_C06EDE
    jsl RingMenu_HideSprites
    stz a:ringAnimState
    jmp RingMenu_WaitFrame
@loc_C06EDE:
    stx a:ringAnimState
    jsr RingMenu_SwitchRing
@done:
    jsl RingMenu_AnimatePalettes
    rts

; Next ringAnimState after states 0-6.
RingMenu_NextAnimationState:
    .byte $00, $02, $01, $04, $03, $00, $00

; ringIndex += ringAnimDir: rings 0-3 wrap; the equipment rings (ringModeFlags bit 3) are
; 4-6; the sell shop cycles rings 0, 4, 5, 6; character 0 going back from ring 1 lands on 0.
RingMenu_StepRingIndex:
    sep #$30
    .a8
    .i8
    lda #$08
    bit a:ringModeFlags
    beq @loc_C06F0F
    lda a:ringAnimDir
    ldx #$06
    clc
    adc a:ringIndex
    cmp #$04
    bcc @loc_C06F57
    tax
    cmp #$07
    bcc @loc_C06F57
    ldx #$04
    bra @loc_C06F57
@loc_C06F0F:
    lda a:shopMode
    cmp #$02
    bne @loc_C06F35
@loc_C06F16:
    lda a:ringIndex
    ldx #$06
    clc
    adc a:ringAnimDir
    bmi @loc_C06F28
    tax
    cmp #$07
    bcc @loc_C06F28
    ldx #$00
@loc_C06F28:
    stx a:ringIndex
    cpx #$00
    beq @loc_C06F57
    cpx #$04
    bcc @loc_C06F16
    bra @loc_C06F57
@loc_C06F35:
    lda a:ringIndex
    ldx #$03
    clc
    adc a:ringAnimDir
    bmi @loc_C06F47
    tax
    cmp #$04
    bcc @loc_C06F47
    ldx #$00
@loc_C06F47:
    lda a:ringCharacter
    bne @loc_C06F57
    cpx #$01
    bne @loc_C06F57
    lda a:ringAnimDir
    bpl @loc_C06F57
    ldx #$00
@loc_C06F57:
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
    bne @loc_C06F6D
    jsl RingMenu_SoundSwitchRingBack
    bra @loc_C06F71
@loc_C06F6D:
    jsl RingMenu_SoundSwitchRing
@loc_C06F71:
    rts

; Sound, then RingMenu_Layout of the current ring.
RingMenu_Rebuild:
    jsr RingMenu_PlaySwitchSound
    bra RingMenu_Layout

; Sound, then the next ring in ringAnimDir that is not empty, then RingMenu_Layout.
RingMenu_SwitchRing:
    jsr RingMenu_PlaySwitchSound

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
    beq @loc_C06FAE
    ldx #$00E8
    ldy #$FE98
@loc_C06FAE:
    stx a:ringRadius
    sty a:ringRotation
    stz a:ram_7E1822
    jsl RingMenu_HideMarkerSprites
    ldx #$082C
    lda #$0001
    jsr RingMenu_GetSpriteAttr
    clc
    adc #$010A
    sta z:ram_7E0002,x
    lda #$0002
    jsr RingMenu_GetSpriteAttr
    clc
    adc #$010C
    sta z:ram_7E0006,x
    lda #$0003
    jsr RingMenu_GetSpriteAttr
    clc
    adc #$010E
    sta z:ram_7E000A,x
    ldx #$0838
    lda a:ringCentreX
    and #$00FF
    ora #$E800
    sec
    sbc #$0008
    sta z:ram_7E0000,x
    sta z:ram_7E0008,x
    clc
    adc #$0010
    sta z:ram_7E0004,x
    sta z:ram_7E000C,x
    lda a:ringCharacter
    and #$00FF
    inc a
    jsr RingMenu_GetSpriteAttr
    clc
    adc #$0108
    sta z:ram_7E0002,x
    ora #$4000
    sta z:ram_7E0006,x
    ora #$8000
    sta z:ram_7E000E,x
    and #$BFFF
    sta z:ram_7E000A,x
    ldx #$18C0
    ldy #$0000
    lda a:ringEntryCount
    and #$00FF
@loc_C07029:
    pha
    stz z:RingEntrySprite::state,x
    stz z:RingEntrySprite::screenX,x
    lda #$00E8
    sta z:RingEntrySprite::screenY,x
    jsr RingMenu_SetOwnerMarker
    tya
    asl a
    cpy #$0008
    bcc @loc_C07041
    clc
    adc #$0010
@loc_C07041:
    clc
    adc #$00E0
    pha
    lda a:ringFlags
    and #$0001
    beq @loc_C07051
    lda #$0800
@loc_C07051:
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
    lda a:ram_7E1810
    bpl @loc_C07077
    lda z:RingEntrySprite::state,x
    ora #$8000
    sta z:RingEntrySprite::state,x
@loc_C07077:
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
    beq loc_C070EB
    jmp @loc_C07029

; A + $200 (next palette in the OAM attribute word) when carry is set.
RingMenu_NextPaletteIfCarry:
    bcc @loc_C070A2
    clc
    .a16
    adc #$0200
@loc_C070A2:
    rts

; Owner marker of entry Y: copies ringEntryFlags[Y] to 7E:1810; when its owner nibble names
; a character whose actor byte 0 is 1, markerOam = that character's marker OAM entry
; ($082E + 2 * (owner - 1)). In: X = RingEntrySprite record.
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
    sta a:ram_7E1810
    and #$0003
    plx
    ora #$0000
    beq @loc_C070DA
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
    beq @loc_C070D0
    lda #$0000
    bra @loc_C070D7
@loc_C070D0:
    lda $01,s
    asl a
    clc
    adc #$082C
@loc_C070D7:
    sta z:RingEntrySprite::markerOam,x
    pla
@loc_C070DA:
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

loc_C070EB:
    rts

; Out: A = A + 4, or A unchanged when ringFlags bit 0 is set; 0-7, A 16-bit.
RingMenu_GetPaletteIndex:
    sep #$20
    .a8
    pha
    lda a:ringFlags
    and #$01
    beq @loc_C070FA
    lda #$00
    bra @loc_C070FC
@loc_C070FA:
    lda #$04
@loc_C070FC:
    clc
    adc $01,s
    sta $01,s
    pla
    rep #$20
    .a16
    and #$0007
    rts

; Measures the ring: centre from ringCharacter's actor (screenX - 8, screenY - $15 / - $12;
; buy shop: the shopkeeper ringArgX, y - $31; sell / forge: y - 8), ringEntryCount from the $FFFF end
; of ringEntryWords, ringAngleTable = RingMenu_Angles[count - 1], ringCharOffset.
; Out: zero flag set when the ring is empty (no entry, or only the discard entry).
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
    bcc @loc_C0711E
    ldy #$FFEE
@loc_C0711E:
    jsr RingMenu_SetCentre
    lda a:shopMode
    and #$00FF
    beq loc_C0715D
    dec a
    beq loc_C0714C
    ldy #$FFF8
    jsr RingMenu_SetCentre
    bra loc_C0715D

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

loc_C0714C:
    ldx a:ringArgX
    txa
    clc
    .a16
    adc #$E180
    sta a:ringCharRecord
    .i16
    ldy #$FFCF
    jsr RingMenu_SetCentre

loc_C0715D:
    .i16
    ldx #$0000
@countEntries:
    lda a:ringEntryWords,x
    .a16
    cmp #$FFFF
    beq @loc_C0716C
    inx
    inx
    bra @countEntries
@loc_C0716C:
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
    beq @loc_C071A1
    lda a:ringEntryWords
    sec
    sbc f:data_D8FF16
@loc_C071A1:
    rts

; Selection with B: shops go to Shop_Confirm; a disabled entry (ringEntryFlags $4000) is
; refused; on an equipment ring the first press picks the entry (ringModeFlags bit 6,
; pickedCursor / pickedOwner); else menuResultKind = ring and RingMenu_SelectHandlers.
RingMenu_ConfirmSelection:
    sep #$30
    .a8
    .i8
    lda #$02
    trb a:ringModeFlags
    lda #$F0
    trb a:ringResultFlags
    lda a:shopMode
    beq @loc_C071B6
    jmp Shop_Confirm
@loc_C071B6:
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
    bcs @loc_C071FD
    sta a:menuResultKind
@loc_C071FD:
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

; Uses the item under the cursor: items 6 and 7 are only allowed when 7E:011F bit 6 / 7
; is set (else their message from CA:0B82 is shown); others pick a target
; (Target_FindCandidates / Target_Choose), apply the effect (Item_ApplyEffect through
; C0:002A with A = item, X = target actor) and take one from the stack (items 8 and 9 stay).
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
    ldx a:ram_7E1822
    lda z:ram_7E0000,x
    and #$0E00
    tax
    lda a:menuResultId
    jsl Stub_Item_ApplyEffect
    sep #$30
    .a8
    .i8
    lda a:menuResultId
    cmp #$08
    beq @loc_C07270
    cmp #$09
    beq @loc_C07270
    ldx a:ringCursors
    lda #$FF
    jsl Inventory_AdjustItemCount
@loc_C07270:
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

RingMenu_UseFieldItem:
    sep #$30
    .a8
    .i8
    ldx a:menuResultId
    lda #$80
    cpx #$07
    beq @loc_C07291
    lsr a
    cpx #$06
    beq @loc_C07291
    bra @loc_C07296
@loc_C07291:
    bit a:ram_7E011F
    beq @loc_C0729B
@loc_C07296:
    jsl RingMenu_SoundConfirm
    rts
@loc_C0729B:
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

; Casts the spell under the cursor: spell id from the spirit and index
; (RingMenu_GetSelectedSpell), MP check (RingMenu_CheckSpellCost), target choice; then
; RingMenu_WriteSpellCast and Spell_BeginCast (C0:001B) with X = caster actor.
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
    bcs @loc_C072CF
    jsl RingMenu_SoundRefuse
    jmp RingMenu_ResetResult
@loc_C072CF:
    sep #$20
    .a8
    sta a:shopkeeperType
    stx a:inventoryEntry
    jsl Target_FindCandidates
    beq @loc_C072E6
    jsl Target_Choose
    beq @loc_C072FD
    jmp RingMenu_CancelSelection
@loc_C072E6:
    jsl RingMenu_SoundRefuse
@loc_C072EA:
    rep #$20
    .a16
    jsr RingMenu_NextFrame
    jsr RingMenu_Animate
    lda a:ringPad
    and #$8000
    bne @loc_C072EA
    jmp RingMenu_CancelSelection
@loc_C072FD:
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
    ldx a:ram_7E1822
    lda z:ram_7E0001,x
    plx
    cmp #$FF
    beq @loc_C07364
    and #$0E
    lsr a
    inc a
    sta f:$7E0000+Actor::spellTargets-Actor::spellId,x
    lda #$01
    sta f:$7E0000+Actor::spellTargetCount-Actor::spellId,x
    rts
@loc_C07364:
    ldy #$0000
    lda a:menuTargeting
    bpl @loc_C0736F
    iny
    iny
    iny
@loc_C0736F:
    tya
    phx
    inc a
    ldy a:targetCandidates
    cpy #$0000
    beq @loc_C07382
    sta f:$7E0000+Actor::spellTargets-Actor::spellId,x
    inc a:ringTemp
    inx
@loc_C07382:
    inc a
    ldy a:targetCandidates+2
    cpy #$0000
    beq @loc_C07393
    sta f:$7E0000+Actor::spellTargets-Actor::spellId,x
    inc a:ringTemp
    inx
@loc_C07393:
    inc a
    ldy a:targetCandidates+4
    cpy #$0000
    beq @loc_C073A3
    sta f:$7E0000+Actor::spellTargets-Actor::spellId,x
    inc a:ringTemp
@loc_C073A3:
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
    lda f:$7E0000+ram_7E0000,x
    beq @loc_C073C2
    cmp #$40
    bne @loc_C073D9
@loc_C073C2:
    ldx #$0186
    lda a:ringCharacter
    and #$01
    bne @loc_C073CF
    ldx #$0386
@loc_C073CF:
    lda f:actors+.sizeof(Actor),x
    sec
    sbc a:menuSpellCost
    bcs @loc_C073DA
@loc_C073D9:
    clc
@loc_C073DA:
    rtl
