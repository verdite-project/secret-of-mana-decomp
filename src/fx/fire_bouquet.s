; fx/fire_bouquet.s
; D3:F228-D3:F4F1
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D3"

.export Fx_StartFireBouquetFar, Fx_FreeFireBouquetFar, Fx_StepFireBouquetFar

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
