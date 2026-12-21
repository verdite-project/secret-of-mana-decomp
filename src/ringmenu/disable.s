; ringmenu/disable.s
; D9:FC00-D9:FE12
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D9"

.export RingMenu_PolarToScreen, Inventory_HasEntries, RingMenu_DisableEntriesFar

; Polar to screen: polarAngle (0-$3FF, quadrant in bits 8-9) and polarRadius around
; polarX / polarY (angle 0 = straight up, clockwise). Out: A = y, Y = x; polarX is overwritten
; with x. Far (RTL), 16-bit.
RingMenu_PolarToScreen:
    rep #$30
    .a16
    .i16
    lda a:polarAngle
    and #$03FF
    pha
    and #$00FF
    tay
    pla
    xba
    and #$00FF
    bne @quadrant1
    jsr RingMenu_SineTerm
    jsr RingMenu_AddToX
    jsr RingMenu_CosineTerm
    bra @negateY
@quadrant1:
    dec a
    bne @quadrant2
    jsr RingMenu_CosineTerm
    jsr RingMenu_AddToX
    jsr RingMenu_SineTerm
    bra @addCentre
@quadrant2:
    dec a
    bne @quadrant3
    jsr RingMenu_SineTerm
    jsr RingMenu_SubtractFromX
    jsr RingMenu_CosineTerm
    bra @addCentre
@quadrant3:
    jsr RingMenu_CosineTerm
    jsr RingMenu_SubtractFromX
    jsr RingMenu_SineTerm
@negateY:
    eor #$FFFF
    inc a
@addCentre:
    clc
    adc a:polarY
    ldy a:polarX
    rtl

; polarX -= A (negates A, then falls through into RingMenu_AddToX).
RingMenu_SubtractFromX:
    .a16
    eor #$FFFF
    inc a

; polarX += A.
RingMenu_AddToX:
    clc
    adc a:polarX
    sta a:polarX
    rts

; Radius * sine of (256 - Y) (the cosine term); the full radius at Y = 0.
RingMenu_CosineTerm:
    tya
    .a16
    ora #$0000
    beq @fullRadius
    eor #$FFFF
    inc a
    and #$00FF
    tax
    bra RingMenu_SineTermAt
@fullRadius:
    lda a:polarRadius
    and #$00FF
    rts

; Out: A = Math_SineQuarterBytes[X] * polarRadius / 256 (X = Y at RingMenu_SineTerm; RingMenu_SineTermAt
; takes X as it is).
RingMenu_SineTerm:
    tyx

RingMenu_SineTermAt:
    sep #$20
    .a8
    lda f:Math_SineQuarterBytes,x
    sta a:WRMPYA
    lda a:polarRadius
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
    rep #$20
    .a16
    and #$00FF
    rts

; Out: A = 1 when there is something to show: field menu: any armour in the inventory;
; sell shop: any armour or item; buy / forge: always. A is 8-bit with the zero flag from it;
; X and Y are changed. The rule follows shopMode as it is at the call. Far (RTL).
Inventory_HasEntries:
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:shopMode
    beq @fieldMenu
    cmp #SHOP_MODE_SELL
    bne @found
    ldy #$0000
    bra @scan
@fieldMenu:
    ldy #$000C
@scan:
    ldx #$0024
@scanLoop:
    lda f:inventoryHead-$24,x
    cmp #$FE
    bcc @found
    inx
    iny
    cpy #$0030
    bcc @scanLoop
    lda #$00
    rtl
@found:
    lda #$01
    rtl

; JSL form of RingMenu_DisableEntries.
RingMenu_DisableEntriesFar:
    jsr RingMenu_DisableEntries
    rtl

; Marks unusable entries disabled (ringEntryFlags bit 14): forge (shopMode 3): owned weapon types
; at level 8 or at their limit (eventFlags+176 / +184 per type); otherwise: every entry when the
; character's status has STATUS_BARREL, else the ring's handler of RingMenu_DisableRules (X = ring * 4).
RingMenu_DisableEntries:
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:shopMode
    cmp #SHOP_MODE_FORGE
    bne @fieldRings
    ldx #$0000
    txy
@nextWeapon:
    lda f:weaponGrades,x
    cmp #$FF
    beq @advanceWeapon
    lda f:eventFlags+176,x
    cmp #$08
    bcs @disableWeapon
    cmp f:eventFlags+184,x
    bcc @nextEntry
@disableWeapon:
    jsr RingMenu_DisableEntryY
@nextEntry:
    iny
    iny
@advanceWeapon:
    inx
    cpx #$0008
    bcc @nextWeapon
    rts
@fieldRings:
    rep #$30
    .a16
    lda a:ringCharRecord
    tax
    sep #$20
    .a8
    lda f:$7E0000+Actor::status+1-Actor::typeId,x
    bit #.hibyte(STATUS_BARREL)
    bne RingMenu_DisableAll
    rep #$30
    .a16
    lda a:ringIndex
    and #$00FF
    asl a
    asl a
    tax
    jmp (.loword(RingMenu_DisableRules),x)

; Per ring (X = ring * 4): handler, status mask.
RingMenu_DisableRules:
    .addr .loword(RingMenu_DisableByStatus)

; Status-mask column of RingMenu_DisableRules (stride 4): RingMenu_DisableByStatus reads it with X = ring * 4.
; (A label of its own: the jump table the tracer reads at RingMenu_DisableRules ends here and cuts the typed rows.)
RingMenu_DisableRuleMasks:
    .word $C170
    .addr .loword(RingMenu_DisableSpellsByState)
    .word $D1F0
    .addr .loword(RingMenu_DisableByStatus)
    .word $FFFF
    .addr .loword(RingMenu_DisableByStatus)
    .word $D770
    .addr .loword(RingMenu_DisableNothing)
    .word $D778
    .addr .loword(RingMenu_DisableNothing)
    .word $D778
    .addr .loword(RingMenu_DisableNothing)
    .word $D778

; Magic ring: everything disabled (RingMenu_DisableStatusBlocked) when the character's effectState
; has any of bits 5-7 set and is not $40; otherwise falls through into RingMenu_DisableByStatus.
RingMenu_DisableSpellsByState:
    rep #$30
    .a16
    .i16
    phx
    lda a:ringCharRecord
    sec
    sbc #Actor::typeId
    tax
    sep #$20
    .a8
    lda f:$7E0000+Actor::effectState,x
    plx
    cmp #$40
    beq RingMenu_DisableByStatus
    bit #$E0
    bne RingMenu_DisableStatusBlocked

; When the character's status & the ring's mask (RingMenu_DisableRuleMasks + X) is non-zero:
; settings ring per entry (RingMenu_DisableSettingsByStatus), other rings all entries
; (RingMenu_DisableAll); otherwise the weapon ring goes on to RingMenu_DisableUnusableWeapons and the
; others disable nothing. In: X = ring * 4. Leaves ringCharStatus = status.
RingMenu_DisableByStatus:
    rep #$30
    .a16
    .i16
    phx
    ldx a:ringCharRecord
    lda f:$7E0000+Actor::status-Actor::typeId,x
    sta a:ringCharStatus
    plx
    lda f:RingMenu_DisableRuleMasks,x
    and a:ringCharStatus
    bne RingMenu_DisableStatusBlocked
    sep #$20
    .a8
    lda a:ringIndex
    cmp #RING_WEAPONS
    beq RingMenu_DisableUnusableWeapons
    jmp RingMenu_DisableNothing

RingMenu_DisableStatusBlocked:
    sep #$20
    .a8
    lda a:ringIndex
    dec a
    dec a
    beq RingMenu_DisableSettingsByStatus

RingMenu_DisableAll:
    rep #$30
    .a16
    .i16
    ldx #$0000
@disableLoop:
    jsr RingMenu_DisableEntry
    inx
    inx
    cpx #$0020
    bcc @disableLoop
    rts

; Weapon ring: disables each owned type whose owner (bits 6-7) has a non-zero actionKind; while
; manaMagicTimerA runs (tested twice), character 0 gets every type but the sword (type 1) disabled
; (unowned types are counted as entries there too) and the others get the sword disabled.
RingMenu_DisableUnusableWeapons:
    rep #$30
    .a16
    .i16
    ldx #$0000
    txy
@nextWeapon:
    sep #$20
    .a8
    lda f:manaMagicTimerA
    beq @checkOwner
    lda f:manaMagicTimerA
    beq @checkOwner
    lda a:ringCharacter
    bne @otherCharacter
    cpx #$0001
    beq @checkOwner
    bra @disable
@otherCharacter:
    cpx #$0001
    bne @checkOwner
    lda f:weaponGrades,x
    cmp #$FF
    beq @advanceWeapon
    bra @disable
@checkOwner:
    sep #$20
    lda f:weaponGrades,x
    cmp #$FF
    beq @advanceWeapon
    and #$C0
    beq @nextEntry
    phx
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    sec
    sbc #$0100
    asl a
    tax
    sep #$20
    .a8
    lda f:actors+Actor::actionKind,x
    plx
    cmp #$00
    beq @nextEntry
@disable:
    jsr RingMenu_DisableEntryY
@nextEntry:
    iny
    iny
@advanceWeapon:
    inx
    cpx #$0008
    bcc @nextWeapon
    rts

; Settings ring: disables entry n when status & RingMenu_SettingStatusMasks[n].
RingMenu_DisableSettingsByStatus:
    rep #$30
    .a16
    .i16
    ldx #$0000
@nextSetting:
    lda f:RingMenu_SettingStatusMasks,x
    and a:ringCharStatus
    beq @next
    jsr RingMenu_DisableEntry
@next:
    inx
    inx
    cpx #$000E
    bcc @nextSetting

RingMenu_DisableNothing:
    rts

; RingMenu_DisableEntry on entry Y, preserving X and P.
RingMenu_DisableEntryY:
    phx
    php
    rep #$30
    .a16
    .i16
    tyx
    jsr RingMenu_DisableEntry
    plp
    plx
    rts

; Sets ringEntryFlags[X] bit 14 (disabled).
RingMenu_DisableEntry:
    lda a:ringEntryFlags,x
    .a16
    ora #$4000
    sta a:ringEntryFlags,x
    rts
