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
; halved into $12/$13 here). Out: carry clear = overlap, carry set = apart. Leaves 8-bit A. RTS.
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
    and #$80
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
; (mirrored by facing) and ySpeed from operand 1's low / high nibble (values 8-15 are negative).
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
    and #$80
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
; animSpeedTable (entry $80 = keep; with +$13 set the x value also gives a diagonal ySpeed), $AB-$AF
; Actor +$36 and +$37 = command - $AB. RTL; A may come back 16-bit after the palette paths.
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
    cpx #$0600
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
    and #$80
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
    lda a:.loword(actors+19),x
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
    sta a:.loword(actors+54),x
    sta a:.loword(actors+55),x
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
; operand and load it; $B2-$B3 load colour set operand; $B4 colour cycle bounds from the operand's nibbles;
; $B5 flash: effectCounter = operand, flashSavedBrightness = brightness, screenEffects bit 2; $B6/$B7 fade
; to brightness 0 / 15 with the operand as delay (screenEffects bit 0); $B9 colorCycle2Delay = operand * 16;
; $BA colour cycle 2 bounds from the nibbles; $BC screenShake = operand; $C0-$C7 colour cycle 2 over sets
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
    cpx #$0600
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
    cpx #$0600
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
    cpx #$0600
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
    lda a:.loword(actors+Actor::facing),x
    and #$80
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
    and #$80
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
    cmp #$40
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
    sta a:.loword(actors+100),y
    lda #$FF
    sta a:.loword(actors+Actor::animKey),y
    rtl
@done:
    rtl
@cmdE0Up:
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

; Runs the actor's AI script (Ai_RunFar) and carries out the action it leaves in aiAction / aiActionArgs.
; In: X = actor. Clears Actor +$64 first. Actions: 1 stop moving (if +$67 set), 2 attack (Actor_StartAttackFar),
; 3/6 swing (characters only, with mapEntityMode bit 7 and no charge), 4 free own slot, 5 clone self,
; 7 Actor_ResetAttackCharge, $40 play animation args, $43 spawn a clone of type args, $44 cast spell args,
; $81 turn into type args+1, $C0 sound command from args, $C1 move in direction args (facing from
; Ai_DirectionToFacing, animation args+1, +$62 = args+2); others nothing. Entered with jsl, but the $C0 path
; ends with rts (see the inline comment).
Ai_RunAndApplyAction:
    sep #$20
    .a8
    phx
    stz a:.loword(actors+100),x
    jsl Ai_RunFar
    plx
    sep #$20
    lda a:.loword(actors+Actor::aiAction),x
    bne @haveAction
    rtl
@haveAction:
    bmi @action80Up
    bit #$40
    beq @actionBelow40
    cmp #$45
    bcs @return
    brl @action40To44
@action80Up:
    bit #$40
    bne @actionC0Up
    cmp #$81
    bne @return
    brl @transform
@actionC0Up:
    cmp #$C2
    bcs @return
    brl @actionC0OrC1
@actionBelow40:
    cmp #$07
    bcc @actionBelow7
    bne @return
    jml Actor_ResetAttackCharge
@return:
    rtl
@actionBelow7:
    cmp #$01
    beq @stopMoving
    cmp #$02
    beq @startAttack
    cmp #$04
    beq @removeSelf
    cmp #$05
    beq @spawnClone
    brl @startSwing
@removeSelf:
    lda #$00
    sta a:.loword(actors+Actor::slotState),x
    sta a:.loword(actors+Actor::offscreen),x
    rtl
@startAttack:
    lda #$80
    sta a:.loword(actors+100),x
    stz a:.loword(actors+Actor::aiHoldCharge),x
    jml Actor_StartAttackFar
@stopMoving:
    lda a:.loword(actors+103),x
    beq @done
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    stz a:.loword(actors+Actor::zSpeed),x
    stz a:.loword(actors+19),x
    stz a:.loword(actors+Actor::animId),x
    stz a:.loword(actors+103),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
@done:
    rtl
@spawnClone:
    jsl Object_FindFreeOrOffscreenSlot
    bcc @done
    phx
    jsl Object_CloneActor
    jsl Object_SetPaletteOffsets3To5Far
    jsr Actor_LoadPalette
    sep #$20
    lda #$01
    sta a:.loword(actors+Actor::removeWhenOffscreen),x
    jsl Object_InitMonsterFar
    plx
    rtl
@startSwing:
    .i16
    cpx #$0600
    bcs @done
    bit z:mapEntityMode
    bpl @done
    lda a:.loword(actors+Actor::chargeGauge),x
    ora a:.loword(actors+Actor::chargeGauge+1),x
    bne @done
    lda #$80
    sta a:.loword(actors+100),x
    sta a:.loword(actors+Actor::aiHoldCharge),x
    jml Actor_StartSwingFar
@castSpell:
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
@action40To44:
    cmp #$40
    beq @playAnim
    cmp #$41
    beq @ignoreAction
    cmp #$42
    beq @ignoreAction
    cmp #$43
    beq @spawnObject
    bra @castSpell
@playAnim:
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
@ignoreAction:
    rtl
@spawnObject:
    jsl Object_FindFreeOrOffscreenSlot
    bcc @ignoreAction
    phx
    jsl Object_CloneActor
    sep #$20
    lda a:.loword(actors+Actor::aiActionArgs),x
    sta a:.loword(actors+61),x
    sta a:.loword(actors+Actor::typeId),x
    lda #$01
    sta a:.loword(actors+Actor::removeWhenOffscreen),x
    sta a:.loword(actors+Actor::slotState),x
    lda #$00
    sta a:.loword(actors+Actor::offscreen),x
    jsl Object_SetPaletteOffsets3To5Far
    jsr Object_LoadTypeRecord
    jsl Object_InitPaletteAndMonsterFar
    plx
    rtl
@transform:
    lda #$00
    sta a:.loword(actors+Actor::offscreen),x
    lda a:.loword(actors+Actor::aiActionArgs+1),x
    sta a:.loword(actors+61),x
    sta a:.loword(actors+Actor::typeId),x
    lda #$01
    sta a:.loword(actors+Actor::removeWhenOffscreen),x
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
@actionC0OrC1:
    cmp #$C0
    bne @moveInDirection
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
@moveInDirection:
    lda #$80
    sta a:.loword(actors+103),x
    stz a:.loword(actors+19),x
    lda a:.loword(actors+Actor::facing),x
    sta z:prevFacing
    lda a:.loword(actors+Actor::animId),x
    sta z:prevAnimId
    lda a:.loword(actors+Actor::aiActionArgs+1),x
    sta a:.loword(actors+Actor::animId),x
    lda a:.loword(actors+Actor::aiActionArgs+2),x
    bne @storeMoveArg
    lda #$80
    sta a:.loword(actors+100),x
    lda #$00
@storeMoveArg:
    sta a:.loword(actors+98),x
    jsr Ai_DirectionToFacing
    sta a:.loword(actors+Actor::facing),x
    lda a:.loword(actors+Actor::animKey),x
    cmp #$FF
    rep #$20
    .a16
    beq @storeAnimKey
    lda a:.loword(actors+Actor::facing),x
    cmp z:prevFacing
    beq @keepAnim
    lda #$00FF
@storeAnimKey:
    sta a:.loword(actors+Actor::animKey),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::zSpeed),x
@keepAnim:
    rtl

; Converts the direction bits in aiActionArgs to a facing in A: bit 0 -> 2, bit 1 -> $82, else
; bit 2 -> 1, bit 3 or none -> 0. With bit 0 or 1 plus bit 2 or 3 (a diagonal) it also sets +$13
; to 1 or $80. In: X = actor, 8-bit A. RTS.
Ai_DirectionToFacing:
    lda a:.loword(actors+Actor::aiActionArgs),x
    .a8
    bit #$01
    beq @testBit1
    bit #$04
    beq @bit0TestBit3
    lda #$01
    bra @bit0StoreDiagonal
@bit0TestBit3:
    bit #$08
    beq @returnFacing2
    lda #$80
@bit0StoreDiagonal:
    sta a:.loword(actors+19),x
@returnFacing2:
    lda #$02
    rts
@testBit1:
    bit #$02
    beq @testBit2
    bit #$04
    beq @bit1TestBit3
    lda #$80
    bra @bit1StoreDiagonal
@bit1TestBit3:
    bit #$08
    beq @returnFacing82
    lda #$01
@bit1StoreDiagonal:
    sta a:.loword(actors+19),x
@returnFacing82:
    lda #$82
    rts
@testBit2:
    bit #$04
    beq @testBit3Only
    lda #$01
    rts
@testBit3Only:
    bit #$08
    beq @noDirection
    lda #$00
    rts
@noDirection:
    lda #$00
    rts

; Applies the result of the ring menu (Menu_CallAndApply) from menuResultKind: 0 item
; (Menu_ApplyItemResult), 1 spell (Menu_ApplySpellResult), 2 equipment (Menu_ReloadCharacterWeapon
; for each character in menuResultCharacters), $C0 clears dialogueRequests and restores the screen
; (Screen_RestoreAfterMenu); other negative values and 3+ do nothing. RTS.
Menu_ApplyResult:
    sep #$20
    .a8
    lda a:menuResultKind
    bpl @kindPositive
    cmp #$C0
    bne @done
    stz a:dialogueRequests
    jmp Screen_RestoreAfterMenu
@done:
    rts
@kindPositive:
    bne @notItem
    bra Menu_ApplyItemResult
@notItem:
    cmp #$01
    bne @notSpell
    brl Menu_ApplySpellResult
@notSpell:
    cmp #$02
    beq @equipment
    rts
@equipment:
    lda a:menuResultCharacters
    lsr a
    bcc @testCharacter1
    lda #$00
    jsr Menu_ReloadCharacterWeapon
@testCharacter1:
    sep #$20
    lda a:menuResultCharacters
    and #$02
    beq @testCharacter2
    jsr Menu_ReloadCharacterWeapon
@testCharacter2:
    sep #$20
    lda a:menuResultCharacters
    and #$04
    bne Menu_ReloadCharacterWeapon
    rts

; Menu result kind 2 (equipment changed), once per character in menuResultCharacters: unless an
; effect runs on it, clears baseColorSet and colorCycle2 and reloads its weapon graphics
; (Actor_LoadWeaponGraphicsFar). In: A = character * 2 (0/2/4; xba makes it the actor offset). Out: X = actor.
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
    bne @done
    stz a:.loword(actors+Actor::baseColorSet),x
    stz a:.loword(actors+Actor::colorCycle2),x
    jsl Actor_LoadWeaponGraphicsFar
@done:
    rts

; Menu result kind 0 (item used). In: menuResultId, menuResultCharacters. Item 7: the user (menuResultCharacters
; bits 0-1, also effectActor) stops, gets effect colour set $7F and Actor +$2F = 5; the whole party stops,
; frameCounter is forced into $20-$3F, $40 effect tiles are expanded from Gfx_WeaponTiles+$2850, and event
; $0C00 + mapId is triggered (Event_TriggerFar). Any other item: Menu_StartItemEffect (X preserved). RTS.
Menu_ApplyItemResult:
    lda a:menuResultId
    .a8
    cmp #$07
    bne @otherItem
    lda a:menuResultCharacters
    and #$03
    asl a
    xba
    lda #$00
    tax
    stx z:effectActor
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
    sta z:expandTileCount
    lda #$0000
    sta z:expandDestOffset
    ldy #.loword(Gfx_WeaponTiles+10320)
    lda #^(Gfx_WeaponTiles+10320)
    jsl Gfx_ExpandTilesForActor
    rep #$20
    lda z:mapId
    and #$00FF
    ora #$0C00
    jsl Event_TriggerFar
    rts
@otherItem:
    phx
    jsr Menu_StartItemEffect
    plx
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Menu result kind 1 (spell chosen): unless menuResultId bit 7 is set, the character in its bits
; 0-1 starts casting (tail-jumps to Spell_StartCasting with X = that character's actor).
Menu_ApplySpellResult:
    lda a:menuResultId
    bpl @cast
    rts
@cast:
    .a8
    and #$03
    asl a
    xba
    lda #$00
    tax
    jmp Spell_StartCasting

; Starts the effect of item menuResultId on the character in menuResultTarget (bits 0-1), unless
; an effect already runs on it: clears effectKind and pendingSpellHit, item id to effectItemId, the user
; (menuResultCharacters) to pendingSpellCaster, Item_LoadEffectTiles (X = item * 16, Y = target),
; Item_BeginUseEffect, then tail-jumps to Actor_LoadEffectColorSet.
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
    beq @start
    rts
@start:
    lda #$00
    sta a:.loword(actors+Actor::effectKind),y
    sta a:.loword(actors+Actor::pendingSpellHit),y
    lda a:menuResultId
    sta a:.loword(actors+Actor::effectItemId),y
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

; Sets up the party when a map is entered (Map_Load): loads the speed table, fills tileStreamList with
; $CB00, clears weaponTrails, gives the three characters their stream pointers, frame/effect tile words
; (eor spritePaletteShift) and palette rows, runs Party_InitCharacter on each, sets their controllerMask,
; reads the ground under them, starts the walk-in and the AI of uncontrolled characters; with lastDoor = 0
; all three get displayFlags = $80. DB = $7E inside. RTL.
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
@fillStreamList:
    sta a:tileStreamList,x
    dex
    dex
    bpl @fillStreamList
    ldx #$01FE
@clearTrails:
    stz a:.loword(weaponTrails),x
    dex
    dex
    bpl @clearTrails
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
    sta a:.loword(actors+Actor::frameTile)
    lda #$25C8
    eor z:spritePaletteShift
    sta a:.loword(actors+$200+Actor::frameTile)
    lda #$27E0
    eor z:spritePaletteShift
    sta a:.loword(actors+$400+Actor::frameTile)
    lda #$0144
    eor z:spritePaletteShift
    sta a:.loword(actors+Actor::effectTileWord)
    lda #$0168
    eor z:spritePaletteShift
    sta a:.loword(actors+$200+Actor::effectTileWord)
    lda #$018C
    eor z:spritePaletteShift
    sta a:.loword(actors+$400+Actor::effectTileWord)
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
    bne @done
    sep #$20
    .a8
    lda #$80
    sta a:.loword(actors+Actor::displayFlags)
    sta a:.loword(actors+$200+Actor::displayFlags)
    sta a:.loword(actors+$400+Actor::displayFlags)
@done:
    plb
    rtl

; Starts the party's entrance movement. With mapChangeFlags bit 0/1: hideTimer = $28 / $A8 for all three and
; the two characters other than eventTriggerActor walk left (xSpeed $82, moveTimer 8 and $12). Otherwise, with
; doorWalkMode set: mapChangeState = $20 and, for doorWalkMode 5+, Party_SetEntryWalkSpeeds; else a walk-in
; from the side given by doorMode bits 5-6 (when doorMode bit 7) or by the leader's facing (tail-jumps to
; Party_EnterFrom*). doorWalkMode 0: nothing. RTS.
Party_StartEntryWalk:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda z:mapChangeFlags
    and #$03
    bne @flagEntry
    lda z:doorWalkMode
    bne @walkIn
    rts
@walkIn:
    pha
    lda #$20
    sta z:mapChangeState
    pla
    cmp #$05
    bcs @entryKind
    lda z:doorMode
    bmi @doorDirection
    lda a:.loword(actors+Actor::facing),x
    bmi @fromRight
    beq @fromBottom
    lsr a
    bcs @fromTop
    bcc @fromLeft
@doorDirection:
    and #$60
    bne @testTop
@fromBottom:
    brl Party_EnterFromBottom
@testTop:
    cmp #$20
    bne @testLeft
@fromTop:
    brl Party_EnterFromTop
@testLeft:
    cmp #$40
    bne @fromRight
@fromLeft:
    brl Party_EnterFromLeft
@fromRight:
    brl Party_EnterFromRight
@entryKind:
    brl Party_SetEntryWalkSpeeds
@flagEntry:
    and #$02
    bne @flag2
    lda #$28
    bra @setHideTimer
@flag2:
    lda #$A8
@setHideTimer:
    sta a:.loword(actors+Actor::hideTimer)
    sta a:.loword(actors+$200+Actor::hideTimer)
    sta a:.loword(actors+$400+Actor::hideTimer)
    lda z:eventTriggerActor+1
    beq @leader0
    cmp #$02
    beq @leader1
    lda #$82
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    sta a:.loword(actors+Actor::xSpeed)
    lda #$08
    sta a:.loword(actors+Actor::moveTimer)
    lda #$12
    sta a:.loword(actors+$200+Actor::moveTimer)
    rts
@leader1:
    lda #$82
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    sta a:.loword(actors+Actor::xSpeed)
    lda #$08
    sta a:.loword(actors+Actor::moveTimer)
    lda #$12
    sta a:.loword(actors+$400+Actor::moveTimer)
    rts
@leader0:
    lda #$82
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    lda #$08
    sta a:.loword(actors+$400+Actor::moveTimer)
    lda #$12
    sta a:.loword(actors+$200+Actor::moveTimer)
    rts

; Starts the AI of every character no controller drives (Actor_StartAiIfUncontrolled on slots 0 and 1, then
; falls through into it with X = slot 2).
Party_StartAiForUncontrolled:
    rep #$10
    .i16
    ldx #$0000
    jsr Actor_StartAiIfUncontrolled
    ldx #$0200
    jsr Actor_StartAiIfUncontrolled
    ldx #$0400

; Starts the actor's AI (Ai_StartFar with A = typeId) if the slot is in use (slotState non-zero and
; positive) and controllerMask is 0. In: X = actor. RTS.
Actor_StartAiIfUncontrolled:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @done
    bmi @done
    lda a:.loword(actors+Actor::controllerMask),x
    bne @done
    lda a:.loword(actors+Actor::typeId),x
    jsl Ai_StartFar
@done:
    rts

; Walk-in modes 5 and up (from Party_StartEntryWalk; A = mode): sets the same xSpeed/ySpeed pair for
; all three characters ($0B up, $0C down, $0D left-down, $0E right-up, $0F right-down, any other
; left-up) and moveTimer = $0C. It does not go through Party_EnterFrom*.
Party_SetEntryWalkSpeeds:
    rep #$10
    .i16
    ldy #$8200
    .a8
    cmp #$0B
    beq @setVelocity
    ldy #$0200
    cmp #$0C
    beq @setVelocity
    ldy #$0282
    cmp #$0D
    beq @setVelocity
    ldy #$8202
    cmp #$0E
    beq @setVelocity
    ldy #$0202
    cmp #$0F
    beq @setVelocity
    ldy #$8282
@setVelocity:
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

; Entry from the top edge: puts the three characters at the top of the view (cameraY1, or cameraY2 when
; eventTriggerActor's layerFlags bit 7), walking down (speed word $0200); x unchanged. Branches into
; Party_SetEntryVelocity.
Party_EnterFromTop:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraY1
    bcc @storeY
    lda z:cameraY2
@storeY:
    sta a:.loword(actors+Actor::yPos)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::yPos)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::yPos)
    lda #$0200
    bra Party_SetEntryVelocity

; Entry from the bottom edge: puts the three characters at the view top + $E0 (wrapped at
; layer1PixelHeight), walking up (speed word $8200). Branches into Party_SetEntryVelocity.
Party_EnterFromBottom:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraY1
    bcc @addHeight
    lda z:cameraY2
@addHeight:
    clc
    adc #$00E0
    cmp z:layer1PixelHeight
    bcc @storeY
    sbc z:layer1PixelHeight
@storeY:
    sta a:.loword(actors+Actor::yPos)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::yPos)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::yPos)
    lda #$8200
    bra Party_SetEntryVelocity

; Entry from the left edge: puts the three characters at the left of the view (cameraX1 / cameraX2 by
; eventTriggerActor's layer), walking right (speed word $0002). Branches into Party_SetEntryVelocity.
Party_EnterFromLeft:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraX1
    bcc @storeX
    lda z:cameraX2
@storeX:
    sta a:.loword(actors+Actor::xPos)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xPos)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xPos)
    lda #$0002
    bra Party_SetEntryVelocity

; Entry from the right edge: puts the three characters at the view left + $100 (wrapped at
; layer1PixelWidth), walking left (speed word $0082); falls through into Party_SetEntryVelocity.
Party_EnterFromRight:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraX1
    bcc @addWidth
    lda z:cameraX2
@addWidth:
    clc
    adc #$0100
    cmp z:layer1PixelWidth
    bcc @storeX
    sbc z:layer1PixelWidth
@storeX:
    sta a:.loword(actors+Actor::xPos)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xPos)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xPos)
    lda #$0082

; Common tail of Party_EnterFrom*: In: A (16-bit) = speed word (low = xSpeed, high = ySpeed). Stores it
; for all three characters and sets their moveTimer = $24. RTS.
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
; In: A (8-bit) = character bit. Out: A = bit of the controller whose controllerCharMask byte has
; it (1 / 2 / 4), 0 if none.
Party_FindControllerOfCharacter:
    bit z:controllerCharMask
    bne @controller0
    bit z:controllerCharMask+1
    bne @controller1
    bit z:controllerCharMask+2
    bne @controller2
    .a8
    lda #$00
    rts
@controller0:
    lda #$01
    rts
@controller1:
    lda #$02
    rts
@controller2:
    lda #$04
    rts

; Far entry of Actor_ReadGroundTile.
Actor_ReadGroundTileFar:
    jsr Actor_ReadGroundTile
    rtl

; Reads the ground tile under each of the three characters (Actor_ReadGroundTile on slots 0 and 1, then
; falls through into it with X = slot 2).
Party_ReadGroundTiles:
    rep #$10
    .i16
    ldx #$0000
    jsr Actor_ReadGroundTile
    ldx #$0200
    jsr Actor_ReadGroundTile
    ldx #$0400

; Reads the map tile under the actor: tile number from the layer tilemap at 7F:0000 (7F:4000 when
; layerFlags bit 7) at (xPos / 16, yPos / 16) in a 128-tile-wide map, then its 4-byte attribute entry
; at 7F:B800 (7F:BC00): ORs attribute bits 0-1 into layerFlags, stores attribute byte 1 & 7 in
; Actor +$8E and the tile number in groundTile. In: X = actor. Y clobbered. RTS.
Actor_ReadGroundTile:
    rep #$30
    .a16
    .i16
    lda a:.loword(actors+Actor::xPos),x
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:groundColumn
    lda a:.loword(actors+Actor::yPos),x
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:groundColumn
    tay
    sep #$20
    .a8
    lda #$7F
    sta z:groundMapPtr+2
    sta z:groundPropsPtr+2
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    bcc @layer1
    lda #$4000
    sta z:groundMapPtr
    lda #$BC00
    sta z:groundPropsPtr
    bra @readTile
@layer1:
    lda #$0000
    sta z:groundMapPtr
    lda #$B800
    sta z:groundPropsPtr
@readTile:
    lda [groundMapPtr],y
    sta z:groundTileNumber
    and #$00FF
    asl a
    asl a
    tay
    lda [groundPropsPtr],y
    sep #$20
    .a8
    and #$03
    ora a:.loword(actors+Actor::layerFlags),x
    sta a:.loword(actors+Actor::layerFlags),x
    xba
    and #$07
    sta a:.loword(actors+Actor::groundAttr),x
    lda z:groundTileNumber
    sta a:.loword(actors+Actor::groundTile),x
    rts

; Gives the three characters their palette rows (paletteOffset $22 / $42 / $62) and colour set offsets
; (colorSetOffset 2 / $0C / $16), each with bit 7 flipped when spritePaletteShift is non-zero. RTS.
Party_InitPaletteOffsets:
    rep #$30
    .a16
    .i16
    lda #$0022
    ldy z:spritePaletteShift
    beq @storePaletteRows
    eor #$0080
@storePaletteRows:
    sta a:.loword(actors+Actor::paletteOffset)
    clc
    adc #$0020
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::paletteOffset)
    clc
    adc #$0020
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::paletteOffset)
    lda #$0002
    ldy z:spritePaletteShift
    beq @storeColorSets
    eor #$0080
@storeColorSets:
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

; Copies the 16-byte type record of typeId from Ai_TypeTable into typeRecord and derives
; attackAnimTable (record word at +7), tileBase (record word 0 & $3FF, * $40) and tileBank ($D5 +
; bits 2-4 of record byte 1). In: X = actor. Y preserved; returns with 8-bit A. RTS.
Object_LoadTypeRecord:
    rep #$20
    .a16
    phy
    lda #$0008
    sta z:typeRecordWordsLeft
    lda a:.loword(actors+Actor::typeId),x
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    phx
    txy
    tax
@copyLoop:
    lda f:Ai_TypeTable,x
    sta a:.loword(actors+Actor::typeRecord),y
    inx
    inx
    iny
    iny
    dec z:typeRecordWordsLeft
    bne @copyLoop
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

; Loads the actor's sprite palette (15 colours of Pal_Sprites + id * 30) into its palette row of both
; spritePaletteShadow and spritePaletteCopy. The id is typeId (and colorCycle is cleared); for a
; character (slots 0-2) with status+1 bit 5 set it is $E7 + slot instead. In: X = actor.
; X and Y preserved; returns with 16-bit A. RTS.
Actor_LoadPalette:
    sep #$20
    .a8
    phy
    .i16
    cpx #$0600
    bcs @typePalette
    lda a:.loword(actors+Actor::status+1),x
    bit #$20
    beq @typePalette
    phx
    pla
    pla
    lsr a
    clc
    adc #$E7
    bra @havePalette
@typePalette:
    lda a:.loword(actors+Actor::typeId),x
    stz a:.loword(actors+Actor::colorCycle),x
@havePalette:
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    ldy a:.loword(actors+Actor::paletteOffset),x
    rep #$20
    .a16
    lda #$000F
    sta z:rowColoursLeft
    phx
    lda f:RDMPYL
    tax
@copyLoop:
    lda f:Pal_Sprites,x
    sta a:spritePaletteShadow,y
    sta a:.loword(spritePaletteCopy),y
    iny
    iny
    inx
    inx
    dec z:rowColoursLeft
    bne @copyLoop
    plx
    ply
    rts

; Sets up one character for the new map: palette (Actor_LoadPalette), type record, Actor_ClearMotionState,
; clears +$2F and attackLevel, facing from doorMode bits 5-6 (when doorMode bit 7; 3 = $82),
; framePieceCount = 1, frameBank = $D2, layerFlags bit 7 from doorOnLayer2 (cameraSaveState+10 when
; mapChangeFlags bit 7), and places it at the view's left + $80, top + $72 (wrapped). In: X = actor. RTS.
Party_InitCharacter:
    jsr Actor_LoadPalette
    jsr Object_LoadTypeRecord
    jsl Actor_ClearMotionState
    sep #$20
    .a8
    stz a:.loword(actors+47),x
    stz a:.loword(actors+Actor::attackLevel),x
    lda z:doorMode
    bpl @setFrameBank
    asl a
    asl a
    rol a
    rol a
    and #$03
    cmp #$03
    bne @storeFacing
    lda #$82
@storeFacing:
    sta a:.loword(actors+Actor::facing),x
@setFrameBank:
    sep #$20
    lda #$01
    sta a:.loword(actors+Actor::framePieceCount),x
    lda #$D2
    sta a:.loword(actors+Actor::frameBank),x
    lda z:doorOnLayer2
    bit z:mapChangeFlags
    bpl @storeLayer
    lda a:.loword(cameraSaveState+10)
@storeLayer:
    and #$80
    sta a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraX1
    ldy z:cameraY1
    bcc @addCentreX
    lda z:cameraX2
    ldy z:cameraY2
@addCentreX:
    clc
    adc #$0080
    cmp z:layer1PixelWidth
    bcc @storeX
    sbc z:layer1PixelWidth
@storeX:
    sta a:.loword(actors+Actor::xPos),x
    tya
    clc
    adc #$0072
    cmp z:layer1PixelHeight
    bcc @storeY
    sbc z:layer1PixelHeight
@storeY:
    sta a:.loword(actors+Actor::yPos),x
    rts

; Far entry of Hud_Rebuild.
Hud_RebuildFar:
    jsr Hud_Rebuild
    rtl

; Rebuilds the HUD like Hud_Rebuild, but with DB = $00 and waiting for an NMI (Nmi_RequestAndWait)
; before clearing the tilemap and again before drawing the numbers. RTS.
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
@wait:
    bit z:nmiRequest
    bne @wait
    rts

; Redraws the HUD: resets the records, clears the tilemap, draws frames and numbers, then tail-jumps to
; Hud_LoadIconTiles.
Hud_Rebuild:
    jsr Hud_ResetRecords
    jsr Hud_ClearTilemap
    jsr Hud_DrawFrames
    jsr Hud_DrawNumbers
    jmp Hud_LoadIconTiles

; Draws the HUD frames for the characters present (slotState non-zero and positive), only when
; eventFlags byte 0 is non-zero: one character is centred (frame at $5B2B, hudCharacters x byte $4D),
; two at $5B26 / $5B30 ($48 / $52), three at $5B21 / $5B2B / $5B35 ($43 / $4D / $57); the x byte goes to
; hudCharacters + 16 * character + 5. Each frame is Hud_DrawFrame with A = controllerMask,
; Y = $24 + 4 * character; falls through into Hud_DrawFrame for the last one.
Hud_DrawFrames:
    sep #$20
    .a8
    lda f:eventFlags
    bne @enabled
    rts
@enabled:
    rep #$10
    .i16
    lda f:actors+Actor::slotState
    bmi @char0Absent
    bne @char0Present
@char0Absent:
    lda f:actors+$200+Actor::slotState
    bmi @chars01Absent
    bne @char1NoChar0
@chars01Absent:
    lda f:actors+$400+Actor::slotState
    bmi @noneShown
    bne @onlyChar2
@noneShown:
    rts
@char0Present:
    lda f:actors+$200+Actor::slotState
    bmi @char0NoChar1
    bne @chars01
@char0NoChar1:
    lda f:actors+$400+Actor::slotState
    bmi @onlyChar0
    bne @chars02Only
    beq @onlyChar0
@chars01:
    lda f:actors+$400+Actor::slotState
    bmi @chars01Only
    beq @chars01Only
    brl @allThree
@char1NoChar0:
    lda f:actors+$400+Actor::slotState
    bmi @onlyChar1
    bne @chars12Only
    beq @onlyChar1
@onlyChar0:
    lda #$4D
    sta a:hudCharacters+5
    lda f:actors+Actor::controllerMask
    ldy #$0024
    bra @drawCentred
@onlyChar1:
    lda #$4D
    sta a:hudCharacters+21
    lda f:actors+1*.sizeof(Actor)+Actor::controllerMask
    ldy #$0028
    bra @drawCentred
@onlyChar2:
    lda #$4D
    sta a:hudCharacters+37
    lda f:actors+2*.sizeof(Actor)+Actor::controllerMask
    ldy #$002C
@drawCentred:
    ldx #$5B2B
    brl Hud_DrawFrame
@chars01Only:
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
@chars02Only:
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
@chars12Only:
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
@allThree:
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

; Draws one character's HUD frame: three rows of 10 tiles from Hud_FrameRows at VRAM X, X+$20, X+$40,
; then the controller tile at X+1 (A = controllerMask: 0 -> $16, bit 0 -> $21, bit 1 -> $22, else $23) and
; 5 attribute bytes at X+$24 (Y's low byte, or $24 when mapHeaderFlags bit 7 or 6).
; In: X = VRAM word address of the frame, A (8-bit) = controllerMask, Y = attribute byte. RTS.
Hud_DrawFrame:
    pha
    stx z:hudFrameVram
    stx a:VMADDL
    .a8
    lda #$80
    sta a:VMAIN
    rep #$20
    .a16
    .i16
    ldx #$0000
@row0Loop:
    lda f:Hud_FrameRows,x
    sta a:VMDATAL
    inx
    inx
    cpx #$0014
    bcc @row0Loop
    lda z:hudFrameVram
    clc
    adc #$0020
    sta a:VMADDL
@row1Loop:
    lda f:Hud_FrameRows,x
    sta a:VMDATAL
    inx
    inx
    cpx #$0028
    bcc @row1Loop
    lda z:hudFrameVram
    clc
    adc #$0040
    sta a:VMADDL
@row2Loop:
    lda f:Hud_FrameRows,x
    sta a:VMDATAL
    inx
    inx
    cpx #$003C
    bcc @row2Loop
    sep #$20
    .a8
    ldx z:hudFrameVram
    inx
    stx a:VMADDL
    pla
    beq @noPadTile
    lsr a
    bcs @bit0Tile
    lsr a
    bcs @bit1Tile
    lda #$23
    bra @storePadTile
@bit0Tile:
    lda #$21
    bra @storePadTile
@bit1Tile:
    lda #$22
    bra @storePadTile
@noPadTile:
    lda #$16
@storePadTile:
    sta a:VMDATAL
    rep #$20
    .a16
    lda z:hudFrameVram
    clc
    adc #$0024
    sta a:VMADDL
    tya
    sep #$20
    .a8
    bit z:mapHeaderFlags
    bmi @fixedAttr
    bvc @storeAttr
@fixedAttr:
    lda #$24
@storeAttr:
    sta a:VMDATAH
    sta a:VMDATAH
    sta a:VMDATAH
    sta a:VMDATAH
    sta a:VMDATAH
    rts

; No caller found (tier 2): runs Hud_ClearTilemap once for each present character that no controller
; drives (X = actor, which Hud_ClearTilemap ignores).
Unused_Hud_ClearForAiAllies:
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$7E
    pha
    plb
    ldx #$0000
@nextCharacter:
    lda a:.loword(actors+Actor::slotState),x
    beq @skipCharacter
    bmi @skipCharacter
    lda a:.loword(actors+Actor::controllerMask),x
    bne @skipCharacter
    jsr Hud_ClearTilemap
@skipCharacter:
    rep #$20
    .a16
    txa
    clc
    adc #$0200
    cmp #$0600
    bcc @nextCharacter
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
@clearLoop:
    stz a:VMDATAL
    dey
    bne @clearLoop
    rts

; Clears hudCharacters (3 records of 16 bytes), then sets bytes 6 and 7 of each record to $17 and $28.
; Returns with 8-bit A and index. RTS.
Hud_ResetRecords:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$2E
    lda #$0000
@clearLoop:
    sta a:hudCharacters,x
    dex
    bpl @clearLoop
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

; Redraws the HUD numbers (Hud_DrawNumbers after one Nmi_RequestAndWait) with DB = $00. Reached far
; through Actor_RunCombatUpdate (combat event code 3). RTS.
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

; Draws hp/hpMax (Hud_DrawHpPair) for each character whose HUD x byte (hudCharacters + 16 * n + 5) is
; non-zero; VMAIN = 0 (step on low byte). Does nothing while eventFlags byte 0 is zero. RTS.
Hud_DrawNumbers:
    sep #$20
    .a8
    lda f:eventFlags
    bne @enabled
    rts
@enabled:
    rep #$10
    .i16
    stz a:VMAIN
    lda a:hudCharacters+5
    beq @testChar1
    ldx #$0000
    jsr Hud_DrawHpPair
@testChar1:
    lda a:hudCharacters+21
    beq @testChar2
    ldx #$0200
    jsr Hud_DrawHpPair
@testChar2:
    lda a:hudCharacters+37
    beq @done
    ldx #$0400
    jsr Hud_DrawHpPair
@done:
    rts

; Draws "hp/hpMax" for one character: hp right-aligned, the "/" tile ($12), then hpMax left-aligned
; (falls through into Hud_DrawNumber). In: X = actor, A (low byte) = HUD x byte; the VRAM address is
; $5B00 + that byte - $20.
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

; Draws a decimal number (3 digits; tiles digit + 8, blank $13) at the current VRAM address. Leading zeros
; are blanks; with hudLeftAlign bit 7 they are skipped and written after the number instead.
; In: A (16-bit) = value. RTS.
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
    bne @drawHundreds
    bit z:hudLeftAlign
    bpl @padHundreds
    inc z:hudBlanksSkipped
    bra @tens
@padHundreds:
    lda #$13
    sta a:VMDATAL
    bra @tens
@drawHundreds:
    clc
    adc #$08
    sta a:VMDATAL
    dec z:hudDigitShown
@tens:
    lda z:hudDigitTens
    bne @drawTens
    bit z:hudDigitShown
    bmi @drawTens
    bit z:hudLeftAlign
    bpl @padTens
    inc z:hudBlanksSkipped
    bra @ones
@padTens:
    lda #$13
    sta a:VMDATAL
    bra @ones
@drawTens:
    clc
    adc #$08
    sta a:VMDATAL
    dec z:hudDigitShown
@ones:
    lda z:hudDigitOnes
    clc
    adc #$08
    sta a:VMDATAL
    bit z:hudLeftAlign
    bpl @done
    lda #$13
    dec z:hudBlanksSkipped
    bmi @done
    sta a:VMDATAL
    dec z:hudBlanksSkipped
    bmi @done
    sta a:VMDATAL
@done:
    rts

; Divides Y by 10 with the hardware divider. In: Y = dividend. Out: A = remainder (RDMPYL),
; RDDIVL = quotient. 8-bit A. RTS.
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
