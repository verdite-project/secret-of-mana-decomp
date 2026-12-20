; fx/field_particles.s
; D3:F4F1-D3:F831
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D3"

.export Fx_InitFieldParticles, Fx_UpdateFieldParticles

; Allocates the field particle record ($112 bytes zeroed; spawnTimer = $FFFF, driftTimer = 1;
; called with JSL by Fx_InitFieldEffect, which keeps it in fxFieldEffect): reserves 40
; sprites it never uses, then one sprite for each of the 24 particles. Ends with RTL.
; Out: X = FxFieldParticles.
Fx_InitFieldParticles:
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
    lda $05,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    ldx #$0112
    lda #$0000
    jsl Fx_AllocFilledFar
    stx z:$03
    lda #$FFFF
    sta a:FxFieldParticles::spawnTimer,x
    lda #$0001
    sta a:FxFieldParticles::driftTimer,x
    stx z:$05
    lda #$0028
    sta z:$01
@reserveSprites:
    lda #$000F
    jsl Fx_AllocSpriteFar
    dec z:$01
    bne @reserveSprites
    lda #$0018
    sta z:$01
@nextParticle:
    lda #$000F
    jsl Fx_AllocSpriteFar
    lda #$0000
    sta a:FxSprite::flags,x
    txa
    ldx z:$05
    sta a:FxFieldParticle::sprite,x
    clc
    txa
    adc #$000A
    tax
    stx z:$05
    dec z:$01
    bne @nextParticle
    ldx z:$03
    plb
    sta $05,s
    tsc
    clc
    adc #$0004
    tcs
    pla
    plp
    pld
    rtl

; Adds the current drift change to one drift velocity: $100 plus the random byte to
; the y velocity (clearing its top byte on overflow), the signed random byte to the
; x velocity. In: X = FxFieldDrift, Y = FxFieldParticles::driftChange.
Fx_AccelerateFieldDrift:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    sep #$20
    .a8
    lda #$01
    sta z:$04
    lda a:FxFieldDrift::velY,y
    sta z:$03
    rep #$20
    .a16
    lda a:FxFieldDrift::velY,x
    clc
    adc z:$03
    sta a:FxFieldDrift::velY,x
    sep #$20
    .a8
    bcc @accelerateX
    stz a:FxFieldDrift::velY+2,x
@accelerateX:
    lda a:FxFieldDrift::velX,y
    sta z:$01
    stz z:$02
    bit #$80
    beq @addX
    dec z:$02
@addX:
    rep #$20
    .a16
    lda a:FxFieldDrift::velX,x
    clc
    adc z:$01
    sta a:FxFieldDrift::velX,x
    sep #$20
    .a8
    lda a:FxFieldDrift::velX+2,x
    adc z:$02
    sta a:FxFieldDrift::velX+2,x
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Damps a drift velocity: estimates its length as (max + min/2)/2 of |vx| and |vy|,
; multiplies it by A with the Mode 7 multiplier (M7A/M7B -> MPYL) and multiplies both
; components by the factor 128 - length*A/64 (kept to 7 bits; out of 128). A component
; that comes out 0 is cleared with its top byte; otherwise its top byte is kept.
; In: A low byte = damping factor (3-5), X = FxFieldDrift.
Fx_DampFieldDrift:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    lda $09,s
    and #$00FF
    sta z:$09
    lda a:FxFieldDrift::velX,x
    bpl @storeAbsX
    eor #$FFFF
    inc a
@storeAbsX:
    sta z:$01
    lda a:FxFieldDrift::velY,x
    bpl @storeAbsY
    eor #$FFFF
    inc a
@storeAbsY:
    sta z:$03
    cmp z:$01
    bcs @yIsMax
    sta z:$07
    lda z:$01
    sta z:$05
    bra @estimate
@yIsMax:
    sta z:$05
    lda z:$01
    sta z:$07
@estimate:
    lda z:$07
    lsr a
    clc
    adc z:$05
    lsr a
    sep #$20
    .a8
    sta f:M7A
    xba
    sta f:M7A
    lda z:$09
    sta f:M7B
    sta f:M7B
    rep #$20
    .a16
    lda f:MPYL
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    eor #$FFFF
    inc a
    and #$007F
    sta z:$09
    lda a:FxFieldDrift::velX,x
    asl a
    sep #$20
    .a8
    sta f:M7A
    xba
    sta f:M7A
    lda z:$09
    sta f:M7B
    sta f:M7B
    rep #$20
    .a16
    lda f:MPYL
    lda f:MPYM
    bne @storeVelX
    stz a:FxFieldDrift::velX+1,x
@storeVelX:
    sta a:FxFieldDrift::velX,x
    lda a:FxFieldDrift::velY,x
    asl a
    sep #$20
    .a8
    sta f:M7A
    xba
    sta f:M7A
    lda z:$09
    sta f:M7B
    sta f:M7B
    rep #$20
    .a16
    lda f:MPYL
    lda f:MPYM
    bne @storeVelY
    stz a:FxFieldDrift::velY+1,x
@storeVelY:
    sta a:FxFieldDrift::velY,x
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; Moves a field particle by its drift velocity and draws its sprite there.
; In: X = FxFieldParticle, Y = FxFieldDrift. No frame (D unchanged).
Fx_MoveFieldParticle:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:FxFieldDrift::velX,y
    clc
    adc a:FxFieldParticle::posX,x
    sta a:FxFieldParticle::posX,x
    rep #$20
    .a16
    lda a:FxFieldDrift::velX+1,y
    adc a:FxFieldParticle::posX+1,x
    sta a:FxFieldParticle::posX+1,x
    sep #$20
    .a8
    lda a:FxFieldDrift::velY,y
    clc
    adc a:FxFieldParticle::posY,x
    sta a:FxFieldParticle::posY,x
    rep #$20
    .a16
    lda a:FxFieldDrift::velY+1,y
    adc a:FxFieldParticle::posY+1,x
    sta a:FxFieldParticle::posY+1,x
    ldy a:FxFieldParticle::sprite,x
    sta a:FxSprite::posY,y
    lda a:FxFieldParticle::posX+1,x
    sta a:FxSprite::posX,y
    tyx
    jsl Fx_DrawSpriteFar
    plp
    pld
    rts

; Every 1-16 frames (random) picks a new random drift change and applies it to the
; three drift velocities, damping them by 5, 4 and 3. In: X = FxFieldParticles.
Fx_UpdateFieldDrift:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    sep #$20
    .a8
    dec a:FxFieldParticles::driftTimer,x
    bne @return
    stx z:$03
    lda #$10
    jsl Fx_RandomBelowFar
    ldx z:$03
    inc a
    sta a:FxFieldParticles::driftTimer,x
    lda #$00
    jsl Fx_RandomBelowFar
    ldx z:$03
    sta a:FxFieldParticles::driftChange+3,x
    lda #$00
    jsl Fx_RandomBelowFar
    ldx z:$03
    sta a:FxFieldParticles::driftChange,x
    txy
    rep #$20
    .a16
    clc
    tya
    adc #$0102
    tay
    clc
    txa
    adc #$00F0
    tax
    lda #$0003
    sta z:$01
@accelerateLoop:
    jsr Fx_AccelerateFieldDrift
    clc
    txa
    adc #$0006
    tax
    dec z:$01
    bne @accelerateLoop
    ldx z:$03
    clc
    txa
    adc #$00F0
    tax
    lda #$0003
    sta z:$01
@dampLoop:
    lda z:$01
    inc a
    inc a
    jsr Fx_DampFieldDrift
    clc
    txa
    adc #$0006
    tax
    dec z:$01
    bne @dampLoop
@return:
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Respawns a field particle at y = -16 and a random x, with a random one of four
; tiles ($144 + 2n) and a random drift set (0-2; tile 3 gets a random set too).
; In: X = FxFieldParticle. Stack frame without locals.
Fx_SpawnFieldParticle:
    phd
    php
    rep #$30
    .a16
    .i16
    phb
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    stx z:$01
    lda #$FF
    sta a:FxFieldParticle::posY+2,x
    rep #$20
    .a16
    lda #$F000
    sta a:FxFieldParticle::posY,x
    lda #$0000
    jsl Fx_RandomBelowFar
    ldx z:$01
    sta a:FxFieldParticle::posX+1,x
    lda #$0004
    jsl Fx_RandomBelowFar
    pha
    asl a
    clc
    adc #$0144
    ldx z:$01
    ldy a:FxFieldParticle::sprite,x
    sta a:FxSprite::tile,y
    pla
    cmp #$0003
    bcc @storeDriftSet
    lda #$0003
    jsl Fx_RandomBelowFar
    ldx z:$01
@storeDriftSet:
    sta a:FxFieldParticle::driftSet,x
    sep #$20
    .a8
    sta $03,s
    pla
    pla
    pla
    plp
    pld
    rts

; Updates the field particles each frame (called with JSL by Fx_UpdateFieldEffect):
; every spawnInterval frames the next particle is respawned and the active count
; grows by one up to 24; the drift is updated; each active particle moves. Ends
; with RTL. In: X = FxFieldParticles.
Fx_UpdateFieldParticles:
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
    stx z:$03
    dec a:FxFieldParticles::spawnTimer,x
    bne @updateDrift
    lda a:FxFieldParticles::spawnInterval,x
    sta a:FxFieldParticles::spawnTimer,x
    lda a:FxFieldParticles::activeCount,x
    cmp #$0018
    bcs @wrapNext
    inc a
    sta a:FxFieldParticles::activeCount,x
@wrapNext:
    lda a:FxFieldParticles::nextParticle,x
    cmp a:FxFieldParticles::activeCount,x
    bcc @spawn
    lda #$0000
    sta a:FxFieldParticles::nextParticle,x
@spawn:
    sep #$20
    .a8
    xba
    lda #$0A
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    clc
    adc z:$03
    tax
    jsr Fx_SpawnFieldParticle
    ldx z:$03
    inc a:FxFieldParticles::nextParticle,x
@updateDrift:
    jsr Fx_UpdateFieldDrift
    ldx z:$03
    txa
    clc
    adc #$00F0
    sta z:$07
    lda a:FxFieldParticles::activeCount,x
    beq @return
    sta z:$01
@nextParticle:
    stx z:$05
    lda a:FxFieldParticle::driftSet,x
    asl a
    clc
    adc a:FxFieldParticle::driftSet,x
    asl a
    clc
    adc z:$07
    tay
    jsr Fx_MoveFieldParticle
    lda z:$05
    clc
    adc #$000A
    tax
    dec z:$01
    bne @nextParticle
@return:
    plb
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rtl
