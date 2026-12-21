; fx/fireball.s
; D3:ED5F-D3:F228
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D3"

.export Fx_FreeFireballFar, Fx_StartFireballFar, Fx_StepFireballFar

; Allocates a fireball for one target ($240 bytes filled with $F0): start position (also history
; entry 0), heading, target position and ten trail sprites (priority 3, palette = colourSelect
; bits 4-6), whose frame bases and start delays come from Fx_FireballTrailFrameBases /
; Fx_FireballTrailHistory (in reverse order).
; In: A low = heading, A high = target slot, X low = start x, X high = start y,
; Y = loaded effect. Out: X = FxFireball.
Fx_AllocFireball:
@heading = $01                          ; A low byte at entry
@startPos = $02                         ; X at entry: low byte x, high byte y
@fireball = $04
@spritesLeft = $06                      ; minus 1 = index into the trail tables
@enteredA = $08                         ; stack: A at entry, the copy the prologue pushed
@target = $08                           ; A high byte at entry
@spritePalette = $09                    ; colourSelect, then its bits 4-6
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
    sta z:@heading
    xba
    sta z:@target
    stx z:@startPos
    lda a:FxPaletteLayer::colourSelect,y
    sta z:@spritePalette
    ldx #$0240
    lda #$F0
    jsl Fx_AllocFilledFar
    stx z:@fireball
    lda z:@heading
    sta a:FxFireball::heading,x
    stz a:FxFireball::historyIndex,x
    stz a:FxFireball::turn,x
    stz a:FxFireball::posX,x
    stz a:FxFireball::posY,x
    lda z:@startPos
    rep #$20
    .a16
    and #$00FF
    sta a:FxFireball::history+2,x
    sta a:FxFireball::posX+1,x
    lda z:@startPos+1
    and #$00FF
    sta a:FxFireball::history,x
    sta a:FxFireball::posY+1,x
    clc
    txa
    adc #$0230
    tax
    lda z:@target
    jsl Fx_GetActorPositionFar
    lda #$000A
    sta z:@spritesLeft
    sep #$20
    .a8
    lda z:@spritePalette
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:@spritePalette
    ldy z:@fireball
@nextTrailSprite:
    phy
    lda #$03
    jsl Fx_AllocSpriteFar
    lda z:@spritePalette
    sta a:FxSprite::palette,x
    lda #$F0
    sta a:FxSprite::posY,x
    rep #$20
    .a16
    txa
    ply
    sta a:FxFireballTrail::sprite,y
    ldx z:@spritesLeft
    dex
    sep #$20
    .a8
    lda f:Fx_FireballTrailFrameBases,x
    sta a:FxFireballTrail::frameBase,y
    lda f:Fx_FireballTrailHistory,x
    sta a:FxFireballTrail::historyIndex,y
    clc
    rep #$20
    .a16
    tya
    adc #$0008
    tay
    sep #$20
    .a8
    dec z:@spritesLeft
    bne @nextTrailSprite
    ldx z:@fireball
    rep #$20
    .a16
    tsc
    clc
    adc #$0009
    tcs
    plp
    pld
    rts

; Far wrapper of Fx_FreeFireball (reached through Fx_FreeFireballThunk).
Fx_FreeFireballFar:
    jsr Fx_FreeFireball
    rtl

; End handler of a fireball: frees the ten trail sprites and the record.
; In: X = FxFireball.
Fx_FreeFireball:
@spritesLeft = $01
@fireball = $03                         ; X at entry
@trail = $05                            ; FxFireballTrail of the current sprite
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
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
    stx z:@fireball
    lda #$000A
    sta z:@spritesLeft
    txa
    clc
    adc #$0000
@nextTrailSprite:
    sta z:@trail
    tay
    ldx a:FxFireballTrail::sprite,y
    jsl Fx_FreeSpriteFar
    lda z:@trail
    clc
    adc #$0008
    dec z:@spritesLeft
    bne @nextTrailSprite
    ldx z:@fireball
    jsl Fx_FreeFar
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Far wrapper of Fx_StartFireball (Fx_SpellKindHandlers kind 0, spell $0C).
Fx_StartFireballFar:
    jsr Fx_StartFireball
    rtl

; Starts Fireball (kind 0, spell $0C): loads Fx_FireballEffect into slot 3 with the palette
; layer, frame limit $F0, and launches one fireball per target from the effect position,
; headings heading - $40, heading, heading + $40. Slots 1 and 2 get a fireball (aimed at the
; slot's target, heading / heading + $40) even when the cast had fewer targets, so there are
; always three; their phase counters start at 2, 3 and 6 to stagger them. The target byte of
; a slot the cast did not fill is 0 (the record's fill), so such a fireball homes on actor slot 0.
; In: Y = FxSpellEffect.
Fx_StartFireball:
@targetsLeft = $01
@spellEffect = $02                      ; Y at entry
@effectSlot = $04
@headingOffset = $06                    ; $C0, $00, $40 for the three fireballs
@paletteLayer = $07                     ; from Fx_LoadEffectFar
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0008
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
    ldx #.loword(Fx_FireballEffect)
    jsl Fx_LoadEffectFar
    stx z:@paletteLayer
    inc a:FxPaletteLayer::paletteTimer,x
    txa
    ldx z:@spellEffect
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::arg,x
    lda #$00F0
    sta a:FxSpellEffect::frameLimit,x
    lda #.loword(Fx_StepPaletteLayer)
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::stepHandler,x
    lda #.loword(Fx_EndPaletteLayer)
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::endHandler,x
    sep #$20
    .a8
    lda #$C0
    sta z:@headingOffset
    lda a:FxSpellEffect::targetCount,x
    sta z:@targetsLeft
    clc
    rep #$20
    .a16
    txa
    adc #$0000
    tax
    sep #$20
    .a8
@nextTarget:
    stx z:@effectSlot
    lda a:FxEffectSlot::target,x
    xba
    ldx z:@spellEffect
    lda a:FxSpellEffect::heading,x
    clc
    adc z:@headingOffset
    tay
    lda a:FxSpellEffect::posY,x
    xba
    lda a:FxSpellEffect::posX,x
    rep #$20
    .a16
    tax
    tya
    ldy z:@paletteLayer
    jsr Fx_AllocFireball
    txa
    ldx z:@effectSlot
    sta a:FxEffectSlot::arg,x
    lda #.loword(Fx_StepFireballThunk)
    sta a:FxEffectSlot::stepHandler,x
    lda #.loword(Fx_FreeFireballThunk)
    sta a:FxEffectSlot::endHandler,x
    clc
    txa
    adc #$0008
    tax
    sep #$20
    .a8
    lda z:@headingOffset
    clc
    adc #$40
    sta z:@headingOffset
    dec z:@targetsLeft
    bne @nextTarget
    ldx z:@spellEffect
    ldy a:FxSpellEffect::slots+FxEffectSlot::arg,x
    lda #$02
    sta a:FxFireball::phase,y
    ldy a:FxSpellEffect::slots+1*.sizeof(FxEffectSlot)+FxEffectSlot::arg,x
    bne @haveSecond
    lda a:FxSpellEffect::posY,x
    xba
    lda a:FxSpellEffect::posX,x
    tay
    lda a:FxSpellEffect::slots+1*.sizeof(FxEffectSlot)+FxEffectSlot::target,x
    xba
    lda a:FxSpellEffect::heading,x
    tyx
    jsr Fx_AllocFireball
    rep #$20
    .a16
    txa
    ldx z:@spellEffect
    sta a:FxSpellEffect::slots+1*.sizeof(FxEffectSlot)+FxEffectSlot::arg,x
    tay
    lda #.loword(Fx_StepFireballThunk)
    sta a:FxSpellEffect::slots+1*.sizeof(FxEffectSlot)+FxEffectSlot::stepHandler,x
    lda #.loword(Fx_FreeFireballThunk)
    sta a:FxSpellEffect::slots+1*.sizeof(FxEffectSlot)+FxEffectSlot::endHandler,x
    sep #$20
    .a8
@haveSecond:
    lda #$03
    sta a:FxFireball::phase,y
    ldy a:FxSpellEffect::slots+2*.sizeof(FxEffectSlot)+FxEffectSlot::arg,x
    bne @haveThird
    lda a:FxSpellEffect::posY,x
    xba
    lda a:FxSpellEffect::posX,x
    tay
    lda a:FxSpellEffect::slots+2*.sizeof(FxEffectSlot)+FxEffectSlot::target,x
    xba
    lda a:FxSpellEffect::heading,x
    clc
    adc #$40
    tyx
    jsr Fx_AllocFireball
    rep #$20
    .a16
    txa
    ldx z:@spellEffect
    sta a:FxSpellEffect::slots+2*.sizeof(FxEffectSlot)+FxEffectSlot::arg,x
    tay
    lda #.loword(Fx_StepFireballThunk)
    sta a:FxSpellEffect::slots+2*.sizeof(FxEffectSlot)+FxEffectSlot::stepHandler,x
    lda #.loword(Fx_FreeFireballThunk)
    sta a:FxSpellEffect::slots+2*.sizeof(FxEffectSlot)+FxEffectSlot::endHandler,x
    sep #$20
    .a8
@haveThird:
    lda #$06
    sta a:FxFireball::phase,y
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

; Draws one trail sprite of a fireball: frame (A*3 + frameBase)*2 of Fx_FireballTrailFrames at
; the trail entry's position. Stack frame without locals (D = S+1).
; In: A = frame step (0-8), X = FxFireballTrail.
Fx_DrawFireballTrailSprite:
@frameStep = $01                        ; A low byte at entry
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    sep #$20
    .a8
    sta z:@frameStep
    asl a
    clc
    adc z:@frameStep
    clc
    adc a:FxFireballTrail::frameBase,x
    asl a
    rep #$20
    .a16
    and #$00FF
    clc
    adc #.loword(Fx_FireballTrailFrames)
    sec
    sbc #.loword(Fx_EffectData)
    txy
    tax
    lda a:FxFireballTrail::posY,y
    pha
    lda a:FxFireballTrail::posX,y
    pha
    jsl Fx_SetSpriteFromFrameFar
    pla
    pla
    sep #$20
    .a8
    pla
    plp
    pld
    rts

; Returns the address of an entry of the fireball's position history.
; In: A = entry index (0-119), X = FxFireball. Out: Y = FxFireball::history + 4*A.
Fx_GetFireballHistoryEntry:
@fireball = $01                         ; stack: X at entry: the FxFireball record
    phd
    php
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    phx
    clc
    adc @fireball,s
    clc
    adc #$0050
    ply
    tay
    plp
    pld
    rts

; Moves a fireball A pixels along its heading (Fx_ScaleByteBySine / Cosine into the
; fixed position), writes the new position into the history ring (120 entries), and moves each
; started trail sprite to the history entry it follows; the first seven use frame step 8, the
; last three the heading's octant. Waiting trail sprites (historyIndex bit 7) count up to 0.
; In: A low byte = speed, X = FxFireball.
Fx_MoveFireball:
@spritesLeft = $01
@fireball = $03                         ; X at entry
@trail = $05                            ; FxFireballTrail of the current sprite
@stepY = $07                            ; speed * sine of the heading, 8.8; +1 is the whole part
@stepX = $09                            ; speed * cosine of the heading, 8.8; +1 is the whole part
@enteredA = $0B                         ; stack: A at entry, the copy the prologue pushed
@octantStep = $0B                       ; frame step from the heading's octant
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$000A
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    stx z:@fireball
    xba
    lda a:FxFireball::heading,x
    rep #$20
    .a16
    pha
    jsl Fx_ScaleByteBySineFar
    sta z:@stepY
    pla
    jsl Fx_ScaleByteByCosineFar
    sta z:@stepX
    ldx z:@fireball
    clc
    adc a:FxFireball::posX,x
    sta a:FxFireball::posX,x
    sep #$20
    .a8
    lda z:@stepX+1
    and #$80
    beq @addHighX
    lda #$FF
@addHighX:
    adc a:FxFireball::posX+2,x
    sta a:FxFireball::posX+2,x
    rep #$20
    .a16
    lda z:@stepY
    clc
    adc a:FxFireball::posY,x
    sta a:FxFireball::posY,x
    sep #$20
    .a8
    lda z:@stepY+1
    and #$80
    beq @addHighY
    lda #$FF
@addHighY:
    adc a:FxFireball::posY+2,x
    sta a:FxFireball::posY+2,x
    lda a:FxFireball::heading,x
    clc
    adc #$10
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:@octantStep
    lda a:FxFireball::historyIndex,x
    inc a
    cmp #$78
    bcc @storeHistory
    lda #$00
@storeHistory:
    sta a:FxFireball::historyIndex,x
    jsr Fx_GetFireballHistoryEntry
    rep #$20
    .a16
    lda a:FxFireball::posX+1,x
    sta a:FxPosition::posX,y
    lda a:FxFireball::posY+1,x
    sta a:FxPosition::posY,y
    lda #$000A
    sta z:@spritesLeft
    ldx z:@fireball
    clc
    txa
    adc #$0000
    tax
@nextTrailSprite:
    stx z:@trail
    lda a:FxFireballTrail::historyIndex,x
    and #$00FF
    bit #$0080
    bne @advanceAge
    ldx z:@fireball
    jsr Fx_GetFireballHistoryEntry
    ldx z:@trail
    lda a:FxPosition::posX,y
    sta a:FxFireballTrail::posX,x
    lda a:FxPosition::posY,y
    sta a:FxFireballTrail::posY,x
    lda z:@spritesLeft
    cmp #$0004
    bcc @octantFrame
    lda #$0008
    bra @drawTrail
@octantFrame:
    lda z:@octantStep
@drawTrail:
    jsr Fx_DrawFireballTrailSprite
@advanceAge:
    ldx z:@trail
    sep #$20
    .a8
    lda a:FxFireballTrail::historyIndex,x
    inc a
    cmp #$78
    bcc @storeTrailIndex
    bit #$80
    bne @storeTrailIndex
    lda #$00
@storeTrailIndex:
    sta a:FxFireballTrail::historyIndex,x
    rep #$20
    .a16
    clc
    txa
    adc #$0008
    tax
    dec z:@spritesLeft
    bne @nextTrailSprite
    tsc
    clc
    adc #$000C
    tcs
    plp
    pld
    rts

; Plays sound $52 (panned by the fireball's x) and turns the offset from the fireball to its
; target into the fireball's own frame of reference, at half scale: |dx| and |dy| (low bytes
; only) are halved before the sine / cosine products.
; In: X = FxFireball. Out: X = distance ahead (along the heading), Y = sideways distance,
; both signed 8.8 of the half distance.
Fx_GetFireballTargetOffset:
@fireball = $01                         ; X at entry
@deltaSign = $03                        ; $FFFF when the target delta is negative, shifted into the carry twice
@dySine = $05
@dyCosine = $07
@dxSine = $09
@dxCosine = $0B
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000C
    tcd
    tcs
    sep #$20
    .a8
    stx z:@fireball
    lda a:FxFireball::posX+1,x
    xba
    lda #$52
    jsl Fx_PlaySoundFar
    rep #$20
    .a16
    ldx z:@fireball
    lda a:FxFireball::targetY,x
    sec
    sbc a:FxFireball::posY+1,x
    stz z:@deltaSign
    bit #$8000
    beq @halveDy
    dec z:@deltaSign
    eor #$FFFF
    inc a
@halveDy:
    sep #$20
    .a8
    lsr a
    xba
    lda a:FxFireball::heading,x
    rep #$20
    .a16
    pha
    jsl Fx_ScaleByteBySineFar
    asl z:@deltaSign
    bcc @storeDySine
    eor #$FFFF
    inc a
@storeDySine:
    sta z:@dySine
    pla
    jsl Fx_ScaleByteByCosineFar
    asl z:@deltaSign
    bcc @storeDyCosine
    eor #$FFFF
    inc a
@storeDyCosine:
    sta z:@dyCosine
    ldx z:@fireball
    lda a:FxFireball::targetX,x
    sec
    sbc a:FxFireball::posX+1,x
    stz z:@deltaSign
    bit #$8000
    beq @halveDx
    dec z:@deltaSign
    eor #$FFFF
    inc a
@halveDx:
    sep #$20
    .a8
    lsr a
    xba
    lda a:FxFireball::heading,x
    rep #$20
    .a16
    pha
    jsl Fx_ScaleByteBySineFar
    asl z:@deltaSign
    bcc @storeDxSine
    eor #$FFFF
    inc a
@storeDxSine:
    sta z:@dxSine
    pla
    jsl Fx_ScaleByteByCosineFar
    asl z:@deltaSign
    bcc @combine
    eor #$FFFF
    inc a
@combine:
    sta z:@dxCosine
    clc
    adc z:@dySine
    tax
    lda z:@dyCosine
    sec
    sbc z:@dxSine
    tay
    tsc
    clc
    adc #$000C
    tcs
    plp
    pld
    rts

; Far wrapper of Fx_StepFireball (reached through Fx_StepFireballThunk).
Fx_StepFireballFar:
    jsr Fx_StepFireball
    rtl

; Step handler of a fireball: on four of every six frames (phase 5, 4, 3, 1) it steers: when
; no turn is pending and |sideways| / (|ahead| / 256) is below $20 it starts a turn of 32
; against the sideways sign (applied 8 per update), otherwise it turns 8 toward that sign
; at once; then moves 5 pixels, or 2 when |ahead| has not shrunk since the last steering
; step (on updates that only apply a pending turn, the local holding |ahead| is never set).
; Always returns A low byte = $FF (the frame limit ends the effect). In: X = FxFireball.
Fx_StepFireball:
@fireball = $01                         ; X at entry
@sidewaysSign = $03                     ; $FFFF when the sideways distance is negative
@aheadDistance = $05                    ; |ahead|; +1 (its whole part) is the divisor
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
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda a:FxFireball::phase,x
    dec a
    sta a:FxFireball::phase,x
    bne @testPhase2
    lda #$06
    sta a:FxFireball::phase,x
    jmp @return
@testPhase2:
    cmp #$02
    bne @steer
    jmp @return
@steer:
    stx z:@fireball
    lda a:FxFireball::turn,x
    bne @applyTurn
    jsr Fx_GetFireballTargetOffset
    rep #$20
    .a16
    txa
    bit #$8000
    beq @storeAhead
    eor #$FFFF
    inc a
@storeAhead:
    sta z:@aheadDistance
    stz z:@sidewaysSign
    tya
    bit #$8000
    beq @divide
    dec z:@sidewaysSign
    eor #$FFFF
    inc a
@divide:
    ldx z:@fireball
    sta f:WRDIVL
    sep #$20
    .a8
    lda z:@aheadDistance+1
    sta f:WRDIVB
    rep #$20
    .a16
    pha
    pla
    pha
    pla
    lda f:RDDIVL
    cmp #$0020
    sep #$20
    .a8
    bcs @turnFull
    lda #$20
    asl z:@sidewaysSign
    bcs @storeTurn
    eor #$FF
    inc a
@storeTurn:
    sta a:FxFireball::turn,x
@applyTurn:
    bit #$80
    bne @turnNegative
    sec
    sbc #$08
    sta a:FxFireball::turn,x
    lda #$08
    bra @addTurn
@turnNegative:
    clc
    adc #$08
    sta a:FxFireball::turn,x
    lda #$F8
    bra @addTurn
@turnFull:
    lda #$08
    asl z:@sidewaysSign
    bcc @addTurn
    lda #$F8
@addTurn:
    clc
    adc a:FxFireball::heading,x
    sta a:FxFireball::heading,x
    rep #$20
    .a16
    .i16
    ldy #$0005
    lda z:@aheadDistance
    cmp a:FxFireball::distance,x
    bcc @storeDistance
    ldy #$0002
@storeDistance:
    sta a:FxFireball::distance,x
    tya
    jsr Fx_MoveFireball
@return:
    sep #$20
    .a8
    lda #$FF
    plb
    rep #$20
    .a16
    sta @returnA,s
    tsc
    clc
    adc #$0004
    tcs
    pla
    plp
    pld
    rts
