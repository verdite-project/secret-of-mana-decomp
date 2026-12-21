; actor/swing_arc.s
; C2:AB54-C2:ADAA  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Sprite_AddMirroredPieces, Actor_BuildSwingArc, Actor_StepSwingArcFar, WorldMap_HdmaSetup
.export WorldMap_HdmaChannelRegs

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
; framePieceTile (+2 per piece, the same 10 tiles again every 10 pieces); then weaponBoxSize = 0, arcPiecesToAdd = the count,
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
    ror z:weaponPieceFlips
    xba
    asl a
    ror z:weaponPieceFlips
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
    lda z:weaponPieceFlips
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

; Four 10-byte HDMA indirect tables, copied by WorldMap_InitHdma to perspM7AdHdma, perspM7BHdma, perspM7CHdma
; and perspRowHdma: table n (0-3) gives 96 lines the word at $1n00, then 127 lines one word a line from $1n02
; and 32 lines one word a line from $0C00 + n * $40, then the end byte.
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
