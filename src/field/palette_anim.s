; field/palette_anim.s
; C2:BAD6-C2:BF1D  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export PaletteAnim_Update, PaletteAnim_Setup

; Steps the map palette animations on even frames: for each of the paletteAnimCount entries in
; paletteAnimEntries (16 bytes each), the delay byte (+2) counts down; below 0 it is reloaded from +3
; and PaletteAnim_StepEntry runs with A = the kind (+0). DB = $7E while it runs. RTL.
PaletteAnim_Update:
    sep #$30
    .a8
    .i8
    lda z:frameCounter
    lsr a
    bcs @done
    lda z:paletteAnimCount
    bne @start
@done:
    rtl
@start:
    sta z:paletteAnimLeft
    stz z:paletteAnimOffset
    phb
    lda #$7E
    pha
    plb
@nextEntry:
    sep #$30
    ldx z:paletteAnimOffset
    dec a:.loword(paletteAnimEntries+PaletteAnimEntry::delay),x
    bpl @advance
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::delayReload),x
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::delay),x
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::kind),x
    jsr PaletteAnim_StepEntry
    sep #$30
@advance:
    lda z:paletteAnimOffset
    clc
    adc #$10
    sta z:paletteAnimOffset
    dec z:paletteAnimLeft
    bne @nextEntry
    plb
    rtl

; Steps one palette animation entry. In: A = kind, X = entry offset, DB = $7E; +4 = palette row
; (byte offset), +6 = step, +8 = table / blend buffer address. Kind 0 / 1: rotates colours +10 .. +11 of
; the row up / down by one (+12 = count; 0 = nothing). 2: the same, +1 giving the way and flipping every
; +12 steps. 3 = 4: copies blend step +6 (15 colours from the buffer) to colours 1-15, +6 going 0-15
; and back (+1 = way). 5: colour 15 of the row from the table (bank $C8, step 0-14), step 15 restores it
; from bgPaletteCopy. 7: colours 1-15 from the table row of step 0-14, step 15 restores them; 6 and 8+:
; the same with steps 0-6 and 7. Width of A on return varies. RTS.
PaletteAnim_StepEntry:
    .a8
    cmp #$04
    bcs @kind4Up
    cmp #$03
    bne @notKind3
    lda #$04
    bra @kind4Up
@notKind3:
    cmp #$02
    bne @toRotate
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::direction),x
    tay
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::step),x
    inc a
    cmp a:.loword(paletteAnimEntries+PaletteAnimEntry::colourSpan),x
    bcc @storePingPongStep
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::direction),x
    eor #$01
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::direction),x
    lda #$00
@storePingPongStep:
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::step),x
    tya
@toRotate:
    jmp @rotate
@kind4Up:
    cmp #$05
    bne @notKind5
    inc a:.loword(paletteAnimEntries+PaletteAnimEntry::step),x
    rep #$30
    .a16
    .i16
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::rowOffset),x
    ora #$001E
    tay
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::step),x
    asl a
    and #$001E
    cmp #$001E
    bne @tableColour
    lda a:.loword(bgPaletteCopy),y
    sta a:bgPaletteShadow,y
    rts
@tableColour:
    clc
    adc a:.loword(paletteAnimEntries+PaletteAnimEntry::dataPtr),x
    phx
    tax
    lda f:^PaletteAnim_Data << 16,x
    sta a:bgPaletteShadow,y
    plx
    rts
@notKind5:
    .a8
    cmp #$04
    bne @notKind4
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::direction),x
    bne @fadeDown
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::step),x
    tay
    inc a
    cmp #$0F
    bcc @storeBlendStep
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::direction),x
    eor #$01
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::direction),x
    lda #$0F
    bra @storeBlendStep
@fadeDown:
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::step),x
    tay
    dec a
    bpl @storeBlendStep
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::direction),x
    eor #$01
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::direction),x
    lda #$00
@storeBlendStep:
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::step),x
    tya
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    rep #$30
    .a16
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::rowOffset),x
    inc a
    inc a
    ora #$0600
    tay
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::dataPtr),x
    clc
    adc f:RDMPYL
    phx
    tax
    lda #$001D
    mvn $7E0000,$7E0000
    plx
    sep #$30
    .a8
    .i8
    rts
@notKind4:
    cmp #$07
    bne @cycle8
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::step),x
    inc a
    cmp #$10
    bcc @storeKind7Step
    lda #$00
@storeKind7Step:
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::step),x
    cmp #$0F
    beq @restoreRow
@copyTableRow:
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    rep #$30
    .a16
    .i16
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::rowOffset),x
    inc a
    inc a
    ora #$0600
    tay
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::dataPtr),x
    clc
    adc f:RDMPYL
    phx
    tax
    lda #$001D
    mvn $C80000,$7E0000
    plx
    rts
@cycle8:
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::step),x
    inc a
    .a8
    cmp #$08
    bcc @storeCycle8Step
    lda #$00
@storeCycle8Step:
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::step),x
    cmp #$07
    bne @copyTableRow
@restoreRow:
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::rowOffset),x
    tay
    phx
    .i8
    ldx #$0F
    rep #$20
    .a16
@restoreLoop:
    lda a:.loword(bgPaletteCopy+2),y
    sta a:bgPaletteShadow+2,y
    iny
    iny
    dex
    bne @restoreLoop
    sep #$20
    .a8
    plx
    rts
@rotate:
    cmp #$01
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::colourSpan),x
    bne @haveCount
    rts
@haveCount:
    pha
    rep #$20
    .a16
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::firstColour),x
    sta z:rotateFirstColour
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::rowOffset),x
    plx
    rep #$10
    .i16
    bcs @rotateDown
    sep #$20
    .a8
    ora z:rotateLastColour
    rep #$20
    .a16
    tay
    lda a:bgPaletteShadow,y
    pha
@rotateUpLoop:
    lda a:bgPaletteShadow-2,y
    sta a:bgPaletteShadow,y
    dey
    dey
    dex
    bne @rotateUpLoop
    pla
    sta a:bgPaletteShadow,y
    rts
@rotateDown:
    sep #$20
    .a8
    ora z:rotateFirstColour
    rep #$20
    .a16
    tay
    lda a:bgPaletteShadow,y
    pha
@rotateDownLoop:
    lda a:bgPaletteShadow+2,y
    sta a:bgPaletteShadow,y
    iny
    iny
    dex
    bne @rotateDownLoop
    pla
    sta a:bgPaletteShadow,y
    rts

; Sets up the map's palette animations (Map_LoadHeader): paletteAnimCount = 0; when mapHeaderArg bit 7
; is set: copies bgPaletteShadow / spritePaletteShadow to bgPaletteCopy / spritePaletteCopy, blend
; buffers start at 7E:D300, and each entry byte of PaletteAnim_Entries from the offset of animation
; set n (mapHeaderArg & $7F; PaletteAnim_Offsets) up to that of n + 1 goes through
; PaletteAnim_SetupEntry into the next 16-byte paletteAnimEntries slot. DB = $7E while it runs. RTL.
PaletteAnim_Setup:
    sep #$30
    .a8
    .i8
    stz z:paletteAnimCount
    lda z:mapHeaderArg
    bmi @enabled
    rtl
@enabled:
    phb
    lda #$7E
    pha
    plb
    lda z:mapHeaderArg
    and #$7F
    tax
    rep #$20
    .a16
    ldy #$00
@copyPalettes:
    lda a:bgPaletteShadow,y
    sta a:.loword(bgPaletteCopy),y
    lda a:spritePaletteShadow,y
    sta a:.loword(spritePaletteCopy),y
    iny
    iny
    bne @copyPalettes
    sep #$20
    .a8
    lda f:PaletteAnim_Offsets+1,x
    sta z:paletteAnimEnd
    stz z:paletteAnimEnd+1
    lda f:PaletteAnim_Offsets,x
    tax
    rep #$20
    .a16
    lda #$D300
    sta z:blendBufferNext
    sep #$20
    .a8
    rep #$10
    .i16
@nextEntry:
    lda f:PaletteAnim_Entries,x
    jsr PaletteAnim_SetupEntry
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    tay
    sep #$20
    .a8
    inc z:paletteAnimCount
    inx
    cpx z:paletteAnimEnd
    bcc @nextEntry
    plb
    rtl

; Sets up one palette animation entry from the byte A (X = its index in PaletteAnim_Entries, Y = entry
; offset): bit 7 = a second byte follows (X + 1), times $1E = table row offset; bits 0-2 * 32 = palette row
; (+4); bits 3-4 = delay (+2, +3); bits 5-7 = kind (+0; bit 7 adds 4, so kinds 4-7 always have
; a table row); +8 = row offset + the table base (first word of PaletteAnim_Data; with bit 7 clear the multiplier still holds the previous product). Kinds 0-2:
; PaletteAnim_FindColourRange. 3 / 4: blend buffer (Palette_BuildBlendSteps for colours 1-15) toward the
; 15 words at 01:BEFD (kind 3; that address lies inside Map_TestTileShapeHorizontal) or the table row in
; bank $C8 (kind 4); +8 = the buffer, blendBufferNext + $1E0. Out: X one further when the second byte was read (PaletteAnim_Setup counts on it), Y kept. RTS.
PaletteAnim_SetupEntry:
    pha
    bpl @decode
    inx
    lda f:PaletteAnim_Entries,x
    sta f:WRMPYA
    .a8
    lda #$1E
    sta f:WRMPYB
@decode:
    pla
    pha
    and #$07
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::rowOffset),y
    lda #$00
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::rowOffset+1),y
    pla
    lsr a
    lsr a
    lsr a
    pha
    and #$03
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::delay),y
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::delayReload),y
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::step),y
    lda f:RDMPYL
    clc
    adc f:PaletteAnim_Data
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::dataPtr),y
    sep #$20
    .a8
    lda #$00
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::direction),y
    pla
    lsr a
    lsr a
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::kind),y
    cmp #$04
    beq @kind4Target
    cmp #$03
    beq @kind3Target
    bcs @done
    jmp PaletteAnim_FindColourRange
@done:
    rts
@kind3Target:
    phx
    phy
    rep #$20
    .a16
    lda #.loword(PaletteAnim_Kind3StrayTarget)
    sta z:blendTargetPtr
    lda #^PaletteAnim_Kind3StrayTarget
    sta z:blendTargetPtr+2
    bra @buildSteps
@kind4Target:
    phx
    phy
    rep #$20
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::dataPtr),y
    sta z:blendTargetPtr
    lda #$00C8
    sta z:blendTargetPtr+2
@buildSteps:
    ldx a:.loword(paletteAnimEntries+PaletteAnimEntry::rowOffset),y
    inx
    inx
    .i16
    ldy #$0000
@nextColour:
    lda [blendTargetPtr],y
    sta z:blendTargetColour
    lda a:bgPaletteShadow,x
    sta z:blendColour
    phy
    phx
    tya
    clc
    adc z:blendBufferNext
    sta z:blendOutPtr
    jsr Palette_BuildBlendSteps
    rep #$30
    plx
    ply
    inx
    inx
    iny
    iny
    cpy #$001E
    bcc @nextColour
    ply
    plx
    lda z:blendBufferNext
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::dataPtr),y
    clc
    adc #$01E0
    sta z:blendBufferNext
    rts

; Builds the 16 blend steps of one colour, a row apart ($1E bytes) from blendOutPtr: step f (0, $11 ..
; $FF) mixes each component as (target * (f + 1) + start * (255 - f)) / 256; step 0 = blendColour, last =
; blendTargetColour. A colour with bit 15 set is stored unchanged 16 times, but through (blendOutPtr),Y with Y not zeroed (the caller's colour offset): each copy lands that many bytes past its own slot. In: blendTargetColour,
; blendColour, blendOutPtr. Leaves 8-bit A/X/Y. RTS.
Palette_BuildBlendSteps:
    lda z:blendTargetColour
    asl a
    asl a
    asl a
    xba
    sep #$30
    .a8
    .i8
    and #$1F
    sta z:blendTargetGreen
    lda z:blendTargetColour
    and #$1F
    sta z:blendTargetRed
    lda z:blendTargetColour+1
    lsr a
    lsr a
    and #$1F
    sta z:blendTargetBlue
    rep #$20
    .a16
    lda z:blendColour
    asl a
    asl a
    asl a
    xba
    sep #$20
    .a8
    and #$1F
    sta z:blendStartGreen
    lda z:blendColour
    and #$1F
    sta z:blendStartRed
    lda z:blendColour+1
    lsr a
    lsr a
    and #$1F
    sta z:blendStartBlue
    lda #$00
    sta z:blendFraction
@nextStep:
    lda z:blendColour+1
    bpl @blendChannels
    jmp @storeStep
@blendChannels:
    ldx z:blendTargetRed
    lda z:blendFraction
    bne @interpolateRed
    ldx z:blendStartRed
    bra @storeRed
@interpolateRed:
    inc a
    beq @storeRed
    xba
    txa
    sta f:WRMPYA
    xba
    sta f:WRMPYB
    eor #$FF
    inc a
    tax
    ldy z:blendStartRed
    rep #$20
    .a16
    lda f:RDMPYL
    pha
    sep #$20
    .a8
    txa
    xba
    tya
    rep #$20
    .a16
    sta f:WRMPYA
    pla
    nop
    clc
    adc f:RDMPYL
    xba
    sep #$20
    .a8
    tax
@storeRed:
    stx z:blendColour
    ldx z:blendTargetBlue
    lda z:blendFraction
    bne @interpolateBlue
    ldx z:blendStartBlue
    bra @storeBlue
@interpolateBlue:
    inc a
    beq @storeBlue
    xba
    txa
    sta f:WRMPYA
    xba
    sta f:WRMPYB
    eor #$FF
    inc a
    tax
    ldy z:blendStartBlue
    rep #$20
    .a16
    lda f:RDMPYL
    pha
    sep #$20
    .a8
    txa
    xba
    tya
    rep #$20
    .a16
    sta f:WRMPYA
    pla
    nop
    nop
    clc
    adc f:RDMPYL
    xba
    sep #$20
    .a8
    tax
@storeBlue:
    stx z:blendColour+1
    ldx z:blendTargetGreen
    lda z:blendFraction
    bne @interpolateGreen
    ldx z:blendStartGreen
    bra @packColour
@interpolateGreen:
    inc a
    beq @packColour
    xba
    txa
    sta f:WRMPYA
    xba
    sta f:WRMPYB
    eor #$FF
    inc a
    tax
    ldy z:blendStartGreen
    rep #$20
    .a16
    lda f:RDMPYL
    pha
    sep #$20
    .a8
    txa
    xba
    tya
    rep #$20
    .a16
    sta f:WRMPYA
    pla
    nop
    clc
    adc f:RDMPYL
    xba
    sep #$20
    .a8
    tax
@packColour:
    txa
    asl a
    asl a
    asl a
    asl a
    rol z:blendColour+1
    asl a
    rol z:blendColour+1
    ora z:blendColour
    sta z:blendColour
    ldy #$00
@storeStep:
    rep #$20
    .a16
    lda z:blendColour
    sta (blendOutPtr),y
    lda z:blendOutPtr
    clc
    adc #$001E
    sta z:blendOutPtr
    sep #$20
    .a8
    lda z:blendFraction
    clc
    adc #$11
    sta z:blendFraction
    bcs @done
    jmp @nextStep
@done:
    rts

; Finds the colours a rotating entry works on: in colours 1-15 of the row (+4), the first with bit 15
; clear up to the one before the next with bit 15 set (else up to 15; no such colour = 1-15).
; In: Y = entry offset. Out: +10 / +11 = byte offsets of the first / last colour, +12 = last - first.
; X, Y preserved. 8-bit A. RTS.
PaletteAnim_FindColourRange:
    phx
    phy
    .a8
    lda #$00
    xba
    lda a:.loword(paletteAnimEntries+PaletteAnimEntry::rowOffset),y
    inc a
    inc a
    tax
    .i16
    ldy #$0001
@findFirst:
    lda a:bgPaletteShadow+1,x
    bpl @foundFirst
    inx
    inx
    iny
    cpy #$0010
    bcc @findFirst
    lda #$01
    xba
    lda #$03
    bra @storeRange
@foundFirst:
    tya
    xba
    inx
    inx
    iny
@findEnd:
    lda a:bgPaletteShadow+1,x
    bmi @storeRange
    inx
    inx
    iny
    cpy #$0010
    bcc @findEnd
@storeRange:
    tya
    dec a
    xba
    ply
    plx
    rep #$20
    .a16
    sta z:colourRangeFirst
    asl a
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::firstColour),y
    sep #$20
    .a8
    lda z:colourRangeEnd
    sec
    sbc z:colourRangeFirst
    sta a:.loword(paletteAnimEntries+PaletteAnimEntry::colourSpan),y
    rts
    .res 32, $00
