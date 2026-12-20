; actor/frame_tiles.s
; C1:FB79-C1:FCF7  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Actor_LoadAnimFrameTiles

; Loads the tiles of the actor's next animation frame: frame id = high byte of the word at D1:(animListPtr +
; 2 * animStep), frameFlip = its low byte & $C0; frame pointer = frameBank:(typeRecord+2 + 2 * id), parsed
; by Sprite_ParseFrameFar (spriteActor = X) and DMAed (Actor_DmaFrameTiles). Then animStep++, frameTile += $28
; (+$10 more when that sets bit 4). Also sets frameStreamPtr+1 = $0E and clears groundAttr. In: X = actor. RTS.
Actor_LoadAnimFrameTiles:
    sep #$20
    .a8
    lda #$0E
    sta a:.loword(actors+Actor::frameStreamPtr+1),x
    stz a:.loword(actors+Actor::groundAttr),x
    lda #$D1
    sta z:animStepFramePtr+2
    lda a:.loword(actors+Actor::animStep),x
    rep #$20
    .a16
    and #$00FF
    asl a
    adc a:.loword(actors+Actor::animListPtr),x
    sta z:animStepFramePtr
    lda [animStepFramePtr]
    pha
    xba
    and #$00FF
    asl a
    sta z:animStepFramePtr
    pla
    sep #$20
    .a8
    and #$C0
    sta a:.loword(actors+Actor::frameFlip),x
    lda a:.loword(actors+Actor::frameBank),x
    sta z:animStepFramePtr+2
    sta z:spriteFramePtr+2
    rep #$20
    .a16
    lda a:.loword(actors+Actor::typeRecord+2),x
    clc
    adc z:animStepFramePtr
    sta z:animStepFramePtr
    lda [animStepFramePtr]
    stx z:spriteActor
    jsl Sprite_ParseFrameFar
    jsr Actor_DmaFrameTiles
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:spriteActor
    inc a:.loword(actors+Actor::animStep),x
    lda a:.loword(actors+Actor::frameTile),x
    clc
    adc #$28
    bit #$10
    beq @storeTileSlot
    adc #$10
@storeTileSlot:
    sta a:.loword(actors+Actor::frameTile),x
    rts

; DMAs the parsed frame's tile rows of spriteActor to VRAM $6000 + (frameTile & $1FF) * 16 and the next
; row $100 words on (Dma_TileRowsTo8Channels twice; Y = frameStreamPtr row list, +4 the second time), all 8
; channels set to bank tileBank, DMAP $1801. DB = $00 inside. Tail-jumps to Actor_CopyFramePieces.
Actor_DmaFrameTiles:
    rep #$30
    .a16
    .i16
    ldx z:spriteActor
    ldy a:.loword(actors+Actor::frameStreamPtr),x
    lda a:.loword(actors+Actor::frameTile),x
    and #$01FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    sta z:frameTileVramAddr
    lda a:.loword(actors+Actor::tileBank),x
    sep #$20
    .a8
    xba
    lda #$00
    phb
    pha
    plb
    xba
    sta a:A1B0
    sta a:A1B1
    sta a:A1B2
    sta a:A1B3
    sta a:A1B4
    sta a:A1B5
    sta a:A1B6
    sta a:A1B7
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    rep #$20
    .a16
    lda #DMAP_2REGS | (<VMDATAL << 8)
    sta a:DMAP0
    sta a:DMAP1
    sta a:DMAP2
    sta a:DMAP3
    sta a:DMAP4
    sta a:DMAP5
    sta a:DMAP6
    sta a:DMAP7
    jsr Dma_TileRowsTo8Channels
    inc z:frameTileVramAddr+1
    iny
    iny
    iny
    iny
    jsr Dma_TileRowsTo8Channels
    plb
    jmp Actor_CopyFramePieces

; DMAs 8 tile rows of 32 bytes at once (channels 0-7, one each) to VRAM frameTileVramAddr onward: the
; source offsets are the words at Y+0, +2, +8, +$0A, +$10, +$12, +$18, +$1A (read with DB = $00). Channel
; banks and DMAP are set by the caller. In: Y = row list. Returns with 8-bit A. RTS.
Dma_TileRowsTo8Channels:
    rep #$30
    .a16
    .i16
    lda z:frameTileVramAddr
    sta a:VMADDL
    lda a:$0000,y
    sta a:A1TL0
    lda a:$0002,y
    sta a:A1TL1
    lda a:$0008,y
    sta a:A1TL2
    lda a:$000A,y
    sta a:A1TL3
    lda a:$0010,y
    sta a:A1TL4
    lda a:$0012,y
    sta a:A1TL5
    lda a:$0018,y
    sta a:A1TL6
    lda a:$001A,y
    sta a:A1TL7
    lda #$0020
    sta a:DASL0
    sta a:DASL1
    sta a:DASL2
    sta a:DASL3
    sta a:DASL4
    sta a:DASL5
    sta a:DASL6
    sta a:DASL7
    sep #$20
    .a8
    lda #$FF
    sta a:MDMAEN
    rts

; Copies the 8 framePieces words of actor X (4 pieces) to worldPartyFramePieces + framePieceOffset,
; after padding the pieces beyond framePieceCount (0/1-3) in the actor with $7F7F, and adds $10 to
; framePieceOffset. In: X = actor. X and Y come back + $10. RTS.
Actor_CopyFramePieces:
    rep #$20
    .a16
    lda #$0008
    sta z:framePiecesLeft
    ldy z:framePieceOffset
    lda a:.loword(actors+Actor::framePieceCount),x
    and #$000F
    cmp #$0004
    bcs @copyLoop
    cmp #$0003
    beq @threePieces
    cmp #$0002
    beq @twoPieces
    lda #$7F7F
    sta a:.loword(actors+Actor::framePieces+4),x
    sta a:.loword(actors+Actor::framePieces+8),x
    sta a:.loword(actors+Actor::framePieces+12),x
    bra @copyLoop
@twoPieces:
    lda #$7F7F
    sta a:.loword(actors+Actor::framePieces+8),x
    sta a:.loword(actors+Actor::framePieces+12),x
    bra @copyLoop
@threePieces:
    lda #$7F7F
    sta a:.loword(actors+Actor::framePieces+12),x
@copyLoop:
    lda a:.loword(actors+Actor::framePieces),x
    sta a:.loword(worldPartyFramePieces),y
    inx
    inx
    iny
    iny
    dec z:framePiecesLeft
    bne @copyLoop
    lda z:framePieceOffset
    clc
    adc #$0010
    sta z:framePieceOffset
    rts
