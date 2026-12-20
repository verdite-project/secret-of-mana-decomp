; boot/util.s
; 7E:C34D-7E:C6B1
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Util_BitMask, Util_HighestBit, Util_Fill, Util_Copy, Util_CopyFar

; In: A = n (low nibble). Out: A = X = 1 << n.
Util_BitMask:
    phd
    php
    rep #$30
    .a16
    .i16
    and #$000F
    tax
    lda #$0001
    cpx #$0000
    beq @return
@shiftLoop:
    asl a
    dex
    bne @shiftLoop
@return:
    tax
    plp
    pld
    rts

; In: X = value. Out: A = number of its highest set bit (0-15), $FF if X = 0. X clobbered.
Util_HighestBit:
    phd
    php
    rep #$30
    .a16
    .i16
    txa
    ldx #$0010
@scanLoop:
    asl a
    bcs @found
    dex
    bne @scanLoop
    lda #$00FF
    bra @return
@found:
    txa
    dec a
@return:
    plp
    pld
    rts

; Fills memory in bank DB. In: A low = byte, X = address, Y = count (0 does nothing).
; Over $80 bytes it stores the first byte and lets Util_Copy smear it forward one byte at
; a time (relies on its forward MVN); shorter fills store words.
Util_Fill:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    cpy #$0000
    beq @return
    sta a:$0000,x
    cpy #$0081
    bcc @wordFill
    rep #$20
    .a16
    tya
    txy
    iny
    dec a
    sep #$20
    .a8
    beq @return
    jsr Util_Copy
    bra @return
@wordFill:
    pha
    tya
    and #$01
    beq @fillWords
    pla
    inx
    dey
    beq @return
    pha
@fillWords:
    lda $01,s
    xba
    pla
    rep #$20
    .a16
@wordLoop:
    sta a:$0000,x
    inx
    inx
    dey
    dey
    bne @wordLoop
    sep #$20
    .a8
@return:
    plp
    pld
    rts

; Copies A bytes from X to Y within bank DB, forward (lowest address first). 21 bytes or
; more go through an MVN DB,DB + RTL built in the stack frame, at most 256 bytes per run
; with interrupts off during each run; Util_CopyResume is where it returns. Out: X, Y
; past the end; A clobbered.
Util_Copy:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda $05,s
    cmp #$0000
    bne @checkSize
    jmp Util_CopyDone
@checkSize:
    cmp #$0015
    bcc Util_CopySmall
    phb
    dec a
    sta z:$05
    sep #$20
    .a8
    lda #$54
    sta z:$01
    lda $01,s
    sta z:$02
    lda $01,s
    sta z:$03
    lda #$6B
    sta z:$04
    inc z:$06

Util_CopyMoveChunk:
    php
    .a8
    lda #$7E
    pha
    rep #$20
    .a16
    lda #.loword(Util_CopyResume-1)
    pha
    sep #$20
    .a8
    lda #$00
    pha
    rep #$20
    .a16
    tdc
    clc
    adc #$0000
    pha
    sep #$20
    .a8
    lda #$00
    xba
    lda z:$05
    sei
    rtl

; Resumes Util_Copy after the MVN it built in its stack frame: that code ends with RTL to this
; address (pushed as Util_CopyResume-1), so no instruction branches here.
Util_CopyResume:
    plp
    sta z:$05
    dec z:$06
    bne Util_CopyMoveChunk
    plb
    rep #$20
    .a16
    bra Util_CopyDone

Util_CopySmall:
    .a16
    bit #$0001
    beq @wordCopy
    pha
    sep #$20
    .a8
    lda a:$0000,x
    sta a:$0000,y
    rep #$20
    .a16
    inx
    iny
    pla
    dec a
    beq Util_CopyDone
@wordCopy:
    lsr a
    sta z:$05
@wordLoop:
    lda a:$0000,x
    sta a:$0000,y
    inx
    inx
    iny
    iny
    dec z:$05
    bne @wordLoop

Util_CopyDone:
    tsc
    clc
    .a16
    adc #$0006
    tcs
    plp
    pld
    rts

; Copies between any banks. Stack arguments (the caller pushes, then drops 8 bytes):
; count word, source bank, source address, destination bank, destination address
; (pushed in that order). Over 16 bytes it runs an MVN built in the stack frame in runs of
; at most 256 bytes with interrupts off (returns at Util_CopyFarResume). A, X, Y clobbered.
Util_CopyFar:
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
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    rep #$20
    .a16
    lda z:$10
    beq Util_CopyFarDone
    cmp #$0011
    bcc Util_CopyFarSmall
    dec a
    sta z:$10
    sep #$20
    .a8
    lda #$54
    sta z:$01
    lda z:$0C
    sta z:$02
    lda z:$0F
    sta z:$03
    lda #$6B
    sta z:$04
    ldy z:$0A
    ldx z:$0D
    inc z:$11

Util_CopyFarMoveChunk:
    php
    .a8
    lda #$7E
    pha
    rep #$20
    .a16
    lda #.loword(Util_CopyFarResume-1)
    pha
    sep #$20
    .a8
    lda #$00
    pha
    rep #$20
    .a16
    tdc
    clc
    adc #$0000
    pha
    sep #$20
    .a8
    lda #$00
    xba
    lda z:$10
    sei
    rtl

; Resumes Util_CopyFar after the MVN built in its stack frame (return address pushed at 7E:C48C).
Util_CopyFarResume:
    xba
    plp
    xba
    sta z:$10
    dec z:$11
    bne Util_CopyFarMoveChunk
    rep #$20
    .a16
    bra Util_CopyFarDone

Util_CopyFarSmall:
    .i16
    ldy #$0000
    .a16
    bit #$0001
    beq @wordCopy
    sep #$20
    .a8
    lda [$0D],y
    sta [$0A],y
    rep #$20
    .a16
    iny
    dec a
    beq Util_CopyFarDone
@wordCopy:
    lsr a
    tax
@wordLoop:
    lda [$0D],y
    sta [$0A],y
    iny
    iny
    dex
    bne @wordLoop

Util_CopyFarDone:
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; In: X = source, Y = destination, A = bytes, bank DB. Copies from the end backwards
; (safe for overlapping blocks with the destination higher); 21 bytes or more through an
; MVP built in the stack frame, entered and left with RTS (returns at
; Util_CopyBackwardResume). Out: X, Y at the block starts.
Util_CopyBackward:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda $05,s
    cmp #$0000
    bne @checkSize
    jmp Util_CopyBackwardDone
@checkSize:
    cmp #$0015
    bcc Util_CopyBackwardSmall
    phb
    dec a
    sta z:$05
    sep #$20
    .a8
    lda #$44
    sta z:$01
    lda $01,s
    sta z:$02
    lda $01,s
    sta z:$03
    lda #$60
    sta z:$04
    clc
    rep #$20
    .a16
    txa
    adc z:$05
    tax
    sep #$20
    .a8
    clc
    rep #$20
    .a16
    tya
    adc z:$05
    tay
    sep #$20
    .a8
    inc z:$06

Util_CopyBackwardMoveChunk:
    php
    rep #$20
    .a16
    lda #.loword(Util_CopyBackwardResume-1)
    pha
    tdc
    clc
    adc #$0000
    pha
    sep #$20
    .a8
    lda #$00
    xba
    lda z:$05
    sei
    rts

; Resumes Util_CopyBackward after the MVP built in its stack frame (return address pushed at 7E:C524).
Util_CopyBackwardResume:
    xba
    plp
    xba
    sta z:$05
    dec z:$06
    bne Util_CopyBackwardMoveChunk
    plb
    rep #$20
    .a16
    bra Util_CopyBackwardDone

Util_CopyBackwardSmall:
    sta z:$05
    clc
    txa
    adc z:$05
    tax
    clc
    tya
    adc z:$05
    tay
    lda z:$05
    .a16
    bit #$0001
    beq @wordCopy
    dex
    dey
    sep #$20
    .a8
    lda a:$0000,x
    sta a:$0000,y
    rep #$20
    .a16
    lda z:$05
    dec a
    beq Util_CopyBackwardDone
@wordCopy:
    lsr a
    sta z:$05
@wordLoop:
    dex
    dex
    dey
    dey
    lda a:$0000,x
    sta a:$0000,y
    dec z:$05
    bne @wordLoop

Util_CopyBackwardDone:
    tsc
    clc
    .a16
    adc #$0006
    tcs
    plp
    pld
    rts

; In: X = sorted word array, A = count, Y = value. Binary search (unsigned). Out: X =
; position of the value or where it would be inserted, Y = the value if found, else 0.
Util_SearchSorted:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0002
    tcd
    tcs
    lda $03,s
    stx z:$01
    asl a
    beq @notFound
    clc
    adc z:$01
    sta z:$03
    clc
    adc z:$01
@searchLoop:
    ror a
    and #$FFFE
    tax
    tya
    cmp a:$0000,x
    beq @return
    bcc @lowerHalf
    inx
    inx
    stx z:$01
    txa
    cmp z:$03
    beq @notFound
    clc
    adc z:$03
    bra @searchLoop
@lowerHalf:
    stx z:$03
    txa
    cmp z:$01
    beq @notFound
    clc
    adc z:$01
    bra @searchLoop
@notFound:
    ldy #$0000
@return:
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; In: X = sorted word array, A = count, Y = value. Inserts the value in order, moving
; the tail up one word (Util_CopyBackward). Out: A = value, X = its position.
; Unreferenced.
Util_InsertSorted:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda $05,s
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
    stx z:$01
    sty z:$03
    sta z:$05
    cmp #$0000
    beq @store
    jsr Util_SearchSorted
    txa
    sec
    sbc z:$01
    lsr a
    sec
    sbc z:$05
    beq @store
    eor #$FFFF
    inc a
    asl a
    txy
    iny
    iny
    phx
    jsr Util_CopyBackward
    plx
@store:
    lda z:$03
    sta a:$0000,x
    plb
    sta $05,s
    tsc
    clc
    adc #$0004
    tcs
    pla
    plp
    pld
    rts

; In: X, Y = rectangles (+0 left, +2 top, +4 right, +6 bottom), A = result. Writes
; their intersection and returns 1, or zeroes and 0 when they do not overlap. Unreferenced.
Util_IntersectRects:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    lda $09,s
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
    sta z:$01
    lda a:Rect::right,x
    cmp a:Rect::right,y
    bcc @storeRight
    lda a:Rect::right,y
@storeRight:
    sta z:$07
    lda a:Rect::bottom,x
    cmp a:Rect::bottom,y
    bcc @storeBottom
    lda a:Rect::bottom,y
@storeBottom:
    sta z:$09
    lda a:Rect::left,x
    cmp a:Rect::left,y
    bcs @checkWidth
    lda a:Rect::left,y
@checkWidth:
    cmp z:$07
    bcs @noOverlap
    sta z:$03
    lda a:Rect::top,x
    cmp a:Rect::top,y
    bcs @checkHeight
    lda a:Rect::top,y
@checkHeight:
    cmp z:$09
    bcs @noOverlap
    sta z:$05
    ldx z:$01
    lda z:$03
    sta a:Rect::left,x
    lda z:$05
    sta a:Rect::top,x
    lda z:$07
    sta a:Rect::right,x
    lda z:$09
    sta a:Rect::bottom,x
    lda #$0001
    bra @return
@noOverlap:
    ldx z:$01
    stz a:Rect::left,x
    stz a:Rect::top,x
    stz a:Rect::right,x
    stz a:Rect::bottom,x
    lda #$0000
@return:
    plb
    sta $09,s
    tsc
    clc
    adc #$0008
    tcs
    pla
    plp
    pld
    rts
