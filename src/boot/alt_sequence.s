; boot/alt_sequence.s
; 7E:934F-7E:964B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

; Main of the second sequence's task (record 7E:5EC3, started by Boot_MainAlternate):
; AltSeq_Init, then AltSeq_TwinkleStars, which never returns.
AltSeq_TaskMain:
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
    jsr AltSeq_Init
    jsr AltSeq_TwinkleStars
    plb
    plp
    pld
    rtl

; Exit routine of the second sequence's task: does nothing. RTL.
AltSeq_TaskExit:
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

; Places 4 sprite objects (type $0B, list altSceneSprites) from one of three 12-byte sets of
; the table at 7E:5EEE chosen by Rng_Below(3), 3 bytes per sprite: y (+ $38), x,
; tile (bits 0-5) | flags (bits 6-7); shows each (Spr_Update).
AltSeq_PlaceSceneSprites:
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
    lda #$0004
    sta z:$01
    lda a:.loword(altSceneSprites)
    sta z:$05
    lda #$0003
    jsr Rng_Below
    sta z:$03
    asl a
    clc
    adc z:$03
    asl a
    asl a
    sta z:$03
@spriteLoop:
    lda #$000B
    jsr Spr_Alloc
    txa
    ldy z:$05
    sta a:$0000,y
    iny
    iny
    sty z:$05
    stz a:SprObject::flags,x
    stz a:SprObject::yPos,x
    stz a:SprObject::xPos,x
    stz a:SprObject::tile,x
    txy
    ldx z:$03
    sep #$20
    .a8
    lda f:$7E5EEE,x
    clc
    adc #$38
    sta a:SprObject::yPos,y
    inx
    lda f:$7E5EEE,x
    sta a:SprObject::xPos,y
    inx
    lda f:$7E5EEE,x
    and #$3F
    sta a:SprObject::tile,y
    lda f:$7E5EEE,x
    and #$C0
    sta a:SprObject::flags,y
    inx
    stx z:$03
    tyx
    jsr Spr_Update
    rep #$20
    .a16
    dec z:$01
    bne @spriteLoop
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Allocates $2E 4bpp object tiles and queues the DMA of 7E:5200 ($5C0 bytes) to them, loads
; and uploads a palette from 7E:5160 and allocates the zeroed object lists altStarList (16
; entries) and altSceneSprites (4).
AltSeq_LoadSpriteGraphics:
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
    lda #$0082
    ldx #$002E
    jsr Tile_AllocArea
    stx z:$03
    lda #$0001
    jsr Dma_AllocRequest
    lda z:$03
    sta a:DmaRequest::dest,x
    lda #$5200
    sta a:DmaRequest::source,x
    lda #$05C0
    sta a:DmaRequest::byteCount,x
    sep #$20
    .a8
    lda #$7E
    sta a:DmaRequest::source+2,x
    jsr Dma_Submit
    lda #$08
    jsr Pal_Alloc
    phx
    lda #$7E
    xba
    lda #$1E
    ldy #$5160
    jsr Pal_Load
    plx
    jsr Pal_Upload
    ldx #$0020
    lda #$00
    jsr Mem_AllocFilled
    stx a:.loword(altStarList)
    ldx #$0008
    lda #$00
    jsr Mem_AllocFilled
    stx a:.loword(altSceneSprites)
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Creates 16 small sprite objects of type $0B (stars): x random 0-255, y $38-$9F, tile
; $1C-$1F at random; keeps them in the list altStarList.
AltSeq_SpawnStars:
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
    lda #$0010
    sta z:$01
@starLoop:
    lda #$000B
    jsr Spr_Alloc
    stx z:$03
    lda #$0000
    jsr Rng_Below
    ldx z:$03
    sta a:SprObject::xPos,x
    lda #$0068
    jsr Rng_Below
    clc
    adc #$0038
    ldx z:$03
    sta a:SprObject::yPos,x
    lda #$0004
    jsr Rng_Below
    clc
    adc #$001C
    ldx z:$03
    sta a:SprObject::tile,x
    stz a:SprObject::flags,x
    jsr Spr_Update
    lda z:$01
    dec a
    asl a
    clc
    adc a:.loword(altStarList)
    tax
    lda z:$03
    sta a:$0000,x
    dec z:$01
    bne @starLoop
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Builds a 16-entry HDMA table (line count from every other byte of the CGADD table at
; 7E:5ECD, colour word from 7E:51C0) in a new heap block and starts two HDMA channels:
; CGDATA from that block (mode 2) and CGADD from 7E:5ECD, i.e. a per-band background colour.
AltSeq_StartGradientHdma:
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
    ldx #$0031
    jsr Mem_Alloc
    stx z:$03
    ldy #$5ECD
    sty z:$05
    lda #$7E
    sta z:$07
    ldy #$51C0
    sty z:$08
    lda #$7E
    sta z:$0A
    ldy #$0000
    lda #$10
    sta z:$01
@tableLoop:
    lda [$05],y
    sta a:$0000,x
    rep #$20
    .a16
    lda [$08],y
    sta a:$0001,x
    sep #$20
    .a8
    inx
    inx
    inx
    iny
    iny
    dec z:$01
    bne @tableLoop
    lda #$00
    sta a:$0000,x
    lda #$00
    xba
    lda #$05
    jsr Dma_AllocRequest
    lda #$02
    sta a:DmaRequest::dmap,x
    lda #$22
    sta a:DmaRequest::bbad,x
    lda #$7F
    sta a:DmaRequest::source+2,x
    php
    sei
    rep #$20
    .a16
    lda z:$03
    sta a:DmaRequest::source,x
    jsr Dma_Submit
    lda #$0005
    jsr Dma_AllocRequest
    lda #$5ECD
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda #$00
    sta a:DmaRequest::dmap,x
    lda #$21
    sta a:DmaRequest::bbad,x
    lda #$7E
    sta a:DmaRequest::source+2,x
    jsr Dma_Submit
    plp
    rep #$20
    .a16
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; Set-up of the second sequence: Spr_Init, View_Init (X=$100, Y=$E0), the gradient,
; sprite graphics, 16 random sprites, the scene sprites; starts tasks 7E:601E and,
; one frame later, 7E:60BE; queues PPU writes to registers $05 (=$09) and $2C (=$15).
AltSeq_Init:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$000C
    tcd
    tcs
    lda #$0B01
    jsr Spr_Init
    lda #$0000
    ldx #$0100
    ldy #$00E0
    jsr View_Init
    jsr AltSeq_StartGradientHdma
    jsr AltSeq_LoadSpriteGraphics
    jsr AltSeq_SpawnStars
    jsr AltSeq_PlaceSceneSprites
    lda #$007E
    ldx #$601E
    jsr Task_Spawn
    ldx #$0001
    jsr Task_WaitMessage
    lda #$007E
    ldx #$60BE
    jsr Task_Spawn
    lda #$0005
    jsr Ppu_BeginWrite
    lda #$0009
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$002C
    jsr Ppu_BeginWrite
    lda #$0015
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    tsc
    clc
    adc #$000C
    tcs
    plp
    pld
    rts

; Raises the brightness (INIDISP shadow) by one every 4 frames up to $0F.
AltSeq_FadeIn:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
@stepLoop:
    ldx #$0004
    jsr Task_WaitMessage
    lda #$00
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    cmp #$0F
    bcs @done
    inc a
    sta a:PpuWriteNode::value,x
    pha
    jsr Ppu_QueueWrite
    pla
    cmp #$0F
    bcc @stepLoop
@done:
    plp
    pld
    rts

; Endless loop, once a frame: puts back the star hidden last frame and hides one of the
; 16 at random (Rng_Below(0) < $10) by setting the high byte of its y (+3); on value
; $10, one time in 8 starts a shooting star (task 7E:6014).
AltSeq_TwinkleStars:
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
    jsr AltSeq_FadeIn
    stz z:$01
    stz z:$02
@frameLoop:
    ldx #$0001
    jsr Task_WaitMessage
    ldx z:$01
    beq @pickStar
    stz a:SprObject::yPos+1,x
    jsr Spr_Update
    stz z:$01
    stz z:$02
@pickStar:
    lda #$00
    jsr Rng_Below
    cmp #$10
    beq @maybeShootingStar
    bcs @frameLoop
    asl a
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(altStarList)
    tay
    sep #$20
    .a8
    ldx a:$0000,y
    stx z:$01
    lda #$01
    sta a:SprObject::yPos+1,x
    jsr Spr_Update
    bra @frameLoop
@maybeShootingStar:
    lda #$08
    jsr Rng_Below
    cmp #$00
    bne @frameLoop
    lda #$7E
    ldx #$6014
    jsr Task_Spawn
    bra @frameLoop
@unreachedExit:
    pla
    pla
    plp
    pld
    rts
