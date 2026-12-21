; worldmap/shadow.s
; C0:9550-C0:9A91  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export WorldMap_InitShadowWindow, WorldMap_UpdateShadowWindow, WorldMap_PrepareLineUploads
.export WorldMap_NmiUploadLines, WorldMap_InstallUnpacker, WorldMap_DrawInitialView
.export WorldMap_UnpackRowAt

; Shadow window set-up: shadowWindowState = 0, W12SEL = 0; builds 16 shape lines in
; shadowWindowLines+2 (left = $80 - w, right = w | $80, w from WorldMap_ShadowScaleTables), then
; the window-off pair (1, 0) at +0 and at +32 (over the 16th line), and DMA channel 7 from
; WorldMap_ShadowHdmaParams.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_InitShadowWindow:
    sep #$30
    .a8
    .i8
    lda #$00
    sta z:shadowWindowState
    sta a:W12SEL
    ldx #$00
    ldy #$00
@lineLoop:
    lda a:.loword(WorldMap_ShadowScaleTables),y
    sta z:shadowHalfWidth
    ora #$80
    sta a:shadowWindowLines+3,x
    lda #$80
    sec
    sbc z:shadowHalfWidth
    sta a:shadowWindowLines+2,x
    inx
    inx
    iny
    cpx #$20
    bcc @lineLoop
    lda #$01
    sta a:shadowWindowLines
    sta a:shadowWindowLines+32
    lda #$00
    sta a:shadowWindowLines+1
    sta a:shadowWindowLines+33
    ldx #$00
@dmaParamLoop:
    lda a:.loword(WorldMap_ShadowHdmaParams),x
    sta a:DMAP7,x
    inx
    cpx #$08
    bcc @dmaParamLoop
    rts

; DMA channel 7 register values for the shadow window (8 bytes).
WorldMap_ShadowHdmaParams:
    .byte $41, $26, $20, $18, $00, $00, $00, $00

WorldMap_UnusedBytes2:
    .byte $00, $00, $00, $00

; Shadow under Flammie in the perspective view: skipped in the overhead view, in scripted flight
; and while shadowWindowState is nonzero, and at altitude $70 or more. Picks shadowLine and a width
; table by altitude (WorldMap_ShadowLineByAltitude / WorldMap_ShadowWidthTables), a scale table
; (WorldMap_ShadowScaleTables; +$20 on alternate 8-frame spans while Up/Down is held without
; Left/Right, +$10 moving backward) and a centre table by Left/Right
; (WorldMap_ShadowCentreTables), writes shadowHdmaTable and the 16 lines of shadowWindowLines,
; A1TL7 = $20, and sets shadowWindowState = 1 (the NMI turns the window on).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UpdateShadowWindow:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:flightView
    bpl @perspective
@return:
    rts
@perspective:
    lda z:autoFlightActive              ; 16-bit lda: autoFlightSigns (the next byte) counts too
    bne @return
    ldx z:shadowWindowState
    bne @return
    lda #shadowWindowLines
    sta a:shadowHdmaTable+1
    sta a:shadowHdmaTable+4
    lda #shadowWindowLines+2
    sta a:shadowHdmaTable+7
    lda #.loword(WorldMap_ShadowScaleTables)
    sta z:shadowScalePtr
    sep #$20
    .a8
    lda z:joypadHeld+1
    and #.hibyte(JOY_RIGHT|JOY_LEFT)
    bne @checkAltitude
    lda z:joypadHeld+1
    and #.hibyte(JOY_DOWN|JOY_UP)
    beq @checkAltitude
    rep #$20
    .a16
    lda z:frameCounter
    asl a
    asl a
    and #$0020
    clc
    adc z:shadowScalePtr
    sta z:shadowScalePtr
    sep #$20
    .a8
@checkAltitude:
    lda z:flightAltitude
    cmp #$70
    bcs @return
    lsr a
    lsr a
    sec
    sbc #$04
    tax
    cpx #$18
    bcc @lineByAltitude
    ldx #$17
@lineByAltitude:
    lda a:.loword(WorldMap_ShadowLineByAltitude),x
    sta z:shadowLine
    txa
    cmp #$10
    bcc @widthTable
    lda #$0F
    tax
@widthTable:
    asl a
    asl a
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    adc #.loword(WorldMap_ShadowWidthTables)
    sta z:shadowWidthPtr
    sep #$20
    .a8
    lda #$00
    sta z:shadowLineHigh
    lda #$00
    sta a:shadowHdmaTable+9
    lda #$91
    sta a:shadowHdmaTable+6
    lda #$7F
    sta a:shadowHdmaTable
    lda z:shadowLine
    sec
    sbc #$8F
    sta a:shadowHdmaTable+3
    lda #$20
    sta a:A1TL7
    lda #$01
    sta z:shadowWindowState
    sep #$30
    lda z:joypadHeld+1
    tay
    and #.hibyte(JOY_RIGHT|JOY_LEFT)
    tax
    lda z:moveDirection
    cmp #.hibyte(JOY_DOWN)
    bne @pickCentre
    rep #$20
    .a16
    lda z:shadowScalePtr
    clc
    adc #$0010
    sta z:shadowScalePtr
@pickCentre:
    rep #$20
    lda #.loword(WorldMap_ShadowCentreTables)
    cpx #$00
    beq @storeCentre
    lda #.loword(WorldMap_ShadowCentreTables+$10)
    cpx #$02
    beq @storeCentre
    lda #.loword(WorldMap_ShadowCentreTables+$20)
@storeCentre:
    sta z:shadowCentrePtr
    lda #shadowWindowLines+2
    sta z:shadowLinePtr
    lda #$0001
    ldy #$20
@clearLoop:
    sta (shadowLinePtr),y
    dey
    dey
    bpl @clearLoop
    stz z:shadowRow
    sep #$20
    .a8
@rowLoop:
    ldy z:shadowRow
    lda (shadowWidthPtr),y
    beq @nextRow
    tax
    lda (shadowScalePtr),y
    sta a:WRMPYA
    stx a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYL
    asl a
    lda a:RDMPYH
    rol a
    sta z:shadowHalfWidth
    clc
    adc (shadowCentrePtr),y
    xba
    lda (shadowCentrePtr),y
    sec
    sbc z:shadowHalfWidth
    rep #$20
    .a16
    ldy #$00
    sta (shadowLinePtr),y
    sep #$20
    .a8
    inc z:shadowLinePtr
    inc z:shadowLinePtr
@nextRow:
    inc z:shadowRow
    lda z:shadowRow
    cmp #$10
    bcc @rowLoop
    rts

WorldMap_ShadowCentreTables:
    .byte $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80
    .byte $70, $72, $74, $76, $78, $7A, $7C, $7E, $80, $82, $84, $85, $87, $88, $89, $8A
    .byte $90, $8E, $8C, $8A, $88, $86, $84, $82, $80, $7E, $7D, $7B, $7A, $78, $77, $75

WorldMap_ShadowScaleTables:
    .byte $02, $03, $05, $04, $07, $0A, $05, $08, $0A, $0C, $0E, $03, $03, $02, $02, $01
    .byte $01, $02, $02, $03, $03, $0E, $0C, $0A, $08, $05, $0A, $07, $04, $05, $03, $02
    .byte $01, $03, $05, $04, $05, $08, $05, $06, $08, $0A, $0B, $03, $03, $02, $02, $01
    .byte $01, $02, $02, $03, $03, $0B, $0A, $08, $06, $05, $08, $05, $04, $05, $03, $01

WorldMap_ShadowLineByAltitude:
    .byte $97, $A6, $AC, $B1, $B5, $B9, $BD, $C1, $C4, $C8, $CB, $CF
    .byte $D2, $D5, $D7, $D9, $DB, $DD, $DF, $E1, $E3, $E5, $E7, $E9

WorldMap_ShadowWidthTables:
    .byte $A4, $00, $00, $AA, $00, $00, $B0, $00, $B4, $00, $B8, $00, $BC, $00, $C0, $C4
    .byte $A0, $00, $00, $A6, $00, $00, $AC, $00, $B0, $00, $B4, $B6, $00, $BA, $BD, $C0
    .byte $9C, $00, $00, $A2, $00, $A6, $00, $AB, $AE, $00, $B3, $B5, $00, $B8, $B9, $BA
    .byte $98, $00, $9C, $00, $A0, $00, $A2, $A4, $00, $A8, $AA, $00, $AE, $B0, $B2, $B5
    .byte $94, $96, $00, $9A, $9C, $00, $A0, $A3, $00, $A6, $A8, $00, $AB, $AC, $AE, $B0
    .byte $90, $92, $00, $96, $98, $00, $9C, $9E, $00, $A1, $A2, $00, $A6, $A8, $AA, $AC
    .byte $8C, $00, $90, $91, $00, $95, $97, $9A, $00, $9E, $A0, $A2, $A3, $A4, $A6, $A8
    .byte $8A, $00, $8E, $90, $00, $94, $96, $98, $00, $9B, $9D, $9F, $A0, $A1, $A3, $A4
    .byte $88, $89, $00, $8C, $8D, $8F, $90, $00, $96, $98, $99, $9C, $9D, $9E, $9F, $A0
    .byte $86, $87, $00, $8A, $8B, $8C, $8E, $00, $92, $93, $95, $97, $98, $9A, $9B, $9C
    .byte $83, $84, $85, $00, $88, $89, $8A, $8B, $8C, $8E, $90, $91, $92, $94, $95, $96
    .byte $80, $81, $82, $00, $84, $85, $86, $87, $88, $89, $8A, $8B, $8C, $8D, $8E, $90
    .byte $7C, $7D, $7D, $7E, $7F, $7F, $80, $81, $82, $82, $83, $84, $85, $85, $86, $88
    .byte $78, $79, $7A, $7B, $7C, $7D, $7E, $7E, $7F, $7F, $80, $80, $81, $82, $83, $84
    .byte $70, $71, $72, $73, $74, $75, $76, $77, $78, $79, $7A, $7B, $7C, $7D, $7E, $7F
    .byte $70, $71, $72, $73, $74, $75, $76, $77, $78, $79, $7A, $7B, $7C, $7D, $7E, $7F

; Unpacks the world map row and column requested this frame (for the NMI).
; Entered with A 16-bit, X/Y 8-bit (traced); ends with jmp WorldMap_PrepareColumn.
WorldMap_PrepareLineUploads:
    jsr WorldMap_PrepareRow
    jmp WorldMap_PrepareColumn

; NMI part: when the frame is finished (nmiRequest bit 7), uploads the prepared
; Mode 7 column and row.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_NmiUploadLines:
    sep #$20
    .a8
    bit z:nmiRequest
    bpl @return
    jsr WorldMap_UploadColumn
    jmp WorldMap_UploadRow
@return:
    rts

; Uploads the prepared column ($0B80, 128 bytes, VRAM increment 128) to
; columnUploadVram when columnDrawRequest = $FF.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UploadColumn:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:columnDrawRequest
    bmi @upload
    rts
@upload:
    ldx #$00
    stx z:columnDrawRequest
    ldx #$03
    stx a:VMAIN
    lda #DMAP_1REG | (<VMDATAL << 8)
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #.loword(columnTileBuffer)
    sta a:A1TL7
    lda z:columnUploadVram
    sta a:VMADDL
    lda #$0080
    sta a:DASL7
    ldx #DMA_CH7
    stx a:MDMAEN
    rts

; Uploads the prepared row from bank $7F (rowUploadSource) to rowUploadVram,
; in two parts where it wraps at 128 tiles, when rowDrawRequest = $FF.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UploadRow:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:rowDrawRequest
    bmi @upload
    rts
@upload:
    ldx #$00
    stx z:rowDrawRequest
    ldx #$00
    stx a:VMAIN
    lda #DMAP_1REG | (<VMDATAL << 8)
    sta a:DMAP7
    ldx #$7F
    stx a:A1B7
    lda z:rowUploadSource
    sta a:A1TL7
    lda z:rowUploadVram
    sta a:VMADDL
    and #$007F
    eor #$007F
    inc a
    sta a:DASL7
    ldx #DMA_CH7
    stx a:MDMAEN
    cmp #$0080
    bne @wrapPart
    rts
@wrapPart:
    eor #$007F
    inc a
    sta a:DASL7
    lda z:rowUploadVram
    and #$3F80
    sta a:VMADDL
    lda z:rowUploadSource
    and #$01FF
    cmp #$0180
    bcc @startSecond
    lda z:rowUploadSource
    and #$FE00
    sta a:A1TL7
@startSecond:
    ldx #DMA_CH7
    stx a:MDMAEN
    rts

; Row request 1/2: unpacks the world map row 63 below / 64 above the position
; into the ring at 7F:0000, sets rowUploadSource/Vram, rowDrawRequest = $FF.
; Entered with A 16-bit, X/Y 8-bit (traced); ends with bra @unpackRow.
WorldMap_PrepareRow:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:rowDrawRequest
    bne @requested
@return:
    rts
@requested:
    bmi @return
    cpx #$01
    bne @rowAbove
    lda z:flightY
    lsr a
    lsr a
    lsr a
    clc
    adc #$003F
@unpackRow:
    pha
    jsr WorldMap_UnpackRow
    rep #$20
    pla
    xba
    asl a
    and #$FE00
    sta z:rowUploadSource
    lda z:flightX
    lsr a
    lsr a
    lsr a
    sec
    sbc #$0040
    and #$01FF
    ora z:rowUploadSource
    sta z:rowUploadSource
    and #$007F
    sta z:rowUploadVram
    lda z:rowUploadSource
    lsr a
    lsr a
    and #$3F80
    ora z:rowUploadVram
    sta z:rowUploadVram
    sep #$10
    ldx #$FF
    stx z:rowDrawRequest
    rts
@rowAbove:
    lda z:flightY
    lsr a
    lsr a
    lsr a
    sec
    sbc #$0040
    bra @unpackRow

; Column request 1/2: gathers the 128 tiles of the column 63 right / 64 left of the position from
; worldTileRing (stride $200) into columnTileBuffer, sets columnUploadVram and
; columnDrawRequest = $FF. Uses columnGatherPtr (z:$00-$02).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_PrepareColumn:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx z:columnDrawRequest
    bne @requested
@return:
    rts
@requested:
    bmi @return
    cpx #$01
    bne @columnLeft
    lda z:flightX
    lsr a
    lsr a
    lsr a
    clc
    adc #$003F
    bra @setColumn
@columnLeft:
    lda z:flightX
    lsr a
    lsr a
    lsr a
    sec
    sbc #$0040
@setColumn:
    and #$01FF
    sta z:columnGatherPtr
    and #$007F
    sta z:columnUploadVram
    sep #$30
    .a8
    lda #$7F
    sta z:columnGatherPtr+2
    ldx #$00
@gatherLoop:
    lda [columnGatherPtr]
    sta a:columnTileBuffer,x
    lda z:columnGatherPtr+1
    clc
    adc #$02
    sta z:columnGatherPtr+1
    inx
    bpl @gatherLoop
    ldx #$FF
    stx z:columnDrawRequest
    rts

; Copies WorldMap_RowUnpacker (64 bytes) to RAM $0B00.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_InstallUnpacker:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx #$3E
@copyLoop:
    lda a:.loword(WorldMap_RowUnpacker),x
    sta a:rowUnpackerRam,x
    dex
    dex
    bpl @copyLoop
    rts

; Draws the first view: installs the unpacker, unpacks and uploads 128 rows
; around the position, then scrolls the sky 64 steps to fill both sky layers.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
WorldMap_DrawInitialView:
    rep #$20
    .a16
    sep #$10
    .i8
    jsr WorldMap_InstallUnpacker
    ldx #$80
    lda z:flightY
    pha
@rowLoop:
    phx
    ldy #$02
    sty z:rowDrawRequest
    jsr WorldMap_PrepareRow
    jsr WorldMap_UploadRow
    rep #$20
    sep #$10
    plx
    lda z:flightY
    clc
    adc #$0008
    sta z:flightY
    dex
    bne @rowLoop
    pla
    sta z:flightY
    lda z:flightHeading
    sec
    sbc #$0100
    and #$03FF
    sta z:flightHeading
    ldx #$40
    stx z:skyStepsLeft
@skyLoop:
    rep #$20
    sep #$10
    lda #$0004
    clc
    adc z:flightHeading
    and #$03FF
    sta z:flightHeading
    ldy #$04
    ldx #$00
    jsr WorldMap_ScrollSky
    rep #$20
    sep #$10
    jsr WorldMap_UploadSkyColumns
    sep #$20
    .a8
    dec z:skyStepsLeft
    bne @skyLoop
    rts

; Unpacks world map row A (9 bits) into the ring at 7F:(row & $7F) << 9 and
; falls into WorldMap_UnpackRowAt. Sets D = $0B00; returns with D = 0.
; Entered with A 16-bit, X/Y 8-bit (traced); falls through into the next routine.
WorldMap_UnpackRow:
    rep #$30
    .a16
    .i16
    and #$01FF
    tay
    lda #$0B00
    tcd
    tya
    xba
    asl a
    and #$FE00
    sta a:WMADDL

; Unpacks world map row Y through WMDATA into WRAM bank $7F at the address already in WMADDL:
; source = WorldMap_RowPointers[row] (high byte patched into the unpacker's two lda operands,
; unpackLiteralSrc / unpackRunSrc; low byte = start Y), bank $C6 or $C7 from bit (row & 7) of
; WorldMap_RowBanks[row >> 3]; WMADDH = 1; then runs the unpacker at rowUnpackerRam with X = 511
; and DB = that bank. In: Y = row, D = $0B00, WMADDL set, 16-bit A/X/Y. Out: D = 0, DB restored.
WorldMap_UnpackRowAt:
    tya
    asl a
    tax
    lda f:WorldMap_RowPointers,x
    tax
    .a16
    and #$FF00
    sta z:<unpackLiteralSrc
    sta z:<unpackRunSrc
    txa
    and #$00FF
    sta z:<unpackRowStart
    tya
    lsr a
    lsr a
    lsr a
    tax
    sep #$30
    .a8
    .i8
    lda #$01
    sta a:WMADDH
    lda f:WorldMap_RowBanks,x
    sta z:<unpackRowBankBits
    tya
    and #$07
    tax
    bne @shiftBit
    lda z:<unpackRowBankBits
    bra @setBank
@shiftBit:
    lda z:<unpackRowBankBits
@shiftLoop:
    lsr a
    dex
    bne @shiftLoop
@setBank:
    and #$01
    ora #$C6
    sta z:<unpackRowBank
    sep #$30
    lda z:<unpackRowBank
    phb
    pha
    plb
    rep #$10
    .i16
    ldy z:<unpackRowStart
    ldx #$01FF
    stz z:<(unpackRowStart+1)
    jsr .loword(rowUnpackerRam)
    sep #$20
    plb
    rep #$20
    .a16
    lda #$0000
    tcd
    rts

; World map row unpacker; this copy is never run, it runs at RAM $0B00. Byte
; < $C0 = literal, else (b & $3F) + 1 copies of the next byte, to WMDATA.
; The two lda operands ($8400) are patched by WorldMap_UnpackRowAt.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
WorldMap_RowUnpacker:
    lda a:$8400,y                       ; operand patched at run time by WorldMap_UnpackRowAt (unpackLiteralSrc)
    .a8
    cmp #$C0
    bcs @run
    sta f:WMDATA
    iny
    dex
    bpl WorldMap_RowUnpacker
    bmi @done
@run:
    and #$3F
    sta z:<unpackRunLength
    iny
    lda a:$8400,y                       ; operand patched at run time by WorldMap_UnpackRowAt (unpackRunSrc)
    iny
    phy
    ldy z:<unpackRunLength
@runLoop:
    sta f:WMDATA
    dey
    bpl @runLoop
    ply
    rep #$20
    .a16
    txa
    clc
    sbc z:<unpackRunLength
    tax
    sep #$20
    .a8
    bpl WorldMap_RowUnpacker
@done:
    rts
