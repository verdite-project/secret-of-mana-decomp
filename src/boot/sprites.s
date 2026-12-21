; boot/sprites.s
; 7E:B42B-7E:B949
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Spr_Init, Spr_Alloc, Spr_Free, Spr_Update, Spr_QueueOamUpload

; Sets up the sprite system: sprKeepHighTable = A bit 1, sprSingleObjects = A bit 0; zeroed
; pools of 128 objects (sprObjects, 16 bytes each, hidden at y $FFF0, OAM slot = index, kind =
; A high >> 2, each written to OAM), the OAM buffer (sprOamBuffer, $220) and 32 groups of four
; consecutive objects (sprGroups; order i*4, index i*8, kind = A high). In: A (16-bit).
Spr_Init:
@groupsLeft = $01
@objectsLeft = $01                      ; 128 - objectsLeft = OAM slot
@enteredA = $03                         ; stack: A at entry, the copy the prologue pushed
@kindByte = $03                         ; A high at entry: group kind; objects get it >> 2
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
    lda @enteredA,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    pha
    and #$02
    sta a:.loword(sprKeepHighTable)
    pla
    and #$01
    sta a:.loword(sprSingleObjects)
    xba
    sta z:@kindByte
    stz a:.loword(sprOrderDirty)
    lda #$00
    ldx #$0800
    jsr Mem_AllocFilled
    stx a:.loword(sprObjects)
    ldx #$0220
    lda #$00
    jsr Mem_AllocFilled
    stx a:.loword(sprOamBuffer)
    lda #$00
    ldx #$0200
    jsr Mem_AllocFilled
    stx a:.loword(sprGroups)
    ldx a:.loword(sprObjects)
    lda #$80
    sta z:@objectsLeft
@objectLoop:
    phx
    rep #$20
    .a16
    lda #$FFF0
    sta a:SprObject::yPos,x
    stz a:SprObject::xPos,x
    sep #$20
    .a8
    lda #$80
    sec
    sbc z:@objectsLeft
    sta a:SprObject::oamSlot,x
    lda z:@kindByte
    lsr a
    lsr a
    sta a:SprObject::kind,x
    stz a:SprObject::inUse,x
    jsr Spr_WriteOam
    plx
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:@objectsLeft
    bne @objectLoop
    ldx a:.loword(sprGroups)
    ldy a:.loword(sprObjects)
    rep #$20
    .a16
    lda #$0020
    sta z:@groupsLeft
@groupLoop:
    tya
    sta a:SprGroup::objects,x
    tay
    txa
    sta a:SprObject::group,y
    clc
    tya
    adc #$0010
    tay
    sta a:SprGroup::objects+2,x
    txa
    sta a:SprObject::group,y
    clc
    tya
    adc #$0010
    tay
    sta a:SprGroup::objects+4,x
    txa
    sta a:SprObject::group,y
    clc
    tya
    adc #$0010
    tay
    sta a:SprGroup::objects+6,x
    txa
    sta a:SprObject::group,y
    clc
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    lda #$20
    sec
    sbc z:@groupsLeft
    asl a
    asl a
    sta a:SprGroup::order,x
    asl a
    sta a:SprGroup::index,x
    lda z:@kindByte
    sta a:SprGroup::kind,x
    rep #$20
    .a16
    clc
    txa
    adc #$0010
    tax
    dec z:@groupsLeft
    bne @groupLoop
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

; Frees the three sprite pools (objects, groups, OAM buffer). Unreferenced.
Spr_Shutdown:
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
    ldx a:.loword(sprObjects)
    jsr Mem_Free
    ldx a:.loword(sprGroups)
    jsr Mem_Free
    ldx a:.loword(sprOamBuffer)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; In: X = sprite object. Writes it to its OAM buffer entry (SprObject::oamSlot): y, x, tile
; and attributes (flags bits 6-7 flip, palette bits 0-2, tilePage bit 0, kind bits 0-1
; priority); hidden (y $F0) if not in use or off screen. Unless sprKeepHighTable is set, also
; updates the entry's two bits in the high table (flags bit 1 size, x bit 8).
Spr_WriteOam:
@attrBits = $01                         ; stack: OAM attribute byte: priority, palette, tile page bit, then the flip bits
@highBits = $01                         ; stack: the sprite's two bits of the OAM high table: size (flags bit 1), X bit 8; shifted into place
@oamSlot = $01
@shiftsLeft = $02                       ; (oamSlot & 3) + 1
@highBitsMask = $03                     ; the entry's two high-table bits, then inverted to keep the rest
    phd
    php
    rep #$30
    .a16
    .i16
    phb
    phx
    tsc
    tcd
    sep #$20
    .a8
    txy
    lda a:SprObject::oamSlot,x
    sta z:@oamSlot
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(sprOamBuffer)
    tax
    lda a:SprObject::inUse,y
    and #$00FF
    beq @hide
    lda a:SprObject::yPos,y
    clc
    adc #$0010
    cmp #$00F0
    bcs @hide
    lda a:SprObject::xPos,y
    clc
    adc #$0010
    cmp #$0110
    bcc @visible
@hide:
    sep #$20
    .a8
    lda #$F0
    sta a:OamEntry::posY,x
    jmp @return
@visible:
    sep #$20
    lda a:SprObject::kind,y
    and #$03
    asl a
    asl a
    asl a
    pha
    lda a:SprObject::palette,y
    and #$07
    ora @attrBits,s
    asl a
    sta @attrBits,s
    lda a:SprObject::tilePage,y
    and #$01
    ora @attrBits,s
    sta @attrBits,s
    lda a:SprObject::flags,y
    and #$C0
    ora @attrBits,s
    sta a:OamEntry::attr,x
    lda a:SprObject::tile,y
    sta a:OamEntry::tile,x
    lda a:SprObject::yPos,y
    sta a:OamEntry::posY,x
    lda a:SprObject::xPos,y
    sta a:OamEntry::posX,x
    lda a:.loword(sprKeepHighTable)
    bne @dropAttr
    lda a:SprObject::flags,y
    and #$02
    sta @highBits,s
    lda a:SprObject::xPos+1,y
    and #$01
    ora @highBits,s
    sta @highBits,s
    lda z:@oamSlot
    and #$03
    inc a
    sta z:@shiftsLeft
    lda #$03
    sta z:@highBitsMask
    pla
@shiftLoop:
    dec z:@shiftsLeft
    beq @writeHighTable
    asl a
    asl a
    asl z:@highBitsMask
    asl z:@highBitsMask
    bra @shiftLoop
@writeHighTable:
    pha
    lda z:@highBitsMask
    eor #$FF
    sta z:@highBitsMask
    lda z:@oamSlot
    lsr a
    lsr a
    rep #$20
    .a16
    and #$001F
    clc
    adc a:.loword(sprOamBuffer)
    tax
    sep #$20
    .a8
    lda a:OamBuffer::highTable,x
    and z:@highBitsMask
    ora @highBits,s
    sta a:OamBuffer::highTable,x
@dropAttr:
    pla
@return:
    pla
    pla
    pla
    plp
    pld
    rts

; In: A = type. Returns a free sprite object, preferring one last used with that type;
; X = 0 if none of the 128 is free.
Spr_FindFreeObject:
@kind = $01                             ; A low at entry (the type)
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    sep #$20
    .a8
    ldx a:.loword(sprObjects)
    beq @return
    sta z:@kind
    clc
    rep #$20
    .a16
    txa
    adc #$0800
    tax
    sep #$20
    .a8
    ldy #$0080
@sameKindLoop:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:SprObject::inUse,x
    bne @nextSameKind
    lda a:SprObject::kind,x
    cmp z:@kind
    beq @return
@nextSameKind:
    dey
    bne @sameKindLoop
    clc
    rep #$20
    .a16
    txa
    adc #$0800
    tax
    sep #$20
    .a8
    ldy #$0080
@anyFreeLoop:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:SprObject::inUse,x
    beq @return
    dey
    bne @anyFreeLoop
    ldx #$0000
@return:
    pla
    plp
    pld
    rts

; As Spr_FindFreeObject for the 32 groups of four objects.
Spr_FindFreeGroup:
@kind = $01                             ; A low at entry (the type)
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    sep #$20
    .a8
    ldx a:.loword(sprGroups)
    beq @return
    sta z:@kind
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    ldy #$0020
@sameKindLoop:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:SprGroup::inUse,x
    bne @nextSameKind
    lda a:SprGroup::kind,x
    cmp z:@kind
    beq @return
@nextSameKind:
    dey
    bne @sameKindLoop
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    ldy #$0020
@anyFreeLoop:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:SprGroup::inUse,x
    beq @return
    dey
    bne @anyFreeLoop
    ldx #$0000
@return:
    pla
    plp
    pld
    rts

; In: A low = type. Allocates a sprite object (when sprSingleObjects) or a group of four
; objects and marks it (and its objects) in use with that type. Out: X = object or group, 0 if none.
; The group path ends with an unpaired plx (B72A): X gets the saved DB byte and the spent
; counter, and the exit pulls 2 bytes too many, so it would crash; both Spr_Init callers
; select single objects (A bit 0 set), so only the object path runs.
Spr_Alloc:
@objectsLeft = $01                      ; of the group's 4
@kind = $02                             ; A low at entry (the type)
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    sta z:@kind
    lda a:.loword(sprSingleObjects)
    beq @allocGroup
    lda z:@kind
    jsr Spr_FindFreeObject
    cpx #$0000
    beq @return
    lda #$01
    sta a:SprObject::inUse,x
    lda z:@kind
    sta a:SprObject::kind,x
    bra @return
@allocGroup:
    lda z:@kind
    jsr Spr_FindFreeGroup
    cpx #$0000
    beq @return
    lda #$01
    sta a:SprGroup::inUse,x
    lda z:@kind
    sta a:SprGroup::kind,x
    lda #$04
    sta z:@objectsLeft
@objectLoop:
    ldy a:SprGroup::objects,x
    lda #$01
    sta a:SprObject::inUse,y
    lda z:@kind
    sta a:SprObject::kind,y
    inx
    inx
    dec z:@objectsLeft
    bne @objectLoop
    plx
@return:
    plb
    pla
    pla
    plp
    pld
    rts

; Hides a sprite object (y -16, x 0, OAM y $F0) without freeing it. Unreferenced.
Spr_Hide:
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
    rep #$20
    .a16
    lda #$FFF0
    sta a:SprObject::yPos,x
    stz a:SprObject::xPos,x
    lda a:SprObject::oamSlot,x
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(sprOamBuffer)
    tax
    sep #$20
    .a8
    lda #$F0
    sta a:OamEntry::posY,x
    plb
    plp
    pld
    rts

; Hides a sprite object (y $FFF0, x 0, OAM y $F0) and marks it free; the 16-bit store to
; inUse also clears SprObject::order.
Spr_ReleaseObject:
    phd
    php
    rep #$30
    .a16
    .i16
    lda #$FFF0
    sta a:SprObject::yPos,x
    stz a:SprObject::xPos,x
    stz a:SprObject::inUse,x
    lda a:SprObject::oamSlot,x
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(sprOamBuffer)
    tax
    sep #$20
    .a8
    lda #$F0
    sta a:OamEntry::posY,x
    plp
    pld
    rts

; Frees a sprite object or, in group mode, a group and its four objects.
Spr_Free:
@objectsLeft = $01                      ; of the group's 4
    phd
    php
    rep #$30
    .a16
    .i16
    phb
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    lda a:.loword(sprSingleObjects)
    beq @freeGroup
    jsr Spr_ReleaseObject
    bra @return
@freeGroup:
    stz a:SprGroup::inUse,x
    txy
    lda #$04
    sta z:@objectsLeft
@objectLoop:
    phy
    ldx a:SprGroup::objects,y
    jsr Spr_ReleaseObject
    ply
    iny
    iny
    dec z:@objectsLeft
    bne @objectLoop
@return:
    plb
    pla
    plp
    pld
    rts

; In: X = sprite object. Writes it to the OAM buffer (Spr_WriteOam) with DB = $7F.
Spr_Update:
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
    jsr Spr_WriteOam
    plb
    plp
    pld
    rts

; In: A = value, X = group. When A differs from SprGroup::kind: stores A there, A / 4 in
; SprObject::kind (bits 0-1 = OAM priority) of the group's four objects, and sets
; sprOrderDirty. The order fields are not written here. Unreferenced.
Spr_SetGroupKind:
@objectsLeft = $01                      ; of the group's 4
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    cmp a:SprGroup::kind,x
    beq @return
    sta a:SprGroup::kind,x
    xba
    lda #$04
    sta z:@objectsLeft
    xba
    lsr a
    lsr a
@objectLoop:
    ldy a:SprGroup::objects,x
    sta a:SprObject::kind,y
    inx
    inx
    dec z:@objectsLeft
    bne @objectLoop
    lda #$01
    sta a:.loword(sprOrderDirty)
@return:
    plb
    pla
    plp
    pld
    rts

; Queues the OAM upload: a type-4 request (group $FF: no waiting) of the $220-byte
; sprOamBuffer to OAM address 0. Nothing when the buffer or a request is missing.
Spr_QueueOamUpload:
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
    ldx a:.loword(sprOamBuffer)
    beq @return
    lda #$FF
    xba
    lda #$04
    jsr Dma_AllocRequest
    cpx #$0000
    beq @return
    lda #$7F
    sta a:DmaRequest::source+2,x
    rep #$20
    .a16
    lda a:.loword(sprOamBuffer)
    sta a:DmaRequest::source,x
    lda #$0220
    sta a:DmaRequest::byteCount,x
    stz a:DmaRequest::dest,x
    sep #$20
    .a8
    jsr Dma_Submit
@return:
    plb
    plp
    pld
    rts

; Meant to rewrite the OAM buffer in group order (a copy, then each group's four entries
; and high-table byte moved to SprGroup::order), but the copy loop counts down the group
; counter z:$01 instead of z:$03, so it does not work as written. Reached only from the
; unreferenced Spr_ApplyOrder.
Spr_RebuildOam:
@groupsLeft = $01                       ; also counted down by the copy loop (the bug)
@wordsLeft = $03                        ; the copy loop's intended counter: set to 8, never counted
@oamCopy = $05                          ; Mem_Alloc copy of the OAM buffer
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    sep #$20
    .a8
    ldx #$0220
    jsr Mem_Alloc
    cpx #$0000
    beq @return
    stx z:@oamCopy
    txy
    ldx a:.loword(sprOamBuffer)
    rep #$20
    .a16
    lda #$0220
    jsr Util_Copy
    ldx a:.loword(sprGroups)
    lda #$0020
    sta z:@groupsLeft
@groupLoop:
    phx
    ldy a:SprGroup::objects,x
    lda a:SprObject::oamSlot,y
    and #$007F
    pha
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:@oamCopy
    tay
    lda a:SprGroup::order,x
    pha
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:.loword(sprOamBuffer)
    tax
    lda #$0008
    sta z:@wordsLeft
@copyLoop:
    lda a:$0000,y
    sta a:$0000,x
    inx
    inx
    iny
    iny
    dec z:@groupsLeft
    bne @copyLoop
    pla
    clc
    adc a:.loword(sprOamBuffer)
    tay
    pla
    clc
    adc z:@oamCopy
    tax
    sep #$20
    .a8
    lda a:OamBuffer::highTable,y
    sta a:OamBuffer::highTable,x
    rep #$20
    .a16
    plx
    clc
    txa
    adc #$0010
    tax
    dec z:@groupsLeft
    bne @groupLoop
    ldx z:@oamCopy
    jsr Mem_Free
@return:
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

; When sprOrderDirty: indexes a temporary table by (16-bit oamSlot) / 4 of the first 32
; objects, hands out SprObject::order values $7C, $78 ... 0 in table order, then calls
; Spr_RebuildOam. Unreferenced; the indexing looks unfinished.
Spr_ApplyOrder:
@nextOrder = $01                        ; $80, then $7C, $78 ... 0
@objectsLeft = $01                      ; of the first 32
@slotTable = $03                        ; Mem_AllocFilled table indexed by oamSlot / 4
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    lda a:.loword(sprOrderDirty)
    beq @return
    stz a:.loword(sprOrderDirty)
    ldx #$0100
    lda #$00
    jsr Mem_AllocFilled
    cpx #$0000
    beq @return
    stx z:@slotTable
    rep #$20
    .a16
    lda #$0020
    sta z:@objectsLeft
    ldx a:.loword(sprObjects)
@slotLoop:
    lda a:SprObject::oamSlot,x
    lsr a
    lsr a
    clc
    adc z:@slotTable
    tay
    txa
    sta a:$0000,y
    clc
    adc #$0010
    tax
    dec z:@objectsLeft
    bne @slotLoop
    sep #$20
    .a8
    ldx z:@slotTable
    dex
    dex
    lda #$80
    sta z:@nextOrder
@orderLoop:
    inx
    inx
    ldy a:$0000,x
    beq @orderLoop
    lda z:@nextOrder
    sec
    sbc #$04
    sta a:SprObject::order,y
    sta z:@nextOrder
    bne @orderLoop
    ldx z:@slotTable
    jsr Mem_Free
    jsr Spr_RebuildOam
@return:
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts
