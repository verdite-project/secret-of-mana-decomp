; field/tileset.s
; C2:A000-C2:A2E8  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Tileset_Load

; Loads the current map's tileset (number = mapHeaderArg & $3F, n): Tileset_ExpandProperties into
; layer1TileProps and layer2TileProps from property sets n*$180 and n*$180+$C0 (layer 1 gets the
; second set when mapHeaderArg bit 6 is set, BC00 the first when bit 7 is clear; both tested with a 16-bit
; bit of the byte before it; mapHeaderArg = header byte 2), then
; Tileset_UnpackMetatiles. Runs with DB = $7F. Leaves 8-bit A/X/Y. RTL.
Tileset_Load:
    sep #$30
    .a8
    .i8
    phb
    lda #$7F
    pha
    plb
    lda z:mapHeaderArg
    and #$3F
    xba
    and #$00
    rep #$30
    .a16
    .i16
    sta z:tilesetPropsFirst
    lsr a
    adc z:tilesetPropsFirst
    sta z:tilesetPropsFirst
    tax
    clc
    adc #$00C0
    sta z:tilesetPropsSecond
    lda #$B800
    sta z:propertyTableDest
    bit z:mapHeaderArg-1                ; 16-bit bit: V = mapHeaderArg bit 6
    bvc @expandFirst
    ldx z:tilesetPropsSecond
@expandFirst:
    jsr Tileset_ExpandProperties
    lda #$BC00
    sta z:propertyTableDest
    ldx z:tilesetPropsSecond
    bit z:mapHeaderArg-1                ; 16-bit bit: N = mapHeaderArg bit 7
    bmi @expandSecond
    ldx z:tilesetPropsFirst
@expandSecond:
    jsr Tileset_ExpandProperties
    jsr Tileset_UnpackMetatiles
    sep #$30
    .a8
    .i8
    plb
    rtl

; Expands $C0 tile property indices into 4-byte entries: each index byte (Tilesets_PropertiesAndData
; +$400+X onward) selects the 4 bytes at Tilesets_PropertiesAndData+index*4, stored to
; (propertyTableDest) in bank DB. In: X = first index offset, 16-bit A/X/Y. Out: X advanced by $C0. RTS.
Tileset_ExpandProperties:
    .i16
    ldy #$0000
@nextTile:
    lda f:Tilesets_PropertiesAndData+1024,x
    .a16
    and #$00FF
    inx
    asl a
    asl a
    phx
    tax
    lda f:Tilesets_PropertiesAndData,x
    sta (propertyTableDest),y
    iny
    iny
    lda f:Tilesets_PropertiesAndData+2,x
    sta (propertyTableDest),y
    iny
    iny
    plx
    cpy #$0300
    bcc @nextTile
    rts

; Unpacks the tileset's metatile word stream (3-byte pointer at Tilesets_PropertiesAndData+$4000+n*3,
; bank | $C0; n = mapHeaderArg & $3F) into layer1Metatiles (first) / layer2Metatiles (second), in bank
; DB. 2-bit codes: 0 repeat the previous word, 1 / 2 previous with its low byte +1 / -1 (8-bit, no carry
; into the high byte), 3 extended: next pair 0/1 =
; 7-bit signed delta (Tileset_ReadDelta + Tileset_AddDelta, pair = sign), 2 = attribute bits + 6-bit
; delta, 3 = raw word. mapHeaderArg bits 7/6 (a 16-bit bit of the byte before it): 0/0
; every word to both sets ($300 words); 1/1 the first $300 words dropped, then to both; 1/0 first $300
; words to first, the rest to second; 0/1 first $300 to second, the rest to first. Ends when the set
; being filled last is full. Leaves 16-bit A. RTS.
Tileset_UnpackMetatiles:
    sep #$30
    .a8
    .i8
    lda z:mapHeaderArg
    and #$3F
    sta z:tilesetCodeBits
    asl a
    clc
    adc z:tilesetCodeBits
    tax
    rep #$20
    .a16
    lda f:Tilesets_PropertiesAndData+16384,x
    sta z:tilesetStreamPtr
    lda f:Tilesets_PropertiesAndData+16386,x
    ora #$00C0
    sta z:tilesetStreamPtr+2
    lda #$C000
    sta z:tilesetDestFirst
    lda #$C800
    sta z:tilesetDestSecond
    lda #$0300
    sta z:tilesetWordsBeforeSplit
    stz z:tilesetPrevWord
    sep #$20
    .a8
    ldy #$00
    lda [tilesetStreamPtr],y
    sta z:tilesetCodeBits
    ldx #$04
@nextCode:
    sep #$20
    asl z:tilesetCodeBits
    rol a
    asl z:tilesetCodeBits
    rol a
    dex
    bne @decodeCode
    ldx #$04
    inc z:tilesetStreamPtr
    bne @refillBits
    inc z:tilesetStreamPtr+1
    bne @refillBits
    inc z:tilesetStreamPtr+2
@refillBits:
    pha
    lda [tilesetStreamPtr],y
    sta z:tilesetCodeBits
    pla
@decodeCode:
    and #$03
    beq @storeWord
    cmp #$03
    beq @extendedCode
    cmp #$01
    bne @decrement
    inc z:tilesetPrevWord
    bra @storeWord
@decrement:
    dec z:tilesetPrevWord
@storeWord:
    rep #$20
    .a16
    lda z:tilesetPrevWord
    bit z:mapHeaderArg-1                ; 16-bit bit: N = mapHeaderArg bit 7
    bpl @layerBit7Clear
    bvc @firstUntilSplit
    dec z:tilesetWordsBeforeSplit
    bpl @nextCode
@storeBoth:
    sta (tilesetDestFirst),y
    inc z:tilesetDestFirst
    inc z:tilesetDestFirst
@storeSecond:
    sta (tilesetDestSecond),y
    lda z:tilesetDestSecond
    inc a
    inc a
    sta z:tilesetDestSecond
    cmp #$CE00
    bcc @nextCode
    rts
@firstUntilSplit:
    dec z:tilesetWordsBeforeSplit
    bmi @storeSecond
    sta (tilesetDestFirst),y
    inc z:tilesetDestFirst
    inc z:tilesetDestFirst
    bra @nextCode
@layerBit7Clear:
    bvc @storeBoth
    dec z:tilesetWordsBeforeSplit
    bmi @storeFirst
    sta (tilesetDestSecond),y
    inc z:tilesetDestSecond
    inc z:tilesetDestSecond
    bra @nextCode
@storeFirst:
    sta (tilesetDestFirst),y
    lda z:tilesetDestFirst
    inc a
    inc a
    sta z:tilesetDestFirst
    cmp #$C600
    bcc @nextCode
    rts
@extendedCode:
    asl z:tilesetCodeBits
    rol a
    asl z:tilesetCodeBits
    rol a
    dex
    bne @decodeExtended
    ldx #$04
    inc z:tilesetStreamPtr
    bne @refillExtended
    inc z:tilesetStreamPtr+1
    bne @refillExtended
    inc z:tilesetStreamPtr+2
@refillExtended:
    pha
    lda [tilesetStreamPtr],y
    sta z:tilesetCodeBits
    pla
@decodeExtended:
    .a8
    and #$03
    cmp #$02
    bcs @extendedCode2Up
    sta z:deltaSign
    jsr Tileset_ReadDelta
    jsr Tileset_AddDelta
    jmp @storeWord
@extendedCode2Up:
    bne @rawWord
    jsr Tileset_ReadAttributeBits
    jsr Tileset_ReadDelta
    jsr Tileset_AddDeltaWithAttributes
    jmp @storeWord
@rawWord:
    jsr Tileset_ReadRawWord
    jmp @storeWord

; Adds a 7-bit signed delta to tilesetPrevWord (16-bit): deltaSign bit 0 clear = +A, set = A-64.
; In: A = 6-bit value, deltaSign. Out: deltaSign shifted right. 8-bit A/X/Y. RTS.
Tileset_AddDelta:
    sep #$30
    .a8
    .i8
    lsr z:deltaSign
    bcs @subtract
    clc
    adc z:tilesetPrevWord
    sta z:tilesetPrevWord
    bcc @done
    inc z:tilesetPrevWord+1
@done:
    rts
@subtract:
    eor #$3F
    inc a
    sta z:deltaMagnitude
    lda z:tilesetPrevWord
    sec
    sbc z:deltaMagnitude
    sta z:tilesetPrevWord
    bcs @subDone
    dec z:tilesetPrevWord+1
@subDone:
    rts

; Adds a 6-bit two's-complement delta to tilesetPrevWord (16-bit): A < $20 = +A, else A-64.
; In: A = 6-bit value. 8-bit A/X/Y. RTS.
Tileset_AddDeltaWithAttributes:
    sep #$30
    .a8
    .i8
    cmp #$20
    bcs @subtract
    clc
    adc z:tilesetPrevWord
    sta z:tilesetPrevWord
    bcc @done
    inc z:tilesetPrevWord+1
@done:
    rts
@subtract:
    eor #$3F
    inc a
    sta z:deltaMagnitude
    lda z:tilesetPrevWord
    sec
    sbc z:deltaMagnitude
    sta z:tilesetPrevWord
    bcs @subDone
    dec z:tilesetPrevWord+1
@subDone:
    rts

; Raw-word code: builds a 16-bit word from the code bits still in tilesetCodeBits and the next two
; stream bytes (stream pointer +2, X = pairs left unchanged) and stores it in tilesetPrevWord.
; In: 8-bit A, 8-bit X, Y = 0. Leaves 8-bit A except when X = 4 (returns 16-bit). RTS.
Tileset_ReadRawWord:
    lda z:tilesetCodeBits
    sta z:rawWord+1
    rep #$20
    .a16
    iny
    lda [tilesetStreamPtr],y
    xba
    sta z:tilesetCodeBits
    dey
    lda z:tilesetStreamPtr
    clc
    adc #$0002
    sta z:tilesetStreamPtr
    bcc @storeWord
    inc z:tilesetStreamPtr+2
@storeWord:
    lda z:rawWord
    sta z:tilesetPrevWord
    .i8
    cpx #$04
    bne @testThreeLeft
    rts
@testThreeLeft:
    cpx #$03
    bne @testTwoLeft
    sep #$20
    .a8
    xba
    lsr a
    lsr a
    xba
    rep #$20
    .a16
    asl a
    asl a
    sta z:tilesetPrevWord
    sep #$20
    .a8
    asl z:tilesetCodeBits
    rol a
    asl z:tilesetCodeBits
    rol a
    and #$03
    ora z:tilesetPrevWord
    sta z:tilesetPrevWord
    rts
@testTwoLeft:
    cpx #$02
    bne @oneLeft
    sep #$20
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    xba
    rep #$20
    .a16
    asl a
    asl a
    asl a
    asl a
    sta z:tilesetPrevWord
    sep #$20
    .a8
    lda z:tilesetCodeBits
    asl a
    rol a
    rol a
    rol a
    sta z:tilesetCodeBits
    rol a
    and #$0F
    ora z:tilesetPrevWord
    sta z:tilesetPrevWord
    rts
@oneLeft:
    sep #$20
    xba
    asl a
    rol a
    rol a
    xba
    rep #$20
    .a16
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta z:tilesetPrevWord
    sep #$20
    .a8
    lda z:tilesetCodeBits
    lsr a
    ror a
    pha
    ror a
    sta z:tilesetCodeBits
    pla
    and #$3F
    ora z:tilesetPrevWord
    sta z:tilesetPrevWord
    rts

; Reads the next three 2-bit pairs from the code stream (refilling tilesetCodeBits from the stream
; when it runs out). In: X = pairs left in tilesetCodeBits, Y = 0. Out: A = 6-bit value, X updated. RTS.
Tileset_ReadDelta:
    .i8
    cpx #$03
    bcc @fewBitsLeft
    lda z:tilesetCodeBits
    pha
    lsr a
    ror a
    ror a
    sta z:tilesetCodeBits
    dex
    dex
    dex
    bne @haveDelta
    ldx #$04
    inc z:tilesetStreamPtr
    bne @refillBits
    inc z:tilesetStreamPtr+1
    bne @refillBits
    inc z:tilesetStreamPtr+2
@refillBits:
    lda [tilesetStreamPtr],y
    sta z:tilesetCodeBits
@haveDelta:
    pla
    lsr a
    lsr a
    rts
@fewBitsLeft:
    lda z:tilesetCodeBits
    lsr a
    lsr a
    .a8
    and #$3C
    cpx #$02
    beq @storeHighBits
    and #$30
@storeHighBits:
    sta z:deltaHighBits
    inc z:tilesetStreamPtr
    bne @readNextByte
    inc z:tilesetStreamPtr+1
    bne @readNextByte
    inc z:tilesetStreamPtr+2
@readNextByte:
    lda [tilesetStreamPtr],y
    asl a
    rol a
    sta z:tilesetCodeBits
    rol a
    cpx #$02
    bne @onePairLeft
    and #$03
    ldx #$03
    bra @combine
@onePairLeft:
    asl z:tilesetCodeBits
    rol a
    asl z:tilesetCodeBits
    rol a
    and #$0F
    ldx #$02
@combine:
    ora z:deltaHighBits
    rts

; Reads the next two 2-bit pairs (4 bits) and changes the high byte of tilesetPrevWord: value 0-7 =
; palette bits 2-4, value 8-15 = bits 5-7 (priority / flips) set to value & 7. In: X = pairs left,
; Y = 0. Out: X updated. RTS.
Tileset_ReadAttributeBits:
    .i8
    cpx #$02
    bcc @onePairLeft
    lda z:tilesetCodeBits
    asl a
    rol a
    rol a
    rol a
    sta z:tilesetCodeBits
    rol a
    pha
    dex
    dex
    bne @haveBits
    ldx #$04
    inc z:tilesetStreamPtr
    bne @refillBits
    inc z:tilesetStreamPtr+1
    bne @refillBits
    inc z:tilesetStreamPtr+2
@refillBits:
    lda [tilesetStreamPtr],y
    sta z:tilesetCodeBits
@haveBits:
    pla
@applyBits:
    .a8
    and #$0F
    asl a
    asl a
    cmp #$20
    bcs @highAttribute
    sta z:attrBitsPlaced
    lda z:tilesetPrevWord+1
    and #$E3
    ora z:attrBitsPlaced
    sta z:tilesetPrevWord+1
    rts
@highAttribute:
    asl a
    asl a
    asl a
    sta z:attrBitsPlaced
    lda z:tilesetPrevWord+1
    and #$1F
    ora z:attrBitsPlaced
    sta z:tilesetPrevWord+1
    rts
@onePairLeft:
    lda z:tilesetCodeBits
    asl a
    rol a
    rol a
    asl a
    asl a
    sta z:attrPairFromOldByte
    inc z:tilesetStreamPtr
    bne @readNextByte
    inc z:tilesetStreamPtr+1
    bne @readNextByte
    inc z:tilesetStreamPtr+2
@readNextByte:
    lda [tilesetStreamPtr],y
    asl a
    rol a
    sta z:tilesetCodeBits
    rol a
    and #$03
    ldx #$03
    ora z:attrPairFromOldByte
    bra @applyBits
