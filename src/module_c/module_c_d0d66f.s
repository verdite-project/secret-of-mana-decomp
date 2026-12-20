; module_c/module_c_d0d66f.s
; D0:D66F-D0:DEFB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export RingMenu_AppendSpellCost, RingMenu_AppendNothing, RingMenu_AppendWeaponAttack
.export RingMenu_AppendArmorDefense, Math_Divide, Text_AppendDigit, Shop_AppendPrice
.export Inventory_GetItemCount, Inventory_GetItemSlot, Target_FindCandidates, Target_Choose
.export RingMenu_AnimateSwap, Debug_ShowLeaderPosition

; Spell list: "MP cost / mp"; spirit ring: "MP mp / max" of the caster (actor 1 or 2).
RingMenu_AppendSpellCost:
    rep #$30
    .a16
    .i16
    lda #$1559
    sta a:ringHelpText+4
    ldx #$19D6
    lda a:ringModeFlags
    and #$0080
    beq @loc_D0D693
    rep #$20
    lda #$1359
    sta a:ringHelpText+4
    lda a:menuSpellCost
    and #$00FF
    jsr Text_AppendSmallNumber
@loc_D0D693:
    rep #$20
    lda #$AAA7
    sta z:$00,x
    inx
    inx
    lda a:ringCharacter
    and #$0001
    beq @loc_D0D6B1
    lda f:actors+.sizeof(Actor)+Actor::mp
    jsr Text_AppendNumberAndSeparator
    lda f:actors+.sizeof(Actor)+Actor::mpMax
    bra @loc_D0D6BC
@loc_D0D6B1:
    lda f:actors+2*.sizeof(Actor)+Actor::mp
    jsr Text_AppendNumberAndSeparator
    lda f:actors+2*.sizeof(Actor)+Actor::mpMax
@loc_D0D6BC:
    jsr Text_AppendNumberAndEnd

RingMenu_AppendNothing:
    rts

; Weapon ring: attackPower now -> attackPower with the weapon under the cursor (the
; weapon is put in for a Stats_Recalculate and put back).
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
@loc_D0D6E7:
    lda f:inventoryHead-$24,x
    inx
    cmp #$FF
    beq @loc_D0D6E7
    dey
    bpl @loc_D0D6E7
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

; Armour rings: defence of the worn piece -> defence of the piece under the cursor, or
; ".." when the character cannot wear it.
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
    beq @loc_D0D778
    lda f:inventoryHead-$24,x
    jsr Armor_GetDefense
    plx
    bra Text_AppendNumberAndEnd
@loc_D0D778:
    plx
    rep #$30
    lda #$BFBF
    sta z:$00,x
    sta z:$02,x
    inx
    inx
    inx
    bra loc_D0D7B1

; Appends number A, then '/' on the magic ring or the arrow elsewhere.
Text_AppendNumberAndSeparator:
    rep #$20
    .a16
    and #$00FF
    jsr Text_AppendSmallNumber
    sep #$20
    .a8
    lda a:ringIndex
    cmp #$01
    bne @loc_D0D7A0
    lda #$C1
    sta z:$00,x
    inx
    rep #$20
    .a16
    rts
@loc_D0D7A0:
    rep #$20
    lda #$00D0

loc_D0D7A5:
    sta z:$00,x
    inx
    rts

; Appends number A and the end of text.
Text_AppendNumberAndEnd:
    rep #$20
    .a16
    and #$00FF
    jsr Text_AppendSmallNumber

loc_D0D7B1:
    rep #$20
    .a16
    lda #$0000
    bra loc_D0D7A5

; Appends A (0-999 on the magic ring, else 0-99) in decimal without leading zeros.
Text_AppendSmallNumber:
    tay
    sep #$20
    .a8
    lda #$10
    tsb a:ringFlags
    lda a:ringIndex
    cmp #$01
    beq @loc_D0D7D1
    lda #$10
    trb a:ringFlags
    lda #$64
    jsr Text_AppendQuotientDigit
@loc_D0D7D1:
    sep #$20
    lda #$0A
    jsr Text_AppendQuotientDigit
    lda #$10
    tsb a:ringFlags
    lda a:RDMPYL
    bra Text_AppendDigit

; Hardware division: Out: A = Y / A, Y = remainder (Y 16-bit dividend). Far (RTL).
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

; Appends digit A at X (zero suppressed until ringFlags bit 4; bit 7 = literal byte). X += 1.
Text_AppendDigit:
    sep #$20
    .a8
    pha
    lda #$10
    bit a:ringFlags
    bne @loc_D0D816
    lda $01,s
    bne @loc_D0D811
    lda #$80
    sta $01,s
    bra @loc_D0D816
@loc_D0D811:
    lda #$10
    tsb a:ringFlags
@loc_D0D816:
    pla
    bit #$80
    bne @loc_D0D81E
    clc
    adc #$B5
@loc_D0D81E:
    sta z:$00,x
    inx
    rts

; Shop details: forge "Lv n" of the weapon, then the price in decimal and "GP".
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
    bne @loc_D0D87F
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
    bne @loc_D0D876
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
@loc_D0D876:
    lda #$1559
    sta a:ringHelpText+10
    ldx #$19DC
@loc_D0D87F:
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

; Appends A (0-65535) in five decimal places without leading zeros.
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

; Appends the digit of Y / place (place on the stack) and leaves the remainder in Y.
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

; Price of the entry under the cursor: forge: upgrade cost of its level; sell: of the
; inventory entry; buy: of the shop item (also marks who can wear it, Shop_ShowWearers).
Shop_GetSelectedPrice:
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:shopMode
    dec a
    beq @loc_D0D961
    dec a
    beq @loc_D0D90F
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
@loc_D0D90F:
    sep #$20
    .a8
    lda a:ringIndex
    ldx #$0024
    ldy #$0012
    cmp #$04
    beq @loc_D0D938
    ldx #$0030
    ldy #$000C
    cmp #$05
    beq @loc_D0D938
    ldx #$003C
    ldy #$0006
    cmp #$06
    beq @loc_D0D938
    ldx #$0048
    ldy #$0000
@loc_D0D938:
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
    bne @loc_D0D959
    and #$001F
    bra @loc_D0D9A4
@loc_D0D959:
    sec
    sbc f:Shop_Data+6,x
    jmp @loc_D0D9A4
@loc_D0D961:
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
@loc_D0D97F:
    inx
    inx
    inx
    inx
    inx
    inx
    lda f:Shop_Data+4,x
    cmp $01,s
    beq @loc_D0D98F
    bcs @loc_D0D97F
@loc_D0D98F:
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
@loc_D0D9A4:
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

; Out: A = inventoryItems[A & 15], 16-bit.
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

; Stats_Recalculate (C0:0036) for ringCharacter.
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

; Out: A = defense (byte 1) of armour A & $3F. Preserves X.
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

; Buy shop, armour: shows a marker over each present character that can wear the piece
; (Armor_GetEquipFlags bits 6-4 for actors 0-2).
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

; Places a marker (OAM at Y) at 7E:1820 when the test before was true and actor X is
; present; Y += 4, marker x + 10.
Shop_PlaceWearerMarker:
    beq @loc_D0DA51
    lda f:$7E0000,x
    .a16
    and #$00FF
    cmp #$0001
    bne @loc_D0DA51
    lda a:ringTemp
    sta a:$0000,y
@loc_D0DA51:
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
    bne @loc_D0DA6F
    dex
@loc_D0DA6F:
    stx a:targetCandidates+6
    ldx #$E000
    lda a:menuTargeting
    bpl @loc_D0DA7D
    ldx #$E600
@loc_D0DA7D:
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
    bne @loc_D0DA9F
    pha
    lda #$FFFE
    sta a:targetCandidates+6
    pla
@loc_D0DA9F:
    inc a
    rtl

; Stores actor X in the candidate slot Y when it is on screen (x 8-$F7, y < $D8), present
; (byte 0 = 1) and fits the item / spell (status tests per item and spell); X += $200, Y += 2.
Target_CheckCandidate:
    rep #$30
    .a16
    .i16
    phx
    lda #$0000
    sta a:$0000,y
    lda f:$7E0000+Actor::screenX,x
    cmp #$0008
    bcc @loc_D0DAE9
    cmp #$00F8
    bcs @loc_D0DAE9
    lda f:$7E0000+Actor::screenY,x
    cmp #$00D8
    bcs @loc_D0DAE9
    sep #$20
    .a8
    lda f:$7E0000,x
    dec a
    bne @loc_D0DAE9
    cpx #$E600
    bcc @loc_D0DAEB
    lda a:menuTargeting
    bpl @loc_D0DADA
    lda f:$7E0000+Actor::typeId,x
    bpl @loc_D0DB32
@loc_D0DADA:
    lda #$20
    bit a:menuTargeting
    beq @loc_D0DAE9
    lda f:$7E0000+Actor::typeId,x
    cmp #$EA
    beq @loc_D0DB44
@loc_D0DAE9:
    bra @loc_D0DB4D
@loc_D0DAEB:
    lda #$40
    bit a:menuTargeting
    beq @loc_D0DB01
    cpx #$E000
    bne @loc_D0DB4D
    lda f:weaponGrades+1
    and #$C0
    cmp #$40
    bne @loc_D0DB4D
@loc_D0DB01:
    lda a:ringIndex
    bne @loc_D0DB20
    lda a:menuResultId
    cmp #$04
    beq @loc_D0DB11
    cmp #$05
    bra @loc_D0DB28
@loc_D0DB11:
    rep #$20
    .a16
    lda f:$7E0000+Actor::status,x
    bit #$73FC
    beq @loc_D0DB4D
    sep #$20
    .a8
    bra @loc_D0DB44
@loc_D0DB20:
    dec a
    bne @loc_D0DB32
    lda a:ringSelectedId
    cmp #$21
@loc_D0DB28:
    bne @loc_D0DB32
    lda f:$7E0000+Actor::status+1,x
    bpl @loc_D0DB4D
    bra @loc_D0DB44
@loc_D0DB32:
    lda f:$7E0000+Actor::typeId,x
    cmp #$54
    beq @loc_D0DB44
    cmp #$55
    beq @loc_D0DB44
    lda f:$7E0000+Actor::status+1,x
    bmi @loc_D0DB4D
@loc_D0DB44:
    inc a:targetCount
    rep #$20
    .a16
    txa
    sta a:$0000,y
@loc_D0DB4D:
    rep #$20
    iny
    iny
    pla
    clc
    adc #$0200
    tax
    rts

; Lets the player choose among targetCandidates (Left/Up and Right/Down move, B confirms,
; Y cancels and reopens the ring). Out: 7E:1822 = chosen candidate slot; A bit 6 set when
; cancelled (zero flag clear). Far (RTL).
Target_Choose:
    jsl RingMenu_SoundConfirm
    jsl RingMenu_HideSprites
    sep #$30
    .a8
    .i8
    lda a:menuTargeting
    bmi @loc_D0DB7A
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
    bne @loc_D0DB8F
@loc_D0DB7A:
    rep #$30
    lda #$1812
    ldx a:targetCandidates
    bne @loc_D0DB8F
    lda #$1814
    ldx a:targetCandidates+2
    bne @loc_D0DB8F
    lda #$1816
@loc_D0DB8F:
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
    bne @loc_D0DBCB
    bit #$80
    beq @loc_D0DBE0
    lda #$00
@loc_D0DBCB:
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
@loc_D0DBE0:
    sep #$20
    .a8
    lda a:ringPad+1
    .i16
    ldx #$FFFE
    bit #$0A
    bne @loc_D0DBF3
    ldx #$0002
    bit #$05
    beq loc_D0DC12
@loc_D0DBF3:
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

loc_D0DC12:
    bra Target_ChooseLoop

; Moves the target cursor by 7E:1840 (+2 / -2) to the next non-empty candidate (wrapping).
Target_MoveCursor:
    rep #$30
    .a16
    .i16
    lda a:ringArgY
    clc
    adc a:targetCursor
    ldx #$1812
    cmp #$181A
    bcs @loc_D0DC2E
    tax
    cmp #$1812
    bcs @loc_D0DC2E
    ldx #$1818
@loc_D0DC2E:
    stx a:targetCursor
    lda z:$00,x
    bne @loc_D0DC3F
    lda a:targetCursor
    cmp a:ringArgX
    beq Target_WaitRelease
    bra Target_MoveCursor
@loc_D0DC3F:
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
    bne @loc_D0DC70
    lda a:targetBlink
    inc a
    cmp #$0002
    bcc @loc_D0DC62
    lda #$0000
@loc_D0DC62:
    sta a:targetBlink
    beq @done
    .i16
    ldx #$1812
    jsr Target_DrawCursor
    jsr Target_DrawCursor
@loc_D0DC70:
    jsr Target_DrawCursor
@done:
    rts

; Draws the cursor sprite over actor X (left of it near the right edge, flipped).
Target_DrawCursor:
    phx
    lda z:$00,x
    beq @loc_D0DCBA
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
    bcc @loc_D0DC9D
    sec
    sbc #$18
    ldy #$4120
@loc_D0DC9D:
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
@loc_D0DCBA:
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

; Sets up the two flights (swapFlightA / B): start over each character, velocity towards
; the other, sprite of the picked entry and of the cursor entry.
RingMenu_SetupSwapFlights:
    rep #$30
    .a16
    .i16
    stz a:ringRunning
    sep #$20
    .a8
    ldx a:swapFlightB+13
    ldy #$1832
    jsr RingMenu_SetFlightStart
    ldx a:swapFlightB+15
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

; markerOam-style OAM pointer of a flight: $0848 + 4 * entry.
RingMenu_SetFlightSprite:
    .a16
    and #$00FF
    asl a
    asl a
    clc
    adc #$0848
    sta z:SwapFlight::oamEntry,x
    rts

; Horizontal velocity of a flight: (distance << 8) / $33, signed; the partner gets the
; negative.
RingMenu_SetFlightVelocity:
    sep #$20
    .a8
    php
    sta a:ringTemp
    .i16
    ldy #$FFFF
    sec
    sbc a:ringTemp+1
    bcs @loc_D0DD5D
    lda a:ringTemp+1
    sec
    sbc a:ringTemp
    ldy #$0001
@loc_D0DD5D:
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
    bne @loc_D0DD7E
    eor #$FFFF
    inc a
@loc_D0DD7E:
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

; One frame of both flights.
RingMenu_StepSwapFlights:
    rep #$30
    .a16
    .i16
    ldx #$1832
    jsr RingMenu_StepFlight
    rep #$30
    ldx #$1842

; Moves one flight (vertical speed falling by 3 a frame) and writes its OAM entry; when it
; leaves the screen increments ringRunning.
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
    beq @loc_D0DDD2
    ora #$E0
@loc_D0DDD2:
    clc
    adc z:SwapFlight::height,x
    sta z:SwapFlight::height,x
    cmp #$E8
    bcs @loc_D0DE1E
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
    bcc @loc_D0DDFC
    lda #$E8
@loc_D0DDFC:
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
@loc_D0DE1E:
    sep #$20
    .a8
    inc a:ringRunning
    lda #$E8
    sta a:OamEntry::posY,y
    rts

; When event flag $F5 is set, shows the leader's xPos and yPos (actor 0) as hex digits:
; two sprites at OAM 127, digit tiles from D9:FF08 uploaded to VRAM $7500-$761F. Far (RTL).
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

; Uploads the 8x8 hex digit of nibble 7E:1880 + X to VRAM word address A.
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
    lda f:data_D9FF08,x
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
