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
    sta z:$03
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
    sta z:$01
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
    sbc z:$01
    sta a:SprObject::oamSlot,x
    lda z:$03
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
    dec z:$01
    bne @objectLoop
    ldx a:.loword(sprGroups)
    ldy a:.loword(sprObjects)
    rep #$20
    .a16
    lda #$0020
    sta z:$01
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
    sbc z:$01
    asl a
    asl a
    sta a:SprGroup::order,x
    asl a
    sta a:SprGroup::index,x
    lda z:$03
    sta a:SprGroup::kind,x
    rep #$20
    .a16
    clc
    txa
    adc #$0010
    tax
    dec z:$01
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
    sta z:$01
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
    ora $01,s
    asl a
    sta $01,s
    lda a:SprObject::tilePage,y
    and #$01
    ora $01,s
    sta $01,s
    lda a:SprObject::flags,y
    and #$C0
    ora $01,s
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
    sta $01,s
    lda a:SprObject::xPos+1,y
    and #$01
    ora $01,s
    sta $01,s
    lda z:$01
    and #$03
    inc a
    sta z:$02
    lda #$03
    sta z:$03
    pla
@shiftLoop:
    dec z:$02
    beq @writeHighTable
    asl a
    asl a
    asl z:$03
    asl z:$03
    bra @shiftLoop
@writeHighTable:
    pha
    lda z:$03
    eor #$FF
    sta z:$03
    lda z:$01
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
    lda a:$0200,x
    and z:$03
    ora $01,s
    sta a:$0200,x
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
    sta z:$01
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
    cmp z:$01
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
    sta z:$01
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
    cmp z:$01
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
Spr_Alloc:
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
    sta z:$02
    lda a:.loword(sprSingleObjects)
    beq @allocGroup
    lda z:$02
    jsr Spr_FindFreeObject
    cpx #$0000
    beq @return
    lda #$01
    sta a:SprObject::inUse,x
    lda z:$02
    sta a:SprObject::kind,x
    bra @return
@allocGroup:
    lda z:$02
    jsr Spr_FindFreeGroup
    cpx #$0000
    beq @return
    lda #$01
    sta a:SprGroup::inUse,x
    lda z:$02
    sta a:SprGroup::kind,x
    lda #$04
    sta z:$01
@objectLoop:
    ldy a:SprGroup::objects,x
    lda #$01
    sta a:SprObject::inUse,y
    lda z:$02
    sta a:SprObject::kind,y
    inx
    inx
    dec z:$01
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
    sta z:$01
@objectLoop:
    phy
    ldx a:SprGroup::objects,y
    jsr Spr_ReleaseObject
    ply
    iny
    iny
    dec z:$01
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
    sta z:$01
    xba
    lsr a
    lsr a
@objectLoop:
    ldy a:SprGroup::objects,x
    sta a:SprObject::kind,y
    inx
    inx
    dec z:$01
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
    stx z:$05
    txy
    ldx a:.loword(sprOamBuffer)
    rep #$20
    .a16
    lda #$0220
    jsr Util_Copy
    ldx a:.loword(sprGroups)
    lda #$0020
    sta z:$01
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
    adc z:$05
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
    sta z:$03
@copyLoop:
    lda a:$0000,y
    sta a:$0000,x
    inx
    inx
    iny
    iny
    dec z:$01
    bne @copyLoop
    pla
    clc
    adc a:.loword(sprOamBuffer)
    tay
    pla
    clc
    adc z:$05
    tax
    sep #$20
    .a8
    lda a:$0200,y
    sta a:$0200,x
    rep #$20
    .a16
    plx
    clc
    txa
    adc #$0010
    tax
    dec z:$01
    bne @groupLoop
    ldx z:$05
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
    stx z:$03
    rep #$20
    .a16
    lda #$0020
    sta z:$01
    ldx a:.loword(sprObjects)
@slotLoop:
    lda a:SprObject::oamSlot,x
    lsr a
    lsr a
    clc
    adc z:$03
    tay
    txa
    sta a:$0000,y
    clc
    adc #$0010
    tax
    dec z:$01
    bne @slotLoop
    sep #$20
    .a8
    ldx z:$03
    dex
    dex
    lda #$80
    sta z:$01
@orderLoop:
    inx
    inx
    ldy a:$0000,x
    beq @orderLoop
    lda z:$01
    sec
    sbc #$04
    sta a:SprObject::order,y
    sta z:$01
    bne @orderLoop
    ldx z:$03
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
