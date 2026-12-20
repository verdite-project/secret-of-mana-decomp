; module_c/module_c_d0d66f.s
; D0:D66F-D0:DEFB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export RingMenu_AppendSpellCost, RingMenu_AppendNothing, RingMenu_AppendWeaponAttack
.export RingMenu_AppendArmorDefense, Math_Divide, Text_AppendDigit, Shop_AppendPrice
.export Inventory_GetItemCount, Inventory_GetItemSlot, Target_FindCandidates, Target_Choose
.export RingMenu_AnimateSwap, Debug_ShowLeaderPosition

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
    and #$0080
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
    cmp #$01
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
    cmp #$01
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
    sep #$20
    .a8
    pha
    lda #$10
    bit a:ringFlags
    bne @putDigit
    lda $01,s
    bne @firstDigit
    lda #$80
    sta $01,s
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
    cmp #$03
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
    pha
    tya
    .i16
    ldy #$FFFF
@subtractLoop:
    iny
    sec
    sbc $01,s
    bcs @subtractLoop
    clc
    adc $01,s
    sta $01,s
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
    lda f:$D80000,x
    rts
@sellPrice:
    sep #$20
    .a8
    lda a:ringIndex
    ldx #$0024
    ldy #$0012
    cmp #$04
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
    adc $01,s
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
    lda f:$D80000,x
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
    cmp $01,s
    beq @showWearers
    bcs @findGroup
@showWearers:
    ply
    pha
    tya
    sec
    sbc $01,s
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
    lda f:$D80000,x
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
    adc $01,s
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
    sta a:ringTemp
    ldy #$082C
    ldx #$E000
    lda $01,s
    bit #$0040
    jsr Shop_PlaceWearerMarker
    ldx #$E200
    lda $01,s
    bit #$0020
    jsr Shop_PlaceWearerMarker
    ldx #$E400
    lda $01,s
    bit #$0010
    jsr Shop_PlaceWearerMarker
    pla
@done:
    rts

; Places a marker (OAM entry at Y) at the position in ringTemp when the caller's bit test was
; non-zero and actor X is present (byte 0 = 1); Y += 4, ringTemp x + 10.
Shop_PlaceWearerMarker:
    beq @next
    lda f:$7E0000,x
    .a16
    and #$00FF
    cmp #$0001
    bne @next
    lda a:ringTemp
    sta a:$0000,y
@next:
    iny
    iny
    iny
    iny
    lda a:ringTemp
    clc
    adc #$000A
    sta a:ringTemp
    rts

; Collects up to three targets into targetCandidates: allies (7E:E000) or enemies (7E:E600,
; menuTargeting bit 7), each through Target_CheckCandidate; targetCandidates+6 = $FFFF
; ('all' allowed, menuTargeting bit 0) or $FFFE. Out: A = targetCount (one target: no
; 'all'). Far (RTL).
Target_FindCandidates:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$FFFF
    lda a:menuTargeting
    bit #$01
    bne @storeAllFlag
    dex
@storeAllFlag:
    stx a:targetCandidates+6
    ldx #$E000
    lda a:menuTargeting
    bpl @collect
    ldx #$E600
@collect:
    rep #$20
    .a16
    stz a:targetCount
    ldy #$1812
    jsr Target_CheckCandidate
    jsr Target_CheckCandidate
    jsr Target_CheckCandidate
    lda a:targetCount
    and #$00FF
    dec a
    bne @done
    pha
    lda #$FFFE
    sta a:targetCandidates+6
    pla
@done:
    inc a
    rtl

; Stores actor X in the candidate slot Y when it is on screen (x 8-$F7, y < $D8), present (byte 0
; = 1) and fits: enemies with typeId bit 7 only with menuTargeting bit 5 and typeId $EA; allies with
; menuTargeting bit 6 only actor 0 while weaponGrades+1 bits 6-7 = 1; item 4 needs a status bit of
; $73FC, item 5 and spell $21 need status bit 15 (dead); all others must not have it (typeId $54
; and $55 always pass). Counts targetCount. X += $200, Y += 2.
Target_CheckCandidate:
    rep #$30
    .a16
    .i16
    phx
    lda #$0000
    sta a:$0000,y
    lda f:$7E0000+Actor::screenX,x
    cmp #$0008
    bcc @toReject
    cmp #$00F8
    bcs @toReject
    lda f:$7E0000+Actor::screenY,x
    cmp #$00D8
    bcs @toReject
    sep #$20
    .a8
    lda f:$7E0000,x
    dec a
    bne @toReject
    cpx #$E600
    bcc @ally
    lda a:menuTargeting
    bpl @checkMagicLock
    lda f:$7E0000+Actor::typeId,x
    bpl @checkAlive
@checkMagicLock:
    lda #$20
    bit a:menuTargeting
    beq @toReject
    lda f:$7E0000+Actor::typeId,x
    cmp #$EA
    beq @accept
@toReject:
    bra @next
@ally:
    lda #$40
    bit a:menuTargeting
    beq @checkUse
    cpx #$E000
    bne @next
    lda f:weaponGrades+1
    and #$C0
    cmp #$40
    bne @next
@checkUse:
    lda a:ringIndex
    bne @magicRing
    lda a:menuResultId
    cmp #$04
    beq @checkCurable
    cmp #$05
    bra @checkRevive
@checkCurable:
    rep #$20
    .a16
    lda f:$7E0000+Actor::status,x
    bit #$73FC
    beq @next
    sep #$20
    .a8
    bra @accept
@magicRing:
    dec a
    bne @checkAlive
    lda a:ringSelectedId
    cmp #$21
@checkRevive:
    bne @checkAlive
    lda f:$7E0000+Actor::status+1,x
    bpl @next
    bra @accept
@checkAlive:
    lda f:$7E0000+Actor::typeId,x
    cmp #$54
    beq @accept
    cmp #$55
    beq @accept
    lda f:$7E0000+Actor::status+1,x
    bmi @next
@accept:
    inc a:targetCount
    rep #$20
    .a16
    txa
    sta a:$0000,y
@next:
    rep #$20
    iny
    iny
    pla
    clc
    adc #$0200
    tax
    rts

; Lets the player choose among targetCandidates (Left/Up and Right/Down move, B confirms,
; Y cancels and reopens the ring, RingMenu_ReopenFar). Starts on ringCharacter's slot for ally
; targeting, else the first non-empty slot; waits for B to be released first; ringModeFlags bit 5
; while choosing. Out: targetCursor = address of the chosen slot; zero flag set = confirmed (A = 0),
; clear = cancelled (A not kept). Far (RTL). Target_WaitRelease (inside) waits for the pad to be
; released, then continues the choose loop.
Target_Choose:
    jsl RingMenu_SoundConfirm
    jsl RingMenu_HideSprites
    sep #$30
    .a8
    .i8
    lda a:menuTargeting
    bmi @firstCandidate
    lda a:ringCharacter
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda a:targetCandidates,x
    php
    txa
    clc
    adc #$1812
    plp
    bne @storeCursor
@firstCandidate:
    rep #$30
    lda #$1812
    ldx a:targetCandidates
    bne @storeCursor
    lda #$1814
    ldx a:targetCandidates+2
    bne @storeCursor
    lda #$1816
@storeCursor:
    sta a:targetCursor
    sta a:ringArgX
    stz a:ringArgY
    jsr Target_MoveCursor
    sep #$20
    .a8
    lda #$20
    tsb a:ringModeFlags
    lda #$04
    tsb a:ringFlags
@frameLoop:
    jsl RingMenu_NextFrameFar
    jsr Target_DrawCursors
    rep #$20
    .a16
    lda a:ringPad
    bmi @frameLoop

Target_ChooseLoop:
    jsl RingMenu_NextFrameFar
    jsr Target_DrawCursors
    sep #$20
    .a8
    lda a:ringPad+1
    bit #$40
    bne @finish
    bit #$80
    beq @checkMove
    lda #$00
@finish:
    pha
    lda #$20
    trb a:ringModeFlags
    pla
    rep #$20
    .a16
    bit #$0040
    beq @done
    php
    jsl RingMenu_ReopenFar
    plp
@done:
    rtl
@checkMove:
    sep #$20
    .a8
    lda a:ringPad+1
    .i16
    ldx #$FFFE
    bit #$0A
    bne @move
    ldx #$0002
    bit #$05
    beq Target_WaitReleaseDone
@move:
    jsl RingMenu_SoundCursor
    lda #$04
    tsb a:ringFlags
    stx a:ringArgY
    jsr Target_MoveCursor

Target_WaitRelease:
    jsl RingMenu_NextFrameFar
    jsr Target_DrawCursors
    sep #$20
    .a8
    lda a:ringPad+1
    and #$8F
    bne Target_WaitRelease

Target_WaitReleaseDone:
    bra Target_ChooseLoop

; Moves targetCursor by ringArgY (+2 / -2) to the next non-empty slot, wrapping over the three
; candidates and the 'all' slot ($FFFE there is skipped), then falls through into Target_DrawCursors.
; When the search comes back to ringArgX it jumps into Target_WaitRelease (Target_Choose's loop)
; instead of returning.
Target_MoveCursor:
    rep #$30
    .a16
    .i16
    lda a:ringArgY
    clc
    adc a:targetCursor
    ldx #$1812
    cmp #$181A
    bcs @storeCursor
    tax
    cmp #$1812
    bcs @storeCursor
    ldx #$1818
@storeCursor:
    stx a:targetCursor
    lda z:$00,x
    bne @checkAllSlot
    lda a:targetCursor
    cmp a:ringArgX
    beq Target_WaitRelease
    bra Target_MoveCursor
@checkAllSlot:
    cmp #$FFFE
    beq Target_MoveCursor

; Draws the target cursor: on the chosen actor, or blinking on every candidate for 'all'.
Target_DrawCursors:
    .a16
    lda #$082C
    sta a:ringOamPtr
    jsl RingMenu_HideMarkerSprites
    ldx a:targetCursor
    lda z:$00,x
    inc a
    bne @drawOne
    lda a:targetBlink
    inc a
    cmp #$0002
    bcc @storeBlink
    lda #$0000
@storeBlink:
    sta a:targetBlink
    beq @done
    .i16
    ldx #$1812
    jsr Target_DrawCursor
    jsr Target_DrawCursor
@drawOne:
    jsr Target_DrawCursor
@done:
    rts

; Draws the cursor sprite over actor X (left of it near the right edge, flipped).
Target_DrawCursor:
    phx
    lda z:$00,x
    beq @next
    tax
    sep #$20
    .a8
    lda f:$7E0000+Actor::screenY,x
    sec
    sbc #$16
    sec
    sbc f:$7E0000+Actor::height,x
    xba
    .i16
    ldy #$0120
    lda f:$7E0000+Actor::screenX,x
    clc
    adc #$04
    cmp #$F0
    bcc @writeSprite
    sec
    sbc #$18
    ldy #$4120
@writeSprite:
    rep #$20
    .a16
    ldx a:ringOamPtr
    sta z:$00,x
    inx
    inx
    lda #$0001
    jsl RingMenu_GetSpriteAttrFar
    sta z:$00,x
    tya
    clc
    adc z:$00,x
    sta z:$00,x
    inx
    inx
    stx a:ringOamPtr
@next:
    plx
    inx
    inx
    rts

; Equipment swap between two characters: when a swap was done (ringResultFlags bit 5 with
; result 2) flies the two icons from one character to the other. Far (RTL).
RingMenu_AnimateSwap:
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:menuResultKind
    cmp #$02
    bne @done
    lda #$20
    bit a:ringResultFlags
    beq @done
    jsr RingMenu_SetupSwapFlights
    jsl RingMenu_SoundSwapStart
@frameLoop:
    jsl RingMenu_NextFrameFar
    jsr RingMenu_StepSwapFlights
    sep #$30
    .i8
    lda a:ringRunning
    beq @frameLoop
    jsl RingMenu_WaitFrameFar
    jsl RingMenu_SoundSwapEnd
@done:
    plp
    rtl

; Sets up the two flights (swapFlightA / B): start over each character (esPickedOwner,
; esCursorOwner), x and y velocity towards the other, OAM entry of the picked entry
; (pickedCursor) and of the cursor entry; falls through into RingMenu_SetFlightSprite. ringRunning = 0.
RingMenu_SetupSwapFlights:
    rep #$30
    .a16
    .i16
    stz a:ringRunning
    sep #$20
    .a8
    ldx a:esPickedOwner
    ldy #$1832
    jsr RingMenu_SetFlightStart
    ldx a:esCursorOwner
    ldy #$1842
    jsr RingMenu_SetFlightStart
    ldx #$1832
    lda a:swapFlightB
    sta a:ringTemp+1
    lda a:swapFlightA
    jsr RingMenu_SetFlightVelocity
    ldx #$1836
    lda a:swapFlightB+1
    sta a:ringTemp+1
    lda a:swapFlightA+1
    jsr RingMenu_SetFlightVelocity
    rep #$30
    .a16
    ldx #$1832
    lda a:pickedCursor
    jsr RingMenu_SetFlightSprite
    ldx #$1842
    lda a:ringCursor

; OAM entry of flight X: SwapFlight::oamEntry = $0848 + 4 * A (entry index, low byte).
RingMenu_SetFlightSprite:
    .a16
    and #$00FF
    asl a
    asl a
    clc
    adc #$0848
    sta z:SwapFlight::oamEntry,x
    rts

; Velocity of a flight on one axis: X = flight (velX) or flight + 4 (velY); A = own coordinate,
; ringTemp+1 = the partner's. Velocity = distance * 256 / $33 (8.8, signed, toward the partner),
; the partner (X + $10) gets the negative; both fraction bytes cleared. Entered with A 8-bit; P restored.
RingMenu_SetFlightVelocity:
    sep #$20
    .a8
    php
    sta a:ringTemp
    .i16
    ldy #$FFFF
    sec
    sbc a:ringTemp+1
    bcs @divide
    lda a:ringTemp+1
    sec
    sbc a:ringTemp
    ldy #$0001
@divide:
    rep #$20
    .a16
    xba
    and #$FF00
    phy
    tay
    php
    sep #$20
    .a8
    lda #$33
    jsl Math_Divide
    rep #$20
    .a16
    lda a:RDDIVL
    plp
    ply
    cpy #$FFFF
    bne @storeVelocity
    eor #$FFFF
    inc a
@storeVelocity:
    sta z:$04,x
    eor #$FFFF
    inc a
    sta z:$14,x
    lda #$0000
    sta z:$06,x
    sta z:$16,x
    plp
    rts

; Start of a flight over the actor at X: x = screenX - 8, y = screenY - $18, vertical speed $50.
RingMenu_SetFlightStart:
    sep #$20
    .a8
    lda f:actors+Actor::screenX,x
    sec
    sbc #$08
    sta a:SwapFlight::posX,y
    lda f:actors+Actor::screenY,x
    sec
    sbc #$18
    sta a:SwapFlight::posY,y
    lda #$00
    sta a:SwapFlight::height,y
    lda #$50
    sta a:SwapFlight::liftSpeed,y
    rts

; One frame of both flights: RingMenu_StepFlight for swapFlightA, then falls through into it for
; swapFlightB.
RingMenu_StepSwapFlights:
    rep #$30
    .a16
    .i16
    ldx #$1832
    jsr RingMenu_StepFlight
    rep #$30
    ldx #$1842

; Moves flight X one frame: liftSpeed falls by 3, height += liftSpeed / 8 (signed); posX / posY
; step by velX / velY (8.8) and the OAM entry gets (posX, posY - height; y $E8 when $F0 or more).
; When height wraps to $E8 or more (the arc is back down) the sprite is hidden (y = $E8) and
; ringRunning is incremented.
RingMenu_StepFlight:
    lda z:SwapFlight::oamEntry,x
    tay
    sep #$20
    .a8
    lda z:SwapFlight::liftSpeed,x
    sec
    sbc #$03
    sta z:SwapFlight::liftSpeed,x
    lsr a
    lsr a
    lsr a
    bit #$10
    beq @addLift
    ora #$E0
@addLift:
    clc
    adc z:SwapFlight::height,x
    sta z:SwapFlight::height,x
    cmp #$E8
    bcs @offScreen
    eor #$FF
    inc a
    pha
    rep #$20
    .a16
    lda z:SwapFlight::fracY,x
    clc
    adc z:SwapFlight::velY,x
    sep #$20
    .a8
    sta z:SwapFlight::fracY,x
    xba
    clc
    adc z:SwapFlight::posY,x
    sta z:SwapFlight::posY,x
    clc
    adc $01,s
    sta $01,s
    pla
    cmp #$F0
    bcc @clampY
    lda #$E8
@clampY:
    xba
    rep #$20
    .a16
    and #$FF00
    pha
    lda z:SwapFlight::fracX,x
    clc
    adc z:SwapFlight::velX,x
    sep #$20
    .a8
    sta z:SwapFlight::fracX,x
    xba
    clc
    adc z:SwapFlight::posX,x
    sta z:SwapFlight::posX,x
    rep #$20
    .a16
    and #$00FF
    ora $01,s
    sta a:OamEntry::posX,y
    pla
    rts
@offScreen:
    sep #$20
    .a8
    inc a:ringRunning
    lda #$E8
    sta a:OamEntry::posY,y
    rts

; When event flag $F5 is set, shows the leader's (actor 0) xPos and yPos bits 4-11 as hex digits
; (two per coordinate): one 16x16 sprite at OAM entry 127 (x $10, y $B0, tile $50) whose four tiles
; are drawn from Gfx_DebugHexFont into VRAM $7500/$7510/$7600/$7610; waits a frame. Far (RTL).
Debug_ShowLeaderPosition:
    rep #$30
    .a16
    .i16
    lda f:eventFlags+245
    and #$00FF
    beq @done
    lda #$B010
    sta a:oamBuffer+508
    lda #$3350
    sta a:oamBuffer+510
    lda f:actors+Actor::xPos
    jsr Debug_SplitCoordinate
    sep #$30
    .a8
    .i8
    sta a:ringEntryWords
    sty a:ringEntryWords+1
    rep #$30
    .a16
    .i16
    lda f:actors+Actor::yPos
    jsr Debug_SplitCoordinate
    sep #$30
    .a8
    .i8
    sta a:ringEntryWords+2
    sty a:ringEntryWords+3
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$7500
    jsr Debug_UploadHexDigit
    lda #$7510
    jsr Debug_UploadHexDigit
    lda #$7600
    jsr Debug_UploadHexDigit
    lda #$7610
    jsr Debug_UploadHexDigit
    jsl RingMenu_WaitFrameFar
@done:
    rtl

; Uploads the hex digit of nibble ringEntryWords[X] (low nibble) to VRAM word address A: builds a
; 4bpp tile in savedIconPalettes (plane 0 = $FF, planes 1-3 = the font row: colour 15 on 1) and DMAs
; its 32 bytes by channel 5. X += 1.
Debug_UploadHexDigit:
    phx
    pha
    lda a:ringEntryWords,x
    .a16
    and #$000F
    asl a
    asl a
    asl a
    tax
    .i16
    ldy #$0000
@copyRows:
    phx
    sep #$20
    .a8
    lda f:Gfx_DebugHexFont,x
    tyx
    sta f:savedIconPalettes+1,x
    sta f:savedIconPalettes+16,x
    sta f:savedIconPalettes+17,x
    lda #$FF
    sta f:savedIconPalettes,x
    rep #$20
    .a16
    plx
    inx
    iny
    iny
    cpy #$0010
    bne @copyRows
    pla
    sep #$10
    .i8
    sta a:VMADDL
    ldx #$01
    stx a:DMAP5
    ldx #$18
    stx a:BBAD5
    lda #$8100
    sta a:A1TL5
    ldx #$7E
    stx a:A1B5
    lda #$0020
    sta a:DASL5
    ldx #$20
    stx a:MDMAEN
    rep #$30
    .i16
    plx
    inx
    rts

; Out: Y = A >> 4, A = A with its bytes swapped.
Debug_SplitCoordinate:
    rep #$30
    .a16
    .i16
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    tay
    pla
    xba
    rts
    .byte $30, $48, $4A, $4A, $4A, $4A, $A8, $68, $EB, $60, $4A, $4A, $A8, $68, $EB
