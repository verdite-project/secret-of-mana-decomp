; shop/captions.s
; D0:D822-D0:DA60
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Shop_AppendPrice, Inventory_GetItemCount, Inventory_GetItemSlot
.export RingMenu_RecalculateCharacter, Armor_GetDefense

; Shop details at ringHelpText+4: in the forge an arrow and the weapon's next level (menuTargeting
; of Shop_GetForgeWeapon + 1; three $BF characters when the entry is disabled); then the price
; (Shop_AppendNumber5) and "GP", or nothing when Shop_GetSelectedPrice returns $FFFF.
Shop_AppendPrice:
    rep #$30
    .a16
    .i16
    lda #$1559
    sta a:ringHelpText+4
    ldx #.loword(ringHelpText+6)
    sep #$20
    .a8
    lda a:shopMode
    cmp #SHOP_MODE_FORGE
    bne @priceDigits
    rep #$20
    .a16
    lda #$1059
    sta a:ringHelpText+4
    lda #$00D0
    sta a:ringHelpText+6
    lda #$BFBF
    sta a:ringHelpText+7
    sta a:ringHelpText+9
    lda a:ringCursor
    and #$00FF
    asl a
    tax
    lda f:ringEntryFlags,x
    bit #$4000
    bne @appendPrice
    jsl Shop_GetForgeWeapon
    sep #$20
    .a8
    lda a:menuTargeting
    inc a
    clc
    adc #$B5
    sta a:ringHelpText+7
    rep #$30
    .a16
    lda #$8080
    sta a:ringHelpText+8
@appendPrice:
    lda #$1559
    sta a:ringHelpText+10
    ldx #.loword(ringHelpText+12)
@priceDigits:
    rep #$30
    lda #$0000
    sta z:$00,x
    jsr Shop_GetSelectedPriceSafe
    cmp #$FFFF
    beq @done
    jsr Shop_AppendNumber5
    rep #$20
    lda #$AAA1
    sta z:$00,x
    lda #$0000
    sta z:$02,x
@done:
    rts

; Appends A (0-65535) at X in five decimal places, leading zeros as blanks ($80, a value 0
; gives five blanks).
Shop_AppendNumber5:
    rep #$30
    .a16
    .i16
    tay
    sep #$20
    .a8
    lda #$10
    trb a:ringFlags
    rep #$20
    .a16
    lda #$2710
    jsr Shop_AppendPlaceDigit
    lda #$03E8
    jsr Shop_AppendPlaceDigit
    lda #$0064
    jsr Shop_AppendPlaceDigit
    lda #$000A
    jsr Shop_AppendPlaceDigit
    tya
    jmp RingMenu_AppendDigit

; Appends the digit of Y / A (A = place) and leaves the remainder in Y.
Shop_AppendPlaceDigit:
@placeValue = $01                       ; stack: A at entry: 10, 100, ...; then the remainder
    pha
    tya
    .i16
    ldy #$FFFF
@subtractLoop:
    iny
    sec
    sbc @placeValue,s
    bcs @subtractLoop
    clc
    adc @placeValue,s
    sta @placeValue,s
    tya
    ply
    jsr RingMenu_AppendDigit
    rep #$20
    .a16
    rts

; Shop_GetSelectedPrice preserving X, Y and P.
Shop_GetSelectedPriceSafe:
    phx
    phy
    php
    jsr Shop_GetSelectedPrice
    plp
    ply
    plx
    rts

; Price of the entry under the cursor (from the Shop_Data tables, bank D8): forge (shopMode 3):
; upgrade cost of the weapon's level (Shop_GetForgeWeapon), not adjusted; sell: of the inventory
; entry (item or armour of ringIndex 4-6); buy: of the shop item, also marking who can wear it
; (RingMenu_HideMarkerSprites, Shop_ShowWearers). Sell and buy prices go through Shop_AdjustPrice.
; Out: A = price (16-bit).
Shop_GetSelectedPrice:
@groupFirstId = $01                     ; stack: ShopPriceGroup::firstId of the item's group
@itemId = $01                           ; stack: the shop entry's item id
@listOffset = $01                       ; stack: X: offset of the inventory list
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:shopMode
    dec a
    beq @buyPrice
    dec a
    beq @sellPrice
    sep #$20
    jsl Shop_GetForgeWeapon
    lda a:menuTargeting
    rep #$30
    .a16
    and #$00FF
    asl a
    clc
    adc f:Shop_Data+2
    tax
    lda f:^Shop_Data << 16,x
    rts
@sellPrice:
    sep #$20
    .a8
    lda a:ringIndex
    ldx #$0024
    ldy #$0012
    cmp #RING_HEAD
    beq @haveList
    ldx #$0030
    ldy #$000C
    cmp #RING_BODY
    beq @haveList
    ldx #$003C
    ldy #$0006
    cmp #RING_ACCESSORY
    beq @haveList
    ldx #$0048
    ldy #$0000
@haveList:
    jsl RingMenu_GetSelectedIndex
    rep #$20
    .a16
    and #$00FF
    phx
    clc
    adc @listOffset,s
    plx
    tax
    lda f:inventoryHead-$24,x
    and #$003F
    tyx
    cpy #$0000
    bne @armourIndex
    and #$001F
    bra @readPrice
@armourIndex:
    sec
    sbc f:Shop_Data+6,x
    jmp @readPrice
@buyPrice:
    sep #$20
    .a8
    lda a:ringCursor
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:shopListPtr
    tax
    lda f:^Shop_Data << 16,x
    and #$00FF
    pha
    jsl RingMenu_HideMarkerSprites
    ldx #$FFFA
@findGroup:
    inx
    inx
    inx
    inx
    inx
    inx
    lda f:Shop_Data+4,x
    cmp @itemId,s
    beq @showWearers
    bcs @findGroup
@showWearers:
    ply
    pha
    tya
    sec
    sbc @groupFirstId,s
    pha
    phx
    php
    clc
    adc f:Shop_Data+6,x
    jsr Shop_ShowWearers
    plp
    plx
    pla
    ply
@readPrice:
    asl a
    clc
    adc f:Shop_Data+8,x
    tax
    lda f:^Shop_Data << 16,x
    jsl Shop_AdjustPrice
    rts

; Out: A = count (bits 5-7) of item slot A.
Inventory_GetItemCount:
    rep #$20
    .a16
    jsr Inventory_GetItemSlot
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    rts

; Out: A = inventoryItems[A & 15], 16-bit; X = A & 15.
Inventory_GetItemSlot:
    sep #$30
    .a8
    .i8
    and #$0F
    tax
    lda f:inventoryItems,x
    rep #$30
    .a16
    .i16
    and #$00FF
    rts

; Recalculates ringCharacter's stats: Stub_Stats_Recalculate with X = ringCharacter * $200.
RingMenu_RecalculateCharacter:
    rep #$30
    .a16
    .i16
    lda a:ringCharacter
    asl a
    xba
    and #$0600
    tax
    jsl Stub_Stats_Recalculate
    rts

; Out: A = defence (byte 1 of the 10-byte Stats_Armor record) of armour A & $3F. Preserves X.
Armor_GetDefense:
@armorTimes2 = $01                      ; stack: armour * 2: + armour * 8 is the Stats_Armor record offset (10 bytes each)
    rep #$30
    .a16
    .i16
    phx
    and #$003F
    asl a
    pha
    asl a
    asl a
    clc
    adc @armorTimes2,s
    tax
    pla
    lda f:Stats_Armor+1,x
    and #$00FF
    plx
    rts

; Buy shop: shows a marker over each present character that can wear the piece (Armor_GetEquipFlags
; bits 6-4 for actors 0-2), from OAM $082C, at ringCentre - ($0C, 2) spaced 10 apart. In: A = armour
; index, X = Shop_Data group offset; nothing for X < 6 (the item group).
Shop_ShowWearers:
@wearerFlags = $01                      ; stack: Armor_GetEquipFlags: bits 6-4 = who can wear it
    sep #$30
    .a8
    .i8
    cpx #$06
    bcc @done
    jsl Armor_GetEquipFlags
    rep #$30
    .a16
    .i16
    pha
    sep #$20
    .a8
    lda a:ringCentreY
    sec
    sbc #$02
    xba
    lda a:ringCentreX
    sec
    sbc #$0C
    rep #$20
    .a16
    sta a:wearerMarkerPos
    ldy #.loword(oamBuffer)+$2C
    ldx #.loword(actors)
    lda @wearerFlags,s
    bit #$0040
    jsr Shop_PlaceWearerMarker
    ldx #.loword(actors+1*.sizeof(Actor))
    lda @wearerFlags,s
    bit #$0020
    jsr Shop_PlaceWearerMarker
    ldx #.loword(actors+2*.sizeof(Actor))
    lda @wearerFlags,s
    bit #$0010
    jsr Shop_PlaceWearerMarker
    pla
@done:
    rts

; Places a marker (OAM entry at Y) at the position in wearerMarkerPos when the caller's bit test was
; non-zero and actor X is present (byte 0 = 1); Y += 4, wearerMarkerPos x + 10.
Shop_PlaceWearerMarker:
    beq @next
    lda f:$7E0000+Actor::slotState,x
    .a16
    and #$00FF
    cmp #SLOT_ACTIVE
    bne @next
    lda a:wearerMarkerPos
    sta a:$0000,y
@next:
    iny
    iny
    iny
    iny
    lda a:wearerMarkerPos
    clc
    adc #$000A
    sta a:wearerMarkerPos
    rts
