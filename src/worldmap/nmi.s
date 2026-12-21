; worldmap/nmi.s
; C0:882B-C0:8B05  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export WorldMap_UploadSkyColumns, WorldMap_Nmi, WorldMap_Irq

; NMI part: OAM DMA ($0800, 544 bytes), 128 bytes from 7E:animTileSource to VRAM animTileVram,
; and when flightMode bit 1 or 2 (arriving from the field) 64 bytes from revealTileSource to
; revealTileVram; falls through into WorldMap_UploadSkyColumns.
; Entered with A 16-bit, X/Y 8-bit (traced).
WorldMap_NmiUploadOamAndTiles:
    sep #$10
    .i8
    rep #$20
    .a16
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #DMAP_1REG | (<OAMDATA << 8)
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0220
    sta a:DASL7
    ldx #DMA_CH7
    stx a:MDMAEN
    stx a:VMAIN
    lda #DMAP_1REG | (<VMDATAH << 8)
    sta a:DMAP7
    lda z:animTileSource
    sta a:A1TL7
    ldx #$7E
    stx a:A1B7
    lda z:animTileVram
    sta a:VMADDL
    lda #$0080
    sta a:DASL7
    ldx #DMA_CH7
    stx a:MDMAEN
    lda z:flightMode
    and #$0006
    beq WorldMap_UploadSkyColumns
    lda z:revealTileSource
    sta a:A1TL7
    lda z:revealTileVram
    sta a:VMADDL
    lda #$0040
    sta a:DASL7
    ldx #DMA_CH7
    stx a:MDMAEN

; DMA of the queued sky columns (16 bytes each, VRAM increment 32) from bank $C6.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UploadSkyColumns:
    .i8
    ldx #VMAIN_STEP_32
    stx a:VMAIN
    ldx #$C6
    stx a:A1B7
    .a16
    lda #DMAP_1REG | (<VMDATAL << 8)
    sta a:DMAP7
    lda z:skyColumnSource
    beq @column2
    sta a:A1TL7
    lda z:skyColumnVram
    sta a:VMADDL
    lda #$0010
    sta a:DASL7
    ldx #DMA_CH7
    stx a:MDMAEN
@column2:
    lda z:sky2ColumnSource
    beq @done
    sta a:A1TL7
    lda z:sky2ColumnVram
    sta a:VMADDL
    lda #$0010
    sta a:DASL7
    ldx #DMA_CH7
    stx a:MDMAEN
@done:
    rts

; World map NMI handler (installed at $0100 by WorldMap_InstallInterruptVectors).
; Saves A/X/Y/D/DB, D = 0, DB = 0, TMW = 0, INIDISP = brightness, counts
; frameCounter, uploads OAM/tiles, Mode 7 lines, palette and shadow window,
; and when the main loop finished a frame (nmiRequest bit 0) the PPU registers.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rti.
WorldMap_Nmi:
    rep #$30
    .a16
    .i16
    pha
    phx
    phy
    phd
    phb
    sep #$10
    .i8
    ldx #$00
    phx
    plb
    ldx a:RDNMI
    lda #$0000
    tcd
    lda #$0000
    sta a:TMW
    ldx z:brightness
    stx a:INIDISP
    inc z:frameCounter
    jsr WorldMap_NmiUploadOamAndTiles
    jsr WorldMap_NmiUploadLines
    jsr WorldMap_NmiPaletteAndWindow
    sep #$20
    .a8
    lda z:nmiRequest
    lsr a
    bcc @noPpu
    jsr WorldMap_NmiSetPpu
@noPpu:
    rep #$30
    .a16
    .i16
    plb
    pld
    ply
    plx
    pla
    rti

; NMI part: TM = $13; with new matrix data (hdmaState bit 7, cleared here) sets INIDISP from
; viewFadeBrightness during a view fade, else 15 - (flightSpin >> 2 & 15) during a spin;
; M7SEL = 0; overhead view (flightView bit 7): HDMAEN = hdmaenShadow & $C0, the Mode 7 matrix
; from m7Cos/m7Sin, the BG1 scroll, BGMODE 7; perspective view: the HDMA table pointers
; (perspM7AdHdma .. perspRowHdma; perspM7CHdma's tail page, byte 8, is never set because
; perspM7BHdma+8 is stored twice, so channel 2 always ends in perspM7CTail0), the horizon
; line count (also into horizonFadeHdma),
; VTIMEL = line + 1 for the horizon IRQ, HDMAEN = hdmaenShadow | $3F, BGMODE 1, the sky layer
; scrolls and perspRowLines0/1. Then M7X/M7Y = flight position & $3FF and clears nmiRequest
; bit 0. Without new matrix data it returns at once and leaves nmiRequest alone.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_NmiSetPpu:
    sep #$20
    .a8
    lda #LAYER_BG1|LAYER_BG2|LAYER_OBJ
    sta a:TM
    lda #$80
    trb z:hdmaState
    bne @newMatrix
    rts
@newMatrix:
    sep #$20
    lda #$03
    bit z:flightView
    beq @spinBrightness
    lda z:viewFadeBrightness
    sta a:INIDISP
    bra @setMatrix
@spinBrightness:
    lda z:flightSpin
    beq @setMatrix
    lsr a
    lsr a
    and #$0F
    eor #INIDISP_BRIGHTNESS_MAX
    sta a:INIDISP
@setMatrix:
    stz a:M7SEL
    bit z:flightView
    bpl @perspectiveView
    lda z:hdmaenShadow
    and #DMA_CH6|DMA_CH7
    sta a:HDMAEN
    lda z:m7Cos
    sta a:M7A
    lda z:m7Cos+1
    sta a:M7A
    lda z:m7Cos
    sta a:M7D
    lda z:m7Cos+1
    sta a:M7D
    lda z:m7Sin
    sta a:M7B
    lda z:m7Sin+1
    sta a:M7B
    lda z:m7Sin
    eor #$FF
    clc
    adc #$01
    sta a:M7C
    lda z:m7Sin+1
    eor #$FF
    adc #$00
    sta a:M7C
    lda z:bg1HScroll
    sta a:BG1HOFS
    lda z:bg1HScroll+1
    sta a:BG1HOFS
    lda z:bg1VScroll
    sta a:BG1VOFS
    lda z:bg1VScroll+1
    sta a:BG1VOFS
    lda #$07
    sta a:BGMODE
    jmp @setCentre
@perspectiveView:
    lda z:hdmaState
    lsr a
    lsr a
    ora #$0C
    sta a:perspM7AdHdma+8
    sta a:perspM7BHdma+8
    sta a:perspM7BHdma+8                ; perspM7BHdma+8 again; perspM7CHdma+8 is never written (original slip)
    sta a:perspRowHdma+8
    and #$C0
    lda z:hdmaState
    ora #$10
    sta a:perspM7AdHdma+2
    sta a:perspM7AdHdma+5
    inc a
    sta a:perspM7BHdma+2
    sta a:perspM7BHdma+5
    inc a
    sta a:perspM7CHdma+2
    sta a:perspM7CHdma+5
    inc a
    sta a:perspRowHdma+2
    sta a:perspRowHdma+5
    lda z:flightAltitude
    lsr a
    lsr a
    lsr a
    sta z:horizonLine
    eor #$1F
    clc
    adc #$4C
    sta a:perspM7AdHdma
    sta a:perspM7BHdma
    sta a:perspM7CHdma
    sta a:perspRowHdma
    inc a
    sta a:VTIMEL
    lda a:perspM7AdHdma
    and #$7F
    sta a:horizonFadeHdma
    lda z:hdmaenShadow
    ora #$FF ^ (DMA_CH6|DMA_CH7)
    sta a:HDMAEN
    lda #$01
    sta a:BGMODE
    rep #$20
    .a16
    lda z:skyScrollX+1
    tax
    stx a:BG1HOFS
    xba
    tax
    stx a:BG1HOFS
    lda z:skyScroll2X+1
    sep #$20
    .a8
    sta a:BG2HOFS
    xba
    sta a:BG2HOFS
    lda z:horizonLine
    eor #$1F
    sta a:perspRowLines0
    sta a:perspRowLines1
    lda #$00
    sta a:perspRowLines0+1
    sta a:perspRowLines1+1
    lda z:horizonLine
    lsr a
    clc
    adc z:horizonLine
    dec a
    sta z:horizonLine
    sta a:BG2VOFS
    lda #$00
    sta a:BG2VOFS
@setCentre:
    lda z:flightX
    sta a:M7X
    lda z:flightX+1
    and #$03
    sta a:M7X
    lda z:flightY
    sta a:M7Y
    lda z:flightY+1
    and #$03
    sta a:M7Y
    lda #NMI_REQUEST_FRAME
    trb z:nmiRequest
    rts

; World map IRQ handler (at $0104): at the horizon line in the perspective view
; switches to BGMODE 7 with the Mode 7 BG1 scroll (bg1HScrollPrev).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rti.
WorldMap_Irq:
    sep #$20
    .a8
    pha
    phb
    lda #$00
    pha
    plb
    lda a:TIMEUP
    lda a:flightView
    bmi @done
    rep #$10
    .i16
    phx
    phy
    sep #$10
    .i8
    lda #$07
    ldx a:bg1HScrollPrev
    ldy a:bg1HScrollPrev+1
    sta a:BGMODE
    stx a:BG1HOFS
    sty a:BG1HOFS
    rep #$10
    .i16
    ply
    plx
@done:
    plb
    pla
    rti

; NMI part: with flightMode bit 6, during frames 0-127 of every 512 uploads 512 bytes of CGRAM,
; from 7E:DE00 (bgPaletteCopy onward) when frameCounter & $22 = 0, else from bgPaletteShadow
; onward (a flashing palette). Then the shadow window: state odd -> window 1 on BG1 (W12SEL 2,
; TMW 1), hdmaenShadow bit 7, channel 7 from WorldMap_WindowHdmaParams, state + 1; state even and
; nonzero -> W12SEL = 0, state = 0; even -> hdmaenShadow bit 7 cleared.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_NmiPaletteAndWindow:
    sep #$30
    .a8
    .i8
    bit z:flightMode
    bvc @window
    lda z:frameCounter+1
    bit #$01
    bne @window
    lda z:frameCounter
    bmi @window
    bit #$22
    bne @fromShadow
    rep #$20
    .a16
    ldx #$7E
    stx a:A1B7
    lda #$DE00
    sta a:A1TL7
    bra @uploadPalette
@fromShadow:
    rep #$20
    ldx #$00
    stx a:A1B7
    lda #$0600
    sta a:A1TL7
@uploadPalette:
    ldx #$00
    stx a:CGADD
    lda #DMAP_1REG | (<CGDATA << 8)
    sta a:DMAP7
    lda #$0200
    sta a:DASL7
    ldx #DMA_CH7
    stx a:MDMAEN
    sep #$20
    .a8
@window:
    lda z:shadowWindowState
    beq @windowOff
    lsr a
    bcs @windowOn
    lda #$00
    sta z:shadowWindowState
    sta a:W12SEL
    bra @windowOff
@windowOn:
    lda #$02
    sta a:W12SEL
    lda #LAYER_BG1
    sta a:TMW
    inc z:shadowWindowState
    lda z:hdmaenShadow
    ora #DMA_CH7
    sta z:hdmaenShadow
    ldx #$00
@paramLoop:
    lda a:.loword(WorldMap_WindowHdmaParams),x
    sta a:DMAP7,x
    inx
    cpx #$08
    bcc @paramLoop
    rts
@windowOff:
    lda z:hdmaenShadow
    and #$FF ^ DMA_CH7
    sta z:hdmaenShadow
    rts

; DMA channel 7 register values (8 bytes) for the shadow window HDMA.
WorldMap_WindowHdmaParams:
    .byte $41, $26, $20, $18, $00, $00, $00, $00

WorldMap_UnusedBytes1:
    .byte $00, $00, $00, $00, $60
