; boot/tilemaps.s
; 7E:C6B1-7E:CA41
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Tmap_Init, Tmap_Alloc, Tmap_Free, Tmap_Upload, Defer_Init, Defer_AllocNode, Defer_Queue
.export Defer_RunAll

; Allocates tmapRecords: 4 zeroed records of 8 bytes, one per BG.
Tmap_Init:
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
    ldx #$0020
    jsr Mem_AllocFilled
    stx a:.loword(tmapRecords)
    plb
    plp
    pld
    rts

; Frees every tilemap buffer and its VRAM units, then the records. Unreferenced.
Tmap_Shutdown:
@recordsLeft = $01
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    ldy a:.loword(tmapRecords)
    beq @return
    lda #$04
    sta z:@recordsLeft
@recordLoop:
    ldx a:TilemapRecord::buffer,y
    beq @freeVram
    phy
    jsr Mem_Free
    ply
@freeVram:
    lda a:TilemapRecord::vramUnit,y
    beq @nextRecord
    phy
    jsr Vram_FreeUnits
    ply
@nextRecord:
    clc
    rep #$20
    .a16
    tya
    adc #$0008
    tay
    sep #$20
    .a8
    dec z:@recordsLeft
    bne @recordLoop
    ldx a:.loword(tmapRecords)
    jsr Mem_Free
@return:
    plb
    pla
    pla
    plp
    pld
    rts

; In: A low = layer code. Out: A = tmapRecords + 8 * BG number (bits 2-3); uses the
; hardware multiplier with interrupts off.
Tmap_GetRecord:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lsr a
    lsr a
    and #$03
    php
    sei
    xba
    lda #$08
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    plp
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(tmapRecords)
    plp
    pld
    rts

; In: X = buffer. Out: X = the tilemap record using it, 0 if none.
Tmap_FindByBuffer:
@recordsLeft = $01
@buffer = $03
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
    lda #$0004
    sta z:@recordsLeft
    stx z:@buffer
    ldx a:.loword(tmapRecords)
@scanLoop:
    lda a:TilemapRecord::buffer,x
    cmp z:@buffer
    beq @return
    clc
    txa
    adc #$0008
    tax
    dec z:@recordsLeft
    bne @scanLoop
    ldx #$0000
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

; In: A = layer code | size (bits 0-1: 0 = 32x32, 1/2 = 64x32 or 32x64, 3 = 64x64).
; Allocates a zeroed buffer ($800/$1000/$2000 bytes) and VRAM units, queues the BGnSC
; register and zero scroll registers. Out: X = buffer. The layer code is $10 + 4 * (BG
; number - 1): bits 2-3 pick the BG, and A & $FC is the Vram_AllocUnits owner.
Tmap_Alloc:
@layerAndSize = $01                     ; A low at entry: bits 0-1 size, bits 2-3 layer
@record = $02                           ; Tmap_GetRecord
@layer = $04                            ; bits 2-3 of layerAndSize: picks BGnSC and the scroll registers
@enteredA = $05                         ; stack: A at entry, the copy the prologue pushed
@scValue = $06                          ; BGnSC: VRAM unit << 2 | size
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
    sta z:@layerAndSize
    jsr Tmap_GetRecord
    sta z:@record
    sep #$20
    .a8
    lda z:@layerAndSize
    and #$03
    ldx #$0800
    cmp #$00
    beq @allocBuffer
    ldx #$1000
    cmp #$01
    beq @allocBuffer
    cmp #$02
    beq @allocBuffer
    ldx #$2000
@allocBuffer:
    phx
    lda #$00
    jsr Mem_AllocFilled
    rep #$20
    .a16
    txa
    ldx z:@record
    sta a:TilemapRecord::buffer,x
    stz a:TilemapRecord::clearedWord,x
    stz a:TilemapRecord::clearedWord2,x
    pla
    xba
    sep #$20
    .a8
    sta a:TilemapRecord::sizeCode,x
    lsr a
    lsr a
    lsr a
    xba
    lda z:@layerAndSize
    and #$FC
    xba
    jsr Vram_AllocUnits
    ldx z:@record
    sta a:TilemapRecord::vramUnit,x
    asl a
    asl a
    sta z:@scValue
    lda z:@layerAndSize
    and #$03
    ora z:@scValue
    sta z:@scValue
    lda z:@layerAndSize
    lsr a
    lsr a
    and #$03
    sta z:@layer
    clc
    adc #$07
    jsr Ppu_BeginWrite
    lda z:@scValue
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda z:@layer
    asl a
    clc
    adc #$0D
    jsr Ppu_BeginWrite
    rep #$20
    .a16
    stz a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda z:@layer
    asl a
    clc
    adc #$000E
    jsr Ppu_BeginWrite
    stz a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    ldy z:@record
    ldx a:TilemapRecord::buffer,y
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; In: X = buffer. Frees a tilemap buffer and its VRAM units.
Tmap_Free:
@record = $01
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    jsr Tmap_FindByBuffer
    stx z:@record
    ldy a:TilemapRecord::buffer,x
    stz a:TilemapRecord::buffer,x
    tyx
    jsr Mem_Free
    ldx z:@record
    lda a:TilemapRecord::vramUnit,x
    stz a:TilemapRecord::vramUnit,x
    jsr Vram_FreeUnits
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Meant to return the BG's tilemap buffer, but reads the record at X, not the record
; Tmap_GetRecord returns in A. In: A = layer code. Out: X = buffer of record X.
; Unreferenced.
Tmap_GetBuffer:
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
    jsr Tmap_GetRecord
    ldy a:TilemapRecord::buffer,x
    tyx
    plb
    plp
    pld
    rts

; In: X = buffer. Queues the VRAM DMA (type 1) of a tilemap buffer to its VRAM units
; (record size byte * $100 bytes).
Tmap_Upload:
@vramAddress = $01                      ; VRAM unit * $400
@buffer = $03
@byteCount = $05                        ; size byte * $100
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
    rep #$20
    .a16
    stx z:@buffer
    jsr Tmap_FindByBuffer
    lda a:TilemapRecord::vramUnit,x
    and #$00FF
    xba
    asl a
    asl a
    sta z:@vramAddress
    lda a:TilemapRecord::sizeCode,x
    and #$00FF
    xba
    sta z:@byteCount
    lda #$0001
    jsr Dma_AllocRequest
    lda z:@vramAddress
    sta a:DmaRequest::dest,x
    lda z:@buffer
    sta a:DmaRequest::source,x
    lda z:@byteCount
    sta a:DmaRequest::byteCount,x
    sep #$20
    .a8
    lda #$7F
    sta a:DmaRequest::source+2,x
    jsr Dma_Submit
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

; Allocates deferPool (32 nodes of 8 bytes; nodes 1-31 go on deferFreeHead, linked by
; address, 0 ending the list) and empties the persistent (deferPersistentHead) and one-shot
; (deferOnceHead) lists, each tail pointing at its head word. Their links are byte offsets
; into the node block. Nothing in this program adds to the persistent list.
Defer_Init:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    ldx #$0100
    jsr Mem_Alloc
    stx a:.loword(deferPool)
    txa
    clc
    adc #$0008
    sta a:.loword(deferFreeHead)
    tax
    ldy #$001E
@linkLoop:
    clc
    adc #$0008
    sta a:DeferNode::freeLink,x
    tax
    dey
    bne @linkLoop
    stz a:DeferNode::freeLink,x
    stz a:.loword(deferOnceHead)
    lda #$02FE
    sta a:.loword(deferOnceTail)
    stz a:.loword(deferPersistentHead)
    lda #$02FA
    sta a:.loword(deferPersistentTail)
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Out: X = a free node, 0 if none (dest bank preset to $7F and count to 0 = 256).
Defer_AllocNode:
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
    ldx a:.loword(deferFreeHead)
    beq @return
    php
    sei
    lda a:DeferNode::freeLink,x
    sta a:.loword(deferFreeHead)
    lda #$007F
    sta a:DeferNode::dest+2,x
    plp
@return:
    plb
    plp
    pld
    rts

; In: X = node. Returns it to the free list.
Defer_FreeNode:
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
    txa
    beq @return
    php
    sei
    lda a:.loword(deferFreeHead)
    sta a:DeferNode::freeLink,x
    stx a:.loword(deferFreeHead)
    plp
@return:
    plb
    plp
    pld
    rts

; In: X = node. Appends it to the one-shot list.
Defer_Queue:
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
    txa
    beq @return
    php
    sei
    sec
    sbc a:.loword(deferPool)
    sep #$20
    .a8
    ldy a:.loword(deferOnceTail)
    sta a:DeferNode::link,y
    stz a:DeferNode::link,x
    rep #$20
    .a16
    stx a:.loword(deferOnceTail)
    plp
@return:
    plb
    plp
    pld
    rts

; In: X = node: +1 24-bit destination, +4 count (0 = 256); counts 1-3 store the bytes
; held in the node from +5, larger counts copy from the 24-bit source at +5
; (Util_CopyFar), but it pushes each address before its bank, the reverse of Util_CopyFar's
; order, so both pointers would come out scrambled; unused, as every node queued has count
; 1-3. A, X, Y clobbered.
Defer_Apply:
@bytesLeft = $01
@destination = $02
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
    lda a:DeferNode::count,x
    and #$00FF
    bne @checkSize
    lda #$0100
@checkSize:
    cmp #$0004
    bcs @copyBlock
    sta z:@bytesLeft
    lda a:DeferNode::dest,x
    sta z:@destination
    sep #$20
    .a8
    lda a:DeferNode::dest+2,x
    sta z:@destination+2
    ldy #$0000
@byteLoop:
    lda a:DeferNode::data,x
    sta [@destination],y
    inx
    iny
    dec z:@bytesLeft
    bne @byteLoop
    bra @return
@copyBlock:
    pha
    ldy a:DeferNode::data,x
    phy
    sep #$20
    lda a:DeferNode::data+2,x
    pha
    ldy a:DeferNode::dest,x
    phy
    lda a:DeferNode::dest+2,x
    pha
    jsr Util_CopyFar
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    sep #$20
    .a8
@return:
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Applies every node of the persistent list, then every node of the one-shot list,
; freeing those. Called from the interrupt.
Defer_RunAll:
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
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    ldx #$02FA
@persistentLoop:
    lda a:DeferNode::link,x
    and #$00FF
    beq @onceList
    clc
    adc a:.loword(deferPool)
    tax
    phx
    jsr Defer_Apply
    plx
    bra @persistentLoop
@onceList:
    ldx #$02FE
    lda a:DeferNode::link,x
    and #$00FF
    beq @resetOnceList
@onceLoop:
    clc
    adc a:.loword(deferPool)
    tax
    phx
    jsr Defer_Apply
    plx
    lda a:DeferNode::link,x
    pha
    jsr Defer_FreeNode
    pla
    and #$00FF
    bne @onceLoop
@resetOnceList:
    stz a:.loword(deferOnceHead)
    lda #$02FE
    sta a:.loword(deferOnceTail)
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    plp
    pld
    rts
