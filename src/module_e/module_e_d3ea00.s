; module_e/module_e_d3ea00.s
; D3:EA00-D3:FFE0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D3"

.export Fx_StartDarkForceFar, Fx_FreeDarkForceFar, Fx_StepDarkForceFar, Fx_FreeFireballFar
.export Fx_StartFireballFar, Fx_StepFireballFar, Fx_StartFireBouquetFar, Fx_FreeFireBouquetFar
.export Fx_StepFireBouquetFar, Fx_InitFieldParticles, Fx_UpdateFieldParticles, Fx_StartLucentBeamFar
.export Fx_FreeLucentBeamFar, Fx_StepLucentBeamFar, Fx_StartStreaksFar, Fx_FreeStreaksFar
.export Fx_StepStreaksFar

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
    sty z:$02
    .i16
    ldx #.loword(Fx_DarkForceEffect)
    jsl Fx_LoadEffectFar
    stx z:$06
    txa
    ldx z:$02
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
    sta z:$01
@nextTarget:
    stx z:$04
    lda a:FxEffectSlot::target,x
    ldx z:$06
    jsr Fx_AllocDarkForce
    lda z:$01
    sta a:FxDarkForce::order,x
    rep #$20
    .a16
    txa
    ldx z:$04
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
    dec z:$01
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
    sty z:$01
    stx z:$08
    lda a:FxDarkForce::targetX,x
    sta z:$03
    lda a:FxDarkForce::targetY,x
    sta z:$05
    lda #$0000
    sta a:FxDarkForceParticle::age,y
    sep #$20
    .a8
    jsl Fx_RandomBelowFar
    and #$F0
    sta z:$07
    .i16
    ldx #$0060
    lda z:$07
    jsl Fx_ScaleBySineFar
    rep #$20
    .a16
    txa
    clc
    adc z:$05
    ldy z:$01
    sta a:FxDarkForceParticle::posY+1,y
    ldx #$0060
    lda z:$07
    jsl Fx_ScaleByCosineFar
    txa
    clc
    adc z:$03
    ldy z:$01
    sta a:FxDarkForceParticle::posX+1,y
    ldx z:$08
    lda a:FxDarkForce::targetY,x
    stz z:$0A
    sec
    sbc a:FxDarkForceParticle::posY+1,y
    bmi @testOverflowY
    bvc @divideY
    bra @negativeY
@testOverflowY:
    bvs @divideY
@negativeY:
    dec z:$0A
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
    lsr z:$0A
    bcc @storeVelY
    eor #$FFFF
    inc a
@storeVelY:
    sta a:FxDarkForceParticle::velY,y
    sep #$20
    .a8
    lda z:$0A
    sta a:FxDarkForceParticle::velY+2,y
    rep #$20
    .a16
    lda a:FxDarkForce::targetX,x
    stz z:$0A
    sec
    sbc a:FxDarkForceParticle::posX+1,y
    bmi @testOverflowX
    bvc @divideX
    bra @negativeX
@testOverflowX:
    bvs @divideX
@negativeX:
    dec z:$0A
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
    lsr z:$0A
    bcc @storeVelX
    eor #$FFFF
    inc a
@storeVelX:
    sta a:FxDarkForceParticle::velX,y
    sep #$20
    .a8
    lda z:$0A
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
    lda $07,s
    sep #$20
    .a8
    sta z:$01
    lda a:FxPaletteLayer::colourSelect,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:$06
    ldx #$0058
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:$02
    rep #$20
    .a16
    lda #$0032
    sta a:FxDarkForce::lifetime,x
    clc
    txa
    adc #$0050
    tax
    lda z:$01
    jsl Fx_GetActorPositionFar
    ldx z:$02
    lda #$0005
    sta z:$07
@nextParticle:
    stx z:$04
    lda #$000F
    jsl Fx_AllocSpriteFar
    txa
    ldy z:$04
    sta a:FxDarkForceParticle::sprite,y
    ldx z:$02
    jsr Fx_RespawnDarkForceParticle
    lda #$0080
    jsl Fx_RandomBelowFar
    eor #$FFFF
    inc a
    ldx z:$04
    sta a:FxDarkForceParticle::age,x
    clc
    txa
    adc #$0010
    tax
    dec z:$07
    bne @nextParticle
    ldx z:$02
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
    stx z:$03
    txy
    lda #$0005
    sta z:$01
@nextParticle:
    sty z:$05
    ldx a:FxDarkForceParticle::sprite,y
    jsl Fx_FreeSpriteFar
    ldy z:$05
    clc
    tya
    adc #$0010
    tay
    dec z:$01
    bne @nextParticle
    ldx z:$03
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
    stx z:$03
    sty z:$05
    inc a
    sta z:$01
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
    dec z:$01
    bne @addVelY
    pha
    lda a:FxDarkForceParticle::age,y
    inc a
    sta z:$01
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
    dec z:$01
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
    ldy z:$05
    lda a:FxDarkForceParticle::age,y
    inc a
    sta a:FxDarkForceParticle::age,y
    cmp #$0014
    bcc @running
    ldx z:$03
    jsr Fx_RespawnDarkForceParticle
@running:
    lda #$FFFF
@return:
    sta $05,s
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
    stx z:$04
    txy
    lda #$05
    sta z:$01
    stz z:$02
@nextParticle:
    sty z:$06
    ldx z:$04
    jsr Fx_StepDarkForceParticle
    cmp #$00
    beq @counted
    inc z:$02
@counted:
    ldy z:$06
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    dec z:$01
    bne @nextParticle
    ldx z:$04
    lda a:FxDarkForce::lifetime,x
    ora z:$02
    beq @return
    lda #$FF
@return:
    plb
    rep #$20
    .a16
    sta $06,s
    tsc
    clc
    adc #$0005
    tcs
    pla
    plp
    pld
    rts

; Allocates a fireball for one target ($240 bytes filled with $F0): start position (also history
; entry 0), heading, target position and ten trail sprites (priority 3, palette = colourSelect
; bits 4-6), whose frame bases and start delays come from Fx_FireballTrailFrameBases /
; Fx_FireballTrailHistory (in reverse order).
; In: A low = heading, A high = target slot, X low = start x, X high = start y,
; Y = loaded effect. Out: X = FxFireball.
Fx_AllocFireball:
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
    lda $08,s
    sep #$20
    .a8
    sta z:$01
    xba
    sta z:$08
    stx z:$02
    lda a:FxPaletteLayer::colourSelect,y
    sta z:$09
    ldx #$0240
    lda #$F0
    jsl Fx_AllocFilledFar
    stx z:$04
    lda z:$01
    sta a:FxFireball::heading,x
    stz a:FxFireball::historyIndex,x
    stz a:FxFireball::turn,x
    stz a:FxFireball::posX,x
    stz a:FxFireball::posY,x
    lda z:$02
    rep #$20
    .a16
    and #$00FF
    sta a:FxFireball::history+2,x
    sta a:FxFireball::posX+1,x
    lda z:$03
    and #$00FF
    sta a:FxFireball::history,x
    sta a:FxFireball::posY+1,x
    clc
    txa
    adc #$0230
    tax
    lda z:$08
    jsl Fx_GetActorPositionFar
    lda #$000A
    sta z:$06
    sep #$20
    .a8
    lda z:$09
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:$09
    ldy z:$04
@nextTrailSprite:
    phy
    lda #$03
    jsl Fx_AllocSpriteFar
    lda z:$09
    sta a:FxSprite::palette,x
    lda #$F0
    sta a:FxSprite::posY,x
    rep #$20
    .a16
    txa
    ply
    sta a:FxFireballTrail::sprite,y
    ldx z:$06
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
    dec z:$06
    bne @nextTrailSprite
    ldx z:$04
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
    stx z:$03
    lda #$000A
    sta z:$01
    txa
    clc
    adc #$0000
@nextTrailSprite:
    sta z:$05
    tay
    ldx a:FxFireballTrail::sprite,y
    jsl Fx_FreeSpriteFar
    lda z:$05
    clc
    adc #$0008
    dec z:$01
    bne @nextTrailSprite
    ldx z:$03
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
; always three; their phase counters start at 2, 3 and 6 to stagger them.
; In: Y = FxSpellEffect.
Fx_StartFireball:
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
    sty z:$02
    .i16
    ldx #.loword(Fx_FireballEffect)
    jsl Fx_LoadEffectFar
    stx z:$07
    inc a:FxPaletteLayer::paletteTimer,x
    txa
    ldx z:$02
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
    sta z:$06
    lda a:FxSpellEffect::targetCount,x
    sta z:$01
    clc
    rep #$20
    .a16
    txa
    adc #$0000
    tax
    sep #$20
    .a8
@nextTarget:
    stx z:$04
    lda a:FxEffectSlot::target,x
    xba
    ldx z:$02
    lda a:FxSpellEffect::heading,x
    clc
    adc z:$06
    tay
    lda a:FxSpellEffect::posY,x
    xba
    lda a:FxSpellEffect::posX,x
    rep #$20
    .a16
    tax
    tya
    ldy z:$07
    jsr Fx_AllocFireball
    txa
    ldx z:$04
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
    lda z:$06
    clc
    adc #$40
    sta z:$06
    dec z:$01
    bne @nextTarget
    ldx z:$02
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
    ldx z:$02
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
    ldx z:$02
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
    sta z:$01
    asl a
    clc
    adc z:$01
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
    adc $01,s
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
    lda $0B,s
    sep #$20
    .a8
    stx z:$03
    xba
    lda a:FxFireball::heading,x
    rep #$20
    .a16
    pha
    jsl Fx_ScaleByteBySineFar
    sta z:$07
    pla
    jsl Fx_ScaleByteByCosineFar
    sta z:$09
    ldx z:$03
    clc
    adc a:FxFireball::posX,x
    sta a:FxFireball::posX,x
    sep #$20
    .a8
    lda z:$0A
    and #$80
    beq @addHighX
    lda #$FF
@addHighX:
    adc a:FxFireball::posX+2,x
    sta a:FxFireball::posX+2,x
    rep #$20
    .a16
    lda z:$07
    clc
    adc a:FxFireball::posY,x
    sta a:FxFireball::posY,x
    sep #$20
    .a8
    lda z:$08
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
    sta z:$0B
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
    sta z:$01
    ldx z:$03
    clc
    txa
    adc #$0000
    tax
@nextTrailSprite:
    stx z:$05
    lda a:FxFireballTrail::historyIndex,x
    and #$00FF
    bit #$0080
    bne @advanceAge
    ldx z:$03
    jsr Fx_GetFireballHistoryEntry
    ldx z:$05
    lda a:FxPosition::posX,y
    sta a:FxFireballTrail::posX,x
    lda a:FxPosition::posY,y
    sta a:FxFireballTrail::posY,x
    lda z:$01
    cmp #$0004
    bcc @octantFrame
    lda #$0008
    bra @drawTrail
@octantFrame:
    lda z:$0B
@drawTrail:
    jsr Fx_DrawFireballTrailSprite
@advanceAge:
    ldx z:$05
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
    dec z:$01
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
    stx z:$01
    lda a:FxFireball::posX+1,x
    xba
    lda #$52
    jsl Fx_PlaySoundFar
    rep #$20
    .a16
    ldx z:$01
    lda a:FxFireball::targetY,x
    sec
    sbc a:FxFireball::posY+1,x
    stz z:$03
    bit #$8000
    beq @halveDy
    dec z:$03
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
    asl z:$03
    bcc @storeDySine
    eor #$FFFF
    inc a
@storeDySine:
    sta z:$05
    pla
    jsl Fx_ScaleByteByCosineFar
    asl z:$03
    bcc @storeDyCosine
    eor #$FFFF
    inc a
@storeDyCosine:
    sta z:$07
    ldx z:$01
    lda a:FxFireball::targetX,x
    sec
    sbc a:FxFireball::posX+1,x
    stz z:$03
    bit #$8000
    beq @halveDx
    dec z:$03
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
    asl z:$03
    bcc @storeDxSine
    eor #$FFFF
    inc a
@storeDxSine:
    sta z:$09
    pla
    jsl Fx_ScaleByteByCosineFar
    asl z:$03
    bcc @combine
    eor #$FFFF
    inc a
@combine:
    sta z:$0B
    clc
    adc z:$05
    tax
    lda z:$07
    sec
    sbc z:$09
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
    stx z:$01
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
    sta z:$05
    stz z:$03
    tya
    bit #$8000
    beq @divide
    dec z:$03
    eor #$FFFF
    inc a
@divide:
    ldx z:$01
    sta f:WRDIVL
    sep #$20
    .a8
    lda z:$06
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
    asl z:$03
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
    asl z:$03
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
    lda z:$05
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
    sta $05,s
    tsc
    clc
    adc #$0004
    tcs
    pla
    plp
    pld
    rts

; Far wrapper of Fx_StartFireBouquet (Fx_SpellKindHandlers kind 4, spell $10).
Fx_StartFireBouquetFar:
    jsr Fx_StartFireBouquet
    rtl

; Starts Fire Bouquet (kind 4, spell $10): loads Fx_FireBouquetEffect into slot 3 with the
; palette layer, frame limit $EB, and puts one Fire Bouquet record on slot 0's target with
; Fx_StepFireBouquetThunk / Fx_FreeFireBouquetThunk. In: Y = FxSpellEffect.
Fx_StartFireBouquet:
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
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    sty z:$01
    .i16
    ldx #.loword(Fx_FireBouquetEffect)
    jsl Fx_LoadEffectFar
    stx z:$03
    txa
    ldx z:$01
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::arg,x
    lda #$00EB
    sta a:FxSpellEffect::frameLimit,x
    lda #.loword(Fx_StepPaletteLayer)
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::stepHandler,x
    lda #.loword(Fx_EndPaletteLayer)
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::endHandler,x
    lda a:FxSpellEffect::slots+FxEffectSlot::target,x
    ldx z:$03
    jsr Fx_AllocFireBouquet
    txa
    ldx z:$01
    sta a:FxSpellEffect::slots+FxEffectSlot::arg,x
    lda #.loword(Fx_StepFireBouquetThunk)
    sta a:FxSpellEffect::slots+FxEffectSlot::stepHandler,x
    lda #.loword(Fx_FreeFireBouquetThunk)
    sta a:FxSpellEffect::slots+FxEffectSlot::endHandler,x
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Allocates the Fire Bouquet record ($EE bytes zeroed): target position, eight groups of two
; flowers of four sprites each (palette = colourSelect bits 4-6), angle step 16, first
; launch next frame. In: A low byte = target slot, X = loaded effect. Out: X = FxFireBouquet.
Fx_AllocFireBouquet:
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
    lda $07,s
    sep #$20
    .a8
    sta z:$08
    lda a:FxPaletteLayer::colourSelect,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:$07
    ldx #$00EE
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:$05
    clc
    rep #$20
    .a16
    txa
    adc #$00E0
    tax
    sep #$20
    .a8
    lda z:$08
    jsl Fx_GetActorPositionFar
    ldx z:$05
    rep #$20
    .a16
    lda #$0008
    sta z:$03
@nextGroup:
    phx
    lda #$0002
    sta z:$01
@nextList:
    phx
    lda z:$07
    xba
    lda #$0004
    jsl Fx_AllocSpriteListFar
    plx
    clc
    txa
    adc #$000C
    tax
    dec z:$01
    bne @nextList
    plx
    clc
    txa
    adc #$001C
    tax
    dec z:$03
    bne @nextGroup
    ldx z:$05
    lda #$0001
    sta a:FxFireBouquet::launchTimer,x
    lda #$0010
    sta a:FxFireBouquet::angleStep,x
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

; Far wrapper of Fx_FreeFireBouquet (reached through Fx_FreeFireBouquetThunk).
Fx_FreeFireBouquetFar:
    jsr Fx_FreeFireBouquet
    rtl

; End handler of Fire Bouquet: frees the 16 sprite lists and the record.
; In: X = FxFireBouquet.
Fx_FreeFireBouquet:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    stx z:$05
    lda #$0008
    sta z:$03
@nextGroup:
    phx
    lda #$0002
    sta z:$01
@nextList:
    phx
    lda #$0004
    jsl Fx_FreeSpriteListFar
    plx
    clc
    txa
    adc #$000C
    tax
    dec z:$01
    bne @nextList
    plx
    clc
    txa
    adc #$001C
    tax
    dec z:$03
    bne @nextGroup
    ldx z:$05
    jsl Fx_FreeFar
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Draws one flower: frame A (0-4, 8-byte entries of Fx_BouquetFlowerFrames) on its four
; sprites around the flower's centre; frame 5 and later draw nothing.
; In: A low byte = frame, X = FxBouquetFlower. Stack frame without locals.
Fx_DrawBouquetFlower:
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
    and #$00FF
    cmp #$0005
    bcs @return
    phx
    txy
    asl a
    asl a
    asl a
    clc
    adc #.loword(Fx_BouquetFlowerFrames)
    sec
    sbc #.loword(Fx_EffectData)
    tax
    lda a:FxBouquetFlower::posY,y
    pha
    lda a:FxBouquetFlower::posX,y
    pha
    sep #$20
    .a8
    lda #$04
    sta z:$01
@nextSprite:
    sty z:$02
    jsl Fx_SetSpriteFromFrameFar
    ldy z:$02
    iny
    iny
    dec z:$01
    bne @nextSprite
    ply
    ply
    plx
    rep #$20
    .a16
@return:
    sep #$20
    .a8
    pla
    pla
    pla
    plp
    pld
    rts

; Called when launchTimer runs out; sets it to 5 and launches group groupIndex (its two
; flowers $30 pixels from the centre on opposite sides at angle, frame 0, first draw next
; frame), then angle += angleStep. Every eight calls round advances: while it is 2 nothing
; is launched; when it would reach 3, sound $49 plays, angleStep is negated and round is 0
; again. In: X = FxFireBouquet.
Fx_LaunchBouquetFlowers:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0010
    tcd
    tcs
    stx z:$07
    lda #$0005
    sta a:FxFireBouquet::launchTimer,x
    lda a:FxFireBouquet::groupIndex,x
    sta z:$03
    inc a
    cmp #$0008
    bcc @storeGroup
    lda a:FxFireBouquet::round,x
    inc a
    cmp #$0003
    bcc @storeRound
    sep #$20
    .a8
    lda a:FxFireBouquet::centreX,x
    xba
    lda #$49
    rep #$20
    .a16
    jsl Fx_PlaySoundFar
    ldx z:$07
    lda a:FxFireBouquet::angleStep,x
    eor #$FFFF
    inc a
    sta a:FxFireBouquet::angleStep,x
    lda #$0000
@storeRound:
    sta a:FxFireBouquet::round,x
    lda #$0000
@storeGroup:
    sta a:FxFireBouquet::groupIndex,x
    lda a:FxFireBouquet::round,x
    cmp #$0002
    bcc @launch
    jmp @return
@launch:
    lda a:FxFireBouquet::angle,x
    sta z:$09
    clc
    adc a:FxFireBouquet::angleStep,x
    sta a:FxFireBouquet::angle,x
    lda a:FxFireBouquet::centreY,x
    sta z:$0D
    lda a:FxFireBouquet::centreX,x
    sta z:$0B
    lda #$001C
    sep #$20
    .a8
    xba
    lda z:$03
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    clc
    adc z:$07
    sta z:$03
    tax
    clc
    adc #$000C
    sta z:$05
    lda #$0001
    sta a:FxBouquetGroup::frameTimer,x
    stz a:FxBouquetGroup::frame,x
    .i16
    ldx #$0030
    lda z:$09
    jsl Fx_ScaleBySineFar
    txa
    sta z:$0F
    eor #$FFFF
    inc a
    clc
    adc z:$0D
    ldx z:$05
    sta a:FxBouquetFlower::posY,x
    lda z:$0F
    clc
    adc z:$0D
    ldx z:$03
    sta a:FxBouquetFlower::posY,x
    ldx #$0030
    lda z:$09
    jsl Fx_ScaleByCosineFar
    txa
    sta z:$0F
    eor #$FFFF
    inc a
    clc
    adc z:$0B
    ldx z:$05
    sta a:FxBouquetFlower::posX,x
    lda z:$0F
    clc
    adc z:$0B
    ldx z:$03
    sta a:FxBouquetFlower::posX,x
@return:
    tsc
    clc
    adc #$0010
    tcs
    plp
    pld
    rts

; Draws both flowers of a group at its current frame, advances the frame and waits
; 6 frames. In: X = FxBouquetGroup.
Fx_AnimateBouquetFlowers:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    stx z:$01
    lda a:FxBouquetGroup::frame,x
    jsr Fx_DrawBouquetFlower
    ldx z:$01
    ldy a:FxBouquetGroup::frame,x
    clc
    rep #$20
    .a16
    txa
    adc #$000C
    tax
    sep #$20
    .a8
    tya
    jsr Fx_DrawBouquetFlower
    ldx z:$01
    inc a:FxBouquetGroup::frame,x
    lda #$06
    sta a:FxBouquetGroup::frameTimer,x
    pla
    pla
    plp
    pld
    rts

; Far wrapper of Fx_StepFireBouquet (reached through Fx_StepFireBouquetThunk).
Fx_StepFireBouquetFar:
    jsr Fx_StepFireBouquet
    rtl

; Step handler of Fire Bouquet: launches groups (Fx_LaunchBouquetFlowers) and
; animates the eight groups. Always returns $FF. In: X = FxFireBouquet.
Fx_StepFireBouquet:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:$03
    dec a:FxFireBouquet::launchTimer,x
    bne @animate
    jsr Fx_LaunchBouquetFlowers
@animate:
    lda #$0008
    sta z:$01
    ldx z:$03
@nextGroup:
    dec a:FxBouquetGroup::frameTimer,x
    bne @advanceGroup
    phx
    jsr Fx_AnimateBouquetFlowers
    plx
@advanceGroup:
    clc
    txa
    adc #$001C
    tax
    dec z:$01
    bne @nextGroup
    lda #$00FF
    sep #$20
    .a8
    sta $04,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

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

; Far wrapper of Fx_StartLucentBeam (Fx_SpellKindHandlers kind 6, spell $28).
Fx_StartLucentBeamFar:
    jsr Fx_StartLucentBeam
    rtl

; Starts Lucent Beam (kind 6, spell $28): loads Fx_LucentBeamEffect into slot 3 with the
; palette layer, frameLimit = 0 (65536 frames), and gives each of the first targetCount slots a
; beam that starts at the effect position, target n (1-3) at heading + n * $40, with
; Fx_StepLucentBeamThunk / Fx_FreeLucentBeamThunk. In: Y = FxSpellEffect.
Fx_StartLucentBeam:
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
    sty z:$02
    .i16
    ldx #.loword(Fx_LucentBeamEffect)
    jsl Fx_LoadEffectFar
    stx z:$07
    txa
    ldx z:$02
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
    sta z:$01
    lda a:FxSpellEffect::heading,x
    sta z:$06
    lda a:FxSpellEffect::posX,x
    sta z:$09
    lda a:FxSpellEffect::posY,x
    sta z:$0A
@nextTarget:
    stx z:$04
    lda z:$06
    clc
    adc #$40
    sta z:$06
    xba
    lda a:FxEffectSlot::target,x
    ldx z:$07
    ldy z:$09
    jsr Fx_AllocLucentBeam
    rep #$20
    .a16
    txa
    ldx z:$04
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
    dec z:$01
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
    lda $08,s
    sep #$20
    .a8
    sta z:$01
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$05
    sty z:$06
    lda a:FxPaletteLayer::colourSelect,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:$04
    ldx #$0156
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:$02
    clc
    rep #$20
    .a16
    txa
    adc #$0140
    tax
    sep #$20
    .a8
    lda z:$01
    jsl Fx_GetActorPositionFar
    ldx z:$02
    lda z:$06
    sta a:FxLucentBeam::posX,x
    lda z:$07
    sta a:FxLucentBeam::posY,x
    lda #$01
    sta a:FxLucentBeam::phaseTimer,x
    lda #$04
    jsl Fx_RandomBelowFar
    inc a
    inc a
    ldx z:$02
    sta a:FxLucentBeam::segmentLength,x
    lda z:$05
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
    sta z:$08
@nextSegment:
    phx
    lda #$000F
    jsl Fx_AllocSpriteFar
    lda z:$04
    sta a:FxSprite::palette,x
    txa
    plx
    sta a:FxBeamSegment::sprite,x
    clc
    txa
    adc #$0010
    tax
    dec z:$08
    bne @nextSegment
    ldx z:$02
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
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:$03
    txy
    lda #$0014
    sta z:$01
@nextSegment:
    ldx a:FxBeamSegment::sprite,y
    phy
    jsl Fx_FreeSpriteFar
    ply
    clc
    tya
    adc #$0010
    tay
    dec z:$01
    bne @nextSegment
    ldx z:$03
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
; In: X = first FxBeamSegment. Out: A = number of frames drawn.
Fx_AnimateLucentBeam:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    stz z:$05
    lda #$0014
    sta z:$01
@nextSegment:
    dec a:FxBeamSegment::frameTimer,x
    bne @advance
    inc z:$05
    txy
    ldx a:FxBeamSegment::frame,y
    lda a:FxBeamSegment::posY,y
    pha
    lda a:FxBeamSegment::posX,y
    pha
    sty z:$03
    jsl Fx_SetSpriteFromFrameFar
    txa
    ldx z:$03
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
    dec z:$01
    bne @nextSegment
    lda z:$05
    sta $05,s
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
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    lda a:FxLucentBeam::direction,x
    and #$0003
    sta z:$01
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
    asl z:$01
    asl z:$01
    ora z:$01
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
; 16-31 pixels behind. In: X = FxLucentBeam. Out: A = velY.
Fx_SetLucentBeamVelocity:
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
    stz z:$03
    stz z:$05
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
    sta z:$01
    lda a:FxLucentBeam::direction,x
    and #$0003
    beq @right
    dec a
    beq @down
    dec a
    beq @left
    lda #$FFF0
    sta z:$05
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
    sta z:$05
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
    sta z:$03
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
    sta z:$03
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
    lda z:$03
    sta a:FxLucentBeam::velX,x
    lda z:$05
    sta a:FxLucentBeam::velY,x
    sta $05,s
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
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    stx z:$01
    lda a:FxLucentBeam::direction,x
    and #$0003
    sta z:$03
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
    adc z:$01
    sta z:$05
    dec a:FxLucentBeam::segmentLength,x
    bne @straight
    jsr Fx_TurnLucentBeam
    lda a:FxLucentBeam::direction,x
    ldy z:$05
    sta a:FxBeamSegment::direction,y
    sta z:$03
    jsr Fx_SetLucentBeamVelocity
    bra @setFrame
@straight:
    lda z:$03
    asl a
    asl a
    ora z:$03
    sta z:$03
    ldy z:$05
    sta a:FxBeamSegment::direction,y
@setFrame:
    lda z:$03
    asl a
    clc
    adc z:$03
    asl a
    asl a
    clc
    adc #.loword(Fx_BeamSegmentFrames)
    sec
    sbc #.loword(Fx_EffectData)
    ldy z:$05
    sta a:FxBeamSegment::frame,y
    lda #$0006
    sta a:FxBeamSegment::framesLeft,y
    ldx z:$01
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
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    stx z:$01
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
    sty z:$07
    lda a:FxLucentBeam::direction,x
    and #$0003
    asl a
    asl a
    asl a
    clc
    adc z:$07
    sta z:$07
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
    adc z:$01
    tay
    lda a:FxLucentBeam::direction,x
    sta a:FxBeamSegment::direction,y
    lda z:$07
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
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    tyx
    stz z:$01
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
    inc z:$01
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
    ldy z:$01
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
    lda #$31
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
    lda #$31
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

; Far wrapper of Fx_StartStreaks (from Fx_StartEvilGate, and the unreferenced
; Fx_StartStreaksThunk).
Fx_StartStreaksFar:
    jsr Fx_StartStreaks
    rtl

; Starts the streaks effect, which Fx_StartEvilGate runs instead of its own one time
; in 64: loads Fx_StreakEffect into slot 3 with the palette layer, frameLimit = 0 (65536
; frames), resets fxStreakOffset to 1 and gives each of the first targetCount slots a streaks
; record with Fx_StepStreaksThunk / Fx_FreeStreaksThunk. In: Y = FxSpellEffect.
Fx_StartStreaks:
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
    lda #$0001
    sta a:.loword(fxStreakOffset)
    sty z:$02
    .i16
    ldx #.loword(Fx_StreakEffect)
    jsl Fx_LoadEffectFar
    stx z:$07
    txa
    ldx z:$02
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
    sta z:$01
@nextTarget:
    stx z:$04
    lda a:FxEffectSlot::target,x
    ldx z:$07
    jsr Fx_AllocStreaks
    rep #$20
    .a16
    txa
    ldx z:$04
    sta a:FxEffectSlot::arg,x
    lda #.loword(Fx_StepStreaksThunk)
    sta a:FxEffectSlot::stepHandler,x
    lda #.loword(Fx_FreeStreaksThunk)
    sta a:FxEffectSlot::endHandler,x
    clc
    txa
    adc #$0008
    tax
    sep #$20
    .a8
    dec z:$01
    bne @nextTarget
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

; Allocates a streaks record ($14A bytes zeroed): target position, 20 streak sprites (palette =
; colourSelect bits 4-6; every streak frame $FFFF = not in use), 20 streaks to spawn, the
; first next frame. In: A low byte = target slot, X = loaded effect. Out: X = FxStreaks.
Fx_AllocStreaks:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0005
    tcd
    tcs
    lda $06,s
    sep #$20
    .a8
    sta z:$03
    lda a:FxPaletteLayer::colourSelect,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:$06
    ldx #$014A
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:$04
    clc
    rep #$20
    .a16
    txa
    adc #$0140
    tax
    sep #$20
    .a8
    lda z:$03
    jsl Fx_GetActorPositionFar
    ldx z:$04
    stz z:$07
    rep #$20
    .a16
    lda #$0014
    sta z:$01
@nextStreak:
    phx
    lda #$000F
    jsl Fx_AllocSpriteFar
    lda z:$06
    sta a:FxSprite::palette,x
    txa
    plx
    sta a:FxStreak::sprite,x
    lda #$FFFF
    sta a:FxStreak::frame,x
    clc
    txa
    adc #$0010
    tax
    dec z:$01
    bne @nextStreak
    ldx z:$04
    lda #$0001
    sta a:FxStreaks::spawnTimer,x
    lda #$0014
    sta a:FxStreaks::spawnsLeft,x
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

; Far wrapper of Fx_FreeStreaks (reached through Fx_FreeStreaksThunk).
Fx_FreeStreaksFar:
    jsr Fx_FreeStreaks
    rtl

; End handler of the streaks: frees the 20 sprites and the record. In: X = FxStreaks.
Fx_FreeStreaks:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:$03
    txy
    lda #$0014
    sta z:$01
@nextStreak:
    ldx a:FxStreak::sprite,y
    phy
    jsl Fx_FreeSpriteFar
    pla
    clc
    adc #$0010
    tay
    dec z:$01
    bne @nextStreak
    ldx z:$03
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

; Moves the streaks left by their velocity and animates them (frames 0-3 of Fx_StreakFrames,
; 4 frames each); a streak whose x passes -8 is retired (frame $FFFF, not drawn again).
; In: X = first FxStreak. Out: A low byte = number of streaks drawn.
Fx_MoveStreaks:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stz z:$03
    lda #$0014
    sta z:$01
@nextStreak:
    lda a:FxStreak::frame,x
    inc a
    beq @skip
    dec a:FxStreak::frameTimer,x
    bne @draw
    cmp #$0004
    bcc @storeFrame
    lda #$0000
@storeFrame:
    sta a:FxStreak::frame,x
    lda #$0004
    sta a:FxStreak::frameTimer,x
@draw:
    lda a:FxStreak::frame,x
    asl a
    and #$00FF
    clc
    adc #.loword(Fx_StreakFrames)
    sec
    sbc #.loword(Fx_EffectData)
    txy
    phx
    tax
    lda a:FxStreak::posY,y
    pha
    sep #$20
    .a8
    lda a:FxStreak::velXFraction,y
    clc
    adc a:FxStreak::posXFraction,y
    sta a:FxStreak::posXFraction,y
    rep #$20
    .a16
    lda a:FxStreak::posX,y
    adc a:FxStreak::velX,y
    pha
    sta a:FxStreak::posX,y
    clc
    adc #$0008
    bpl @visible
    lda #$FFFF
    sta a:FxStreak::frame,y
    bra @restore
@visible:
    inc z:$03
    jsl Fx_SetSpriteFromFrameFar
@restore:
    ply
    ply
    plx
@skip:
    clc
    txa
    adc #$0010
    tax
    dec z:$01
    bne @nextStreak
    lda z:$03
    sep #$20
    .a8
    sta $04,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Spawns the next streak (nextStreak + 1, ring of 20; nothing while that streak is still in
; use) at x = $110 (right of the screen), y = target y - 32 .. +31 at random, velocity -2 plus a
; random fraction (moving left 1-2 pixels); the next spawn follows in 4-35 frames. The last
; streak starts fxStreakOffset further right with no fraction, spawning stops, and
; fxStreakOffset is multiplied by 16 for the next target. In: X = FxStreaks.
Fx_SpawnStreak:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:$01
    lda a:FxStreaks::nextStreak,x
    inc a
    cmp #$0014
    bcc @storeNext
    lda #$0000
@storeNext:
    sta a:FxStreaks::nextStreak,x
    sep #$20
    .a8
    xba
    lda #$10
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    clc
    adc z:$01
    tay
    lda a:FxStreak::frame,y
    inc a
    bne @return
    sta a:FxStreak::frame,y
    lda #$0110
    sta a:FxStreak::posX,y
    lda #$0001
    sta a:FxStreak::frameTimer,y
    sty z:$03
    sep #$20
    .a8
    lda #$00
    jsl Fx_RandomBelowFar
    ldy z:$03
    sta a:FxStreak::velXFraction,y
    lda #$01
    jsl Fx_RandomBelowFar
    rep #$20
    .a16
    ldy z:$03
    clc
    adc #$0001
    eor #$FFFF
    sta a:FxStreak::velX,y
    lda #$0040
    jsl Fx_RandomBelowFar
    sec
    sbc #$0020
    ldx z:$01
    ldy z:$03
    clc
    adc a:FxStreaks::targetY,x
    sta a:FxStreak::posY,y
    lda #$0020
    jsl Fx_RandomBelowFar
    clc
    adc #$0004
    ldx z:$01
    sta a:FxStreaks::spawnTimer,x
    dec a:FxStreaks::spawnsLeft,x
    bne @return
    stz a:FxStreaks::spawnTimer,x
    ldy z:$03
    lda a:.loword(fxStreakOffset)
    clc
    adc #$0110
    sta a:FxStreak::posX,y
    lda a:.loword(fxStreakOffset)
    asl a
    asl a
    asl a
    asl a
    sta a:.loword(fxStreakOffset)
    lda #$0000
    sta a:FxStreak::velXFraction,y
@return:
    ldx z:$01
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Far wrapper of Fx_StepStreaks (reached through Fx_StepStreaksThunk).
Fx_StepStreaksFar:
    jsr Fx_StepStreaks
    rtl

; Step handler of the streaks: spawns when the timer runs out and moves them.
; In: X = FxStreaks. Out: A = $FFFF while streaks are drawn or left to spawn, else 0.
; No frame.
Fx_StepStreaks:
    phd
    php
    rep #$20
    .a16
    dec a:FxStreaks::spawnTimer,x
    bne @move
    lda #$0001
    sta a:FxStreaks::spawnTimer,x
    jsr Fx_SpawnStreak
@move:
    phx
    jsr Fx_MoveStreaks
    plx
    clc
    adc a:FxStreaks::spawnsLeft,x
    beq @return
    lda #$FFFF
@return:
    plp
    pld
    rts
