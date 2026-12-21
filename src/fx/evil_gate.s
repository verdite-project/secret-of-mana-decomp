; fx/evil_gate.s
; DC:F927-DC:FA8B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DC_3"

.export Fx_StartEvilGateFar, Fx_FreeEvilGateFar, Fx_StepEvilGateFar

; Far wrapper of Fx_StartEvilGate (Fx_SpellKindHandlers kind 2, spell $24).
Fx_StartEvilGateFar:
    jsr Fx_StartEvilGate
    rtl

; Starts Evil Gate (kind 2, spell $24). One time in 64 (Fx_RandomBelow(64) = 0) it runs
; Fx_StartStreaks instead. Otherwise loads Fx_EvilGateEffect into slot 3 with the palette
; layer, frame limit $10E, and gives each of the first targetCount slots an Evil Gate record
; with Fx_StepEvilGateThunk / Fx_FreeEvilGateThunk. In: Y = FxSpellEffect.
Fx_StartEvilGate:
@targetsLeft = $01
@spellEffect = $02                      ; Y at entry
@effectSlot = $04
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
    lda #$0040
    jsl Fx_RandomBelowFar
    ldy z:@spellEffect
    tax
    bne @evilGate
    jsl Fx_StartStreaksFar
    bra @done
@evilGate:
    .i16
    ldx #.loword(Fx_EvilGateEffect)
    jsl Fx_LoadEffectFar
    stx z:@paletteLayer
    txa
    ldx z:@spellEffect
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::arg,x
    lda #$010E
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
    jsr Fx_AllocEvilGate
    rep #$20
    .a16
    txa
    ldx z:@effectSlot
    sta a:FxEffectSlot::arg,x
    lda #.loword(Fx_StepEvilGateThunk)
    sta a:FxEffectSlot::stepHandler,x
    lda #.loword(Fx_FreeEvilGateThunk)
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
    adc #$0008
    tcs
    plp
    pld
    rts

; Allocates an Evil Gate record ($26 bytes zeroed): target position, a list of 16 sprites
; (palette = colourSelect bits 4-6), phase = target slot & 1.
; In: A low byte = target slot, X = loaded effect. Out: X = FxEvilGate.
Fx_AllocEvilGate:
@target = $01                           ; A low byte at entry
@evilGate = $02
@enteredA = $03                         ; stack: A at entry, the copy the prologue pushed
@spritePalette = $04                    ; colourSelect bits 4-6
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0002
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
    ldx #$0026
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:@evilGate
    clc
    rep #$20
    .a16
    txa
    adc #$0020
    tax
    sep #$20
    .a8
    lda z:@target
    jsl Fx_GetActorPositionFar
    ldx z:@evilGate
    lda z:@target
    and #$01
    sta a:FxEvilGate::phase,x
    lda z:@spritePalette
    xba
    lda #$10
    jsl Fx_AllocSpriteListFar
    ldx z:@evilGate
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Far wrapper of Fx_FreeEvilGate (reached through Fx_FreeEvilGateThunk).
Fx_FreeEvilGateFar:
    jsr Fx_FreeEvilGate
    rtl

; End handler of Evil Gate: frees the sprite list and the record. In: X = FxEvilGate.
Fx_FreeEvilGate:
@evilGate = $01                         ; X at entry
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    stx z:@evilGate
    lda #$0010
    jsl Fx_FreeSpriteListFar
    ldx z:@evilGate
    jsl Fx_FreeFar
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Draws the 16 sprites of an Evil Gate at its position with picture frame phase (32-byte
; frame sets of Fx_EvilGateFrames). In: X = FxEvilGate. Stack frame without locals.
Fx_DrawEvilGateFrame:
@spritesLeft = $01
@sprite = $02                           ; the gate's current sprite word
    phd
    php
    rep #$20
    .a16
    phb
    phx
    tsc
    tcd
    sep #$20
    .a8
    lda a:FxEvilGate::phase,x
    asl a
    asl a
    asl a
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    clc
    adc #.loword(Fx_EvilGateFrames)
    sec
    sbc #.loword(Fx_EffectData)
    txy
    tax
    lda a:FxEvilGate::posY,y
    pha
    lda a:FxEvilGate::posX,y
    pha
    sep #$20
    .a8
    lda #$10
    sta z:@spritesLeft
@nextSprite:
    sty z:@sprite
    jsl Fx_SetSpriteFromFrameFar
    ldy z:@sprite
    iny
    iny
    dec z:@spritesLeft
    bne @nextSprite
    ply
    ply
    pla
    pla
    pla
    plp
    pld
    rts

; Far wrapper of Fx_StepEvilGate (reached through Fx_StepEvilGateThunk).
Fx_StepEvilGateFar:
    jsr Fx_StepEvilGate
    rtl

; Step handler of Evil Gate: draws the picture and toggles the frame. Always
; returns $FF (the frame limit ends the effect). In: X = FxEvilGate. No frame.
Fx_StepEvilGate:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phx
    jsr Fx_DrawEvilGateFrame
    plx
    lda a:FxEvilGate::phase,x
    inc a
    cmp #$02
    bcc @storePhase
    lda #$00
@storePhase:
    sta a:FxEvilGate::phase,x
    lda #$FF
    plp
    pld
    rts
