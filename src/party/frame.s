; party/frame.s
; C0:EB02-C0:EE8C  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Sprite_ParseFrameFar, Party_UpdateFrame, Actor_StepPaletteCycle, Actor_StepPaletteCycle2

; Far entry of Sprite_ParseFrame.
Sprite_ParseFrameFar:
    jsr Sprite_ParseFrame
    rtl

; Actor part of the field frame (Field_RunFrame), DB = $7E: Party_UpdateCharacters,
; Party_FollowLeader, Object_UpdateAll.
Party_UpdateFrame:
    sep #$30
    .a8
    .i8
    phb
    lda #$7E
    pha
    plb
    jsr Party_UpdateCharacters
    jsr Party_FollowLeader
    jsr Object_UpdateAll
    plb
    rts

; Runs Party_GatherToTrigger when eventGatherPending, then Party_UpdateCharacter for the three
; characters.
Party_UpdateCharacters:
    rep #$10
    .i16
    sep #$20
    .a8
    lda z:eventGatherPending
    beq @updateAll
    jsr Party_GatherToTrigger
@updateAll:
    ldx #$0000
    jsr Party_UpdateCharacter
    ldx #$0200
    jsr Party_UpdateCharacter
    ldx #$0400
    jsr Party_UpdateCharacter

; Shared rts (Party_UpdateCharacter's early exits).
Party_UpdateCharactersDone:
    rts

; Per-frame update of character X (skipped while hidden or inactive): weapon trails
; (WeaponTrail_UpdateAll), attackRecoveryTimer count-down with Party_UpdateAttackGauge (not while
; actionKind & $A0), palette cycles (colorCycle / colorCycle2 bit 7), then Effect_UpdateMotion
; when effectState. Otherwise, unless partyScriptControl bit 6: moveTimer counts down and at 0
; clears animId, scriptedActionPending, the speeds, +$62 and +$64; with moveTimer 0, +$62 counts
; down while +$64 bit 7 is clear.
Party_UpdateCharacter:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::hideTimer),x
    bne Party_UpdateCharactersDone
    lda a:.loword(actors+Actor::slotState),x
    beq Party_UpdateCharactersDone
    bmi Party_UpdateCharactersDone
    lda a:.loword(actors+Actor::weaponTrailActive),x
    beq @attackGauge
    jsl WeaponTrail_UpdateAll
@attackGauge:
    sep #$20
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    beq @paletteCycle
    sta z:recoveryTimerCopy
    lda a:.loword(actors+Actor::actionKind),x
    bit #ACTION_SWING|ACTION_CHARGED_ATTACK
    bne @paletteCycle
    lda z:recoveryTimerCopy
    dec a
    sta a:.loword(actors+Actor::attackRecoveryTimer),x
    jsr Party_UpdateAttackGauge
    sep #$20
@paletteCycle:
    lda a:.loword(actors+Actor::colorCycle),x
    bpl @paletteCycle2
    jsr Actor_StepPaletteCycle
@paletteCycle2:
    lda a:.loword(actors+Actor::colorCycle2),x
    bpl @motion
    jsr Actor_StepPaletteCycle2
@motion:
    lda a:.loword(actors+Actor::effectState),x
    beq @moveTimer
    jsl Effect_UpdateMotion
    rts
@moveTimer:
    bit z:partyScriptControl
    bvs @return
    lda a:.loword(actors+Actor::moveTimer),x
    beq @noMoveTimer
    dec a
    sta a:.loword(actors+Actor::moveTimer),x
    bne @return
    sta a:.loword(actors+Actor::animId),x
    sta a:.loword(actors+Actor::scriptedActionPending),x
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::ySpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
    sta a:.loword(actors+Actor::aiWaitAnimEnd),x
    sta a:.loword(actors+Actor::aiMoveFrames),x
@return:
    rts
@noMoveTimer:
    lda a:.loword(actors+Actor::aiWaitAnimEnd),x
    bmi @done
    lda a:.loword(actors+Actor::aiMoveFrames),x
    beq @done
    dec a
    sta a:.loword(actors+Actor::aiMoveFrames),x
@done:
    rts

; Attack gauge of character X and its HUD percentage (hudCharacters entry slot * 16, whose +6 is
; set to $2817). In: A (8-bit) = the new attackRecoveryTimer. A = 0 (charged): +$63 counts up by
; $10 per frame while the timer is held at 1 and 100% shows (at $40 Character_LoadPalette8DIfCycling);
; when it wraps the digits are blanked, Character_SetPaletteCycle runs with carry set and a
; controlled character queues sound $A6 (jmp Field_QueueActorSound). Otherwise, on the frame
; where frameCounter & 3 = the slot: percent = 101 - A * 100 / (50 + (100 - agility) / 2), at most
; 100 (Hud_ConvertPercentDigits), the two Pal_HudColours colours into the slot's background
; palette row (bgPaletteCopy instead when dialogueRequests bit 5), and for a controlled character
; with a timer of 2 or more and no colour cycle, Character_SetPaletteCycle with carry clear.
Party_UpdateAttackGauge:
    pha
    rep #$20
    .a16
    txa
    xba
    asl a
    asl a
    asl a
    tay
    lda #$2817
    sta a:hudCharacters+6,y
    sep #$20
    .a8
    pla
    bne @showPercent
    lda a:.loword(actors+Actor::dashGaugeFlags),x
    clc
    adc #$10
    sta a:.loword(actors+Actor::dashGaugeFlags),x
    and #$F0
    beq @clearDigits
    inc a:.loword(actors+Actor::attackRecoveryTimer),x
    cmp #$40
    bne @showFull
    phy
    jsl Character_LoadPalette8DIfCycling
    ply
@showFull:
    lda #$00
    bra @showPercent
@clearDigits:
    sta a:hudCharacters,y
    sta a:hudCharacters+1,y
    sta a:hudCharacters+2,y
    sta a:hudCharacters+3,y
    sta a:hudCharacters+4,y
    sec
    jsl Character_SetPaletteCycle
    lda a:.loword(actors+Actor::controllerMask),x
    bne @playSound
    rts
@playSound:
    lda #$A6
    jmp Field_QueueActorSound
@showPercent:
    sta f:WRMPYA
    lda #$64
    sta f:WRMPYB
    rep #$20
    .a16
    txa
    sep #$20
    .a8
    xba
    lsr a
    sta z:gaugeSlotNumber
    lda z:frameCounter
    and #$03
    cmp z:gaugeSlotNumber
    beq @slotFrame
    rts
@slotFrame:
    lda #$64
    sec
    sbc a:.loword(actors+Actor::agility),x
    lsr a
    clc
    adc #$32
    sta z:gaugeDivisor
    rep #$20
    .a16
    lda f:RDMPYL
    sta f:WRDIVL
    sep #$20
    .a8
    lda z:gaugeDivisor
    sta f:WRDIVB
    lda #$14
    sta a:hudCharacters,y
    inc a
    sta a:hudCharacters+4,y
    jsr Hud_ConvertPercentDigits
    sep #$20
    lda z:percentHundreds
    clc
    adc #$08
    sta a:hudCharacters+1,y
    lda z:percentTens
    clc
    adc #$08
    sta a:hudCharacters+2,y
    lda z:percentOnes
    clc
    adc #$08
    sta a:hudCharacters+3,y
    rep #$20
    .a16
    tya
    lsr a
    tay
    lda f:dialogueRequests
    bit #DIALOGUE_REQ_WINDOW
    bne @paletteCopy
    lda f:Pal_HudColours
    sta a:bgPaletteShadow+12,y
    lda f:Pal_HudColours+2
    sta a:bgPaletteShadow+14,y
    bra @checkCycle
@paletteCopy:
    lda f:Pal_HudColours
    sta a:.loword(bgPaletteCopy+12),y
    lda f:Pal_HudColours+2
    sta a:.loword(bgPaletteCopy+14),y
@checkCycle:
    sep #$20
    .a8
    .i16
    cpx #3*.sizeof(Actor)
    bcs @done
    lda a:.loword(actors+Actor::controllerMask),x
    beq @done
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    cmp #$02
    bcc @done
    lda a:.loword(actors+Actor::colorCycle),x
    bmi @done
    clc
    jsl Character_SetPaletteCycle
@done:
    rts

; Converts the gauge quotient into the HUD percentage digits: percent = 101 - RDDIVL (the divider
; result left by the caller), values over 100 (also from underflow) shown as 100. Out: percentOnes,
; percentTens, percentHundreds = digits, unused leading places $0B (blank). Uses Hud_DivideBy10.
Hud_ConvertPercentDigits:
    .a8
    lda #$0B
    sta z:percentOnes
    sta z:percentTens
    sta z:percentHundreds
    lda #$65
    sec
    sbc f:RDDIVL
    cmp #$65
    bcc @clamped
    lda #$64
@clamped:
    cmp #$0A
    bcs @twoDigits
    sta z:percentOnes
    rts
@twoDigits:
    jsr Hud_DivideBy10
    lda f:RDMPYL
    sta z:percentOnes
    lda f:RDDIVL
    cmp #$0A
    bcs @threeDigits
    sta z:percentTens
    rts
@threeDigits:
    jsr Hud_DivideBy10
    lda f:RDMPYL
    sta z:percentTens
    lda f:RDDIVL
    sta z:percentHundreds
    rts

; Starts the hardware division A / 10 and waits for it. In: A (8-bit) = dividend.
; Out: RDDIVL = quotient, RDMPYL = remainder.
Hud_DivideBy10:
    sta f:WRDIVL
    .a8
    lda #$00
    sta f:WRDIVH
    lda #$0A
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    rts

; Steps actor X's first palette cycle every 4th frame. In: A (8-bit) = colorCycle (bit 7 set).
; Bit 5: rotates colours +1..+3 of the actor's palette row (Palette_RotateColours, brl). Otherwise
; the index +3 moves between +1 and +2, bit 6 = counting down; at the top, control bit 0 turns it
; round, else it restarts at +1. Then copies 15 colours from Pal_Sprites + 30 * index to
; spritePaletteShadow at paletteOffset.
Actor_StepPaletteCycle:
    sep #$20
    .a8
    sta z:cycleControl
    lda z:frameCounter
    and #$03
    beq @step
    rts
@step:
    lda z:cycleControl
    bit #$20
    beq @notRotate
    lda a:.loword(actors+Actor::colorCycle+3),x
    xba
    lda a:.loword(actors+Actor::colorCycle+1),x
    ldy a:.loword(actors+Actor::paletteOffset),x
    dey
    dey
    brl Palette_RotateColours
@notRotate:
    bit #$40
    bne @countingDown
    lda a:.loword(actors+Actor::colorCycle+3),x
    cmp a:.loword(actors+Actor::colorCycle+2),x
    bcc @stepUp
    lsr z:cycleControl
    bcs @turnDown
    lda a:.loword(actors+Actor::colorCycle+1),x
    sta a:.loword(actors+Actor::colorCycle+3),x
    bra @loadColours
@turnDown:
    dec a
    sta a:.loword(actors+Actor::colorCycle+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle),x
    pla
    bra @loadColours
@stepUp:
    inc a
    sta a:.loword(actors+Actor::colorCycle+3),x
    bra @loadColours
@countingDown:
    lda a:.loword(actors+Actor::colorCycle+3),x
    cmp a:.loword(actors+Actor::colorCycle+1),x
    beq @turnUp
    bcs @stepDown
@turnUp:
    inc a
    sta a:.loword(actors+Actor::colorCycle+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle),x
    pla
    bra @loadColours
@stepDown:
    dec a
    sta a:.loword(actors+Actor::colorCycle+3),x
@loadColours:
    ldy a:.loword(actors+Actor::paletteOffset),x
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    lda #^Pal_Sprites
    sta z:cycleColourSource+2
    rep #$20
    .a16
    lda #.loword(Pal_Sprites)
    clc
    adc f:RDMPYL
    sta z:cycleColourSource
    lda #$000F
    sta z:cycleColoursLeft
@copyLoop:
    lda [cycleColourSource]
    sta a:spritePaletteShadow,y
    inc z:cycleColourSource
    inc z:cycleColourSource
    iny
    iny
    dec z:cycleColoursLeft
    bne @copyLoop
    sep #$20
    .a8
    rts

; Rotates a range of colours in spritePaletteShadow left by one (the first colour moves to the
; end). In: A low nibble = first colour, B low nibble = last colour, Y = row offset. Returns A 8-bit.
Palette_RotateColours:
    sty z:rotateRowBase
    rep #$20
    .a16
    pha
    and #$000F
    asl a
    clc
    adc z:rotateRowBase
    tay
    pla
    xba
    and #$000F
    asl a
    clc
    adc z:rotateRowBase
    sta z:rotateRangeEnd
    lda a:spritePaletteShadow,y
    pha
@shiftLoop:
    lda a:spritePaletteShadow+2,y
    sta a:spritePaletteShadow,y
    iny
    iny
    cpy z:rotateRangeEnd
    bcc @shiftLoop
    pla
    sta a:spritePaletteShadow,y
    sep #$20
    .a8
    rts

; Steps actor X's second palette cycle. In: A (8-bit) = colorCycle2 (bit 7 set). colorCycle2Delay:
; high nibble = reload (set by AnimScript command $B9), low nibble = count; no delay when the
; high nibble is 0. Bit 5: rotates colours +1..+3 at colorSetOffset (Palette_RotateColours, brl).
; Otherwise the same up/down stepping as Actor_StepPaletteCycle, copying 5 colours from
; Anim_ColorSets + 10 * index to spritePaletteShadow at colorSetOffset.
Actor_StepPaletteCycle2:
    sep #$20
    .a8
    sta z:cycleControl
    lda a:.loword(actors+Actor::colorCycle2Delay),x
    bit #$F0
    beq @step
    pha
    and #$0F
    dec a
    bmi @reloadDelay
    pla
    dec a
    sta a:.loword(actors+Actor::colorCycle2Delay),x
    rts
@reloadDelay:
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:.loword(actors+Actor::colorCycle2Delay),x
    sta a:.loword(actors+Actor::colorCycle2Delay),x
@step:
    lda z:cycleControl
    bit #$20
    beq @notRotate
    lda a:.loword(actors+Actor::colorCycle2+3),x
    xba
    lda a:.loword(actors+Actor::colorCycle2+1),x
    ldy a:.loword(actors+Actor::colorSetOffset),x
    brl Palette_RotateColours
@notRotate:
    bit #$40
    bne @countingDown
    lda a:.loword(actors+Actor::colorCycle2+3),x
    cmp a:.loword(actors+Actor::colorCycle2+2),x
    bcc @stepUp
    lsr z:cycleControl
    bcs @turnDown
    lda a:.loword(actors+Actor::colorCycle2+1),x
    sta a:.loword(actors+Actor::colorCycle2+3),x
    bra @loadColours
@turnDown:
    dec a
    sta a:.loword(actors+Actor::colorCycle2+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle2),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle2),x
    pla
    bra @loadColours
@stepUp:
    inc a
    sta a:.loword(actors+Actor::colorCycle2+3),x
    bra @loadColours
@countingDown:
    lda a:.loword(actors+Actor::colorCycle2+3),x
    cmp a:.loword(actors+Actor::colorCycle2+1),x
    beq @turnUp
    bcs @stepDown
@turnUp:
    inc a
    sta a:.loword(actors+Actor::colorCycle2+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle2),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle2),x
    pla
    bra @loadColours
@stepDown:
    dec a
    sta a:.loword(actors+Actor::colorCycle2+3),x
@loadColours:
    ldy a:.loword(actors+Actor::colorSetOffset),x
    sta f:WRMPYA
    lda #$0A
    sta f:WRMPYB
    lda #^Anim_ColorSets
    sta z:cycleColourSource+2
    rep #$20
    .a16
    lda #.loword(Anim_ColorSets)
    clc
    adc f:RDMPYL
    sta z:cycleColourSource
    lda #$0005
    sta z:cycleColoursLeft
@copyLoop:
    lda [cycleColourSource]
    sta a:spritePaletteShadow,y
    inc z:cycleColourSource
    inc z:cycleColourSource
    iny
    iny
    dec z:cycleColoursLeft
    bne @copyLoop
    sep #$20
    .a8
    rts
