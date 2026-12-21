; boot/huffman.s
; 7E:A061-7E:A1E2
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Huff_AllocTree, Huff_FreeTree, Huff_BuildTree, Huff_InitStream, Huff_ReadValue

; Allocates $600 zeroed bytes for the Huffman tree (huffTree).
Huff_AllocTree:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    lda #$00
    ldx #$0600
    jsr Mem_AllocFilled
    stx a:.loword(huffTree)
    plb
    plp
    pld
    rts

; Frees the Huffman tree.
Huff_FreeTree:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    ldx a:.loword(huffTree)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; Builds the Huffman tree in huffTree from a description. In: A = bank, X = address. The
; first word's high byte n is the node count; then n pairs of child bytes, each c pointing
; c + 1 nodes past the current one (4 bytes per node) or, past the node area, to a leaf slot
; at huffTree + $3FC; then n + 1 leaf values (stored as words). Out: A = the first word.
Huff_BuildTree:
@description = $01                      ; X, A low at entry
@leavesLeft = $04
@nodesLeft = $04
@leafCount = $06                        ; node count + 1
@node = $08                             ; huffTree node being filled
@leafArea = $0A                         ; huffTree + $3FC
@childPair = $0C                        ; the node's two child bytes: zero child, one child
@enteredA = $0C                         ; stack: A at entry, the copy the prologue pushed
@returnA = $0C                          ; stack: the epilogue's PLA pulls it into A
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:@description+2
    stx z:@description
    ldy #$0000
    lda [@description],y
    xba
    and #$00FF
    inc a
    sta z:@leafCount
    dec a
    sta z:@nodesLeft
    iny
    iny
    ldx a:.loword(huffTree)
    txa
    clc
    adc #$03FC
    sta z:@leafArea
@nodeLoop:
    stx z:@node
    lda [@description],y
    iny
    iny
    sta z:@childPair
    and #$00FF
    inc a
    asl a
    asl a
    clc
    adc z:@node
    cmp z:@leafArea
    bcc @storeZeroChild
    sec
    sbc z:@leafArea
    lsr a
    clc
    adc z:@leafArea
@storeZeroChild:
    sta a:HuffNode::zeroChild,x
    lda z:@childPair+1
    and #$00FF
    inc a
    asl a
    asl a
    clc
    adc z:@node
    cmp z:@leafArea
    bcc @storeOneChild
    sec
    sbc z:@leafArea
    lsr a
    clc
    adc z:@leafArea
@storeOneChild:
    sta a:HuffNode::oneChild,x
    clc
    txa
    adc #$0004
    tax
    dec z:@nodesLeft
    bne @nodeLoop
    lda z:@leafCount
    sta z:@leavesLeft
    ldx z:@leafArea
@leafLoop:
    lda [@description],y
    iny
    and #$00FF
    sta a:$0000,x
    inx
    inx
    dec z:@leavesLeft
    bne @leafLoop
    lda [@description]
    plb
    sta @returnA,s
    tsc
    clc
    adc #$000B
    tcs
    pla
    plp
    pld
    rts

; In: A = bank, Y = address, X = 8-byte reader. Opens a bit stream: +0 address, +2 bank,
; +4 bit buffer, +6 bits left.
Huff_InitStream:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    sta a:HuffReader::pointer+2,x
    rep #$20
    .a16
    tya
    sta a:HuffReader::pointer,x
    stz a:HuffReader::bitBuffer,x
    stz a:HuffReader::bitsLeft,x
    plb
    plp
    pld
    rts

; In: X = bit reader. Walks the Huffman tree from the root one bit at a time (refilling
; 16 bits at a time) until a leaf. Out: A = leaf value.
Huff_DecodeSymbol:
@streamPointer = $01                    ; HuffReader::pointer
@returnA = $04                          ; stack: the epilogue's PLA pulls it into A
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda a:HuffReader::pointer,x
    sta z:@streamPointer
    lda a:HuffReader::pointer+2,x
    sta z:@streamPointer+2
    ldy a:.loword(huffTree)
@bitLoop:
    lda a:HuffReader::bitsLeft,x
    bit #$00FF
    bne @takeBit
    clc
    adc #$0010
    sta a:HuffReader::bitsLeft,x
    lda [@streamPointer]
    xba
    sta a:HuffReader::bitBuffer,x
    inc z:@streamPointer
    inc z:@streamPointer
@takeBit:
    dec a:HuffReader::bitsLeft,x
    asl a:HuffReader::bitBuffer,x
    bcc @followChild
    iny
    iny
@followChild:
    lda a:$0000,y
    tay
    lda a:$0000,y
    bit #$FF00
    bne @bitLoop
    tay
    lda z:@streamPointer
    sta a:HuffReader::pointer,x
    tya
    sep #$20
    .a8
    sta @returnA,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; In: X = bit reader. Returns the next coefficient: a pending zero run (+7 of the reader,
; bit 7 set) gives 0; otherwise decodes a symbol: bit 7 set = run of (n & $7F) + 1 zeros,
; else a 7-bit signed value (sign in bit 6), sign-extended to 16 bits in A. X is kept, Y is not.
Huff_ReadValue:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    lda a:HuffReader::pendingRun,x
    bit #$80
    bne @checkRun
    jsr Huff_DecodeSymbol
    sta a:HuffReader::pendingRun,x
@checkRun:
    bit #$80
    beq @literal
    dec a
    sta a:HuffReader::pendingRun,x
    lda #$00
    xba
    lda #$00
    bra @return
@literal:
    bit #$40
    beq @positive
    ora #$80
    xba
    lda #$FF
    xba
    bra @return
@positive:
    xba
    lda #$00
    xba
@return:
    plb
    plp
    pld
    rts
