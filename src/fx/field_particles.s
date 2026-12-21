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
@spritesLeft = $01                      ; 40 reserved sprites, then the 24 particles
@particles = $03                        ; the new FxFieldParticles record
@enteredA = $05                         ; stack: A at entry, the copy the prologue pushed
@particle = $05
@returnA = $05                          ; stack: the epilogue's PLA pulls it into A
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
    stx z:@particles
    lda #$FFFF
    sta a:FxFieldParticles::spawnTimer,x
    lda #$0001
    sta a:FxFieldParticles::driftTimer,x
    stx z:@particle
    lda #$0028
    sta z:@spritesLeft
@reserveSprites:
    lda #$000F
    jsl Fx_AllocSpriteFar
    dec z:@spritesLeft
    bne @reserveSprites
    lda #$0018
    sta z:@spritesLeft
@nextParticle:
    lda #$000F
    jsl Fx_AllocSpriteFar
    lda #$0000
    sta a:FxSprite::flags,x
    txa
    ldx z:@particle
    sta a:FxFieldParticle::sprite,x
    clc
    txa
    adc #$000A
    tax
    stx z:@particle
    dec z:@spritesLeft
    bne @nextParticle
    ldx z:@particles
    plb
    sta @returnA,s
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
@deltaX = $01                           ; signed random byte; +1 is its sign extension
@deltaY = $03                           ; $100 + the random byte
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
    sta z:@deltaY+1
    lda a:FxFieldDrift::velY,y
    sta z:@deltaY
    rep #$20
    .a16
    lda a:FxFieldDrift::velY,x
    clc
    adc z:@deltaY
    sta a:FxFieldDrift::velY,x
    sep #$20
    .a8
    bcc @accelerateX
    stz a:FxFieldDrift::velY+2,x
@accelerateX:
    lda a:FxFieldDrift::velX,y
    sta z:@deltaX
    stz z:@deltaX+1
    bit #$80
    beq @addX
    dec z:@deltaX+1
@addX:
    rep #$20
    .a16
    lda a:FxFieldDrift::velX,x
    clc
    adc z:@deltaX
    sta a:FxFieldDrift::velX,x
    sep #$20
    .a8
    lda a:FxFieldDrift::velX+2,x
    adc z:@deltaX+1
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
@absX = $01
@absY = $03
@larger = $05                           ; max(absX, absY)
@smaller = $07                          ; min(absX, absY)
@dampingFactor = $09                    ; A low byte at entry
@enteredA = $09                         ; stack: A at entry, the copy the prologue pushed
@scale = $09                            ; 128 - length * factor / 64, 7 bits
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
    lda @enteredA,s
    and #$00FF
    sta z:@dampingFactor
    lda a:FxFieldDrift::velX,x
    bpl @storeAbsX
    eor #$FFFF
    inc a
@storeAbsX:
    sta z:@absX
    lda a:FxFieldDrift::velY,x
    bpl @storeAbsY
    eor #$FFFF
    inc a
@storeAbsY:
    sta z:@absY
    cmp z:@absX
    bcs @yIsMax
    sta z:@smaller
    lda z:@absX
    sta z:@larger
    bra @estimate
@yIsMax:
    sta z:@larger
    lda z:@absX
    sta z:@smaller
@estimate:
    lda z:@smaller
    lsr a
    clc
    adc z:@larger
    lsr a
    sep #$20
    .a8
    sta f:M7A
    xba
    sta f:M7A
    lda z:@dampingFactor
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
    sta z:@scale
    lda a:FxFieldDrift::velX,x
    asl a
    sep #$20
    .a8
    sta f:M7A
    xba
    sta f:M7A
    lda z:@scale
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
    lda z:@scale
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
; In: X = FxFieldParticle, Y = FxFieldDrift. No frame (D unchanged). X is not kept.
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
@driftsLeft = $01                       ; of the three drift velocities; + 2 = the damping factor
@particles = $03                        ; X at entry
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
    stx z:@particles
    lda #$10
    jsl Fx_RandomBelowFar
    ldx z:@particles
    inc a
    sta a:FxFieldParticles::driftTimer,x
    lda #$00
    jsl Fx_RandomBelowFar
    ldx z:@particles
    sta a:FxFieldParticles::driftChange+3,x
    lda #$00
    jsl Fx_RandomBelowFar
    ldx z:@particles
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
    sta z:@driftsLeft
@accelerateLoop:
    jsr Fx_AccelerateFieldDrift
    clc
    txa
    adc #$0006
    tax
    dec z:@driftsLeft
    bne @accelerateLoop
    ldx z:@particles
    clc
    txa
    adc #$00F0
    tax
    lda #$0003
    sta z:@driftsLeft
@dampLoop:
    lda z:@driftsLeft
    inc a
    inc a
    jsr Fx_DampFieldDrift
    clc
    txa
    adc #$0006
    tax
    dec z:@driftsLeft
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
; In: X = FxFieldParticle. Out: A low byte = the drift set. The frame's only local is the particle.
Fx_SpawnFieldParticle:
@particle = $01                         ; X at entry
@returnA = $03                          ; stack: the epilogue's PLA pulls it into A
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
    stx z:@particle
    lda #$FF
    sta a:FxFieldParticle::posY+2,x
    rep #$20
    .a16
    lda #$F000
    sta a:FxFieldParticle::posY,x
    lda #$0000
    jsl Fx_RandomBelowFar
    ldx z:@particle
    sta a:FxFieldParticle::posX+1,x
    lda #$0004
    jsl Fx_RandomBelowFar
    pha
    asl a
    clc
    adc #$0144
    ldx z:@particle
    ldy a:FxFieldParticle::sprite,x
    sta a:FxSprite::tile,y
    pla
    cmp #$0003
    bcc @storeDriftSet
    lda #$0003
    jsl Fx_RandomBelowFar
    ldx z:@particle
@storeDriftSet:
    sta a:FxFieldParticle::driftSet,x
    sep #$20
    .a8
    sta @returnA,s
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
@particlesLeft = $01
@particles = $03                        ; X at entry
@particle = $05
@drifts = $07                           ; the three FxFieldDrift records (particles + $F0)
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
    stx z:@particles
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
    adc z:@particles
    tax
    jsr Fx_SpawnFieldParticle
    ldx z:@particles
    inc a:FxFieldParticles::nextParticle,x
@updateDrift:
    jsr Fx_UpdateFieldDrift
    ldx z:@particles
    txa
    clc
    adc #$00F0
    sta z:@drifts
    lda a:FxFieldParticles::activeCount,x
    beq @return
    sta z:@particlesLeft
@nextParticle:
    stx z:@particle
    lda a:FxFieldParticle::driftSet,x
    asl a
    clc
    adc a:FxFieldParticle::driftSet,x
    asl a
    clc
    adc z:@drifts
    tay
    jsr Fx_MoveFieldParticle
    lda z:@particle
    clc
    adc #$000A
    tax
    dec z:@particlesLeft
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
