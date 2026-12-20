; engine/engine_c0c524.s
; C0:C524-C0:D1FE  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Map_LoadNpcPalettes, Map_UpdateScrollRequests, Map_UploadTilemapStrips
.export Map_DrawFirstScreenFar, Map_BuildLayers, Map_RefreshLayersFar, Map_DrawScreenFar
.export Camera_Move

; Header byte 7: mapEntityMode, then four NPC palettes from Map_NpcPaletteSets.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_LoadNpcPalettes:
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    pha
    cmp #$FF
    lda #$00
    ror a
    sta z:mapEntityMode
    pla
    rep #$30
    .a16
    .i16
    and #$007F
    asl a
    asl a
    tax
    lda f:Map_NpcPaletteSets,x
    ldy #$0082
    jsr Map_CopySpritePalette
    lda f:data_C82E01,x
    ldy #$00A2
    jsr Map_CopySpritePalette
    lda f:data_C82E02,x
    ldy #$00C2
    jsr Map_CopySpritePalette
    lda f:data_C82E03,x
    ldy #$00E2
    jsr Map_CopySpritePalette
    plb
    rts

; Copies sprite palette A (30 bytes from C8:1000) to spritePaletteShadow and
; spritePaletteCopy at Y.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts.
Map_CopySpritePalette:
    phx
    sep #$20
    .a8
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    lda #$0F
    sta z:$00
    stz z:$01
    rep #$20
    .a16
    lda z:$98
    beq @loc_C0C586
    tya
    eor #$0080
    tay
@loc_C0C586:
    lda f:RDMPYL
    tax
@loc_C0C58B:
    lda f:Pal_Sprites,x
    sta a:spritePaletteShadow,y
    sta a:$DF00,y
    iny
    iny
    inx
    inx
    dec z:$00
    bne @loc_C0C58B
    plx
    rts

; Compares the cameras with drawn* in 16-pixel steps and sets rowDrawRequest /
; columnDrawRequest (bits 0-1 layer 1, 2-3 layer 2), then builds the strips.
; Entered with A 16-bit, X/Y 16-bit (traced); ends with jmp Map_BuildRequestedColumns.
Map_UpdateScrollRequests:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$00
    txy
    lda z:drawnX1
    bne @loc_C0C5BA
    lda z:cameraX1
    and #$FFF0
    beq @loc_C0C5D6
    sta z:drawnX1
    cmp #$0010
    beq @loc_C0C5D5
    bne @loc_C0C5D4
@loc_C0C5BA:
    lda z:cameraX1
    and #$FFF0
    bne @loc_C0C5CC
    lda z:drawnX1
    stz z:drawnX1
    cmp #$0010
    beq @loc_C0C5D4
    bne @loc_C0C5D5
@loc_C0C5CC:
    cmp z:drawnX1
    beq @loc_C0C5D6
    sta z:drawnX1
    bpl @loc_C0C5D5
@loc_C0C5D4:
    inx
@loc_C0C5D5:
    inx
@loc_C0C5D6:
    lda z:drawnY1
    bne @loc_C0C5EA
    lda z:cameraY1
    and #$FFF0
    beq @loc_C0C606
    sta z:drawnY1
    cmp #$0010
    beq @loc_C0C605
    bne @loc_C0C604
@loc_C0C5EA:
    lda z:cameraY1
    and #$FFF0
    bne @loc_C0C5FC
    lda z:drawnY1
    stz z:drawnY1
    cmp #$0010
    beq @loc_C0C604
    bne @loc_C0C605
@loc_C0C5FC:
    cmp z:drawnY1
    beq @loc_C0C606
    sta z:drawnY1
    bpl @loc_C0C605
@loc_C0C604:
    iny
@loc_C0C605:
    iny
@loc_C0C606:
    stx z:columnDrawRequest
    sty z:rowDrawRequest
    ldx z:layer2Present
    beq @loc_C0C68C
    ldx #$00
    txy
    lda z:drawnX2
    bne @loc_C0C625
    lda z:cameraX2
    and #$FFF0
    beq @loc_C0C641
    sta z:drawnX2
    cmp #$0010
    beq @loc_C0C640
    bne @loc_C0C63F
@loc_C0C625:
    lda z:cameraX2
    and #$FFF0
    bne @loc_C0C637
    lda z:drawnX2
    stz z:drawnX2
    cmp #$0010
    beq @loc_C0C63F
    bne @loc_C0C640
@loc_C0C637:
    cmp z:drawnX2
    beq @loc_C0C641
    sta z:drawnX2
    bpl @loc_C0C640
@loc_C0C63F:
    inx
@loc_C0C640:
    inx
@loc_C0C641:
    lda z:drawnY2
    bne @loc_C0C655
    lda z:cameraY2
    and #$FFF0
    beq @loc_C0C671
    sta z:drawnY2
    cmp #$0010
    beq @loc_C0C670
    bne @loc_C0C66F
@loc_C0C655:
    lda z:cameraY2
    and #$FFF0
    bne @loc_C0C667
    lda z:drawnY2
    stz z:drawnY2
    cmp #$0010
    beq @loc_C0C66F
    bne @loc_C0C670
@loc_C0C667:
    cmp z:drawnY2
    beq @loc_C0C671
    sta z:drawnY2
    bpl @loc_C0C670
@loc_C0C66F:
    iny
@loc_C0C670:
    iny
@loc_C0C671:
    sep #$20
    .a8
    lda z:bgModeShadow
    bit #$04
    beq @loc_C0C67E
    stz z:columnDrawRequest
    stz z:rowDrawRequest
    rts
@loc_C0C67E:
    txa
    asl a
    asl a
    ora z:columnDrawRequest
    sta z:columnDrawRequest
    tya
    asl a
    asl a
    ora z:rowDrawRequest
    sta z:rowDrawRequest
@loc_C0C68C:
    jsr Map_BuildRequestedRows
    jmp Map_BuildRequestedColumns

; NMI: DMA of the built strips: columns (VMAIN $81) from 7F:D200/D280, rows
; (VMAIN $80, split at the 32-tile wrap) from 7F:D000/D100.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_UploadTilemapStrips:
    sep #$20
    .a8
    rep #$10
    .i16
    stz a:DASH7
    lda #$7F
    sta a:A1B7
    ldx #$1801
    stx a:DMAP7
    lda #$81
    sta a:VMAIN
    lda z:columnDrawRequest
    bpl @loc_C0C6D2
    ldx #$D200
    stx a:A1TL7
    ldx z:column1Vram
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    ldx z:column1Vram
    inx
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
@loc_C0C6D2:
    bit z:columnDrawRequest
    bvc @loc_C0C6FB
    ldx #$D280
    stx a:A1TL7
    ldx z:column2Vram
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    ldx z:column2Vram
    inx
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
@loc_C0C6FB:
    stz z:columnDrawRequest
    lda #$80
    sta a:VMAIN
    lda z:rowDrawRequest
    bpl @loc_C0C761
    ldx #$D000
    stx a:A1TL7
    ldx z:row1Vram
    stx a:VMADDL
    lda z:row1LengthA
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    rep #$20
    .a16
    lda z:row1Vram
    ora #$0020
    sta z:row1Vram
    eor #$0420
    and #$FFE0
    sta a:VMADDL
    sep #$20
    .a8
    lda z:row1LengthB
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    ldx z:row1Vram
    stx a:VMADDL
    lda z:row1LengthA
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    lda z:row1LengthB
    sta a:DASL7
    rep #$20
    .a16
    lda z:row1Vram
    eor #$0400
    and #$FFE0
    sta a:VMADDL
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
@loc_C0C761:
    bit z:rowDrawRequest
    bvc @loc_C0C7C0
    ldx #$D100
    stx a:A1TL7
    ldx z:row2Vram
    stx a:VMADDL
    lda z:row2LengthA
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    rep #$20
    .a16
    lda z:row2Vram
    ora #$0020
    sta z:row2Vram
    eor #$0420
    and #$FFE0
    sta a:VMADDL
    sep #$20
    .a8
    lda z:row2LengthB
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    ldx z:row2Vram
    stx a:VMADDL
    lda z:row2LengthA
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    lda z:row2LengthB
    sta a:DASL7
    rep #$20
    .a16
    lda z:row2Vram
    eor #$0400
    and #$FFE0
    sta a:VMADDL
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
@loc_C0C7C0:
    stz z:rowDrawRequest
    rts

; Builds the requested rows, or a pending row when none is requested.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Map_BuildRequestedRows:
    sep #$30
    .a8
    .i8
    lda z:rowDrawRequest
    beq loc_C0C7CE
    cmp #$C0
    bcc loc_C0C7D5

; The rts shared by Map_BuildRequestedRows and the request handlers after it.
Map_BuildRowsDone:
    rts

loc_C0C7CE:
    lda z:pendingRowFlags
    beq Map_BuildRowsDone
    brl Map_BuildPendingRow

loc_C0C7D5:
    tax
    phb
    .a8
    lda #$7F
    pha
    plb
    txa
    jsr Map_BuildRows
    sep #$20
    plb
    rts

; Row requests: layer 1 row (Map_BuildRowLayer1), layer 2 row (Map_BuildRowLayer2).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_BuildRows:
    .a8
    and #$03
    beq @loc_C0C7FE
    cmp #$02
    rep #$20
    .a16
    lda #$0000
    bcs @loc_C0C7F3
    lda #$00F0
@loc_C0C7F3:
    sta z:$00
    jsr Map_BuildRowLayer1
    sep #$20
    .a8
    lda #$80
    tsb z:rowDrawRequest
@loc_C0C7FE:
    sep #$30
    .i8
    lda z:rowDrawRequest
    lsr a
    lsr a
    and #$03
    beq Map_BuildRowsDone
    cmp #$02
    rep #$20
    .a16
    lda #$0000
    bcs @loc_C0C814
    lda #$00F0
@loc_C0C814:
    sta z:$00
    jsr Map_BuildRowLayer2
    sep #$20
    .a8
    lda #$40
    tsb z:rowDrawRequest
    rts

; Builds the row queued in pendingRowFlags / pendingRowOffset.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_BuildPendingRow:
    phb
    .a8
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    lda z:pendingRowOffset
    and #$00FF
    sta z:$00
    sep #$20
    .a8
    sec
    sbc #$10
    sta z:pendingRowOffset
    bit z:pendingRowFlags
    lda z:pendingRowFlags
    bvc @loc_C0C841
    eor #$40
    sta z:pendingRowFlags
    bra @loc_C0C843
@loc_C0C841:
    stz z:pendingRowFlags
@loc_C0C843:
    bmi @loc_C0C84E
    lda #$80
    sta z:rowDrawRequest
    jsr Map_BuildRowLayer1
    bra @loc_C0C855
@loc_C0C84E:
    lda #$40
    sta z:rowDrawRequest
    jsr Map_BuildRowLayer2
@loc_C0C855:
    sep #$20
    plb
    rts

; Builds one layer 1 row of tilemap words in 7F:D000 / D044 from the metatiles.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Map_BuildRowLayer1:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:cameraY1
    clc
    adc z:$00
    cmp z:layer1PixelHeight
    bcc @rowWrapped
    sbc z:layer1PixelHeight
@rowWrapped:
    and #$07F0
    asl a
    asl a
    asl a
    adc z:layer1Origin
    sta z:$10
    lda z:cameraX1
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:$04
    rep #$20
    .a16
    lda z:$00
    clc
    adc z:bg1ScrollY
    and #$00F0
    asl a
    asl a
    ora #$5000
    sta z:row1Vram
    lda z:bg1ScrollX
    sep #$30
    .a8
    lsr a
    lsr a
    lsr a
    and #$1E
    pha
    ora z:row1Vram
    sta z:row1Vram
    pla
    asl a
    adc #$04
    sta z:row1LengthB
    sec
    sbc #$04
    eor #$3F
    inc a
    sta z:row1LengthA
    xba
    beq @startRow
    lda #$04
    tsb z:row1Vram+1
@startRow:
    ldx #$00
@cellLoop:
    sep #$30
    ldy z:$04
    tya
    inc a
    sta z:$04
    cmp z:layer1Width
    bcc @columnWrapped
    sbc z:layer1Width
    sta z:$04
@columnWrapped:
    lda ($10),y
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    asl a
    tay
    lda a:$C000,y
    sta a:$D000,x
    lda a:$C004,y
    sta a:$D044,x
    inx
    inx
    lda a:$C002,y
    sta a:$D000,x
    lda a:$C006,y
    sta a:$D044,x
    inx
    inx
    cpx #$0044
    bcc @cellLoop
    rts

; Builds the requested columns.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Map_BuildRequestedColumns:
    sep #$30
    .a8
    .i8
    lda z:columnDrawRequest
    beq Map_BuildColumnsDone
    cmp #$C0
    bcc loc_C0C8FA

; The rts shared by Map_BuildRequestedColumns and the request handlers after it.
Map_BuildColumnsDone:
    rts

loc_C0C8FA:
    tax
    phb
    .a8
    lda #$7F
    pha
    plb
    txa
    jsr Map_BuildColumns
    sep #$20
    plb
    rts

; Column requests: layer 1 and layer 2.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_BuildColumns:
    .a8
    and #$03
    beq @loc_C0C923
    cmp #$02
    rep #$20
    .a16
    lda #$0000
    bcs @loc_C0C918
    lda #$0100
@loc_C0C918:
    sta z:$00
    jsr Map_BuildColumnLayer1
    sep #$20
    .a8
    lda #$80
    tsb z:columnDrawRequest
@loc_C0C923:
    sep #$30
    .i8
    lda z:columnDrawRequest
    lsr a
    lsr a
    and #$03
    beq Map_BuildColumnsDone
    cmp #$02
    rep #$20
    .a16
    lda #$0000
    bcs @loc_C0C939
    lda #$0100
@loc_C0C939:
    sta z:$00
    jsr Map_BuildColumnLayer2
    sep #$20
    .a8
    lda #$40
    tsb z:columnDrawRequest
    rts

; Builds one layer 1 column of tilemap words in 7F:D200.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Map_BuildColumnLayer1:
    sep #$30
    .a8
    .i8
    rep #$20
    .a16
    lda z:cameraY1
    and #$07F0
    sta z:$04
    asl a
    asl a
    asl a
    adc z:layer1Origin
    sta z:$10
    lda z:layer1PixelHeight
    sec
    sbc z:$04
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$04
    lda z:cameraX1
    clc
    adc z:$00
    cmp z:layer1PixelWidth
    bcc @loc_C0C96D
    sbc z:layer1PixelWidth
@loc_C0C96D:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$1A
    sep #$20
    .a8
    ora z:$10
    sta z:$10
    rep #$20
    .a16
    lda z:bg1ScrollX
    clc
    adc z:$00
    sep #$20
    .a8
    lsr a
    lsr a
    lsr a
    and #$1E
    sta z:column1Vram
    xba
    lsr a
    lda #$50
    bcc @loc_C0C991
    lda #$54
@loc_C0C991:
    sta z:column1Vram+1
    lda #$10
    sta z:$00
    stz z:$01
    lda z:bg1ScrollY
    lsr a
    lsr a
    and #$FC
    tax
    rep #$30
    .a16
    .i16
@loc_C0C9A2:
    lda ($10)
    and #$00FF
    asl a
    asl a
    asl a
    tay
    lda z:$10
    clc
    adc #$0080
    sta z:$10
    dec z:$04
    bne @loc_C0C9BD
    lda z:layer1Origin
    ora z:$1A
    sta z:$10
@loc_C0C9BD:
    lda a:$C000,y
    sta a:$D200,x
    lda a:$C002,y
    sta a:$D240,x
    inx
    inx
    lda a:$C004,y
    sta a:$D200,x
    lda a:$C006,y
    sta a:$D240,x
    inx
    inx
    cpx #$0040
    bcc @loc_C0C9E1
    ldx #$0000
@loc_C0C9E1:
    dec z:$00
    bne @loc_C0C9A2
    rts

; Far entry of Map_DrawFirstScreen (Screen_ReloadState).
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rtl.
Map_DrawFirstScreenFar:
    jsr Map_DrawFirstScreen
    rtl

; Assembles the layers (Map_LoadFrames, Map_NumberTriggerTiles) and centres the
; camera on the door target (or C1:CD17 when mapChangeFlags bit 7).
; Entered with A 16-bit, X/Y 16-bit (traced); falls through into the next routine.
Map_BuildLayers:
    sep #$20
    .a8
    stz z:layer1Width
    stz z:layer2Width
    stz z:layer2Present
    jsr Map_LoadFrames
    jsr Map_NumberTriggerTiles
    rep #$20
    .a16
    sep #$10
    .i8
    lda #$0000
    sta z:layer1Origin
    lda #$4000
    sta z:layer2Origin
    ldx z:mapChangeFlags
    bpl @loc_C0CA10
    jsl Camera_RestoreSaved
    bra Map_DrawFirstScreen
@loc_C0CA10:
    lda z:doorTargetX
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sec
    sbc #$0078
    bpl @loc_C0CA21
    adc z:layer1PixelWidth
@loc_C0CA21:
    sta z:cameraX1
    pha
    and #$FFF0
    sta z:drawnX1
    pla
    ldx z:layer2Present
    beq @loc_C0CA3D
@loc_C0CA2E:
    cmp z:layer2PixelWidth
    bcc @loc_C0CA36
    sbc z:layer2PixelWidth
    bra @loc_C0CA2E
@loc_C0CA36:
    sta z:cameraX2
    and #$FFF0
    sta z:drawnX2
@loc_C0CA3D:
    sep #$20
    .a8
    lda z:doorTargetY
    lsr a
    ror z:doorOnLayer2
    rep #$20
    .a16
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sec
    sbc #$0068
    bpl @loc_C0CA55
    adc z:layer1PixelHeight
@loc_C0CA55:
    sta z:cameraY1
    pha
    and #$FFF0
    sta z:drawnY1
    pla
    ldx z:layer2Present
    beq Map_DrawFirstScreen
@loc_C0CA62:
    cmp z:layer2PixelHeight
    bcc @loc_C0CA6A
    sbc z:layer2PixelHeight
    bra @loc_C0CA62
@loc_C0CA6A:
    sta z:cameraY2
    and #$FFF0
    sta z:drawnY2

; Draws the first 16 rows of both layers with the display off.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Map_DrawFirstScreen:
    rep #$20
    .a16
    sep #$10
    .i8
    lda z:cameraX1
    and #$000F
    sta z:bg1ScrollX
    lda z:cameraX2
    and #$000F
    sta z:bg2ScrollX
    lda z:cameraY1
    pha
    and #$000F
    sta z:bg1ScrollY
    pha
    lda z:cameraY2
    pha
    and #$000F
    sta z:bg2ScrollY
    pha
    ldx #$10
@loc_C0CA97:
    phx
    ldx #$02
    ldy z:layer2Present
    beq @loc_C0CAA0
    ldx #$0A
@loc_C0CAA0:
    stx z:rowDrawRequest
    ldx #$00
    stx z:columnDrawRequest
    jsr Map_BuildRequestedRows
    jsr Map_UploadTilemapStrips
    jsr Map_AdvanceDrawRow
    sep #$10
    plx
    dex
    bne @loc_C0CA97
    rep #$20
    sep #$10
    pla
    sta z:bg2ScrollY
    pla
    sta z:cameraY2
    pla
    sta z:bg1ScrollY
    pla
    sta z:cameraY1
    rts

; Moves the row being drawn 16 pixels down (both layers).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Map_AdvanceDrawRow:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:cameraY1
    clc
    adc #$0010
    cmp z:layer1PixelHeight
    bcc @loc_C0CAD6
    sbc z:layer1PixelHeight
@loc_C0CAD6:
    sta z:cameraY1
    lda z:bg1ScrollY
    clc
    adc #$0010
    sta z:bg1ScrollY
    sep #$20
    .a8
    lda z:layer2Present
    beq @loc_C0CAFE
    rep #$20
    .a16
    lda z:cameraY2
    clc
    adc #$0010
    cmp z:layer2PixelHeight
    bcc @loc_C0CAF4
    sbc z:layer2PixelHeight
@loc_C0CAF4:
    sta z:cameraY2
    lda z:bg2ScrollY
    clc
    adc #$0010
    sta z:bg2ScrollY
@loc_C0CAFE:
    rts

; Far (event ops $0A and $41): saves $20-$2F, Map_RefreshLayers, restores.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rtl.
Map_RefreshLayersFar:
    sep #$20
    .a8
    lda #$00
    pha
    plb
    rep #$30
    .a16
    .i16
    php
    ldx #$000E
@loc_C0CB0B:
    lda z:$20,x
    sta a:$05F0,x
    dex
    dex
    bpl @loc_C0CB0B
    plp
    jsr Map_RefreshLayers
    rep #$30
    ldx #$000E
@loc_C0CB1D:
    lda a:$05F0,x
    sta z:$20,x
    dex
    dex
    bpl @loc_C0CB1D
    rtl

; Carry set: rebuilds the layers of the map; carry clear: draws one piece. Then
; Map_DrawScreen.
; Entered with A 16-bit, X/Y 16-bit (traced); falls through into the next routine.
Map_RefreshLayers:
    sep #$20
    .a8
    bcc @loc_C0CB33
    jsr Map_LoadFrames
    jsr Map_NumberTriggerTiles
    bra Map_DrawScreen
@loc_C0CB33:
    phb
    lda #$7F
    pha
    plb
    jsr Map_ClearStampTable
    rep #$20
    .a16
    stz z:$16
    jsr Map_DrawPiece
    plb

; Redraws the screen with the display on, a row per NMI.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_DrawScreen:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:cameraY1
    pha
    lda z:bg1ScrollY
    pha
    lda z:cameraY2
    pha
    lda z:bg2ScrollY
    pha
    ldx #$10
@loc_C0CB55:
    phx
    ldx #$02
    ldy z:layer2Present
    beq @loc_C0CB5E
    ldx #$0A
@loc_C0CB5E:
    stx z:rowDrawRequest
    ldx #$00
    stx z:columnDrawRequest
    jsr Map_BuildRequestedRows
    sep #$20
    .a8
    lda #NMI_REQUEST_WAIT
    tsb z:nmiRequest
@loc_C0CB6D:
    bit z:nmiRequest
    bne @loc_C0CB6D
    jsr Map_UploadTilemapStrips
    jsr Map_AdvanceDrawRow
    sep #$10
    plx
    dex
    bne @loc_C0CB55
    rep #$20
    .a16
    pla
    sta z:bg2ScrollY
    pla
    sta z:cameraY2
    pla
    sta z:bg1ScrollY
    pla
    sta z:cameraY1
    rts

; Far entry of Map_DrawScreen.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rtl.
Map_DrawScreenFar:
    jsr Map_DrawScreen
    rtl

; Runs each 5-byte frame of map mapId from Map_FramePointers through Map_LoadFrame.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Map_LoadFrames:
    rep #$30
    .a16
    .i16
    lda z:mapId
    asl a
    tax
    lda f:Map_FramePointers,x
    sta z:$20
    lda f:data_C85002,x
    sta z:$24
    sep #$30
    .a8
    .i8
    lda #$C8
    sta z:tsShadow
    phb
    lda #$7F
    pha
    plb
@loc_C0CBAD:
    jsr Map_LoadFrame
    rep #$30
    .a16
    .i16
    lda z:$20
    clc
    adc #$0005
    sta z:$20
    cmp z:$24
    bcc @loc_C0CBAD
    sep #$30
    .a8
    .i8
    plb
    rts

; Zeroes the stamp table 7F:FF00-FFFF.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_ClearStampTable:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx #$00
    txa
@loc_C0CBC9:
    sta a:$FF00,x
    inx
    inx
    bne @loc_C0CBC9
    rts

; One frame: layer marker, event flag range test, destination, Map_DrawPiece.
; Entered with A 16-bit, X/Y 16-bit (traced); falls through into the next routine.
Map_LoadFrame:
    jsr Map_ClearStampTable
    sep #$30
    .a8
    .i8
    stz z:$16
    stz z:$17
    ldy #$00
    lda [$20],y
    cmp #$FE
    bcc @loc_C0CC2C
    inc z:$20
    bne @loc_C0CBE8
    inc z:tmShadow
@loc_C0CBE8:
    cmp #$FF
    beq @loc_C0CC08
    ldy #$03
    lda [$20],y
    lsr a
    sta z:$9E
    iny
    lda [$20],y
    lsr a
    sta z:$9F
    xba
    lda z:$9E
    asl a
    rep #$20
    .a16
    lsr a
    sta z:layer1Origin
    sep #$20
    .a8
    stz z:$13
    bra @loc_C0CC28
@loc_C0CC08:
    lda #$40
    sta z:$13
    ldy #$03
    lda [$20],y
    lsr a
    sta z:$A2
    iny
    lda [$20],y
    lsr a
    sta z:$A3
    ora #$80
    xba
    lda z:$A2
    asl a
    rep #$20
    .a16
    lsr a
    sta z:layer2Origin
    sep #$20
    .a8
    inc z:layer2Present
@loc_C0CC28:
    ldy #$00
    lda [$20],y
@loc_C0CC2C:
    tax
    lda f:eventFlags,x
    sta z:$00
    iny
    lda [$20],y
    pha
    and #$0F
    sta z:$01
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$02
    lda z:$00
    cmp z:$02
    bcs @loc_C0CC49
@loc_C0CC48:
    rts
@loc_C0CC49:
    cmp z:$01
    beq @loc_C0CC4F
    bcs @loc_C0CC48
@loc_C0CC4F:
    iny
    lda z:$13
    and #$40
    sta z:$13
    lda [$20],y
    sta z:$00
    iny
    lda [$20],y
    lsr a
    ror z:$01
    asl a
    sta z:$12
    iny
    lda [$20],y
    lsr a
    rol z:$01
    rol z:$01
    lsr a
    ora z:$13
    sta z:$13
    ror z:$12

; Draws piece A (10 bits) into the current layer; the first piece sets the size.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra @loc_C0CD4D.
Map_DrawPiece:
    rep #$20
    .a16
    lda z:$00
    and #$03FF
    .i8
    ldx #$CD
    cmp f:MapPieces_TableAndData
    bcc @haveBank
    inx
    cmp f:data_CD0002
    bcc @haveBank
    inx
    cmp f:data_CD0004
    bcc @haveBank
    ldx #$CC
@haveBank:
    stx z:$1F
    rep #$10
    .i16
    asl a
    tax
    lda f:data_CD0004,x
    sta z:$1D
    sep #$30
    .a8
    .i8
    ldy #$00
    lda [$1D],y
    lsr a
    ror z:$00
    inc a
    sta z:$14
    iny
    lda [$1D],y
    iny
    lsr a
    rol z:$00
    rol z:$00
    inc a
    sta z:$15
    lda z:layer2Present
    bne @layer2Size
    lda z:layer1Width
    bne @sizeSet
    lda z:$14
    sta z:layer1Width
    lda z:$15
    sta z:layer1Height
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:layer1PixelHeight
    lda z:layer1Width
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:layer1PixelWidth
    sep #$20
    .a8
    bra @sizeSet
@layer2Size:
    lda z:layer2Width
    bne @sizeSet
    lda z:$14
    sta z:layer2Width
    lda z:$15
    sta z:layer2Height
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:layer2PixelHeight
    lda z:layer2Width
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:layer2PixelWidth
    sep #$20
    .a8
@sizeSet:
    rep #$10
    .i16
    lda z:$00
    and #$03
    beq @decodePiece
    ldx #$0000
@stampHeader:
    lda [$1D],y
    sta a:$FF00,x
    iny
    inx
    tya
    clc
    adc z:$1D
    sta a:$FF00,x
    inx
    lda z:$1E
    adc #$00
    sta a:$FF00,x
    inx
    lda z:$1F
    adc #$00
    sta a:$FF00,x
    inx
@skipStampTokens:
    lda [$1D],y
    iny
    cmp #$F8
    bcc @skipStampTokens
    cmp #$FF
    bne @stampHeader
@decodePiece:
    rep #$20
    .a16
    tya
    clc
    adc z:$1D
    sta z:$1D
    sep #$30
    .a8
    .i8
    bcc @noBankCarry
    inc z:$1F
@noBankCarry:
    jsr Map_DecodePieceTokens
    sep #$30
    stz z:$26
@stampLoop:
    ldx z:$26
    lda a:$FF20,x
    bne @drawStamp
    rts
@drawStamp:
    pha
    lda a:$FF22,x
    sta z:$12
    lda a:$FF23,x
    sta z:$13
    pla
    asl a
    asl a
    tax
    lda a:$FF00,x
    pha
    and #$0F
    inc a
    sta z:$14
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    sta z:$15
    lda a:$FF01,x
    sta z:$1D
    lda a:$FF02,x
    sta z:$1E
    lda a:$FF03,x
    sta z:$1F
    jsr Map_DecodePieceTokens
    sep #$30
    lda z:$26
    clc
    adc #$04
    sta z:$26
    bra @stampLoop

Map_UnreachedRts:
    .byte $60

; Token decoder of the piece format (docs/formats/maps.md).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp @loc_C0CD9B.
Map_DecodePieceTokens:
    sep #$30
    .a8
    .i8
    lda #$00
    sta z:$04
@rowStart:
    ldy z:$04
@nextToken:
    lda [$1D]
    inc z:$1D
    bne @haveToken
    inc z:$1E
    bne @haveToken
    inc z:$1F
@haveToken:
    ldy z:$04
    cmp #$C0
    bcs @tokenRepeat
    sta ($12),y
@nextCell:
    iny
    sty z:$04
    cpy z:$14
    bcc @nextToken
    tya
    sbc z:$14
    sta z:$04
    rep #$20
    .a16
    lda z:$12
    clc
    adc #$0080
    sta z:$12
    sep #$20
    .a8
    dec z:$15
    bne @rowStart
    rts
@tokenRepeat:
    cmp #$E0
    bcs @tokenE0
    pha
    and #$07
    tax
    pla
    lsr a
    lsr a
    lsr a
    and #$03
    inc a
    sta z:$02
    jmp @repeatBack
@tokenE0:
    bne @tokenCopyAbove
    lda [$1D]
    inc z:$1D
    bne @loc_C0CDEE
    inc z:$1E
    bne @loc_C0CDEE
    inc z:$1F
@loc_C0CDEE:
    ldy z:$04
    pha
    and #$80
    sta z:$00
    stz z:$01
    pla
    and #$7F
    tax
    rep #$20
    .a16
    lda z:$12
    sec
    sbc z:$00
    sbc #$0080
    sta z:$00
    sep #$20
    .a8
    jmp @copyFromAbove
@tokenCopyAbove:
    cmp #$E8
    bcs @tokenCopyBack
    and #$07
    tax
    rep #$20
    .a16
    lda z:$12
    sec
    sbc #$0080
    sta z:$00
    sep #$20
    .a8
    jmp @copyFromAbove
@tokenCopyBack:
    cmp #$F0
    bcs @tokenF0
    and #$07
    sta z:$02
    lda [$1D]
    inc z:$1D
    bne @loc_C0CE36
    inc z:$1E
    bne @loc_C0CE36
    inc z:$1F
@loc_C0CE36:
    ldy z:$04
    cmp #$80
    rol z:$02
    inc z:$02
    and #$7F
    tax
    lda z:$12
    sta z:$00
    lda z:$13
    sta z:$01
    jmp @copyBack
@tokenF0:
    bne @tokenCountUp
    lda [$1D]
    inc z:$1D
    bne @loc_C0CE5A
    inc z:$1E
    bne @loc_C0CE5A
    inc z:$1F
@loc_C0CE5A:
    ldy z:$04
    cmp #$80
    php
    and #$7F
    bra @countingRun
@tokenCountUp:
    cmp #$F8
    bcs @tokenStamp
    and #$07
    clc
    php
    bra @countingRun
@tokenStamp:
    and #$07
    pha
    asl a
    asl a
    tax
    lda a:$FF00,x
    lda z:$16
    inc z:$16
    asl a
    asl a
    tax
    lda z:$12
    clc
    adc z:$04
    sta a:$FF22,x
    lda z:$13
    sta a:$FF23,x
    pla
    ora #$80
    sta a:$FF20,x
    jmp @nextCell
@countingRun:
    tax
    dey
    lda ($12),y
    cpy #$80
    bcc @loc_C0CEAE
    tya
    clc
    adc z:$14
    tay
    rep #$20
    .a16
    lda z:$12
    sec
    sbc #$0080
    sta z:$00
    sep #$20
    .a8
    lda ($00),y
@loc_C0CEAE:
    ldy z:$04
    plp
    bcs @loc_C0CEDC
@loc_C0CEB3:
    inc a
    sta ($12),y
    iny
    cpy z:$14
    bcc @loc_C0CED4
    pha
    tya
    sbc z:$14
    tay
    sta z:$04
    rep #$20
    .a16
    lda z:$12
    clc
    adc #$0080
    sta z:$12
    sep #$20
    .a8
    pla
    dec z:$15
    bne @loc_C0CED4
    rts
@loc_C0CED4:
    dex
    bpl @loc_C0CEB3
    sty z:$04
    jmp @nextToken
@loc_C0CEDC:
    dec a
    sta ($12),y
    iny
    cpy z:$14
    bcc @loc_C0CEFD
    pha
    tya
    sbc z:$14
    tay
    sta z:$04
    rep #$20
    .a16
    lda z:$12
    clc
    adc #$0080
    sta z:$12
    sep #$20
    .a8
    pla
    dec z:$15
    bne @loc_C0CEFD
    rts
@loc_C0CEFD:
    dex
    bpl @loc_C0CEDC
    sty z:$04
    jmp @nextToken
@copyFromAbove:
    txa
    stx z:$02
    sec
    adc z:$04
    cmp z:$14
    bcs @loc_C0CF2C
    sta z:$04
    rep #$30
    .a16
    .i16
    tya
    clc
    adc z:$00
    tax
    tya
    clc
    adc z:$12
    tay
    lda z:$02
    and #$007F
    mvn $7F0000,$7F0000
    sep #$30
    .a8
    .i8
    ldy z:$04
    jmp @nextToken
@loc_C0CF2C:
    sbc z:$14
    sta z:$04
    eor #$FF
    inc a
    clc
    adc z:$02
    sta z:$02
    rep #$30
    .a16
    .i16
    tya
    clc
    adc z:$00
    tax
    tya
    clc
    adc z:$12
    tay
    lda z:$02
    and #$007F
@loc_C0CF49:
    mvn $7F0000,$7F0000
    lda z:$00
    clc
    adc #$0080
    sta z:$00
    lda z:$12
    clc
    adc #$0080
    sta z:$12
    sep #$30
    .a8
    .i8
    dec z:$15
    bne @loc_C0CF63
    rts
@loc_C0CF63:
    ldy z:$04
    beq @loc_C0CF91
    tya
    cmp z:$14
    bcc @loc_C0CF7E
    sbc z:$14
    sta z:$04
    rep #$30
    .a16
    .i16
    ldx z:$00
    ldy z:$12
    lda z:$14
    and #$007F
    dec a
    bra @loc_C0CF49
@loc_C0CF7E:
    rep #$30
    ldx z:$00
    ldy z:$12
    lda z:$04
    and #$007F
    dec a
    mvn $7F0000,$7F0000
    sep #$30
    .a8
    .i8
    ldy z:$04
@loc_C0CF91:
    jmp @nextToken
@copyBack:
    lda z:$04
    sec
    sbc z:$02
    sta z:$02
    bcs @loc_C0CFAD
    adc z:$14
    sta z:$02
    rep #$20
    .a16
    lda z:$00
    sec
    sbc #$0080
    sta z:$00
    sep #$20
    .a8
@loc_C0CFAD:
    ldy z:$02
    lda ($00),y
    ldy z:$04
    sta ($12),y
    inc z:$02
    lda z:$02
    cmp z:$14
    bcc @loc_C0CFCD
    sbc z:$14
    sta z:$02
    rep #$20
    .a16
    lda z:$00
    clc
    adc #$0080
    sta z:$00
    sep #$20
    .a8
@loc_C0CFCD:
    iny
    sty z:$04
    cpy z:$14
    bcc @loc_C0CFEB
    tya
    sbc z:$14
    tay
    sta z:$04
    rep #$20
    .a16
    lda z:$12
    clc
    adc #$0080
    sta z:$12
    sep #$20
    .a8
    dec z:$15
    bne @loc_C0CFEB
    rts
@loc_C0CFEB:
    dex
    bpl @loc_C0CFAD
    jmp @nextToken
@repeatBack:
    lda z:$04
    sec
    sbc z:$02
    tay
    lda ($12),y
    bcs @loc_C0D00D
    tya
    adc z:$14
    tay
    rep #$20
    .a16
    lda z:$12
    sec
    sbc #$0080
    sta z:$00
    sep #$20
    .a8
    lda ($00),y
@loc_C0D00D:
    sta z:$02
    ldy z:$04
@loc_C0D011:
    sta ($12),y
    iny
    cpy z:$14
    bcc @loc_C0D02F
    tya
    sbc z:$14
    tay
    rep #$20
    .a16
    lda z:$12
    clc
    adc #$0080
    sta z:$12
    sep #$20
    .a8
    dec z:$15
    bne @loc_C0D02D
    rts
@loc_C0D02D:
    lda z:$02
@loc_C0D02F:
    dex
    bpl @loc_C0D011
    sty z:$04
    jmp @nextToken

; Gives every trigger metatile on both layers its own tile number from $C0 up.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_NumberTriggerTiles:
    sep #$30
    .a8
    .i8
    phb
    lda #$7F
    pha
    plb
    lda z:layer1Width
    sta z:$12
    lda z:layer1Height
    sta z:$14
    stz z:$13
    stz z:$15
    rep #$30
    .a16
    .i16
    lda z:layer1Origin
    sta z:$10
    ldx #$0000
    stx z:$18
    txy
@loc_C0D056:
    lda ($10),y
    and #$00FF
    asl a
    asl a
    tax
    lda a:$B800,x
    bpl @loc_C0D067
    jsl Map_AddTriggerTileLayer1
@loc_C0D067:
    iny
    cpy z:$12
    bcc @loc_C0D056
    lda z:$10
    clc
    adc #$0080
    sta z:$10
    ldy #$0000
    dec z:$14
    bne @loc_C0D056
    sep #$30
    .a8
    .i8
    lda z:layer2Width
    beq @loc_C0D0BE
    lda z:layer2Width
    sta z:$12
    lda z:layer2Height
    sta z:$14
    stz z:$13
    stz z:$15
    rep #$30
    .a16
    .i16
    lda z:layer2Origin
    sta z:$10
    ldx #$0000
    stx z:$18
    txy
@loc_C0D099:
    lda ($10),y
    and #$00FF
    asl a
    asl a
    tax
    lda a:$BC00,x
    bpl @loc_C0D0AA
    jsl Map_AddTriggerTileLayer2
@loc_C0D0AA:
    iny
    cpy z:$12
    bcc @loc_C0D099
    lda z:$10
    clc
    adc #$0080
    sta z:$10
    ldy #$0000
    dec z:$14
    bne @loc_C0D099
@loc_C0D0BE:
    sep #$30
    .a8
    .i8
    plb
    rts

; Builds one layer 2 row in 7F:D100 / D144.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_BuildRowLayer2:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:cameraY2
    clc
    adc z:$00
    cmp z:layer2PixelHeight
    bcc @loc_C0D0D1
    sbc z:layer2PixelHeight
@loc_C0D0D1:
    and #$07F0
    asl a
    asl a
    asl a
    adc z:layer2Origin
    sta z:$10
    lda z:cameraX2
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:$04
    rep #$20
    .a16
    lda z:$00
    clc
    adc z:bg2ScrollY
    and #$00F0
    asl a
    asl a
    ora #$3800
    sta z:row2Vram
    lda z:bg2ScrollX
    sep #$30
    .a8
    lsr a
    lsr a
    lsr a
    and #$1E
    pha
    ora z:row2Vram
    sta z:row2Vram
    pla
    asl a
    adc #$04
    sta z:row2LengthB
    sec
    sbc #$04
    eor #$3F
    inc a
    sta z:row2LengthA
    xba
    beq @loc_C0D119
    lda #$04
    tsb z:row2Vram+1
@loc_C0D119:
    ldx #$00
@loc_C0D11B:
    sep #$30
    ldy z:$04
    tya
    inc a
    sta z:$04
    cmp z:layer2Width
    bcc @loc_C0D12B
    sbc z:layer2Width
    sta z:$04
@loc_C0D12B:
    lda ($10),y
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    asl a
    tay
    lda a:$C800,y
    sta a:$D100,x
    lda a:$C804,y
    sta a:$D144,x
    inx
    inx
    lda a:$C802,y
    sta a:$D100,x
    lda a:$C806,y
    sta a:$D144,x
    inx
    inx
    cpx #$0044
    bcc @loc_C0D11B
    rts

; Builds one layer 2 column in 7F:D280.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Map_BuildColumnLayer2:
    sep #$30
    .a8
    .i8
    rep #$20
    .a16
    lda z:cameraY2
    and #$07F0
    sta z:$04
    asl a
    asl a
    asl a
    adc z:layer2Origin
    sta z:$10
    lda z:layer2PixelHeight
    sec
    sbc z:$04
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$04
    lda z:cameraX2
    clc
    adc z:$00
    cmp z:layer2PixelWidth
    bcc @loc_C0D180
    sbc z:layer2PixelWidth
@loc_C0D180:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$1A
    sep #$20
    .a8
    ora z:$10
    sta z:$10
    rep #$20
    .a16
    lda z:bg2ScrollX
    clc
    adc z:$00
    sep #$20
    .a8
    lsr a
    lsr a
    lsr a
    and #$1E
    sta z:column2Vram
    xba
    lsr a
    lda #$38
    bcc @loc_C0D1A4
    lda #$3C
@loc_C0D1A4:
    sta z:column2Vram+1
    lda #$10
    sta z:$00
    stz z:$01
    lda z:bg2ScrollY
    lsr a
    lsr a
    and #$FC
    tax
    rep #$30
    .a16
    .i16
@loc_C0D1B5:
    lda ($10)
    and #$00FF
    asl a
    asl a
    asl a
    tay
    lda z:$10
    clc
    adc #$0080
    sta z:$10
    dec z:$04
    bne @loc_C0D1D0
    lda z:layer2Origin
    ora z:$1A
    sta z:$10
@loc_C0D1D0:
    lda a:$C800,y
    sta a:$D280,x
    lda a:$C802,y
    sta a:$D2C0,x
    inx
    inx
    lda a:$C804,y
    sta a:$D280,x
    lda a:$C806,y
    sta a:$D2C0,x
    inx
    inx
    cpx #$0040
    bcc @loc_C0D1F4
    ldx #$0000
@loc_C0D1F4:
    dec z:$00
    bne @loc_C0D1B5
    rts

; Moves the camera by cameraStepX / cameraStepY (code at C0:DA81).
; Entered with A 8-bit, X/Y 16-bit (traced); ends with jmp Camera_ApplyStep.
Camera_Move:
    sep #$30
    .a8
    .i8
    jmp Camera_ApplyStep
