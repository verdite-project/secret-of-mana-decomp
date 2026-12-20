; boot/boot_7eaf59.s
; 7E:AF59-7E:BF6E
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Mem_Alloc, Mem_AllocFilled, Mem_Free, Mem_FreeOwnedBy, Msg_InitPool, Msg_FreeHeldBy
.export Msg_Alloc, Msg_Free, Msg_Take, Msg_FreeQueue, Msg_Send, Msg_SendFront, Msg_Receive, Spr_Init
.export Spr_Alloc, Spr_Free, Spr_Update, Spr_QueueOamUpload, Pal_Init, Pal_Alloc, Pal_Upload
.export Pal_Load, Pic_InitOutput, Pic_StartRowTiles, Pic_FreeOutput, Pic_UploadBlockTiles

Mem_AllocBlocks:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0005
    tcd
    tcs
    lda $06,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    sta z:$02
    stz z:$03
    jsr Task_GetCurrentId
    sta z:$07
    ldx a:.loword(heapFirstFree)
    stx z:$04
    lda #$00
    sec
    sbc a:.loword(heapFirstFree)
    sta z:$01
    lda z:$02
    sta z:$06
@loc_7EAF8A:
    lda a:.loword(heapBlockRun),x
    bne @loc_7EAF95
    dec z:$06
    beq @loc_7EAFA5
    bra @loc_7EAF9B
@loc_7EAF95:
    lda z:$02
    sta z:$06
    stx z:$04
@loc_7EAF9B:
    inx
    dec z:$01
    bne @loc_7EAF8A
    ldx #$0000
    bra @loc_7EB003
@loc_7EAFA5:
    lda #$00
    sec
    sbc z:$01
    cmp a:.loword(heapPeakBlocks)
    beq @loc_7EAFB4
    bcc @loc_7EAFB4
    sta a:.loword(heapPeakBlocks)
@loc_7EAFB4:
    rep #$20
    .a16
    lda z:$04
    cmp a:.loword(heapFirstFree)
    bne @loc_7EAFD8
    clc
    adc z:$02
    tay
    sep #$20
    .a8
@loc_7EAFC3:
    lda a:.loword(heapBlockRun),y
    beq @loc_7EAFD0
    iny
    dec z:$01
    bne @loc_7EAFC3
    ldy #$0000
@loc_7EAFD0:
    sty a:.loword(heapFirstFree)
    rep #$20
    .a16
    lda z:$04
    dec a
@loc_7EAFD8:
    inc a
    tax
    sta z:$04
    sep #$20
    .a8
    lda z:$02
    sta z:$01
@loc_7EAFE2:
    lda z:$01
    sta a:.loword(heapBlockRun),x
    lda z:$07
    sta a:.loword(heapBlockOwner),x
    inx
    dec z:$01
    bne @loc_7EAFE2
    rep #$20
    .a16
    lda z:$04
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$0000
    tax
    sep #$20
    .a8
@loc_7EB003:
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

Mem_FreeBlocks:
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
    stx z:$02
    txa
    beq @loc_7EB078
    sec
    sbc #$0000
    and #$007F
    bne @loc_7EB078
    lda z:$02
    sec
    sbc #$0000
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:$01
    rep #$20
    .a16
    and #$00FF
    tax
    sep #$20
    .a8
    lda a:.loword(heapBlockRun),x
    sta z:$04
    beq @loc_7EB076
    lda a:.loword(heapBlockRun),x
    sta z:$06
    phx
@loc_7EB04E:
    stz a:.loword(heapBlockRun),x
    stz a:.loword(heapBlockOwner),x
    inx
    dec z:$06
    bne @loc_7EB04E
    plx
    lda z:$04
@loc_7EB05C:
    dex
    lda a:.loword(heapBlockRun),x
    sec
    sbc z:$04
    beq @loc_7EB06C
    bcc @loc_7EB06C
    sta a:.loword(heapBlockRun),x
    bra @loc_7EB05C
@loc_7EB06C:
    lda z:$01
    cmp a:.loword(heapFirstFree)
    bcs @loc_7EB076
    sta a:.loword(heapFirstFree)
@loc_7EB076:
    rep #$20
    .a16
@loc_7EB078:
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

Mem_Alloc:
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
    clc
    adc #$007F
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    jsr Mem_AllocBlocks
    plb
    plp
    pld
    rts

Mem_AllocFilled:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0003
    tcd
    tcs
    lda $04,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    sta z:$01
    stx z:$04
    jsr Mem_Alloc
    stx z:$02
    lda z:$01
    ldy z:$04
    jsr Util_Fill
    ldx z:$02
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0005
    tcs
    plp
    pld
    rts

Mem_Free:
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
    jsr Mem_FreeBlocks
    plb
    plp
    pld
    rts

Mem_FreeOwnedBy:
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
    xba
    lda #$00
    sta z:$01
    xba
    ldx #$0100
    txy
@loc_7EB104:
    dex
    cmp a:.loword(heapBlockOwner),x
    bne @loc_7EB111
    stz a:.loword(heapBlockRun),x
    stz a:.loword(heapBlockOwner),x
    txy
@loc_7EB111:
    dec z:$01
    bne @loc_7EB104
    cpy #$0100
    beq @loc_7EB123
    tya
    cmp a:.loword(heapFirstFree)
    bcs @loc_7EB123
    sta a:.loword(heapFirstFree)
@loc_7EB123:
    plb
    pla
    pla
    plp
    pld
    rts

Msg_InitPool:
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
    ldx #$0800
    jsr Mem_AllocFilled
    stx a:.loword(msgPool)
    stx a:.loword(msgFreeHead)
    ldy #$00FF
    rep #$20
    .a16
@loc_7EB147:
    txa
    clc
    adc #$0008
    sta a:.loword(ram_7F0000),x
    tax
    dey
    bne @loc_7EB147
    stz a:.loword(ram_7F0000),x
    plb
    plp
    pld
    rts

Msg_FreePool:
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
    ldx a:.loword(msgPool)
    jsr Mem_Free
    plb
    plp
    pld
    rts

Msg_FreeHeldBy:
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
    rep #$20
    .a16
    and #$00FF
    sta z:$01
    ldy #$0100
    ldx a:.loword(msgPool)
@loc_7EB18E:
    lda a:.loword(ram_7F0000),x
    cmp z:$01
    bne @loc_7EB198
    jsr Msg_Free
@loc_7EB198:
    clc
    txa
    adc #$0008
    tax
    dey
    bne @loc_7EB18E
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

Msg_Alloc:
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
    php
    sei
    ldx a:.loword(msgFreeHead)
    lda a:.loword(ram_7F0000),x
    sta a:.loword(msgFreeHead)
    stz a:.loword(ram_7F0000),x
    stx z:$01
    jsr Task_GetCurrentId
    ldx z:$01
    sta a:.loword(ram_7F0002),x
    stz a:.loword(ram_7F0003),x
    plp
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

Msg_Free:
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
    cpx #$0000
    beq @loc_7EB207
    cpx #$FFFF
    beq @loc_7EB207
    php
    sei
    lda a:.loword(msgFreeHead)
    sta a:.loword(ram_7F0000),x
    sep #$20
    .a8
    stz a:.loword(ram_7F0002),x
    rep #$20
    .a16
    stx a:.loword(msgFreeHead)
    plp
@loc_7EB207:
    plb
    plp
    pld
    rts

Msg_Take:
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
    beq @loc_7EB236
    cpx #$FFFF
    beq @loc_7EB232
    lda a:.loword(ram_7F0000),x
    pha
    phx
    jsr Task_GetCurrentId
    and #$00FF
    plx
    sta a:.loword(ram_7F0000),x
    pla
    bra @loc_7EB236
@loc_7EB232:
    ldx #$0000
    txa
@loc_7EB236:
    plb
    plp
    pld
    rts

Msg_FreeQueue:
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
    php
    sei
@loc_7EB249:
    jsr Msg_Take
    pha
    jsr Msg_Free
    plx
    bne @loc_7EB249
    plp
    plb
    plp
    pld
    rts

Msg_Send:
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
    rep #$20
    .a16
    php
    sei
    stz a:.loword(ram_7F0000),x
    stx z:$01
    jsr Task_FindById
    txa
    beq @loc_7EB2A0
    ldy a:.loword(ram_7F000A),x
    beq @loc_7EB283
    cpy #$FFFF
    bne @loc_7EB290
@loc_7EB283:
    lda z:$01
    sta a:.loword(ram_7F000A),x
    jsr Task_MakeReady
    lda #$FFFF
    bra @loc_7EB2A0
@loc_7EB290:
    ldx a:.loword(ram_7F0000),y
    beq @loc_7EB298
    txy
    bra @loc_7EB290
@loc_7EB298:
    lda z:$01
    sta a:.loword(ram_7F0000),y
    lda #$FFFF
@loc_7EB2A0:
    plp
    plb
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

Msg_SendFront:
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
    rep #$20
    .a16
    php
    sei
    stz a:.loword(ram_7F0000),x
    stx z:$01
    jsr Task_FindById
    txa
    beq @loc_7EB2F0
    ldy a:.loword(ram_7F000A),x
    beq @loc_7EB2D6
    cpy #$FFFF
    bne @loc_7EB2E3
@loc_7EB2D6:
    lda z:$01
    sta a:.loword(ram_7F000A),x
    jsr Task_MakeReady
    lda #$FFFF
    bra @loc_7EB2F0
@loc_7EB2E3:
    lda z:$01
    sta a:.loword(ram_7F000A),x
    tax
    tya
    sta a:.loword(ram_7F0000),x
    lda #$FFFF
@loc_7EB2F0:
    plp
    plb
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

Msg_Receive:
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
@loc_7EB308:
    jsr Task_Yield
    txa
    beq @loc_7EB308
    plb
    plp
    pld
    rts

; Main of task record 7E:6014 (started by AltSeq_TwinkleStars): creates a sprite,
; runs it to the end and frees it. RTL.
ShootStar_TaskMain:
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
    jsr ShootStar_Create
    stx z:$01
    jsr ShootStar_Run
    ldx z:$01
    jsr ShootStar_Free
    plb
    pla
    pla
    plp
    pld
    rtl

; Exit routine of task 7E:6014: does nothing. RTL.
ShootStar_TaskExit:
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
    plb
    plp
    pld
    rtl

; Allocates the 6-byte star record (+0 sprite object, +2 phase, +4 hold counter) and a
; sprite object of type $0B: palette 4, tile $20, y $38-$67, x $80-$EF, hold 1-16.
ShootStar_Create:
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
    ldx #$0006
    lda #$00
    jsr Mem_AllocFilled
    stx z:$01
    lda #$0B
    jsr Spr_Alloc
    stx z:$03
    lda #$08
    sta a:.loword(ram_7F0001),x
    stz a:.loword(ram_7F0000),x
    lda #$30
    jsr Rng_Below
    rep #$20
    .a16
    clc
    adc #$0038
    ldx z:$03
    sta a:.loword(ram_7F0002),x
    lda #$0070
    jsr Rng_Below
    clc
    adc #$0080
    ldx z:$03
    sta a:.loword(ram_7F0004),x
    lda #$0020
    sta a:.loword(ram_7F0006),x
    txa
    ldx z:$01
    sta a:.loword(ram_7F0000),x
    lda #$0010
    jsr Rng_Below
    ldx z:$01
    inc a
    sta a:.loword(ram_7F0004),x
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; In: X = star record. Once a frame: Spr_Update, ShootStar_Step, until phase $0F.
ShootStar_Run:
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
    stx z:$01
@loc_7EB3B3:
    ldy a:.loword(ram_7F0000),x
    tyx
    jsr Spr_Update
    ldx #$0001
    jsr Task_WaitMessage
    ldx z:$01
    jsr ShootStar_Step
    ldx z:$01
    lda a:.loword(ram_7F0002),x
    cmp #$0F
    bcc @loc_7EB3B3
    pla
    pla
    plp
    pld
    rts

; One step of the star: phases 0-6 move it down-left by one pixel and advance its tile;
; phase 7 keeps moving until the hold counter runs out; phases 8-$0E step the tile back.
ShootStar_Step:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:.loword(ram_7F0002),x
    cmp #$07
    bcc @loc_7EB3EE
    beq @loc_7EB400
    inc a:.loword(ram_7F0002),x
    txy
    ldx a:.loword(ram_7F0000),y
    dec a:.loword(ram_7F0006),x
    bra @loc_7EB413
@loc_7EB3EE:
    inc a:.loword(ram_7F0002),x
    txy
    ldx a:.loword(ram_7F0000),y
    inc a:.loword(ram_7F0002),x
    dec a:.loword(ram_7F0004),x
    inc a:.loword(ram_7F0006),x
    bra @loc_7EB413
@loc_7EB400:
    txy
    ldx a:.loword(ram_7F0000),y
    inc a:.loword(ram_7F0002),x
    dec a:.loword(ram_7F0004),x
    tyx
    dec a:.loword(ram_7F0004),x
    bne @loc_7EB413
    inc a:.loword(ram_7F0002),x
@loc_7EB413:
    plp
    pld
    rts

; Frees the star's sprite object and record.
ShootStar_Free:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phx
    ldy a:.loword(ram_7F0000),x
    tyx
    jsr Spr_Free
    plx
    jsr Mem_Free
    plp
    pld
    rts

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
@loc_7EB47C:
    phx
    rep #$20
    .a16
    lda #$FFF0
    sta a:.loword(ram_7F0002),x
    stz a:.loword(ram_7F0004),x
    sep #$20
    .a8
    lda #$80
    sec
    sbc z:$01
    sta a:.loword(ram_7F000A),x
    lda z:$03
    lsr a
    lsr a
    sta a:.loword(ram_7F000B),x
    stz a:.loword(ram_7F0008),x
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
    bne @loc_7EB47C
    ldx a:.loword(sprGroups)
    ldy a:.loword(sprObjects)
    rep #$20
    .a16
    lda #$0020
    sta z:$01
@loc_7EB4BB:
    tya
    sta a:.loword(ram_7F0000),x
    tay
    txa
    sta a:.loword(ram_7F000C),y
    clc
    tya
    adc #$0010
    tay
    sta a:.loword(ram_7F0002),x
    txa
    sta a:.loword(ram_7F000C),y
    clc
    tya
    adc #$0010
    tay
    sta a:.loword(ram_7F0004),x
    txa
    sta a:.loword(ram_7F000C),y
    clc
    tya
    adc #$0010
    tay
    sta a:.loword(ram_7F0006),x
    txa
    sta a:.loword(ram_7F000C),y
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
    sta a:.loword(ram_7F0009),x
    asl a
    sta a:.loword(ram_7F000A),x
    lda z:$03
    sta a:.loword(ram_7F000B),x
    rep #$20
    .a16
    clc
    txa
    adc #$0010
    tax
    dec z:$01
    bne @loc_7EB4BB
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

; In: X = sprite object. Writes it to its OAM buffer entry (+A = slot): y, x, tile and
; attributes from the record (+0 bits 6-7 flip, +1 palette, +7 bit 0 tile page, +B bits
; 0-1 priority); hidden (y $F0) if not in use or off screen. Unless 7F:02CF is set, also
; updates the entry's two bits in the high table (+0 bit 1 size, +5 bit 0 x bit 8).
; Object record (16 bytes): +0 flags, +1 palette, +2 y, +4 x, +6 tile, +8 in use,
; +A OAM slot, +B type.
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
    lda a:.loword(ram_7F000A),x
    sta z:$01
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(sprOamBuffer)
    tax
    lda a:.loword(ram_7F0008),y
    and #$00FF
    beq @loc_7EB579
    lda a:.loword(ram_7F0002),y
    clc
    adc #$0010
    cmp #$00F0
    bcs @loc_7EB579
    lda a:.loword(ram_7F0004),y
    clc
    adc #$0010
    cmp #$0110
    bcc @loc_7EB583
@loc_7EB579:
    sep #$20
    .a8
    lda #$F0
    sta a:.loword(ram_7F0001),x
    jmp @loc_7EB60C
@loc_7EB583:
    sep #$20
    lda a:.loword(ram_7F000B),y
    and #$03
    asl a
    asl a
    asl a
    pha
    lda a:.loword(ram_7F0001),y
    and #$07
    ora $01,s
    asl a
    sta $01,s
    lda a:.loword(ram_7F0007),y
    and #$01
    ora $01,s
    sta $01,s
    lda a:.loword(ram_7F0000),y
    and #$C0
    ora $01,s
    sta a:.loword(ram_7F0003),x
    lda a:.loword(ram_7F0006),y
    sta a:.loword(ram_7F0002),x
    lda a:.loword(ram_7F0002),y
    sta a:.loword(ram_7F0001),x
    lda a:.loword(ram_7F0004),y
    sta a:.loword(ram_7F0000),x
    lda a:.loword(sprKeepHighTable)
    bne @loc_7EB60B
    lda a:.loword(ram_7F0000),y
    and #$02
    sta $01,s
    lda a:.loword(ram_7F0005),y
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
@loc_7EB5DE:
    dec z:$02
    beq @loc_7EB5EA
    asl a
    asl a
    asl z:$03
    asl z:$03
    bra @loc_7EB5DE
@loc_7EB5EA:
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
@loc_7EB60B:
    pla
@loc_7EB60C:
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
    beq @loc_7EB66D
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
@loc_7EB632:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:.loword(ram_7F0008),x
    bne @loc_7EB648
    lda a:.loword(ram_7F000B),x
    cmp z:$01
    beq @loc_7EB66D
@loc_7EB648:
    dey
    bne @loc_7EB632
    clc
    rep #$20
    .a16
    txa
    adc #$0800
    tax
    sep #$20
    .a8
    ldy #$0080
@loc_7EB658:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:.loword(ram_7F0008),x
    beq @loc_7EB66D
    dey
    bne @loc_7EB658
    ldx #$0000
@loc_7EB66D:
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
    beq @loc_7EB6CC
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
@loc_7EB691:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:.loword(ram_7F0008),x
    bne @loc_7EB6A7
    lda a:.loword(ram_7F000B),x
    cmp z:$01
    beq @loc_7EB6CC
@loc_7EB6A7:
    dey
    bne @loc_7EB691
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    ldy #$0020
@loc_7EB6B7:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:.loword(ram_7F0008),x
    beq @loc_7EB6CC
    dey
    bne @loc_7EB6B7
    ldx #$0000
@loc_7EB6CC:
    pla
    plp
    pld
    rts

; In: A = type. Allocates a sprite object (7F:02CE set) or a group of four objects
; and marks it in use with that type. Out: X = record, 0 if none.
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
    beq @loc_7EB6FF
    lda z:$02
    jsr Spr_FindFreeObject
    cpx #$0000
    beq @loc_7EB72B
    lda #$01
    sta a:.loword(ram_7F0008),x
    lda z:$02
    sta a:.loword(ram_7F000B),x
    bra @loc_7EB72B
@loc_7EB6FF:
    lda z:$02
    jsr Spr_FindFreeGroup
    cpx #$0000
    beq @loc_7EB72B
    lda #$01
    sta a:.loword(ram_7F0008),x
    lda z:$02
    sta a:.loword(ram_7F000B),x
    lda #$04
    sta z:$01
@loc_7EB717:
    ldy a:.loword(ram_7F0000),x
    lda #$01
    sta a:.loword(ram_7F0008),y
    lda z:$02
    sta a:.loword(ram_7F000B),y
    inx
    inx
    dec z:$01
    bne @loc_7EB717
    plx
@loc_7EB72B:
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
    sta a:.loword(ram_7F0002),x
    stz a:.loword(ram_7F0004),x
    lda a:.loword(ram_7F000A),x
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(sprOamBuffer)
    tax
    sep #$20
    .a8
    lda #$F0
    sta a:.loword(ram_7F0001),x
    plb
    plp
    pld
    rts

; Hides a sprite object and marks it free.
Spr_ReleaseObject:
    phd
    php
    rep #$30
    .a16
    .i16
    lda #$FFF0
    sta a:.loword(ram_7F0002),x
    stz a:.loword(ram_7F0004),x
    stz a:.loword(ram_7F0008),x
    lda a:.loword(ram_7F000A),x
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(sprOamBuffer)
    tax
    sep #$20
    .a8
    lda #$F0
    sta a:.loword(ram_7F0001),x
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
    beq @loc_7EB79E
    jsr Spr_ReleaseObject
    bra @loc_7EB7B4
@loc_7EB79E:
    stz a:.loword(ram_7F0008),x
    txy
    lda #$04
    sta z:$01
@loc_7EB7A6:
    phy
    ldx a:.loword(ram_7F0000),y
    jsr Spr_ReleaseObject
    ply
    iny
    iny
    dec z:$01
    bne @loc_7EB7A6
@loc_7EB7B4:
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

; In: A = order, X = group. Stores the order in the group (+B) and its four objects
; (A / 4) and marks the OAM order dirty (7F:02D0). Unreferenced.
Spr_SetGroupOrder:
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
    cmp a:.loword(ram_7F000B),x
    beq @loc_7EB7FF
    sta a:.loword(ram_7F000B),x
    xba
    lda #$04
    sta z:$01
    xba
    lsr a
    lsr a
@loc_7EB7EE:
    ldy a:.loword(ram_7F0000),x
    sta a:.loword(ram_7F000B),y
    inx
    inx
    dec z:$01
    bne @loc_7EB7EE
    lda #$01
    sta a:.loword(sprOrderDirty)
@loc_7EB7FF:
    plb
    pla
    plp
    pld
    rts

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
    beq @loc_7EB83C
    lda #$FF
    xba
    lda #$04
    jsr Dma_AllocRequest
    cpx #$0000
    beq @loc_7EB83C
    lda #$7F
    sta a:.loword(ram_7F0004),x
    rep #$20
    .a16
    lda a:.loword(sprOamBuffer)
    sta a:.loword(ram_7F0002),x
    lda #$0220
    sta a:.loword(ram_7F0005),x
    stz a:.loword(ram_7F000A),x
    sep #$20
    .a8
    jsr Dma_Submit
@loc_7EB83C:
    plb
    plp
    pld
    rts

; Rewrites the OAM buffer in group order: copies it, then moves each group's four
; entries and high-table byte to the slot given by the group's +9.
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
    beq @loc_7EB8C6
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
@loc_7EB86E:
    phx
    ldy a:.loword(ram_7F0000),x
    lda a:.loword(ram_7F000A),y
    and #$007F
    pha
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$05
    tay
    lda a:.loword(ram_7F0009),x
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
@loc_7EB893:
    lda a:.loword(ram_7F0000),y
    sta a:.loword(ram_7F0000),x
    inx
    inx
    iny
    iny
    dec z:$01
    bne @loc_7EB893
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
    bne @loc_7EB86E
    ldx z:$05
    jsr Mem_Free
@loc_7EB8C6:
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

; If the order is dirty, gives the groups consecutive slots by their order values and
; rebuilds the OAM buffer (Spr_RebuildOam). Unreferenced.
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
    beq @loc_7EB93D
    stz a:.loword(sprOrderDirty)
    ldx #$0100
    lda #$00
    jsr Mem_AllocFilled
    cpx #$0000
    beq @loc_7EB93D
    stx z:$03
    rep #$20
    .a16
    lda #$0020
    sta z:$01
    ldx a:.loword(sprObjects)
@loc_7EB902:
    lda a:.loword(ram_7F000A),x
    lsr a
    lsr a
    clc
    adc z:$03
    tay
    txa
    sta a:.loword(ram_7F0000),y
    clc
    adc #$0010
    tax
    dec z:$01
    bne @loc_7EB902
    sep #$20
    .a8
    ldx z:$03
    dex
    dex
    lda #$80
    sta z:$01
@loc_7EB922:
    inx
    inx
    ldy a:.loword(ram_7F0000),x
    beq @loc_7EB922
    lda z:$01
    sec
    sbc #$04
    sta a:.loword(ram_7F0009),y
    sta z:$01
    bne @loc_7EB922
    ldx z:$03
    jsr Mem_Free
    jsr Spr_RebuildOam
@loc_7EB93D:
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

; Main of task record 7E:601E (started by AltSeq_Init): builds the scene and animates
; it for ever (AltScene_Run does not return).
AltScene_TaskMain:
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
    jsr AltScene_Create
    stx z:$01
    ldx z:$01
    jsr AltScene_Run
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rtl

; Exit routine of task 7E:601E: does nothing. RTL.
AltScene_TaskExit:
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
    plb
    plp
    pld
    rtl

; Loads the background (AltScene_LoadBackground), allocates the 24-byte scene record
; (+0 nine sprite objects, +$12 frame, +$14 frames to wait, +$16 palette) and creates
; its 9 sprite objects with the palette from 7E:5180 at the positions of the table at
; 7E:6028 (y + $86, x + $60). Out: X = record.
AltScene_Create:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$000A
    tcd
    tcs
    sep #$20
    .a8
    jsr AltScene_LoadBackground
    ldx #$0018
    lda #$00
    jsr Mem_AllocFilled
    stx z:$03
    lda #$08
    jsr Pal_Alloc
    phx
    lda #$7E
    xba
    lda #$1E
    ldy #$5180
    jsr Pal_Load
    plx
    jsr Pal_Upload
    ldx z:$03
    sta a:.loword(tileAreas),x
    sta z:$05
    lda #$09
    sta z:$01
    stz z:$07
    stz z:$08
@loc_7EB9B8:
    stx z:$09
    jsr Spr_Alloc
    lda z:$05
    sta a:.loword(ram_7F0001),x
    stz a:.loword(ram_7F0003),x
    txy
    ldx z:$07
    lda f:$7E6028,x
    inx
    clc
    adc #$86
    sta a:.loword(ram_7F0002),y
    lda f:$7E6028,x
    rep #$20
    .a16
    and #$00FF
    inx
    clc
    adc #$0060
    sta a:.loword(ram_7F0004),y
    stx z:$07
    ldx z:$09
    tya
    sta a:.loword(ram_7F0000),x
    inx
    inx
    sep #$20
    .a8
    dec z:$01
    bne @loc_7EB9B8
    ldx z:$03
    rep #$20
    .a16
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; In: X = scene record. Endless: AltScene_Animate, then wait +$14 frames.
AltScene_Run:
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
    stx z:$01
@loc_7EBA0C:
    ldx z:$01
    jsr AltScene_Animate
    ldx z:$01
    ldy a:.loword(ram_7F0014),x
    tyx
    jsr Task_WaitMessage
    bra @loc_7EBA0C

sub_7EBA1C:
    pla
    pla
    plp
    pld
    rts

; Steps the scene's frame 0-3; after the last it goes back to 0 and picks a wait of 8
; (one time in 4) or 16 frames. Sets the 9 objects' tiles from the table at 7E:603A.
AltScene_Animate:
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
    stx z:$03
    lda a:.loword(ram_7F0012),x
    inc a
    cmp #$0004
    bcc @loc_7EBA4F
    lda #$0004
    jsr Rng_Below
    tax
    beq @loc_7EBA43
    lda #$0008
@loc_7EBA43:
    clc
    adc #$0008
    ldx z:$03
    sta a:.loword(ram_7F0014),x
    lda #$0000
@loc_7EBA4F:
    sta a:.loword(ram_7F0012),x
    tax
    lda #$0009
    sta z:$01
    lda f:$7E603A,x
    and #$00FF
    ldx z:$03
@loc_7EBA61:
    ldy a:.loword(ram_7F0000),x
    sta a:.loword(ram_7F0006),y
    phx
    pha
    tyx
    jsr Spr_Update
    pla
    plx
    inc a
    inx
    inx
    dec z:$01
    bne @loc_7EBA61
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Allocates a BG3 tile area of $200 tiles and queues 7E:2000-3FFF to it, loads a
; palette from 7E:5150, fills a tilemap: 14 rows of 16 tiles counting up (each row
; doubled below with the other tile page), the rest $210F; uploads it and queues PPU
; writes $12 = $FFC8 and $11 = 0 (BG3 scroll).
AltScene_LoadBackground:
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
    lda #$0049
    ldx #$0200
    jsr Tile_AllocArea
    stx z:$07
    lda #$0001
    jsr Dma_AllocRequest
    lda z:$07
    sta a:.loword(ram_7F000A),x
    lda #$2000
    sta a:.loword(ram_7F0002),x
    lda #$1000
    sta a:.loword(ram_7F0005),x
    sep #$20
    .a8
    lda #$7E
    sta a:.loword(ram_7F0004),x
    rep #$20
    .a16
    jsr Dma_Submit
    lda #$0001
    jsr Dma_AllocRequest
    lda z:$07
    clc
    adc #$0800
    sta a:.loword(ram_7F000A),x
    lda #$3000
    sta a:.loword(ram_7F0002),x
    lda #$1000
    sta a:.loword(ram_7F0005),x
    sep #$20
    .a8
    lda #$7E
    sta a:.loword(ram_7F0004),x
    jsr Dma_Submit
    lda #$00
    jsr Pal_Alloc
    phx
    lda #$7E
    xba
    lda #$12
    ldy #$5150
    jsr Pal_Load
    plx
    jsr Pal_Upload
    asl a
    asl a
    ora #$20
    xba
    lda #$00
    rep #$20
    .a16
    sta z:$05
    lda #$0019
    jsr Tmap_Alloc
    stx z:$03
    lda #$000E
    sta z:$01
@loc_7EBB0A:
    ldy #$0010
    lda z:$05
@loc_7EBB0F:
    sta a:.loword(ram_7F0000),x
    eor #$0100
    sta a:.loword(ram_7F0020),x
    eor #$0100
    inx
    inx
    inc a
    dey
    bne @loc_7EBB0F
    sta z:$05
    clc
    txa
    adc #$0020
    tax
    dec z:$01
    bne @loc_7EBB0A
    ldy #$0640
    lda #$210F
@loc_7EBB33:
    sta a:.loword(ram_7F0000),x
    inx
    inx
    dey
    bne @loc_7EBB33
    ldx z:$03
    jsr Tmap_Upload
    lda #$0012
    jsr Ppu_BeginWrite
    lda #$FFC8
    sta a:.loword(ram_7F0002),x
    jsr Ppu_QueueWrite
    lda #$0011
    jsr Ppu_BeginWrite
    lda #$0000
    sta a:.loword(ram_7F0002),x
    jsr Ppu_QueueWrite
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

Pal_Init:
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
    ldx #$0400
    lda #$0000
    jsr Mem_AllocFilled
    stx a:.loword(palBuffers)
    ldy #$0010
@loc_7EBB83:
    lda #$8000
    sta a:.loword(ram_7F0000),x
    clc
    txa
    adc #$0020
    tax
    dey
    bne @loc_7EBB83
    plb
    plp
    pld
    rts

Pal_Shutdown:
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
    ldx a:.loword(palBuffers)
    jsr Mem_Free
    plb
    plp
    pld
    rts

Pal_Alloc:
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
    rep #$20
    .a16
    and #$000F
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:.loword(palBuffers)
    tax
    ldy #$0008
@loc_7EBBCA:
    lda #$8000
    bit a:.loword(ram_7F0000),x
    bne @loc_7EBBE0
    clc
    txa
    adc #$0020
    tax
    dey
    bne @loc_7EBBCA
    ldx #$0000
    bra @loc_7EBBE3
@loc_7EBBE0:
    stz a:.loword(ram_7F0000),x
@loc_7EBBE3:
    plb
    plp
    pld
    rts

; Marks a palette buffer free (first word $8000). Unreferenced.
Pal_Free:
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
    lda #$8000
    sta a:.loword(ram_7F0000),x
    plb
    plp
    pld
    rts

Pal_Upload:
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
    stx z:$01
    lda #$0002
    jsr Dma_AllocRequest
    lda #$0020
    sta a:.loword(ram_7F0005),x
    lda z:$01
    sta a:.loword(ram_7F0002),x
    lda z:$01
    sec
    sbc a:.loword(palBuffers)
    lsr a
    sep #$20
    .a8
    pha
    sta a:.loword(ram_7F000A),x
    lda #$7F
    sta a:.loword(ram_7F0004),x
    jsr Dma_Submit
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; In: X = palette buffer. Queues a DMA that reads the buffer's 16 colours back from
; CGRAM, marks the buffer used. Out: A = palette number. Unreferenced.
Pal_ReadBack:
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
    stx z:$01
    lda #$0002
    jsr Dma_AllocRequest
    lda #$0020
    sta a:.loword(ram_7F0005),x
    lda z:$01
    sta a:.loword(ram_7F0002),x
    lda z:$01
    sec
    sbc a:.loword(palBuffers)
    lsr a
    sep #$20
    .a8
    pha
    sta a:.loword(ram_7F000A),x
    lda #$7F
    sta a:.loword(ram_7F0004),x
    lda #$80
    sta a:.loword(ram_7F0000),x
    lda #$3B
    sta a:.loword(ram_7F0001),x
    jsr Dma_Submit
    ldx z:$01
    stz a:.loword(ram_7F0000),x
    stz a:.loword(ram_7F0001),x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

Pal_Load:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0005
    tcd
    tcs
    lda $06,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    sta z:$01
    xba
    sta z:$05
    xba
    sty z:$03
    stx z:$06
    rep #$20
    .a16
    and #$00F0
    lsr a
    lsr a
    lsr a
    clc
    adc z:$06
    tax
    lda z:$01
    and #$000F
    inc a
    sta z:$01
    ldy #$0000
@loc_7EBCD2:
    lda [$03],y
    sta a:.loword(ram_7F0000),x
    iny
    iny
    inx
    inx
    dec z:$01
    bne @loc_7EBCD2
    plb
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

data_7EBCE9:
    .word $0000, $7FFF, $0000, $0000, $0000, $0000, $0000, $0000
    .word $0000, $0000, $0000, $0000, $0000, $0000, $0000, $0000

; As Pal_ReadBack, but writes the 16 colours at 7E:BCE9 to the buffer's CGRAM slot.
; Unreferenced.
Pal_UploadFixed:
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
    stx z:$01
    lda #$0002
    jsr Dma_AllocRequest
    lda #$0020
    sta a:.loword(ram_7F0005),x
    lda #$BCE9
    sta a:.loword(ram_7F0002),x
    lda z:$01
    sec
    sbc a:.loword(palBuffers)
    lsr a
    sep #$20
    .a8
    pha
    sta a:.loword(ram_7F000A),x
    lda #$7E
    sta a:.loword(ram_7F0004),x
    jsr Dma_Submit
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; In: X = palette buffer, A = first | last << 8. Rotates the colours first..last down
; by one place (the first moves to the last). Unreferenced.
Pal_RotateDown:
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
    sta z:$05
    and #$00FF
    sta z:$03
    lda z:$05
    xba
    and #$00FF
    sec
    sbc z:$03
    beq @loc_7EBD9D
    bcc @loc_7EBD9D
    sta z:$05
    asl z:$03
    clc
    txa
    adc z:$03
    tax
    lda a:.loword(ram_7F0000),x
    sta z:$03
@loc_7EBD8C:
    lda a:.loword(ram_7F0002),x
    sta a:.loword(ram_7F0000),x
    inx
    inx
    dec z:$05
    bne @loc_7EBD8C
    lda z:$03
    sta a:.loword(ram_7F0000),x
@loc_7EBD9D:
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; As Pal_RotateDown in the other direction. Unreferenced.
Pal_RotateUp:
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
    sta z:$05
    and #$00FF
    sta z:$03
    lda z:$05
    xba
    and #$00FF
    sta z:$05
    sec
    sbc z:$03
    beq @loc_7EBDF7
    bcc @loc_7EBDF7
    sta z:$03
    asl z:$05
    clc
    txa
    adc z:$05
    tax
    lda a:.loword(ram_7F0000),x
    sta z:$05
@loc_7EBDE6:
    dex
    dex
    lda a:.loword(ram_7F0000),x
    sta a:.loword(ram_7F0002),x
    dec z:$03
    bne @loc_7EBDE6
    lda z:$05
    sta a:.loword(ram_7F0000),x
@loc_7EBDF7:
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; In: X = palette buffer. Out: A = its number 0-7. Unreferenced.
Pal_GetNumber:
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
    sec
    sbc a:.loword(palBuffers)
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    and #$0007
    plb
    plp
    pld
    rts

; Copies the 32 bytes of the palette buffer at X to X + $200. Unreferenced.
Pal_SaveCopy:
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
    clc
    adc #$0200
    tay
    lda #$0020
    jsr Util_Copy
    plb
    plp
    pld
    rts

; Copies X + $200 back to the palette buffer at X. Unreferenced.
Pal_RestoreCopy:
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
    clc
    adc #$0200
    txy
    tax
    lda #$0020
    jsr Util_Copy
    plb
    plp
    pld
    rts

data_7EBE5A:
    .byte $07

; Picture output set-up: BG1 tile area of $180 8bpp tiles, a tilemap (7F:02D4) whose 12
; block rows of 16 entries count up from the bottom, the 7E:50C0 rows below it, uploaded.
Pic_InitOutput:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$000A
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
    lda #$0043
    ldx #$0180
    jsr Tile_AllocArea
    stx z:$05
    lda #$0010
    jsr Tmap_Alloc
    stx a:.loword(picTilemap)
    clc
    txa
    adc #$0600
    tax
    lda #$000C
    sta z:$03
    lda #$0000
    sta z:$07
@loc_7EBE93:
    lda #$0010
    sta z:$01
    sec
    txa
    sbc #$0080
    tax
    stx z:$09
    lda z:$07
@loc_7EBEA2:
    sta a:.loword(ram_7F0000),x
    inc a
    sta a:.loword(ram_7F0040),x
    inc a
    sta a:.loword(ram_7F0042),x
    inc a
    sta a:.loword(ram_7F0002),x
    inc a
    inx
    inx
    inx
    inx
    dec z:$01
    bne @loc_7EBEA2
    sta z:$07
    ldx z:$09
    dec z:$03
    bne @loc_7EBE93
    lda a:.loword(picTilemap)
    clc
    adc #$0600
    tax
    jsr Pic_CopyTilemapRows
    ldx a:.loword(picTilemap)
    jsr Tmap_Upload
    plb
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; In: X = tiles. Frees and re-allocates the picture's tile area and claims X tiles.
Pic_StartRowTiles:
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
    stx z:$01
    lda #$0043
    jsr Tile_FreeArea
    lda #$0043
    ldx #$0300
    jsr Tile_AllocArea
@loc_7EBEFE:
    lda #$0043
    jsr Tile_AllocTile
    dec z:$01
    bne @loc_7EBEFE
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Frees the picture's tilemap and tile area.
Pic_FreeOutput:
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
    ldx a:.loword(picTilemap)
    jsr Tmap_Free
    lda #$43
    jsr Tile_FreeArea
    plb
    plp
    pld
    rts

; In: A:X = 64-byte tile. Copies it to the heap, claims a picture tile and uploads it.
Pic_UploadBlockTiles:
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
    ldy #$0040
    phy
    pha
    phx
    tyx
    jsr Mem_Alloc
    stx z:$01
    lda #$7F
    pha
    phx
    jsr Util_CopyFar
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    sep #$20
    .a8
    lda #$43
    jsr Tile_AllocTile
    lda #$FF
    xba
    lda #$7F
    ldy z:$01
    jsr Tile_UploadTile
    plb
    pla
    pla
    plp
    pld
    rts
