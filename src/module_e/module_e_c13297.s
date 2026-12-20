; module_e/module_e_c13297.s
; C1:3297-C1:4297
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Fx_EndPaletteLayer, Fx_StepPaletteLayer, Fx_PlaySound, Fx_LoadEffect, Fx_SetSpriteFromFrame
.export Fx_GetActorPosition, Fx_AllocSpriteList, Fx_FreeSpriteList, Fx_RunSpellEffect, Fx_InitHeap
.export Fx_Alloc, Fx_AllocFilled, Fx_Free, Fx_InitSprites, Fx_AllocSprite, Fx_HideSprite
.export Fx_FreeSprite, Fx_DrawSprite, Fx_QueueOamUpload, Fx_AllocPalette, Fx_FreePalette

; Picks the layer's palettes (Fx_PickSetupObjPalettes when slot 0's target has typeId $57-$7F,
; else Fx_PickActorPalettes), reads each of the 8 from CGRAM (Fx_ReadPaletteFromCgram), waits a
; frame and saves them (Fx_SavePalette). In: A = colour select, X = FxPaletteLayer,
; Y = FxSpellEffect. Out: X = layer.
Fx_CapturePalettes:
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
    stx z:$02
    sty z:$04
    sta z:$01
    lda a:FxSpellEffect::slots+FxEffectSlot::target,y
    rep #$20
    .a16
    and #$00FF
    xba
    asl a
    tax
    sep #$20
    .a8
    lda f:actors+Actor::typeId,x
    cmp #$57
    bcc @notSetupObject
    cmp #$80
    bcs @notSetupObject
    lda z:$01
    ldx z:$02
    jsr Fx_PickSetupObjPalettes
    bra @readPalettes
@notSetupObject:
    lda z:$01
    ldx z:$02
    jsr Fx_PickActorPalettes
@readPalettes:
    ldy z:$02
    lda #$08
    sta z:$06
@loop1:
    ldx a:$0000,y
    beq @nextRead
    phy
    jsr Fx_ReadPaletteFromCgram
    ply
@nextRead:
    iny
    iny
    dec z:$06
    bne @loop1
    jsr Fx_WaitFrame
    ldy z:$02
    lda #$08
    sta z:$06
@loop2:
    ldx a:$0000,y
    beq @nextSave
    phy
    jsr Fx_SavePalette
    ply
@nextSave:
    iny
    iny
    dec z:$06
    bne @loop2
    ldx z:$02
    rep #$20
    .a16
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

; Unreferenced: JSL RingMenu_DimPaletteEntry with 8-bit A, saving D and P.
Unused_Fx_DimRingMenuPalette:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    jsl RingMenu_DimPaletteEntry
    plp
    pld
    rts

; Unreferenced: JSL RingMenu_RestorePaletteEntry with 8-bit A, saving D and P.
Unused_Fx_RestoreRingMenuPalette:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    jsl RingMenu_RestorePaletteEntry
    plp
    pld
    rts

; Starts the palette layer of an effect definition: allocates the $28-byte record; colourSelect =
; caster slot * 5 + 1 (+ $40 with FxSpellEffect flags bit 2); with colourMath (definition byte 11)
; and repeat 0 queues CGWSEL = 0, CGADSUB = colourMath & $C0 | 3, COLDATA = colourMath | $E0;
; captures the palettes (Fx_CapturePalettes); loads definition word 12 colours into each target's
; palette; stepKinds / palette and colour intervals / frameColours from definition bytes 6, 7, 10
; and word 8; loads the first colour frame into palette 0 at colour colourSelect & $F and uploads
; it; rotateTimer = 2 when word 12 is set. In: X = definition offset in Fx_EffectData,
; Y = FxSpellEffect. Out: X = layer.
Fx_StartPaletteLayer:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000E
    tcd
    tcs
    stx z:$05
    sty z:$07
    lda a:FxSpellEffect::flags,y
    and #$0004
    asl a
    asl a
    asl a
    asl a
    sta z:$01
    lda a:FxSpellEffect::caster,y
    and #$0600
    lsr a
    xba
    sep #$20
    .a8
    xba
    lda #$05
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    inc a
    clc
    adc z:$01
    sta z:$01
    lda #$0000
    .i16
    ldx #$0028
    jsr Fx_AllocFilled
    stx z:$03
    ldx z:$05
    ldy z:$03
    sep #$20
    .a8
    lda f:Fx_EffectData+11,x
    sta a:FxPaletteLayer::colourMath,y
    beq @noColourMath
    and #$C0
    ora #$03
    sta z:$0E
    lda a:FxPaletteLayer::colourMath,y
    ora #$E0
    sta z:$0D
    ldx z:$07
    lda a:FxSpellEffect::repeat,x
    bne @noColourMath
    lda #$30
    jsr Fx_NewRegisterWrite
    lda #$00
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
    lda #$31
    jsr Fx_NewRegisterWrite
    lda z:$0E
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
    lda #$32
    jsr Fx_NewRegisterWrite
    lda z:$0D
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
@noColourMath:
    jsr Fx_WaitFrame
    rep #$20
    .a16
    ldy z:$07
    ldx z:$03
    lda z:$01
    jsr Fx_CapturePalettes
    ldx z:$05
    lda f:Fx_EffectData+12,x
    sta z:$0B
    ldx z:$07
    lda a:FxSpellEffect::targetCount,x
    and #$00FF
    sta z:$09
    ldy z:$03
@loop:
    iny
    iny
    ldx a:$0000,y
    beq @setTimers
    phy
    ldy z:$0B
    beq @nextPalette
    lda #$C81E
    jsr Fx_LoadColours
@nextPalette:
    ply
    dec z:$09
    bne @loop
@setTimers:
    ldy z:$03
    ldx z:$05
    lda f:Fx_EffectData+6,x
    and #$00FF
    sta a:FxPaletteLayer::stepKinds,y
    lda f:Fx_EffectData+7,x
    and #$00FF
    sta a:FxPaletteLayer::paletteTimer,y
    sta a:FxPaletteLayer::paletteInterval,y
    lda f:Fx_EffectData+10,x
    and #$00FF
    sta a:FxPaletteLayer::colourTimer,y
    sta a:FxPaletteLayer::colourInterval,y
    lda f:Fx_EffectData+8,x
    sta a:FxPaletteLayer::frameColours,y
    lda z:$01
    sta a:FxPaletteLayer::colourSelect,y
    and #$000F
    asl a
    clc
    adc a:FxPaletteLayer::palettes,y
    tay
    lda f:Fx_EffectData+8,x
    tyx
    tay
    lda #$D104
    jsr Fx_LoadColours
    ldy z:$03
    ldx a:FxPaletteLayer::palettes,y
    jsr Fx_UploadPalette
    ldx z:$03
    ldy z:$0B
    beq @return
    lda #$0002
    sta a:FxPaletteLayer::rotateTimer,x
@return:
    tsc
    clc
    adc #$000E
    tcs
    plp
    pld
    rts

; Ends a palette layer: restores and uploads the first four saved palettes (up to the first empty
; one); with colourMath and repeat 0 queues CGWSEL = 2, CGADSUB = cgadsubShadow, COLDATA = $E0;
; waits a frame, frees all 8 palettes and the record. In: X = FxPaletteLayer, Y = FxSpellEffect.
Fx_EndPaletteLayer:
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
    sty z:$06
    txy
    lda #$04
    sta z:$01
@loop:
    sty z:$02
    ldx a:$0000,y
    beq @restoreColourMath
    jsr Fx_RestorePalette
    ldy z:$02
    ldx a:$0000,y
    jsr Fx_UploadPalette
    ldy z:$02
    iny
    iny
    dec z:$01
    bne @loop
@restoreColourMath:
    ldx z:$04
    lda a:FxPaletteLayer::colourMath,x
    beq @freeLayer
    ldx z:$06
    lda a:FxSpellEffect::repeat,x
    bne @freeLayer
    lda #$30
    jsr Fx_NewRegisterWrite
    lda #$02
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
    lda #$31
    jsr Fx_NewRegisterWrite
    lda f:cgadsubShadow
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
    lda #$32
    jsr Fx_NewRegisterWrite
    lda #$E0
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
@freeLayer:
    jsr Fx_WaitFrame
    lda #$FF
    ldx z:$04
    jsr Fx_FreePalettesByMask
    ldx z:$04
    jsr Fx_Free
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

; Palette step: next of 5 colour frames (frameColours + 10 * frame) into palette 0 from colour
; colourSelect & $F (Fx_LoadColours), then uploads palette 0. In: Y = FxPaletteLayer.
Fx_StepPaletteFrames5:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sty z:$01
    tyx
    lda a:FxPaletteLayer::paletteFrame,x
    inc a
    cmp #$0005
    bcc @storeFrame
    lda #$0000
@storeFrame:
    sta a:FxPaletteLayer::paletteFrame,x
    asl a
    asl a
    clc
    adc a:FxPaletteLayer::paletteFrame,x
    asl a
    clc
    adc a:FxPaletteLayer::frameColours,x
    tay
    lda a:FxPaletteLayer::colourSelect,x
    and #$000F
    asl a
    clc
    adc a:FxPaletteLayer::palettes,x
    tax
    lda #$D104
    jsr Fx_LoadColours
    ldy z:$01
    ldx a:FxPaletteLayer::palettes,y
    jsr Fx_UploadPalette
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Palette step: as Fx_StepPaletteFrames5 with 3 frames. In: Y = FxPaletteLayer.
Fx_StepPaletteFrames3:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sty z:$01
    tyx
    lda a:FxPaletteLayer::paletteFrame,x
    inc a
    cmp #$0003
    bcc @storeFrame
    lda #$0000
@storeFrame:
    sta a:FxPaletteLayer::paletteFrame,x
    asl a
    asl a
    clc
    adc a:FxPaletteLayer::paletteFrame,x
    asl a
    clc
    adc a:FxPaletteLayer::frameColours,x
    tay
    lda a:FxPaletteLayer::colourSelect,x
    and #$000F
    asl a
    clc
    adc a:FxPaletteLayer::palettes,x
    tax
    lda #$D104
    jsr Fx_LoadColours
    ldy z:$01
    ldx a:FxPaletteLayer::palettes,y
    jsr Fx_UploadPalette
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Palette step: rotates the caster's 5 colours of palette 0 (colourSelect & $F to + 4) one place
; (Fx_RotateColoursForward) and uploads it. In: Y = FxPaletteLayer.
Fx_StepRotatePalette:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    sty z:$01
    lda a:FxPaletteLayer::colourSelect,y
    and #$0F
    clc
    adc #$04
    xba
    lda a:FxPaletteLayer::colourSelect,y
    ldx a:FxPaletteLayer::palettes,y
    jsr Fx_RotateColoursForward
    ldy z:$01
    ldx a:FxPaletteLayer::palettes,y
    jsr Fx_UploadPalette
    pla
    pla
    plp
    pld
    rts

; Colour step: pulses the fixed colour's red (COLDATA red = 4 * |pulseStep - 5|, pulseStep 0-9).
; In: Y = FxPaletteLayer.
Fx_StepPulseRed:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    sty z:$01
    lda #$32
    jsr Fx_NewRegisterWrite
    ldy z:$01
    lda a:FxPaletteLayer::pulseStep,y
    inc a
    cmp #$0A
    bcc @storeStep
    lda #$00
@storeStep:
    sta a:FxPaletteLayer::pulseStep,y
    sec
    sbc #$05
    bcs @absStep
    eor #$FF
    inc a
@absStep:
    asl a
    asl a
    ora #$20
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
    pla
    pla
    plp
    pld
    rts

; Colour step: raises the fixed colour's green and blue by 1 (COLDATA) until they reach $17.
Fx_StepFadeInCyan:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    jsr Fx_GetRegisterShadows
    lda a:FxRegShadows::coldata,x
    and #$1F
    cmp #$17
    bcs @return
    inc a
    ora #$C0
    pha
    lda #$32
    jsr Fx_NewRegisterWrite
    pla
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
@return:
    plp
    pld
    rts

; Colour step: sets the fixed colour's green and blue to $17 (COLDATA $D7) unless already there.
Fx_StepSetCyan:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    jsr Fx_GetRegisterShadows
    lda a:FxRegShadows::coldata,x
    and #$1F
    cmp #$17
    bcs @return
    lda #$32
    jsr Fx_NewRegisterWrite
    lda #$D7
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
@return:
    plp
    pld
    rts

; Colour step: raises all three fixed-colour channels by 1 (COLDATA) until they reach $17.
Fx_StepFadeInWhite:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    jsr Fx_GetRegisterShadows
    lda a:FxRegShadows::coldata,x
    ora #$E0
    cmp #$F7
    bcs @return
    inc a
    pha
    lda #$32
    jsr Fx_NewRegisterWrite
    pla
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
@return:
    plp
    pld
    rts

; Colour step: raises all three fixed-colour channels by 1 until $17; once there sets
; colourTimer = 120 and switches the colour kind to 3 (Fx_StepFadeOutWhite). In: Y = FxPaletteLayer.
Fx_StepFlashWhite:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phy
    jsr Fx_GetRegisterShadows
    ply
    lda a:FxRegShadows::coldata,x
    ora #$E0
    cmp #$F7
    bcc @brighten
    lda #$78
    sta a:FxPaletteLayer::colourTimer,y
    lda a:FxPaletteLayer::stepKinds,y
    and #$0F
    ora #$30
    sta a:FxPaletteLayer::stepKinds,y
    bra @return
@brighten:
    inc a
    pha
    lda #$32
    jsr Fx_NewRegisterWrite
    pla
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
@return:
    plp
    pld
    rts

; Colour step: raises all three fixed-colour channels by 1 until they reach $0B.
Fx_StepFadeInWhiteHalf:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    jsr Fx_GetRegisterShadows
    lda a:FxRegShadows::coldata,x
    ora #$E0
    cmp #$EB
    bcs @return
    inc a
    pha
    lda #$32
    jsr Fx_NewRegisterWrite
    pla
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
@return:
    plp
    pld
    rts

; Colour step: lowers all three fixed-colour channels by 1 until they reach 0.
Fx_StepFadeOutWhite:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    jsr Fx_GetRegisterShadows
    lda a:FxRegShadows::coldata,x
    ora #$E0
    cmp #$E0
    beq @return
    dec a
    pha
    lda #$32
    jsr Fx_NewRegisterWrite
    pla
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
@return:
    plp
    pld
    rts

; Step that does nothing.
Fx_StepNone:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    plp
    pld
    rts

; Palette step handlers, indexed by the layer's palette mode (Fx_StepPaletteLayer).
Fx_PaletteStepHandlers:
    .addr .loword(Fx_StepNone)
    .addr .loword(Fx_StepPaletteFrames5)
    .addr .loword(Fx_StepRotatePalette)
    .addr .loword(Fx_StepPaletteFrames3)

; Colour step handlers, indexed by the layer's colour mode (Fx_StepPaletteLayer).
Fx_ColourStepHandlers:
    .addr .loword(Fx_StepNone)
    .addr .loword(Fx_StepPulseRed)
    .addr .loword(Fx_StepFadeInWhite)
    .addr .loword(Fx_StepFadeOutWhite)
    .addr .loword(Fx_StepFadeInWhiteHalf)
    .addr .loword(Fx_StepFlashWhite)
    .addr .loword(Fx_StepFadeInCyan)
    .addr .loword(Fx_StepSetCyan)

; Rotates colours 1-15 of every palette of the layer except the first (palettes 1-7, up to the
; first empty one) forward by one and uploads them; rotateTimer = 2. In: X = FxPaletteLayer.
Fx_RotateLayerPalettes:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda #$0002
    sta a:FxPaletteLayer::rotateTimer,x
    txy
    lda #$0007
    sta z:$01
@nextPalette:
    iny
    iny
    sty z:$03
    ldx a:$0000,y
    beq @return
    lda #$0F01
    jsr Fx_RotateColoursForward
    ldy z:$03
    ldx a:$0000,y
    jsr Fx_UploadPalette
    ldy z:$03
    dec z:$01
    bne @nextPalette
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

; Step handler of the palette layer: every paletteInterval frames the palette step of stepKinds
; bits 0-3 (Fx_PaletteStepHandlers), every colourInterval frames the colour step of bits 4-7
; (Fx_ColourStepHandlers), and Fx_RotateLayerPalettes when rotateTimer runs out. In: X = layer.
; Out: A = 0 always.
Fx_StepPaletteLayer:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    stx z:$01
    dec a:FxPaletteLayer::paletteTimer,x
    bne @colourStep
    lda a:FxPaletteLayer::paletteInterval,x
    sta a:FxPaletteLayer::paletteTimer,x
    txy
    lda a:FxPaletteLayer::stepKinds,y
    and #$000F
    asl a
    tax
    jsr (.loword(Fx_PaletteStepHandlers),x)
    ldx z:$01
@colourStep:
    dec a:FxPaletteLayer::colourTimer,x
    bne @rotateStep
    lda a:FxPaletteLayer::colourInterval,x
    sta a:FxPaletteLayer::colourTimer,x
    txy
    lda a:FxPaletteLayer::stepKinds,y
    and #$00F0
    lsr a
    lsr a
    lsr a
    tax
    jsr (.loword(Fx_ColourStepHandlers),x)
    ldx z:$01
@rotateStep:
    dec a:FxPaletteLayer::rotateTimer,x
    bne @return
    jsr Fx_RotateLayerPalettes
@return:
    lda #$0000
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Plays sound effect A (sound command 2): In: A low byte = sound id (0 = none), A high byte =
; screen x; the third operand is (x + 8, capped at $FF) / 16 (at least 1) in both nibbles. DB = 0.
Fx_PlaySound:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$00
    pha
    plb
    pla
    cmp #$00
    beq @return
    sta a:soundOperands
    lda #$02
    sta a:soundCommand
    lda #$00
    sta a:soundOperands+1
    xba
    clc
    adc #$08
    bcc @scaleVolume
    lda #$FF
@scaleVolume:
    lsr a
    lsr a
    lsr a
    lsr a
    bne @storeVolume
    lda #$01
@storeVolume:
    sta a:soundOperands+2
    asl a
    asl a
    asl a
    asl a
    ora a:soundOperands+2
    sta a:soundOperands+2
    jsl Sound_Command
@return:
    plb
    plp
    pld
    rts

; Plays the effect's sound: In: A low byte = sound id (0 = none), A high byte non-zero = pan by
; the screenX of slot 0's target, 0 = by the effect's posX; X = FxSpellEffect.
Fx_PlayEffectSound:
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
    lda $03,s
    sep #$20
    .a8
    cmp #$00
    beq @return
    xba
    cmp #$00
    beq @usePosX
    xba
    pha
    lda a:FxSpellEffect::slots+FxEffectSlot::target,x
    asl a
    ora #$E0
    xba
    lda #$00
    tax
    lda a:Actor::screenX,x
    xba
    pla
    bra @play
@usePosX:
    lda a:FxSpellEffect::posX,x
    xba
@play:
    jsr Fx_PlaySound
@return:
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Loads an effect definition: Fx_InitSprites, allocates a tile buffer of byte 0 * 32 bytes,
; expands its tiles (Fx_ExpandEffectTiles, source word 1, colour set of the caster slot), waits
; a frame, queues its VRAM blocks (count byte 3, list word 4), plays its sound (word 14) and
; starts its palette layer (Fx_StartPaletteLayer). In: X = definition address in the
; Fx_EffectData bank, Y = FxSpellEffect. Out: X = palette layer.
Fx_LoadEffect:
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
    stx z:$05
    sty z:$01
    lda #$0F
    xba
    lda #$01
    jsr Fx_InitSprites
    rep #$20
    .a16
    lda z:$05
    sec
    sbc #.loword(Fx_EffectData)
    sta z:$05
    tax
    lda f:Fx_EffectData,x
    and #$00FF
    sta z:$07
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    jsr Fx_Alloc
    stx z:$03
    ldx z:$05
    lda f:Fx_EffectData+1,x
    tay
    sep #$20
    .a8
    ldx z:$01
    lda a:FxSpellEffect::caster+1,x
    sec
    sbc #$E0
    lsr a
    xba
    lda z:$07
    ldx z:$03
    jsr Fx_ExpandEffectTiles
    jsr Fx_WaitFrame
    ldx z:$05
    rep #$20
    .a16
    lda f:Fx_EffectData+4,x
    tay
    lda f:Fx_EffectData+3,x
    ldx z:$03
    jsr Fx_QueueVramBlocks
    ldx z:$05
    lda f:Fx_EffectData+14,x
    ldx z:$01
    jsr Fx_PlayEffectSound
    ldy z:$01
    ldx z:$05
    jsr Fx_StartPaletteLayer
    plb
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

; Places sprite *Y from frame word X (offset in Fx_EffectData): $FF hides it (Fx_HideSprite);
; else tile = bits 0-5 (+ $10 from $30) + $100, flags = bits 6-7, and posX / posY = the stack
; arguments (x at z:$08, y at z:$0A) + 4 * the high byte's low / high nibble - 32; then
; Fx_DrawSprite. The palette is not touched. Out: X += 2.
Fx_SetSpriteFromFrame:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    phx
    lda f:Fx_EffectData,x
    sta z:$01
    ldx a:$0000,y
    sep #$20
    .a8
    lda z:$01
    cmp #$FF
    beq @hide
    rep #$20
    .a16
    and #$003F
    cmp #$0030
    bcc @addTileBase
    clc
    adc #$0010
@addTileBase:
    clc
    adc #$0100
    sta a:FxSprite::tile,x
    sep #$20
    .a8
    lda z:$01
    and #$C0
    sta a:FxSprite::flags,x
    lda z:$02
    lsr a
    lsr a
    rep #$20
    .a16
    and #$003C
    sec
    sbc #$0020
    clc
    adc z:$0A
    sta a:FxSprite::posY,x
    sep #$20
    .a8
    lda z:$02
    asl a
    asl a
    rep #$20
    .a16
    and #$003C
    sec
    sbc #$0020
    clc
    adc z:$08
    sta a:FxSprite::posX,x
    sep #$20
    .a8
    jsr Fx_DrawSprite
    bra @nextFrame
@hide:
    jsr Fx_HideSprite
@nextFrame:
    plx
    inx
    inx
    plb
    pla
    pla
    plp
    pld
    rts

; Gets the effect position of actor slot A: posX = screenX, posY = screenY - height - 8.
; In: A low byte = actor slot, X = FxPosition record.
Fx_GetActorPosition:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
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
    and #$00FF
    asl a
    xba
    txy
    tax
    lda f:actors+Actor::height,x
    and #$00FF
    sta z:$01
    lda f:actors+Actor::screenX,x
    sta a:FxPosition::posX,y
    lda f:actors+Actor::screenY,x
    sec
    sbc z:$01
    sec
    sbc #$0008
    sta a:FxPosition::posY,y
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Allocates a list of sprites and stores their addresses as words at X.
; In: A low = count, A high = palette, X = list.
Fx_AllocSpriteList:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    sta z:$01
    xba
    sta z:$02
@loop:
    phx
    lda #$0F
    jsl Fx_AllocSpriteFar
    lda z:$02
    sta a:FxSprite::palette,x
    rep #$20
    .a16
    txa
    plx
    sta a:$0000,x
    sep #$20
    .a8
    inx
    inx
    dec z:$01
    bne @loop
    pla
    pla
    plp
    pld
    rts

; Frees a list of sprites (Fx_FreeSpriteFar). In: A low byte = count, X = list of sprite words.
Fx_FreeSpriteList:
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
    txy
@loop:
    phy
    ldx a:$0000,y
    jsl Fx_FreeSpriteFar
    ply
    iny
    iny
    dec z:$01
    bne @loop
    pla
    plp
    pld
    rts

; Out: A = the 256-step heading of the actor's facing: facing 0 -> $C0 (-y), 1 -> $40 (+y), 2 -> $00 (+x),
; other -> $80 (-x). Fx_RunSpellEffect offsets the effect origin $14 pixels that way. In: Y = actor.
Fx_FacingToHeading:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:Actor::facing,y
    beq @facing0
    cmp #$01
    beq @facing1
    cmp #$02
    beq @facing2
    lda #$80
    bra @return
@facing0:
    lda #$C0
    bra @return
@facing1:
    lda #$40
    bra @return
@facing2:
    lda #$00
@return:
    plp
    pld
    rts

; Allocates $380 bytes at fxVramSave and queues read-back of the 6 VRAM blocks of
; Fx_VramSaveBlocks into it (Fx_QueueVramBlocks).
Fx_SaveVramBlocks:
    phd
    php
    rep #$20
    .a16
    .i16
    ldx #$0380
    jsr Fx_Alloc
    stx a:.loword(fxVramSave)
    ldy #.loword(Fx_VramSaveBlocks)
    lda #$0006
    jsr Fx_QueueVramBlocks
    plp
    pld
    rts

; Queues the 6 VRAM blocks of Fx_VramRestoreBlocks back from fxVramSave (the buffer is not freed here).
Fx_RestoreVramBlocks:
    phd
    php
    rep #$20
    .a16
    ldx a:.loword(fxVramSave)
    .i16
    ldy #.loword(Fx_VramRestoreBlocks)
    lda #$0006
    jsr Fx_QueueVramBlocks
    plp
    pld
    rts

; Begins a spell effect: sets up heap ($238 engine bytes), register writes, palette pool,
; DMA queue (first job: colours 0-11 from bgPaletteShadow to CGRAM), NMI handler and VRAM save,
; then allocates a zeroed FxSpellEffect: flags = mapHeaderBit8 bit 3, kind 0-6 from
; spellId $0C/$0D/$24/$25/$10/$1F/$28, heading, up to 3 targets, position = caster's
; screen position moved $14 pixels along the heading, caster. In: X = caster.
; Out: X = effect, or X = 0 for any other spell (the effect is freed again).
Fx_BeginSpellEffect:
    phd
    php
    rep #$20
    .a16
    phx
    lda #$8438
    sec
    sbc #$8200
    tax
    jsr Fx_InitHeap
    jsr Fx_InitRegisterWrites
    jsr Fx_InitPalettePool
    jsr Fx_InitDmaQueue
    lda #FX_DMA_CGRAM
    jsr Fx_AllocDmaDescriptor
    stz a:FxDma::source+2,x
    stz a:FxDma::dest,x
    rep #$20
    lda #$0600
    sta a:FxDma::source,x
    lda #$0018
    sta a:FxDma::size,x
    jsr Fx_SubmitDmaDescriptor
    jsr Fx_InstallNmiHandler
    jsr Fx_SaveVramBlocks
    sep #$20
    .a8
    .i16
    ldx #$002E
    lda #$00
    jsr Fx_AllocFilled
    lda f:mapHeaderBit8
    and #$08
    sta a:FxSpellEffect::flags,x
    ply
    lda a:Actor::spellId,y
    cmp #$0C
    beq @kind0
    cmp #$0D
    beq @kind1
    cmp #$24
    beq @kind2
    cmp #$25
    beq @kind3
    cmp #$10
    beq @kind4
    cmp #$1F
    beq @kind5
    cmp #$28
    beq @kind6
    jsr Fx_Free
    ldx #$0000
    bra @return
@kind0:
    lda #$00
    bra @setKind
@kind1:
    lda #$01
    bra @setKind
@kind2:
    lda #$02
    bra @setKind
@kind3:
    lda #$03
    bra @setKind
@kind4:
    lda #$04
    bra @setKind
@kind5:
    lda #$05
    bra @setKind
@kind6:
    lda #$06
    bra @setKind
@setKind:
    sta a:FxSpellEffect::kind,x
    jsr Fx_FacingToHeading
    sta a:FxSpellEffect::heading,x
    lda a:Actor::spellTargets,y
    dec a
    sta a:FxSpellEffect::slots,x
    inc a:FxSpellEffect::targetCount,x
    lda a:Actor::spellTargets+1,y
    beq @setPosition
    dec a
    sta a:FxSpellEffect::slots+8,x
    inc a:FxSpellEffect::targetCount,x
    lda a:Actor::spellTargets+2,y
    beq @setPosition
    dec a
    sta a:FxSpellEffect::slots+16,x
    inc a:FxSpellEffect::targetCount,x
@setPosition:
    rep #$20
    .a16
    lda a:Actor::screenX,y
    sta a:FxSpellEffect::posX,x
    lda a:Actor::screenY,y
    sta a:FxSpellEffect::posY,x
    tya
    sta a:FxSpellEffect::caster,x
    ldy #$0014
    lda a:FxSpellEffect::heading,x
    bit #$0080
    beq @testVertical
    ldy #$FFEC
@testVertical:
    bit #$0040
    beq @offsetX
    tya
    clc
    adc a:FxSpellEffect::posY,x
    sta a:FxSpellEffect::posY,x
    bra @return
@offsetX:
    tya
    clc
    adc a:FxSpellEffect::posX,x
    sta a:FxSpellEffect::posX,x
@return:
    plp
    pld
    rts

; Ends one round of a spell effect: calls the end handler of each of the 4 slots
; (X = slot arg, Y = effect) and clears them. While repeat is non-zero X is returned
; unchanged for another round; otherwise frees the effect, restores the VRAM blocks and
; the NMI vector and returns X = 0. In: X = effect or 0 (0 only restores).
Fx_EndSpellEffectRound:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    .i16
    cpx #$0000
    beq @finish
    stx z:$03
    lda #$0004
    sta z:$01
    clc
    txa
    adc #$0000
    tax
@nextSlot:
    stx z:$05
    lda a:FxEffectSlot::endHandler,x
    beq @clearSlot
    pea .loword(@clearSlot-1)
    txy
    ldx a:FxEffectSlot::arg,y
    ldy z:$03
    dec a
    pha
    rts
@clearSlot:
    ldx z:$05
    stz a:FxEffectSlot::stepHandler,x
    stz a:FxEffectSlot::arg,x
    stz a:FxEffectSlot::endHandler,x
    clc
    txa
    adc #$0008
    tax
    dec z:$01
    bne @nextSlot
    ldx z:$03
    lda a:FxSpellEffect::repeat,x
    bne @return
    ldx z:$03
    jsr Fx_Free
    jsr Fx_WaitFrame
@finish:
    jsr Fx_RestoreVramBlocks
    jsr Fx_WaitFrame
    jsr Fx_RestoreNmiHandler
    ldx #$0000
@return:
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Spell kind handlers (kind 0-6), JSL thunks into D3/DC effect code.
Fx_SpellKindHandlers:
    .addr .loword(Fx_StartFireballThunk)
    .addr .loword(Fx_StartTargetBurstsThunk)
    .addr .loword(Fx_StartEvilGateThunk)
    .addr .loword(Fx_StartDarkForceThunk)
    .addr .loword(Fx_StartFireBouquetThunk)
    .addr .loword(Fx_StartTargetBurstsThunk)
    .addr .loword(Fx_StartLucentBeamThunk)

; Runs the visual effect of a spell (Fx_RunSpellEffectFar). Each round calls the kind
; handler (Y = effect), then steps the 4 slots' step handlers (X = arg, Y = slot) once per
; frame until none returns $FF or frameLimit frames have passed (0 = 65536), then
; Fx_EndSpellEffectRound. In: X = caster (any actor address; reduced to its record).
Fx_RunSpellEffect:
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
    txa
    and #$1E00
    clc
    adc #$E000
    tax
    jsr Fx_BeginSpellEffect
    .i16
    cpx #$0000
    beq @checkRepeat
    stx z:$03
@nextRound:
    jsr Fx_WaitFrame
    ldx z:$03
    lda a:FxSpellEffect::kind,x
    and #$00FF
    asl a
    txy
    tax
    jsr (.loword(Fx_SpellKindHandlers),x)
    ldx z:$03
    lda a:FxSpellEffect::frameLimit,x
    sta z:$01
    jsr Fx_WaitFrame
@frameLoop:
    ldx z:$03
    lda #$00FF
    sta z:$09
    lda #$0004
    sta z:$07
    txa
    clc
    adc #$0000
@nextSlot:
    sta z:$05
    tay
    lda a:FxEffectSlot::stepHandler,y
    beq @slotDone
    pea .loword(@slotDone-1)
    ldx a:FxEffectSlot::arg,y
    dec a
    pha
    rts
@slotDone:
    eor #$00FF
    and z:$09
    sta z:$09
    lda z:$05
    clc
    adc #$0008
    dec z:$07
    bne @nextSlot
    jsr Fx_WaitFrame
    lda z:$09
    and #$00FF
    bne @endRound
    dec z:$01
    bne @frameLoop
@endRound:
    ldx z:$03
@checkRepeat:
    jsr Fx_EndSpellEffectRound
    cpx #$0000
    bne @nextRound
    plb
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; Initialises the heap: clears the first X bytes at 7E:8200 (engine variables and run
; map) and reserves them, then reserves 7E:9000-A25F (blocks $38 on). In: X = byte count.
Fx_InitHeap:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    phx
    txy
    .i16
    ldx #$8200
    lda #$00
    jsr Fx_FillBytes
    plx
    jsr Fx_Alloc
    ldx a:.loword(fxHeapFirstFree)
    phx
    ldx #$0038
    stx a:.loword(fxHeapFirstFree)
    ldx #$125F
    jsr Fx_Alloc
    plx
    stx a:.loword(fxHeapFirstFree)
    plb
    plp
    pld
    rts

; Allocates a run of 64-byte blocks. In: A (low byte) = number of blocks. Out: X = address,
; or X = 0 when no run is free. Marks the run with owner 1 and updates fxHeapFirstFree and
; fxHeapHighWater.
Fx_AllocBlocks:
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
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    sta z:$02
    stz z:$03
    lda #$01
    sta z:$07
    ldx a:.loword(fxHeapFirstFree)
    stx z:$04
    lda #$F0
    sec
    sbc a:.loword(fxHeapFirstFree)
    sta z:$01
    lda z:$02
    sta z:$06
@scan:
    lda a:.loword(fxHeapRuns),x
    bne @runUsed
    dec z:$06
    beq @foundRun
    bra @nextBlock
@runUsed:
    lda z:$02
    sta z:$06
    stx z:$04
@nextBlock:
    inx
    dec z:$01
    bne @scan
    ldx #$0000
    bra @return
@foundRun:
    lda #$F0
    sec
    sbc z:$01
    cmp a:.loword(fxHeapHighWater)
    beq @checkFirstFree
    bcc @checkFirstFree
    sta a:.loword(fxHeapHighWater)
@checkFirstFree:
    rep #$20
    .a16
    lda z:$04
    cmp a:.loword(fxHeapFirstFree)
    bne @markStart
    clc
    adc z:$02
    tay
    sep #$20
    .a8
@loop:
    lda a:.loword(fxHeapRuns),y
    beq @setFirstFree
    iny
    dec z:$01
    bne @loop
    ldy #$0000
@setFirstFree:
    sty a:.loword(fxHeapFirstFree)
    rep #$20
    .a16
    lda z:$04
    dec a
@markStart:
    inc a
    tax
    sta z:$04
    sep #$20
    .a8
    lda z:$02
    sta z:$01
@markRun:
    lda z:$01
    sta a:.loword(fxHeapRuns),x
    lda z:$07
    sta a:.loword(fxHeapOwners),x
    inx
    dec z:$01
    bne @markRun
    rep #$20
    .a16
    lda z:$04
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$8200
    tax
    sep #$20
    .a8
@return:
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

; Frees the run of blocks at X: clears its run byte, shortens the run lengths of the
; free blocks before it and lowers fxHeapFirstFree. X = 0 or not on a block boundary: nothing.
Fx_FreeBlocks:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    stx z:$02
    txa
    beq @return
    sec
    sbc #$8200
    and #$003F
    bne @return
    lda z:$02
    sec
    sbc #$8200
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:$01
    rep #$20
    .a16
    and #$00FF
    tax
    sep #$20
    .a8
    lda a:.loword(fxHeapRuns),x
    sta z:$04
    beq @done
    lda a:.loword(fxHeapRuns),x
    sta z:$06
    phx
@loop1:
    stz a:.loword(fxHeapRuns),x
    stz a:.loword(fxHeapOwners),x
    inx
    dec z:$06
    bne @loop1
    plx
    lda z:$04
@loop2:
    dex
    lda a:.loword(fxHeapRuns),x
    sec
    sbc z:$04
    beq @updateFirstFree
    bcc @updateFirstFree
    sta a:.loword(fxHeapRuns),x
    bra @loop2
@updateFirstFree:
    lda z:$01
    cmp a:.loword(fxHeapFirstFree)
    bcs @done
    sta a:.loword(fxHeapFirstFree)
@done:
    rep #$20
    .a16
@return:
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Allocates memory. In: X = size in bytes (rounded up to 64-byte blocks).
; Out: X = address.
Fx_Alloc:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    txa
    clc
    adc #$003F
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    jsr Fx_AllocBlocks
    plb
    plp
    pld
    rts

; Allocates memory and fills it. In: X = size in bytes, A low byte = fill byte.
; Out: X = address.
Fx_AllocFilled:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0003
    tcd
    tcs
    lda $04,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    sta z:$01
    stx z:$04
    jsr Fx_Alloc
    stx z:$02
    lda z:$01
    ldy z:$04
    jsr Fx_FillBytes
    ldx z:$02
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0005
    tcs
    plp
    pld
    rts

; Frees memory allocated with Fx_Alloc (Fx_FreeBlocks). In: X = address.
Fx_Free:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    jsr Fx_FreeBlocks
    plb
    plp
    pld
    rts

; Initialises the sprite pool: 64 FxSprite ($400 heap bytes, OAM entries 0-63, hidden) and 16
; FxSpriteGroup ($100 bytes) of 4 consecutive sprites; fxOamBuffer = oamBuffer (not allocated).
; In: A low byte = mode (bit 0 -> fxSingleSprites, bit 1 -> fxNoOamHighWrites; both callers
; set bit 0), A high byte = group priority (sprite priority = it / 4).
Fx_InitSprites:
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
    lda $03,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    pha
    and #$02
    sta a:.loword(fxNoOamHighWrites)
    pla
    and #$01
    sta a:.loword(fxSingleSprites)
    xba
    sta z:$03
    stz a:.loword(ram_7E8422)
    lda #$00
    ldx #$0400
    jsr Fx_AllocFilled
    stx a:.loword(fxSprites)
    ldx #$0800
    stx a:.loword(fxOamBuffer)
    lda #$00
    ldx #$0100
    jsr Fx_AllocFilled
    stx a:.loword(fxSpriteGroups)
    ldx a:.loword(fxSprites)
    lda #$40
    sta z:$01
@loop1:
    phx
    rep #$20
    .a16
    lda #$FFF0
    sta a:FxSprite::posY,x
    stz a:FxSprite::posX,x
    sep #$20
    .a8
    lda #$40
    sec
    sbc z:$01
    sta a:FxSprite::oamIndex,x
    lda z:$03
    lsr a
    lsr a
    sta a:FxSprite::priority,x
    stz a:FxSprite::active,x
    jsr Fx_WriteSpriteToOam
    plx
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loop1
    ldx a:.loword(fxSpriteGroups)
    ldy a:.loword(fxSprites)
    rep #$20
    .a16
    lda #$0010
    sta z:$01
@loop2:
    tya
    sta a:FxSpriteGroup::sprites,x
    tay
    txa
    sta a:FxSprite::group,y
    clc
    tya
    adc #$0010
    tay
    sta a:FxSpriteGroup::sprites+2,x
    txa
    sta a:FxSprite::group,y
    clc
    tya
    adc #$0010
    tay
    sta a:FxSpriteGroup::sprites+4,x
    txa
    sta a:FxSprite::group,y
    clc
    tya
    adc #$0010
    tay
    sta a:FxSpriteGroup::sprites+6,x
    txa
    sta a:FxSprite::group,y
    clc
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    lda #$10
    sec
    sbc z:$01
    asl a
    asl a
    sta a:FxSpriteGroup::firstOamIndex,x
    asl a
    sta a:FxSpriteGroup::groupTimes8,x
    lda z:$03
    sta a:FxSpriteGroup::priority,x
    rep #$20
    .a16
    clc
    txa
    adc #$0010
    tax
    dec z:$01
    bne @loop2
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

; Frees fxSprites and fxSpriteGroups, and passes fxOamBuffer (oamBuffer, not a heap block) to
; Fx_Free too.
Fx_FreeSprites:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    ldx a:.loword(fxSprites)
    jsr Fx_Free
    ldx a:.loword(fxSpriteGroups)
    jsr Fx_Free
    ldx a:.loword(fxOamBuffer)
    jsr Fx_Free
    plb
    plp
    pld
    rts

; Writes one sprite to its OAM entry (oamIndex) in fxOamBuffer: Y = $F0 if inactive or off screen
; (posY + 16 >= $F0 or posX + 16 >= $110); else tile, position and attributes (flip bits, priority,
; palette, tileHigh), plus the size and x bit 8 in the high table unless fxNoOamHighWrites.
; In: X = FxSprite.
Fx_WriteSpriteToOam:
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
    txy
    lda a:FxSprite::oamIndex,x
    sta z:$01
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(fxOamBuffer)
    tax
    lda a:FxSprite::active,y
    and #$00FF
    beq @hide
    lda a:FxSprite::posY,y
    clc
    adc #$0010
    cmp #$00F0
    bcs @hide
    lda a:FxSprite::posX,y
    clc
    adc #$0010
    cmp #$0110
    bcc @visible
@hide:
    sep #$20
    .a8
    lda #$F0
    sta a:OamEntry::posY,x
    jmp @done
@visible:
    sep #$20
    lda a:FxSprite::priority,y
    and #$03
    asl a
    asl a
    asl a
    pha
    lda a:FxSprite::palette,y
    and #$07
    ora $01,s
    asl a
    sta $01,s
    lda a:FxSprite::tileHigh,y
    and #$01
    ora $01,s
    sta $01,s
    lda a:FxSprite::flags,y
    and #$C0
    ora $01,s
    sta a:OamEntry::attr,x
    lda a:FxSprite::tile,y
    sta a:OamEntry::tile,x
    lda a:FxSprite::posY,y
    sta a:OamEntry::posY,x
    lda a:FxSprite::posX,y
    sta a:OamEntry::posX,x
    lda a:.loword(fxNoOamHighWrites)
    bne @skipHighBits
    lda a:FxSprite::flags,y
    and #$02
    sta $01,s
    lda a:FxSprite::posX+1,y
    and #$01
    ora $01,s
    sta $01,s
    lda z:$01
    and #$03
    inc a
    sta z:$02
    lda #$03
    sta z:$03
    pla
@loop:
    dec z:$02
    beq @writeHighBits
    asl a
    asl a
    asl z:$03
    asl z:$03
    bra @loop
@writeHighBits:
    pha
    lda z:$03
    eor #$FF
    sta z:$03
    lda z:$01
    lsr a
    lsr a
    rep #$20
    .a16
    and #$001F
    clc
    adc a:.loword(fxOamBuffer)
    tax
    sep #$20
    .a8
    lda a:$0200,x
    and z:$03
    ora $01,s
    sta a:$0200,x
@skipHighBits:
    pla
@done:
    pla
    pla
    pla
    plp
    pld
    rts

; Finds a free sprite, last first: an inactive one of priority A, else any inactive one.
; In: A low byte = priority. Out: X = FxSprite, or 0 (none, or no pool).
Fx_FindFreeSprite:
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
    ldx a:.loword(fxSprites)
    beq @return
    sta z:$01
    clc
    rep #$20
    .a16
    txa
    adc #$0400
    tax
    sep #$20
    .a8
    ldy #$0040
@loop1:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:FxSprite::active,x
    bne @nextSamePriority
    lda a:FxSprite::priority,x
    cmp z:$01
    beq @return
@nextSamePriority:
    dey
    bne @loop1
    clc
    rep #$20
    .a16
    txa
    adc #$0400
    tax
    sep #$20
    .a8
    ldy #$0040
@loop2:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:FxSprite::active,x
    beq @return
    dey
    bne @loop2
    ldx #$0000
@return:
    pla
    plp
    pld
    rts

; Finds a free sprite group, last first: an inactive one of priority A, else any inactive one.
; In: A low byte = priority. Out: X = FxSpriteGroup, or 0 (none, or no pool).
Fx_FindFreeSpriteGroup:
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
    ldx a:.loword(fxSpriteGroups)
    beq @return
    sta z:$01
    clc
    rep #$20
    .a16
    txa
    adc #$0100
    tax
    sep #$20
    .a8
    ldy #$0010
@loop1:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:FxSpriteGroup::active,x
    bne @nextSamePriority
    lda a:FxSpriteGroup::priority,x
    cmp z:$01
    beq @return
@nextSamePriority:
    dey
    bne @loop1
    clc
    rep #$20
    .a16
    txa
    adc #$0100
    tax
    sep #$20
    .a8
    ldy #$0010
@loop2:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:FxSpriteGroup::active,x
    beq @return
    dey
    bne @loop2
    ldx #$0000
@return:
    pla
    plp
    pld
    rts

; Allocates a sprite and marks it active with priority A. In: A low byte = priority.
; Out: X = FxSprite, or 0 when none is free. With fxSingleSprites = 0 it allocates a group
; instead, but that path pulls 2 bytes more than it pushed (plx) and cannot return; both pools
; are set up with fxSingleSprites = 1.
Fx_AllocSprite:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    sta z:$02
    lda a:.loword(fxSingleSprites)
    beq @allocGroup
    lda z:$02
    jsr Fx_FindFreeSprite
    cpx #$0000
    beq @return
    lda #$01
    sta a:FxSprite::active,x
    lda z:$02
    sta a:FxSprite::priority,x
    bra @return
@allocGroup:
    lda z:$02
    jsr Fx_FindFreeSpriteGroup
    cpx #$0000
    beq @return
    lda #$01
    sta a:FxSpriteGroup::active,x
    lda z:$02
    sta a:FxSpriteGroup::priority,x
    lda #$04
    sta z:$01
@loop:
    ldy a:FxSpriteGroup::sprites,x
    lda #$01
    sta a:FxSprite::active,y
    lda z:$02
    sta a:FxSprite::priority,y
    inx
    inx
    dec z:$01
    bne @loop
    plx
@return:
    plb
    pla
    pla
    plp
    pld
    rts

; Hides a sprite: posY = -16, posX = 0 and its OAM entry's y = $F0 (it stays allocated).
; In: X = FxSprite. Out: X = its OAM entry.
Fx_HideSprite:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$FFF0
    sta a:FxSprite::posY,x
    stz a:FxSprite::posX,x
    lda a:FxSprite::oamIndex,x
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(fxOamBuffer)
    tax
    sep #$20
    .a8
    lda #$F0
    sta a:OamEntry::posY,x
    plb
    plp
    pld
    rts

; Frees a sprite: posY = -16, posX = 0, active = 0 and its OAM entry's y = $F0.
; In: X = FxSprite (DB = $7E). Out: X = its OAM entry.
Fx_FreeSpriteEntry:
    phd
    php
    rep #$20
    .a16
    lda #$FFF0
    sta a:FxSprite::posY,x
    stz a:FxSprite::posX,x
    stz a:FxSprite::active,x
    lda a:FxSprite::oamIndex,x
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(fxOamBuffer)
    tax
    sep #$20
    .a8
    lda #$F0
    sta a:OamEntry::posY,x
    plp
    pld
    rts

; Frees a sprite (fxSingleSprites set) or a group with its 4 sprites. In: X = FxSprite or
; FxSpriteGroup.
Fx_FreeSprite:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda a:.loword(fxSingleSprites)
    beq @freeGroup
    jsr Fx_FreeSpriteEntry
    bra @return
@freeGroup:
    stz a:FxSpriteGroup::active,x
    txy
    lda #$04
    sta z:$01
@loop:
    phy
    ldx a:FxSpriteGroup::sprites,y
    jsr Fx_FreeSpriteEntry
    ply
    iny
    iny
    dec z:$01
    bne @loop
@return:
    plb
    pla
    plp
    pld
    rts

; Writes the sprite to its OAM entry (Fx_WriteSpriteToOam with DB = $7E). In: X = FxSprite.
Fx_DrawSprite:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    jsr Fx_WriteSpriteToOam
    plb
    plp
    pld
    rts

; Queues a DMA of the $220 bytes at fxOamBuffer to OAM address 0 (kind FX_DMA_OAM, group $FF);
; nothing when fxOamBuffer is 0.
Fx_QueueOamUpload:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    ldx a:.loword(fxOamBuffer)
    beq @return
    lda #$FF
    xba
    lda #FX_DMA_OAM
    jsr Fx_AllocDmaDescriptor
    lda #$7E
    sta a:FxDma::source+2,x
    rep #$20
    .a16
    lda a:.loword(fxOamBuffer)
    sta a:FxDma::source,x
    lda #$0220
    sta a:FxDma::size,x
    stz a:FxDma::dest,x
    sep #$20
    .a8
    jsr Fx_SubmitDmaDescriptor
@return:
    plb
    plp
    pld
    rts

; Allocates fxPalettes ($400 bytes zeroed: 16 slots of 16 colours, then their saved copies) and
; marks the 16 slots free (colour0 = $8000).
Fx_InitPalettePool:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    .i16
    ldx #$0400
    lda #$0000
    jsr Fx_AllocFilled
    stx a:.loword(fxPalettes)
    ldy #$0010
@loop:
    lda #$8000
    sta a:FxPalette::colour0,x
    clc
    txa
    adc #$0020
    tax
    dey
    bne @loop
    plb
    plp
    pld
    rts

; Frees fxPalettes.
Fx_FreePalettePool:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    ldx a:.loword(fxPalettes)
    jsr Fx_Free
    plb
    plp
    pld
    rts

; Claims the first free palette slot (colour0 bit 15 set; set to 0) among the 8 from slot A on.
; In: A low byte bits 0-3 = first slot. Out: X = slot, or 0 when none is free.
Fx_AllocPalette:
    phd
    php
    rep #$30
    .a16
    .i16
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
    and #$000F
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:.loword(fxPalettes)
    tax
    ldy #$0008
@loop:
    lda #$8000
    bit a:FxPalette::colour0,x
    bne @claim
    clc
    txa
    adc #$0020
    tax
    dey
    bne @loop
    ldx #$0000
    bra @return
@claim:
    stz a:FxPalette::colour0,x
@return:
    plb
    plp
    pld
    rts

; Frees a palette slot. In: X = slot.
Fx_FreePalette:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$8000
    sta a:FxPalette::colour0,x
    plb
    plp
    pld
    rts

; Queues a CGRAM DMA of a palette slot's 32 bytes to its 16 colours (slot n -> colours 16n-16n+15);
; sets colour0 = 0 first. In: X = slot. Out: A low byte = n.
Fx_UploadPalette:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    stx z:$01
    stz a:FxPalette::colour0,x
    lda #FX_DMA_CGRAM
    jsr Fx_AllocDmaDescriptor
    lda #$0020
    sta a:FxDma::size,x
    lda z:$01
    sta a:FxDma::source,x
    lda z:$01
    sec
    sbc a:.loword(fxPalettes)
    lsr a
    sep #$20
    .a8
    pha
    sta a:FxDma::dest,x
    lda #$7E
    sta a:FxDma::source+2,x
    jsr Fx_SubmitDmaDescriptor
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Queues a CGRAM read (dmap $80, CGDATAREAD) of the slot's 16 colours into the slot and sets
; colour0 = 0 at once (before the queued read runs). In: X = slot. Out: A low byte = slot number.
Fx_ReadPaletteFromCgram:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    stx z:$01
    lda #FX_DMA_CGRAM
    jsr Fx_AllocDmaDescriptor
    lda #$0020
    sta a:FxDma::size,x
    lda z:$01
    sta a:FxDma::source,x
    lda z:$01
    sec
    sbc a:.loword(fxPalettes)
    lsr a
    sep #$20
    .a8
    pha
    sta a:FxDma::dest,x
    lda #$7E
    sta a:FxDma::source+2,x
    lda #$80
    sta a:FxDma::dmap,x
    lda #$3B
    sta a:FxDma::bbad,x
    jsr Fx_SubmitDmaDescriptor
    ldx z:$01
    stz a:FxPalette::colour0,x
    stz a:FxPalette::colour0+1,x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts
