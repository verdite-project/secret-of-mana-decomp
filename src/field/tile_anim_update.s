; field/tile_anim_update.s
; C1:BFE0-C1:C583  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export TileAnim2_Update, TileAnim2_BuildWideFrames

; Per-frame update of the generated tile animations (nothing while tileAnim2Count is 0): with DB =
; $7F, for each of the first (tileAnim2Count & $0F) tileAnim2Records: uploadPending = 0, delayCounter
; counts down; when it passes 0 it is reloaded from delay, uploadPending = 1 and
; TileAnim2_StepRecord runs (Y = mode). Then tileAnim2Count bit 7 is set. Entered with jsl
; (Field_RunFrame); RTL.
TileAnim2_Update:
    sep #$30
    .a8
    .i8
    lda z:tileAnim2Count
    bne @active
    rtl
@active:
    and #$0F
    sta z:tileAnimUpdateLeft
    phb
    lda #$7F
    sta z:tileAnimBankUnread
    pha
    plb
    stz z:tileAnimUpdateRecord
@nextRecord:
    sep #$30
    ldx z:tileAnimUpdateRecord
    lda #$00
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadPending),x
    dec a:.loword(tileAnim2Records+TileAnim2Record::delayCounter),x
    bpl @advanceRecord
    lda a:.loword(tileAnim2Records+TileAnim2Record::delay),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::delayCounter),x
    inc a:.loword(tileAnim2Records+TileAnim2Record::uploadPending),x
    ldy a:.loword(tileAnim2Records+TileAnim2Record::mode),x
    jsr TileAnim2_StepRecord
    sep #$30
@advanceRecord:
    lda z:tileAnimUpdateRecord
    clc
    adc #$10
    sta z:tileAnimUpdateRecord
    dec z:tileAnimUpdateLeft
    bne @nextRecord
    plb
    lda z:tileAnim2Count
    ora #$80
    sta z:tileAnim2Count
    rtl

; Advances record X to its next frame and fills its upload fields, by mode Y: 0-1, 6-7 = next of 16
; one-tile frames ($20); 4-5, 14-15 = next of 16 two-tile frames ($40); 8-9 = next of 32 two-tile
; frames; 12 = next of 4 (uploadSource = framesAddr + frameOffset, uploadVram = vramAddr). Modes 2-3,
; 10-11 and 13 instead step one pixel row and put its words (planes 0-1 and 2-3, of one or two
; tiles) with their VRAM addresses into tileAnim2WordUploads. In: X = record offset, DB = $7F.
TileAnim2_StepRecord:
    rep #$20
    .a16
    .i8
    cpy #$02
    bcs @modes2And3
@advanceShiftFrame:
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0020
    and #$01E0
@storeFrameOffset:
    sta a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc a:.loword(tileAnim2Records+TileAnim2Record::framesAddr),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadSource),x
    lda a:.loword(tileAnim2Records+TileAnim2Record::vramAddr),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadVram),x
    rts
@modes2And3:
    cpy #$04
    bcs @modesFrom4
    ; Never runs (modes 2 and 3): no TileAnim2 record word (C8:0682-06BF) has mode 2 or 3; they hold modes 1, 4, 6, 7, 9 and 12 only.
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0002
    pha
    and #$0010
    sta z:tileAnimRowSkip
    pla
    adc z:tileAnimRowSkip
    and #$00FF
    sta a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    pha
    adc a:.loword(tileAnim2Records+TileAnim2Record::framesAddr),x
    sta z:tileAnimFramePtr
    ldy #$00
    lda (tileAnimFramePtr),y
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::data0),x
    ldy #$10
    lda (tileAnimFramePtr),y
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::data1),x
    pla
    and #$000F
    lsr a
    clc
    adc a:.loword(tileAnim2Records+TileAnim2Record::vramAddr),x
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::vram0),x
    ora #$0008
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::vram1),x
    rts
@modesFrom4:
    cpy #$05
    bcs @modesFrom5
@advanceWaveFrame:
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0040
    and #$03C0
    jmp @storeFrameOffset
@modesFrom5:
    cpy #$06
    bcs @modesFrom6
    ; Never runs (mode 5): no TileAnim2 record word (C8:0682-06BF) has mode 5; they hold modes 1, 4, 6, 7, 9 and 12 only.
    bra @advanceWaveFrame
@modesFrom6:
    cpy #$08
    bcs @modesFrom8
    jmp @advanceShiftFrame
@modesFrom8:
    cpy #$0A
    bcs @modesFrom10
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0040
    and #$07C0
@storeWideOffset:
    sta a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc a:.loword(tileAnim2Records+TileAnim2Record::framesAddr),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadSource),x
    lda a:.loword(tileAnim2Records+TileAnim2Record::vramAddr),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadVram),x
    rts
@modesFrom10:
    cpy #$0C
    bcs @modesFrom12
    ; Never runs (modes 10 and 11): no TileAnim2 record word (C8:0682-06BF) has mode 10 or 11; they hold modes 1, 4, 6, 7, 9 and 12 only.
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0002
    pha
    and #$0010
    beq @mode10RowSkip
    ora #$0020
@mode10RowSkip:
    sta z:tileAnimRowSkip
    pla
    adc z:tileAnimRowSkip
    and #$03FF
@uploadWideWords:
    sta a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    pha
    adc a:.loword(tileAnim2Records+TileAnim2Record::framesAddr),x
    sta z:tileAnimFramePtr
    ldy #$00
    lda (tileAnimFramePtr),y
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::data0),x
    ldy #$10
    lda (tileAnimFramePtr),y
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::data1),x
    ldy #$20
    lda (tileAnimFramePtr),y
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::data2),x
    ldy #$30
    lda (tileAnimFramePtr),y
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::data3),x
    pla
    and #$000F
    lsr a
    clc
    adc a:.loword(tileAnim2Records+TileAnim2Record::vramAddr),x
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::vram0),x
    ora #$0008
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::vram1),x
    eor #$0018
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::vram2),x
    ora #$0008
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::vram3),x
    rts
@modesFrom12:
    cpy #$0D
    bcs @modesFrom13
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0040
    and #$00FF
    jmp @storeWideOffset
@modesFrom13:
    ; Never runs (modes 13-15): no TileAnim2 record word (C8:0682-06BF) has mode 13, 14 or 15; they hold modes 1, 4, 6, 7, 9 and 12 only.
    cpy #$0E
    bcs @modesFrom14
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0002
    pha
    and #$0010
    beq @mode13RowSkip
    ora #$0020
@mode13RowSkip:
    sta z:tileAnimRowSkip
    pla
    adc z:tileAnimRowSkip
    and #$007F
    jmp @uploadWideWords
@modesFrom14:
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0040
    and #$03C0
    jmp @storeWideOffset

; Wide mode 8: builds 31 more frames (32 with the first), alternately rotating the even and the odd pixel rows of the
; 16-pixel-wide two-tile frame one pixel left, then TileAnim2_NextWideFrame.
TileAnim2_BuildWideRowsLeft:
    sep #$30
    .a8
    .i8
    ldx #$0F
@shiftLoop:
    jsr TileAnim2_WideShiftEvenRowsLeft
    jsr TileAnim2_WideShiftOddRowsLeft
    dex
    bne @shiftLoop
    jsr TileAnim2_WideShiftEvenRowsLeft
    jmp TileAnim2_NextWideFrame

; Wide mode 9: as TileAnim2_BuildWideRowsLeft, rotating right.
TileAnim2_BuildWideRowsRight:
    sep #$30
    .a8
    .i8
    ldx #$0F
@shiftLoop:
    jsr TileAnim2_WideShiftEvenRowsRight
    jsr TileAnim2_WideShiftOddRowsRight
    dex
    bne @shiftLoop
    jsr TileAnim2_WideShiftEvenRowsRight
    jmp TileAnim2_NextWideFrame

; Wide mode 10: builds 15 more frames, each rotated one more pixel left (16-pixel rows), then
; TileAnim2_NextWideFrame.
TileAnim2_BuildWideLeft:
    sep #$30
    .a8
    .i8
    ldx #$0F
@shiftLoop:
    jsr TileAnim2_WideShiftLeft
    dex
    bne @shiftLoop
    jmp TileAnim2_NextWideFrame

; Wide mode 11: meant to build frames rotated right, but the loop has no dex and tests the Z flag
; left by TileAnim2_WideShiftRight (its final lda of the new frame address), so it only ends when that
; address wraps to $0000, overwriting bank $7F up to $FFFF; then TileAnim2_NextWideFrame.
TileAnim2_BuildWideRight:
    sep #$30
    .a8
    .i8
    ldx #$0F
@shiftLoop:
    jsr TileAnim2_WideShiftRight
    bne @shiftLoop
    jmp TileAnim2_NextWideFrame

; Builds the frames of a two-tile record by mode A (8-15): 8/9 rows left/right
; (TileAnim2_BuildWideRowsLeft/Right), 10/11 rotate left/right, 12 = mirror even rows, odd rows,
; even rows (3 more frames), 13 = one mirrored frame, 14/15 = 15 more frames scrolled up/down
; (TileAnim2_WideShiftColumnsUp/Down); each ends with TileAnim2_NextWideFrame.
TileAnim2_BuildWideFrames:
    .a8
    cmp #$0C
    bcs @modesFrom12
    cmp #$08
    beq TileAnim2_BuildWideRowsLeft
    cmp #$09
    beq TileAnim2_BuildWideRowsRight
    cmp #$0A
    beq TileAnim2_BuildWideLeft
    bra TileAnim2_BuildWideRight
@modesFrom12:
    beq @mode12
    cmp #$0D
    beq @mode13
    cmp #$0E
    beq @mode14
    bra @mode15
@mode12:
    sep #$30
    .i8
    jsr TileAnim2_MirrorWideEvenRows
    jsr TileAnim2_MirrorWideOddRows
    jsr TileAnim2_MirrorWideEvenRows
    jmp TileAnim2_NextWideFrame
@mode13:
    sep #$30
    jsr TileAnim2_MirrorWide
    jmp TileAnim2_NextWideFrame
@mode14:
    sep #$30
    ldx #$0F
@shiftUpLoop:
    jsr TileAnim2_WideShiftColumnsUp
    dex
    bne @shiftUpLoop
    jmp TileAnim2_NextWideFrame
@mode15:
    sep #$30
    ldx #$0F
@shiftDownLoop:
    jsr TileAnim2_WideShiftColumnsDown
    dex
    bne @shiftDownLoop
    jmp TileAnim2_NextWideFrame

; Builds the next two-tile frame (+$40): even pixel rows of the 16-pixel row (left tile | right
; tile) rotated one pixel left, odd rows copied; then tileAnimSrcFrame = the new frame.
TileAnim2_WideShiftEvenRowsLeft:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$00
@rowPairLoop:
    lda (tileAnimSrcFrame),y
    cmp #$80
    lda (wideSrcRight),y
    rol a
    sta (wideDstRight),y
    lda (tileAnimSrcFrame),y
    rol a
    sta (tileAnimDstFrame),y
    iny
    lda (tileAnimSrcFrame),y
    cmp #$80
    lda (wideSrcRight),y
    rol a
    sta (wideDstRight),y
    lda (tileAnimSrcFrame),y
    rol a
    sta (tileAnimDstFrame),y
    iny
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    lda (wideSrcRight),y
    sta (wideDstRight),y
    sep #$20
    .a8
    iny
    iny
    cpy #$20
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next two-tile frame (+$40): even pixel rows rotated one pixel right across both tiles,
; odd rows copied; then tileAnimSrcFrame = the new frame.
TileAnim2_WideShiftEvenRowsRight:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$00
@rowPairLoop:
    lda (wideSrcRight),y
    pha
    lsr a
    lda (tileAnimSrcFrame),y
    ror a
    sta (tileAnimDstFrame),y
    pla
    ror a
    sta (wideDstRight),y
    iny
    lda (wideSrcRight),y
    pha
    lsr a
    lda (tileAnimSrcFrame),y
    ror a
    sta (tileAnimDstFrame),y
    pla
    ror a
    sta (wideDstRight),y
    iny
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    lda (wideSrcRight),y
    sta (wideDstRight),y
    sep #$20
    .a8
    iny
    iny
    cpy #$20
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next two-tile frame (+$40): odd pixel rows rotated one pixel left across both tiles,
; even rows copied; then tileAnimSrcFrame = the new frame.
TileAnim2_WideShiftOddRowsLeft:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$00
@rowPairLoop:
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    lda (wideSrcRight),y
    sta (wideDstRight),y
    sep #$20
    .a8
    iny
    iny
    lda (tileAnimSrcFrame),y
    cmp #$80
    lda (wideSrcRight),y
    rol a
    sta (wideDstRight),y
    lda (tileAnimSrcFrame),y
    rol a
    sta (tileAnimDstFrame),y
    iny
    lda (tileAnimSrcFrame),y
    cmp #$80
    lda (wideSrcRight),y
    rol a
    sta (wideDstRight),y
    lda (tileAnimSrcFrame),y
    rol a
    sta (tileAnimDstFrame),y
    iny
    cpy #$20
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next two-tile frame (+$40): odd pixel rows rotated one pixel right across both tiles,
; even rows copied; then tileAnimSrcFrame = the new frame.
TileAnim2_WideShiftOddRowsRight:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$00
@rowPairLoop:
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    lda (wideSrcRight),y
    sta (wideDstRight),y
    sep #$20
    .a8
    iny
    iny
    lda (wideSrcRight),y
    pha
    lsr a
    lda (tileAnimSrcFrame),y
    ror a
    sta (tileAnimDstFrame),y
    pla
    ror a
    sta (wideDstRight),y
    iny
    lda (wideSrcRight),y
    pha
    lsr a
    lda (tileAnimSrcFrame),y
    ror a
    sta (tileAnimDstFrame),y
    pla
    ror a
    sta (wideDstRight),y
    iny
    cpy #$20
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next two-tile frame (+$40) with every 16-pixel row rotated one pixel left; then
; tileAnimSrcFrame = the new frame.
TileAnim2_WideShiftLeft:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$1F
@byteLoop:
    lda (tileAnimSrcFrame),y
    cmp #$80
    lda (wideSrcRight),y
    rol a
    sta (wideDstRight),y
    lda (tileAnimSrcFrame),y
    rol a
    sta (tileAnimDstFrame),y
    dey
    bpl @byteLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next two-tile frame (+$40) with every 16-pixel row rotated one pixel right; then
; tileAnimSrcFrame = the new frame (A = its address, Z clear unless it wrapped to 0).
TileAnim2_WideShiftRight:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$1F
@byteLoop:
    lda (wideSrcRight),y
    pha
    lsr a
    lda (tileAnimSrcFrame),y
    ror a
    sta (tileAnimDstFrame),y
    pla
    ror a
    sta (wideDstRight),y
    dey
    bpl @byteLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next two-tile frame (+$40): even pixel rows mirrored across the 16-pixel width
; (TileAnim2_ReverseBits16), odd rows copied; then tileAnimSrcFrame = the new frame.
TileAnim2_MirrorWideEvenRows:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$00
@rowPairLoop:
    lda (tileAnimSrcFrame),y
    xba
    lda (wideSrcRight),y
    jsr TileAnim2_ReverseBits16
    sta (wideDstRight),y
    xba
    sta (tileAnimDstFrame),y
    iny
    lda (tileAnimSrcFrame),y
    xba
    lda (wideSrcRight),y
    jsr TileAnim2_ReverseBits16
    sta (wideDstRight),y
    xba
    sta (tileAnimDstFrame),y
    iny
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    lda (wideSrcRight),y
    sta (wideDstRight),y
    sep #$20
    .a8
    iny
    iny
    cpy #$20
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next two-tile frame (+$40): odd pixel rows mirrored across the 16-pixel width, even
; rows copied; then tileAnimSrcFrame = the new frame.
TileAnim2_MirrorWideOddRows:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$00
@rowPairLoop:
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    lda (wideSrcRight),y
    sta (wideDstRight),y
    sep #$20
    .a8
    iny
    iny
    lda (tileAnimSrcFrame),y
    xba
    lda (wideSrcRight),y
    jsr TileAnim2_ReverseBits16
    sta (wideDstRight),y
    xba
    sta (tileAnimDstFrame),y
    iny
    lda (tileAnimSrcFrame),y
    xba
    lda (wideSrcRight),y
    jsr TileAnim2_ReverseBits16
    sta (wideDstRight),y
    xba
    sta (tileAnimDstFrame),y
    iny
    cpy #$20
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next two-tile frame (+$40) with every row mirrored across the 16-pixel width; then
; tileAnimSrcFrame = the new frame.
TileAnim2_MirrorWide:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$1F
@byteLoop:
    lda (tileAnimSrcFrame),y
    xba
    lda (wideSrcRight),y
    jsr TileAnim2_ReverseBits16
    sta (wideDstRight),y
    xba
    sta (tileAnimDstFrame),y
    dey
    bpl @byteLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Reverses the 16 bits of A (through reversedBits). In: A = left byte (high) / right byte (low).
; Out: A low = the left byte mirrored, high = the right byte mirrored; A 8-bit on exit.
TileAnim2_ReverseBits16:
    rep #$20
    .a16
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lda z:reversedBits
    sep #$20
    .a8
    rts

; Advances tileAnimSrcFrame by one two-tile frame ($40 bytes).
TileAnim2_NextWideFrame:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0040
    sta z:tileAnimSrcFrame
    rts

; Builds the next two-tile frame (+$40) scrolled up one pixel row, the two tiles taken as one 8x16
; column (first tile on top; the top row wraps to the bottom); then tileAnimSrcFrame = the new frame.
TileAnim2_WideShiftColumnsUp:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    .i8
    ldy #$00
    lda (tileAnimSrcFrame),y
    sta z:wideWrapRow
@firstPlanes01Loop:
    iny
    iny
    lda (tileAnimSrcFrame),y
    dey
    dey
    sta (tileAnimDstFrame),y
    iny
    iny
    cpy #$0E
    bcc @firstPlanes01Loop
    ldy #$00
    lda (wideSrcRight),y
    ldy #$0E
    sta (tileAnimDstFrame),y
    ldy #$00
@secondPlanes01Loop:
    iny
    iny
    lda (wideSrcRight),y
    dey
    dey
    sta (wideDstRight),y
    iny
    iny
    cpy #$0E
    bcc @secondPlanes01Loop
    lda z:wideWrapRow
    sta (wideDstRight),y
    iny
    iny
    lda (tileAnimSrcFrame),y
    sta z:wideWrapRow
@firstPlanes23Loop:
    iny
    iny
    lda (tileAnimSrcFrame),y
    dey
    dey
    sta (tileAnimDstFrame),y
    iny
    iny
    cpy #$1E
    bcc @firstPlanes23Loop
    ldy #$10
    lda (wideSrcRight),y
    ldy #$1E
    sta (tileAnimDstFrame),y
    ldy #$10
@secondPlanes23Loop:
    iny
    iny
    lda (wideSrcRight),y
    dey
    dey
    sta (wideDstRight),y
    iny
    iny
    cpy #$1E
    bcc @secondPlanes23Loop
    lda z:wideWrapRow
    sta (wideDstRight),y
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next two-tile frame (+$40) scrolled down one pixel row (8x16 column, first tile on top,
; the bottom row wraps to the top); then tileAnimSrcFrame = the new frame.
TileAnim2_WideShiftColumnsDown:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    .i8
    ldy #$1E
    lda (wideSrcRight),y
    sta z:wideWrapRow
@secondPlanes23Loop:
    dey
    dey
    lda (wideSrcRight),y
    iny
    iny
    sta (wideDstRight),y
    dey
    dey
    cpy #$12
    bcs @secondPlanes23Loop
    ldy #$1E
    lda (tileAnimSrcFrame),y
    ldy #$10
    sta (wideDstRight),y
    ldy #$1E
@firstPlanes23Loop:
    dey
    dey
    lda (tileAnimSrcFrame),y
    iny
    iny
    sta (tileAnimDstFrame),y
    dey
    dey
    cpy #$12
    bcs @firstPlanes23Loop
    lda z:wideWrapRow
    sta (tileAnimDstFrame),y
    dey
    dey
    lda (wideSrcRight),y
    sta z:wideWrapRow
@secondPlanes01Loop:
    dey
    dey
    lda (wideSrcRight),y
    iny
    iny
    sta (wideDstRight),y
    dey
    dey
    cpy #$02
    bcs @secondPlanes01Loop
    ldy #$0E
    lda (tileAnimSrcFrame),y
    ldy #$00
    sta (wideDstRight),y
    ldy #$0E
@firstPlanes01Loop:
    dey
    dey
    lda (tileAnimSrcFrame),y
    iny
    iny
    sta (tileAnimDstFrame),y
    dey
    dey
    cpy #$02
    bcs @firstPlanes01Loop
    lda z:wideWrapRow
    sta (tileAnimDstFrame),y
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts
