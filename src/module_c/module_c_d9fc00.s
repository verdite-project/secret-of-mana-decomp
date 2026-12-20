; module_c/module_c_d9fc00.s
; D9:FC00-D9:FE12
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D9"

.export RingMenu_PolarToScreen, Inventory_HasEntries, RingMenu_DisableEntriesFar

; Polar to screen: polarAngle (0-$3FF, quadrant in bits 8-9) and polarRadius around
; polarX / polarY. Out: A = y, Y = x. Far (RTL), 16-bit.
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

; polarX -= A.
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

; Out: A = sine table (D9:7DE0 + X) * polarRadius / 256.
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
; sell shop: any armour or item; buy / forge: always. Far (RTL).
Inventory_HasEntries:
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:shopMode
    beq @fieldMenu
    cmp #$02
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

; Marks unusable entries disabled (ringEntryFlags $4000): forge: weapons at level 8 or at
; their limit; field rings: all entries when the character's status matches the ring's
; mask (RingMenu_DisableRules), weapons, settings per entry (RingMenu_SettingStatusMasks).
RingMenu_DisableEntries:
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:shopMode
    cmp #$03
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
    bit #$04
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
; (A label of its own: the jump table the tracer reads at D9:FD10 ends here and cuts the typed rows.)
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

; Magic ring: everything disabled when actor byte $60 has bits 5-7 set (other than $40).
RingMenu_DisableSpellsByState:
    rep #$30
    .a16
    .i16
    phx
    lda a:ringCharRecord
    sec
    sbc #$0180
    tax
    sep #$20
    .a8
    lda f:$7E0060,x
    plx
    cmp #$40
    beq RingMenu_DisableByStatus
    bit #$E0
    bne RingMenu_DisableStatusBlocked

; Disables all entries when the character's status & the ring's mask; else per ring.
RingMenu_DisableByStatus:
    rep #$30
    .a16
    .i16
    phx
    ldx a:ringCharRecord
    lda f:$7E0000+Actor::status-Actor::typeId,x
    sta a:ringTemp
    plx
    lda f:RingMenu_DisableRuleMasks,x
    and a:ringTemp
    bne RingMenu_DisableStatusBlocked
    sep #$20
    .a8
    lda a:ringIndex
    cmp #$03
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

; Weapon ring: disables weapons worn by another character that is busy (actor byte $1C)
; and, while the Mana Magic timers run, every type but the sword for the others.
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
    and a:ringTemp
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
