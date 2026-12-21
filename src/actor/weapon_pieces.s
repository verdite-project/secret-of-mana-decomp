; actor/weapon_pieces.s
; C0:F1AE-C0:F4AB  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Actor_BuildWeaponPiecesSlots12, Actor_BuildWeaponPiecesSlot0, Actor_BuildWeaponPieces

; Field phase task (Field_RunPhaseTask, jmp): weapon pieces of characters 1 and 2
; (Actor_BuildWeaponPieces), DB = $7E.
Actor_BuildWeaponPiecesSlots12:
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$7E
    pha
    plb
    ldx #$0200
    jsr Actor_BuildWeaponPieces
    rep #$10
    ldx #$0400
    jsr Actor_BuildWeaponPieces
    plb
    rts

; Weapon pieces of character 0: tail-jumps to Actor_BuildWeaponPieces with X = 0.
Actor_BuildWeaponPiecesSlot0:
    rep #$30
    .a16
    .i16
    ldx #$0000
    jmp Actor_BuildWeaponPieces

; Rebuilds actor X's weapon/effect pieces when frameChanged (always cleared here). Rebuilt for +$2F,
; status+1 & $C5 or mapEntityMode bit 7 (frame data bank $D4), and for an effectState (objects only
; in mapEntityMode bit 7; except $20, Effect_UpdateAnimation first and bank $D4 / $D0 for $80-$BF /
; $D3 for $C0+). The frame [weaponPieceTable + weaponPieceIndex] gives weaponPieceHeader (count in
; the low nibble -> effectPieceCount, 11+ cancels), count * 4 tile-stream words at
; effectStreamPtr (tile n -> actor * 8 + $2000 + n * 32, $7F -> $CB00 blank, runs), then the
; pieces into effectPieces: y and x bytes (bit 7 = flip, bits 0-6 a signed offset, doubled when header bit 4) plus
; weaponOffset, mirrored with frameFlags, tiles from effectTileWord in steps of 2. effectState $E0
; ends in Actor_DecodeWeaponPieces (brl); $C0 with header bit 5 and effectKind 5 in
; Actor_BuildSwingArc; other $C0 frames clear pieceAnimFlags and start Sprite_StartPieceMorph when
; header bit 5. Without an effectState, header bit 6 gives the weapon hit box (weaponBoxOffset,
; weaponBoxSize; offset as explicit y/x bytes when header bit 4, else one byte of signed nibbles * 4;
; the size is always one byte of nibbles * 4); otherwise it is cleared.
Actor_BuildWeaponPieces:
    sep #$20
    .a8
    rep #$10
    .i16
    stx z:spriteActor
    lda a:.loword(actors+Actor::forcedAnimId),x
    bne @checkFrameChanged
    lda a:.loword(actors+Actor::effectState),x
    beq @noEffect
    bit z:mapEntityMode
    bmi @effectFrame
    cpx #3*.sizeof(Actor)
    bcs @noRebuild
@effectFrame:
    cmp #EFFECT_CASTING
    beq @checkFrameChanged
    jsl Effect_UpdateAnimation
    sep #$20
    lda #$D4
    sta z:spriteFramePtr+2
    lda a:.loword(actors+Actor::effectState),x
    and #EFFECT_STATE_MASK
    bpl @testChanged
    dec z:spriteFramePtr+2
    cmp #EFFECT_ON_TARGET
    bcs @testChanged
    lda #$D0
    sta z:spriteFramePtr+2
@testChanged:
    lda a:.loword(actors+Actor::frameChanged),x
    bne @rebuild
@noRebuild:
    stz a:.loword(actors+Actor::frameChanged),x
    rts
@noEffect:
    lda a:.loword(actors+Actor::status+1),x
    bit #.hibyte(STATUS_SPACED_OUT|STATUS_BARREL|STATUS_ENGULFED|STATUS_DEAD)
    bne @checkFrameChanged
    bit z:mapEntityMode
    bpl @noRebuild
@checkFrameChanged:
    lda a:.loword(actors+Actor::frameChanged),x
    beq @noRebuild
    lda #$D4
    sta z:spriteFramePtr+2
@rebuild:
    stz a:.loword(actors+Actor::frameChanged),x
    rep #$20
    .a16
    clc
    lda a:.loword(actors+Actor::weaponPieceTable),x
    adc a:.loword(actors+Actor::weaponPieceIndex),x
    sta z:spriteFramePtr
    lda [spriteFramePtr]
    sta z:spriteFramePtr
    txa
    asl a
    asl a
    asl a
    clc
    adc #$2000
    sta z:frameTileBase
    ldy a:.loword(actors+Actor::effectStreamPtr),x
    sep #$20
    .a8
    stz z:frameTileCount+1
    lda [spriteFramePtr]
    inc z:spriteFramePtr
    bne @readHeader
    inc z:spriteFramePtr+1
@readHeader:
    sta a:.loword(actors+Actor::weaponPieceHeader),x
    sta z:frameHeader
    asl a
    asl a
    sta z:weaponHeaderFlags
    lda z:frameHeader
    and #$0F
    sta a:.loword(actors+Actor::effectPieceCount),x
    bne @hasPieces
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$7F
    sta z:frameBaseHeight
    lda a:.loword(actors+Actor::frameFlags),x
    and #$C0
    sta z:frameFlipBits
    brl @finish
@tooMany:
    stz a:.loword(actors+Actor::effectPieceCount),x
    rts
@hasPieces:
    cmp #$0B
    bcs @tooMany
    asl a
    asl a
    sta z:frameTileCount
    rep #$20
    .a16
    ldx z:frameTileCount
@tileLoop:
    lda [spriteFramePtr]
    bit #$0080
    bne @tileRun
    inc z:spriteFramePtr
    xba
    and #$7F00
    cmp #$7F00
    bne @tileFromBase
    lda #$CB00
    bra @storeTile
@tileFromBase:
    lsr a
    lsr a
    lsr a
    adc z:frameTileBase
@storeTile:
    sta a:$0000,y
    iny
    iny
    dex
    bne @tileLoop
    beq @buildPieces
@tileRun:
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    bit #$0040
    beq @sameTileRun
    pha
    and #$003F
    sta z:frameTileRun
    pla
    and #$7F00
    lsr a
    lsr a
    lsr a
    adc z:frameTileBase
@rowRunLoop:
    sta a:$0000,y
    iny
    iny
    dex
    beq @buildPieces
    dec z:frameTileRun
    bmi @tileLoop
    clc
    adc #$0020
    bra @rowRunLoop
@sameTileRun:
    pha
    and #$003F
    sta z:frameTileRun
    pla
    and #$7F00
    cmp #$7F00
    bne @runFromBase
    lda #$CB00
    bra @sameTileLoop
@runFromBase:
    lsr a
    lsr a
    lsr a
    adc z:frameTileBase
@sameTileLoop:
    sta a:$0000,y
    iny
    iny
    dex
    beq @buildPieces
    dec z:frameTileRun
    bpl @sameTileLoop
    bmi @tileLoop
@buildPieces:
    rep #$30
    ldx z:spriteActor
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$000F
    tay
    sta z:pieceCountUnread
    lda a:.loword(actors+Actor::frameFlags),x
    and #$00C0
    sta z:frameFlipBits
    lda a:.loword(actors+Actor::effectTileWord),x
    sta z:framePieceTile
    sep #$20
    .a8
    lda a:.loword(actors+Actor::framePieces+3),x
    and #$30
    ora z:framePieceTile+1
    sta z:framePieceTile+1
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$7F
    sta z:frameBaseHeight
    lda a:.loword(actors+Actor::weaponOffset),x
    bne @unpackOffset
    sta z:weaponOffsetX
    bra @storeOffsetY
@unpackOffset:
    pha
    and #$0F
    cmp #$08
    bcc @storeOffsetX
    ora #$F0
@storeOffsetX:
    sta z:weaponOffsetX
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @storeOffsetY
    ora #$F0
@storeOffsetY:
    sta z:weaponOffsetY
    lda a:.loword(actors+Actor::effectState),x
    beq @pieceLoop
    pha
    lda #$30
    tsb z:framePieceTile+1
    pla
    cmp #$E0
    bne @notMissiles
    lda a:.loword(actors+Actor::effectKind),x
    cmp #$04
    bne @plainIndex
    rep #$20
    .a16
    txa
    lsr a
    ora a:.loword(actors+Actor::missileSlots+MissileSlot::trailOffset),x
    bra @decodeMissile
@plainIndex:
    rep #$20
    txa
    lsr a
@decodeMissile:
    tax
    brl Actor_DecodeWeaponPieces
@notMissiles:
    .a8
    cmp #$C0
    bne @pieceLoop
    bit z:weaponHeaderFlags
    bpl @pieceLoop
    lda a:.loword(actors+Actor::effectKind),x
    cmp #$05
    bne @pieceLoop
    jsl Actor_BuildSwingArc
    rts
@pieceLoop:
    rep #$20
    .a16
    lda [spriteFramePtr]
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    sep #$20
    .a8
    xba
    asl a
    ror z:weaponPieceFlips
    xba
    asl a
    ror z:weaponPieceFlips
    cmp #$80
    bcc @yPositive
    bit z:weaponHeaderFlags
    bvs @addOffsetY
    ror a
@addOffsetY:
    clc
    adc z:weaponOffsetY
    bit z:frameFlipBits
    bmi @flipY
    bpl @pieceX
@yPositive:
    bit z:weaponHeaderFlags
    bvs @addOffsetYPos
    lsr a
@addOffsetYPos:
    clc
    adc z:weaponOffsetY
    bit z:frameFlipBits
    bpl @pieceX
@flipY:
    clc
    adc #$0F
    eor #$FF
@pieceX:
    xba
    bpl @xPositive
    bit z:weaponHeaderFlags
    bvs @addOffsetX
    sec
    ror a
@addOffsetX:
    clc
    adc z:weaponOffsetX
    bit z:frameFlipBits
    bvs @flipX
    bvc @storePiece
@xPositive:
    bit z:weaponHeaderFlags
    bvs @addOffsetXPos
    lsr a
@addOffsetXPos:
    clc
    adc z:weaponOffsetX
    bit z:frameFlipBits
    bvc @storePiece
@flipX:
    clc
    adc #$0F
    eor #$FF
@storePiece:
    rep #$20
    .a16
    sta a:.loword(actors+Actor::effectPieces),x
    sep #$20
    .a8
    lda z:weaponPieceFlips
    eor z:frameFlipBits
    and #$C0
    ora z:framePieceTile+1
    sta a:.loword(actors+Actor::effectPieces+3),x
    lda z:framePieceTile
    sta a:.loword(actors+Actor::effectPieces+2),x
    clc
    adc #$02
    bit #$10
    beq @storeTileNumber
    adc #$10
    bcc @storeTileNumber
    inc z:framePieceTile+1
@storeTileNumber:
    sta z:framePieceTile
    inx
    inx
    inx
    inx
    dey
    beq @finish
    brl @pieceLoop
@finish:
    sep #$20
    ldx z:spriteActor
    lda a:.loword(actors+Actor::effectState),x
    beq @noEffectBox
    cmp #EFFECT_ON_TARGET
    bne @clearBox
    stz a:.loword(actors+Actor::pieceAnimFlags),x
    bit z:weaponHeaderFlags
    bpl @clearBox
    jsl Sprite_StartPieceMorph
    sep #$20
@clearBox:
    lda #$00
    sta a:.loword(actors+Actor::weaponBoxSize),x
    sta a:.loword(actors+Actor::weaponBoxSize+1),x
    rts
@noEffectBox:
    bit z:frameHeader
    bvc @clearBox
    ldy #$0001
    lda #$10
    bit z:frameHeader
    beq @packedBoxOffset
    lda [spriteFramePtr]
    bit z:frameFlipBits
    bpl @subtractHeight
    eor #$FF
    inc a
@subtractHeight:
    sec
    sbc z:frameBaseHeight
    sbc a:.loword(actors+Actor::height),x
    bvc @storeBoxY
    lda #$80
@storeBoxY:
    sta a:.loword(actors+Actor::weaponBoxOffset+1),x
    lda [spriteFramePtr],y
    bit z:frameFlipBits
    bvc @storeBoxX
    eor #$FF
    inc a
@storeBoxX:
    sta a:.loword(actors+Actor::weaponBoxOffset),x
    iny
    lda [spriteFramePtr],y
    bra @boxSize
@packedBoxOffset:
    lda [spriteFramePtr]
    pha
    and #$0F
    cmp #$08
    bcc @scaleX
    ora #$F0
@scaleX:
    asl a
    asl a
    bit z:frameFlipBits
    bvc @storePackedX
    eor #$FF
    inc a
@storePackedX:
    sta a:.loword(actors+Actor::weaponBoxOffset),x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @scaleY
    ora #$F0
@scaleY:
    asl a
    asl a
    bit z:frameFlipBits
    bpl @subtractHeightPacked
    eor #$FF
    inc a
@subtractHeightPacked:
    sec
    sbc z:frameBaseHeight
    sbc a:.loword(actors+Actor::height),x
    bvc @storePackedY
    lda #$80
@storePackedY:
    sta a:.loword(actors+Actor::weaponBoxOffset+1),x
    lda [spriteFramePtr],y
@boxSize:
    pha
    and #$0F
    asl a
    asl a
    sta a:.loword(actors+Actor::weaponBoxSize),x
    pla
    lsr a
    lsr a
    and #$3C
    sta a:.loword(actors+Actor::weaponBoxSize+1),x
    rts
