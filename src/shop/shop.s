; shop/shop.s
; C0:7AB5-C0:8000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Shop_Confirm, Shop_GetForgeWeapon, Shop_AdjustPrice, Inventory_RemoveEntry

; Shop selection with B: confirm sound, ringResultFlags bit 6, then the handler of
; shopMode (Shop_ConfirmHandlers: buy, sell, forge).
Shop_Confirm:
    jsl RingMenu_SoundConfirm
    sep #$30
    .a8
    .i8
    lda #$40
    tsb a:ringResultFlags
    lda a:shopMode
    dec a
    asl a
    tax
    rep #$30
    .a16
    .i16
    jmp (.loword(Shop_ConfirmHandlers),x)

Shop_ConfirmHandlers:
    .addr .loword(Shop_Buy)
    .addr .loword(Shop_Sell)
    .addr .loword(Shop_Forge)

; Buy: asks for confirmation, checks the price against gold ("not enough"), adds the
; item ("can't carry any more"), pays (the item is given before the gold is taken), plays the
; paid sound and says "Thank you".
Shop_Buy:
    jsr Shop_AskConfirm
    bne Shop_PlayPaidSoundDone
    rep #$30
    .a16
    .i16
    lda a:ringCursor
    and #$00FF
    clc
    adc a:shopListPtr
    tax
    lda f:^Shop_Data << 16,x
    jsr Shop_CheckItemPrice
    cpx #$0000
    bne Shop_RefuseNoGold
    jsr Shop_GiveItem
    bne Shop_RefuseNoRoom
    jsr Shop_SubtractPriceFromGold

; Paid: Shop_PlayPaidSound, then the Shop_Messages thank-you through Shop_ShowMessage.
Shop_FinishDeal:
    jsr Shop_PlayPaidSound
    .i16
    ldx #.loword(Shop_Messages)
    jmp Shop_ShowMessage

; Paid: sound $2C and the gold window shown twice (RingMenu_ShowGold).
Shop_PlayPaidSound:
    jsl RingMenu_SoundPaid
    jsl RingMenu_ShowGold
    jsl RingMenu_ShowGold

; Shared RTS.
Shop_PlayPaidSoundDone:
    rts

; Not enough gold: message ShopMsg_NoGold through Shop_RefuseWithMessage.
Shop_RefuseNoGold:
    .i16
    ldx #.loword(ShopMsg_NoGold)
    bra Shop_RefuseWithMessage

; No room: message ShopMsg_NoRoom through Shop_RefuseWithMessage.
Shop_RefuseNoRoom:
    .i16
    ldx #.loword(ShopMsg_NoRoom)
    bra Shop_RefuseWithMessage

; Sell: asks for confirmation, prices the selected inventory entry (Shop_GetPrice of the
; shop id: armour + $7B, item + $BA; $FFFF = "not interested"), removes it, then adds the
; gold (the entry is removed before the gold is added), and closes the shop when nothing is
; left to sell (ringRunning low byte = 0, without the paid sound and the thank-you).
Shop_Sell:
@listOffset = $01                       ; stack: X: offset of the inventory list (RingMenu_GetInventoryList)
    jsr Shop_AskConfirm
    bne Shop_PlayPaidSoundDone
    jsl RingMenu_GetInventoryList
    rep #$30
    .a16
    .i16
    cpx #$0054
    bne @storeList
    ldx #$0048
@storeList:
    stx a:ringArgY
    sty a:irEquipSlot
    phx
    jsl RingMenu_GetSelectedIndex
    rep #$20
    and #$00FF
    clc
    adc @listOffset,s
    plx
    tax
    stx a:ringArgX
    sep #$20
    .a8
    lda f:inventoryHead-$24,x
    and #$3F
    clc
    adc #$7B
    cpx #$0048
    bcc @priceItem
    lda f:inventoryHead-$24,x
    and #$1F
    clc
    adc #$BA
@priceItem:
    rep #$30
    .a16
    jsr Shop_GetPrice
    cmp #$FFFF
    beq @notInterested
    jsr Shop_RemoveSoldItem
    bne @notInterested
    jsr Shop_AddPriceToGold
    jsl Inventory_HasEntries
    beq @closeShop
    jmp Shop_FinishDeal
@closeShop:
    stz a:ringRunning
    rts
@notInterested:
    ldx #.loword(ShopMsg_Sell)

; Refuse sound, then falls into Shop_ShowMessageNear (message X).
Shop_RefuseWithMessage:
    jsl RingMenu_SoundRefuse

; Tail jump to Shop_ShowMessage.
Shop_ShowMessageNear:
    jmp Shop_ShowMessage

; Forge, not enough gold: message ShopMsg_ForgeNoGold through Shop_RefuseWithMessage.
Shop_RefuseForgeNoGold:
    .i16
    ldx #.loword(ShopMsg_ForgeNoGold)
    bra Shop_RefuseWithMessage

; Forge, more orbs needed: message ShopMsg_ForgeNoOrb through Shop_RefuseWithMessage.
Shop_RefuseForgeNoOrb:
    rep #$30
    .a16
    .i16
    ldx #.loword(ShopMsg_ForgeNoOrb)
    bra Shop_RefuseWithMessage

; Forge, weapon at its best: message ShopMsg_ForgeMaxed through Shop_RefuseWithMessage.
Shop_RefuseForgeMaxed:
    .i16
    ldx #.loword(ShopMsg_ForgeMaxed)
    bra Shop_RefuseWithMessage

; Forge: the weapon under the cursor (Shop_GetForgeWeapon) must be below level 8 in
; eventFlags+176 + type (else "forged to its best") and below its limit in eventFlags+184 +
; type ("need more Energy Orb"); the cost (word at D8:(word at Shop_Data+2) + 2 * grade) must
; be affordable. Raises the level and the grade in weaponGrades, menuResultKind
; MENU_RESULT_EQUIPMENT for ringCharacter, refits the owner's weapon (Stats_Recalculate),
; pays, ringResultFlags bit 7, "Let's forge it", ringSubIndex = selected index, reopens the
; ring and jumps to RingMenu_AnimateUntilIdle.
Shop_Forge:
    jsr Shop_AskConfirm
    beq @checkLevel
    rts
@checkLevel:
    rep #$30
    .a16
    .i16
    jsl Shop_GetForgeWeapon
    sep #$20
    .a8
    rep #$10
    lda f:eventFlags+176,x
    cmp #$08
    bcs Shop_RefuseForgeMaxed
    cmp f:eventFlags+184,x
    bcs Shop_RefuseForgeNoOrb
    rep #$30
    .a16
    lda a:menuTargeting
    and #$00FF
    asl a
    clc
    adc f:Shop_Data+2
    tax
    lda f:^Shop_Data << 16,x
    sta a:spPrice
    jsr Shop_CheckGold
    cpx #$0000
    bne Shop_RefuseForgeNoGold
    sep #$30
    .a8
    .i8
    ldx a:menuSpellCost
    lda f:eventFlags+176,x
    inc a
    sta f:eventFlags+176,x
    lda #MENU_RESULT_EQUIPMENT
    sta a:menuResultKind
    lda a:ringCharacter
    sta a:menuResultCharacters
    rep #$10
    .i16
    ldx a:ringArgX
    lda f:inventoryHead-$24,x
    inc a
    sta f:inventoryHead-$24,x
    bit #$C0
    beq @pay
    rep #$20
    .a16
    and #$00C0
    pha
    txa
    sec
    sbc #$0054
    tay
    jsl Inventory_GetWeaponId
    sta a:ringSelectedId
    pla
    asl a
    asl a
    sec
    sbc #$0100
    and #$0300
    asl a
    tax
    sep #$20
    .a8
    lda a:ringSelectedId
    sta f:actors+Actor::weapon,x
    jsl Stub_Stats_Recalculate
@pay:
    jsr Shop_SubtractPriceFromGold
    jsr Shop_PlayPaidSound
    sep #$20
    lda #$80
    tsb a:ringResultFlags
    rep #$30
    .a16
    ldx #.loword(ShopMsg_Forge)
    jsr Shop_ShowMessage
    jsl RingMenu_GetSelectedIndex
    sep #$20
    .a8
    sta a:ringSubIndex
    jsr RingMenu_LeaveSpellListAndReopen
    jmp RingMenu_AnimateUntilIdle

; For the forge: inventoryEntry-style offset of the n-th owned weapon type (n = cursor) in
; ringArgX, menuTargeting = its grade, menuSpellCost = its type. Far (RTL). Out: X = A = the
; type, A and X 8-bit whatever the caller had.
Shop_GetForgeWeapon:
    jsl RingMenu_GetSelectedIndex
    rep #$30
    .a16
    .i16
    and #$00FF
    tay
    ldx #$0054
    sep #$20
    .a8
@countOwned:
    lda f:inventoryHead-$24,x
    inx
    cmp #$FF
    beq @countOwned
    dey
    bpl @countOwned
    dex
    stx a:ringArgX
    sep #$30
    .i8
    and #$3F
    sta a:menuTargeting
    txa
    sec
    sbc #$54
    tax
    stx a:menuSpellCost
    rtl

; Shop_GetPrice of item A, then Shop_CheckGold. Out: X = 1 when gold is short, A = the item as entered (16-bit).
Shop_CheckItemPrice:
    rep #$30
    .a16
    .i16
    pha
    jsr Shop_GetPrice
    jsr Shop_CheckGold
    pla
    rts

; Out: X = 1 when the 24-bit gold is below the price on the stack (A), else 0.
Shop_CheckGold:
@price = $01                            ; stack: A at entry
    rep #$30
    .a16
    .i16
    pha
    ldx #$0000
    lda f:gold
    sec
    sbc @price,s
    bcs @done
    sep #$20
    .a8
    lda f:gold+2
    dec a
    cmp #$FF
    bne @done
    inx
@done:
    rep #$30
    .a16
    pla
    rts

; Price of a shop item id (A, 8-bit significant): the 6-byte price group from Shop_Data+4 whose
; first id <= A, then the word of its price table (pointer at group + 4); adjusted by
; Shop_AdjustPrice. Out: A.
Shop_GetPrice:
@entryOffset = $01                      ; stack: (shop id - first id of the group) * 2: offset into the group's price table
    rep #$30
    .a16
    .i16
    and #$00FF
    ldx #.loword(Shop_Data+4)
@findGroup:
    cmp f:ShopPriceGroup::firstId + (^Shop_Data << 16),x
    bcs @readPrice
    inx
    inx
    inx
    inx
    inx
    inx
    bra @findGroup
@readPrice:
    sec
    sbc f:ShopPriceGroup::firstId + (^Shop_Data << 16),x
    asl a
    pha
    lda f:ShopPriceGroup::priceTable + (^Shop_Data << 16),x
    clc
    adc @entryOffset,s
    tax
    pla
    lda f:^Shop_Data << 16,x
    jsl Shop_AdjustPrice
    rts

; Adjusts a price A ($FFFF kept): buying doubles it when shopkeeperType is $99; selling
; gives price / 3 * 2. Out: A and spPrice. Far (RTL).
Shop_AdjustPrice:
    sta a:spPrice
    tay
    .a16
    cmp #$FFFF
    beq @done
    sep #$20
    .a8
    lda a:shopMode
    dec a
    bne @checkSell
    lda #$99
    cmp a:shopkeeperType
    bne @done
    rep #$20
    .a16
    asl a:spPrice
    bra @done
@checkSell:
    sep #$20
    .a8
    dec a
    bne @done
    lda #$03
    jsl Math_Divide
    rep #$20
    .a16
    lda a:RDDIVL
    asl a
    sta a:spPrice
@done:
    rep #$20
    lda a:spPrice
    rtl

; gold -= spPrice (24-bit, no check).
Shop_SubtractPriceFromGold:
@price = $01                            ; stack: spPrice
    rep #$30
    .a16
    .i16
    lda a:spPrice
    pha
    ldx #$0000
    lda f:gold
    sec
    sbc @price,s
    php
    sta f:gold
    plp
    bcs @done
    sep #$20
    .a8
    lda f:gold+2
    dec a
    sta f:gold+2
@done:
    rep #$30
    .a16
    pla
    rts

; gold += spPrice, clamped to 9,999,999.
Shop_AddPriceToGold:
@price = $01                            ; stack: spPrice
    rep #$30
    .a16
    .i16
    lda a:spPrice
    pha
    ldx #$0000
    lda f:gold
    clc
    adc @price,s
    php
    sta f:gold
    plp
    bcc @clampGold
    sep #$20
    .a8
    lda f:gold+2
    inc a
    sta f:gold+2
@clampGold:
    sep #$20
    lda f:gold+2
    cmp #$98
    bcc @done
    bne @setMax
    rep #$20
    .a16
    lda f:gold
    cmp #$967F
    bcc @done
@setMax:
    sep #$20
    .a8
    lda #$98
    sta f:gold+2
    rep #$20
    .a16
    lda #$967F
    sta f:gold
@done:
    rep #$30
    pla
    rts

; Converts shop id A (armour $7B+, items $BA+) to an inventory item and adds it
; (Stub_Inventory_AddItem). Out: A = eventFlags+15 (0 = stored), which is then cleared.
Shop_GiveItem:
    rep #$30
    .a16
    .i16
    and #$00FF
    sec
    sbc #$007B
    cmp #$003F
    bcc @addItem
    sec
    sbc #$003F
    clc
    adc #$0040
@addItem:
    jsl Stub_Inventory_AddItem
    sep #$20
    .a8
    lda f:eventFlags+15
    pha
    lda #$00
    sta f:eventFlags+15
    pla
    rep #$20
    .a16
    and #$00FF
    rts

; Removes one of the sold entry at ringArgX: an item stack loses one (only at count 0 is the
; slot removed); armour is removed, a worn piece first replaced by 21 on its owner
; (Stats_Recalculate). Clears ringResultFlags bit 6, sets irEndOffset = ringArgY + list
; length and falls into Inventory_RemoveEntry. Out: A = 0.
Shop_RemoveSoldItem:
    rep #$30
    .a16
    .i16
    ldy #$000B
    ldx a:ringArgX
    lda f:inventoryHead-$24,x
    cpx #$0048
    bcc @armour
    sep #$20
    .a8
    sec
    sbc #$20
    sta f:inventoryHead-$24,x
    and #$F0
    bne Inventory_ReturnZero
    ldy #$000C
    bra @setEnd
@armour:
    sep #$20
    bit #$C0
    beq @setEnd
    sec
    sbc #$40
    rep #$20
    .a16
    phx
    phy
    and #$00C0
    asl a
    asl a
    asl a
    clc
    adc a:irEquipSlot
    tax
    sep #$20
    .a8
    lda #$15
    sta f:actors+Actor::armor-$60,x
    rep #$20
    .a16
    txa
    and #$0600
    tax
    jsl Stub_Stats_Recalculate
    ply
    plx
@setEnd:
    sep #$20
    .a8
    lda #$40
    trb a:ringResultFlags
    rep #$30
    .a16
    tya
    clc
    adc a:ringArgY
    sta a:irEndOffset

; Removes the inventory byte at X by moving the following ones up to irEndOffset, $FF last;
; falls into Inventory_ReturnZero.
Inventory_RemoveEntry:
    sep #$20
    .a8
    inx
    lda f:inventoryHead-$24,x
    cpx a:irEndOffset
    beq @storeEnd
    sta f:inventoryHead-$25,x
    bra Inventory_RemoveEntry
@storeEnd:
    lda #$FF
    sta f:inventoryHead-$25,x

; Out: A = 0 (16-bit); RTS.
Inventory_ReturnZero:
    rep #$20
    .a16
    lda #$0000
    rts

; Asks "Okay?" and waits: B returns with the zero flag set (yes), Y with it clear (no).
Shop_AskConfirm:
    sep #$20
    .a8
    lda #$40
    tsb a:ringModeFlags
    jsr RingMenu_MarkSelectedEntry
    sep #$20
    lda #$80
    tsb a:ringResultFlags
    rep #$30
    .a16
    .i16
    ldx #.loword(ShopMsg_Confirm)
    jsr Shop_ShowMessageNear
    sep #$20
    .a8
    lda #$80
    trb a:ringResultFlags
@waitButton:
    sep #$20
    lda a:ringPad+1
    cmp #.hibyte(JOY_B)
    beq @finish
    cmp #.hibyte(JOY_Y)
    beq @answerNo
    jsr Shop_NextFrame
    bra @waitButton
@answerNo:
    sep #$20
    lda #$02
    tsb a:ringModeFlags
    jsr Shop_RequestTextRedraw
    sep #$20
    lda #$01
@finish:
    php
    jsr RingMenu_ClearHighlight
    jsr Shop_NextFrame
    sep #$20
    lda #$40
    trb a:ringModeFlags
    plp
    rts

; One frame (RingMenu_NextFrame, the ring animation while a pick is pending). Out: A = ringPad.
Shop_NextFrame:
    jsr RingMenu_NextFrame
    sep #$20
    .a8
    lda #$40
    bit a:ringModeFlags
    beq @readPad
    jsr RingMenu_Animate
@readPad:
    rep #$20
    .a16
    lda a:ringPad
    rts

; Shows message X (bank D9) in the one-line window and waits for the buttons to be
; released and pressed again; then redraws the help line unless ringResultFlags bit 7.
Shop_ShowMessage:
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda #$01
    bit a:dialogueRequests
    beq @showMessage
    phx
    jsl Jump_Dialogue_ResetState
    plx
@showMessage:
    lda #$D9
    sta a:textStreamPtr+2
    stx a:textStreamPtr
    jsl Jump_Dialogue_UpdateSingleLine
    jsl RingMenu_WaitDialogue
@waitRelease:
    rep #$30
    .a16
    jsl RingMenu_WaitDialogue
    jsr Shop_NextFrame
    bit #$CFC0
    bne @waitRelease
@waitPress:
    jsr Shop_NextFrame
    bit #$CFC0
    beq @waitPress
    sep #$20
    .a8
    lda #$80
    bit a:ringResultFlags
    bne Shop_RequestTextRedrawDone

; Requests a help line redraw (ringFlags bit 2) and waits for the dialogue engine.
Shop_RequestTextRedraw:
    .a8
    lda #$04
    tsb a:ringFlags
    jsl RingMenu_WaitDialogue

; Shared RTS.
Shop_RequestTextRedrawDone:
    rts
    ; C0:7EDF-8000: unreachable leftovers (fragments of Shop_RemoveSoldItem / Shop_ShowMessage).
    .incbin "rom/C07EDF.bin"
