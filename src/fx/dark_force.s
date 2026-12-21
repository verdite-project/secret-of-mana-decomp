; fx/dark_force.s
; D3:EA00-D3:ED5F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D3"

.export Fx_StartDarkForceFar, Fx_FreeDarkForceFar, Fx_StepDarkForceFar

; Far wrapper of Fx_StartDarkForce (Fx_SpellKindHandlers kind 3, spell $25).
Fx_StartDarkForceFar:
    jsr Fx_StartDarkForce
    rtl

; Starts Dark Force (kind 3, spell $25). First round: loads Fx_DarkForceEffect into slot 3 with
; the palette layer handlers, sets repeat, frameLimit = 0 (65536 frames), and gives each of the
; first targetCount slots a Dark Force record (Fx_AllocDarkForce; order = targetCount down to 1)
; with Fx_StepDarkForceThunk / Fx_FreeDarkForceThunk. Second round (repeat set): starts the
; target bursts (Fx_StartTargetBurstsFar) and clears repeat. In: Y = FxSpellEffect.
Fx_StartDarkForce:
@targetsLeft = $01                      ; also the record's order
@spellEffect = $02                      ; Y at entry
@effectSlot = $04
@paletteLayer = $06                     ; from Fx_LoadEffectFar
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0007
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
    lda a:FxSpellEffect::repeat,y
    beq @firstRound
    phy
    jsl Fx_StartTargetBurstsFar
    plx
    stz a:FxSpellEffect::repeat,x
    bra @done
@firstRound:
    sty z:@spellEffect
    .i16
    ldx #.loword(Fx_DarkForceEffect)
    jsl Fx_LoadEffectFar
    stx z:@paletteLayer
    txa
    ldx z:@spellEffect
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::arg,x
    lda #$0001
    sta a:FxSpellEffect::repeat,x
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
@nextTarget:
    stx z:@effectSlot
    lda a:FxEffectSlot::target,x
    ldx z:@paletteLayer
    jsr Fx_AllocDarkForce
    lda z:@targetsLeft
    sta a:FxDarkForce::order,x
    rep #$20
    .a16
    txa
    ldx z:@effectSlot
    sta a:FxEffectSlot::arg,x
    lda #.loword(Fx_StepDarkForceThunk)
    sta a:FxEffectSlot::stepHandler,x
    lda #.loword(Fx_FreeDarkForceThunk)
    sta a:FxEffectSlot::endHandler,x
    clc
    txa
    adc #$0008
    tax
    sep #$20
    .a8
    dec z:@targetsLeft
    bne @nextTarget
@done:
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

; Respawns one Dark Force particle at a random angle (multiple of 16) $60 pixels from
; the target, with a velocity that brings it to the target in 20 frames when it is
; added 1, 2, ... 20 times (1+2+...+20 = 210 = $D2). When the record's lifetime has
; run out the particle is marked finished (age $8000) instead.
; In: X = FxDarkForce, Y = FxDarkForceParticle.
Fx_RespawnDarkForceParticle:
@particle = $01                         ; Y at entry
@targetX = $03
@targetY = $05
@angle = $07                            ; random multiple of 16
@darkForce = $08                        ; X at entry
@deltaSign = $0A                        ; $FFFF when target - position is negative; its low byte is the velocity's top byte
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    lda a:FxDarkForce::lifetime,x
    bne @respawn
    lda #$8000
    sta a:FxDarkForceParticle::age,y
    jmp @done
@respawn:
    dec a
    sta a:FxDarkForce::lifetime,x
    sty z:@particle
    stx z:@darkForce
    lda a:FxDarkForce::targetX,x
    sta z:@targetX
    lda a:FxDarkForce::targetY,x
    sta z:@targetY
    lda #$0000
    sta a:FxDarkForceParticle::age,y
    sep #$20
    .a8
    jsl Fx_RandomBelowFar
    and #$F0
    sta z:@angle
    .i16
    ldx #$0060
    lda z:@angle
    jsl Fx_ScaleBySineFar
    rep #$20
    .a16
    txa
    clc
    adc z:@targetY
    ldy z:@particle
    sta a:FxDarkForceParticle::posY+1,y
    ldx #$0060
    lda z:@angle
    jsl Fx_ScaleByCosineFar
    txa
    clc
    adc z:@targetX
    ldy z:@particle
    sta a:FxDarkForceParticle::posX+1,y
    ldx z:@darkForce
    lda a:FxDarkForce::targetY,x
    stz z:@deltaSign
    sec
    sbc a:FxDarkForceParticle::posY+1,y
    bmi @testOverflowY
    bvc @divideY
    bra @negativeY
@testOverflowY:
    bvs @divideY
@negativeY:
    dec z:@deltaSign
    eor #$FFFF
    inc a
@divideY:
    xba
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$D2
    sta f:WRDIVB
    rep #$20
    .a16
    pha
    pla
    pha
    pla
    lda f:RDDIVL
    lsr z:@deltaSign
    bcc @storeVelY
    eor #$FFFF
    inc a
@storeVelY:
    sta a:FxDarkForceParticle::velY,y
    sep #$20
    .a8
    lda z:@deltaSign
    sta a:FxDarkForceParticle::velY+2,y
    rep #$20
    .a16
    lda a:FxDarkForce::targetX,x
    stz z:@deltaSign
    sec
    sbc a:FxDarkForceParticle::posX+1,y
    bmi @testOverflowX
    bvc @divideX
    bra @negativeX
@testOverflowX:
    bvs @divideX
@negativeX:
    dec z:@deltaSign
    eor #$FFFF
    inc a
@divideX:
    xba
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$D2
    sta f:WRDIVB
    rep #$20
    .a16
    pha
    pla
    pha
    pla
    lda f:RDDIVL
    lsr z:@deltaSign
    bcc @storeVelX
    eor #$FFFF
    inc a
@storeVelX:
    sta a:FxDarkForceParticle::velX,y
    sep #$20
    .a8
    lda z:@deltaSign
    sta a:FxDarkForceParticle::velX+2,y
    rep #$20
    .a16
@done:
    tsc
    clc
    adc #$000B
    tcs
    plp
    pld
    rts

; Allocates a Dark Force record for one target ($58 bytes zeroed): target position, lifetime 50,
; and five particles with a sprite each (priority $0F), spawned with random delays of 0-127 frames.
; In: A low byte = target slot, X = loaded effect. Out: X = record. The sprite palette it
; works out from the effect's colourSelect (bits 4-6) is never used.
Fx_AllocDarkForce:
@target = $01                           ; A low byte at entry
@darkForce = $02
@particle = $04
@spritePalette = $06                    ; colourSelect bits 4-6; never read
@enteredA = $07                         ; stack: A at entry, the copy the prologue pushed
@particlesLeft = $07
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    sta z:@target
    lda a:FxPaletteLayer::colourSelect,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:@spritePalette
    ldx #$0058
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:@darkForce
    rep #$20
    .a16
    lda #$0032
    sta a:FxDarkForce::lifetime,x
    clc
    txa
    adc #$0050
    tax
    lda z:@target
    jsl Fx_GetActorPositionFar
    ldx z:@darkForce
    lda #$0005
    sta z:@particlesLeft
@nextParticle:
    stx z:@particle
    lda #$000F
    jsl Fx_AllocSpriteFar
    txa
    ldy z:@particle
    sta a:FxDarkForceParticle::sprite,y
    ldx z:@darkForce
    jsr Fx_RespawnDarkForceParticle
    lda #$0080
    jsl Fx_RandomBelowFar
    eor #$FFFF
    inc a
    ldx z:@particle
    sta a:FxDarkForceParticle::age,x
    clc
    txa
    adc #$0010
    tax
    dec z:@particlesLeft
    bne @nextParticle
    ldx z:@darkForce
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

; Far wrapper of Fx_FreeDarkForce (reached through Fx_FreeDarkForceThunk).
Fx_FreeDarkForceFar:
    jsr Fx_FreeDarkForce
    rtl

; End handler of Dark Force: frees the five sprites and the record. In: X = FxDarkForce.
Fx_FreeDarkForce:
@particlesLeft = $01
@darkForce = $03                        ; X at entry
@particle = $05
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
    stx z:@darkForce
    txy
    lda #$0005
    sta z:@particlesLeft
@nextParticle:
    sty z:@particle
    ldx a:FxDarkForceParticle::sprite,y
    jsl Fx_FreeSpriteFar
    ldy z:@particle
    clc
    tya
    adc #$0010
    tay
    dec z:@particlesLeft
    bne @nextParticle
    ldx z:@darkForce
    jsl Fx_FreeFar
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Moves one Dark Force particle: while its age is negative it counts up hidden;
; otherwise adds its velocity (age+1) times, shows frame (age^2/37, even) of
; Fx_DarkForceFrames (Fx_SetSpriteFromFrameFar) and respawns it once age reaches 20.
; In: X = FxDarkForce, Y = particle. Out: A = 0 when the particle is waiting or
; finished, $FFFF when it moved.
Fx_StepDarkForceParticle:
@addsLeft = $01                         ; age + 1 velocity additions
@darkForce = $03                        ; X at entry
@particle = $05                         ; Y at entry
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
    lda a:FxDarkForceParticle::age,y
    bpl @move
    inc a
    sta a:FxDarkForceParticle::age,y
    ldx a:FxDarkForceParticle::sprite,y
    jsl Fx_HideSpriteFar
    lda #$0000
    jmp @return
@move:
    stx z:@darkForce
    sty z:@particle
    inc a
    sta z:@addsLeft
@addVelY:
    sep #$20
    .a8
    lda a:FxDarkForceParticle::posY,y
    clc
    adc a:FxDarkForceParticle::velY,y
    sta a:FxDarkForceParticle::posY,y
    rep #$20
    .a16
    lda a:FxDarkForceParticle::posY+1,y
    adc a:FxDarkForceParticle::velY+1,y
    sta a:FxDarkForceParticle::posY+1,y
    dec z:@addsLeft
    bne @addVelY
    pha
    lda a:FxDarkForceParticle::age,y
    inc a
    sta z:@addsLeft
@addVelX:
    sep #$20
    .a8
    lda a:FxDarkForceParticle::posX,y
    clc
    adc a:FxDarkForceParticle::velX,y
    sta a:FxDarkForceParticle::posX,y
    rep #$20
    .a16
    lda a:FxDarkForceParticle::posX+1,y
    adc a:FxDarkForceParticle::velX+1,y
    sta a:FxDarkForceParticle::posX+1,y
    dec z:@addsLeft
    bne @addVelX
    pha
    lda a:FxDarkForceParticle::age,y
    sep #$20
    .a8
    xba
    lda a:FxDarkForceParticle::age,y
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$25
    sta f:WRDIVB
    rep #$20
    .a16
    pha
    pla
    pha
    pla
    lda f:RDDIVL
    and #$FFFE
    clc
    adc #.loword(Fx_DarkForceFrames)
    sec
    sbc #.loword(Fx_EffectData)
    tax
    jsl Fx_SetSpriteFromFrameFar
    pla
    pla
    ldy z:@particle
    lda a:FxDarkForceParticle::age,y
    inc a
    sta a:FxDarkForceParticle::age,y
    cmp #$0014
    bcc @running
    ldx z:@darkForce
    jsr Fx_RespawnDarkForceParticle
@running:
    lda #$FFFF
@return:
    sta @returnA,s
    tsc
    clc
    adc #$0004
    tcs
    pla
    plp
    pld
    rts

; Far wrapper of Fx_StepDarkForce (reached through Fx_StepDarkForceThunk).
Fx_StepDarkForceFar:
    jsr Fx_StepDarkForce
    rtl

; Step handler of Dark Force: moves the five particles.
; In: X = FxDarkForce. Out: A low byte = $FF while a particle moved or lifetime (low byte) is
; non-zero, else 0.
Fx_StepDarkForce:
@particlesLeft = $01
@movedCount = $02                       ; particles that moved this frame
@darkForce = $04                        ; X at entry
@particle = $06
@returnA = $06                          ; stack: the epilogue's PLA pulls it into A
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    stx z:@darkForce
    txy
    lda #$05
    sta z:@particlesLeft
    stz z:@movedCount
@nextParticle:
    sty z:@particle
    ldx z:@darkForce
    jsr Fx_StepDarkForceParticle
    cmp #$00
    beq @counted
    inc z:@movedCount
@counted:
    ldy z:@particle
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    dec z:@particlesLeft
    bne @nextParticle
    ldx z:@darkForce
    lda a:FxDarkForce::lifetime,x
    ora z:@movedCount
    beq @return
    lda #$FF
@return:
    plb
    rep #$20
    .a16
    sta @returnA,s
    tsc
    clc
    adc #$0005
    tcs
    pla
    plp
    pld
    rts
