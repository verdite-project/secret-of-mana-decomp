; fx/lucent_beam.s
; D3:F831-D3:FD3F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D3"

.export Fx_StartLucentBeamFar, Fx_FreeLucentBeamFar, Fx_StepLucentBeamFar

; Far wrapper of Fx_StartLucentBeam (Fx_SpellKindHandlers kind 6, spell $28).
Fx_StartLucentBeamFar:
    jsr Fx_StartLucentBeam
    rtl

; Starts Lucent Beam (kind 6, spell $28): loads Fx_LucentBeamEffect into slot 3 with the
; palette layer, frameLimit = 0 (65536 frames), and gives each of the first targetCount slots a
; beam that starts at the effect position, target n (1-3) at heading + n * $40, with
; Fx_StepLucentBeamThunk / Fx_FreeLucentBeamThunk. In: Y = FxSpellEffect.
Fx_StartLucentBeam:
@targetsLeft = $01
@spellEffect = $02                      ; Y at entry
@effectSlot = $04
@heading = $06                          ; + $40 per target
@paletteLayer = $07                     ; from Fx_LoadEffectFar
@startPos = $09                         ; low byte x, high byte y (the effect position)
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000A
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    sty z:@spellEffect
    .i16
    ldx #.loword(Fx_LucentBeamEffect)
    jsl Fx_LoadEffectFar
    stx z:@paletteLayer
    txa
    ldx z:@spellEffect
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::arg,x
    lda #$0000
    sta a:FxSpellEffect::frameLimit,x
    lda #.loword(Fx_StepPaletteLayer)
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::stepHandler,x
    lda #.loword(Fx_EndPaletteLayer)
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::endHandler,x
    sep #$20
    .a8
    lda a:FxSpellEffect::targetCount,x
    sta z:@targetsLeft
    lda a:FxSpellEffect::heading,x
    sta z:@heading
    lda a:FxSpellEffect::posX,x
    sta z:@startPos
    lda a:FxSpellEffect::posY,x
    sta z:@startPos+1
@nextTarget:
    stx z:@effectSlot
    lda z:@heading
    clc
    adc #$40
    sta z:@heading
    xba
    lda a:FxEffectSlot::target,x
    ldx z:@paletteLayer
    ldy z:@startPos
    jsr Fx_AllocLucentBeam
    rep #$20
    .a16
    txa
    ldx z:@effectSlot
    sta a:FxEffectSlot::arg,x
    lda #.loword(Fx_StepLucentBeamThunk)
    sta a:FxEffectSlot::stepHandler,x
    lda #.loword(Fx_FreeLucentBeamThunk)
    sta a:FxEffectSlot::endHandler,x
    clc
    txa
    adc #$0008
    tax
    sep #$20
    .a8
    dec z:@targetsLeft
    bne @nextTarget
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; Allocates a Lucent Beam record ($156 bytes zeroed): target position, head at the start
; position, the first direction (heading / 64: 0 +x, 1 +y, 2 -x, 3 -y) with its 16-pixel
; velocity, a first segment of 2-5 steps, and 20 segment sprites (priority $0F, palette =
; colourSelect bits 4-6). In: A low = target slot, A high = heading, Y low = start x,
; Y high = start y, X = loaded effect. Out: X = FxLucentBeam.
Fx_AllocLucentBeam:
@target = $01                           ; A low byte at entry
@beam = $02
@spritePalette = $04                    ; colourSelect bits 4-6
@direction = $05                        ; heading / 64
@startPos = $06                         ; Y at entry: low byte x, high byte y
@enteredA = $08                         ; stack: A at entry, the copy the prologue pushed
@segmentsLeft = $08
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    sta z:@target
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:@direction
    sty z:@startPos
    lda a:FxPaletteLayer::colourSelect,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:@spritePalette
    ldx #$0156
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:@beam
    clc
    rep #$20
    .a16
    txa
    adc #$0140
    tax
    sep #$20
    .a8
    lda z:@target
    jsl Fx_GetActorPositionFar
    ldx z:@beam
    lda z:@startPos
    sta a:FxLucentBeam::posX,x
    lda z:@startPos+1
    sta a:FxLucentBeam::posY,x
    lda #$01
    sta a:FxLucentBeam::phaseTimer,x
    lda #$04
    jsl Fx_RandomBelowFar
    inc a
    inc a
    ldx z:@beam
    sta a:FxLucentBeam::segmentLength,x
    lda z:@direction
    sta a:FxLucentBeam::direction,x
    rep #$20
    .a16
    and #$00FF
    beq @right
    dec a
    beq @down
    dec a
    beq @left
    lda #$FFF0
    sta a:FxLucentBeam::velY,x
    bra @allocSegments
@right:
    lda #$0010
    sta a:FxLucentBeam::velX,x
    bra @allocSegments
@down:
    lda #$0010
    sta a:FxLucentBeam::velY,x
    bra @allocSegments
@left:
    lda #$FFF0
    sta a:FxLucentBeam::velX,x
@allocSegments:
    lda #$0014
    sta z:@segmentsLeft
@nextSegment:
    phx
    lda #$000F
    jsl Fx_AllocSpriteFar
    lda z:@spritePalette
    sta a:FxSprite::palette,x
    txa
    plx
    sta a:FxBeamSegment::sprite,x
    clc
    txa
    adc #$0010
    tax
    dec z:@segmentsLeft
    bne @nextSegment
    ldx z:@beam
    tsc
    clc
    adc #$0009
    tcs
    plp
    pld
    rts

; Far wrapper of Fx_FreeLucentBeam (reached through Fx_FreeLucentBeamThunk).
Fx_FreeLucentBeamFar:
    jsr Fx_FreeLucentBeam
    rtl

; End handler of Lucent Beam: frees the 20 segment sprites and the record.
; In: X = FxLucentBeam.
Fx_FreeLucentBeam:
@segmentsLeft = $01
@beam = $03                             ; X at entry
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:@beam
    txy
    lda #$0014
    sta z:@segmentsLeft
@nextSegment:
    ldx a:FxBeamSegment::sprite,y
    phy
    jsl Fx_FreeSpriteFar
    ply
    clc
    tya
    adc #$0010
    tay
    dec z:@segmentsLeft
    bne @nextSegment
    ldx z:@beam
    jsl Fx_FreeFar
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Animates the 20 beam segments: when a segment's frame timer runs out it draws its next frame;
; when 3 frames are left it holds for 32 frames, after the last the segment stops.
; In: X = first FxBeamSegment. Out: A = number of frames drawn. X is not kept.
Fx_AnimateLucentBeam:
@segmentsLeft = $01
@segment = $03
@framesDrawn = $05                      ; returned in A
@returnA = $05                          ; stack: the epilogue's PLA pulls it into A
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    stz z:@framesDrawn
    lda #$0014
    sta z:@segmentsLeft
@nextSegment:
    dec a:FxBeamSegment::frameTimer,x
    bne @advance
    inc z:@framesDrawn
    txy
    ldx a:FxBeamSegment::frame,y
    lda a:FxBeamSegment::posY,y
    pha
    lda a:FxBeamSegment::posX,y
    pha
    sty z:@segment
    jsl Fx_SetSpriteFromFrameFar
    txa
    ldx z:@segment
    sta a:FxBeamSegment::frame,x
    ply
    ply
    dec a:FxBeamSegment::framesLeft,x
    beq @advance
    lda #$0001
    sta a:FxBeamSegment::frameTimer,x
    lda a:FxBeamSegment::framesLeft,x
    cmp #$0003
    bne @advance
    lda #$0020
    sta a:FxBeamSegment::frameTimer,x
@advance:
    clc
    txa
    adc #$0010
    tax
    tax
    dec z:@segmentsLeft
    bne @nextSegment
    lda z:@framesDrawn
    sta @returnA,s
    tsc
    clc
    adc #$0004
    tcs
    pla
    plp
    pld
    rts

; Turns the beam 90 degrees toward the target: when moving vertically it picks right
; or left by the target's x, otherwise down or up by its y. The old direction moves
; to bits 2-3. In: X = FxLucentBeam. Stack frame without locals.
Fx_TurnLucentBeam:
@oldDirection = $01                     ; bits 0-1 of direction, shifted to bits 2-3
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    lda a:FxLucentBeam::direction,x
    and #$0003
    sta z:@oldDirection
    and #$0001
    beq @horizontal
    lda a:FxLucentBeam::targetX,x
    cmp a:FxLucentBeam::posX,x
    bmi @testOverflowX
    bvs @turnLeft
    bra @turnRight
@testOverflowX:
    bvc @turnLeft
@turnRight:
    lda #$0000
    bra @storeDirection
@turnLeft:
    lda #$0002
    bra @storeDirection
@horizontal:
    lda a:FxLucentBeam::targetY,x
    cmp a:FxLucentBeam::posY,x
    bmi @testOverflowY
    bvs @turnUp
    bra @turnDown
@testOverflowY:
    bvc @turnUp
@turnDown:
    lda #$0001
    bra @storeDirection
@turnUp:
    lda #$0003
@storeDirection:
    asl z:@oldDirection
    asl z:@oldDirection
    ora z:@oldDirection
    sta a:FxLucentBeam::direction,x
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Sets the beam velocity for its direction and the length of the next straight run: 2-5 segments,
; one less when the target is 16-31 pixels ahead along the new direction, one more when it is
; 16-31 pixels behind, both measured from one step (16 pixels) past the head.
; In: X = FxLucentBeam. Out: A = velY.
Fx_SetLucentBeamVelocity:
@runPixels = $01                        ; segmentLength * 16; never read
@velX = $03
@enteredA = $05                         ; stack: A at entry, the copy the prologue pushed
@returnA = $05                          ; stack: the epilogue's PLA pulls it into A
@velY = $05
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda @enteredA,s
    stz z:@velX
    stz z:@velY
    phx
    lda #$0004
    jsl Fx_RandomBelowFar
    inc a
    inc a
    plx
    sta a:FxLucentBeam::segmentLength,x
    asl a
    asl a
    asl a
    asl a
    sta z:@runPixels
    lda a:FxLucentBeam::direction,x
    and #$0003
    beq @right
    dec a
    beq @down
    dec a
    beq @left
    lda #$FFF0
    sta z:@velY
    clc
    adc a:FxLucentBeam::posY,x
    sec
    sbc a:FxLucentBeam::targetY,x
    bcs @shortenY
    eor #$FFFF
    inc a
@lengthenY:
    cmp #$0020
    bcs @store
    cmp #$0010
    bcc @store
    inc a:FxLucentBeam::segmentLength,x
    bra @store
@down:
    lda #$0010
    sta z:@velY
    clc
    adc a:FxLucentBeam::posY,x
    sec
    sbc a:FxLucentBeam::targetY,x
    bcs @lengthenY
    eor #$FFFF
    inc a
@shortenY:
    cmp #$0020
    bcs @store
    cmp #$0010
    bcc @store
    dec a:FxLucentBeam::segmentLength,x
    bra @store
@left:
    lda #$FFF0
    sta z:@velX
    clc
    adc a:FxLucentBeam::posX,x
    sec
    sbc a:FxLucentBeam::targetX,x
    bcs @shortenX
    eor #$FFFF
    inc a
@lengthenX:
    cmp #$0020
    bcs @store
    cmp #$0010
    bcc @store
    inc a:FxLucentBeam::segmentLength,x
    bra @store
@right:
    lda #$0010
    sta z:@velX
    clc
    adc a:FxLucentBeam::posX,x
    sec
    sbc a:FxLucentBeam::targetX,x
    bcs @lengthenX
    eor #$FFFF
    inc a
@shortenX:
    cmp #$0020
    bcs @store
    cmp #$0010
    bcc @store
    dec a:FxLucentBeam::segmentLength,x
@store:
    lda z:@velX
    sta a:FxLucentBeam::velX,x
    lda z:@velY
    sta a:FxLucentBeam::velY,x
    sta @returnA,s
    tsc
    clc
    adc #$0004
    tcs
    pla
    plp
    pld
    rts

; Lays the next beam segment (segmentIndex + 1, ring of 20): when the straight run is used up it
; turns (Fx_TurnLucentBeam) and picks a new run, and the segment gets the corner frame for the
; old and new directions; otherwise the straight one. Frame = Fx_BeamSegmentFrames + 12 *
; (old direction * 4 + new), six frames. In: X = FxLucentBeam. Out: Y = the segment.
Fx_AdvanceLucentBeam:
@beam = $01                             ; X at entry
@directionPair = $03                    ; old direction, then old * 4 + new
@segment = $05
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    stx z:@beam
    lda a:FxLucentBeam::direction,x
    and #$0003
    sta z:@directionPair
    lda a:FxLucentBeam::segmentIndex,x
    inc a
    cmp #$0014
    bcc @storeIndex
    lda #$0000
@storeIndex:
    sta a:FxLucentBeam::segmentIndex,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:@beam
    sta z:@segment
    dec a:FxLucentBeam::segmentLength,x
    bne @straight
    jsr Fx_TurnLucentBeam
    lda a:FxLucentBeam::direction,x
    ldy z:@segment
    sta a:FxBeamSegment::direction,y
    sta z:@directionPair
    jsr Fx_SetLucentBeamVelocity
    bra @setFrame
@straight:
    lda z:@directionPair
    asl a
    asl a
    ora z:@directionPair
    sta z:@directionPair
    ldy z:@segment
    sta a:FxBeamSegment::direction,y
@setFrame:
    lda z:@directionPair
    asl a
    clc
    adc z:@directionPair
    asl a
    asl a
    clc
    adc #.loword(Fx_BeamSegmentFrames)
    sec
    sbc #.loword(Fx_EffectData)
    ldy z:@segment
    sta a:FxBeamSegment::frame,y
    lda #$0006
    sta a:FxBeamSegment::framesLeft,y
    ldx z:@beam
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Lays the last segment when the head reaches the target (end frames Fx_BeamEndFramesB while
; the target is still ahead along the direction, else Fx_BeamEndFramesA; 8 bytes per
; direction; four frames), stops the head and moves to phase 1 after 120 frames.
; In: X = FxLucentBeam. Out: Y = the segment.
Fx_EndLucentBeam:
@beam = $01                             ; X at entry
@endFrames = $07                        ; Fx_BeamEndFramesA / B + direction * 8
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    stx z:@beam
    .i16
    ldy #.loword(Fx_BeamEndFramesB)
    lda a:FxLucentBeam::direction,x
    bit #$0001
    beq @horizontal
    lda a:FxLucentBeam::posY,x
    sec
    sbc a:FxLucentBeam::targetY,x
    bra @pickSide
@horizontal:
    lda a:FxLucentBeam::posX,x
    sec
    sbc a:FxLucentBeam::targetX,x
@pickSide:
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    xba
    eor a:FxLucentBeam::direction,x
    and #$0002
    bne @storeEndFrames
    ldy #.loword(Fx_BeamEndFramesA)
@storeEndFrames:
    sty z:@endFrames
    lda a:FxLucentBeam::direction,x
    and #$0003
    asl a
    asl a
    asl a
    clc
    adc z:@endFrames
    sta z:@endFrames
    lda a:FxLucentBeam::segmentIndex,x
    inc a
    cmp #$0014
    bcc @storeIndex
    lda #$0000
@storeIndex:
    sta a:FxLucentBeam::segmentIndex,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:@beam
    tay
    lda a:FxLucentBeam::direction,x
    sta a:FxBeamSegment::direction,y
    lda z:@endFrames
    sec
    sbc #.loword(Fx_EffectData)
    sta a:FxBeamSegment::frame,y
    lda #$0004
    sta a:FxBeamSegment::framesLeft,y
    stz a:FxLucentBeam::velX,x
    stz a:FxLucentBeam::velY,x
    lda #$0078
    sta a:FxLucentBeam::phaseTimer,x
    inc a:FxLucentBeam::phase,x
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

; Phase 0 of Lucent Beam: moves the head one step and lays a segment there, or the
; end segment once it is within 16 pixels of the target on both axes.
; In: Y = FxLucentBeam. Stack frame without locals.
Fx_LucentBeamTravel:
@nearX = $01                            ; 1 when the head is within 16 pixels of the target's x
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    tyx
    stz z:@nearX
    lda a:FxLucentBeam::posX,x
    clc
    adc a:FxLucentBeam::velX,x
    sta a:FxLucentBeam::posX,x
    sec
    sbc a:FxLucentBeam::targetX,x
    bcs @testX
    eor #$FFFF
    inc a
@testX:
    cmp #$0010
    bcs @moveY
    inc z:@nearX
@moveY:
    lda a:FxLucentBeam::posY,x
    clc
    adc a:FxLucentBeam::velY,x
    sta a:FxLucentBeam::posY,x
    sec
    sbc a:FxLucentBeam::targetY,x
    bcs @testY
    eor #$FFFF
    inc a
@testY:
    cmp #$0010
    bcs @advance
    ldy z:@nearX
    beq @advance
    jsr Fx_EndLucentBeam
    bra @placeSegment
@advance:
    jsr Fx_AdvanceLucentBeam
@placeSegment:
    lda a:FxLucentBeam::posX,x
    sta a:FxBeamSegment::posX,y
    lda a:FxLucentBeam::posY,x
    sta a:FxBeamSegment::posY,y
    lda #$0001
    sta a:FxBeamSegment::frameTimer,y
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Phase 1: plays sound $C1 and sets CGADSUB = $03 (add to BG1 and BG2) through the frame
; register list; next phase on the next frame. In: Y = FxLucentBeam, X = 2 (phase * 2 from
; Fx_StepLucentBeam), so the pan byte meant to be the target x is read from 7E:0144 (targetX
; offset + 2). Out: X = FxLucentBeam.
Fx_LucentBeamColourAdd:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phy
    lda a:FxLucentBeam::targetX,x
    xba
    lda #$C1
    jsl Fx_PlaySoundFar
    lda #<CGADSUB
    jsl Fx_NewRegisterWriteFar
    lda #$03
    sta a:FxRegWrite::value,x
    jsl Fx_SubmitRegisterWriteFar
    plx
    lda #$01
    sta a:FxLucentBeam::phaseTimer,x
    inc a:FxLucentBeam::phase,x
    plp
    pld
    rts

; Phase 2: sets CGADSUB = $83 (subtract, BG1 and BG2) through the frame register list; next
; phase on the next frame. In: Y = FxLucentBeam. Out: X = FxLucentBeam.
Fx_LucentBeamColourSubtract:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phy
    lda #<CGADSUB
    jsl Fx_NewRegisterWriteFar
    lda #$83
    sta a:FxRegWrite::value,x
    jsl Fx_SubmitRegisterWriteFar
    plx
    lda #$01
    sta a:FxLucentBeam::phaseTimer,x
    inc a:FxLucentBeam::phase,x
    plp
    pld
    rts

; Phase 3: ends the beam (phase 4; phaseTimer low byte 0, so no further phase runs).
; In: Y = FxLucentBeam. Out: X = FxLucentBeam.
Fx_LucentBeamFinish:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    tyx
    stz a:FxLucentBeam::phaseTimer,x
    inc a:FxLucentBeam::phase,x
    plp
    pld
    rts

; Phase handlers of Lucent Beam, indexed by FxLucentBeam::phase (Fx_StepLucentBeam).
Fx_LucentBeamPhaseHandlers:
    .addr .loword(Fx_LucentBeamTravel)
    .addr .loword(Fx_LucentBeamColourAdd)
    .addr .loword(Fx_LucentBeamColourSubtract)
    .addr .loword(Fx_LucentBeamFinish)

; Far wrapper of Fx_StepLucentBeam (reached through Fx_StepLucentBeamThunk).
Fx_StepLucentBeamFar:
    jsr Fx_StepLucentBeam
    rtl

; Step handler of Lucent Beam: every phaseTimer frames (2 after each call, unless the phase
; handler sets it) runs the phase handler with Y = beam, X = phase * 2 (each handler leaves
; X = beam), then animates the segments.
; In: X = FxLucentBeam. Out: A = 0 in phase 4, else $FFFF. No frame.
Fx_StepLucentBeam:
    phd
    php
    rep #$20
    .a16
    dec a:FxLucentBeam::phaseTimer,x
    bne @animate
    lda #$0002
    sta a:FxLucentBeam::phaseTimer,x
    txy
    lda a:FxLucentBeam::phase,x
    asl a
    tax
    jsr (.loword(Fx_LucentBeamPhaseHandlers),x)
@animate:
    phx
    jsr Fx_AnimateLucentBeam
    plx
    lda a:FxLucentBeam::phase,x
    and #$0004
    beq @returnResult
    lda #$FFFF
@returnResult:
    eor #$FFFF
    plp
    pld
    rts
