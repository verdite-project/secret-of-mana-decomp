; worldmap/globe.s
; C0:A5CC-C0:ABB3  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Globe_Show

; World overview, globe view (Start during flight, or jmp from FlatMap_Run). Forces blank,
; Globe_InitPpu (BGMODE 7), marker sprites, the unpacker, row tables, globeViewX/Y = flight
; position / 8, installs Globe_Nmi in place of the world-map NMI (the old 3 vector bytes are
; pushed; Globe_Run pulls them before it leaves), Globe_ClearMap, Globe_DrawMap, then jmp Globe_Run.
; Entered with A 8-bit, X/Y 8-bit (traced).
Globe_Show:
    jsr Screen_ForceBlank
    sep #$30
    .a8
    .i8
    lda a:nmiVector
    pha
    lda a:nmiVector+1
    pha
    lda a:nmiVector+2
    pha
    jsr Globe_InitPpu
    jsl WorldMap_InitMarkerSprites
    jsr WorldMap_InstallUnpacker
    jsr Globe_BuildRowTables
    rep #$20
    .a16
    sep #$10
    lda z:flightX
    lsr a
    lsr a
    lsr a
    sta z:globeViewX
    lda z:flightY
    lsr a
    lsr a
    lsr a
    sta z:globeViewY
    stz z:globeRedrawing
    jsr Globe_InstallNmi
    rep #$20
    lda #$0001
    stz z:globeUploadPart
    sta z:globeFadeCounter
    sep #$20
    .a8
    jsr Globe_ClearMap
    jsr Globe_DrawMap
    jmp Globe_Run

; Sets globeRedrawing (inc), fills 7F:0000-7F:3FFF (the globe tilemap) with tile $C0 through
; WMDATA and jumps to Globe_CalcMatrix.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp Globe_CalcMatrix.
Globe_ClearMap:
    sep #$30
    .a8
    .i8
    inc z:globeRedrawing
    sep #$30
    lda #$01
    stz a:WMADDL
    stz a:WMADDM
    sta a:WMADDH
    ldx #$40
    ldy #$00
    lda #$C0
@fillLoop:
    sta a:WMDATA
    iny
    bne @fillLoop
    dex
    bne @fillLoop
    jmp Globe_CalcMatrix

; Copies the jml at Globe_NmiTrampoline to nmiVector ($0100).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Globe_InstallNmi:
    sep #$30
    .a8
    .i8
    ldx #$03
@copyLoop:
    lda a:.loword(Globe_NmiTrampoline),x
    sta a:nmiVector,x
    dex
    bpl @copyLoop
    rts

; Data: jml Globe_Nmi, copied to $0100 by Globe_InstallNmi; never executed here.
Globe_NmiTrampoline:
    .byte $5C
    .faraddr Globe_Nmi

; Globe NMI: frameCounter + 1, Globe_UploadMarkerOam; then a fade step (Globe_NmiFade, when the
; map is uploaded and globeFadeCounter is nonzero), or else the next map upload part (globeUploadPart
; 1-3, Globe_NmiUploadMap); then Globe_NmiSetMatrix. Saves and restores A/X/Y/D/DB; D = 0, DB = 0.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rti.
Globe_Nmi:
    rep #$30
    .a16
    .i16
    pha
    phx
    phy
    phd
    phb
    sep #$30
    .a8
    .i8
    lda f:RDNMI
    lda #$00
    pha
    plb
    rep #$20
    .a16
    lda #$0000
    tcd
    lda z:frameCounter
    inc a
    sta z:frameCounter
    jsl Globe_UploadMarkerOam
    sep #$20
    .a8
    lda z:globeMapUploaded
    beq @notFading
    lda z:globeFadeCounter
    beq @notFading
    jsr Globe_NmiFade
    bra @setMatrix
@notFading:
    lda z:globeUploadPart
    beq @setMatrix
    tay
    inc a
    and #$03
    sta z:globeUploadPart
    jsr Globe_NmiUploadMap
@setMatrix:
    jsr Globe_NmiSetMatrix
    rep #$30
    .a16
    .i16
    plb
    pld
    ply
    plx
    pla
    rti

; NMI part: when no upload part is pending, the map is uploaded and globeRedrawing is clear,
; clears globeTurnPending and writes M7A-M7D from m7Cos / m7Sin (Globe_CalcMatrix); the centre
; is not written here.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts, 8-bit A/X/Y.
Globe_NmiSetMatrix:
    sep #$30
    .a8
    .i8
    lda z:globeUploadPart
    beq @checkReady
@return:
    rts
@checkReady:
    lda z:globeMapUploaded
    beq @return
    lda z:globeRedrawing
    bne @return
    stz z:globeTurnPending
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
    rts

; NMI part: one fade step driven by globeFadeCounter (In: A = its value). 1-$3F (fade in):
; counter + 1 (& $3F, so it ends at 0), INIDISP = old value / 4. $80-$FF (fade out): counter + 1
; up to 0; INIDISP = (old value ^ $FF) / 4 when that is below $40; the step that reaches 0
; writes nothing.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Globe_NmiFade:
    tax
    bmi @countUpToZero
    inc a
    .a8
    and #$3F
    sta z:globeFadeCounter
    bra @setBrightness
@countUpToZero:
    inc a
    sta z:globeFadeCounter
    bne @setBrightness
    rts
@setBrightness:
    txa
    cmp #$80
    bcc @testRange
    eor #$FF
@testRange:
    cmp #$40
    bcs @done
    lsr a
    lsr a
    sta a:INIDISP
@done:
    rts

; NMI part: DMA of one third of the globe tilemap ($1556 bytes from 7F:0000, 7F:1555 or 7F:2AAA
; to the same VRAM word address, low bytes). In: Y = part 1-3. Part 3 also turns HDMA off and
; sets globeMapUploaded = 1.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Globe_NmiUploadMap:
    stz a:VMAIN
    .a8
    lda #$7F
    sta a:A1B7
    rep #$20
    .a16
    lda #DMAP_1REG | (<VMDATAL << 8)
    sta a:DMAP7
    lda #$1556
    sta a:DASL7
    dey
    bne @notPart1
    lda #$0000
    bra @startDma
@notPart1:
    dey
    bne @lastPart
    lda #$1555
    bra @startDma
@lastPart:
    lda #$2AAA
    .i8
    ldx #$00
    stx a:HDMAEN
    ldx #$01
    stx z:globeMapUploaded
@startDma:
    sta a:A1TL7
    sta a:VMADDL
    ldx #DMA_CH7
    stx a:MDMAEN
    rts

; Globe main loop: waits for a vblank edge, NMITIMEN = $81, then per frame: waits until the
; upload parts and the fade are done, Globe_HandleInput, redraws the map after a move
; (Globe_DrawMap) or waits one frame. R (carry set, A = 1): restores the saved NMI vector bytes
; from the stack and jumps to FlatMap_Show; B (A = 0): restores them and returns with rts to
; Globe_Show's caller.
; Entered with A 8-bit, X/Y 8-bit (traced).
Globe_Run:
    sep #$20
    .a8
@waitNmiFlag:
    lda a:RDNMI
    bpl @waitNmiFlag
@clearNmiFlag:
    lda a:RDNMI
    bmi @clearNmiFlag
    lda #NMITIMEN_JOYPAD|NMITIMEN_NMI
    sta a:NMITIMEN
@frameLoop:
    rep #$20
    .a16
    sep #$30
    .a8
    .i8
@waitUploads:
    lda z:globeUploadPart
    bne @waitUploads
    lda z:globeFadeCounter
    bne @waitUploads
@inputLoop:
    jsr Globe_HandleInput
    bcs @leave
    sep #$20
    cmp #$01
    bcs @redraw
    lda #$01
    bit z:frameCounter
    beq @waitFrameOdd
@waitFrameEven:
    bit z:frameCounter
    bne @waitFrameEven
    bra @inputLoop
@waitFrameOdd:
    bit z:frameCounter
    beq @waitFrameOdd
    bra @inputLoop
@redraw:
    jsr Globe_DrawMap
    bra @frameLoop
@leave:
    sep #$20
    cmp #$01
    bcc @backToFlight
    sep #$20
    pla
    sta a:nmiVector+2
    pla
    sta a:nmiVector+1
    pla
    sta a:nmiVector
    jmp FlatMap_Show
@backToFlight:
    sep #$20
    pla
    sta a:nmiVector+2
    pla
    sta a:nmiVector+1
    pla
    sta a:nmiVector
    rts

Globe_ArcsinTable:
    .byte $00, $02, $04, $06, $08, $0A, $0C, $0E, $10, $11, $14, $16, $17, $1A, $1B, $1D
    .byte $20, $21, $23, $26, $27, $29, $2C, $2D, $2F, $32, $34, $35, $38, $3A, $3C, $3E
    .byte $40, $43, $45, $47, $4A, $4C, $4E, $50, $53, $56, $58, $5B, $5D, $60, $62, $65
    .byte $68, $6B, $6E, $71, $74, $78, $7B, $7F, $82, $87, $8B, $90, $95, $9A, $A2, $AB

; Globe input (WorldMap_PollLeaderPads). R pressed: carry set, A = 1; B pressed: carry set, A = 0.
; Left/Right: WorldMap_Turn and Globe_CalcMatrix, at most once per NMI (globeTurnPending).
; Up/Down: velocity with speedDivisor $0B (WorldMap_CalcVelocity), globeViewX/Y += it (Down) or
; -= it (Up); carry clear, A (16-bit) = 1. Otherwise carry clear, A = 0.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Globe_HandleInput:
    jsr WorldMap_PollLeaderPads
    sep #$30
    .a8
    .i8
    lda #$10
    trb z:controllerNewButtons
    beq @testExit
    lda #$01
    sec
    rts
@testExit:
    lda #$08
    trb z:controllerNewButtons
    beq @turn
    lda #$00
    sec
    rts
@turn:
    lda z:joypadHeld+1
    and #.hibyte(JOY_RIGHT|JOY_LEFT)
    beq @move
    lda z:globeTurnPending
    bne @move
    inc z:globeTurnPending
    jsr WorldMap_Turn
    jsr Globe_CalcMatrix
@move:
    sep #$30
    lda z:joypadHeld+1
    and #.hibyte(JOY_DOWN|JOY_UP)
    bne @moving
    clc
    rts
@moving:
    ldx #$0B
    stx z:speedDivisor
    jsr WorldMap_CalcVelocity
    sep #$30
    lda z:joypadHeld+1
    and #.hibyte(JOY_DOWN)
    rep #$20
    .a16
    beq @moveBack
    lda z:globeViewY
    clc
    adc z:velocityY
    sta z:globeViewY
    lda z:globeViewX
    clc
    adc z:velocityX
    sta z:globeViewX
    bra @done
@moveBack:
    lda z:globeViewY
    sec
    sbc z:velocityY
    sta z:globeViewY
    lda z:globeViewX
    sec
    sbc z:velocityX
    sta z:globeViewX
@done:
    lda #$0001
    clc
    rts

; PPU set-up for the globe: Mode 7 matrix (M7A $0600, M7D $0800), M7SEL $80, CGWSEL 1, TM $11;
; clears direct page $01-$CE; writes 192 solid Mode 7 tiles, one per Globe_Gradient byte, and a
; blank one; colour $F1 white, colour 0 black, colour $B0 = $7000; M7X/M7Y = $200, BGMODE 7,
; BG1 scroll ($180, $190); globeRowScales from Globe_RowScaleTable (x8, mirrored), the colour
; HDMA tables (globeColourHdma, globeColourValues) and DMA channel 4 from Globe_ColourHdmaParams.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts, 8-bit A/X/Y.
Globe_InitPpu:
    sep #$30
    .a8
    .i8
    ldy #$06
    stz a:M7A
    sty a:M7A
    ldy #$08
    stz a:M7B
    stz a:M7B
    stz a:M7C
    stz a:M7C
    stz a:M7D
    sty a:M7D
    lda #M7SEL_OUTSIDE_TRANSPARENT
    sta a:M7SEL
    lda #CGWSEL_DIRECT_COLOUR
    sta a:CGWSEL
    lda #LAYER_BG1|LAYER_OBJ
    sta a:TM
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    stz a:VMADDL
    stz a:VMADDH
    lda #$00
    tay
    ldx #$CE
@clearDp:
    sta z:lowDirectPage,x
    dex
    bne @clearDp
@tileRowLoop:
    ldy #$40
    lda f:Globe_Gradient,x
@tileLoop:
    sta a:VMDATAH
    dey
    bne @tileLoop
    inc a
    inx
    cpx #$C0
    bcc @tileRowLoop
    ldy #$40
@blankTiles:
    stz a:VMDATAH
    dey
    bne @blankTiles
    lda #$F1
    sta a:CGADD
    lda #$FF
    sta a:CGDATA
    sta a:CGDATA
    stz a:CGADD
    stz a:CGDATA
    stz a:CGDATA
    sep #$20
    lda #$02
    stz a:M7X
    sta a:M7X
    stz a:M7Y
    sta a:M7Y
    lda #$07
    sta a:BGMODE
    lda #$00
    sta a:CGADSUB
    ldx #$80
    ldy #$90
    lda #$01
    stx a:BG1HOFS
    sta a:BG1HOFS
    sty a:BG1VOFS
    sta a:BG1VOFS
    rep #$20
    .a16
    ldx #$00
    ldy #$7E
@scaleLoop:
    lda a:.loword(Globe_RowScaleTable),x
    asl a
    asl a
    asl a
    sta a:globeRowScales+128,x
    sta a:globeRowScales,y
    dey
    dey
    inx
    inx
    cpx #$80
    bcc @scaleLoop
    ldx #$00
@colourLoop:
    lda a:.loword(Globe_ColourHdmaTable),x
    sta a:globeColourHdma,x
    lda a:.loword(Globe_ColourValues),x
    sta a:globeColourValues,x
    inx
    cpx #$30
    bcc @colourLoop
    ldx #$00
@dmaParamLoop:
    lda a:.loword(Globe_ColourHdmaParams),x
    sta a:DMAP4,x
    inx
    inx
    cpx #$08
    bcc @dmaParamLoop
    sep #$20
    .a8
    lda #$B0
    sta a:CGADD
    stz a:CGDATA
    lda #$70
    sta a:CGDATA
    rts

Globe_ColourHdmaParams:
    .byte $40, $32, $80, $10, $00, $00, $00, $00

Globe_ColourHdmaTable:
    .byte $24, $00, $12, $90, $00, $12, $77, $20, $12, $90, $10, $12, $00

Globe_ColourValues:
    .byte $EC, $EC, $EB, $EB, $EA, $EA, $E9, $E9, $E8, $E7, $E6, $E5, $E4, $E3, $E2, $E1
    .byte $E1, $E2, $E3, $E4, $E5, $E6, $E7, $E8, $E9, $E9, $EA, $EA, $EB, $EB, $EC, $EC
    .byte $E0, $00

Globe_RowScaleTable:
    .word $0100, $0100, $0100, $0100, $0101, $0101, $0101, $0102
    .word $0102, $0103, $0103, $0104, $0105, $0106, $0106, $0108
    .word $0109, $010A, $010B, $010C, $010E, $010F, $0111, $0112
    .word $0114, $0116, $0118, $011A, $011D, $011F, $0122, $0125
    .word $0128, $012B, $012E, $0132, $0136, $013A, $013F, $0143
    .word $0149, $014E, $0154, $015A, $0161, $0169, $0171, $0179
    .word $0184, $018F, $019B, $01A8, $01B9, $01CB, $01DF, $01F7
    .word $0213, $0236, $025F, $0298, $02E5, $0350, $0411, $05BF

; Rotation / scale matrix of the globe: sin/cos of flightHeading, quadrant signs, matrixUnitTerm =
; 0, WorldMap_SetRotationMatrix with scale $FF, then m7Cos and m7Sin x 3.5.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Globe_CalcMatrix:
    rep #$30
    .a16
    .i16
    lda z:flightHeading
    jsr WorldMap_LookupSinCos
    jsr WorldMap_SetQuadrantSigns
    sep #$30
    .a8
    .i8
    sep #$30
    stz z:matrixUnitTerm
    stz z:matrixUnitTerm+1
    lda #$00
    xba
    lda #$FF
    jsr WorldMap_SetRotationMatrix
    rep #$20
    .a16
    lda z:m7Cos
    asl a
    ror z:m7Cos
    asl a
    sec
    sbc z:m7Cos
    sta z:m7Cos
    lda z:m7Sin
    asl a
    ror z:m7Sin
    asl a
    sec
    sbc z:m7Sin
    sta z:m7Sin
    rts

; Draws the visible part of the world map onto the globe tilemap at 7F:0000: for each of the 128
; rows (globeDrawRow -$80..+$7E in steps of 2; the 64 row tables are used for both halves) the map row globeViewY -/+ Globe_ArcsinTable is
; unpacked into globeRowCells (WorldMap_UnpackRowAt, WMADDL = $FE00), then the row's columns
; (globeRowTables / globeRowHalfWidths) are picked around globeViewX and written through WMDATA,
; centred in the 128-tile row. Then globeUploadPart + 1 (the NMI uploads it) and globeRedrawing =
; 0. DB = $7F inside, restored to 0.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts, 8-bit A/X/Y.
Globe_DrawMap:
    rep #$20
    .a16
    stz z:globeDrawRow
    stz z:globeDrawClearedWord
    sep #$20
    .a8
    lda #$01
    sta a:WMADDH
@rowLoop:
    sep #$30
    .i8
    lda z:globeDrawRow
    bpl @absRow
    eor #$FE
@absRow:
    pha
    eor #$7E
    lsr a
    tax
    lda a:.loword(Globe_ArcsinTable),x
    rep #$20
    .a16
    and #$00FF
    ldx z:globeDrawRow
    bmi @addViewY
    eor #$FFFF
    inc a
@addViewY:
    clc
    adc z:globeViewY
    and #$01FF
    rep #$30
    .i16
    tay
    lda #$0B00
    tcd
    lda #$FE00
    sta a:WMADDL
    jsr WorldMap_UnpackRowAt
    sep #$30
    .a8
    .i8
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    plx
    lda a:.loword(globeRowTables),x
    sta z:globeDrawColumns
    lda a:.loword(globeRowHalfWidths),x
    sta z:globeDrawHalfWidth
    lda z:globeDrawRow
    xba
    lsr a
    lsr a
    adc #$0040
    sec
    sbc z:globeDrawHalfWidth
    sta f:WMADDL
    sep #$20
    .a8
    lda #$01
    sta f:WMADDH
    rep #$20
    .a16
    lda z:globeDrawHalfWidth
    asl a
    sta z:globeDrawWidth
    tay
    dey
    dey
    rep #$10
    .i16
@leftHalf:
    lda z:globeViewX
    sec
    sbc (globeDrawColumns),y
    and #$01FF
    tax
    sep #$20
    .a8
    lda a:.loword(globeRowCells),x
    sta f:WMDATA
    rep #$20
    .a16
    dey
    dey
    bpl @leftHalf
    iny
    iny
@rightHalf:
    lda (globeDrawColumns),y
    clc
    adc z:globeViewX
    and #$01FF
    tax
    sep #$20
    .a8
    lda a:.loword(globeRowCells),x
    sta f:WMDATA
    rep #$20
    .a16
    iny
    iny
    cpy z:globeDrawWidth
    bcc @rightHalf
    sep #$30
    .a8
    .i8
    lda #$00
    pha
    plb
    inc z:globeDrawRow
    inc z:globeDrawRow
    beq @done
    jmp @rowLoop
@done:
    inc z:globeUploadPart
    stz z:globeRedrawing
    rts

; Builds the per-row tables Globe_DrawMap uses, for 64 rows (globeRow 0..$7E step 2): half width
; = cosine of the row's Globe_ArcsinSineIndex angle / 4 (64 at the equator) into globeRowHalfWidths,
; and a list of column offsets (Globe_ArcsinTable[col * 64 / half width], as words) written through
; WMDATA from 7F:5100 on, its address in globeRowTables.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Globe_BuildRowTables:
    sep #$10
    .i8
    rep #$20
    .a16
    stz z:globeRowClearedByte
    lda #$5100
    sta z:globeColumnTablePtr
@rowLoop:
    sep #$30
    .a8
    lda z:globeRow
    eor #$7E
    lsr a
    tax
    lda a:.loword(Globe_ArcsinSineIndex),x
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    eor #$01FE
    tax
    lda a:.loword(SineQuarterTable),x
    sta z:cosValue
    sep #$30
    .a8
    .i8
    lda z:cosValue+1
    beq @smallWidth
    lda #$40
    bra @storeHalfWidth
@smallWidth:
    lda z:cosValue
    lsr a
    lsr a
@storeHalfWidth:
    sta z:globeRowHalfWidth
    ldx z:globeRow
    stz z:globeRowClearedByte2
    ldy #$00
    rep #$20
    .a16
    lda z:globeColumnTablePtr
    sta f:globeRowTables,x
    lda z:globeRowHalfWidth
    and #$00FF
    sta f:globeRowHalfWidths,x
    lda z:globeColumnTablePtr
    sta a:WMADDL
    ldx #$01
    stx a:WMADDH
@columnLoop:
    rep #$20
    tya
    xba
    lsr a
    lsr a
    sta a:WRDIVL
    ldx z:globeRowHalfWidth
    stx a:WRDIVB
    sep #$20
    .a8
    iny
    cpy z:globeRowHalfWidth
    bcs @lastColumn
    nop
    nop
    nop
    nop
    ldx a:RDDIVL
    lda a:.loword(Globe_ArcsinTable),x
    sta a:WMDATA
    stz a:WMDATA
    bra @columnLoop
@lastColumn:
    ldx #$3F
    lda a:.loword(Globe_ArcsinTable),x
    sta a:WMDATA
    stz a:WMDATA
    rep #$20
    .a16
    lda z:globeRowHalfWidth
    and #$00FF
    asl a
    clc
    adc z:globeColumnTablePtr
    sta z:globeColumnTablePtr
    sep #$20
    .a8
    inc z:globeRow
    inc z:globeRow
    bmi @done
    jmp @rowLoop
@done:
    rts

Globe_ArcsinSineIndex:
    .byte $00, $03, $06, $08, $0B, $0D, $10, $12, $15, $17, $1A, $1D, $1F, $22, $24, $27
    .byte $2A, $2C, $2F, $32, $34, $37, $3A, $3C, $3F, $42, $45, $47, $4A, $4D, $50, $53
    .byte $56, $59, $5C, $5F, $62, $65, $68, $6B, $6F, $72, $75, $79, $7C, $80, $83, $87
    .byte $8B, $8F, $93, $97, $9B, $A0, $A4, $A9, $AE, $B4, $B9, $C0, $C7, $CE, $D8, $E4
