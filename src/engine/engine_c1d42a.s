; engine/engine_c1d42a.s
; C1:D42A-C1:E40E  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Collision_TestBoxOverlap, AnimScript_Cmd4Byte, Actor_ScreenXToPan, AnimScript_Cmd3Byte
.export AnimScript_Cmd1Byte, AnimScript_ExecCmd1Byte, AnimScript_Cmd2Byte, AnimScript_ExecCmd2Byte
.export Actor_RestorePalette, Actor_LoadPaletteById, Ai_RunAndApplyAction, Menu_ApplyResult
.export Party_InitForMap, Actor_ReadGroundTileFar, Object_LoadTypeRecordFar, Object_LoadTypeRecord
.export Actor_LoadPaletteFar, Actor_LoadPalette, Hud_RebuildFar, Hud_RebuildSynced
.export Hud_RedrawNumbers

; Tests whether two boxes overlap (weapon / hurt / guard boxes, Combat_TestWeaponBoxes).
; In: $0A/$0B = x/y distance between the actors with the direction signs in $06/$07 bit 7,
; $10/$11 and $14/$15 = the two boxes' x/y offsets, $12/$13 and $16/$17 = their sizes (summed and
; halved here). Out: carry clear = overlap, carry set = apart. 8-bit A.
Collision_TestBoxOverlap:
    sep #$20
    .a8
    lda z:boxASize
    clc
    adc z:boxBSize
    lsr a
    sta z:boxASize
    lda z:boxASize+1
    clc
    adc z:boxBSize+1
    lsr a
    sta z:boxASize+1
    bit z:contactObjectSideX
    bmi @loc_C1D449
    lda z:boxAOffset
    eor #$FF
    sec
    adc z:boxBOffset
    bra @loc_C1D450
@loc_C1D449:
    lda z:boxBOffset
    eor #$FF
    sec
    adc z:boxAOffset
@loc_C1D450:
    bmi @loc_C1D45A
    clc
    adc z:contactDistX
    cmp z:boxASize
    bcc @loc_C1D466
@loc_C1D459:
    rts
@loc_C1D45A:
    clc
    adc z:contactDistX
    bpl @loc_C1D462
    eor #$FF
    inc a
@loc_C1D462:
    cmp z:boxASize
    bcs @loc_C1D459
@loc_C1D466:
    bit z:contactObjectSideY
    bmi @loc_C1D473
    lda z:boxAOffset+1
    eor #$FF
    sec
    adc z:boxBOffset+1
    bra @loc_C1D47A
@loc_C1D473:
    lda z:boxBOffset+1
    eor #$FF
    sec
    adc z:boxAOffset+1
@loc_C1D47A:
    bmi @loc_C1D482
    clc
    adc z:contactDistY
    cmp z:boxASize+1
    rts
@loc_C1D482:
    clc
    adc z:contactDistY
    bpl @loc_C1D48A
    eor #$FF
    inc a
@loc_C1D48A:
    cmp z:boxASize+1
    rts

; Animation-script command with 3 operand bytes ($F8-$FF; the interpreter at
; C0:F90B handles $FB-$FF itself). In: A = command, X = actor, [$00] = script.
; $F8: set xSpeed (mirrored by facing bit 7), ySpeed, zSpeed.
; $F9: play sound effect (operands: effect, volume) panned by the actor's X.
AnimScript_Cmd4Byte:
    pha
    rep #$20
    .a16
    .i16
    ldy #$0001
    lda [animScriptPtr],y
    sta z:animCmdOperands
    iny
    lda [animScriptPtr],y
    sta z:animCmdOperands+1
    lda z:animScriptPtr
    clc
    adc #$0004
    sta z:animScriptPtr
    sep #$20
    .a8
    pla
    cmp #$F8
    bne @loc_C1D4DE
    lda z:animCmdOperands+2
    sta a:.loword(actors+Actor::zSpeed),x
    lda a:.loword(actors+Actor::facing),x
    and #$80
    sta z:animFacingBit
    lda z:animCmdOperands+1
    bpl @loc_C1D4C0
    eor #$7F
    inc a
    ora #$80
@loc_C1D4C0:
    eor z:animFacingBit
    cmp #$80
    bne @loc_C1D4C8
    lda #$00
@loc_C1D4C8:
    sta a:.loword(actors+Actor::xSpeed),x
    lda z:animCmdOperands
    bpl @loc_C1D4D4
    eor #$FF
    inc a
    ora #$80
@loc_C1D4D4:
    cmp #$80
    bne @loc_C1D4DA
    lda #$00
@loc_C1D4DA:
    sta a:.loword(actors+Actor::ySpeed),x
    rtl
@loc_C1D4DE:
    cmp #$F9
    bne @loc_C1D502
    lda #SOUND_CMD_PLAY_SFX
    sta a:soundCommand
    lda z:animCmdOperands
    sta a:soundOperands
    lda z:animCmdOperands+1
    sta a:soundOperands+1
    jsr AnimScript_GetSoundPan
    sta a:soundOperands+2
    rep #$20
    .a16
    dec z:animScriptPtr
    sep #$20
    .a8
    jsl Sound_Command
    rtl
@loc_C1D502:
    rtl

; Sound pan for AnimScript $F9. In: Z set = use this actor's screenX.
; Out: A = pan byte. Note: the other branch loads Y from $E10C,x and then
; reads screenX,x again, so both branches give the same result.
AnimScript_GetSoundPan:
    beq Actor_ScreenXToPan
    lda a:.loword(actors+Actor::screenX),x
    .a8
    and #$F0
    sta a:ram_7E0118
    phy
    ldy a:.loword(actors+Actor::pendingSpellCaster),x
    lda a:.loword(actors+Actor::screenX),x
    ply
    bra Actor_StorePan

; Turns the high nibble of the actor's screenX into a pan byte with that nibble
; in both halves. In: X = actor. Out: A and $0119 = pan byte, $0118 = nibble.
Actor_ScreenXToPan:
    lda a:.loword(actors+Actor::screenX),x
    .a8
    and #$F0
    sta a:ram_7E0118

; In: A = nibble in bits 4-7, also stored in $0118.
Actor_StorePan:
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:ram_7E0118
    sta a:ram_7E0119
    rts

; Animation-script command with 2 operand bytes ($F0-$F7). In: A = command,
; X = actor. $F0: speeds from nibbles; $F1: call a routine with $5D/$5E;
; others: colour math set-up (TS, CGADSUB, COLDATA, $105A, $E2 bit 4).
AnimScript_Cmd3Byte:
    pha
    rep #$20
    .a16
    .i16
    ldy #$0001
    lda [animScriptPtr],y
    sta z:animCmdOperands
    lda z:animScriptPtr
    inc a
    inc a
    inc a
    sta z:animScriptPtr
    sep #$20
    .a8
    pla
    cmp #$F0
    bne @loc_C1D588
    lda z:animCmdOperands+1
    and #$0F
    cmp #$08
    bcc @loc_C1D54D
    eor #$F7
    inc a
@loc_C1D54D:
    sta a:.loword(actors+Actor::zSpeed),x
    lda a:.loword(actors+Actor::facing),x
    and #$80
    sta z:animFacingBit
    lda z:animCmdOperands
    and #$0F
    cmp #$08
    bcc @loc_C1D564
    eor #$87
    inc a
    and #$87
@loc_C1D564:
    eor z:animFacingBit
    cmp #$80
    bne @loc_C1D56C
    lda #$00
@loc_C1D56C:
    sta a:.loword(actors+Actor::xSpeed),x
    lda z:animCmdOperands
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @loc_C1D57E
    eor #$87
    inc a
    and #$87
@loc_C1D57E:
    cmp #$80
    bne @loc_C1D584
    lda #$00
@loc_C1D584:
    sta a:.loword(actors+Actor::ySpeed),x
    rtl
@loc_C1D588:
    cmp #$F1
    bne @loc_C1D59B
    inc a:.loword(actors+Actor::animCallActive),x
    rep #$20
    .a16
    lda z:animScriptPtr
    sta a:.loword(actors+Actor::animReturnPos),x
    lda z:animCmdOperands
    sta z:animScriptPtr
    rtl
@loc_C1D59B:
    lda z:tsShadow
    .a8
    and #$F8
    sta f:TS
    lda z:animCmdOperands+1
    and #$80
    ora #$23
    sta f:CGADSUB
    lda z:animCmdOperands
    sta f:COLDATA
    lda z:animCmdOperands+1
    and #$7F
    inc a
    sta a:colourMathTimer
    lda #$10
    tsb z:screenEffects
    rtl

; Animation-script command without operand ($80-$AF: AnimScript_Run sends $B0-$EF to Cmd2Byte,
; $F0-$F7 to Cmd3Byte, $F8-$FA to Cmd4Byte; also the effect interpreter); steps the script
; and runs AnimScript_ExecCmd1Byte. In: A = command, X = actor.
AnimScript_Cmd1Byte:
    pha
    rep #$20
    .a16
    lda z:animScriptPtr
    inc a
    sta z:animScriptPtr
    sep #$20
    .a8
    pla

; Runs a 1-byte animation command ($80-$AF; also from AnimScript_ExecCmdFar): $80 restore the palette
; (set-up objects: colorCycle = $80), $81 colour set from the attack record's weapon (Stats_Weapons +4),
; $82-$83 base colour set, $84/$85 shake bit 1/0 of displayFlags (16 frames), $86/$87 displayFlags
; bit 6/5, $88 clear its high nibble, $89 clear slotState and +$43, $8A-$8C screenShake = 0 / $E0 / $60,
; $8D stop colour cycle 2 (via command $C0), $8F-$AA speeds from animSpeedTable. RTL.
AnimScript_ExecCmd1Byte:
    .a8
    cmp #$8F
    bcc @loc_C1D5D2
    brl @loc_C1D682
@loc_C1D5D2:
    cmp #$88
    bcs @loc_C1D645
    cmp #$84
    bcs @loc_C1D621
    cmp #$82
    bcs @loc_C1D617
    cmp #$80
    bne @loc_C1D5EF
    bit z:objectSetupMode
    bpl @loc_C1D613
    .i16
    cpx #$0600
    bcc @loc_C1D613
    sta a:.loword(actors+Actor::colorCycle),x
    rtl
@loc_C1D5EF:
    phx
    rep #$20
    .a16
    lda a:.loword(actors+Actor::attackRecord),x
    and #$00FF
    asl a
    asl a
    sta z:animCmdOperands
    asl a
    asl a
    sec
    sbc z:animCmdOperands
    tax
    sep #$20
    .a8
    lda f:Stats_Weapons+4,x
    plx
    sta a:.loword(actors+Actor::baseColorSet),x
    stz a:.loword(actors+Actor::colorCycle2),x
    jsr Actor_LoadColorSet
    rtl
@loc_C1D613:
    jsr Actor_RestorePalette
    rtl
@loc_C1D617:
    stz a:.loword(actors+Actor::colorCycle2),x
    lda a:.loword(actors+Actor::baseColorSet),x
    jsr Actor_LoadColorSet
    rtl
@loc_C1D621:
    cmp #$86
    bcs @loc_C1D636
    sec
    sbc #$83
    eor #$03
    ora a:.loword(actors+Actor::displayFlags),x
    sta a:.loword(actors+Actor::displayFlags),x
    lda #$10
    sta a:.loword(actors+Actor::shakeTimer),x
    rtl
@loc_C1D636:
    bne @loc_C1D641
    lda #$40
@loc_C1D63A:
    ora a:.loword(actors+Actor::displayFlags),x
    sta a:.loword(actors+Actor::displayFlags),x
    rtl
@loc_C1D641:
    lda #$20
    bra @loc_C1D63A
@loc_C1D645:
    bne @loc_C1D650
    lda a:.loword(actors+Actor::displayFlags),x
    and #$0F
    sta a:.loword(actors+Actor::displayFlags),x
    rtl
@loc_C1D650:
    cmp #$8D
    bcs @loc_C1D672
    cmp #$8A
    bcs @loc_C1D65F
    stz a:.loword(actors+Actor::slotState),x
    stz a:.loword(actors+67),x
    rtl
@loc_C1D65F:
    bne @loc_C1D664
    stz z:screenShake
    rtl
@loc_C1D664:
    cmp #$8B
    bne @loc_C1D66D
    lda #$E0
    sta z:screenShake
    rtl
@loc_C1D66D:
    lda #$60
    sta z:screenShake
    rtl
@loc_C1D672:
    bne @loc_C1D681
    stz a:.loword(actors+71),x
    lda a:.loword(actors+Actor::baseColorSet),x
    sta z:animCmdOperands
    lda #$C0
    brl AnimScript_ExecCmd2Byte
@loc_C1D681:
    rtl
@loc_C1D682:
    cmp #$AB
    bcs @loc_C1D6D2
    sec
    sbc #$8F
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    tay
    sep #$20
    .a8
    lda a:.loword(actors+Actor::facing),x
    and #$80
    sta z:animFacingBit
    lda a:.loword(animSpeedTable),y
    cmp #$80
    beq @loc_C1D6BD
    eor z:animFacingBit
    cmp #$80
    bne @loc_C1D6A9
    lda #$00
@loc_C1D6A9:
    sta a:.loword(actors+Actor::xSpeed),x
    xba
    lda a:.loword(actors+19),x
    beq @loc_C1D6BD
    asl a
    xba
    beq @loc_C1D6BA
    bcc @loc_C1D6BA
    eor #$80
@loc_C1D6BA:
    sta a:.loword(actors+Actor::ySpeed),x
@loc_C1D6BD:
    lda a:.loword(animSpeedTable+1),y
    cmp #$80
    beq @loc_C1D6C7
    sta a:.loword(actors+Actor::ySpeed),x
@loc_C1D6C7:
    lda a:.loword(animSpeedTable+2),y
    cmp #$80
    beq @loc_C1D6D1
    sta a:.loword(actors+Actor::zSpeed),x
@loc_C1D6D1:
    rtl
@loc_C1D6D2:
    sec
    sbc #$AB
    sta a:.loword(actors+54),x
    sta a:.loword(actors+55),x
    rtl

; Animation-script command with 1 operand byte ($B0-$EF); steps the script and
; runs AnimScript_ExecCmd2Byte. In: A = command, X = actor.
AnimScript_Cmd2Byte:
    pha
    .i16
    ldy #$0001
    lda [animScriptPtr],y
    sta z:animCmdOperands
    rep #$20
    .a16
    lda z:animScriptPtr
    inc a
    inc a
    sta z:animScriptPtr
    sep #$20
    .a8
    pla

; Runs a 2-byte animation command (also called from C1:CB30).
AnimScript_ExecCmd2Byte:
    .a8
    cmp #$C0
    bcc @loc_C1D704
    cmp #$D0
    bcs @loc_C1D6FA
    brl @loc_C1D7DF
@loc_C1D6FA:
    cmp #$E0
    bcs @loc_C1D701
    brl @loc_C1D83C
@loc_C1D701:
    brl @loc_C1D8F2
@loc_C1D704:
    cmp #$B8
    bcc @loc_C1D70B
    brl @loc_C1D7A2
@loc_C1D70B:
    cmp #$B4
    bcs @loc_C1D74B
    cmp #$B2
    bcs @loc_C1D742
    cmp #$B0
    bne @loc_C1D72F
    bit z:objectSetupMode
    bpl @loc_C1D73B
    .i16
    cpx #$0600
    bcc @loc_C1D73B
    sta a:.loword(actors+Actor::colorCycle),x
    sta a:.loword(actors+Actor::colorCycle+2),x
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::colorCycle+1),x
    sta a:.loword(actors+Actor::colorCycle+3),x
    rtl
@loc_C1D72F:
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::baseColorSet),x
    stz a:.loword(actors+Actor::colorCycle2),x
    jsr Actor_LoadColorSet
    rtl
@loc_C1D73B:
    stz a:.loword(actors+Actor::colorCycle),x
    jsr Actor_LoadPaletteById
    rtl
@loc_C1D742:
    stz a:.loword(actors+Actor::colorCycle2),x
    lda z:animCmdOperands
    jsr Actor_LoadColorSet
    rtl
@loc_C1D74B:
    beq @loc_C1D760
    cmp #$B6
    bcs @loc_C1D78D
    lda z:animCmdOperands
    sta a:effectCounter
    lda z:brightness
    sta a:ram_7E1058
    lda #$04
    tsb z:screenEffects
    rtl
@loc_C1D760:
    bit z:objectSetupMode
    bpl @loc_C1D772
    cpx #$0600
    bcc @loc_C1D772
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::colorCycle+1),x
    lda #$B4
    bra @loc_C1D789
@loc_C1D772:
    lda z:animCmdOperands
    pha
    and #$0F
    sta a:.loword(actors+Actor::colorCycle+3),x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:.loword(actors+Actor::colorCycle+1),x
    cmp a:.loword(actors+Actor::colorCycle+3),x
    bcs @loc_C1D789
    lda #$A0
@loc_C1D789:
    sta a:.loword(actors+Actor::colorCycle),x
    rtl
@loc_C1D78D:
    bne @loc_C1D793
    lda #$00
    beq @loc_C1D795
@loc_C1D793:
    lda #$0F
@loc_C1D795:
    sta z:fadeTarget
    lda z:animCmdOperands
    sta z:fadeDelay
    sta z:fadeDelayReload
    lda #$01
    tsb z:screenEffects
    rtl
@loc_C1D7A2:
    cmp #$B8
    bne @loc_C1D7A7
    rtl
@loc_C1D7A7:
    cmp #$BC
    bcs @loc_C1D7D7
    cmp #$BA
    bcs @loc_C1D7B9
    lda z:animCmdOperands
    asl a
    asl a
    asl a
    asl a
    sta a:.loword(actors+71),x
    rtl
@loc_C1D7B9:
    bne @loc_C1D7D6
    lda z:animCmdOperands
    pha
    and #$0F
    dec a
    sta a:.loword(actors+Actor::colorCycle2+3),x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:.loword(actors+Actor::colorCycle2+1),x
    cmp a:.loword(actors+Actor::colorCycle2+3),x
    bcs @loc_C1D7D3
    lda #$A0
@loc_C1D7D3:
    sta a:.loword(actors+Actor::colorCycle2),x
@loc_C1D7D6:
    rtl
@loc_C1D7D7:
    bne @loc_C1D7DE
    lda z:animCmdOperands
    sta z:screenShake
    rtl
@loc_C1D7DE:
    rtl
@loc_C1D7DF:
    cmp #$C8
    bcs @loc_C1D809
    pha
    and #$03
    inc a
    clc
    adc z:animCmdOperands
    sta a:.loword(actors+Actor::colorCycle2+2),x
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::colorCycle2+1),x
    inc a
    sta a:.loword(actors+Actor::colorCycle2+3),x
    pla
    and #$04
    lsr a
    lsr a
    ora #$80
    sta a:.loword(actors+Actor::colorCycle2),x
    stz a:.loword(actors+71),x
    lda z:animCmdOperands
    jsr Actor_LoadColorSet
    rtl
@loc_C1D809:
    bit z:objectSetupMode
    bpl @loc_C1D81B
    cpx #$0600
    bcc @loc_C1D81B
    sta a:.loword(actors+Actor::colorCycle),x
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::colorCycle+1),x
    rtl
@loc_C1D81B:
    pha
    and #$03
    inc a
    clc
    adc z:animCmdOperands
    sta a:.loword(actors+Actor::colorCycle+2),x
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::colorCycle+1),x
    inc a
    sta a:.loword(actors+Actor::colorCycle+3),x
    pla
    and #$04
    lsr a
    lsr a
    ora #$80
    sta a:.loword(actors+Actor::colorCycle),x
    jsr Actor_LoadPaletteById
    rtl
@loc_C1D83C:
    cmp #$D0
    bne @loc_C1D878
    lda a:.loword(actors+Actor::facing),x
    and #$80
    sta z:animFacingBit
    lda z:animCmdOperands
    and #$0F
    cmp #$08
    bcc @loc_C1D854
    eor #$87
    inc a
    and #$87
@loc_C1D854:
    eor z:animFacingBit
    cmp #$80
    bne @loc_C1D85C
    lda #$00
@loc_C1D85C:
    sta a:.loword(actors+Actor::xSpeed),x
    lda z:animCmdOperands
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @loc_C1D86E
    eor #$87
    inc a
    and #$87
@loc_C1D86E:
    cmp #$80
    bne @loc_C1D874
    lda #$00
@loc_C1D874:
    sta a:.loword(actors+Actor::ySpeed),x
    rtl
@loc_C1D878:
    cmp #$D4
    bcs @loc_C1D8B8
    cmp #$D3
    beq @loc_C1D8B2
    xba
    xba
    bit z:animCmdOperands
    bpl @loc_C1D897
    xba
    lda z:animCmdOperands
    eor #$FF
    inc a
    ora #$80
    cmp #$80
    bne @loc_C1D894
    lda #$00
@loc_C1D894:
    sta z:animCmdOperands
    xba
@loc_C1D897:
    cmp #$D1
    bne @loc_C1D8A1
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::ySpeed),x
    rtl
@loc_C1D8A1:
    lda a:.loword(actors+Actor::facing),x
    and #$80
    eor z:animCmdOperands
    cmp #$80
    bne @loc_C1D8AE
    lda #$00
@loc_C1D8AE:
    sta a:.loword(actors+Actor::xSpeed),x
    rtl
@loc_C1D8B2:
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::zSpeed),x
    rtl
@loc_C1D8B8:
    bne @loc_C1D8F1
    ldy a:.loword(actors+Actor::animReturnPos),x
    lda a:.loword(actors+Actor::effectState),y
    beq @loc_C1D8C6
    cmp #$40
    bne @loc_C1D8F1
@loc_C1D8C6:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),x
    sta a:.loword(actors+Actor::xPos),y
    lda a:.loword(actors+Actor::yPos),x
    sta a:.loword(actors+Actor::yPos),y
    lda #$0000
    sta a:.loword(actors+Actor::xSpeed),y
    sep #$20
    .a8
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::animId),y
    lda #$40
    sta a:.loword(actors+Actor::actionKind),y
    lda #$80
    sta a:.loword(actors+100),y
    lda #$FF
    sta a:.loword(actors+Actor::animKey),y
    rtl
@loc_C1D8F1:
    rtl
@loc_C1D8F2:
    rtl

; Copies the actor's 15 palette colours back from spritePaletteCopy to
; spritePaletteShadow (row paletteOffset). In: X = actor.
Actor_RestorePalette:
    rep #$20
    .a16
    lda #$000F
    sta z:ram_7E000A
    stz a:.loword(actors+Actor::colorCycle),x
    ldy a:.loword(actors+Actor::paletteOffset),x
@loc_C1D900:
    lda a:.loword(spritePaletteCopy),y
    sta a:spritePaletteShadow,y
    iny
    iny
    dec z:ram_7E000A
    bne @loc_C1D900
    rts

; Loads palette A (15 colours, C8:1000 + A * 30) into the actor's palette row.
; In: A = palette id, X = actor.
Actor_LoadPaletteById:
    lda z:ram_7E000C
    sta f:WRMPYA
    .a8
    lda #$1E
    sta f:WRMPYB
    lda #$0F
    sta z:ram_7E000A
    stz z:ram_7E000B
    ldy a:.loword(actors+Actor::paletteOffset),x
    lda #^Pal_Sprites
    sta z:ram_7E000F
    rep #$20
    .a16
    lda #.loword(Pal_Sprites)
    clc
    adc f:RDMPYL
    sta z:ram_7E000D
@loc_C1D932:
    lda [ram_7E000D]
    sta a:spritePaletteShadow,y
    inc z:ram_7E000D
    inc z:ram_7E000D
    iny
    iny
    dec z:ram_7E000A
    bne @loc_C1D932
    rts

; Runs the actor's AI routine (jsl C1:0028) and carries out the action it leaves
; in aiAction / aiActionArgs (move, attack, cast, sound effect, ...).
; In: X = actor. Entered with jsl; note the rts at C1:DADC on the $C0 path.
Ai_RunAndApplyAction:
    sep #$20
    .a8
    phx
    stz a:.loword(actors+100),x
    jsl Ai_RunFar
    plx
    sep #$20
    lda a:.loword(actors+Actor::aiAction),x
    bne @loc_C1D955
    rtl
@loc_C1D955:
    bmi @loc_C1D962
    bit #$40
    beq @loc_C1D974
    cmp #$45
    bcs @loc_C1D97E
    brl @loc_C1DA22
@loc_C1D962:
    bit #$40
    bne @loc_C1D96D
    cmp #$81
    bne @loc_C1D97E
    brl @loc_C1DA84
@loc_C1D96D:
    cmp #$C2
    bcs @loc_C1D97E
    brl @loc_C1DABE
@loc_C1D974:
    cmp #$07
    bcc @loc_C1D97F
    bne @loc_C1D97E
    jml Actor_ResetAttackCharge
@loc_C1D97E:
    rtl
@loc_C1D97F:
    cmp #$01
    beq @loc_C1D9A7
    cmp #$02
    beq @loc_C1D99B
    cmp #$04
    beq @loc_C1D992
    cmp #$05
    beq @loc_C1D9C4
    brl @loc_C1D9E3
@loc_C1D992:
    lda #$00
    sta a:.loword(actors+Actor::slotState),x
    sta a:.loword(actors+67),x
    rtl
@loc_C1D99B:
    lda #$80
    sta a:.loword(actors+100),x
    stz a:.loword(actors+133),x
    jml Actor_StartAttackFar
@loc_C1D9A7:
    lda a:.loword(actors+103),x
    beq @loc_C1D9C3
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    stz a:.loword(actors+Actor::zSpeed),x
    stz a:.loword(actors+19),x
    stz a:.loword(actors+Actor::animId),x
    stz a:.loword(actors+103),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
@loc_C1D9C3:
    rtl
@loc_C1D9C4:
    jsl Object_FindFreeOrOffscreenSlot
    bcc @loc_C1D9C3
    phx
    jsl Object_CloneActor
    jsl Party_SetPaletteOffsetsFar
    jsr Actor_LoadPalette
    sep #$20
    lda #$01
    sta a:.loword(actors+50),x
    jsl Object_InitMonsterFar
    plx
    rtl
@loc_C1D9E3:
    .i16
    cpx #$0600
    bcs @loc_C1D9C3
    bit z:mapEntityMode
    bpl @loc_C1D9C3
    lda a:.loword(actors+Actor::chargeGauge),x
    ora a:.loword(actors+Actor::chargeGauge+1),x
    bne @loc_C1D9C3
    lda #$80
    sta a:.loword(actors+100),x
    sta a:.loword(actors+133),x
    jml Actor_StartSwingFar
@loc_C1DA00:
    lda a:.loword(actors+Actor::aiActionArgs),x
    sta a:.loword(actors+Actor::animId),x
    lda #$40
    sta a:.loword(actors+Actor::actionKind),x
    lda #$80
    sta a:.loword(actors+100),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    stz a:.loword(actors+Actor::zSpeed),x
    jsr Spell_StartCasting
    rtl
@loc_C1DA22:
    cmp #$40
    beq @loc_C1DA34
    cmp #$41
    beq @loc_C1DA53
    cmp #$42
    beq @loc_C1DA53
    cmp #$43
    beq @loc_C1DA54
    bra @loc_C1DA00
@loc_C1DA34:
    lda a:.loword(actors+Actor::aiActionArgs),x
    sta a:.loword(actors+Actor::animId),x
    lda #$40
    sta a:.loword(actors+Actor::actionKind),x
    lda #$80
    sta a:.loword(actors+100),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    stz a:.loword(actors+Actor::zSpeed),x
    rtl
@loc_C1DA53:
    rtl
@loc_C1DA54:
    jsl Object_FindFreeOrOffscreenSlot
    bcc @loc_C1DA53
    phx
    jsl Object_CloneActor
    sep #$20
    lda a:.loword(actors+Actor::aiActionArgs),x
    sta a:.loword(actors+61),x
    sta a:.loword(actors+Actor::typeId),x
    lda #$01
    sta a:.loword(actors+50),x
    sta a:.loword(actors+Actor::slotState),x
    lda #$00
    sta a:.loword(actors+67),x
    jsl Party_SetPaletteOffsetsFar
    jsr Object_LoadTypeRecord
    jsl Object_InitPaletteAndMonsterFar
    plx
    rtl
@loc_C1DA84:
    lda #$00
    sta a:.loword(actors+67),x
    lda a:.loword(actors+Actor::aiActionArgs+1),x
    sta a:.loword(actors+61),x
    sta a:.loword(actors+Actor::typeId),x
    lda #$01
    sta a:.loword(actors+50),x
    jsr Object_LoadTypeRecord
    jsl Object_InitPaletteAndMonsterFar
    sep #$20
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    stz a:.loword(actors+Actor::colorCycle2),x
    stz a:.loword(actors+Actor::colorCycle),x
    stz a:.loword(actors+Actor::framePieceCount),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    stz a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::moveTimer),x
    stz a:.loword(actors+100),x
    stz a:.loword(actors+98),x
    rtl
@loc_C1DABE:
    cmp #$C0
    bne @loc_C1DADD
    lda a:.loword(actors+Actor::aiActionArgs),x
    sta a:soundCommand
    lda a:.loword(actors+Actor::aiActionArgs+1),x
    sta a:soundOperands
    lda a:.loword(actors+Actor::aiActionArgs+2),x
    sta a:soundOperands+1
    phx
    jsl Sound_Command
    rep #$10
    plx
    rts                                 ; rts in a routine entered with jsl (retail bug or unreachable path)
@loc_C1DADD:
    lda #$80
    sta a:.loword(actors+103),x
    stz a:.loword(actors+19),x
    lda a:.loword(actors+Actor::facing),x
    sta z:ram_7E000C
    lda a:.loword(actors+Actor::animId),x
    sta z:ram_7E000D
    lda a:.loword(actors+Actor::aiActionArgs+1),x
    sta a:.loword(actors+Actor::animId),x
    lda a:.loword(actors+Actor::aiActionArgs+2),x
    bne @loc_C1DB01
    lda #$80
    sta a:.loword(actors+100),x
    lda #$00
@loc_C1DB01:
    sta a:.loword(actors+98),x
    jsr Ai_DirectionToFacing
    sta a:.loword(actors+Actor::facing),x
    lda a:.loword(actors+Actor::animKey),x
    cmp #$FF
    rep #$20
    .a16
    beq @loc_C1DB1D
    lda a:.loword(actors+Actor::facing),x
    cmp z:ram_7E000C
    beq @loc_C1DB26
    lda #$00FF
@loc_C1DB1D:
    sta a:.loword(actors+Actor::animKey),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::zSpeed),x
@loc_C1DB26:
    rtl

; Converts the direction in A (0-7) to the actor's facing and sprite flip.
Ai_DirectionToFacing:
    lda a:.loword(actors+Actor::aiActionArgs),x
    .a8
    bit #$01
    beq @loc_C1DB42
    bit #$04
    beq @loc_C1DB36
    lda #$01
    bra @loc_C1DB3C
@loc_C1DB36:
    bit #$08
    beq @loc_C1DB3F
    lda #$80
@loc_C1DB3C:
    sta a:.loword(actors+19),x
@loc_C1DB3F:
    lda #$02
    rts
@loc_C1DB42:
    bit #$02
    beq @loc_C1DB5A
    bit #$04
    beq @loc_C1DB4E
    lda #$80
    bra @loc_C1DB54
@loc_C1DB4E:
    bit #$08
    beq @loc_C1DB57
    lda #$01
@loc_C1DB54:
    sta a:.loword(actors+19),x
@loc_C1DB57:
    lda #$82
    rts
@loc_C1DB5A:
    bit #$04
    beq @loc_C1DB61
    lda #$01
    rts
@loc_C1DB61:
    bit #$08
    beq @loc_C1DB68
    lda #$00
    rts
@loc_C1DB68:
    lda #$00
    rts

; Applies the result of the ring menu (Menu_CallAndApply) from menuResultKind: 0 item
; (Menu_ApplyItemResult), 1 spell (Menu_ApplySpellResult), 2 equipment (Menu_ReloadCharacterWeapon
; for each character in menuResultCharacters), $C0 clears dialogueRequests and restores the screen
; (Screen_RestoreAfterMenu); other negative values and 3+ do nothing.
Menu_ApplyResult:
    sep #$20
    .a8
    lda a:menuResultKind
    bpl @loc_C1DB7D
    cmp #$C0
    bne @loc_C1DB7C
    stz a:dialogueRequests
    jmp Screen_RestoreAfterMenu
@loc_C1DB7C:
    rts
@loc_C1DB7D:
    bne @loc_C1DB81
    bra Menu_ApplyItemResult
@loc_C1DB81:
    cmp #$01
    bne @loc_C1DB88
    brl Menu_ApplySpellResult
@loc_C1DB88:
    cmp #$02
    beq @loc_C1DB8D
    rts
@loc_C1DB8D:
    lda a:menuResultCharacters
    lsr a
    bcc @loc_C1DB98
    lda #$00
    jsr Menu_ReloadCharacterWeapon
@loc_C1DB98:
    sep #$20
    lda a:menuResultCharacters
    and #$02
    beq @loc_C1DBA4
    jsr Menu_ReloadCharacterWeapon
@loc_C1DBA4:
    sep #$20
    lda a:menuResultCharacters
    and #$04
    bne Menu_ReloadCharacterWeapon
    rts

; Menu result kind 2 (equipment changed), once per character in menuResultCharacters: unless an
; effect runs on it, clears baseColorSet and colorCycle2 and reloads its weapon graphics
; (Actor_LoadWeaponGraphicsFar). In: A = character * 2 (0/2/4; xba makes it the actor offset).
Menu_ReloadCharacterWeapon:
    xba
    .a8
    lda #$00
    rep #$30
    .a16
    .i16
    tax
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectState),x
    bne @loc_C1DBC5
    stz a:.loword(actors+Actor::baseColorSet),x
    stz a:.loword(actors+Actor::colorCycle2),x
    jsl Actor_LoadWeaponGraphicsFar
@loc_C1DBC5:
    rts

; Menu result kind 0 (item used). Item 7: stops the user (menuResultCharacters bits 0-1), effect
; colour set $7F, effect state 5 (+$2F), stops the party, loads effect tiles from Gfx_WeaponTiles
; +$2850 and triggers spot $0C00 + mapId (Event_TriggerFar: the C6:7A80 record of the map, Mode 7
; scene then world map). Any other item: Menu_StartItemEffect.
Menu_ApplyItemResult:
    lda a:menuResultId
    .a8
    cmp #$07
    bne @loc_C1DC31
    lda a:menuResultCharacters
    and #$03
    asl a
    xba
    lda #$00
    tax
    stx z:ram_7E0014
    jsr Actor_StopMotion
    lda #$7F
    sta a:.loword(actors+Actor::effectColorSet),x
    stz a:.loword(actors+Actor::colorCycle2),x
    lda #$05
    sta a:.loword(actors+47),x
    stz a:.loword(actors+Actor::frameChanged),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    stz a:.loword(actors+Actor::xSpeed)
    stz a:.loword(actors+Actor::ySpeed)
    stz a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    stz a:.loword(actors+1*.sizeof(Actor)+Actor::ySpeed)
    stz a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    stz a:.loword(actors+2*.sizeof(Actor)+Actor::ySpeed)
    lda z:frameCounter
    and #$1F
    ora #$20
    sta z:frameCounter
    jsr Actor_LoadEffectColorSet
    rep #$30
    .a16
    .i16
    lda #$0040
    sta z:ram_7E0008
    lda #$0000
    sta z:ram_7E0000
    ldy #.loword(Gfx_WeaponTiles+10320)
    lda #^(Gfx_WeaponTiles+10320)
    jsl Gfx_ExpandTilesForActor
    rep #$20
    lda z:mapId
    and #$00FF
    ora #$0C00
    jsl Event_TriggerFar
    rts
@loc_C1DC31:
    phx
    jsr Menu_StartItemEffect
    plx
    rts

sub_C1DC37:
    rts

; Menu result kind 1 (spell chosen): unless menuResultId bit 7 is set, the character in its bits
; 0-1 starts casting (Spell_StartCasting with X = that character's actor).
Menu_ApplySpellResult:
    lda a:menuResultId
    bpl @loc_C1DC3E
    rts
@loc_C1DC3E:
    .a8
    and #$03
    asl a
    xba
    lda #$00
    tax
    jmp Spell_StartCasting

; Starts the effect of item menuResultId on the character in menuResultTarget (bits 0-1), unless
; an effect already runs on it: clears +$110 and pendingSpellHit, item id to +$121, the user
; (menuResultCharacters) to pendingSpellCaster, Item_LoadEffectTiles (X = item * 16),
; Item_BeginUseEffect, then Actor_LoadEffectColorSet.
Menu_StartItemEffect:
    lda a:menuResultTarget
    .a8
    and #$03
    asl a
    xba
    lda #$00
    tay
    sep #$20
    lda a:.loword(actors+Actor::effectState),y
    beq @loc_C1DC5A
    rts
@loc_C1DC5A:
    lda #$00
    sta a:.loword(actors+272),y
    sta a:.loword(actors+Actor::pendingSpellHit),y
    lda a:menuResultId
    sta a:.loword(actors+289),y
    lda a:menuResultCharacters
    and #$03
    asl a
    xba
    lda #$00
    rep #$20
    .a16
    sta a:.loword(actors+Actor::pendingSpellCaster),y
    lda a:menuResultId
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    tax
    phx
    phy
    jsr Item_LoadEffectTiles
    ply
    plx
    jsl Item_BeginUseEffect
    jmp Actor_LoadEffectColorSet

; Places the party when a map is entered (from C0:BC20): positions the three
; characters at the entrance, loads their type records and palettes, reads the
; ground under them and starts the walk-in.
Party_InitForMap:
    jsl AnimScript_LoadSpeedTable
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$CB00
    ldx #$03FE
@loc_C1DCA2:
    sta a:tileStreamList,x
    dex
    dex
    bpl @loc_C1DCA2
    ldx #$01FE
@loc_C1DCAC:
    stz a:.loword(weaponTrails),x
    dex
    dex
    bpl @loc_C1DCAC
    rep #$20
    lda #$0C00
    sta a:.loword(actors+110)
    lda #$0C20
    sta a:.loword(actors+622)
    lda #$0C40
    sta a:.loword(actors+1134)
    lda #$0C60
    sta a:.loword(actors+Actor::effectStreamPtr)
    lda #$0CB0
    sta a:.loword(actors+$200+Actor::effectStreamPtr)
    lda #$0D00
    sta a:.loword(actors+$400+Actor::effectStreamPtr)
    lda #$23C0
    eor z:spritePaletteShift
    sta a:.loword(actors+138)
    lda #$25C8
    eor z:spritePaletteShift
    sta a:.loword(actors+650)
    lda #$27E0
    eor z:spritePaletteShift
    sta a:.loword(actors+1162)
    lda #$0144
    eor z:spritePaletteShift
    sta a:.loword(actors+134)
    lda #$0168
    eor z:spritePaletteShift
    sta a:.loword(actors+646)
    lda #$018C
    eor z:spritePaletteShift
    sta a:.loword(actors+1158)
    jsr Party_InitPaletteOffsets
    ldx #$0000
    jsr Party_InitCharacter
    ldx #$0200
    jsr Party_InitCharacter
    ldx #$0400
    jsr Party_InitCharacter
    sep #$20
    .a8
    lda #$08
    sta a:.loword(actors+30)
    lda #$04
    sta a:.loword(actors+542)
    lda #$00
    sta a:.loword(actors+1054)
    lda #$01
    jsr Party_FindControllerOfCharacter
    sta a:.loword(actors+Actor::controllerMask)
    lda #$02
    jsr Party_FindControllerOfCharacter
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::controllerMask)
    lda #$04
    jsr Party_FindControllerOfCharacter
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::controllerMask)
    jsr Party_ReadGroundTiles
    jsr Party_StartEntryWalk
    jsr Party_StartAiForUncontrolled
    rep #$20
    .a16
    lda a:lastDoor
    bne @loc_C1DD64
    sep #$20
    .a8
    lda #$80
    sta a:.loword(actors+Actor::displayFlags)
    sta a:.loword(actors+$200+Actor::displayFlags)
    sta a:.loword(actors+$400+Actor::displayFlags)
@loc_C1DD64:
    plb
    rtl

; Starts the entrance walk of the party in the entrance's direction.
Party_StartEntryWalk:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda z:mapChangeFlags
    and #$03
    bne @loc_C1DDAC
    lda z:doorWalkMode
    bne @loc_C1DD77
    rts
@loc_C1DD77:
    pha
    lda #$20
    sta z:mapChangeState
    pla
    cmp #$05
    bcs @loc_C1DDA9
    lda z:doorMode
    bmi @loc_C1DD91
    lda a:.loword(actors+Actor::facing),x
    bmi @loc_C1DDA6
    beq @loc_C1DD95
    lsr a
    bcs @loc_C1DD9C
    bcc @loc_C1DDA3
@loc_C1DD91:
    and #$60
    bne @loc_C1DD98
@loc_C1DD95:
    brl Party_EnterFromBottom
@loc_C1DD98:
    cmp #$20
    bne @loc_C1DD9F
@loc_C1DD9C:
    brl Party_EnterFromTop
@loc_C1DD9F:
    cmp #$40
    bne @loc_C1DDA6
@loc_C1DDA3:
    brl Party_EnterFromLeft
@loc_C1DDA6:
    brl Party_EnterFromRight
@loc_C1DDA9:
    brl Party_SetEntryDirection
@loc_C1DDAC:
    and #$02
    bne @loc_C1DDB4
    lda #$28
    bra @loc_C1DDB6
@loc_C1DDB4:
    lda #$A8
@loc_C1DDB6:
    sta a:.loword(actors+Actor::hideTimer)
    sta a:.loword(actors+$200+Actor::hideTimer)
    sta a:.loword(actors+$400+Actor::hideTimer)
    lda z:eventTriggerActor+1
    beq @loc_C1DDED
    cmp #$02
    beq @loc_C1DDDA
    lda #$82
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    sta a:.loword(actors+Actor::xSpeed)
    lda #$08
    sta a:.loword(actors+Actor::moveTimer)
    lda #$12
    sta a:.loword(actors+$200+Actor::moveTimer)
    rts
@loc_C1DDDA:
    lda #$82
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    sta a:.loword(actors+Actor::xSpeed)
    lda #$08
    sta a:.loword(actors+Actor::moveTimer)
    lda #$12
    sta a:.loword(actors+$400+Actor::moveTimer)
    rts
@loc_C1DDED:
    lda #$82
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    lda #$08
    sta a:.loword(actors+$400+Actor::moveTimer)
    lda #$12
    sta a:.loword(actors+$200+Actor::moveTimer)
    rts

; Starts the AI of every character no controller drives.
Party_StartAiForUncontrolled:
    rep #$10
    .i16
    ldx #$0000
    jsr Actor_StartAiIfUncontrolled
    ldx #$0200
    jsr Actor_StartAiIfUncontrolled
    ldx #$0400

; Starts the actor's AI if controllerMask is 0. In: X = actor.
Actor_StartAiIfUncontrolled:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @loc_C1DE26
    bmi @loc_C1DE26
    lda a:.loword(actors+Actor::controllerMask),x
    bne @loc_C1DE26
    lda a:.loword(actors+Actor::typeId),x
    jsl Ai_StartFar
@loc_C1DE26:
    rts

; Sets the party's entry direction from the entrance record and dispatches to
; Party_EnterFrom*.
Party_SetEntryDirection:
    rep #$10
    .i16
    ldy #$8200
    .a8
    cmp #$0B
    beq @loc_C1DE4F
    ldy #$0200
    cmp #$0C
    beq @loc_C1DE4F
    ldy #$0282
    cmp #$0D
    beq @loc_C1DE4F
    ldy #$8202
    cmp #$0E
    beq @loc_C1DE4F
    ldy #$0202
    cmp #$0F
    beq @loc_C1DE4F
    ldy #$8282
@loc_C1DE4F:
    rep #$20
    .a16
    tya
    sta a:.loword(actors+Actor::xSpeed)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    sep #$20
    .a8
    lda #$0C
    sta a:.loword(actors+Actor::moveTimer)
    sta a:.loword(actors+$200+Actor::moveTimer)
    sta a:.loword(actors+$400+Actor::moveTimer)
    rts

; Entry from the top edge: puts the party on the top of the view, walking down.
Party_EnterFromTop:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraY1
    bcc @loc_C1DE79
    lda z:cameraY2
@loc_C1DE79:
    sta a:.loword(actors+Actor::yPos)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::yPos)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::yPos)
    lda #$0200
    bra Party_SetEntryVelocity

; Entry from the bottom edge: puts the party at the view top + $E0, walking up.
Party_EnterFromBottom:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraY1
    bcc @loc_C1DE97
    lda z:cameraY2
@loc_C1DE97:
    clc
    adc #$00E0
    cmp z:layer1PixelHeight
    bcc @loc_C1DEA1
    sbc z:layer1PixelHeight
@loc_C1DEA1:
    sta a:.loword(actors+Actor::yPos)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::yPos)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::yPos)
    lda #$8200
    bra Party_SetEntryVelocity

; Entry from the left edge: puts the party on the left of the view, walking right.
Party_EnterFromLeft:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraX1
    bcc @loc_C1DEBF
    lda z:cameraX2
@loc_C1DEBF:
    sta a:.loword(actors+Actor::xPos)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xPos)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xPos)
    lda #$0002
    bra Party_SetEntryVelocity

; Entry from the right edge: puts the party at the view left + $100, walking left.
Party_EnterFromRight:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraX1
    bcc @loc_C1DEDD
    lda z:cameraX2
@loc_C1DEDD:
    clc
    adc #$0100
    cmp z:layer1PixelWidth
    bcc @loc_C1DEE7
    sbc z:layer1PixelWidth
@loc_C1DEE7:
    sta a:.loword(actors+Actor::xPos)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xPos)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xPos)
    lda #$0082

; Common tail of Party_EnterFrom*: stores the walk speeds for all three characters.
Party_SetEntryVelocity:
    sta a:.loword(actors+Actor::xSpeed)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    sep #$20
    .a8
    lda #$24
    sta a:.loword(actors+Actor::moveTimer)
    sta a:.loword(actors+$200+Actor::moveTimer)
    sta a:.loword(actors+$400+Actor::moveTimer)
    rts

; Finds the controller that drives character A.
; In: A = character bit. Out: X = controller (0-2), carry set if none.
Party_FindControllerOfCharacter:
    bit z:controllerCharMask
    bne @loc_C1DF19
    bit z:controllerCharMask+1
    bne @loc_C1DF1C
    bit z:controllerCharMask+2
    bne @loc_C1DF1F
    .a8
    lda #$00
    rts
@loc_C1DF19:
    lda #$01
    rts
@loc_C1DF1C:
    lda #$02
    rts
@loc_C1DF1F:
    lda #$04
    rts

; Far entry of Actor_ReadGroundTile.
Actor_ReadGroundTileFar:
    jsr Actor_ReadGroundTile
    rtl

; Reads the ground tile under each of the three characters.
Party_ReadGroundTiles:
    rep #$10
    .i16
    ldx #$0000
    jsr Actor_ReadGroundTile
    ldx #$0200
    jsr Actor_ReadGroundTile
    ldx #$0400

; Reads the map tile under the actor (7F:0000 / 7F:4000 tile maps, attributes
; 7F:B800 / 7F:BC00) and stores layer flags, $8E and groundTile. In: X = actor.
Actor_ReadGroundTile:
    rep #$30
    .a16
    .i16
    lda a:.loword(actors+Actor::xPos),x
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:ram_7E0000
    lda a:.loword(actors+Actor::yPos),x
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:ram_7E0000
    tay
    sep #$20
    .a8
    lda #$7F
    sta z:ram_7E0006
    sta z:ram_7E0009
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    bcc @loc_C1DF6A
    lda #$4000
    sta z:ram_7E0004
    lda #$BC00
    sta z:ram_7E0007
    bra @loc_C1DF74
@loc_C1DF6A:
    lda #$0000
    sta z:ram_7E0004
    lda #$B800
    sta z:ram_7E0007
@loc_C1DF74:
    lda [ram_7E0004],y
    sta z:ram_7E0000
    and #$00FF
    asl a
    asl a
    tay
    lda [ram_7E0007],y
    sep #$20
    .a8
    and #$03
    ora a:.loword(actors+Actor::layerFlags),x
    sta a:.loword(actors+Actor::layerFlags),x
    xba
    and #$07
    sta a:.loword(actors+142),x
    lda z:ram_7E0000
    sta a:.loword(actors+Actor::groundTile),x
    rts

; Gives the three characters their palette rows (paletteOffset).
Party_InitPaletteOffsets:
    rep #$30
    .a16
    .i16
    lda #$0022
    ldy z:spritePaletteShift
    beq @loc_C1DFA2
    eor #$0080
@loc_C1DFA2:
    sta a:.loword(actors+Actor::paletteOffset)
    clc
    adc #$0020
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::paletteOffset)
    clc
    adc #$0020
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::paletteOffset)
    lda #$0002
    ldy z:spritePaletteShift
    beq @loc_C1DFBD
    eor #$0080
@loc_C1DFBD:
    sta a:.loword(actors+Actor::colorSetOffset)
    clc
    adc #$000A
    sta a:.loword(actors+$200+Actor::colorSetOffset)
    clc
    adc #$000A
    sta a:.loword(actors+$400+Actor::colorSetOffset)
    rts

; Far entry of Object_LoadTypeRecord.
Object_LoadTypeRecordFar:
    jsr Object_LoadTypeRecord
    rtl

; Copies the 16-byte type record of typeId from Ai_TypeTable into typeRecord and
; derives tileBase (record word 0 & $3FF, * $40) and tileBank ($D5 + bits 2-4 of
; record byte 1). In: X = actor.
Object_LoadTypeRecord:
    rep #$20
    .a16
    phy
    lda #$0008
    sta z:ram_7E0000
    lda a:.loword(actors+Actor::typeId),x
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    phx
    txy
    tax
@loc_C1DFE8:
    lda f:Ai_TypeTable,x
    sta a:.loword(actors+Actor::typeRecord),y
    inx
    inx
    iny
    iny
    dec z:ram_7E0000
    bne @loc_C1DFE8
    plx
    lda a:.loword(actors+Actor::typeRecord+7),x
    sta a:.loword(actors+Actor::attackAnimTable),x
    lda a:.loword(actors+Actor::typeRecord),x
    and #$03FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:.loword(actors+Actor::tileBase),x
    sep #$20
    .a8
    lda a:.loword(actors+Actor::typeRecord+1),x
    lsr a
    lsr a
    and #$07
    clc
    adc #$D5
    sta a:.loword(actors+Actor::tileBank),x
    ply
    rts

; Far entry of Actor_LoadPalette.
Actor_LoadPaletteFar:
    jsr Actor_LoadPalette
    rtl

; Loads the actor's palette from its type record into its palette row.
Actor_LoadPalette:
    sep #$20
    .a8
    phy
    .i16
    cpx #$0600
    bcs @loc_C1E03A
    lda a:.loword(actors+Actor::status+1),x
    bit #$20
    beq @loc_C1E03A
    phx
    pla
    pla
    lsr a
    clc
    adc #$E7
    bra @loc_C1E040
@loc_C1E03A:
    lda a:.loword(actors+Actor::typeId),x
    stz a:.loword(actors+Actor::colorCycle),x
@loc_C1E040:
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    ldy a:.loword(actors+Actor::paletteOffset),x
    rep #$20
    .a16
    lda #$000F
    sta z:ram_7E0000
    phx
    lda f:RDMPYL
    tax
@loc_C1E05A:
    lda f:Pal_Sprites,x
    sta a:spritePaletteShadow,y
    sta a:.loword(spritePaletteCopy),y
    iny
    iny
    inx
    inx
    dec z:ram_7E0000
    bne @loc_C1E05A
    plx
    ply
    rts

; Sets up one character: type record, frame bank, palette, HUD entry.
; In: X = actor.
Party_InitCharacter:
    jsr Actor_LoadPalette
    jsr Object_LoadTypeRecord
    jsl Actor_ClearMotionState
    sep #$20
    .a8
    stz a:.loword(actors+47),x
    stz a:.loword(actors+Actor::attackLevel),x
    lda z:doorMode
    bpl @loc_C1E094
    asl a
    asl a
    rol a
    rol a
    and #$03
    cmp #$03
    bne @loc_C1E091
    lda #$82
@loc_C1E091:
    sta a:.loword(actors+Actor::facing),x
@loc_C1E094:
    sep #$20
    lda #$01
    sta a:.loword(actors+Actor::framePieceCount),x
    lda #$D2
    sta a:.loword(actors+Actor::frameBank),x
    lda z:doorOnLayer2
    bit z:mapChangeFlags
    bpl @loc_C1E0A9
    lda a:.loword(cameraSaveState+10)
@loc_C1E0A9:
    and #$80
    sta a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraX1
    ldy z:cameraY1
    bcc @loc_C1E0BB
    lda z:cameraX2
    ldy z:cameraY2
@loc_C1E0BB:
    clc
    adc #$0080
    cmp z:layer1PixelWidth
    bcc @loc_C1E0C5
    sbc z:layer1PixelWidth
@loc_C1E0C5:
    sta a:.loword(actors+Actor::xPos),x
    tya
    clc
    adc #$0072
    cmp z:layer1PixelHeight
    bcc @loc_C1E0D3
    sbc z:layer1PixelHeight
@loc_C1E0D3:
    sta a:.loword(actors+Actor::yPos),x
    rts

; Far entry of Hud_RebuildSynced.
Hud_RebuildFar:
    jsr Hud_Rebuild
    rtl

; Rebuilds the HUD with the screen blanked between two NMIs.
Hud_RebuildSynced:
    jsr Hud_ResetRecords
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    jsr Nmi_RequestAndWait
    jsr Hud_ClearTilemap
    jsr Hud_DrawFrames
    jsr Nmi_RequestAndWait
    jsr Hud_DrawNumbers
    jsr Hud_LoadIconTiles
    plb
    rts

; Sets nmiRequest = 2 and waits until the NMI handler clears it.
Nmi_RequestAndWait:
    sep #$20
    .a8
    lda #$02
    sta z:nmiRequest
@loc_C1E0FF:
    bit z:nmiRequest
    bne @loc_C1E0FF
    rts

; Redraws the HUD: frames, numbers, icons.
Hud_Rebuild:
    jsr Hud_ResetRecords
    jsr Hud_ClearTilemap
    jsr Hud_DrawFrames
    jsr Hud_DrawNumbers
    jmp Hud_LoadIconTiles

; Draws the HUD frames for the characters in the party.
Hud_DrawFrames:
    sep #$20
    .a8
    lda f:eventFlags
    bne @loc_C1E11C
    rts
@loc_C1E11C:
    rep #$10
    .i16
    lda f:actors+Actor::slotState
    bmi @loc_C1E126
    bne @loc_C1E137
@loc_C1E126:
    lda f:actors+$200+Actor::slotState
    bmi @loc_C1E12E
    bne @loc_C1E154
@loc_C1E12E:
    lda f:actors+$400+Actor::slotState
    bmi @loc_C1E136
    bne @loc_C1E17A
@loc_C1E136:
    rts
@loc_C1E137:
    lda f:actors+$200+Actor::slotState
    bmi @loc_C1E13F
    bne @loc_C1E149
@loc_C1E13F:
    lda f:actors+$400+Actor::slotState
    bmi @loc_C1E15E
    bne @loc_C1E1AF
    beq @loc_C1E15E
@loc_C1E149:
    lda f:actors+$400+Actor::slotState
    bmi @loc_C1E18C
    beq @loc_C1E18C
    brl @loc_C1E1F5
@loc_C1E154:
    lda f:actors+$400+Actor::slotState
    bmi @loc_C1E16C
    bne @loc_C1E1D2
    beq @loc_C1E16C
@loc_C1E15E:
    lda #$4D
    sta a:hudCharacters+5
    lda f:actors+Actor::controllerMask
    ldy #$0024
    bra @loc_C1E186
@loc_C1E16C:
    lda #$4D
    sta a:hudCharacters+21
    lda f:actors+1*.sizeof(Actor)+Actor::controllerMask
    ldy #$0028
    bra @loc_C1E186
@loc_C1E17A:
    lda #$4D
    sta a:hudCharacters+37
    lda f:actors+2*.sizeof(Actor)+Actor::controllerMask
    ldy #$002C
@loc_C1E186:
    ldx #$5B2B
    brl Hud_DrawFrame
@loc_C1E18C:
    lda #$48
    sta a:hudCharacters+5
    lda #$52
    sta a:hudCharacters+21
    lda f:actors+Actor::controllerMask
    ldx #$5B26
    ldy #$0024
    jsr Hud_DrawFrame
    lda f:actors+1*.sizeof(Actor)+Actor::controllerMask
    ldx #$5B30
    ldy #$0028
    bra Hud_DrawFrame
@loc_C1E1AF:
    lda #$48
    sta a:hudCharacters+5
    lda #$52
    sta a:hudCharacters+37
    lda f:actors+Actor::controllerMask
    ldx #$5B26
    ldy #$0024
    jsr Hud_DrawFrame
    lda f:actors+2*.sizeof(Actor)+Actor::controllerMask
    ldx #$5B30
    ldy #$002C
    bra Hud_DrawFrame
@loc_C1E1D2:
    lda #$48
    sta a:hudCharacters+21
    lda #$52
    sta a:hudCharacters+37
    lda f:actors+1*.sizeof(Actor)+Actor::controllerMask
    ldx #$5B26
    ldy #$0028
    jsr Hud_DrawFrame
    lda f:actors+2*.sizeof(Actor)+Actor::controllerMask
    ldx #$5B30
    ldy #$002C
    bra Hud_DrawFrame
@loc_C1E1F5:
    lda #$43
    sta a:hudCharacters+5
    lda #$4D
    sta a:hudCharacters+21
    lda #$57
    sta a:hudCharacters+37
    lda f:actors+Actor::controllerMask
    ldx #$5B21
    ldy #$0024
    jsr Hud_DrawFrame
    lda f:actors+1*.sizeof(Actor)+Actor::controllerMask
    ldx #$5B2B
    ldy #$0028
    jsr Hud_DrawFrame
    lda f:actors+2*.sizeof(Actor)+Actor::controllerMask
    ldx #$5B35
    ldy #$002C

; Copies one HUD frame (tiles from D2:7E30) to VRAM. In: X = character.
Hud_DrawFrame:
    pha
    stx z:ram_7E0000
    stx a:VMADDL
    .a8
    lda #$80
    sta a:VMAIN
    rep #$20
    .a16
    .i16
    ldx #$0000
@loc_C1E238:
    lda f:Hud_FrameRows,x
    sta a:VMDATAL
    inx
    inx
    cpx #$0014
    bcc @loc_C1E238
    lda z:ram_7E0000
    clc
    adc #$0020
    sta a:VMADDL
@loc_C1E24F:
    lda f:Hud_FrameRows,x
    sta a:VMDATAL
    inx
    inx
    cpx #$0028
    bcc @loc_C1E24F
    lda z:ram_7E0000
    clc
    adc #$0040
    sta a:VMADDL
@loc_C1E266:
    lda f:Hud_FrameRows,x
    sta a:VMDATAL
    inx
    inx
    cpx #$003C
    bcc @loc_C1E266
    sep #$20
    .a8
    ldx z:ram_7E0000
    inx
    stx a:VMADDL
    pla
    beq @loc_C1E291
    lsr a
    bcs @loc_C1E289
    lsr a
    bcs @loc_C1E28D
    lda #$23
    bra @loc_C1E293
@loc_C1E289:
    lda #$21
    bra @loc_C1E293
@loc_C1E28D:
    lda #$22
    bra @loc_C1E293
@loc_C1E291:
    lda #$16
@loc_C1E293:
    sta a:VMDATAL
    rep #$20
    .a16
    lda z:ram_7E0000
    clc
    adc #$0024
    sta a:VMADDL
    tya
    sep #$20
    .a8
    bit z:mapHeaderFlags
    bmi @loc_C1E2AA
    bvc @loc_C1E2AC
@loc_C1E2AA:
    lda #$24
@loc_C1E2AC:
    sta a:VMDATAH
    sta a:VMDATAH
    sta a:VMDATAH
    sta a:VMDATAH
    sta a:VMDATAH
    rts

; No caller found (tier 2): runs Hud_ClearTilemap once for each present character that no controller
; drives (X = actor, which Hud_ClearTilemap ignores). Left automatic: purpose unclear.
sub_C1E2BC:
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$7E
    pha
    plb
    ldx #$0000
@loc_C1E2C8:
    lda a:.loword(actors+Actor::slotState),x
    beq @loc_C1E2D7
    bmi @loc_C1E2D7
    lda a:.loword(actors+Actor::controllerMask),x
    bne @loc_C1E2D7
    jsr Hud_ClearTilemap
@loc_C1E2D7:
    rep #$20
    .a16
    txa
    clc
    adc #$0200
    cmp #$0600
    bcc @loc_C1E2C8
    plb
    rts

; Clears the HUD tilemap ($60 words at VRAM $5B20).
Hud_ClearTilemap:
    sep #$20
    .a8
    lda #$80
    sta a:VMAIN
    rep #$30
    .a16
    .i16
    lda #$5B20
    sta a:VMADDL
    ldy #$0060
@loc_C1E2F7:
    stz a:VMDATAL
    dey
    bne @loc_C1E2F7
    rts

; Clears hudCharacters so every HUD entry is redrawn.
Hud_ResetRecords:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$2E
    lda #$0000
@loc_C1E307:
    sta a:hudCharacters,x
    dex
    bpl @loc_C1E307
    sep #$20
    .a8
    lda #$17
    sta a:hudCharacters+6
    sta a:hudCharacters+22
    sta a:hudCharacters+38
    lda #$28
    sta a:hudCharacters+7
    sta a:hudCharacters+23
    sta a:hudCharacters+39
    rts

; Redraws the HUD numbers (far-callable through C1:80BA).
Hud_RedrawNumbers:
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    jsr Nmi_RequestAndWait
    jsr Hud_DrawNumbers
    plb
    rts

; Far entry of Hud_DrawNumbers (no caller found).
Hud_DrawNumbersFar:
    jsr Hud_DrawNumbers
    rtl

; Draws the HP numbers of the characters whose values changed. Does nothing
; while event flag 0 is clear.
Hud_DrawNumbers:
    sep #$20
    .a8
    lda f:eventFlags
    bne @loc_C1E342
    rts
@loc_C1E342:
    rep #$10
    .i16
    stz a:VMAIN
    lda a:hudCharacters+5
    beq @loc_C1E352
    ldx #$0000
    jsr Hud_DrawHpPair
@loc_C1E352:
    lda a:hudCharacters+21
    beq @loc_C1E35D
    ldx #$0200
    jsr Hud_DrawHpPair
@loc_C1E35D:
    lda a:hudCharacters+37
    beq @loc_C1E368
    ldx #$0400
    jsr Hud_DrawHpPair
@loc_C1E368:
    rts

; Draws "hp/hpMax" for one character. In: X = actor.
Hud_DrawHpPair:
    rep #$20
    .a16
    stz z:hudLeftAlign
    and #$00FF
    ora #$5B00
    sec
    sbc #$0020
    sta a:VMADDL
    lda f:actors+Actor::hp,x
    jsr Hud_DrawNumber
    .a8
    lda #$12
    sta a:VMDATAL
    dec z:hudLeftAlign
    stz z:hudBlanksSkipped
    rep #$20
    .a16
    lda f:actors+Actor::hpMax,x

; Draws a decimal number into the HUD tilemap. In: A = value.
Hud_DrawNumber:
    tay
    sep #$20
    .a8
    jsr Math_DivideBy10
    sta z:hudDigitOnes
    stz z:hudDigitShown
    ldy a:RDDIVL
    jsr Math_DivideBy10
    sta z:hudDigitTens
    lda a:RDDIVL
    bne @loc_C1E3B6
    bit z:hudLeftAlign
    bpl @loc_C1E3AF
    inc z:hudBlanksSkipped
    bra @loc_C1E3BE
@loc_C1E3AF:
    lda #$13
    sta a:VMDATAL
    bra @loc_C1E3BE
@loc_C1E3B6:
    clc
    adc #$08
    sta a:VMDATAL
    dec z:hudDigitShown
@loc_C1E3BE:
    lda z:hudDigitTens
    bne @loc_C1E3D5
    bit z:hudDigitShown
    bmi @loc_C1E3D5
    bit z:hudLeftAlign
    bpl @loc_C1E3CE
    inc z:hudBlanksSkipped
    bra @loc_C1E3DD
@loc_C1E3CE:
    lda #$13
    sta a:VMDATAL
    bra @loc_C1E3DD
@loc_C1E3D5:
    clc
    adc #$08
    sta a:VMDATAL
    dec z:hudDigitShown
@loc_C1E3DD:
    lda z:hudDigitOnes
    clc
    adc #$08
    sta a:VMDATAL
    bit z:hudLeftAlign
    bpl @loc_C1E3F9
    lda #$13
    dec z:hudBlanksSkipped
    bmi @loc_C1E3F9
    sta a:VMDATAL
    dec z:hudBlanksSkipped
    bmi @loc_C1E3F9
    sta a:VMDATAL
@loc_C1E3F9:
    rts

; Divides A by 10 with the hardware divider.
; Out: A = remainder, RDDIVL = quotient.
Math_DivideBy10:
    sty a:WRDIVL
    .a8
    lda #$0A
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDMPYL
    rts
