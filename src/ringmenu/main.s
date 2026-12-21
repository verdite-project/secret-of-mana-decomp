; ringmenu/main.s
; C0:6400-C0:6617
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export RingMenu_InitEntry, RingMenu_RunEntry, Icons_UploadListEntry, RingMenu_EntrySpritesAddr
.export Shop_OpenBuyEntry, Shop_OpenSellEntry, Shop_OpenForgeEntry, RingMenu_DimPaletteEntry
.export RingMenu_RestorePaletteEntry, Inventory_AddItemEntry, Inventory_AddEquippedItemEntry
.export Inventory_GetWeaponIdEntry, RingMenu_ReturnFar, Inventory_GetWeaponId
.export RingMenu_ZeroDpAndBank, RingMenu_Close, RingMenu_EndLoop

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

; Jump-table entry: Inventory_AddEquippedItem (from Stats_InitCharacter).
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
    lda #RING_TEXT_OFF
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
; Out: menuResultKind / Id / Characters / Target for Field_ApplyMenuResult. If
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

; Clears controllerNewButtons (all three bytes: two overlapping 16-bit stores) so the field does
; not see the press; RTS with A 16-bit.
RingMenu_ClearNewButtons:
    rep #$20
    .a16
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    rts
