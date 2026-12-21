; field/screen_effects.s
; C2:C757-C2:D077  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Entity_CheckFlagCondition, Field_RunDialogueFrame, Palette_SwapFadeCopy, Palette_SaveForFade
.export Palette_StepTint, IrisEffect_Run, SplitScreen_Setup, Field_FlashMarkerTiles

; Tests an entity's flag condition: eventFlags byte (entityTable record +8) between the high nibble (min)
; and the low nibble (max) of record +9, inclusive. In: Y = entityTable offset, DB = $7E.
; Out: carry set = true. X preserved. RTL.
Entity_CheckFlagCondition:
    sep #$20
    .a8
    lda #$00
    xba
    lda a:.loword(entityTable+EntityRecord::flagIndex),y
    phx
    tax
    lda a:.loword(eventFlags),x
    plx
    sta z:condFlagValue
    lda a:.loword(entityTable+EntityRecord::flagRange),y
    pha
    and #$0F
    sta z:condFlagMax
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:condFlagMin
    lda z:condFlagValue
    cmp z:condFlagMin
    bcc @false
    cmp z:condFlagMax
    beq @true
    bcs @false
@true:
    sec
    rtl
@false:
    clc
    rtl

; Per-frame dialogue call (Field_RunFrame): no text (textBusy = 0): Stub_BattleMsg_Update when no event
; runs; text: Stub_Dialogue_Update with X = eventTriggerActor (DB kept), then textBusy = 0 when
; dialogueRequests bit 0 is clear. RTL.
Field_RunDialogueFrame:
    sep #$20
    .a8
    rep #$10
    .i16
    lda z:textBusy
    bne @textActive
    lda z:eventState
    bne @return
    jsl Stub_BattleMsg_Update
@return:
    rtl
@textActive:
    ldx z:eventTriggerActor
    phb
    jsl Stub_Dialogue_Update
    plb
    rep #$20
    .a16
    lda a:lastDoor
    bne @checkRequest                   ; original: branch to the next instruction
@checkRequest:
    sep #$20
    .a8
    lda a:dialogueRequests
    lsr a
    bcc @clearTextBusy
    rtl
@clearTextBusy:
    stz z:textBusy
    rtl

; Sets DMA channels 3 and 2 for the split-screen HDMA (not enabled here): channel 3 indirect, two
; registers WH0 / WH1, table splitWindowHdma (data bank $7E); channel 2 direct to BGMODE, table
; splitBgModeHdma. 16-bit A. RTS.
SplitScreen_SetupDma:
    rep #$20
    .a16
    lda #DMAP_2REGS|DMAP_INDIRECT | (<WH0 << 8)
    sta a:DMAP3
    lda #.loword(splitWindowHdma)
    sta a:A1TL3
    lda #$007E
    sta a:A1B3
    xba
    sta a:DASH3
    lda #DMAP_1REG | (<BGMODE << 8)
    sta a:DMAP2
    lda #.loword(splitBgModeHdma)
    sta a:A1TL2
    lda #$007E
    sta a:A1B2
    rts

; Swaps the $200 bytes of bgPaletteShadow / spritePaletteShadow (all 256 colours) with tintedPalette while
; paletteAltSource is set (Field_RunRingMenu, before and after the menu). DB = $7E while it runs;
; Y preserved. Leaves 8-bit A; 16-bit X/Y after a swap (index width untouched when paletteAltSource = 0). RTL.
Palette_SwapFadeCopy:
    sep #$20
    .a8
    lda z:paletteAltSource
    bne @swap
    rtl
@swap:
    phb
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    phy
    ldy #$01FE
@swapLoop:
    lda a:.loword(tintedPalette),y
    pha
    lda a:bgPaletteShadow,y
    sta a:.loword(tintedPalette),y
    pla
    sta a:bgPaletteShadow,y
    dey
    dey
    bpl @swapLoop
    ply
    sep #$20
    .a8
    plb
    rtl

; Copies all 256 colours (bgPaletteShadow / spritePaletteShadow, $200 bytes) to tintedPalette for
; Event_OpScreenEffect, then sets bgPaletteShadow colour 16 = colour 0. Needs DB = $7E.
; Leaves 8-bit A/X/Y. RTL.
Palette_SaveForFade:
    rep #$10
    .i16
    ldx #$01FE
    rep #$20
    .a16
@copyLoop:
    lda a:bgPaletteShadow,x
    sta a:.loword(tintedPalette),x
    dex
    dex
    bpl @copyLoop
    lda a:bgPaletteShadow
    sta a:bgPaletteShadow+32
    sep #$30
    .a8
    .i8
    rtl

; Field phase task: builds tintedPalette = bgPaletteShadow + tintColour (or minus, when
; fadeTargetColour bit 15) for colours 16-127 (16-255 when paletteAltSource bit 6); colours
; 1-15 are copied untinted and colour 0 takes tinted colour 16. Steps tintColour toward
; fadeTargetColour; with paletteAltSource bit 7 it steps back to 0 and clears paletteAltSource there. Leaves 16-bit X/Y; A 8-bit, but 16-bit from the step-back path. RTL.
Palette_StepTint:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$10
    .i16
    ldx #$01FE
    bit z:paletteAltSource
    bvs @computeTint
    ldx #$00FE
@computeTint:
    rep #$20
    .a16
    lda a:tintColour
    and #$001F
    sta z:tintRed
    lda a:tintColour
    and #$03E0
    sta z:tintGreen
    lda a:tintColour
    and #$7C00
    sta z:tintBlue
    lda a:fadeTargetColour
    bpl @addLoop
    brl @subtractLoop
@addLoop:
    lda a:bgPaletteShadow,x
    pha
    sep #$20
    .a8
    and #$1F
    clc
    adc z:tintRed
    cmp #$20
    bcc @redClamped
    lda #$1F
@redClamped:
    xba
    and #$7C
    clc
    adc z:tintBlue+1
    bpl @blueClamped
    lda #$7C
@blueClamped:
    xba
    rep #$20
    .a16
    sta z:tintRedBlue
    pla
    and #$03E0
    clc
    adc z:tintGreen
    cmp #$0400
    bcc @greenClamped
    lda #$03E0
@greenClamped:
    ora z:tintRedBlue
    sta a:.loword(tintedPalette),x
    dex
    dex
    cpx #$0020
    bcs @addLoop
    bra @copyLowColours
@subtractLoop:
    lda a:bgPaletteShadow,x
    pha
    sep #$20
    .a8
    and #$1F
    sec
    sbc z:tintRed
    bpl @redFloored
    lda #$00
@redFloored:
    xba
    and #$7C
    sec
    sbc z:tintBlue+1
    bpl @blueFloored
    lda #$00
@blueFloored:
    xba
    rep #$20
    .a16
    sta z:tintRedBlue
    pla
    and #$03E0
    sec
    sbc z:tintGreen
    bpl @greenFloored
    lda #$0000
@greenFloored:
    ora z:tintRedBlue
    sta a:.loword(tintedPalette),x
    dex
    dex
    cpx #$0020
    bcs @subtractLoop
@copyLowColours:
    lda a:bgPaletteShadow,x
    sta a:.loword(tintedPalette),x
    dex
    dex
    bne @copyLowColours
    lda a:.loword(tintedPalette+32)
    sta a:.loword(tintedPalette)
    sep #$20
    .a8
    bit z:paletteAltSource
    bmi @fadeBack
    rep #$20
    .a16
    lda a:fadeTargetColour
    and #$03E0
    beq @stepRed
    sta z:tintTargetPart
    lda a:tintColour
    and #$03E0
    cmp z:tintTargetPart
    beq @stepRed
    lda a:tintColour
    clc
    adc #$0020
    sta a:tintColour
@stepRed:
    sep #$20
    .a8
    lda a:fadeTargetColour
    and #$1F
    beq @stepBlue
    sta z:tintTargetPart
    lda a:tintColour
    and #$1F
    cmp z:tintTargetPart
    beq @stepBlue
    lda a:tintColour
    inc a
    sta a:tintColour
@stepBlue:
    lda a:fadeTargetColour+1
    and #$7C
    beq @return
    sta z:tintTargetPart
    lda a:tintColour+1
    and #$7C
    cmp z:tintTargetPart
    beq @return
    lda a:tintColour+1
    clc
    adc #$04
    sta a:tintColour+1
@return:
    plb
    rtl
@fadeBack:
    sep #$20
    lda a:tintColour
    ora a:tintColour+1
    bne @lowerRed
    stz z:paletteAltSource
@lowerRed:
    lda a:tintColour
    and #$1F
    beq @lowerBlue
    lda a:tintColour
    dec a
    sta a:tintColour
@lowerBlue:
    lda a:tintColour+1
    and #$7C
    beq @lowerGreen
    lda a:tintColour+1
    sec
    sbc #$04
    sta a:tintColour+1
@lowerGreen:
    rep #$20
    .a16
    lda a:tintColour
    and #$03E0
    beq @fadeBackDone
    lda a:tintColour
    sec
    sbc #$0020
    sta a:tintColour
@fadeBackDone:
    plb
    rtl

; Circle window effect around character 0 with 20 sparkle sprites (Event_OpIncFlag):
; the circle grows to full size and shrinks again, then the window is switched off. RTL.
IrisEffect_Run:
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    jsr IrisEffect_InitHdma
    jsr IrisEffect_Init
    jsr IrisEffect_BuildCircleTable
    jsr IrisEffect_Animate
    plb
    rtl

; Runs the iris frames: irisRadius 0 to 255 one IrisEffect_Step each, then dec irisShrinking (bit 7 set
; when it held 0; the byte is not cleared first) and back
; down to 0; then IrisEffect_HideSparkles, hdmaenShadow = 0, WOBJSEL = 0, TM / CGADSUB from tmShadow /
; cgadsubShadow, CGWSEL = 2, COLDATA = $E0. Leaves 8-bit A. RTS.
IrisEffect_Animate:
    rep #$30
    .a16
    .i16
    stz z:irisRadius
@growLoop:
    jsr IrisEffect_Step
    sep #$20
    .a8
    lda z:irisRadius
    clc
    adc #$01
    bcs @shrink
    sta z:irisRadius
    bra @growLoop
@shrink:
    dec z:irisShrinking
@shrinkLoop:
    jsr IrisEffect_Step
    sep #$20
    lda z:irisRadius
    sec
    sbc #$01
    bcc @finish
    sta z:irisRadius
    bra @shrinkLoop
@finish:
    jsr IrisEffect_HideSparkles
    sep #$20
    stz z:hdmaenShadow
    lda #$00
    sta f:WOBJSEL
    lda z:tmShadow
    sta f:TM
    lda #CGWSEL_SUBSCREEN
    sta f:CGWSEL
    lda z:cgadsubShadow
    sta f:CGADSUB
    lda #COLDATA_RED|COLDATA_GREEN|COLDATA_BLUE
    sta f:COLDATA
    rts

; One frame: window table, hide sparkles, draw sparkles.
IrisEffect_Step:
    jsr IrisEffect_BuildWindowTable
    jsr IrisEffect_HideSparkles
    brl IrisEffect_DrawSparkles

; Builds one iris frame: row half widths = irisCircleTable scaled by irisRadius (rows stepped by $FF00 /
; radius, odd rows averaged, rows past the edge 0) into irisRowHalfWidths, then the window edges
; (irisCenterX -+ half width, clamped; an empty row gets left > right) for 224 rows mirrored about
; irisCenterY into irisWindowBuffer. hdmaenShadow = 4, waits for the NMI (nmiRequest = $0C), then COLDATA
; = radius / 8 | $E0, WOBJSEL = $30, CGWSEL = $20, TM = $13, CGADSUB = $33 and the buffer is copied to
; irisWindowTable ($1C0 bytes). Leaves 16-bit A/X. RTS.
IrisEffect_BuildWindowTable:
    sep #$30
    .a8
    .i8
    lda #$00
    sta f:WRDIVL
    lda #$FF
    sta f:WRDIVH
    lda z:irisRadius
    bne @divide
    lda #$01
@divide:
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda f:RDDIVL
    sta z:irisRowFraction
    sta z:irisStepFraction
    lda f:RDDIVH
    sta z:irisStepWhole
    stz z:irisStepWholeHigh
    lda z:irisRadius
    sta f:WRMPYA
    ldx #$00
    txy
    lda a:.loword(irisCircleTable),y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta a:.loword(irisRowHalfWidths),x
    inx
    inx
    ldy z:irisStepWhole
    rep #$10
    .i16
    lda #$00
    xba
@rowLoop:
    lda a:.loword(irisCircleTable),y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta a:.loword(irisRowHalfWidths),x
    clc
    adc a:.loword(irisRowHalfWidths-2),x
    ror a
    sta a:.loword(irisRowHalfWidths-1),x
    inx
    inx
    cpx #$00E0
    bcs @mirror
    lda z:irisRowFraction
    clc
    adc z:irisStepFraction
    sta z:irisRowFraction
    tya
    adc z:irisStepWhole
    bcs @pastEdge
    tay
    bra @rowLoop
@pastEdge:
    dex
@clearRowLoop:
    stz a:.loword(irisRowHalfWidths),x
    inx
    cpx #$00E0
    bcc @clearRowLoop
@mirror:
    rep #$30
    .a16
    lda z:irisCenterY
    and #$00FF
    asl a
    tay
    ldx #$0000
    phy
    sep #$20
    .a8
@upperLoop:
    lda z:irisCenterX
    sec
    sbc a:.loword(irisRowHalfWidths),x
    bcs @storeLeft
    lda #$00
@storeLeft:
    sta a:.loword(irisWindowBuffer),y
    cmp z:irisCenterX
    bne @rightEdge
    dec a
    bra @storeRight
@rightEdge:
    lda z:irisCenterX
    clc
    adc a:.loword(irisRowHalfWidths),x
    bcc @storeRight
    lda #$FF
@storeRight:
    sta a:.loword(irisWindowBuffer+1),y
    inx
    dey
    dey
    bpl @upperLoop
    ply
    lda #$E0
    sec
    sbc z:irisCenterY
    sta z:irisRowsLeft
    ldx #$0000
@lowerLoop:
    lda z:irisCenterX
    sec
    sbc a:.loword(irisRowHalfWidths),x
    bcs @storeLeftLower
    lda #$00
@storeLeftLower:
    sta a:.loword(irisWindowBuffer),y
    cmp z:irisCenterX
    bne @rightEdgeLower
    dec a
    bra @storeRightLower
@rightEdgeLower:
    lda z:irisCenterX
    clc
    adc a:.loword(irisRowHalfWidths),x
    bcc @storeRightLower
    lda #$FF
@storeRightLower:
    sta a:.loword(irisWindowBuffer+1),y
    iny
    iny
    inx
    dec z:irisRowsLeft
    bne @lowerLoop
    lda #DMA_CH2
    sta z:hdmaenShadow
    lda z:irisRadius
    lsr a
    lsr a
    lsr a
    ora #$E0
    pha
    lda #NMI_REQUEST_PALETTE|NMI_REQUEST_OAM
    sta z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    pla
    sta f:COLDATA
    lda #$30
    sta f:WOBJSEL
    lda #CGWSEL_MATH_OUTSIDE_WINDOW
    sta f:CGWSEL
    lda #LAYER_BG1|LAYER_BG2|LAYER_OBJ
    sta f:TM
    lda #LAYER_BG1|LAYER_BG2|LAYER_OBJ|CGADSUB_BACKDROP
    sta f:CGADSUB
    ldx #$0000
    rep #$20
    .a16
@copyLoop:
    lda a:.loword(irisWindowBuffer),x
    sta a:.loword(irisWindowTable),x
    inx
    inx
    cpx #$01C0
    bcc @copyLoop
    rts

; Sets HDMA channel 2 for the iris (indirect, two registers WH0 / WH1, data bank $7E): irisHdmaTable =
; 127 lines from irisWindowTable, 96 lines from irisWindowTable + $FE, end. Centre: irisCenterX =
; character 0's screenX, irisCenterY = its screenY - height - (typeRecord+4 & $7F). Needs DB = $7E.
; Leaves 8-bit A. RTS.
IrisEffect_InitHdma:
    rep #$20
    .a16
    lda #DMAP_2REGS|DMAP_INDIRECT | (<WH0 << 8)
    sta f:DMAP2
    lda #.loword(irisHdmaTable)
    sta f:A1TL2
    lda #$007E
    sta f:A1B2
    lda #$7E00
    sta f:DASH2
    lda #.loword(irisWindowTable)
    sta a:.loword(irisHdmaTable+1)
    lda #.loword(irisWindowTable+$FE)
    sta a:.loword(irisHdmaTable+4)
    lda #$0000
    sta a:.loword(irisHdmaTable+6)
    lda a:.loword(actors+Actor::screenX)
    sta z:irisCenterX
    lda a:.loword(actors+Actor::typeRecord+4)
    and #$007F
    clc
    adc a:.loword(actors+Actor::height)
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::screenY)
    sep #$20
    .a8
    sta z:irisCenterY
    lda #$FF
    sta a:.loword(irisHdmaTable)
    lda #$E0
    sta a:.loword(irisHdmaTable+3)
    rts

; Builds irisCircleTable, the half width of a radius-255 circle at each height: for 256 angles,
; table[sine * 255 / 256] = cosine * 255 / 256 (SineQuarterTable; 1.0 becomes $FF); then zero entries of the
; first $D0 take the value before them. Needs DB = $7E. Leaves 8-bit A, 16-bit X/Y. RTS.
IrisEffect_BuildCircleTable:
    rep #$30
    .a16
    .i16
    ldy #$0000
@angleLoop:
    rep #$20
    tyx
    lda f:SineQuarterTable,x
    sta z:circleSine
    tya
    eor #$01FE
    inc a
    inc a
    tax
    lda f:SineQuarterTable,x
    sta z:circleCosine
    sep #$20
    .a8
    lda #$FF
    sta f:WRMPYA
    lda z:circleSine+1
    beq @scaleSine
    lda #$FF
    bra @storeSine
@scaleSine:
    lda z:circleSine
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
@storeSine:
    sta z:circleSine
    lda z:circleCosine+1
    beq @scaleCosine
    lda #$FF
    bra @storeCosine
@scaleCosine:
    lda z:circleCosine
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
@storeCosine:
    sta z:circleCosine
    lda #$00
    xba
    lda z:circleSine
    tax
    lda z:circleCosine
    sta a:.loword(irisCircleTable),x
    iny
    iny
    cpy #$0200
    bcc @angleLoop
    ldx #$0000
    ldy #$00D0
    lda #$FF
    sta z:circleFillValue
@fillLoop:
    lda a:.loword(irisCircleTable),x
    bne @keepValue
    lda z:circleFillValue
    sta a:.loword(irisCircleTable),x
@keepValue:
    sta z:circleFillValue
    inx
    dey
    bne @fillLoop
    rts

; Draws the 20 sparkles (IrisEffect_DrawSparkle for the 8-byte records 0-$98 of irisSparkles) from
; sprite 64 on (sparkleOamIndex = 0). RTS.
IrisEffect_DrawSparkles:
    rep #$10
    .i16
    ldy #$0000
    sty z:sparkleOamIndex
@sparkleLoop:
    jsr IrisEffect_DrawSparkle
    rep #$20
    .a16
    tya
    clc
    adc #$0008
    tay
    cpy #$00A0
    bcc @sparkleLoop
    rts

; Draws iris sparkle Y: every 4th radius step its tile cycles (animCounter += $55); pulsePhase +=
; pulseSpeed, and each wrap flips angle bit 3 and radius bit 4 and restarts the phase at 0 (while
; shrinking below irisRadius $80 radius then = $FF, pulseSpeed 0, phase $FF: it stops). Position =
; radius scaled by the pulse ($100 - sine of (255 - phase)) times the sine / cosine of the angle (x / y),
; mirrored into its quadrant, around irisCenterX / Y - 4; on screen it goes
; to oamBuffer + $100 + sparkleOamIndex (then + 4). Leaves 16-bit A. RTS.
IrisEffect_DrawSparkle:
    sep #$20
    .a8
    lda z:irisRadius
    bit #$03
    bne @pulse
    tya
    lda a:.loword(irisSparkles+IrisSparkle::animCounter),y
    clc
    adc #$55
    sta a:.loword(irisSparkles+IrisSparkle::animCounter),y
    and #$03
    asl a
    ora #$20
    sta a:.loword(irisSparkles+IrisSparkle::oamTileAttr),y
@pulse:
    lda a:.loword(irisSparkles+IrisSparkle::pulsePhase),y
    clc
    adc a:.loword(irisSparkles+IrisSparkle::pulseSpeed),y
    bcc @storePhase
    lda a:.loword(irisSparkles+IrisSparkle::angle),y
    eor #$08
    sta a:.loword(irisSparkles+IrisSparkle::angle),y
    lda a:.loword(irisSparkles+IrisSparkle::radius),y
    eor #$10
    sta a:.loword(irisSparkles+IrisSparkle::radius),y
    lda #$00
    bit z:irisShrinking
    bpl @storePhase
    bit z:irisRadius
    bmi @storePhase
    sta a:.loword(irisSparkles+IrisSparkle::pulseSpeed),y
    lda #$FF
    sta a:.loword(irisSparkles+IrisSparkle::radius),y
@storePhase:
    sta a:.loword(irisSparkles+IrisSparkle::pulsePhase),y
    rep #$20
    .a16
    and #$00FF
    eor #$00FF
    asl a
    tax
    lda #$0100
    sec
    sbc f:SineQuarterTable,x
    cmp #$0100
    sep #$20
    .a8
    bcc @scaleRadius
    lda a:.loword(irisSparkles+IrisSparkle::radius),y
    bra @storeRadius
@scaleRadius:
    sta f:WRMPYA
    lda a:.loword(irisSparkles+IrisSparkle::radius),y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
@storeRadius:
    sta z:sparkleRadius
    lda a:.loword(irisSparkles+IrisSparkle::angle),y
    and #$40
    cmp #$40
    rep #$20
    .a16
    lda a:.loword(irisSparkles+IrisSparkle::angle),y
    and #$003F
    bcc @haveQuarterAngle
    eor #$003F
@haveQuarterAngle:
    asl a
    asl a
    asl a
    tax
    lda f:SineQuarterTable,x
    cmp #$0100
    bcc @storeX
    lda #$00FF
@storeX:
    sta z:sparkleX
    txa
    eor #$01FE
    inc a
    inc a
    tax
    lda f:SineQuarterTable,x
    cmp #$0100
    bcc @storeY
    lda #$00FF
@storeY:
    sta z:sparkleY
    sep #$20
    .a8
    lda z:sparkleRadius
    sta f:WRMPYA
    lda z:sparkleX
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta z:sparkleX
    lda z:sparkleY
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta z:sparkleY
    lda a:.loword(irisSparkles+IrisSparkle::angle),y
    bmi @leftHalf
    cmp #$40
    bcc @position
    lda z:sparkleY
    eor #$FF
    sta z:sparkleY
    lda z:sparkleY+1
    eor #$FF
    sta z:sparkleY+1
    bra @position
@leftHalf:
    cmp #$C0
    bcs @negateX
    lda z:sparkleY
    eor #$FF
    sta z:sparkleY
    lda z:sparkleY+1
    eor #$FF
    sta z:sparkleY+1
@negateX:
    lda z:sparkleX
    eor #$FF
    sta z:sparkleX
    lda z:sparkleX+1
    eor #$FF
    sta z:sparkleX+1
@position:
    rep #$20
    .a16
    lda z:irisCenterX
    and #$00FF
    sec
    sbc #$0004
    clc
    adc z:sparkleX
    cmp #$0100
    bcs @offScreen
    sta z:sparkleX
    lda z:irisCenterY
    sec
    sbc #$0004
    and #$00FF
    clc
    adc z:sparkleY
    cmp #$0100
    bcc @addSprite
@offScreen:
    rts
@addSprite:
    sta z:sparkleX+1
    ldx z:sparkleOamIndex
    lda z:sparkleX
    sta a:oamBuffer+$100+OamEntry::posX,x
    lda a:.loword(irisSparkles+IrisSparkle::oamTileAttr),y
    sta a:oamBuffer+$100+OamEntry::tile,x
    inx
    inx
    inx
    inx
    stx z:sparkleOamIndex
    rts

; Hides sprites 64-83 (the 20 sparkles: y = $E0 in oamBuffer + $100). Leaves 16-bit A/X/Y. RTS.
IrisEffect_HideSparkles:
    rep #$30
    .a16
    .i16
    ldx #$004C
    lda #$E0FF
@hideLoop:
    sta a:oamBuffer+$100+OamEntry::posX,x
    dex
    dex
    dex
    dex
    bpl @hideLoop
    rts

; Sparkle graphics and records.
IrisEffect_Init:
    rep #$10
    .i16
    jsr IrisEffect_LoadSparkleGraphics
    jsr IrisEffect_InitSparkles
    rts

; Loads the sparkle graphics: effectActor = $0200 (character 1's slot) with effectColorSet = $83 for
; Effect_LoadCommonTilesFar; copies sprite colours 70-74 (spritePaletteShadow +$8C..+$95) to the same
; place in tintedPalette; then with DB = $00, after one NMI wait, DMAs to VRAM word $7200 four tiles
; from 7E:39E0 on, each followed by the first 32 bytes of blankTileBlock (channels 7 / 6), and to $7300 eight
; copies of blankTileBlock. In: 16-bit X/Y. DB restored. RTS.
IrisEffect_LoadSparkleGraphics:
    .i16
    ldy #$0200
    sty z:effectActor
    sep #$20
    .a8
    lda #$83
    sta a:.loword(actors+Actor::effectColorSet),y
    jsl Effect_LoadCommonTilesFar
    rep #$20
    .a16
    lda a:spritePaletteShadow+140
    sta a:.loword(tintedPalette+396)
    lda a:spritePaletteShadow+142
    sta a:.loword(tintedPalette+398)
    lda a:spritePaletteShadow+144
    sta a:.loword(tintedPalette+400)
    lda a:spritePaletteShadow+146
    sta a:.loword(tintedPalette+402)
    lda a:spritePaletteShadow+148
    sta a:.loword(tintedPalette+404)
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    ldy #DMAP_2REGS | (<VMDATAL << 8)
    sty a:DMAP7
    sty a:DMAP6
    lda #$7E
    sta a:A1B7
    sta a:A1B6
    lda #NMI_REQUEST_WAIT
    sta z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    ldy #$39E0
    sty a:A1TL7
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    ldy #$7200
    sty a:VMADDL
    lda #$04
@copyFirstTiles:
    pha
    ldy #$0020
    sty a:DASL7
    sty a:DASL6
    lda #DMA_CH7
    sta a:MDMAEN
    ldy #$CB00
    sty a:A1TL6
    lda #DMA_CH6
    sta a:MDMAEN
    pla
    dec a
    bne @copyFirstTiles
    ldy #$7300
    sty a:VMADDL
    lda #$08
@copySecondTiles:
    pha
    ldy #$CB00
    sty a:A1TL6
    ldy #$0020
    sty a:DASL6
    lda #DMA_CH6
    sta a:MDMAEN
    pla
    dec a
    bne @copySecondTiles
    plb
    rts

; Copies IrisEffect_SparkleRecords ($A0 bytes, 20 records) to irisSparkles. Needs DB = $7E. RTS.
IrisEffect_InitSparkles:
    rep #$20
    .a16
    .i16
    ldx #$009E
@copyLoop:
    lda f:IrisEffect_SparkleRecords,x
    sta a:.loword(irisSparkles),x
    dex
    bpl @copyLoop
    rts

IrisEffect_SparkleRecords:
    .byte $74, $00, $02, $00, $00, $01, $20, $39
    .byte $74, $10, $03, $10, $00, $01, $20, $39
    .byte $90, $28, $03, $20, $00, $03, $22, $39
    .byte $90, $18, $04, $30, $00, $03, $22, $39
    .byte $80, $0F, $02, $40, $00, $02, $24, $39
    .byte $80, $1F, $04, $50, $00, $02, $24, $39
    .byte $90, $27, $03, $60, $00, $00, $26, $39
    .byte $90, $17, $02, $70, $00, $00, $26, $39
    .byte $70, $16, $03, $80, $00, $03, $20, $39
    .byte $70, $26, $04, $90, $00, $03, $20, $39
    .byte $90, $18, $02, $A0, $00, $02, $22, $39
    .byte $90, $28, $04, $B0, $00, $02, $22, $39
    .byte $80, $00, $02, $C0, $00, $01, $24, $39
    .byte $80, $20, $03, $D0, $00, $01, $24, $39
    .byte $90, $16, $02, $E0, $00, $00, $26, $39
    .byte $90, $26, $02, $F0, $00, $00, $26, $39
    .byte $74, $40, $01, $08, $00, $01, $20, $39
    .byte $90, $48, $01, $48, $00, $03, $22, $39
    .byte $70, $46, $01, $88, $00, $03, $20, $39
    .byte $80, $40, $01, $C8, $00, $01, $24, $39

; Split-screen set-up (Map_Load, only when lastDoor = 0): bg2ScrollX - 2, bg2ScrollY - 1; DMA of
; SplitScreen_Tiles ($60 bytes) to VRAM word $4100; three tilemap rows at $5800 + 32 * (first byte of
; SplitScreen_Tables): $3020/$3021, $3022/$3023, $3424/$3425 repeated; SplitScreen_Tables ($80 bytes)
; to splitWindowValues (first word then 1); splitWindowHdma (line counts from that first byte * 4,
; then $9F, $40) and splitBgModeHdma (96 lines BGMODE 9, 96 lines BGMODE 1); SplitScreen_SetupDma,
; hdmaenShadow = $0C, W12SEL = $22, W34SEL = $03, TMW = $01 (window masks BG1). Leaves 8-bit A/X. RTL.
SplitScreen_Setup:
    rep #$20
    .a16
    lda z:bg2ScrollX
    dec a
    dec a
    sta z:bg2ScrollX
    lda z:bg2ScrollY
    dec a
    sta z:bg2ScrollY
    sep #$10
    .i8
    lda #.loword(SplitScreen_Tiles)
    sta a:A1TL7
    ldx #^SplitScreen_Tiles
    stx a:A1B7
    lda #DMAP_2REGS | (<VMDATAL << 8)
    sta a:DMAP7
    lda #$0060
    sta a:DASL7
    ldx #VMAIN_INCREMENT_HIGH
    stx a:VMAIN
    lda #$4100
    sta a:VMADDL
    ldx #DMA_CH7
    stx a:MDMAEN
    lda f:SplitScreen_Tables
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    ora #$5800
    sta a:VMADDL
    ldx #$10
@upperRowLoop:
    lda #$3020
    sta a:VMDATAL
    lda #$3021
    sta a:VMDATAL
    dex
    bne @upperRowLoop
    ldx #$10
@middleRowLoop:
    lda #$3022
    sta a:VMDATAL
    lda #$3023
    sta a:VMDATAL
    dex
    bne @middleRowLoop
    ldx #$10
@lowerRowLoop:
    lda #$3424
    sta a:VMDATAL
    lda #$3425
    sta a:VMDATAL
    dex
    bne @lowerRowLoop
    ldx #$00
@copyTableLoop:
    lda f:SplitScreen_Tables,x
    sta f:splitWindowValues,x
    inx
    inx
    cpx #$80
    bcc @copyTableLoop
    lda #$0001
    sta f:splitWindowValues
    lda #.loword(splitWindowValues)
    sta f:splitWindowHdma+1
    sta f:splitWindowHdma+4
    sta f:splitWindowHdma+10
    lda #.loword(splitWindowValues+2)
    sta f:splitWindowHdma+7
    lda #$0960
    sta f:splitBgModeHdma
    lda #$0160
    sta f:splitBgModeHdma+2
    lda #$0000
    sta f:splitBgModeHdma+4
    jsr SplitScreen_SetupDma
    sep #$20
    .a8
    lda #$00
    sta f:splitWindowHdma+12
    lda f:SplitScreen_Tables
    asl a
    asl a
    sta f:splitWindowHdma
    dec a
    sta f:splitWindowHdma+3
    lda #$9F
    sta f:splitWindowHdma+6
    lda #$40
    sta f:splitWindowHdma+9
    lda #DMA_CH2|DMA_CH3
    sta z:hdmaenShadow
    lda #$22
    sta a:W12SEL
    lda #$03
    sta a:W34SEL
    lda #LAYER_BG1
    sta a:TMW
    rtl

; Shows Field_FlashTileGraphics in two VRAM tiles for 64 frames, then the normal tiles
; (Field_UpdateMapChange). RTL.
Field_FlashMarkerTiles:
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    lda #$01
    jsr Field_UploadMarkerTiles
    lda #$40
@waitLoop:
    xba
    jsr Field_WaitFrame
    xba
    dec a
    bne @waitLoop
    lda #$00
    jsr Field_UploadMarkerTiles
    plb
    rtl

; Waits for the next NMI (nmiRequest = 2).
Field_WaitFrame:
    sep #$20
    .a8
    lda #NMI_REQUEST_WAIT
    sta z:nmiRequest
@wait:
    bit z:nmiRequest
    bne @wait
    rts

; Uploads two 16-byte tiles to VRAM words $40B8 and $4140 (channel 7, DB = $00 from the caller) after
; Field_WaitFrame: A = 1: the two of Field_FlashTileGraphics; A = 0: the normal ones, Gfx_Bg3Tiles + $F0
; and + $200. Leaves 16-bit X/Y. RTS.
Field_UploadMarkerTiles:
    xba
    jsr Field_WaitFrame
    .a8
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    rep #$10
    .i16
    ldy #DMAP_2REGS | (<VMDATAL << 8)
    sty a:DMAP7
    xba
    lsr a
    bcs @flashTiles
    ldy #$40B8
    sty a:VMADDL
    ldy #.loword(Gfx_Bg3Tiles+240)
    sty a:A1TL7
    lda #^(Gfx_Bg3Tiles+240)
    sta a:A1B7
    ldy #$0010
    sty a:DASL7
    lda #DMA_CH7
    sta a:MDMAEN
    ldy #$4140
    sty a:VMADDL
    ldy #.loword(Gfx_Bg3Tiles+512)
    sty a:A1TL7
    ldy #$0010
    sty a:DASL7
    lda #DMA_CH7
    sta a:MDMAEN
    rts
@flashTiles:
    ldy #$40B8
    sty a:VMADDL
    ldy #.loword(Field_FlashTileGraphics)
    sty a:A1TL7
    lda #^Field_FlashTileGraphics
    sta a:A1B7
    ldy #$0010
    sty a:DASL7
    lda #DMA_CH7
    sta a:MDMAEN
    ldy #$4140
    sty a:VMADDL
    ldy #$0010
    sty a:DASL7
    lda #DMA_CH7
    sta a:MDMAEN
    rts

Field_FlashTileGraphics:
    .incbin "assets/gfx/ui/field_flash_tiles.bin"
