; fx/palette_layer.s
; C1:302E-C1:376A
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Fx_QueueVramBlocks, Fx_StartPaletteLayer, Fx_EndPaletteLayer, Fx_StepPaletteLayer

; Queues VRAM blocks as DMA descriptors from the 3-byte list at Y (bank of Fx_EffectData):
; byte 0 = VRAM word $7000 + 16 * n; byte 1 = source X + 32 * n in bank $7E, or $FF to clear
; the block (fixed source Fx_ZeroWord); byte 2 bits 0-6 = size in 32-byte units, bit 7 = read the
; block from VRAM into the source instead (dmap $81, bbad $39). In: A low byte = block count,
; X = source base, Y = list.
Fx_QueueVramBlocks:
@blocksLeft = $01
@sourceBase = $03                       ; X at entry
@enteredA = $05                         ; stack: A at entry, the copy the prologue pushed
@entry = $05                            ; offset of the current 3-byte list entry in Fx_EffectData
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
    stx z:@sourceBase
    and #$00FF
    sta z:@blocksLeft
    tya
    sec
    sbc #.loword(Fx_EffectData)
    tax
@nextBlock:
    stx z:@entry
    lda #FX_DMA_VRAM
    jsr Fx_AllocDmaDescriptor
    txy
    ldx z:@entry
    lda f:Fx_EffectData,x
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$7000
    sta a:FxDma::dest,y
    lda f:Fx_EffectData+1,x
    and #$00FF
    cmp #$00FF
    beq @clearBlock
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:@sourceBase
    sta a:FxDma::source,y
    sep #$20
    .a8
    lda f:Fx_EffectData+2,x
    and #$80
    beq @setSourceBank
    lda #$81
    sta a:FxDma::dmap,y
    lda #$39
    sta a:FxDma::bbad,y
@setSourceBank:
    lda #$7E
    sta a:FxDma::source+2,y
    rep #$20
    .a16
    bra @setSize
@clearBlock:
    lda #.loword(Fx_ZeroWord)
    sta a:FxDma::source,y
    sep #$20
    .a8
    lda #.bankbyte(Fx_ZeroWord)
    sta a:FxDma::source+2,y
    lda #$09
    sta a:FxDma::dmap,y
    rep #$20
    .a16
@setSize:
    lda f:Fx_EffectData+2,x
    and #$007F
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:FxDma::size,y
    tyx
    jsr Fx_SubmitDmaDescriptor
    ldx z:@entry
    inx
    inx
    inx
    dec z:@blocksLeft
    beq @done
    jmp @nextBlock
@done:
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Frees the palettes of the words at X whose bit is set in the mask (Fx_FreePalette) and clears
; those words. In: A low byte = mask (bit 0 = first word), X = word array.
Fx_FreePalettesByMask:
@mask = $01                             ; A low byte at entry, shifted right per word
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
    sta z:@mask
    phx
    dex
    dex
@nextBit:
    inx
    inx
    lsr z:@mask
    bcc @bitClear
    ldy a:$0000,x
    beq @nextBit
    phx
    tyx
    jsr Fx_FreePalette
    plx
    stz a:$0000,x
    stz a:$0001,x
    bra @nextBit
@bitClear:
    bne @nextBit
    plx
    pla
    plp
    pld
    rts

; Picks palettes for a set-up object target (actor = slot 0 target): allocates 8 palettes with
; Fx_AllocPalette(0) and 8 with (8), gives the layer the 9th (13th when the effect argument is
; $C0 or more), then the ones the object's 4 paletteRows bytes name, and frees the rest.
; The $20-byte candidate list itself (Fx_AllocFilled) is not freed.
; In: A = effect argument, X = FxPaletteLayer, Y = FxSpellEffect.
Fx_PickSetupObjPalettes:
@effectArg = $01                        ; A low byte at entry
@paletteLayer = $02                     ; X at entry
@spellEffect = $04                      ; Y at entry
@candidates = $06                       ; 16 palette slots allocated for the choice
@setupObject = $08                      ; record of the target, advanced by one per paletteRows byte
@itemsLeft = $0A                        ; count of the current loop
@enteredA = $0C                         ; stack: A at entry, the copy the prologue pushed
@paletteCursor = $0C                    ; next word of candidates, then of the layer's palettes
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    sta z:@effectArg
    stx z:@paletteLayer
    sty z:@spellEffect
    lda a:FxSpellEffect::slots+FxEffectSlot::target,y
    rep #$20
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #.loword(actors)
    sta z:@setupObject
    ldx #$0020
    lda #$0000
    jsr Fx_AllocFilled
    stx z:@candidates
    lda #$0008
    sta z:@itemsLeft
@allocLow:
    stx z:@paletteCursor
    lda #$0000
    jsr Fx_AllocPalette
    txa
    ldx z:@paletteCursor
    sta a:$0000,x
    inx
    inx
    dec z:@itemsLeft
    bne @allocLow
    lda #$0008
    sta z:@itemsLeft
@allocHigh:
    stx z:@paletteCursor
    lda #$0008
    jsr Fx_AllocPalette
    txa
    ldx z:@paletteCursor
    sta a:$0000,x
    inx
    inx
    dec z:@itemsLeft
    bne @allocHigh
    ldx z:@candidates
    ldy z:@paletteLayer
    lda z:@effectArg
    and #$00FF
    cmp #$00C0
    bcc @argBelowC0
    lda a:$0018,x
    sta a:FxPaletteLayer::palettes,y
    stz a:$0018,x
    bra @copyRows
@argBelowC0:
    lda a:$0010,x
    sta a:FxPaletteLayer::palettes,y
    stz a:$0010,x
@copyRows:
    iny
    iny
    sty z:@paletteCursor
    lda #$0004
    sta z:@itemsLeft
@nextRow:
    ldx z:@setupObject
    lda a:SetupObject::paletteRows,x
    inx
    stx z:@setupObject
    and #$00FF
    beq @skipRow
    asl a
    clc
    adc z:@candidates
    tax
    lda a:$0000,x
    beq @skipRow
    sta a:$0000,y
    iny
    iny
    stz a:$0000,x
@skipRow:
    dec z:@itemsLeft
    bne @nextRow
    ldy z:@candidates
    lda #$0010
    sta z:@itemsLeft
@freeUnused:
    ldx a:$0000,y
    beq @nextSlot
    phy
    jsr Fx_FreePalette
    ply
@nextSlot:
    iny
    iny
    dec z:@itemsLeft
    bne @freeUnused
    tsc
    clc
    adc #$000D
    tcs
    plp
    pld
    rts

; Picks palettes for any other target: allocates 8 palettes (Fx_AllocPalette(8)) into the layer;
; with an effect argument of $C0 or more frees slots 0 and 5-7 and moves slot 4 to 0 and 1-3 to
; 5-7; frees slots 1-4; then gives each target the palette of slot 4 + (target & 7) - 2 (moved up
; behind slot 0) and frees what is left of slots 4-7 (Fx_FreePalettesByMask).
; In: A = effect argument, X = FxPaletteLayer, Y = FxSpellEffect.
Fx_PickActorPalettes:
@effectArg = $01                        ; A low byte at entry
@paletteLayer = $02                     ; X at entry
@spellEffect = $04                      ; Y at entry
@paletteCursor = $06                    ; next word of the layer's palettes
@itemsLeft = $08                        ; count of the current loop
@effectSlot = $0A                       ; FxEffectSlot of the current target
@enteredA = $0A                         ; stack: A at entry, the copy the prologue pushed
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    stx z:@paletteLayer
    sty z:@spellEffect
    sta z:@effectArg
    rep #$20
    .a16
    lda #$0008
    sta z:@itemsLeft
@allocPalette:
    stx z:@paletteCursor
    lda #$0008
    jsr Fx_AllocPalette
    txa
    ldx z:@paletteCursor
    sta a:$0000,x
    inx
    inx
    dec z:@itemsLeft
    bne @allocPalette
    ldx z:@paletteLayer
    lda z:@effectArg
    and #$00FF
    cmp #$00C0
    bcc @freeSlots1To4
    lda #$00E1
    jsr Fx_FreePalettesByMask
    lda a:FxPaletteLayer::palettes+8,x
    sta a:FxPaletteLayer::palettes,x
    lda a:FxPaletteLayer::palettes+2,x
    sta a:FxPaletteLayer::palettes+10,x
    lda a:FxPaletteLayer::palettes+4,x
    sta a:FxPaletteLayer::palettes+12,x
    lda a:FxPaletteLayer::palettes+6,x
    sta a:FxPaletteLayer::palettes+14,x
    stz a:FxPaletteLayer::palettes+2,x
    stz a:FxPaletteLayer::palettes+4,x
    stz a:FxPaletteLayer::palettes+6,x
    stz a:FxPaletteLayer::palettes+8,x
@freeSlots1To4:
    lda #$001E
    jsr Fx_FreePalettesByMask
    ldy z:@paletteLayer
    iny
    iny
    ldx z:@spellEffect
    lda a:FxSpellEffect::targetCount,x
    and #$00FF
    sta z:@itemsLeft
@nextTarget:
    stx z:@effectSlot
    lda a:FxEffectSlot::target,x
    and #$0007
    dec a
    dec a
    asl a
    clc
    adc z:@paletteLayer
    tax
    lda a:$0008,x
    beq @skipTarget
    sta a:$0000,y
    stz a:$0008,x
    iny
    iny
@skipTarget:
    lda z:@effectSlot
    clc
    adc #$0008
    tax
    dec z:@itemsLeft
    bne @nextTarget
    ldx z:@paletteLayer
    lda #$00F0
    jsr Fx_FreePalettesByMask
    tsc
    clc
    adc #$000B
    tcs
    plp
    pld
    rts

; Picks the layer's palettes (Fx_PickSetupObjPalettes when slot 0's target has typeId $57-$7F,
; else Fx_PickActorPalettes), reads each of the 8 from CGRAM (Fx_ReadPaletteFromCgram), waits a
; frame and saves them (Fx_SavePalette). In: A = colour select, X = FxPaletteLayer,
; Y = FxSpellEffect. Out: X = layer.
Fx_CapturePalettes:
@effectArg = $01                        ; A low byte at entry, passed on to the pickers
@paletteLayer = $02                     ; X at entry
@spellEffect = $04                      ; Y at entry
@enteredA = $06                         ; stack: A at entry, the copy the prologue pushed
@palettesLeft = $06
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
    lda @enteredA,s
    sep #$20
    .a8
    stx z:@paletteLayer
    sty z:@spellEffect
    sta z:@effectArg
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
    cmp #AI_TYPE_FIRST_BOSS
    bcc @notSetupObject
    cmp #AI_TYPE_FIRST_CHARACTER
    bcs @notSetupObject
    lda z:@effectArg
    ldx z:@paletteLayer
    jsr Fx_PickSetupObjPalettes
    bra @readPalettes
@notSetupObject:
    lda z:@effectArg
    ldx z:@paletteLayer
    jsr Fx_PickActorPalettes
@readPalettes:
    ldy z:@paletteLayer
    lda #$08
    sta z:@palettesLeft
@loop1:
    ldx a:$0000,y
    beq @nextRead
    phy
    jsr Fx_ReadPaletteFromCgram
    ply
@nextRead:
    iny
    iny
    dec z:@palettesLeft
    bne @loop1
    jsr Fx_WaitFrame
    ldy z:@paletteLayer
    lda #$08
    sta z:@palettesLeft
@loop2:
    ldx a:$0000,y
    beq @nextSave
    phy
    jsr Fx_SavePalette
    ply
@nextSave:
    iny
    iny
    dec z:@palettesLeft
    bne @loop2
    ldx z:@paletteLayer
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
; (caster slot & 3) * 5 + 1 (+ $40 with FxSpellEffect flags bit 2); with colourMath (definition byte 11)
; and repeat 0 queues CGWSEL = 0, CGADSUB = colourMath & $C0 | 3, COLDATA = colourMath | $E0;
; captures the palettes (Fx_CapturePalettes); loads definition word 12 colours into each target's
; palette; stepKinds / palette and colour intervals / frameColours from definition bytes 6, 7, 10
; and word 8; loads the first colour frame into palette 0 at colour colourSelect & $F and uploads
; it; rotateTimer = 2 when word 12 is set. In: X = definition offset in Fx_EffectData,
; Y = FxSpellEffect. Out: X = layer.
Fx_StartPaletteLayer:
@colourSelect = $01
@paletteLayer = $03
@definition = $05                       ; X at entry: offset in Fx_EffectData
@spellEffect = $07                      ; Y at entry
@palettesLeft = $09
@targetColours = $0B                    ; definition word 12: colours loaded into each target's palette
@coldataValue = $0D
@cgadsubValue = $0E
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000E
    tcd
    tcs
    stx z:@definition
    sty z:@spellEffect
    lda a:FxSpellEffect::flags,y
    and #$0004
    asl a
    asl a
    asl a
    asl a
    sta z:@colourSelect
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
    adc z:@colourSelect
    sta z:@colourSelect
    lda #$0000
    .i16
    ldx #$0028
    jsr Fx_AllocFilled
    stx z:@paletteLayer
    ldx z:@definition
    ldy z:@paletteLayer
    sep #$20
    .a8
    lda f:Fx_EffectData+11,x
    sta a:FxPaletteLayer::colourMath,y
    beq @noColourMath
    and #$C0
    ora #$03
    sta z:@cgadsubValue
    lda a:FxPaletteLayer::colourMath,y
    ora #$E0
    sta z:@coldataValue
    ldx z:@spellEffect
    lda a:FxSpellEffect::repeat,x
    bne @noColourMath
    lda #<CGWSEL
    jsr Fx_NewRegisterWrite
    lda #$00
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
    lda #<CGADSUB
    jsr Fx_NewRegisterWrite
    lda z:@cgadsubValue
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
    lda #<COLDATA
    jsr Fx_NewRegisterWrite
    lda z:@coldataValue
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
@noColourMath:
    jsr Fx_WaitFrame
    rep #$20
    .a16
    ldy z:@spellEffect
    ldx z:@paletteLayer
    lda z:@colourSelect
    jsr Fx_CapturePalettes
    ldx z:@definition
    lda f:Fx_EffectData+12,x
    sta z:@targetColours
    ldx z:@spellEffect
    lda a:FxSpellEffect::targetCount,x
    and #$00FF
    sta z:@palettesLeft
    ldy z:@paletteLayer
@loop:
    iny
    iny
    ldx a:$0000,y
    beq @setTimers
    phy
    ldy z:@targetColours
    beq @nextPalette
    lda #$C81E
    jsr Fx_LoadColours
@nextPalette:
    ply
    dec z:@palettesLeft
    bne @loop
@setTimers:
    ldy z:@paletteLayer
    ldx z:@definition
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
    lda z:@colourSelect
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
    ldy z:@paletteLayer
    ldx a:FxPaletteLayer::palettes,y
    jsr Fx_UploadPalette
    ldx z:@paletteLayer
    ldy z:@targetColours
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
@palettesLeft = $01
@paletteCursor = $02
@paletteLayer = $04                     ; X at entry
@spellEffect = $06                      ; Y at entry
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
    stx z:@paletteLayer
    sty z:@spellEffect
    txy
    lda #$04
    sta z:@palettesLeft
@loop:
    sty z:@paletteCursor
    ldx a:$0000,y
    beq @restoreColourMath
    jsr Fx_RestorePalette
    ldy z:@paletteCursor
    ldx a:$0000,y
    jsr Fx_UploadPalette
    ldy z:@paletteCursor
    iny
    iny
    dec z:@palettesLeft
    bne @loop
@restoreColourMath:
    ldx z:@paletteLayer
    lda a:FxPaletteLayer::colourMath,x
    beq @freeLayer
    ldx z:@spellEffect
    lda a:FxSpellEffect::repeat,x
    bne @freeLayer
    lda #<CGWSEL
    jsr Fx_NewRegisterWrite
    lda #$02
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
    lda #<CGADSUB
    jsr Fx_NewRegisterWrite
    lda f:cgadsubShadow
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
    lda #<COLDATA
    jsr Fx_NewRegisterWrite
    lda #$E0
    sta a:FxRegWrite::value,x
    jsr Fx_SubmitRegisterWrite
@freeLayer:
    jsr Fx_WaitFrame
    lda #$FF
    ldx z:@paletteLayer
    jsr Fx_FreePalettesByMask
    ldx z:@paletteLayer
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
@paletteLayer = $01                     ; Y at entry
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sty z:@paletteLayer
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
    ldy z:@paletteLayer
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
@paletteLayer = $01                     ; Y at entry
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sty z:@paletteLayer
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
    ldy z:@paletteLayer
    ldx a:FxPaletteLayer::palettes,y
    jsr Fx_UploadPalette
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Palette step: rotates the caster's 5 colours of palette 0 one place (Fx_RotateColoursForward,
; first = colourSelect unmasked, last = (colourSelect & $F) + 4, so nothing moves when colourSelect
; has its $40 bit) and uploads palette 0. In: Y = FxPaletteLayer.
Fx_StepRotatePalette:
@paletteLayer = $01                     ; Y at entry
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    sty z:@paletteLayer
    lda a:FxPaletteLayer::colourSelect,y
    and #$0F
    clc
    adc #$04
    xba
    lda a:FxPaletteLayer::colourSelect,y
    ldx a:FxPaletteLayer::palettes,y
    jsr Fx_RotateColoursForward
    ldy z:@paletteLayer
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
@paletteLayer = $01                     ; Y at entry
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    sty z:@paletteLayer
    lda #<COLDATA
    jsr Fx_NewRegisterWrite
    ldy z:@paletteLayer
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
    lda #<COLDATA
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
    lda #<COLDATA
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
    lda #<COLDATA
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
    lda #<COLDATA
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
    lda #<COLDATA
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
    lda #<COLDATA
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
@palettesLeft = $01
@paletteCursor = $03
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
    sta z:@palettesLeft
@nextPalette:
    iny
    iny
    sty z:@paletteCursor
    ldx a:$0000,y
    beq @return
    lda #$0F01
    jsr Fx_RotateColoursForward
    ldy z:@paletteCursor
    ldx a:$0000,y
    jsr Fx_UploadPalette
    ldy z:@paletteCursor
    dec z:@palettesLeft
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
; Out: A low byte = the high byte of the layer address, not 0: the two 8-bit PLAs that drop the
; saved X run after the LDA #0. It is never $FF, so Fx_RunSpellEffect still ends the round when
; the other slots return 0. A timer that starts at 0 first runs out after 65,536 frames.
Fx_StepPaletteLayer:
@paletteLayer = $01                     ; X at entry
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
    stx z:@paletteLayer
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
    ldx z:@paletteLayer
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
    ldx z:@paletteLayer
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
