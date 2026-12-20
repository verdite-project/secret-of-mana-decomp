; worldmap/markers.s
; C2:A801-C2:A943  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Globe_UploadMarkerOam, FlatMap_UploadMarkerOam, WorldMap_PlayMusic

; Globe NMI part: sets the four position-marker sprites (oamBuffer +0..+15) and DMAs those 16 bytes
; to OAM on channel 7. In: A (16-bit) = frameCounter; bit 4 set = blink off (y = $E0 for the four,
; and the fifth sprite's x/y), clear = the 2x2 marker at x $70-$80, y $60-$70. 8-bit X. RTL.
Globe_UploadMarkerOam:
    .a16
    bit #$0010
    beq @showMarker
    lda #$E0FF
    sta a:oamBuffer+OamEntry::posX
    sta a:oamBuffer+$4+OamEntry::posX
    sta a:oamBuffer+$8+OamEntry::posX
    sta a:oamBuffer+$10+OamEntry::posX
    bra @storeLast
@showMarker:
    lda #$6070
    sta a:oamBuffer+OamEntry::posX
    lda #$6080
    sta a:oamBuffer+$4+OamEntry::posX
    lda #$7070
    sta a:oamBuffer+$8+OamEntry::posX
    lda #$7080
@storeLast:
    sta a:oamBuffer+$C+OamEntry::posX
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #DMAP_1REG | (<OAMDATA << 8)
    sta a:DMAP7
    .i8
    ldx #$00
    stx a:A1B7
    lda #$0010
    sta a:DASL7
    ldx #DMA_CH7
    stx a:MDMAEN
    rtl

; Flat-map frame (FlatMap_Run): fifth sprite's tile = $3FE1 / $3FE2 by frameCounter bit 3; frameCounter
; bit 4 set hides the four marker sprites (y = $E0), else places them as a 2x2 block (16 pixels
; apart) at FlatMap_GetMarkerPosition; then DMAs oamBuffer +0..+$13 (5 sprites) to OAM, channel 7.
; Leaves 16-bit A, 8-bit X. RTL.
FlatMap_UploadMarkerOam:
    rep #$20
    .a16
    sep #$10
    .i8
    lda z:frameCounter
    bit #$0008
    bne @altTile
    lda #$3FE1
    bra @storeTile
@altTile:
    lda #$3FE2
@storeTile:
    sta a:oamBuffer+$10+OamEntry::tile
    lda z:frameCounter
    bit #$0010
    beq @showMarker
    lda #$E0FF
    sta a:oamBuffer+OamEntry::posX
    sta a:oamBuffer+$4+OamEntry::posX
    sta a:oamBuffer+$8+OamEntry::posX
    bra @storeLast
@showMarker:
    jsr FlatMap_GetMarkerPosition
    sta a:oamBuffer+OamEntry::posX
    sep #$20
    .a8
    pha
    clc
    adc #$10
    rep #$20
    .a16
    sta a:oamBuffer+$4+OamEntry::posX
    sep #$20
    .a8
    pla
    xba
    clc
    adc #$10
    xba
    rep #$20
    .a16
    sta a:oamBuffer+$8+OamEntry::posX
    sep #$20
    .a8
    clc
    adc #$10
    rep #$20
    .a16
@storeLast:
    sta a:oamBuffer+$C+OamEntry::posX
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #DMAP_1REG | (<OAMDATA << 8)
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0014
    sta a:DASL7
    ldx #DMA_CH7
    stx a:MDMAEN
    rtl

; Marker position on the flat map: x = globe view x / 2 - 16, y = globe view y / 2 - 16, less $20 when
; the lower half is shown (flatLowerHalf). With flightMode bit 6 it first sets the fifth sprite's x/y
; (oamBuffer +16/+17) to roamerX / 16 and roamerY / 16 - 8 (same half shift).
; Out: A (16-bit) = x | y << 8, also in flatMarkerX/Y. RTS.
FlatMap_GetMarkerPosition:
    sep #$20
    .a8
    lda z:flatLowerHalf
    beq @storeOffset
    lda #$20
@storeOffset:
    sta z:flatMarkerHalfShift
    bit z:flightMode
    bvc @worldPosition
    rep #$20
    .a16
    lda a:roamerX
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:flatMarkerX
    lda a:roamerY
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    sec
    sbc z:flatMarkerHalfShift
    sbc #$08
    sta a:oamBuffer+$10+OamEntry::posY
    lda z:flatMarkerX
    sta a:oamBuffer+$10+OamEntry::posX
@worldPosition:
    lda z:globeViewX+1
    lsr a
    lda z:globeViewX
    ror a
    sec
    sbc #$10
    sta z:flatMarkerX
    lda z:globeViewY+1
    lsr a
    lda z:globeViewY
    ror a
    sec
    sbc #$10
    sbc z:flatMarkerHalfShift
    sta z:flatMarkerY
    rep #$20
    .a16
    lda z:flatMarkerX
    rts

; Starts the world-map music (WorldMap_Init) unless autoFlightActive: sound command 1 with operand
; bytes $01/$09 (flightMode bits 6-7 clear), $03/$0B (bit 6) or $02/$0D (bit 7), then $FF.
; Leaves 8-bit A, 16-bit X/Y. RTL.
WorldMap_PlayMusic:
    sep #$20
    .a8
    lda z:autoFlightActive
    bne @done
    rep #$10
    .i16
    bit z:flightMode
    bmi @flightBit7Music
    bvs @flightBit6Music
    ldx #$0101
    ldy #$FF09
    bra @playMusic
@flightBit6Music:
    ldx #$0301
    ldy #$FF0B
    bra @playMusic
@flightBit7Music:
    ldx #$0201
    ldy #$FF0D
@playMusic:
    stx a:soundCommand
    sty a:soundOperands+1
    jsl Sound_Command
@done:
    rtl
