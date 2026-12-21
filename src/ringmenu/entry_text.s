; ringmenu/entry_text.s
; D0:D66F-D0:DA60
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export RingMenu_AppendSpellCost, RingMenu_AppendNothing, RingMenu_AppendWeaponAttack
.export RingMenu_AppendArmorDefense, Math_Divide, Text_AppendDigit, Shop_AppendPrice
.export Inventory_GetItemCount, Inventory_GetItemSlot

; Magic ring details: in a spell list first the cost (menuSpellCost); then the MP mark and the
; caster's mp '/' mpMax (actor 1 when ringCharacter is odd, else actor 2) and the end. Falls through
; into RingMenu_AppendNothing (rts).
RingMenu_AppendSpellCost:
    rep #$30
    .a16
    .i16
    lda #$1559
    sta a:ringHelpText+4
    ldx #$19D6
    lda a:ringModeFlags
    and #RING_SPIRIT_SPELLS
    beq @appendMp
    rep #$20
    lda #$1359
    sta a:ringHelpText+4
    lda a:menuSpellCost
    and #$00FF
    jsr Text_AppendSmallNumber
@appendMp:
    rep #$20
    lda #$AAA7
    sta z:$00,x
    inx
    inx
    lda a:ringCharacter
    and #$0001
    beq @character2
    lda f:actors+.sizeof(Actor)+Actor::mp
    jsr Text_AppendNumberAndSeparator
    lda f:actors+.sizeof(Actor)+Actor::mpMax
    bra @appendMax
@character2:
    lda f:actors+2*.sizeof(Actor)+Actor::mp
    jsr Text_AppendNumberAndSeparator
    lda f:actors+2*.sizeof(Actor)+Actor::mpMax
@appendMax:
    jsr Text_AppendNumberAndEnd

; Detail handler of the settings ring: nothing (rts); also the end of RingMenu_AppendSpellCost.
RingMenu_AppendNothing:
    rts

; Weapon ring: attackPower now, arrow, attackPower with the weapon under the cursor (the weapon
; byte is swapped in for RingMenu_RecalculateCharacter and put back; tail-jumps to a final recalculation).
RingMenu_AppendWeaponAttack:
    jsr RingMenu_RecalculateCharacter
    rep #$30
    .a16
    .i16
    lda #$1559
    sta a:ringHelpText+4
    ldx a:ringCharOffset
    lda f:actors+Actor::weapon,x
    pha
    lda f:actors+Actor::attackPower,x
    ldx #$19D6
    jsr Text_AppendNumberAndSeparator
    phx
    jsl RingMenu_GetSelectedIndex
    sep #$30
    .a8
    .i8
    tay
    ldx #$54
@findWeapon:
    lda f:inventoryHead-$24,x
    inx
    cmp #$FF
    beq @findWeapon
    dey
    bpl @findWeapon
    dex
    rep #$10
    .i16
    jsl RingMenu_GetEntryItemId
    ldx a:ringCharOffset
    sep #$20
    sta f:actors+Actor::weapon,x
    jsr RingMenu_RecalculateCharacter
    rep #$20
    .a16
    ldx a:ringCharOffset
    lda f:actors+Actor::attackPower,x
    plx
    jsr Text_AppendNumberAndEnd
    pla
    ldx a:ringCharOffset
    sep #$20
    .a8
    sta f:actors+Actor::weapon,x
    jmp RingMenu_RecalculateCharacter

; Armour rings: defence of the worn piece, arrow, defence of the piece under the cursor, or three
; $BF characters when Equip_CanCharacterUse says ringCharacter cannot wear it; ends through
; Text_AppendNumberAndEnd / Text_AppendEnd (bra).
RingMenu_AppendArmorDefense:
    jsl RingMenu_GetInventoryList
    rep #$30
    .a16
    .i16
    tya
    clc
    adc a:ringCharOffset
    sta a:adArmorIndex
    stx a:adSavedX
    lda #$1559
    sta a:ringHelpText+4
    ldx a:adArmorIndex
    lda f:actors+Actor::armor-$60,x
    jsr Armor_GetDefense
    ldx #$19D6
    jsr Text_AppendNumberAndSeparator
    rep #$30
    phx
    lda #$0000
    jsr RingMenu_GetListPosition
    rep #$30
    and #$00FF
    clc
    adc a:adSavedX
    tax
    lda f:inventoryHead-$24,x
    phx
    php
    ldy a:ringCharacter
    jsl Equip_CanCharacterUse
    plp
    plx
    and #$0001
    beq @cannotWear
    lda f:inventoryHead-$24,x
    jsr Armor_GetDefense
    plx
    bra Text_AppendNumberAndEnd
@cannotWear:
    plx
    rep #$30
    lda #$BFBF
    sta z:$00,x
    sta z:$02,x
    inx
    inx
    inx
    bra Text_AppendEnd

; Appends number A (low byte, Text_AppendSmallNumber), then '/' ($C1) on the magic ring or the
; arrow ($D0, followed by a 0 byte) elsewhere. In/Out: X = text pointer.
; Text_PutCharAndEnd (inside): stores word A at X, X += 1.
Text_AppendNumberAndSeparator:
    rep #$20
    .a16
    and #$00FF
    jsr Text_AppendSmallNumber
    sep #$20
    .a8
    lda a:ringIndex
    cmp #RING_MAGIC
    bne @arrow
    lda #$C1
    sta z:$00,x
    inx
    rep #$20
    .a16
    rts
@arrow:
    rep #$20
    lda #$00D0

Text_PutCharAndEnd:
    sta z:$00,x
    inx
    rts

; Appends number A (low byte) and the end of text (0). Text_AppendEnd (inside): the end only.
Text_AppendNumberAndEnd:
    rep #$20
    .a16
    and #$00FF
    jsr Text_AppendSmallNumber

Text_AppendEnd:
    rep #$20
    .a16
    lda #$0000
    bra Text_PutCharAndEnd

; Appends A in decimal at X: on the magic ring (ringIndex 1) two digits with the leading zero
; kept (0-99), elsewhere three places with leading zeros as blanks ($80) (0-999). Sets ringFlags bit 4.
Text_AppendSmallNumber:
    tay
    sep #$20
    .a8
    lda #$10
    tsb a:ringFlags
    lda a:ringIndex
    cmp #RING_MAGIC
    beq @tens
    lda #$10
    trb a:ringFlags
    lda #$64
    jsr Text_AppendQuotientDigit
@tens:
    sep #$20
    lda #$0A
    jsr Text_AppendQuotientDigit
    lda #$10
    tsb a:ringFlags
    lda a:RDMPYL
    bra Text_AppendDigit

; Hardware division: Out: A (8-bit) = Y / A, Y = remainder. In: A (8-bit) = divisor, Y 16-bit
; dividend. Far (RTL).
Math_Divide:
    sep #$20
    .a8
    sty a:WRDIVL
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    ldy a:RDMPYL
    rtl

; Math_Divide, then appends the quotient digit.
Text_AppendQuotientDigit:
    jsl Math_Divide

; Appends digit A at X: tile $B5 + digit; while ringFlags bit 4 is clear a 0 becomes a blank ($80)
; and the first non-zero digit sets bit 4; a value with bit 7 set is stored as it is. X += 1. Leaves A 8-bit.
Text_AppendDigit:
@digit = $01                            ; stack: A at entry; $80 (a blank) for a leading zero
    sep #$20
    .a8
    pha
    lda #$10
    bit a:ringFlags
    bne @putDigit
    lda @digit,s
    bne @firstDigit
    lda #$80
    sta @digit,s
    bra @putDigit
@firstDigit:
    lda #$10
    tsb a:ringFlags
@putDigit:
    pla
    bit #$80
    bne @store
    clc
    adc #$B5
@store:
    sta z:$00,x
    inx
    rts

; Shop details at ringHelpText+4: in the forge an arrow and the weapon's next level (menuTargeting
; of Shop_GetForgeWeapon + 1; blanks when the entry is disabled); then the price
; (Text_AppendNumber5) and "GP", or nothing when Shop_GetSelectedPrice returns $FFFF.
Shop_AppendPrice:
    rep #$30
    .a16
    .i16
    lda #$1559
    sta a:ringHelpText+4
    ldx #$19D6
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
    ldx #$19DC
@priceDigits:
    rep #$30
    lda #$0000
    sta z:$00,x
    jsr Shop_GetSelectedPriceSafe
    cmp #$FFFF
    beq @done
    jsr Text_AppendNumber5
    rep #$20
    lda #$AAA1
    sta z:$00,x
    lda #$0000
    sta z:$02,x
@done:
    rts

; Appends A (0-65535) at X in five decimal places, leading zeros as blanks ($80, a value 0
; gives five blanks).
Text_AppendNumber5:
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
    jsr Text_AppendPlaceDigit
    lda #$03E8
    jsr Text_AppendPlaceDigit
    lda #$0064
    jsr Text_AppendPlaceDigit
    lda #$000A
    jsr Text_AppendPlaceDigit
    tya
    jmp Text_AppendDigit

; Appends the digit of Y / A (A = place) and leaves the remainder in Y.
Text_AppendPlaceDigit:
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
    jsr Text_AppendDigit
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
    cmp #$05
    beq @haveList
    ldx #$003C
    ldy #$0006
    cmp #$06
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
    ldy #$082C
    ldx #$E000
    lda @wearerFlags,s
    bit #$0040
    jsr Shop_PlaceWearerMarker
    ldx #$E200
    lda @wearerFlags,s
    bit #$0020
    jsr Shop_PlaceWearerMarker
    ldx #$E400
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
    cmp #$0001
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
