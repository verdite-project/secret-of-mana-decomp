; engine/engine_c2a000.s
; C2:A000-C2:AFE3  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Tileset_Load, Actor_ClearMotionState, Object_FindFreeOrOffscreenSlot, Object_CloneActor
.export Sprite_StepPieceMorph, Sprite_StartPieceMorph, Map_ApplyScrollPresetFar
.export Globe_UploadMarkerOam, FlatMap_UploadMarkerOam, WorldMap_PlayMusic
.export Field_SelectNextCharacter, Field_ResetState, Map_ApplyDisplaySettingsFar, Map_SetHeaderByte4
.export Palette_RestoreSprites, Palette_SaveSprites, Sprite_AddMirroredPieces, Actor_BuildSwingArc
.export Actor_StepSwingArcFar, WorldMap_InitHdma, Map_InitMarkerSprites, AnimScript_LoadSpeedTable
.export WorldMap_BuildHorizonHdma, Party_ClearBarrelStatusFar

; Loads the current map's tileset (number = mapHeaderArg & $3F, n): Tileset_ExpandProperties into
; 7F:B800 and 7F:BC00 from property sets n*$180 and n*$180+$C0 (B800 gets the second set when
; mapHeaderByte1 bit 6 is set, BC00 the first when bit 7 is clear), then Tileset_UnpackMetatiles.
; Runs with DB = $7F. Leaves 8-bit A/X/Y. RTL.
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
    bit z:mapHeaderByte1
    bvc @expandFirst
    ldx z:tilesetPropsSecond
@expandFirst:
    jsr Tileset_ExpandProperties
    lda #$BC00
    sta z:propertyTableDest
    ldx z:tilesetPropsSecond
    bit z:mapHeaderByte1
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
; bank | $C0; n = mapHeaderArg & $3F) into 7F:C000 (first) / 7F:C800 (second), in bank DB. 2-bit codes:
; 0 repeat the previous word, 1 previous+1, 2 previous-1, 3 extended: next pair 0/1 = 7-bit signed
; delta (Tileset_ReadDelta + Tileset_AddDelta, pair = sign), 2 = attribute bits + 6-bit delta, 3 = raw
; word. mapHeaderByte1 bits 7/6: 0/0 every word to both sets ($300 words); 1/1 the first $300 words
; dropped, then to both; 1/0 first $300 words to first, the rest to second; 0/1 first $300 to second,
; the rest to first. Ends when the set being filled last is full. Leaves 16-bit A. RTS.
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
    bit z:mapHeaderByte1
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

; Clears an actor's motion, animation and display words for Party_InitCharacter: most words of
; +$06-$59 (not +$0C/$0E, +$24-$2B, +$32-$35, +$3A-$3F), effectState, framePieceCount / effectPieceCount,
; colorCycle, colorCycle2 and pendingSpellHit; animKey = $FF so the next frame looks its script up.
; In: X = actor (16-bit). Leaves 16-bit A. RTL.
Actor_ClearMotionState:
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
    sta a:.loword(actors+Actor::moveTimer),x
    sta a:.loword(actors+Actor::facing),x
    sta a:.loword(actors+Actor::animDelay),x
    sta a:.loword(actors+20),x
    sta a:.loword(actors+Actor::animScriptPos),x
    sta a:.loword(actors+Actor::animScriptStart),x
    sta a:.loword(actors+Actor::chargeGauge),x
    sta a:.loword(actors+Actor::actionKind),x
    sta a:.loword(actors+30),x
    sta a:.loword(actors+Actor::screenX),x
    sta a:.loword(actors+Actor::screenY),x
    sta a:.loword(actors+Actor::controllerMask),x
    sta a:.loword(actors+Actor::trailHitMask),x
    sta a:.loword(actors+Actor::animKey),x
    sta a:.loword(actors+54),x
    sta a:.loword(actors+56),x
    sta a:.loword(actors+Actor::animStep),x
    sta a:.loword(actors+Actor::scriptedActionPending),x
    sta a:.loword(actors+Actor::entityFlags),x
    sta a:.loword(actors+70),x
    sta a:.loword(actors+Actor::groundEffect),x
    sta a:.loword(actors+Actor::returnTileFlag),x
    sta a:.loword(actors+Actor::groundTile),x
    sta a:.loword(actors+78),x
    sta a:.loword(actors+80),x
    sta a:.loword(actors+82),x
    sta a:.loword(actors+84),x
    sta a:.loword(actors+86),x
    sta a:.loword(actors+88),x
    sta a:.loword(actors+Actor::effectState),x
    sta a:.loword(actors+Actor::framePieceCount),x
    sta a:.loword(actors+Actor::colorCycle),x
    sta a:.loword(actors+Actor::colorCycle2),x
    sta a:.loword(actors+Actor::pendingSpellHit),x
    lda #$00FF
    sta a:.loword(actors+Actor::animKey),x
    rtl

; Finds a slot for a cloned object (only when mapEntityMode bit 7): from slot 5 down to 3, the first
; that is free, or (not X itself) has screenX outside -32..287 or screenY outside -32..255.
; In: X = source actor, 8-bit A, 16-bit X/Y. Out: carry set = found, Y = slot; cloneSourceActor = X. RTL.
Object_FindFreeOrOffscreenSlot:
    clc
    bit z:mapEntityMode
    bpl @notFound
    .i16
    ldy #$0A00
@nextSlot:
    lda a:.loword(actors+Actor::slotState),y
    beq @found
    rep #$20
    .a16
    stx z:cloneSourceActor
    cpy z:cloneSourceActor
    beq @skipSlot
    lda a:.loword(actors+Actor::screenX),y
    cmp #$0120
    bcc @testY
    cmp #$FFE0
    bcc @found
@testY:
    lda a:.loword(actors+Actor::screenY),y
    cmp #$0100
    bcc @skipSlot
    cmp #$FFE0
    bcc @found
@skipSlot:
    tya
    sec
    sbc #$0200
    tay
    sep #$20
    .a8
    cpy #$0600
    bcs @nextSlot
@notFound:
    rtl
@found:
    sec
    rtl

; Copies actor X to slot Y with MVN except +$6C-$6F and +$86-$8B; Y's oamAttr keeps its low nibble
; (palette) and takes X's high nibble; then resets Y's animKey ($FF), colorCycle, colorCycle2, piece
; counts, actionKind, moveTimer, +$62 and +$64. In: 16-bit X/Y. Out: X = Y (the new slot), DB = $7E
; (MVN), 8-bit A. RTL.
Object_CloneActor:
    rep #$20
    .a16
    phx
    phy
    txa
    ora #$E000
    tax
    tya
    ora #$E000
    tay
    lda #$006B
    mvn $7E0000,$7E0000
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    lda #$0015
    mvn $7E0000,$7E0000
    tya
    clc
    adc #$0006
    tay
    txa
    clc
    adc #$0006
    tax
    lda #$0173
    mvn $7E0000,$7E0000
    ply
    plx
    sep #$20
    .a8
    lda a:.loword(actors+Actor::oamAttr),x
    and #$F0
    sta z:clonePriorityBits
    lda a:.loword(actors+Actor::oamAttr),y
    and #$0F
    ora z:clonePriorityBits
    sta a:.loword(actors+Actor::oamAttr),y
    lda #$FF
    sta a:.loword(actors+Actor::animKey),y
    tyx
    stz a:.loword(actors+Actor::colorCycle2),x
    stz a:.loword(actors+Actor::colorCycle),x
    stz a:.loword(actors+Actor::framePieceCount),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    stz a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::moveTimer),x
    stz a:.loword(actors+100),x
    stz a:.loword(actors+98),x
    rtl

; Steps a piece morph one frame: each of the spritePieceBuffers+$60 pieces of effectPieces moves by its
; whole step (buffer +0/+1) and its fraction accumulators (+2/+3, add +$32/+$33) wrap at the frame
; count (+$61), moving the piece one more pixel the way of the sign bytes (+$30/+$31).
; In: X = actor, 16-bit X, buffer = spritePieceBuffers + X/2. X preserved, 8-bit A. RTL.
Sprite_StepPieceMorph:
    rep #$20
    .a16
    phx
    txa
    lsr a
    tay
    lda a:.loword(spritePieceBuffers+96),y
    sta z:morphPiecesLeft
    sep #$20
    .a8
    lda z:morphPiecesLeft
    bne @nextPiece
    plx
    rtl
@nextPiece:
    lda a:.loword(spritePieceBuffers),y
    clc
    adc a:.loword(actors+Actor::effectPieces),x
    sta a:.loword(actors+Actor::effectPieces),x
    lda a:.loword(spritePieceBuffers+1),y
    clc
    adc a:.loword(actors+Actor::effectPieces+1),x
    sta a:.loword(actors+Actor::effectPieces+1),x
    lda a:.loword(spritePieceBuffers+2),y
    clc
    adc a:.loword(spritePieceBuffers+50),y
    cmp z:morphStepModulus
    bcc @storeFractionX
    sbc z:morphStepModulus
    sta a:.loword(spritePieceBuffers+2),y
    lda a:.loword(spritePieceBuffers+48),y
    bmi @stepLeft
    inc a:.loword(actors+Actor::effectPieces),x
    bra @stepY
@stepLeft:
    dec a:.loword(actors+Actor::effectPieces),x
    bra @stepY
@storeFractionX:
    sta a:.loword(spritePieceBuffers+2),y
@stepY:
    lda a:.loword(spritePieceBuffers+3),y
    clc
    adc a:.loword(spritePieceBuffers+51),y
    cmp z:morphStepModulus
    bcc @storeFractionY
    sbc z:morphStepModulus
    sta a:.loword(spritePieceBuffers+3),y
    lda a:.loword(spritePieceBuffers+49),y
    bmi @stepUp
    inc a:.loword(actors+Actor::effectPieces+1),x
    bra @advance
@stepUp:
    dec a:.loword(actors+Actor::effectPieces+1),x
    bra @advance
@storeFractionY:
    sta a:.loword(spritePieceBuffers+3),y
@advance:
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    dec z:morphPiecesLeft
    bne @nextPiece
    plx
    rtl

; Starts a piece morph for Actor_BuildWeaponPieces. In: spriteActor. effectKind < 5:
; Sprite_SetupPieceMorph; else animDelay = 0, pieceAnimFlags = $40 and pieceAnimCount =
; effectPieceCount - 4 (at least 0). Out: X = spriteActor. 8-bit A. RTL.
Sprite_StartPieceMorph:
    ldx z:spriteActor
    lda a:.loword(actors+Actor::effectKind),x
    .a8
    cmp #$05
    bcs @kind5Up
    jsr Sprite_SetupPieceMorph
    ldx z:spriteActor
    rtl
@kind5Up:
    stz a:.loword(actors+Actor::animDelay),x
    lda #$40
    sta a:.loword(actors+Actor::pieceAnimFlags),x
    lda a:.loword(actors+Actor::effectPieceCount),x
    sec
    sbc #$04
    bpl @storeCount
    lda #$00
@storeCount:
    sta a:.loword(actors+Actor::pieceAnimCount),x
    rtl

; Sets up a piece morph toward the first frame of the effect script (effectScriptPtr, bank $D1,
; commands skipped by AnimScript_SkipCommand; $FF there returns at once with carry set). The frame's
; piece list (weaponPieceTable) gives the target offsets (halved unless header bit 4, mirrored by the
; frame byte's flips) into spritePieceBuffers + X/2; extra start pieces keep their own position.
; Sets buffer +$60 = actor's piece count, +$61 = frames (animDelay * 5 + 5), pieceAnimFlags = $80,
; and per piece the step, fraction and signs (Sprite_ComputePieceStep). In: X = spriteActor (16-bit).
; Leaves 8-bit A. RTS.
Sprite_SetupPieceMorph:
    rep #$20
    .a16
    lda #$00D1
    sta z:morphScriptPtr+2
    lda a:.loword(actors+Actor::effectScriptPtr),x
    sta z:morphScriptPtr
@skipCommands:
    sep #$20
    .a8
    lda [morphScriptPtr]
    bpl @frameByte
    jsr AnimScript_SkipCommand
    bra @skipCommands
@frameByte:
    rep #$20
    .a16
    lda [morphScriptPtr]
    sep #$20
    .a8
    asl a
    sta z:morphFrameByte
    xba
    rep #$20
    .a16
    and #$00FF
    asl a
    adc a:.loword(actors+Actor::weaponPieceTable),x
    sta z:spriteFramePtr
    lda [spriteFramePtr]
    sta z:spriteFramePtr
    sep #$20
    .a8
    stz z:morphOffsetSigns
    lda [spriteFramePtr]
    sta z:morphListHeader
    asl a
    asl a
    sta z:morphListFlags
    lda z:morphListHeader
    and #$0F
    sta z:morphTargetCount
    bne @scanTargets
    rts
@scanTargets:
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    tax
    inc z:spriteFramePtr
@scanEntry:
    lda [spriteFramePtr]
    bit #$0080
    bne @runEntry
    inc z:spriteFramePtr
    dex
    bne @scanEntry
    beq @listStart
@runEntry:
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    bit #$0040
    beq @plainRun
    and #$003F
    tay
@countFlaggedRun:
    dex
    beq @listStart
    dey
    bmi @scanEntry
    bra @countFlaggedRun
@plainRun:
    and #$003F
    tay
@countPlainRun:
    dex
    beq @listStart
    dey
    bpl @countPlainRun
    bmi @scanEntry
@listStart:
    rep #$30
    .i16
    ldx z:spriteActor
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$000F
    pha
    lda z:morphTargetCount
    and #$000F
    tay
    sta z:morphTargetCountCopy
    lda z:morphFrameByte
    and #$00C0
    sta z:morphFlipFlags
    txa
    lsr a
    tax
    pla
    sep #$20
    .a8
    cmp z:morphTargetCount
    beq @nextTargetPiece
    bcc @nextTargetPiece
    sbc z:morphTargetCount
@skipExtra:
    inx
    inx
    inx
    inx
    dec a
    bne @skipExtra
@nextTargetPiece:
    rep #$20
    .a16
    lda [spriteFramePtr]
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    sep #$20
    .a8
    xba
    asl a
    ror z:morphOffsetSigns
    xba
    asl a
    ror z:morphOffsetSigns
    cmp #$80
    bcc @positiveX
    bit z:morphListFlags
    bvs @negativeXScaled
    ror a
@negativeXScaled:
    clc
    bit z:morphFlipFlags
    bmi @mirrorX
    bpl @decodeY
@positiveX:
    bit z:morphListFlags
    bvs @positiveXScaled
    lsr a
@positiveXScaled:
    clc
    bit z:morphFlipFlags
    bpl @decodeY
@mirrorX:
    clc
    adc #$0F
    eor #$FF
@decodeY:
    xba
    bpl @positiveY
    bit z:morphListFlags
    bvs @negativeYScaled
    sec
    ror a
@negativeYScaled:
    clc
    bit z:morphFlipFlags
    bvs @mirrorY
    bvc @storePiece
@positiveY:
    bit z:morphListFlags
    bvs @positiveYScaled
    lsr a
@positiveYScaled:
    clc
    bit z:morphFlipFlags
    bvc @storePiece
@mirrorY:
    clc
    adc #$0F
    eor #$FF
@storePiece:
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers),x
    inx
    inx
    inx
    inx
    dey
    bne @nextTargetPiece
    ldx z:spriteActor
    txa
    lsr a
    tay
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$0F
    cmp z:morphTargetCount
    beq @storeTargetCount
    bcs @storeTargetCount
    sta z:morphTargetCount
@storeTargetCount:
    sta a:.loword(spritePieceBuffers+96),y
    lda a:.loword(actors+Actor::animDelay),x
    sta z:morphDelay
    asl a
    asl a
    adc z:morphDelay
    adc #$05
    sta z:morphStepDivisor
    sta a:.loword(spritePieceBuffers+97),y
    lda #$80
    sta a:.loword(actors+Actor::pieceAnimFlags),x
    lda a:.loword(spritePieceBuffers+96),y
    cmp z:morphTargetCount
    beq @nextStep
    bcc @nextStep
    sbc z:morphTargetCount
    sta z:morphExtraPieces
    phx
    phy
@copyExtraPiece:
    lda a:.loword(actors+Actor::effectPieces),x
    sta a:.loword(spritePieceBuffers),y
    lda a:.loword(actors+Actor::effectPieces+1),x
    sta a:.loword(spritePieceBuffers+1),y
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    dec z:morphExtraPieces
    bne @copyExtraPiece
    ply
    plx
@nextStep:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::effectPieces),x
    sta z:morphDelta
    lda a:.loword(spritePieceBuffers),y
    jsr Sprite_ComputePieceStep
    rep #$20
    sta a:.loword(spritePieceBuffers),y
    lda z:morphStepFraction
    sta a:.loword(spritePieceBuffers+2),y
    sta a:.loword(spritePieceBuffers+50),y
    lda z:morphDelta
    sta a:.loword(spritePieceBuffers+48),y
    sep #$20
    .a8
    iny
    iny
    iny
    iny
    inx
    inx
    inx
    inx
    dec z:morphTargetCount
    bne @nextStep
    rts

; Divides one piece's target - start distance by morphStepDivisor for x and y. In: A (16-bit) =
; target x / y, morphDelta = start x / y. Out: A = signed whole steps (x low, y high), morphDelta =
; signed distances (x, y), morphStepFraction = remainders. 8-bit A mode. RTS.
Sprite_ComputePieceStep:
    sep #$20
    .a8
    sec
    sbc z:morphDelta
    sta z:morphDelta
    bpl @divideX
    eor #$FF
    inc a
@divideX:
    sta f:WRDIVL
    lda #$00
    sta f:WRDIVH
    lda z:morphStepDivisor
    sta f:WRDIVB
    xba
    sec
    sbc z:morphDelta+1
    sta z:morphDelta+1
    bpl @divideY
    eor #$FF
    inc a
@divideY:
    pha
    nop
    nop
    lda f:RDDIVL
    sta z:morphStepX
    lda f:RDMPYL
    sta z:morphStepFraction
    pla
    sta f:WRDIVL
    lda #$00
    sta f:WRDIVH
    lda z:morphStepDivisor
    sta f:WRDIVB
    lda z:morphStepX
    bit z:morphDelta
    bpl @haveStepX
    eor #$FF
    inc a
@haveStepX:
    xba
    nop
    nop
    nop
    nop
    lda f:RDMPYL
    sta z:morphStepFraction+1
    lda f:RDDIVL
    bit z:morphDelta+1
    bpl @haveStepY
    eor #$FF
    inc a
@haveStepY:
    xba
    rts

; ply drops the return address of the AnimScript_SkipCommand call, then sec / rts: the caller
; (Sprite_SetupPieceMorph) itself returns at once with carry set (ignored by Sprite_StartPieceMorph).
AnimScript_DropCaller:
    ply
    sec
    rts

; Skips one animation-script command: 1 byte for $80-$AF, 2 for $B0-$EF, 3 for $F0-$F7, 4 for
; $F8-$FE, added to the pointer at DP $00 (morphScriptPtr); $FF goes to AnimScript_DropCaller.
; In: A = command (8-bit). Leaves 16-bit A. RTS.
AnimScript_SkipCommand:
    .a8
    cmp #$FF
    beq AnimScript_DropCaller
    cmp #$B0
    bcs @notOneByte
    lda #$01
    bra @advance
@notOneByte:
    cmp #$F0
    bcs @notTwoByte
    lda #$02
    bra @advance
@notTwoByte:
    cmp #$F8
    bcs @fourBytes
    lda #$03
    bra @advance
@fourBytes:
    lda #$04
@advance:
    rep #$20
    .a16
    and #$0007
    clc
    adc z:animScriptPtr
    sta z:animScriptPtr
    rts

; Far entry of Map_ApplyScrollPreset for Map_Load. Leaves 8-bit A/X/Y. RTL.
Map_ApplyScrollPresetFar:
    jsr Map_ApplyScrollPreset
    rtl

; Applies the map's scroll preset: clears layerScrollState ($40 bytes), takes byte 0 of the 4-byte
; record Map_ScrollPresets + 4 * scrollPreset (low nibble cleared when layer1Width = 0, high nibble when
; layer2Width = 0) back into scrollPreset and its four 2-bit fields into layerScrollState +$00/+$10/
; +$20/+$30. Per layer present: record byte 3 nibble non-zero = Layer_SetWaveFromTable, else byte 1
; (layer 1) / byte 2 (layer 2) nibbles = Layer_SetScrollMode for its two axes. 8-bit A/X/Y. RTS.
Map_ApplyScrollPreset:
    sep #$30
    .a8
    .i8
    lda #$00
    tax
@clearState:
    sta a:layerScrollState,x
    inx
    cpx #$40
    bcc @clearState
    lda z:scrollPreset
    asl a
    asl a
    tax
    lda f:Map_ScrollPresets,x
    ldy z:layer1Width
    bne @testLayer2
    and #$F0
@testLayer2:
    ldy z:layer2Width
    bne @storePreset
    and #$0F
@storePreset:
    sta z:scrollPreset
    and #$03
    sta a:layerScrollState
    lda z:scrollPreset
    lsr a
    lsr a
    and #$03
    sta a:layerScrollState+16
    lda z:scrollPreset
    lsr a
    lsr a
    lsr a
    lsr a
    and #$03
    sta a:layerScrollState+32
    lda z:scrollPreset
    asl a
    rol a
    rol a
    and #$03
    sta a:layerScrollState+48
    ldy #$00
    lda z:layer1Width
    beq @layer2
    lda f:Map_ScrollPresets+3,x
    and #$0F
    beq @layer1Modes
    jsr Layer_SetWaveFromTable
    bra @layer2
@layer1Modes:
    lda f:Map_ScrollPresets+1,x
    and #$0F
    jsr Layer_SetScrollMode
    ldy #$10
    lda f:Map_ScrollPresets+1,x
    lsr a
    lsr a
    lsr a
    lsr a
    jsr Layer_SetScrollMode
@layer2:
    ldy #$20
    lda z:layer2Width
    beq @done
    lda f:Map_ScrollPresets+3,x
    lsr a
    lsr a
    lsr a
    lsr a
    beq @layer2Modes
    jsr Layer_SetWaveFromTable
    bra @done
@layer2Modes:
    lda f:Map_ScrollPresets+2,x
    and #$0F
    jsr Layer_SetScrollMode
    ldy #$30
    lda f:Map_ScrollPresets+2,x
    lsr a
    lsr a
    lsr a
    lsr a
    jsr Layer_SetScrollMode
@done:
    rts

; Sets one axis's scroll mode from the low nibble of A (Y = axis offset in layerScrollState): 0 nothing;
; 1-7 auto-scroll (+2 = 2) at speed +6/+7 = $0.55, $0.80, 1, 2, 3, 4, 8 pixels; 9-15 the same with
; +5 = $80; 8 wave (+2 = 1) with Layer_SetWaveParams from frameCounter & $13FF (frameCounter++).
; In: 8-bit A/X/Y. RTS.
Layer_SetScrollMode:
    .a8
    and #$0F
    beq @done
    cmp #$08
    beq @mode8Wave
    bcc @setAutoScroll
    pha
    lda #$80
    sta a:layerScrollState+5,y
    pla
@setAutoScroll:
    pha
    lda #$02
    sta a:layerScrollState+2,y
    pla
    and #$07
    dec a
    bne @notSpeed1
    lda #$55
    sta a:layerScrollState+6,y
    rts
@notSpeed1:
    dec a
    bne @testSpeed5
    lda #$80
    sta a:layerScrollState+6,y
@testSpeed5:
    cmp #$05
    bne @storeSpeed
    lda #$08
@storeSpeed:
    sta a:layerScrollState+7,y
@done:
    rts
@mode8Wave:
    lda #$01
    sta a:layerScrollState+2,y
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:frameCounter
    inc z:frameCounter
    and #$13FF
    jmp Layer_SetWaveParams

; Wave scroll for a layer: Layer_SetWaveParams for axis Y with the word at Map_ScrollPresets + X and for
; axis Y+$10 with the word at +X+2 (the preset record itself: the A * 2 it computes is never used), then
; mode 3 at +2 of axes Y+$10 and Y+$20. In: X = record offset (kept), Y = axis offset.
; Out: Y = Y+$10. 8-bit A. RTS.
Layer_SetWaveFromTable:
    .a8
    and #$0F
    asl a
    phx
    rep #$20
    .a16
    lda f:$7FFFFF & Map_ScrollPresets,x
    jsr Layer_SetWaveParams
    rep #$20
    tya
    clc
    adc #$0010
    tay
    lda f:$7FFFFF & (Map_ScrollPresets+2),x
    jsr Layer_SetWaveParams
    sep #$20
    .a8
    lda #$03
    sta a:layerScrollState+2,y
    sta a:layerScrollState+18,y
    plx
    rts

; Stores wave parameters for axis Y from the word in A: layerScrollState +$0A = (A & $1F) << 5,
; +$0C = bits 5-7 of A + 1, +$0E = high byte of A + 1 (word), +$06 = 0 (word). Leaves 8-bit A. RTS.
Layer_SetWaveParams:
    rep #$20
    .a16
    pha
    and #$001F
    xba
    lsr a
    lsr a
    lsr a
    sta a:layerScrollState+10,y
    pla
    sep #$20
    .a8
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    sta a:layerScrollState+12,y
    xba
    rep #$20
    .a16
    and #$00FF
    inc a
    sta a:layerScrollState+14,y
    lda #$0000
    sta a:layerScrollState+6,y
    sep #$20
    .a8
    rts

; Globe NMI part: sets the four position-marker sprites (oamBuffer +0..+15) and DMAs those 16 bytes
; to OAM on channel 7. In: A (16-bit) = frameCounter; bit 4 set = blink off (y = $E0 for the four,
; and the fifth sprite's x/y), clear = the 2x2 marker at x $70-$80, y $60-$70. 8-bit X. RTL.
Globe_UploadMarkerOam:
    .a16
    bit #$0010
    beq @showMarker
    lda #$E0FF
    sta a:oamBuffer
    sta a:oamBuffer+4
    sta a:oamBuffer+8
    sta a:oamBuffer+16
    bra @storeLast
@showMarker:
    lda #$6070
    sta a:oamBuffer
    lda #$6080
    sta a:oamBuffer+4
    lda #$7070
    sta a:oamBuffer+8
    lda #$7080
@storeLast:
    sta a:oamBuffer+12
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #$0400
    sta a:DMAP7
    .i8
    ldx #$00
    stx a:A1B7
    lda #$0010
    sta a:DASL7
    ldx #$80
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
    sta a:oamBuffer+18
    lda z:frameCounter
    bit #$0010
    beq @showMarker
    lda #$E0FF
    sta a:oamBuffer
    sta a:oamBuffer+4
    sta a:oamBuffer+8
    bra @storeLast
@showMarker:
    jsr FlatMap_GetMarkerPosition
    sta a:oamBuffer
    sep #$20
    .a8
    pha
    clc
    adc #$10
    rep #$20
    .a16
    sta a:oamBuffer+4
    sep #$20
    .a8
    pla
    xba
    clc
    adc #$10
    xba
    rep #$20
    .a16
    sta a:oamBuffer+8
    sep #$20
    .a8
    clc
    adc #$10
    rep #$20
    .a16
@storeLast:
    sta a:oamBuffer+12
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #$0400
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0014
    sta a:DASL7
    ldx #$80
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
    sta a:oamBuffer+17
    lda z:flatMarkerX
    sta a:oamBuffer+16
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

; Picks the character controller X switches to (Field_HandleMenuButtons): of the two other characters
; (current = controllerCharMask,X bits 1-2), the one Party_IsCharacterAvailable accepts, or when both
; are, alternately the lower / higher one by characterSwitchToggle (flipped). In: X = controller (0/1).
; Out: carry clear = found, X = actor (16-bit); carry set = none. 8-bit A, 16-bit X/Y. RTL.
Field_SelectNextCharacter:
    lda z:controllerCharMask,x
    .a8
    and #$06
    xba
    lda #$00
    rep #$10
    .i16
    tay
    cpy #$0000
    beq @fromChar0
    cpy #$0200
    beq @fromChar1
    stz z:otherCharactersFree
    ldx #$0000
    jsr Party_IsCharacterAvailable
    bcs @char2TestChar1
    inc z:otherCharactersFree
@char2TestChar1:
    ldx #$0200
    jsr Party_IsCharacterAvailable
    bcs @pickFromChar2
    inc z:otherCharactersFree
    inc z:otherCharactersFree
@pickFromChar2:
    lda z:otherCharactersFree
    beq @noneFree
    cmp #$01
    beq @selectChar0
    cmp #$02
    beq @selectChar1
    lda z:characterSwitchToggle
    eor #$01
    sta z:characterSwitchToggle
    lsr a
    bcs @selectChar0
    bcc @selectChar1
@fromChar1:
    stz z:otherCharactersFree
    ldx #$0000
    jsr Party_IsCharacterAvailable
    bcs @char1TestChar2
    inc z:otherCharactersFree
@char1TestChar2:
    ldx #$0400
    jsr Party_IsCharacterAvailable
    bcs @pickFromChar1
    inc z:otherCharactersFree
    inc z:otherCharactersFree
@pickFromChar1:
    lda z:otherCharactersFree
    beq @noneFree
    cmp #$01
    beq @selectChar0
    cmp #$02
    beq @selectChar2
    lda z:characterSwitchToggle
    eor #$01
    sta z:characterSwitchToggle
    lsr a
    bcs @selectChar0
    bcc @selectChar2
@noneFree:
    sec
    rtl
@fromChar0:
    stz z:otherCharactersFree
    ldx #$0200
    jsr Party_IsCharacterAvailable
    bcs @char0TestChar2
    inc z:otherCharactersFree
@char0TestChar2:
    ldx #$0400
    jsr Party_IsCharacterAvailable
    bcs @pickFromChar0
    inc z:otherCharactersFree
    inc z:otherCharactersFree
@pickFromChar0:
    lda z:otherCharactersFree
    beq @noneFree
    cmp #$01
    beq @selectChar1
    cmp #$02
    beq @selectChar2
    lda z:characterSwitchToggle
    eor #$01
    sta z:characterSwitchToggle
    lsr a
    bcs @selectChar1
@selectChar2:
    lda #$04
    bra @returnActor
@selectChar1:
    lda #$02
    bra @returnActor
@selectChar0:
    lda #$00
@returnActor:
    xba
    lda #$00
    tax
    clc
    rtl

; Tests whether character X can be switched to: slotState non-zero and bit 7 clear, no controller on it
; (controllerMask | heldControllerMask = 0) and no status bit of $C160. In: X = actor (16-bit), 8-bit A.
; Out: carry clear = available. RTS.
Party_IsCharacterAvailable:
    lda f:actors+Actor::slotState,x
    beq @unavailable
    bmi @unavailable
    lda f:actors+Actor::controllerMask,x
    ora f:actors+Actor::heldControllerMask,x
    bne @unavailable
    rep #$20
    .a16
    lda f:actors+Actor::status,x
    bit #$C160
    sep #$20
    .a8
    bne @unavailable
    clc
    rts
@unavailable:
    sec
    rts

; Resets the field state when a game starts from the file select (Field_StartFromFileSelect): clears
; the event VM words (eventState ... eventReturnPtr), doorMode, screenEffects, fadeDelay, brightness,
; mapChangeFlags, joypadPrevious+1, partyScriptControl, flightSpin; flight position flightX/Y =
; $200/$208, flightHeading 0, flightAltitude $44, flightView $80; flightMode bits 7/6 = eventFlags+2
; bits 1/0. Leaves 8-bit A/X. RTL.
Field_ResetState:
    sep #$10
    .i8
    rep #$20
    .a16
    stz z:eventState
    stz z:eventScriptPtr+1
    stz z:eventTriggerActor
    stz z:eventReturnPtr
    stz z:eventReturnPtr+1
    stz z:doorMode
    stz z:screenEffects
    stz z:fadeDelay
    stz z:brightness
    stz z:mapChangeFlags
    stz z:joypadPrevious+1
    stz z:partyScriptControl
    stz z:flightSpin
    lda #$0000
    sta z:flightHeading
    lda #$0044
    sta z:flightAltitude
    lda #$0080
    sta z:flightView
    lda #$0200
    sta z:flightX
    lda #$0208
    sta z:flightY
    sep #$20
    .a8
    lda f:eventFlags+2
    lsr a
    ror a
    ror a
    and #$C0
    sta z:flightMode
    rtl

; Far entry of Map_ApplyDisplaySettings for Map_Load. RTL.
Map_ApplyDisplaySettingsFar:
    jsr Map_ApplyDisplaySettings
    rtl

; Applies the map's display settings: the 9-byte Map_DisplaySettings record of displaySettingByte & $3F
; goes to mosaicShadow, tmShadow, tsShadow, cgadsubShadow, displaySettingByte4, displaySettingBytes56 and
; backdropColour (also colour 0 of bgPaletteShadow and bgPaletteCopy); clears hdmaenShadow, rowDrawRequest
; and DASH0-7; writes MOSAIC, TM, TS, CGADSUB from the shadows, clears the window registers (windows
; 0-255), CGWSEL = 2, COLDATA = 0, OBSEL and obselShadow = $63. Leaves 8-bit A/X/Y. RTS.
Map_ApplyDisplaySettings:
    rep #$30
    .a16
    .i16
    lda z:displaySettingByte
    and #$003F
    sta z:displaySettingIndex
    asl a
    asl a
    asl a
    clc
    adc z:displaySettingIndex
    tax
    lda f:Map_DisplaySettings,x
    sta z:mosaicShadow
    lda f:Map_DisplaySettings+2,x
    sta z:tsShadow
    lda f:Map_DisplaySettings+4,x
    sta z:displaySettingByte4
    lda f:Map_DisplaySettings+5,x
    sta z:displaySettingBytes56
    lda f:Map_DisplaySettings+7,x
    sta z:backdropColour
    sta a:bgPaletteShadow
    sta f:bgPaletteCopy
    stz z:hdmaenShadow
    stz z:rowDrawRequest
    stz a:DASH0
    stz a:DASH1
    stz a:DASH2
    stz a:DASH3
    stz a:DASH4
    stz a:DASH5
    stz a:DASH6
    stz a:DASH7
    sep #$30
    .a8
    .i8
    lda z:mosaicShadow
    sta a:MOSAIC
    stz a:W12SEL
    stz a:W34SEL
    stz a:WOBJSEL
    stz a:WBGLOG
    stz a:WOBJLOG
    lda z:tmShadow
    sta a:TM
    lda z:tsShadow
    sta a:TS
    stz a:TMW
    stz a:TSW
    lda #$02
    sta a:CGWSEL
    lda z:cgadsubShadow
    sta a:CGADSUB
    stz a:COLDATA
    lda #$00
    sta a:WH0
    sta a:WH2
    lda #$FF
    sta a:WH1
    sta a:WH3
    lda #$60
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora #$60
    sta z:obselShadow
    sta a:OBSEL
    rts

; Header byte 4 handler (A = the byte): bits 0-4 -> scrollPreset. Unless mapChangeFlags = $83, moves
; mapHeaderByte4 to prevMapHeaderByte4 and stores the new byte; when bit 5 is set in exactly one of
; the two, returnDoor = lastDoor (set only in the new map) or 0 (set only in the old one). JSL, A 8-bit.
Map_SetHeaderByte4:
    pha
    .a8
    and #$1F
    sta z:scrollPreset
    pla
    xba
    lda z:mapChangeFlags
    cmp #$83
    beq @done
    lda a:mapHeaderByte4
    rep #$20
    .a16
    sta a:prevMapHeaderByte4
    and #$2020
    beq @done
    cmp #$2020
    beq @done
    eor #$0020
    beq @storeReturnDoor
    lda a:lastDoor
@storeReturnDoor:
    sta a:returnDoor
@done:
    sep #$20
    .a8
    rtl

; Copies spritePaletteSave back to spritePaletteShadow ($100 bytes) after a menu (Menu_CallAndApply,
; Event_EndShopMenu). Needs DB = $7E. Y preserved. Leaves 16-bit A/X/Y. RTL.
Palette_RestoreSprites:
    rep #$30
    .a16
    .i16
    phy
    ldy #$00FE
@copyLoop:
    lda a:.loword(spritePaletteSave),y
    sta a:spritePaletteShadow,y
    dey
    dey
    bpl @copyLoop
    ply
    rtl

; Saves spritePaletteShadow to spritePaletteSave ($100 bytes) for Oam_RemapSpritePalettes.
; Needs DB = $7E. Y preserved. Leaves 16-bit A/X/Y. RTL.
Palette_SaveSprites:
    rep #$30
    .a16
    .i16
    phy
    ldy #$00FE
@copyLoop:
    lda a:spritePaletteShadow,y
    sta a:.loword(spritePaletteSave),y
    dey
    dey
    bpl @copyLoop
    ply
    rtl

; Copies a piece list twice into the actor's piece buffer (spritePieceBuffers + X/2) and mirrors the
; first copy: each offset (positive values capped at $70) becomes -(n + 16), both flips toggled.
; In: X = actor (16-bit), Y = list (bank DB), drawPieceCount = pieces. Out: X = buffer address
; ($C000 | X/2), drawPieceCount doubled. 16-bit A. RTL.
Sprite_AddMirroredPieces:
    rep #$20
    .a16
    txa
    lsr a
    tax
    phx
    phy
    jsr Sprite_CopyPiecesToBuffer
    ply
    jsr Sprite_CopyPiecesToBuffer
    plx
    phx
    sep #$20
    .a8
    lda z:drawPieceCount
    asl z:drawPieceCount
@nextPiece:
    pha
    lda a:.loword(spritePieceBuffers),x
    bmi @mirrorX
    cmp #$71
    bcc @mirrorX
    lda #$70
@mirrorX:
    clc
    adc #$0F
    eor #$FF
    sta a:.loword(spritePieceBuffers),x
    lda a:.loword(spritePieceBuffers+1),x
    bmi @mirrorY
    cmp #$71
    bcc @mirrorY
    lda #$70
@mirrorY:
    clc
    adc #$0F
    eor #$FF
    sta a:.loword(spritePieceBuffers+1),x
    lda a:.loword(spritePieceBuffers+3),x
    eor #$C0
    sta a:.loword(spritePieceBuffers+3),x
    inx
    inx
    inx
    inx
    pla
    dec a
    bne @nextPiece
    rep #$20
    .a16
    pla
    ora #$C000
    tax
    rtl

; Copies drawPieceCount 4-byte pieces from Y (bank DB) to spritePieceBuffers + X. Out: X, Y past the
; copied pieces. 16-bit A. RTS.
Sprite_CopyPiecesToBuffer:
    rep #$20
    .a16
    lda z:drawPieceCount
    and #$00FF
@copyLoop:
    pha
    lda a:$0000,y
    sta a:.loword(spritePieceBuffers),x
    lda a:$0002,y
    sta a:.loword(spritePieceBuffers+2),x
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    pla
    dec a
    bne @copyLoop
    rts

; Builds a swing arc for Actor_BuildWeaponPieces: the piece count (first byte at [spriteFramePtr] & $3F)
; and offsets decoded like Actor_DecodeWeaponPieces into spritePieceBuffers + X/2, tiles numbered from
; framePieceTile (+2 per piece, rows of 10); then weaponBoxSize = 0, arcPiecesToAdd = the count,
; arcSourceOffset / pieceAnimCount / arcRingIndex = 0, pieceAnimFlags = $40 and Actor_StepSwingArc.
; In: X = actor (16-bit), spriteActor, weaponHeaderFlags, weaponOffsetX/Y, frameFlipBits. RTL.
Actor_BuildSwingArc:
    sep #$20
    .a8
    lda #$0A
    sta z:arcRowPiecesLeft
    rep #$20
    .a16
    lda [spriteFramePtr]
    inc z:spriteFramePtr
    and #$003F
    sta a:.loword(actors+Actor::pieceAnimFlags),x
    tay
    txa
    lsr a
    tax
@nextPiece:
    rep #$20
    lda [spriteFramePtr]
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    sep #$20
    .a8
    xba
    asl a
    ror z:weaponOffsetSigns
    xba
    asl a
    ror z:weaponOffsetSigns
    cmp #$80
    bcc @positiveY
    bit z:weaponHeaderFlags
    bvs @negativeYScaled
    ror a
@negativeYScaled:
    clc
    adc z:weaponOffsetY
    bit z:frameFlipBits
    bmi @mirrorY
    bpl @decodeX
@positiveY:
    bit z:weaponHeaderFlags
    bvs @positiveYScaled
    lsr a
@positiveYScaled:
    clc
    adc z:weaponOffsetY
    bit z:frameFlipBits
    bpl @decodeX
@mirrorY:
    clc
    adc #$0F
    eor #$FF
@decodeX:
    xba
    bpl @positiveX
    bit z:weaponHeaderFlags
    bvs @negativeXScaled
    sec
    ror a
@negativeXScaled:
    clc
    adc z:weaponOffsetX
    bit z:frameFlipBits
    bvs @mirrorX
    bvc @storePiece
@positiveX:
    bit z:weaponHeaderFlags
    bvs @positiveXScaled
    lsr a
@positiveXScaled:
    clc
    adc z:weaponOffsetX
    bit z:frameFlipBits
    bvc @storePiece
@mirrorX:
    clc
    adc #$0F
    eor #$FF
@storePiece:
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers),x
    sep #$20
    .a8
    lda z:weaponOffsetSigns
    eor z:frameFlipBits
    and #$C0
    ora z:framePieceTile+1
    sta a:.loword(spritePieceBuffers+3),x
    lda z:framePieceTile
    sta a:.loword(spritePieceBuffers+2),x
    clc
    adc #$02
    bit #$10
    beq @storeTile
    adc #$10
    bcc @storeTile
    inc z:framePieceTile+1
@storeTile:
    sta z:framePieceTile
    dec z:arcRowPiecesLeft
    bne @advance
    lda #$0A
    sta z:arcRowPiecesLeft
    rep #$20
    .a16
    lda z:framePieceTile
    sec
    sbc #$0024
    bit #$0010
    beq @storeRowTile
    sbc #$0010
@storeRowTile:
    sta z:framePieceTile
    sep #$20
    .a8
@advance:
    inx
    inx
    inx
    inx
    dey
    beq @start
    brl @nextPiece
@start:
    ldx z:spriteActor
    rep #$20
    .a16
    sep #$20
    .a8
    stz a:.loword(actors+Actor::weaponBoxSize),x
    stz a:.loword(actors+Actor::weaponBoxSize+1),x
    lda a:.loword(actors+Actor::pieceAnimFlags),x
    sta a:.loword(actors+Actor::arcPiecesToAdd),x
    stz a:.loword(actors+Actor::arcSourceOffset),x
    stz a:.loword(actors+Actor::pieceAnimCount),x
    stz a:.loword(actors+Actor::arcRingIndex),x
    lda #$40
    sta a:.loword(actors+Actor::pieceAnimFlags),x
    jsr Actor_StepSwingArc
    rtl

; Far entry of Actor_StepSwingArc for Effect_MoveOnTarget. RTL.
Actor_StepSwingArcFar:
    jsr Actor_StepSwingArc
    rtl

; Steps a swing arc one frame. While arcPiecesToAdd is non-zero: copies the next built piece
; (spritePieceBuffers + X/2 + arcSourceOffset, which moves on by 4) into the 10-entry ring of
; effectPieces at arcRingIndex, pieceAnimCount + 1 (at most 10), arcPiecesToAdd - 1. Afterwards:
; pieceAnimCount - 1 and the newest pieceAnimCount built pieces copied to effectPieces in order, so
; the oldest drops off; at 0 pieceAnimFlags and effectPieceCount are cleared.
; In: X = actor (16-bit). A width on return varies (16-bit after the copy). RTS.
Actor_StepSwingArc:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::arcPiecesToAdd),x
    bne @addPiece
    brl @removePiece
@addPiece:
    rep #$20
    .a16
    txa
    lsr a
    sta z:arcAddSource
    lda a:.loword(actors+Actor::arcSourceOffset),x
    and #$00FF
    ora z:arcAddSource
    tay
    phx
    stx z:arcActor
    lda a:.loword(actors+Actor::arcRingIndex),x
    and #$00FF
    asl a
    asl a
    clc
    adc #$00D0
    ora z:arcActor
    tax
    lda a:.loword(spritePieceBuffers),y
    sta a:.loword(actors),x
    lda a:.loword(spritePieceBuffers+2),y
    sta a:.loword(actors+2),x
    plx
    sep #$20
    .a8
    lda a:.loword(actors+Actor::arcSourceOffset),x
    clc
    adc #$04
    sta a:.loword(actors+Actor::arcSourceOffset),x
    lda a:.loword(actors+Actor::arcRingIndex),x
    inc a
    cmp #$0A
    bcc @storeRingIndex
    lda #$00
@storeRingIndex:
    sta a:.loword(actors+Actor::arcRingIndex),x
    lda a:.loword(actors+Actor::pieceAnimCount),x
    inc a
    cmp #$0B
    bcc @storeCount
    lda #$0A
@storeCount:
    sta a:.loword(actors+Actor::pieceAnimCount),x
    dec a:.loword(actors+Actor::arcPiecesToAdd),x
    rts
@removePiece:
    lda a:.loword(actors+Actor::pieceAnimCount),x
    dec a
    sta a:.loword(actors+Actor::pieceAnimCount),x
    bne @copyRing
    stz a:.loword(actors+Actor::pieceAnimFlags),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    rts
@copyRing:
    pha
    stx z:arcCopySource
    asl a
    asl a
    sta z:arcCopySource
    lda a:.loword(actors+Actor::arcSourceOffset),x
    sec
    sbc z:arcCopySource
    sta z:arcCopySource
    lsr z:arcCopySource+1
    ldy z:arcCopySource
    pla
    rep #$20
    .a16
    and #$00FF
    phx
@copyLoop:
    pha
    lda a:.loword(spritePieceBuffers),y
    sta a:.loword(actors+Actor::effectPieces),x
    lda a:.loword(spritePieceBuffers+2),y
    sta a:.loword(actors+Actor::effectPieces+2),x
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    pla
    dec a
    bne @copyLoop
    plx
    rts

WorldMap_HdmaSetup:
    .byte $60, $00, $10, $FF, $02, $10, $A0, $00
    .byte $0C, $00, $60, $00, $11, $FF, $02, $11
    .byte $A0, $40, $0C, $00, $60, $00, $12, $FF
    .byte $02, $12, $A0, $80, $0C, $00, $60, $00
    .byte $13, $FF, $02, $13, $A0, $C0, $0C, $00

; Register blocks of DMA channels 0-5 (8 bytes each, DMAPn..), copied by WorldMap_InitHdma.
WorldMap_HdmaChannelRegs:
    .byte $42, $1B, $D8, $0F, $00, $00, $00, $00
    .byte $42, $1C, $E2, $0F, $00, $00, $00, $00
    .byte $42, $1D, $EC, $0F, $00, $00, $00, $00
    .byte $42, $1E, $D8, $0F, $00, $00, $00, $00
    .byte $42, $0E, $F6, $0F, $00, $00, $00, $00
    .byte $40, $32, $00, $0F, $00, $00, $00, $00

; World-map HDMA set-up (DB = $02 while it runs): copies WorldMap_HdmaSetup ($28 bytes) to
; perspM7AdHdma and the 8-byte register blocks of WorldMap_HdmaChannelRegs to DMA channels 0-5.
; In: 16-bit A, 8-bit X. DB preserved. RTL.
WorldMap_InitHdma:
    phb
    .i8
    ldx #$02
    phx
    plb
    ldx #$26
@copySetup:
    lda f:WorldMap_HdmaSetup,x
    sta a:perspM7AdHdma,x
    dex
    dex
    bpl @copySetup
    ldx #$06
@copyChannels:
    lda f:WorldMap_HdmaChannelRegs,x
    sta a:DMAP0,x
    lda f:WorldMap_HdmaChannelRegs+8,x
    sta a:DMAP1,x
    lda f:WorldMap_HdmaChannelRegs+16,x
    sta a:DMAP2,x
    lda f:WorldMap_HdmaChannelRegs+24,x
    sta a:DMAP3,x
    lda f:WorldMap_HdmaChannelRegs+32,x
    sta a:DMAP4,x
    lda f:WorldMap_HdmaChannelRegs+40,x
    sta a:DMAP5,x
    dex
    dex
    bpl @copyChannels
    plb
    rtl

; Loads the globe / flat-map marker sprites during forced blank: four 4bpp tiles from Map_MarkerTileRows
; written straight to VRAM (word $7E00: plane-0 tile, plane-0 tile, plane-1 tile; word $7F00: two
; plane-0 tiles), then Oam_InitBuffers and Oam_DmaBuffer. Leaves 8-bit A/X. RTL.
Map_InitMarkerSprites:
    sep #$20
    .a8
    lda #$80
    sta a:VMAIN
    stz a:VMADDL
    lda #$7E
    sta a:VMADDH
    .i8
    ldx #$00
    jsr Map_UploadMarkerTilePlane0
    jsr Map_UploadMarkerTilePlane0
    jsr Map_UploadMarkerTilePlane1
    stz a:VMADDL
    lda #$7F
    sta a:VMADDH
    jsr Map_UploadMarkerTilePlane0
    jsr Map_UploadMarkerTilePlane0
    jsr Oam_InitBuffers
    jsr Oam_DmaBuffer
    rtl

; Writes one 4bpp tile to VRAM (VMAIN = $80 set by the caller) with only bit plane 0 used: 8 bytes of
; Map_MarkerTileRows at X as the low bytes of words 0-7, then 8 zero words. Out: X + 8. RTS.
Map_UploadMarkerTilePlane0:
    .i8
    ldy #$00
@rowLoop:
    lda f:Map_MarkerTileRows,x
    sta a:VMDATAL
    stz a:VMDATAH
    inx
    iny
    cpy #$08
    bcc @rowLoop
@clearLoop:
    stz a:VMDATAL
    stz a:VMDATAH
    dey
    bne @clearLoop
    rts

; Same as Map_UploadMarkerTilePlane0 with the 8 bytes in bit plane 1 (high bytes of words 0-7).
; Out: X + 8. RTS.
Map_UploadMarkerTilePlane1:
    .i8
    ldy #$00
@rowLoop:
    stz a:VMDATAL
    lda f:Map_MarkerTileRows,x
    sta a:VMDATAH
    inx
    iny
    cpy #$08
    bcc @rowLoop
@clearLoop:
    stz a:VMDATAL
    stz a:VMDATAH
    dey
    bne @clearLoop
    rts

; Sets up oamBuffer for the globe / flat-map marker: all 128 sprites hidden (x/y = $FF/$E0), oamHighBuffer
; cleared and its first byte $AA (sprites 0-3 large), sprites 0-3 = tile $E0 of the second name table,
; priority 3, palette 7, flips none / h / v / both; OBSEL = $03 (not obselShadow), CGRAM colour $81 =
; $FFFF. Leaves 8-bit A/X/Y. RTS.
Oam_InitBuffers:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$E0FF
@hideLoop:
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    cpx #$0200
    bcc @hideLoop
@clearHighLoop:
    stz a:oamBuffer,x
    inx
    cpx #$0220
    bcc @clearHighLoop
    lda #$00AA
    sta a:oamHighBuffer
    lda #$3FE0
    sta a:oamBuffer+2
    lda #$7FE0
    sta a:oamBuffer+6
    lda #$BFE0
    sta a:oamBuffer+10
    lda #$FFE0
    sta a:oamBuffer+14
    sep #$30
    .a8
    .i8
    lda #$03
    sta a:OBSEL
    lda #$81
    sta a:CGADD
    lda #$FF
    sta a:CGDATA
    sta a:CGDATA
    rts

; DMAs oamBuffer to OAM now (channel 7, $220 bytes); for forced blank. Leaves 8-bit A/X. RTS.
Oam_DmaBuffer:
    rep #$20
    .a16
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #$0400
    sta a:DMAP7
    lda #$0220
    sta a:DASL7
    sep #$20
    .a8
    .i8
    ldx #$00
    stx a:A1B7
    ldx #$80
    stx a:MDMAEN
    rts

Map_MarkerTileRows:
    .incbin "rom/C2AECC.bin"

; Copies AnimScript_SpeedTableRom ($70 bytes) to animSpeedTable with MVN (Party_InitForMap).
; DB preserved. Leaves 16-bit A/X/Y. RTL.
AnimScript_LoadSpeedTable:
    phb
    rep #$30
    .a16
    .i16
    ldx #.loword(AnimScript_SpeedTableRom)
    ldy #$C700
    lda #$006F
    mvn AnimScript_SpeedTableRom,$7E0000
    plb
    rtl

; Speeds for animation-script commands $8F-$AA, 4 bytes each: x, y, z, unused. The x
; speed is mirrored by facing; $80 leaves a speed unchanged.
AnimScript_SpeedTableRom:
    .byte $00, $00, $00, $00
    .byte $01, $80, $80, $00
    .byte $02, $80, $80, $00
    .byte $03, $80, $80, $00
    .byte $04, $80, $80, $00
    .byte $81, $80, $80, $00
    .byte $82, $80, $80, $00
    .byte $83, $80, $80, $00
    .byte $84, $80, $80, $00
    .byte $80, $01, $80, $00
    .byte $80, $02, $80, $00
    .byte $80, $03, $80, $00
    .byte $80, $04, $80, $00
    .byte $80, $81, $80, $00
    .byte $80, $82, $80, $00
    .byte $80, $83, $80, $00
    .byte $80, $84, $80, $00
    .byte $80, $80, $01, $00
    .byte $80, $80, $02, $00
    .byte $80, $80, $03, $00
    .byte $80, $80, $04, $00
    .byte $80, $80, $FF, $00
    .byte $80, $80, $FE, $00
    .byte $80, $80, $FD, $00
    .byte $80, $80, $FC, $00
    .byte $00, $80, $80, $00
    .byte $80, $00, $80, $00
    .byte $80, $80, $00, $00

WorldMap_HorizonHdmaHead:
    .byte $60, $07, $0F, $C2, $08, $0F, $00, $E0

; Builds the world-map horizon HDMA table: WorldMap_HorizonHdmaHead (8 bytes) to horizonFadeHdma, then
; horizonFadeLevels: for rows 0-$3F, (64 - row)^2 / 144 (Math_SquareDiv144) | $E0, for rows $40-$97,
; $E0. Leaves 8-bit A/X/Y. RTL.
WorldMap_BuildHorizonHdma:
    sep #$30
    .a8
    .i8
    ldx #$07
@copyHead:
    lda f:WorldMap_HorizonHdmaHead,x
    sta a:horizonFadeHdma,x
    dex
    bpl @copyHead
    ldx #$00
@curveLoop:
    txa
    eor #$3F
    inc a
    jsr Math_SquareDiv144
    ora #$E0
    sta a:horizonFadeLevels,x
    inx
    cpx #$40
    bcc @curveLoop
    lda #$E0
@fillLoop:
    sta a:horizonFadeLevels,x
    inx
    cpx #$98
    bcc @fillLoop
    rtl

; A * A / $90. In/out: A (8-bit).
Math_SquareDiv144:
    sta a:WRMPYA
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYL
    sta a:WRDIVL
    lda a:RDMPYH
    sta a:WRDIVH
    .a8
    lda #$90
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    rts

; Actor_ClearBarrelStatus for characters 0-2 (far body of Party_ClearBarrelStatus, which sets DB = $7E). RTL.
Party_ClearBarrelStatusFar:
    .i16
    ldx #$0000
    jsr Actor_ClearBarrelStatus
    ldx #$0200
    jsr Actor_ClearBarrelStatus
    ldx #$0400
    jsr Actor_ClearBarrelStatus
    rtl
