; fx/burst.s
; C1:2C0B-C1:2EEC
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Fx_StartTargetBurstsFar, Fx_AllocFilledFar, Fx_FreeFar, Fx_AllocSpriteFar, Fx_DrawSpriteFar
.export Fx_FreeSpriteFar, Fx_HideSpriteFar, Fx_LoadEffectFar, Fx_SetSpriteFromFrameFar
.export Fx_GetActorPositionFar, Fx_AllocSpriteListFar, Fx_FreeSpriteListFar, Fx_PlaySoundFar
.export Fx_ScaleByteByCosineFar, Fx_ScaleByteBySineFar, Fx_ScaleBySineFar, Fx_ScaleByCosineFar
.export Fx_RandomBelowFar, Fx_NewRegisterWriteFar, Fx_SubmitRegisterWriteFar
.export Fx_StartFireBouquetThunk, Fx_FreeFireBouquetThunk, Fx_StepFireBouquetThunk

; End handler of a target burst: frees it (Fx_FreeTargetBurst).
Fx_EndTargetBurstHandler:
    jsl Fx_FreeTargetBurstFar
    rts

; Step handler of a target burst (Fx_StepTargetBurst).
Fx_StepTargetBurstHandler:
    jsl Fx_StepTargetBurstFar
    rts

; Far wrapper of Fx_StartTargetBursts.
Fx_StartTargetBurstsFar:
    jsr Fx_StartTargetBursts
    rtl

; Starts the bursts of a spell effect: loads a palette layer into slot 3 (Fx_LoadEffectFar of
; Fx_BurstEffects for kind 1, Fx_BurstEffects+16 for kind 3, +48 when repeat is set, else +32),
; then one target burst (Fx_AllocTargetBurst) per target into slots 0.. with the burst step/end
; handlers. For other kinds with repeat 0 every burst is on the caster and repeat is set to 1; in
; every other case repeat is cleared to 0.
; In: Y = FxSpellEffect.
Fx_StartTargetBursts:
@targetsLeft = $01
@spellEffect = $02                      ; Y at entry
@effectSlot = $04                       ; FxEffectSlot of the current target
@paletteLayer = $07                     ; from Fx_LoadEffectFar
@burstTarget = $09                      ; $FF: each slot's own target; else the caster's actor slot, used for every burst
@newRepeat = $0A                        ; written to FxSpellEffect::repeat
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
    sty z:@spellEffect
    stz z:@newRepeat
    lda #$FF
    sta z:@burstTarget
    .i16
    ldx #.loword(Fx_BurstEffects)
    lda a:FxSpellEffect::kind,y
    cmp #$01
    beq @loadDefinition
    ldx #.loword(Fx_BurstEffects+16)
    cmp #$03
    beq @loadDefinition
    lda a:FxSpellEffect::repeat,y
    beq @perCaster
    ldx #.loword(Fx_BurstEffects+48)
    bra @loadDefinition
@perCaster:
    lda #$01
    sta z:@newRepeat
    lda a:FxSpellEffect::caster+1,y
    and #$1E
    lsr a
    sta z:@burstTarget
    ldx #.loword(Fx_BurstEffects+32)
@loadDefinition:
    jsl Fx_LoadEffectFar
    stx z:@paletteLayer
    ldy z:@spellEffect
    lda z:@newRepeat
    sta a:FxSpellEffect::repeat,y
    rep #$20
    .a16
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
@nextTarget:
    stx z:@effectSlot
    lda z:@burstTarget
    cmp #$FF
    bne @haveTarget
    lda a:FxEffectSlot::target,x
@haveTarget:
    ldx z:@paletteLayer
    jsr Fx_AllocTargetBurst
    rep #$20
    .a16
    txa
    ldx z:@effectSlot
    sta a:FxEffectSlot::arg,x
    lda #.loword(Fx_StepTargetBurstHandler)
    sta a:FxEffectSlot::stepHandler,x
    lda #.loword(Fx_EndTargetBurstHandler)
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

; Allocates a target burst: a zeroed $3A-byte record, the target's position at +$34
; (Fx_GetActorPositionFar), burstsLeft 20, both half frames 10 (so both start at once) and two
; lists of 10 sprites (+0 and +$1A) in palette colourSelect bits 4-6 of the layer.
; In: A = target, X = palette layer. Out: X = burst.
Fx_AllocTargetBurst:
@target = $01                           ; A at entry
@burst = $02
@enteredA = $03                         ; stack: A at entry, the copy the prologue pushed
@spritePalette = $04                    ; colourSelect bits 4-6 of the layer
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
    ldx #$003A
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:@burst
    clc
    rep #$20
    .a16
    txa
    adc #$0034
    tax
    sep #$20
    .a8
    lda z:@target
    jsl Fx_GetActorPositionFar
    ldx z:@burst
    lda #$14
    sta a:FxTargetBurst::burstsLeft,x
    lda #$0A
    sta a:FxTargetBurst::frame,x
    sta a:FxTargetBurst::frame2,x
    lda z:@spritePalette
    xba
    lda #$0A
    jsl Fx_AllocSpriteListFar
    rep #$20
    .a16
    lda z:@burst
    clc
    adc #$001A
    tax
    sep #$20
    .a8
    lda z:@spritePalette
    xba
    lda #$0A
    jsl Fx_AllocSpriteListFar
    ldx z:@burst
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Far wrapper of Fx_FreeTargetBurst.
Fx_FreeTargetBurstFar:
    jsr Fx_FreeTargetBurst
    rtl

; Frees target burst X: its two sprite lists and the record.
Fx_FreeTargetBurst:
@burst = $01                            ; X at entry (pushed X)
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    stx z:@burst
    lda #$000A
    jsl Fx_FreeSpriteListFar
    lda z:@burst
    clc
    adc #$001A
    tax
    lda #$000A
    jsl Fx_FreeSpriteListFar
    ldx z:@burst
    jsl Fx_FreeFar
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Draws one half of a burst (10 sprites from X) at its position with the frame's pieces
; (Fx_BurstFrames + frame * 20). In: X = FxBurstHalf.
Fx_DrawBurstFrame:
@frameIndex = $01
@sprite = $02                           ; current sprite slot of the list
@spritesLeft = $04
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
    lda a:FxBurstHalf::frame,x
    sta z:@frameIndex
    asl a
    asl a
    clc
    adc z:@frameIndex
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    clc
    adc #.loword(Fx_BurstFrames)
    sec
    sbc #.loword(Fx_EffectData)
    txy
    tax
    lda a:FxBurstHalf::posY,y
    pha
    lda a:FxBurstHalf::posX,y
    pha
    sep #$20
    .a8
    lda #$0A
    sta z:@spritesLeft
@loop:
    sty z:@sprite
    jsl Fx_SetSpriteFromFrameFar
    ldy z:@sprite
    iny
    iny
    dec z:@spritesLeft
    bne @loop
    ply
    ply
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Restarts a burst half at a random place within +-32 pixels of the target position and with a
; random start delay of 0-3 frames (frame = -n). In: X = FxBurstHalf, Y = FxPosition.
Fx_RandomizeBurst:
@burstHalf = $01
@position = $03
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:@burstHalf
    sty z:@position
    lda #$0040
    jsl Fx_RandomBelowFar
    sec
    sbc #$0020
    ldy z:@position
    clc
    adc a:FxPosition::posX,y
    ldx z:@burstHalf
    sta a:FxBurstHalf::posX,x
    lda #$0040
    jsl Fx_RandomBelowFar
    sec
    sbc #$0020
    ldy z:@position
    clc
    adc a:FxPosition::posY,y
    ldx z:@burstHalf
    sta a:FxBurstHalf::posY,x
    sep #$20
    .a8
    lda #$04
    jsl Fx_RandomBelowFar
    eor #$FF
    inc a
    ldx z:@burstHalf
    sta a:FxBurstHalf::frame,x
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Far wrapper of Fx_StepTargetBurst.
Fx_StepTargetBurstFar:
    jsr Fx_StepTargetBurst
    rtl

; Advances a burst one frame, one half per call in turn: a half whose frame passed 9 restarts
; (Fx_RandomizeBurst) and costs one of burstsLeft; the last ones park at frame $80. In: X = burst.
; Out: A = $FF while burstsLeft is not 0, else 0.
Fx_StepTargetBurst:
@burst = $01
@burstHalf = $03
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
    sep #$20
    .a8
    lda a:FxTargetBurst::burstsLeft,x
    beq @return
    stx z:@burst
    lda a:FxTargetBurst::phase,x
    eor #$FF
    sta a:FxTargetBurst::phase,x
    beq @storeHalf
    clc
    rep #$20
    .a16
    txa
    adc #$001A
    tax
    sep #$20
    .a8
@storeHalf:
    stx z:@burstHalf
@loop:
    lda a:FxBurstHalf::frame,x
    bmi @nextFrame
    cmp #$0A
    bcc @drawFrame
    ldy z:@burst
    lda a:FxTargetBurst::burstsLeft,y
    dec a
    sta a:FxTargetBurst::burstsLeft,y
    cmp #$02
    bcc @lastBurst
    clc
    rep #$20
    .a16
    tya
    adc #$0034
    tay
    sep #$20
    .a8
    jsr Fx_RandomizeBurst
    ldx z:@burstHalf
    bra @loop
@lastBurst:
    lda #$80
    sta a:FxBurstHalf::frame,x
    bra @nextFrame
@drawFrame:
    jsr Fx_DrawBurstFrame
    ldx z:@burstHalf
@nextFrame:
    inc a:FxBurstHalf::frame,x
    ldx z:@burst
    lda a:FxTargetBurst::burstsLeft,x
    beq @return
    lda #$FF
@return:
    sta @returnA,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Far wrapper: JSR Fx_AllocFilled, RTL (for the effect code in D3/DC).
Fx_AllocFilledFar:
    jsr Fx_AllocFilled
    rtl

; Far wrapper: JSR Fx_Free, RTL.
Fx_FreeFar:
    jsr Fx_Free
    rtl

; Far wrapper: JSR Fx_AllocSprite, RTL.
Fx_AllocSpriteFar:
    jsr Fx_AllocSprite
    rtl

; Far wrapper: JSR Fx_DrawSprite, RTL.
Fx_DrawSpriteFar:
    jsr Fx_DrawSprite
    rtl

; Far wrapper: JSR Fx_FreeSprite, RTL.
Fx_FreeSpriteFar:
    jsr Fx_FreeSprite
    rtl

; Far wrapper: JSR Fx_HideSprite, RTL.
Fx_HideSpriteFar:
    jsr Fx_HideSprite
    rtl

; Far wrapper: JSR Fx_LoadEffect, RTL.
Fx_LoadEffectFar:
    jsr Fx_LoadEffect
    rtl

; Far wrapper of Fx_SetSpriteFromFrame: pushes the two words the far caller left on the stack (read
; through D = S + 1 at $08 / $0A) as its stack arguments, calls it, drops them, restores P and D. RTL.
Fx_SetSpriteFromFrameFar:
@returnA = $01                          ; stack: the epilogue's PLA pulls it into A
@argPosX = $08                          ; stack argument: posX the far caller pushed last
@argPosY = $0A                          ; stack argument: posY the far caller pushed first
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
    lda z:@argPosY
    pha
    lda z:@argPosX
    pha
    jsr Fx_SetSpriteFromFrame
    pla
    pla
    sep #$20
    .a8
    sta @returnA,s
    pla
    plp
    pld
    rtl

; Far wrapper: JSR Fx_GetActorPosition, RTL.
Fx_GetActorPositionFar:
    jsr Fx_GetActorPosition
    rtl

; Far wrapper: JSR Fx_AllocSpriteList, RTL.
Fx_AllocSpriteListFar:
    jsr Fx_AllocSpriteList
    rtl

; Far wrapper: JSR Fx_FreeSpriteList, RTL.
Fx_FreeSpriteListFar:
    jsr Fx_FreeSpriteList
    rtl

; Far wrapper: JSR Fx_PlaySound, RTL.
Fx_PlaySoundFar:
    jsr Fx_PlaySound
    rtl

; Far wrapper: JSR Fx_ScaleByteByCosine, RTL.
Fx_ScaleByteByCosineFar:
    jsr Fx_ScaleByteByCosine
    rtl

; Far wrapper: JSR Fx_ScaleByteBySine, RTL.
Fx_ScaleByteBySineFar:
    jsr Fx_ScaleByteBySine
    rtl

; Far wrapper: JSR Fx_ScaleBySine, RTL.
Fx_ScaleBySineFar:
    jsr Fx_ScaleBySine
    rtl

; Far wrapper: JSR Fx_ScaleByCosine, RTL.
Fx_ScaleByCosineFar:
    jsr Fx_ScaleByCosine
    rtl

; Far wrapper: JSR Fx_RandomBelow, RTL.
Fx_RandomBelowFar:
    jsr Fx_RandomBelow
    rtl

; Far wrapper: JSR Fx_NewRegisterWrite, RTL.
Fx_NewRegisterWriteFar:
    jsr Fx_NewRegisterWrite
    rtl

; Far wrapper: JSR Fx_SubmitRegisterWrite, RTL.
Fx_SubmitRegisterWriteFar:
    jsr Fx_SubmitRegisterWrite
    rtl

; JSL Fx_StartFireBouquetFar, RTS: a bank-C1 entry for the effect code; Fx_SpellKindHandlers kind 4.
Fx_StartFireBouquetThunk:
    jsl Fx_StartFireBouquetFar
    rts

; JSL Fx_FreeFireBouquetFar, RTS: a bank-C1 entry for the effect code; end handler stored by Fx_StartFireBouquet.
Fx_FreeFireBouquetThunk:
    jsl Fx_FreeFireBouquetFar
    rts

; JSL Fx_StepFireBouquetFar, RTS: a bank-C1 entry for the effect code; step handler stored by Fx_StartFireBouquet.
Fx_StepFireBouquetThunk:
    jsl Fx_StepFireBouquetFar
    rts
