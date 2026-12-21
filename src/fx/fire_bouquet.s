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
@spellEffect = $01                      ; Y at entry
@paletteLayer = $03                     ; from Fx_LoadEffectFar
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
    sty z:@spellEffect
    .i16
    ldx #.loword(Fx_FireBouquetEffect)
    jsl Fx_LoadEffectFar
    stx z:@paletteLayer
    txa
    ldx z:@spellEffect
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::arg,x
    lda #$00EB
    sta a:FxSpellEffect::frameLimit,x
    lda #.loword(Fx_StepPaletteLayer)
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::stepHandler,x
    lda #.loword(Fx_EndPaletteLayer)
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::endHandler,x
    lda a:FxSpellEffect::slots+FxEffectSlot::target,x
    ldx z:@paletteLayer
    jsr Fx_AllocFireBouquet
    txa
    ldx z:@spellEffect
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
; flowers of four sprites each (palette 0: the colourSelect bits 4-6 it loads into the high
; byte of A are wiped by the 16-bit LDA #4 of the sprite count), angle step 16, first
; launch next frame. In: A low byte = target slot, X = loaded effect. Out: X = FxFireBouquet.
Fx_AllocFireBouquet:
@listsLeft = $01                        ; the group's two flowers
@groupsLeft = $03
@bouquet = $05
@enteredA = $07                         ; stack: A at entry, the copy the prologue pushed
@spritePalette = $07                    ; colourSelect bits 4-6; loaded before each sprite list but lost before the call
@target = $08                           ; A low byte at entry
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
    ldx #$00EE
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:@bouquet
    clc
    rep #$20
    .a16
    txa
    adc #$00E0
    tax
    sep #$20
    .a8
    lda z:@target
    jsl Fx_GetActorPositionFar
    ldx z:@bouquet
    rep #$20
    .a16
    lda #$0008
    sta z:@groupsLeft
@nextGroup:
    phx
    lda #$0002
    sta z:@listsLeft
@nextList:
    phx
    lda z:@spritePalette
    xba
    lda #$0004
    jsl Fx_AllocSpriteListFar
    plx
    clc
    txa
    adc #$000C
    tax
    dec z:@listsLeft
    bne @nextList
    plx
    clc
    txa
    adc #$001C
    tax
    dec z:@groupsLeft
    bne @nextGroup
    ldx z:@bouquet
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
@listsLeft = $01                        ; the group's two flowers
@groupsLeft = $03
@bouquet = $05                          ; X at entry
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    stx z:@bouquet
    lda #$0008
    sta z:@groupsLeft
@nextGroup:
    phx
    lda #$0002
    sta z:@listsLeft
@nextList:
    phx
    lda #$0004
    jsl Fx_FreeSpriteListFar
    plx
    clc
    txa
    adc #$000C
    tax
    dec z:@listsLeft
    bne @nextList
    plx
    clc
    txa
    adc #$001C
    tax
    dec z:@groupsLeft
    bne @nextGroup
    ldx z:@bouquet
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
@spritesLeft = $01
@sprite = $02                           ; the flower's current sprite word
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
; flowers $30 pixels from the centre on opposite sides at angle, frame 0, first draw in the
; same step), then angle += angleStep. Every eight calls round advances: while it is 2 nothing
; is launched; when it would reach 3, sound $49 plays, angleStep is negated and round is 0
; again. In: X = FxFireBouquet.
Fx_LaunchBouquetFlowers:
@firstFlower = $03                      ; the group record: its first FxBouquetFlower
@groupIndex = $03                       ; FxFireBouquet::groupIndex before the advance
@secondFlower = $05                     ; group + $0C
@bouquet = $07                          ; X at entry
@angle = $09
@centreX = $0B
@centreY = $0D
@axisOffset = $0F                       ; $30 * sine, then $30 * cosine of the angle
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0010
    tcd
    tcs
    stx z:@bouquet
    lda #$0005
    sta a:FxFireBouquet::launchTimer,x
    lda a:FxFireBouquet::groupIndex,x
    sta z:@groupIndex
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
    ldx z:@bouquet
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
    sta z:@angle
    clc
    adc a:FxFireBouquet::angleStep,x
    sta a:FxFireBouquet::angle,x
    lda a:FxFireBouquet::centreY,x
    sta z:@centreY
    lda a:FxFireBouquet::centreX,x
    sta z:@centreX
    lda #$001C
    sep #$20
    .a8
    xba
    lda z:@groupIndex
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    clc
    adc z:@bouquet
    sta z:@firstFlower
    tax
    clc
    adc #$000C
    sta z:@secondFlower
    lda #$0001
    sta a:FxBouquetGroup::frameTimer,x
    stz a:FxBouquetGroup::frame,x
    .i16
    ldx #$0030
    lda z:@angle
    jsl Fx_ScaleBySineFar
    txa
    sta z:@axisOffset
    eor #$FFFF
    inc a
    clc
    adc z:@centreY
    ldx z:@secondFlower
    sta a:FxBouquetFlower::posY,x
    lda z:@axisOffset
    clc
    adc z:@centreY
    ldx z:@firstFlower
    sta a:FxBouquetFlower::posY,x
    ldx #$0030
    lda z:@angle
    jsl Fx_ScaleByCosineFar
    txa
    sta z:@axisOffset
    eor #$FFFF
    inc a
    clc
    adc z:@centreX
    ldx z:@secondFlower
    sta a:FxBouquetFlower::posX,x
    lda z:@axisOffset
    clc
    adc z:@centreX
    ldx z:@firstFlower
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
@group = $01                            ; X at entry
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    stx z:@group
    lda a:FxBouquetGroup::frame,x
    jsr Fx_DrawBouquetFlower
    ldx z:@group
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
    ldx z:@group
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
@groupsLeft = $01
@bouquet = $03                          ; X at entry
@returnA = $04                          ; stack: the epilogue's PLA pulls it into A
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:@bouquet
    dec a:FxFireBouquet::launchTimer,x
    bne @animate
    jsr Fx_LaunchBouquetFlowers
@animate:
    lda #$0008
    sta z:@groupsLeft
    ldx z:@bouquet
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
    dec z:@groupsLeft
    bne @nextGroup
    lda #$00FF
    sep #$20
    .a8
    sta @returnA,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts
