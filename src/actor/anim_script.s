; actor/anim_script.s
; C1:D42A-C1:D942  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Collision_TestBoxOverlap, AnimScript_Cmd4Byte, Actor_ScreenXToPan, AnimScript_Cmd3Byte
.export AnimScript_Cmd1Byte, AnimScript_ExecCmd1Byte, AnimScript_Cmd2Byte, AnimScript_ExecCmd2Byte
.export Actor_RestorePalette, Actor_LoadPaletteById

; Tests whether two boxes overlap (weapon / hurt / guard boxes, Party_TestWeaponBoxes).
; In: contactDistX/Y = x/y distance between the actors with the direction signs in
; contactObjectSideX/Y bit 7, boxAOffset and boxBOffset = the two boxes' x/y offsets, boxASize and
; boxBSize = their sizes (summed and halved into boxASize here). Out: carry clear = overlap,
; carry set = apart. Leaves 8-bit A. RTS.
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
    bmi @otherSideX
    lda z:boxAOffset
    eor #$FF
    sec
    adc z:boxBOffset
    bra @testOffsetX
@otherSideX:
    lda z:boxBOffset
    eor #$FF
    sec
    adc z:boxAOffset
@testOffsetX:
    bmi @negativeOffsetX
    clc
    adc z:contactDistX
    cmp z:boxASize
    bcc @testY
@apart:
    rts
@negativeOffsetX:
    clc
    adc z:contactDistX
    bpl @compareX
    eor #$FF
    inc a
@compareX:
    cmp z:boxASize
    bcs @apart
@testY:
    bit z:contactObjectSideY
    bmi @otherSideY
    lda z:boxAOffset+1
    eor #$FF
    sec
    adc z:boxBOffset+1
    bra @testOffsetY
@otherSideY:
    lda z:boxBOffset+1
    eor #$FF
    sec
    adc z:boxAOffset+1
@testOffsetY:
    bmi @negativeOffsetY
    clc
    adc z:contactDistY
    cmp z:boxASize+1
    rts
@negativeOffsetY:
    clc
    adc z:contactDistY
    bpl @compareY
    eor #$FF
    inc a
@compareY:
    cmp z:boxASize+1
    rts

; Animation-script command with 3 operand bytes ($F8-$FA; AnimScript_Run handles $FB-$FF itself).
; Steps animScriptPtr by 4 and copies the operands to animCmdOperands. In: A = command, X = actor,
; [animScriptPtr] = script. $F8: zSpeed = operand 3, xSpeed = operand 2 (two's complement turned into
; sign-magnitude, mirrored by facing bit 7), ySpeed = operand 1 (same conversion). $F9: play sound
; effect (operands: effect, volume) panned by the actor's screenX; it has only 2 operands, so the
; pointer is stepped back by 1. $FA: nothing beyond the step. RTL.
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
    bne @notF8
    lda z:animCmdOperands+2
    sta a:.loword(actors+Actor::zSpeed),x
    lda a:.loword(actors+Actor::facing),x
    and #FACING_LEFT_BIT
    sta z:animFacingBit
    lda z:animCmdOperands+1
    bpl @applyFacingX
    eor #$7F
    inc a
    ora #$80
@applyFacingX:
    eor z:animFacingBit
    cmp #$80
    bne @storeXSpeed
    lda #$00
@storeXSpeed:
    sta a:.loword(actors+Actor::xSpeed),x
    lda z:animCmdOperands
    bpl @testZeroY
    eor #$FF
    inc a
    ora #$80
@testZeroY:
    cmp #$80
    bne @storeYSpeed
    lda #$00
@storeYSpeed:
    sta a:.loword(actors+Actor::ySpeed),x
    rtl
@notF8:
    cmp #$F9
    bne @done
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
@done:
    ; Never runs: no animation script uses command $FA, and no effect script uses $FB-$FE.
    rtl

; Sound pan for AnimScript $F9: both paths give Actor_ScreenXToPan's result (the non-zero path also
; loads pendingSpellCaster into Y but restores Y at once). In: X = actor; Z flag from the caller's load
; of the volume operand. Out: A = pan byte, soundPan / soundPanNibble set. Y preserved. RTS.
AnimScript_GetSoundPan:
    beq Actor_ScreenXToPan
    lda a:.loword(actors+Actor::screenX),x
    .a8
    and #$F0
    sta a:soundPanNibble
    phy
    ldy a:.loword(actors+Actor::pendingSpellCaster),x
    lda a:.loword(actors+Actor::screenX),x
    ply
    bra Actor_StorePan

; Turns the high nibble of the actor's screenX into a pan byte with that nibble in both halves.
; In: X = actor. Out: A and soundPan = pan byte, soundPanNibble = nibble. RTS.
Actor_ScreenXToPan:
    lda a:.loword(actors+Actor::screenX),x
    .a8
    and #$F0
    sta a:soundPanNibble

; In: A = nibble in bits 4-7, also stored in soundPanNibble. Out: A = soundPan = nibble in both halves. RTS.
Actor_StorePan:
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:soundPanNibble
    sta a:soundPan
    rts

; Animation-script command with 2 operand bytes ($F0-$F7); steps animScriptPtr by 3, operands
; to animCmdOperands. In: A = command, X = actor. $F0: zSpeed from operand 2's low nibble, xSpeed
; (mirrored by facing) and ySpeed from operand 1's low / high nibble (values 9-15 are negative, 8
; gives 0; zSpeed reads 9-15 as -1..-7, xSpeed/ySpeed as -7..-1).
; $F1: script call: animCallActive++, the return position goes to animReturnPos and the operand word
; becomes animScriptPtr. $F2-$F7: colour math: TS = tsShadow & $F8, CGADSUB = $23 | operand 2 bit 7,
; COLDATA = operand 1, colourMathTimer = (operand 2 & $7F) + 1, screenEffects bit 4. RTL.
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
    bne @notF0
    lda z:animCmdOperands+1
    and #$0F
    cmp #$08
    bcc @storeZSpeed
    eor #$F7
    inc a
@storeZSpeed:
    sta a:.loword(actors+Actor::zSpeed),x
    lda a:.loword(actors+Actor::facing),x
    and #FACING_LEFT_BIT
    sta z:animFacingBit
    lda z:animCmdOperands
    and #$0F
    cmp #$08
    bcc @applyFacingX
    eor #$87
    inc a
    and #$87
@applyFacingX:
    eor z:animFacingBit
    cmp #$80
    bne @storeXSpeed
    lda #$00
@storeXSpeed:
    sta a:.loword(actors+Actor::xSpeed),x
    lda z:animCmdOperands
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @testZeroY
    eor #$87
    inc a
    and #$87
@testZeroY:
    cmp #$80
    bne @storeYSpeed
    lda #$00
@storeYSpeed:
    sta a:.loword(actors+Actor::ySpeed),x
    rtl
@notF0:
    cmp #$F1
    bne @colourMath
    inc a:.loword(actors+Actor::animCallActive),x
    rep #$20
    .a16
    lda z:animScriptPtr
    sta a:.loword(actors+Actor::animReturnPos),x
    lda z:animCmdOperands
    sta z:animScriptPtr
    rtl
@colourMath:
    lda z:tsShadow
    .a8
    and #$FF ^ (LAYER_BG1|LAYER_BG2|LAYER_BG3)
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

; Animation-script command without operand ($80-$AF; AnimScript_Run sends $B0-$EF to Cmd2Byte,
; $F0-$F7 to Cmd3Byte, $F8-$FA to Cmd4Byte; also the effect interpreter): steps animScriptPtr by 1
; and falls through into AnimScript_ExecCmd1Byte. In: A = command, X = actor.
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

; Runs a 1-byte animation command ($80-$AF; also from AnimScript_ExecCmdFar). In: A = command, X = actor.
; $80 restore the palette (Actor_RestorePalette; set-up objects in slots 3+: colorCycle = $80), $81 baseColorSet
; from the attack record's weapon (Stats_Weapons +4) and load it, $82-$83 load baseColorSet, $84/$85 set
; displayFlags bit 1/0 with shakeTimer = 16, $86/$87 set displayFlags bit 6/5, $88 clear its high nibble,
; $89 clear slotState and offscreen (frees the slot), $8A-$8C screenShake = 0 / $E0 / $60, $8D colorCycle2Delay = 0
; and command $C0 with baseColorSet (restarts colour cycle 2 on it), $8E nothing, $8F-$AA x/y/z speeds from
; animSpeedTable (entry $80 = keep; with diagonalMove set the x value also gives a diagonal ySpeed), $AB-$AF
; moveSkipDelay and moveSkipTimer = command - $AB. RTL; A may come back 16-bit after the palette paths.
AnimScript_ExecCmd1Byte:
    .a8
    cmp #$8F
    bcc @below8F
    brl @speedCmd
@below8F:
    cmp #$88
    bcs @cmd88Up
    cmp #$84
    bcs @cmd84To87
    cmp #$82
    bcs @cmd82To83
    cmp #$80
    bne @cmd81
    bit z:objectSetupMode
    bpl @restorePalette
    .i16
    cpx #3*.sizeof(Actor)
    bcc @restorePalette
    sta a:.loword(actors+Actor::colorCycle),x
    rtl
@cmd81:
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
@restorePalette:
    jsr Actor_RestorePalette
    rtl
@cmd82To83:
    stz a:.loword(actors+Actor::colorCycle2),x
    lda a:.loword(actors+Actor::baseColorSet),x
    jsr Actor_LoadColorSet
    rtl
@cmd84To87:
    cmp #$86
    bcs @cmd86To87
    sec
    sbc #$83
    eor #$03
    ora a:.loword(actors+Actor::displayFlags),x
    sta a:.loword(actors+Actor::displayFlags),x
    lda #$10
    sta a:.loword(actors+Actor::shakeTimer),x
    rtl
@cmd86To87:
    bne @cmd87
    lda #$40
@setDisplayFlag:
    ora a:.loword(actors+Actor::displayFlags),x
    sta a:.loword(actors+Actor::displayFlags),x
    rtl
@cmd87:
    lda #$20
    bra @setDisplayFlag
@cmd88Up:
    bne @cmd89Up
    lda a:.loword(actors+Actor::displayFlags),x
    and #$0F
    sta a:.loword(actors+Actor::displayFlags),x
    rtl
@cmd89Up:
    cmp #$8D
    bcs @cmd8DUp
    cmp #$8A
    bcs @cmd8ATo8C
    stz a:.loword(actors+Actor::slotState),x
    stz a:.loword(actors+Actor::offscreen),x
    rtl
@cmd8ATo8C:
    bne @cmd8BTo8C
    stz z:screenShake
    rtl
@cmd8BTo8C:
    cmp #$8B
    bne @cmd8C
    lda #$E0
    sta z:screenShake
    rtl
@cmd8C:
    ; Never runs (command $8C): no animation script uses command $8C.
    lda #$60
    sta z:screenShake
    rtl
@cmd8DUp:
    bne @done
    stz a:.loword(actors+Actor::colorCycle2Delay),x
    lda a:.loword(actors+Actor::baseColorSet),x
    sta z:animCmdOperands
    lda #$C0
    brl AnimScript_ExecCmd2Byte
@done:
    ; Never runs (command $8E): no animation script uses command $8E.
    rtl
@speedCmd:
    cmp #$AB
    bcs @cmdABUp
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
    and #FACING_LEFT_BIT
    sta z:animFacingBit
    lda a:.loword(animSpeedTable),y
    cmp #$80
    beq @testTableY
    eor z:animFacingBit
    cmp #$80
    bne @storeXSpeed
    lda #$00
@storeXSpeed:
    sta a:.loword(actors+Actor::xSpeed),x
    xba
    lda a:.loword(actors+Actor::diagonalMove),x
    beq @testTableY
    asl a
    xba
    beq @storeDiagonalY
    bcc @storeDiagonalY
    eor #$80
@storeDiagonalY:
    sta a:.loword(actors+Actor::ySpeed),x
@testTableY:
    lda a:.loword(animSpeedTable+1),y
    cmp #$80
    beq @testTableZ
    sta a:.loword(actors+Actor::ySpeed),x
@testTableZ:
    lda a:.loword(animSpeedTable+2),y
    cmp #$80
    beq @speedDone
    sta a:.loword(actors+Actor::zSpeed),x
@speedDone:
    rtl
@cmdABUp:
    sec
    sbc #$AB
    sta a:.loword(actors+Actor::moveSkipDelay),x
    sta a:.loword(actors+Actor::moveSkipTimer),x
    rtl

; Animation-script command with 1 operand byte ($B0-$EF): steps animScriptPtr by 2, the operand goes
; to animCmdOperands, and falls through into AnimScript_ExecCmd2Byte. In: A = command, X = actor.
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

; Runs a 2-byte animation command (also from AnimScript_ExecCmdFar and ExecCmd1Byte $8D). In: A = command,
; X = actor, animCmdOperands = operand. Set-up objects (objectSetupMode bit 7, slots 3+) keep the command
; and operand in colorCycle instead for $B0, $B4 and $C8-$CF.
; $B0 colorCycle = 0 and palette paletteLoadId (= the operand) via Actor_LoadPaletteById; $B1 baseColorSet =
; operand and load it; $B2-$B3 load colour set operand; $B4 colour rotation between the operand's nibbles (colorCycle+1 = high, +3 = low; control $A0, or the high nibble itself, which leaves the cycle off, when it is not below the low one);
; $B5 flash: effectCounter = operand, flashSavedBrightness = brightness, screenEffects bit 2; $B6/$B7 fade
; to brightness 0 / 15 with the operand as delay (screenEffects bit 0); $B9 colorCycle2Delay = operand * 16;
; $BA the same for colour cycle 2 with +3 = low nibble - 1; $BC screenShake = operand; $C0-$C7 colour cycle 2 over sets
; operand .. operand + (command & 3) + 1 (bit 2 of the command = mode bit) and load the first; $C8-$CF the same
; for colorCycle with Actor_LoadPaletteById; $D0 x/y speeds from the nibbles; $D1 ySpeed, $D2 xSpeed
; (mirrored by facing), $D3 zSpeed = operand; $D4 the actor in animReturnPos (if its effectState is 0 or $40)
; is moved onto this one, stopped and given animation = operand. $B8, $BB, $BD-$BF, $D5-$EF: nothing. RTL.
AnimScript_ExecCmd2Byte:
    .a8
    cmp #$C0
    bcc @belowC0
    cmp #$D0
    bcs @cmdD0Up
    brl @cmdC0ToCF
@cmdD0Up:
    cmp #$E0
    bcs @jumpCmdE0Up
    brl @cmdD0ToDF
@jumpCmdE0Up:
    ; Never runs (commands $E0-$EF): no animation script uses command $E0-$EF.
    brl @cmdE0Up
@belowC0:
    cmp #$B8
    bcc @belowB8
    brl @cmdB8Up
@belowB8:
    cmp #$B4
    bcs @cmdB4Up
    cmp #$B2
    bcs @cmdB2Up
    cmp #$B0
    bne @cmdB1
    bit z:objectSetupMode
    bpl @loadPalette
    .i16
    cpx #3*.sizeof(Actor)
    bcc @loadPalette
    sta a:.loword(actors+Actor::colorCycle),x
    sta a:.loword(actors+Actor::colorCycle+2),x
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::colorCycle+1),x
    sta a:.loword(actors+Actor::colorCycle+3),x
    rtl
@cmdB1:
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::baseColorSet),x
    stz a:.loword(actors+Actor::colorCycle2),x
    jsr Actor_LoadColorSet
    rtl
@loadPalette:
    stz a:.loword(actors+Actor::colorCycle),x
    jsr Actor_LoadPaletteById
    rtl
@cmdB2Up:
    stz a:.loword(actors+Actor::colorCycle2),x
    lda z:animCmdOperands
    jsr Actor_LoadColorSet
    rtl
@cmdB4Up:
    beq @cmdB4
    cmp #$B6
    bcs @cmdB6Up
    lda z:animCmdOperands
    sta a:effectCounter
    lda z:brightness
    sta a:flashSavedBrightness
    lda #$04
    tsb z:screenEffects
    rtl
@cmdB4:
    bit z:objectSetupMode
    bpl @startCycle
    cpx #3*.sizeof(Actor)
    bcc @startCycle
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::colorCycle+1),x
    lda #$B4
    bra @storeCycle
@startCycle:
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
    bcs @storeCycle
    lda #$A0
@storeCycle:
    sta a:.loword(actors+Actor::colorCycle),x
    rtl
@cmdB6Up:
    ; Never runs (commands $B6 and $B7): no animation script uses command $B6 or $B7.
    bne @cmdB7
    lda #$00
    beq @startFade
@cmdB7:
    lda #$0F
@startFade:
    sta z:fadeTarget
    lda z:animCmdOperands
    sta z:fadeDelay
    sta z:fadeDelayReload
    lda #$01
    tsb z:screenEffects
    rtl
@cmdB8Up:
    cmp #$B8
    bne @cmdB9Up
    ; Never runs (command $B8): no animation script uses command $B8.
    rtl
@cmdB9Up:
    cmp #$BC
    bcs @cmdBCUp
    cmp #$BA
    bcs @cmdBAUp
    lda z:animCmdOperands
    asl a
    asl a
    asl a
    asl a
    sta a:.loword(actors+Actor::colorCycle2Delay),x
    rtl
@cmdBAUp:
    bne @cmdBB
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
    bcs @storeCycle2
    lda #$A0
@storeCycle2:
    sta a:.loword(actors+Actor::colorCycle2),x
@cmdBB:
    rtl
@cmdBCUp:
    bne @cmdBDUp
    lda z:animCmdOperands
    sta z:screenShake
    rtl
@cmdBDUp:
    ; Never runs (commands $BD-$BF): no animation script uses command $BD, $BE or $BF.
    rtl
@cmdC0ToCF:
    cmp #$C8
    bcs @cmdC8Up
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
    stz a:.loword(actors+Actor::colorCycle2Delay),x
    lda z:animCmdOperands
    jsr Actor_LoadColorSet
    rtl
@cmdC8Up:
    bit z:objectSetupMode
    bpl @startCycleById
    cpx #3*.sizeof(Actor)
    bcc @startCycleById
    sta a:.loword(actors+Actor::colorCycle),x
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::colorCycle+1),x
    rtl
@startCycleById:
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
@cmdD0ToDF:
    cmp #$D0
    bne @cmdD1Up
    ; Never runs (command $D0): no animation script uses command $D0.
    lda a:.loword(actors+Actor::facing),x
    and #FACING_LEFT_BIT
    sta z:animFacingBit
    lda z:animCmdOperands
    and #$0F
    cmp #$08
    bcc @applyFacingX
    eor #$87
    inc a
    and #$87
@applyFacingX:
    eor z:animFacingBit
    cmp #$80
    bne @storeXSpeed
    lda #$00
@storeXSpeed:
    sta a:.loword(actors+Actor::xSpeed),x
    lda z:animCmdOperands
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @testZeroY
    eor #$87
    inc a
    and #$87
@testZeroY:
    cmp #$80
    bne @storeYSpeed
    lda #$00
@storeYSpeed:
    sta a:.loword(actors+Actor::ySpeed),x
    rtl
@cmdD1Up:
    cmp #$D4
    bcs @cmdD4Up
    cmp #$D3
    beq @cmdD3
    xba
    xba
    bit z:animCmdOperands
    bpl @testD1
    xba
    lda z:animCmdOperands
    eor #$FF
    inc a
    ora #$80
    cmp #$80
    bne @storeOperand
    lda #$00
@storeOperand:
    sta z:animCmdOperands
    xba
@testD1:
    cmp #$D1
    bne @cmdD2
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::ySpeed),x
    rtl
@cmdD2:
    lda a:.loword(actors+Actor::facing),x
    and #FACING_LEFT_BIT
    eor z:animCmdOperands
    cmp #$80
    bne @storeXSpeedD2
    lda #$00
@storeXSpeedD2:
    sta a:.loword(actors+Actor::xSpeed),x
    rtl
@cmdD3:
    lda z:animCmdOperands
    sta a:.loword(actors+Actor::zSpeed),x
    rtl
@cmdD4Up:
    bne @done
    ldy a:.loword(actors+Actor::animReturnPos),x
    lda a:.loword(actors+Actor::effectState),y
    beq @moveLinked
    cmp #EFFECT_NUMBER
    bne @done
@moveLinked:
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
    sta a:.loword(actors+Actor::aiWaitAnimEnd),y
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),y
    rtl
@done:
    rtl
@cmdE0Up:
    ; Never runs (commands $E0-$EF): no animation script uses command $E0-$EF.
    rtl

; Copies the actor's 15 palette colours back from spritePaletteCopy to spritePaletteShadow
; (row paletteOffset) and clears colorCycle (a 16-bit store: +1 too). In: X = actor. Y clobbered;
; returns with 16-bit A. RTS.
Actor_RestorePalette:
    rep #$20
    .a16
    lda #$000F
    sta z:paletteColoursLeft
    stz a:.loword(actors+Actor::colorCycle),x
    ldy a:.loword(actors+Actor::paletteOffset),x
@copyLoop:
    lda a:.loword(spritePaletteCopy),y
    sta a:spritePaletteShadow,y
    iny
    iny
    dec z:paletteColoursLeft
    bne @copyLoop
    rts

; Loads sprite palette paletteLoadId (15 colours, Pal_Sprites + id * 30) into the actor's palette row
; of spritePaletteShadow. In: z:paletteLoadId (not A) = palette id, X = actor. Y clobbered; returns
; with 16-bit A. RTS.
Actor_LoadPaletteById:
    lda z:paletteLoadId
    sta f:WRMPYA
    .a8
    lda #$1E
    sta f:WRMPYB
    lda #$0F
    sta z:paletteColoursLeft
    stz z:paletteColoursLeft+1
    ldy a:.loword(actors+Actor::paletteOffset),x
    lda #^Pal_Sprites
    sta z:paletteSourcePtr+2
    rep #$20
    .a16
    lda #.loword(Pal_Sprites)
    clc
    adc f:RDMPYL
    sta z:paletteSourcePtr
@copyLoop:
    lda [paletteSourcePtr]
    sta a:spritePaletteShadow,y
    inc z:paletteSourcePtr
    inc z:paletteSourcePtr
    iny
    iny
    dec z:paletteColoursLeft
    bne @copyLoop
    rts
