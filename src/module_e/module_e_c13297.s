; module_e/module_e_c13297.s
; C1:3297-C1:4297
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Fx_EndPaletteLayer, Fx_StepPaletteLayer, Fx_PlaySound, Fx_LoadEffect, Fx_SetSpriteFromFrame
.export Fx_GetActorPosition, Fx_AllocSpriteList, Fx_FreeSpriteList, Fx_RunSpellEffect, Fx_InitHeap
.export Fx_Alloc, Fx_AllocFilled, Fx_Free, Fx_InitSprites, Fx_AllocSprite, Fx_HideSprite
.export Fx_FreeSprite, Fx_DrawSprite, Fx_QueueOamUpload, Fx_AllocPalette, Fx_FreePalette

; Captures the palettes the effect uses into palette slots (the slot selection
; is done by C1:3113 / C1:31E4, not fully traced).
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
    bcc @loc_C132CF
    cmp #$80
    bcs @loc_C132CF
    lda z:$01
    ldx z:$02
    jsr sub_C13113
    bra @loc_C132D6
@loc_C132CF:
    lda z:$01
    ldx z:$02
    jsr sub_C131E4
@loc_C132D6:
    ldy z:$02
    lda #$08
    sta z:$06
@loop1:
    ldx a:$0000,y
    beq @loc_C132E6
    phy
    jsr Fx_ReadPaletteFromCgram
    ply
@loc_C132E6:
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
    beq @loc_C132FF
    phy
    jsr Fx_SavePalette
    ply
@loc_C132FF:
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

; Unreferenced: JSL RingMenu_DimPaletteEntry with 8-bit A, saving D and P. Left automatic (no caller).
sub_C13312:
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

; Unreferenced: JSL RingMenu_RestorePaletteEntry with 8-bit A, saving D and P. Left automatic (no caller).
sub_C1331F:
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

; Starts a palette layer effect: allocates its record and sets its step handler
; from Fx_PaletteStepHandlers / Fx_ColourStepHandlers.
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
    lda f:data_DCF80B,x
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
    lda f:data_DCF80C,x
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
    beq @loc_C133F4
    phy
    ldy z:$0B
    beq @loc_C133EF
    lda #$C81E
    jsr Fx_LoadColours
@loc_C133EF:
    ply
    dec z:$09
    bne @loop
@loc_C133F4:
    ldy z:$03
    ldx z:$05
    lda f:data_DCF806,x
    and #$00FF
    sta a:FxPaletteLayer::stepKinds,y
    lda f:data_DCF807,x
    and #$00FF
    sta a:FxPaletteLayer::paletteTimer,y
    sta a:FxPaletteLayer::paletteInterval,y
    lda f:data_DCF80A,x
    and #$00FF
    sta a:FxPaletteLayer::colourTimer,y
    sta a:FxPaletteLayer::colourInterval,y
    lda f:data_DCF808,x
    sta a:FxPaletteLayer::frameColours,y
    lda z:$01
    sta a:FxPaletteLayer::colourSelect,y
    and #$000F
    asl a
    clc
    adc a:FxPaletteLayer::palettes,y
    tay
    lda f:data_DCF808,x
    tyx
    tay
    lda #$D104
    jsr Fx_LoadColours
    ldy z:$03
    ldx a:FxPaletteLayer::palettes,y
    jsr Fx_UploadPalette
    ldx z:$03
    ldy z:$0B
    beq @loc_C13451
    lda #$0002
    sta a:FxPaletteLayer::rotateTimer,x
@loc_C13451:
    tsc
    clc
    adc #$000E
    tcs
    plp
    pld
    rts

; Ends a palette layer effect: restores the saved palettes and frees the record.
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
    beq @loc_C1348F
    jsr Fx_RestorePalette
    ldy z:$02
    ldx a:$0000,y
    jsr Fx_UploadPalette
    ldy z:$02
    iny
    iny
    dec z:$01
    bne @loop
@loc_C1348F:
    ldx z:$04
    lda a:FxPaletteLayer::colourMath,x
    beq @loc_C134C6
    ldx z:$06
    lda a:FxSpellEffect::repeat,x
    bne @loc_C134C6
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
@loc_C134C6:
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

; Palette step: cycles through 5 palette frames.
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
    bcc @loc_C134F7
    lda #$0000
@loc_C134F7:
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

; Palette step: cycles through 3 palette frames.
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
    bcc @loc_C1353D
    lda #$0000
@loc_C1353D:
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

; Palette step: rotates the layer palettes (Fx_RotateLayerPalettes).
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

; Colour step: pulses the red component.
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
    bcc @loc_C135B3
    lda #$00
@loc_C135B3:
    sta a:FxPaletteLayer::pulseStep,y
    sec
    sbc #$05
    bcs @loc_C135BE
    eor #$FF
    inc a
@loc_C135BE:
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

; Colour step: fades in towards cyan.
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

; Colour step: sets cyan.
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

; Colour step: fades in towards white.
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

; Colour step: flashes white.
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
    bcc @loc_C1365C
    lda #$78
    sta a:FxPaletteLayer::colourTimer,y
    lda a:FxPaletteLayer::stepKinds,y
    and #$0F
    ora #$30
    sta a:FxPaletteLayer::stepKinds,y
    bra @return
@loc_C1365C:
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

; Colour step: fades in towards half white.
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

; Colour step: fades out from white.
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

; Rotates the colours of every palette in the layer by one.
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
@loc_C136EB:
    iny
    iny
    sty z:$03
    ldx a:$0000,y
    beq @loc_C13708
    lda #$0F01
    jsr Fx_RotateColoursForward
    ldy z:$03
    ldx a:$0000,y
    jsr Fx_UploadPalette
    ldy z:$03
    dec z:$01
    bne @loc_C136EB
@loc_C13708:
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Step handler of the palette layer: runs its palette and colour steps.
; Out: A = $FF while running, 0 when done.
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
    bne @loc_C1373C
    lda a:FxPaletteLayer::paletteInterval,x
    sta a:FxPaletteLayer::paletteTimer,x
    txy
    lda a:FxPaletteLayer::stepKinds,y
    and #$000F
    asl a
    tax
    jsr (.loword(Fx_PaletteStepHandlers),x)
    ldx z:$01
@loc_C1373C:
    dec a:FxPaletteLayer::colourTimer,x
    bne @loc_C13757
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
@loc_C13757:
    dec a:FxPaletteLayer::rotateTimer,x
    bne @loc_C1375F
    jsr Fx_RotateLayerPalettes
@loc_C1375F:
    lda #$0000
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Plays a sound effect. In: A = sound id.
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
    bcc @loc_C13790
    lda #$FF
@loc_C13790:
    lsr a
    lsr a
    lsr a
    lsr a
    bne @loc_C13798
    lda #$01
@loc_C13798:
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

; Plays the sound effect of the current effect.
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
    beq @loc_C137E0
    xba
    cmp #$00
    beq @loc_C137D9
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
    bra @loc_C137DD
@loc_C137D9:
    lda a:FxSpellEffect::posX,x
    xba
@loc_C137DD:
    jsr Fx_PlaySound
@loc_C137E0:
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Loads an effect: sets up the sprite pool, allocates its record (size from the
; entry's first byte * 32) and queues its VRAM data. In: X = entry address in
; the DC:F800 table, Y = destination.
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
    sbc #$F800
    sta z:$05
    tax
    lda f:data_DCF800,x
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
    lda f:data_DCF801,x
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
    lda f:data_DCF804,x
    tay
    lda f:data_DCF803,x
    ldx z:$03
    jsr Fx_QueueVramBlocks
    ldx z:$05
    lda f:data_DCF80E,x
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

; Sets an FxSprite's tile, palette and flags from an animation frame.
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
    lda f:data_DCF800,x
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
    bcc @loc_C1389F
    clc
    adc #$0010
@loc_C1389F:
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
    bra @loc_C138E1
@hide:
    jsr Fx_HideSprite
@loc_C138E1:
    plx
    inx
    inx
    plb
    pla
    pla
    plp
    pld
    rts

; Gets the effect position of an actor: screenX, and screenY - height.
; In: Y = actor. Out: posX / posY of the caller's record.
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

; Frees a list of sprites.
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
    beq @loc_C13994
    cmp #$01
    beq @loc_C13998
    cmp #$02
    beq @loc_C1399C
    lda #$80
    bra @return
@loc_C13994:
    lda #$C0
    bra @return
@loc_C13998:
    lda #$40
    bra @return
@loc_C1399C:
    lda #$00
@return:
    plp
    pld
    rts

; Saves the VRAM blocks the spell effect overwrites (Fx_QueueVramBlocks).
Fx_SaveVramBlocks:
    phd
    php
    rep #$20
    .a16
    .i16
    ldx #$0380
    jsr Fx_Alloc
    stx a:.loword(fxVramSave)
    ldy #$FC6A
    lda #$0006
    jsr Fx_QueueVramBlocks
    plp
    pld
    rts

; Restores the saved VRAM blocks.
Fx_RestoreVramBlocks:
    phd
    php
    rep #$20
    .a16
    ldx a:.loword(fxVramSave)
    .i16
    ldy #$FC7C
    lda #$0006
    jsr Fx_QueueVramBlocks
    plp
    pld
    rts

; Begins a spell effect: allocates the FxSpellEffect, records caster, position,
; flip bits and targets (Actor spellTargets).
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
    lda f:ram_7E0099
    and #$08
    sta a:FxSpellEffect::flags,x
    ply
    lda a:Actor::spellId,y
    cmp #$0C
    beq @loc_C13A44
    cmp #$0D
    beq @loc_C13A48
    cmp #$24
    beq @loc_C13A4C
    cmp #$25
    beq @loc_C13A50
    cmp #$10
    beq @loc_C13A54
    cmp #$1F
    beq @loc_C13A58
    cmp #$28
    beq @loc_C13A5C
    jsr Fx_Free
    ldx #$0000
    bra @return
@loc_C13A44:
    lda #$00
    bra @setKind
@loc_C13A48:
    lda #$01
    bra @setKind
@loc_C13A4C:
    lda #$02
    bra @setKind
@loc_C13A50:
    lda #$03
    bra @setKind
@loc_C13A54:
    lda #$04
    bra @setKind
@loc_C13A58:
    lda #$05
    bra @setKind
@loc_C13A5C:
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
    beq @loc_C13AAB
    ldy #$FFEC
@loc_C13AAB:
    bit #$0040
    beq @loc_C13ABA
    tya
    clc
    adc a:FxSpellEffect::posY,x
    sta a:FxSpellEffect::posY,x
    bra @return
@loc_C13ABA:
    tya
    clc
    adc a:FxSpellEffect::posX,x
    sta a:FxSpellEffect::posX,x
@return:
    plp
    pld
    rts

; Ends one round of a spell effect; repeats while repeat is non-zero.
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

; Runs the visual effect of a spell (far entry C1:0038, from C1:8CAD and
; C1:CAFD). Maps Actor spellId $0C/$0D/$24/$25/$10/$1F/$28 to kind 0-6, installs
; the NMI handler, runs the effect frame by frame until every step handler has
; returned 0, then restores everything. In: X = caster.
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

; Initialises the heap: clears the run map and reserves the engine's variables
; (7E:8200-8437) and the game's region 7E:9000-A25F.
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

; Allocates a run of blocks. In: A = size in bytes. Out: X = address, carry
; set on failure. Updates fxHeapFirstFree and fxHeapHighWater.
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
    bne @loc_C13C3F
    dec z:$06
    beq @loc_C13C4F
    bra @loc_C13C45
@loc_C13C3F:
    lda z:$02
    sta z:$06
    stx z:$04
@loc_C13C45:
    inx
    dec z:$01
    bne @scan
    ldx #$0000
    bra @return
@loc_C13C4F:
    lda #$F0
    sec
    sbc z:$01
    cmp a:.loword(fxHeapHighWater)
    beq @loc_C13C5E
    bcc @loc_C13C5E
    sta a:.loword(fxHeapHighWater)
@loc_C13C5E:
    rep #$20
    .a16
    lda z:$04
    cmp a:.loword(fxHeapFirstFree)
    bne @loc_C13C82
    clc
    adc z:$02
    tay
    sep #$20
    .a8
@loop:
    lda a:.loword(fxHeapRuns),y
    beq @loc_C13C7A
    iny
    dec z:$01
    bne @loop
    ldy #$0000
@loc_C13C7A:
    sty a:.loword(fxHeapFirstFree)
    rep #$20
    .a16
    lda z:$04
    dec a
@loc_C13C82:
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

; Frees the run of blocks at X.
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
    beq @loc_C13D1E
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
    beq @loc_C13D14
    bcc @loc_C13D14
    sta a:.loword(fxHeapRuns),x
    bra @loop2
@loc_C13D14:
    lda z:$01
    cmp a:.loword(fxHeapFirstFree)
    bcs @loc_C13D1E
    sta a:.loword(fxHeapFirstFree)
@loc_C13D1E:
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

; Allocates memory and fills it. In: X = size in bytes, A = fill byte.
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

; Frees memory allocated with Fx_Alloc.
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

; Initialises the sprite pool: 64 FxSprite and 16 groups of 4, plus a local
; OAM buffer.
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
    sta a:ram_7E0009,x
    asl a
    sta a:ram_7E000A,x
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

; Frees the sprite pool.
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

; Writes the active sprites to the OAM buffer in priority order, including the
; high-table bits unless fxNoOamHighWrites is set.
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
    bcc @loc_C13EE2
@hide:
    sep #$20
    .a8
    lda #$F0
    sta a:OamEntry::posY,x
    jmp @done
@loc_C13EE2:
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
    bne @loc_C13F6A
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
    beq @loc_C13F49
    asl a
    asl a
    asl z:$03
    asl z:$03
    bra @loop
@loc_C13F49:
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
@loc_C13F6A:
    pla
@done:
    pla
    pla
    pla
    plp
    pld
    rts

; Finds a free single sprite. Out: X = FxSprite or 0.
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
    beq @loc_C13FCC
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
    bne @loc_C13FA7
    lda a:FxSprite::priority,x
    cmp z:$01
    beq @loc_C13FCC
@loc_C13FA7:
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
    beq @loc_C13FCC
    dey
    bne @loop2
    ldx #$0000
@loc_C13FCC:
    pla
    plp
    pld
    rts

; Finds a free group of 4 sprites. Out: X = FxSpriteGroup or 0.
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
    beq @loc_C1402B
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
    bne @loc_C14006
    lda a:FxSpriteGroup::priority,x
    cmp z:$01
    beq @loc_C1402B
@loc_C14006:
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
    beq @loc_C1402B
    dey
    bne @loop2
    ldx #$0000
@loc_C1402B:
    pla
    plp
    pld
    rts

; Allocates a sprite (single or group). Out: X = FxSprite.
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
    beq @loc_C1405E
    lda z:$02
    jsr Fx_FindFreeSprite
    cpx #$0000
    beq @loc_C1408A
    lda #$01
    sta a:FxSprite::active,x
    lda z:$02
    sta a:FxSprite::priority,x
    bra @loc_C1408A
@loc_C1405E:
    lda z:$02
    jsr Fx_FindFreeSpriteGroup
    cpx #$0000
    beq @loc_C1408A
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
@loc_C1408A:
    plb
    pla
    pla
    plp
    pld
    rts

; Hides a sprite (moves it off screen).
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

; Marks a sprite entry free.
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

; Frees a sprite and, for the last sprite of a group, the group.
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
    beq @loc_C140FD
    jsr Fx_FreeSpriteEntry
    bra @loc_C14113
@loc_C140FD:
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
@loc_C14113:
    plb
    pla
    plp
    pld
    rts

; Draws the sprites: Fx_WriteSpriteToOam and Fx_QueueOamUpload.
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

; Queues an OAM DMA of the OAM buffer.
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

; Allocates the palette slot pool and marks every slot free (bit $8000).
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

; Frees the palette slot pool.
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

; Allocates a palette slot. Out: X = slot.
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
    bne @loc_C141DA
    clc
    txa
    adc #$0020
    tax
    dey
    bne @loop
    ldx #$0000
    bra @return
@loc_C141DA:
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

; Queues a CGRAM DMA of a palette slot.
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

; Queues a CGRAM read of a palette into its slot.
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
