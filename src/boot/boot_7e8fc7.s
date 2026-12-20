; boot/boot_7e8fc7.s
; 7E:8FC7-7E:9FA4
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Dma_AllocRequest, Dma_FreeRequest, Dma_Submit, Dma_Kick, Dma_RunQueue, Dma_ReleaseDone
.export Title_InitTilemapAndPalettes, Pic_CopyTilemapRows, Pic_DecodeMacroblock
.export Pic_ConvertMacroblock

Dma_AllocRequest:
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
    pha
    sep #$20
    .a8
@loc_7E8FDE:
    ldx a:.loword(dmaRequestPool)
    ldy #$0020
@loc_7E8FE4:
    lda a:.loword(ram_7F000F),x
    beq @loc_7E900D
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dey
    bne @loc_7E8FE4
    lda $02,s
    inc a
    beq @loc_7E9006
    jsr Dma_Kick
    ldx #$0001
    jsr Task_WaitMessage
    bra @loc_7E8FDE
@loc_7E9006:
    ldx #$0000
    pla
    pla
    bra @loc_7E9060
@loc_7E900D:
    rep #$20
    .a16
    pla
    sep #$20
    .a8
    sta a:.loword(ram_7F000F),x
    xba
    sta a:.loword(ram_7F000D),x
    phx
    cmp #$00
    beq @loc_7E9034
    cmp #$20
    beq @loc_7E9024
    bcs @loc_7E9034
@loc_7E9024:
    dec a
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(dmaGroups)
    tax
    sep #$20
    .a8
    inc a:.loword(ram_7F0000),x
@loc_7E9034:
    plx
    lda #$00
    xba
    lda a:.loword(ram_7F000F),x
    and #$07
    dec a
    txy
    tax
    lda f:$7E5EB4,x
    sta a:.loword(ram_7F0000),y
    lda f:$7E5EB9,x
    sta a:.loword(ram_7F0009),y
    lda f:$7E5EBE,x
    sta a:.loword(ram_7F0001),y
    tyx
    lda a:.loword(ram_7F000F),x
    cmp #$05
    bne @loc_7E9060
    jsr Dma_AllocHdmaChannel
@loc_7E9060:
    plb
    pla
    pla
    plp
    pld
    rts

Dma_FreeRequest:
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
    cpx #$0000
    beq @loc_7E90D6
    lda a:.loword(ram_7F000D),x
    beq @loc_7E909D
    cmp #$20
    beq @loc_7E9081
    bcs @loc_7E909D
@loc_7E9081:
    dec a
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(dmaGroups)
    tay
    sep #$20
    .a8
    lda a:.loword(ram_7F0000),y
    dec a
    cmp #$01
    beq @loc_7E9098
    bcs @loc_7E909A
@loc_7E9098:
    lda #$00
@loc_7E909A:
    sta a:.loword(ram_7F0000),y
@loc_7E909D:
    lda a:.loword(ram_7F000F),x
    cmp #$05
    bne @loc_7E90D3
    lda a:.loword(ram_7F0009),x
    eor #$FF
    and a:.loword(hdmaEnableShadow)
    sta a:.loword(hdmaEnableShadow)
    lda a:.loword(ram_7F0009),x
    phx
    rep #$20
    .a16
    and #$00FF
    tax
    jsr Util_HighestBit
    and #$0007
    tax
    sep #$20
    .a8
    stz a:.loword(ram_7F0072),x
    plx
    lda a:.loword(ram_7F0009),x
    cmp #$01
    bne @loc_7E90D3
    stz a:.loword(ram_7F007A)
    stz a:.loword(ram_7F007B)
@loc_7E90D3:
    stz a:.loword(ram_7F000F),x
@loc_7E90D6:
    plb
    plp
    pld
    rts

Dma_Submit:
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
    cpx #$0000
    bne @loc_7E90F0
    jmp @loc_7E915E
@loc_7E90F0:
    stx z:$01
    lda a:.loword(ram_7F000F),x
    cmp #$05
    beq @loc_7E9118
    ora #$80
    sta a:.loword(ram_7F000F),x
    php
    sei
    rep #$20
    .a16
    lda a:.loword(dmaQueuedCount)
    asl a
    clc
    adc a:.loword(dmaQueue)
    tax
    lda z:$01
    sta a:.loword(ram_7F0000),x
    sep #$20
    .a8
    inc a:.loword(dmaQueuedCount)
    plp
    bra @loc_7E915E
@loc_7E9118:
    lda a:.loword(ram_7F0009),x
    rep #$20
    .a16
    and #$00FF
    tax
    jsr Util_HighestBit
    asl a
    asl a
    asl a
    asl a
    tax
    ldy z:$01
    lda a:.loword(ram_7F0000),y
    sta f:DMAP0,x
    lda a:.loword(ram_7F0001),y
    sta f:BBAD0,x
    lda a:.loword(ram_7F0004),y
    sta f:A1B0,x
    rep #$20
    lda a:.loword(ram_7F0002),y
    sta f:A1TL0,x
    sep #$20
    .a8
    lda a:.loword(ram_7F0009),y
    ora a:.loword(hdmaEnableShadow)
    sta a:.loword(hdmaEnableShadow)
    lda a:.loword(ram_7F0009),y
    cmp #$01
    bne @loc_7E915E
    sty a:.loword(ram_7F007A)
@loc_7E915E:
    plb
    pla
    pla
    plp
    pld
    rts

Dma_Kick:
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
    php
    sei
    ldx a:.loword(dmaRequestPool)
    beq @loc_7E9188
    lda a:.loword(dmaQueuedCount)
    beq @loc_7E9188
    lda a:.loword(ram_7F0010)
    bne @loc_7E9185
    jsr Dma_LatchQueue
    bra @loc_7E9188
@loc_7E9185:
    jsr Dma_RunQueueNow
@loc_7E9188:
    inc a:.loword(ram_7F008E)
    plp
    dec a:.loword(ram_7F008E)
    plb
    plp
    pld
    rts

; Latches the number of queued DMA requests for the frame (dmaQueuedCount ->
; dmaActiveCount), 8-bit.
Dma_LatchQueue:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:.loword(dmaQueuedCount)
    sta a:.loword(dmaActiveCount)
    plp
    pld
    rts

; Latches the queue and runs it at once (Dma_RunQueue with A = $0107), then frees the
; finished requests.
Dma_RunQueueNow:
    phd
    php
    rep #$30
    .a16
    .i16
    lda a:.loword(dmaQueuedCount)
    sta a:.loword(dmaActiveCount)
    lda #$0107
    jsr Dma_RunQueue
    jsr Dma_ReleaseDone
    plp
    pld
    rts

Dma_RunQueue:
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
    pha
    lda a:.loword(dmaActiveCount)
    bne @loc_7E91D0
    jmp @loc_7E92E4
@loc_7E91D0:
    sep #$20
    .a8
    lda #$00
    sta f:HDMAEN
    rep #$20
    .a16
    lda #$0106
    sec
    sbc $01,s
    sta $01,s
    phd
    lda #$4300
    tcd
    lda a:.loword(dmaActiveCount)
    ldy a:.loword(dmaQueue)
@loc_7E91ED:
    pha
    phy
    ldx a:.loword(ram_7F0000),y
    sep #$20
    .a8
    lda f:SLHV
    lda f:OPVCT
    xba
    lda f:OPVCT
    lsr a
    xba
    ror a
    xba
    ror a
    and #$80
    rep #$20
    .a16
    clc
    adc a:.loword(ram_7F0005),x
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    cmp $07,s
    bcc @loc_7E921D
    ply
    jmp @loc_7E92C4
@loc_7E921D:
    phx
    sep #$20
    .a8
    lda #$00
    sta f:MDMAEN
    lda a:.loword(ram_7F0000),x
    sta z:<DMAP0
    rep #$20
    .a16
    lda a:.loword(ram_7F0001),x
    sta z:<BBAD0
    lda a:.loword(ram_7F0003),x
    sta z:<A1TH0
    lda a:.loword(ram_7F0005),x
    sta z:<DASL0
    plx
    lda #$2100
    tcd
    sep #$20
    .a8
    lda a:.loword(ram_7F0009),x
    sta z:<VMAIN
    lda a:.loword(ram_7F000F),x
    and #$07
    dec a
    beq @loc_7E9279
    dec a
    beq @loc_7E9272
    dec a
    beq @loc_7E9261
    rep #$20
    .a16
    lda a:.loword(ram_7F000A),x
    sta z:<OAMADDL
    sep #$20
    .a8
    bra @loc_7E9282
@loc_7E9261:
    lda a:.loword(ram_7F000A),x
    sta z:<WMADDL
    lda a:.loword(ram_7F000B),x
    sta z:<WMADDM
    lda a:.loword(ram_7F000C),x
    sta z:<WMADDH
    bra @loc_7E9282
@loc_7E9272:
    lda a:.loword(ram_7F000A),x
    sta z:<CGADD
    bra @loc_7E9282
@loc_7E9279:
    rep #$20
    .a16
    lda a:.loword(ram_7F000A),x
    sta z:<VMADDL
    sep #$20
    .a8
@loc_7E9282:
    lda #$01
    sta f:MDMAEN
    nop
    nop
    nop
    nop
    rep #$20
    .a16
    ply
    iny
    iny
    lda #$4300
    tcd
    lda f:HVBJOY
    bit #$0080
    beq @loc_7E92C4
    lda z:<DASL0
    bne @loc_7E92C4
    pla
    dec a
    beq @loc_7E92A9
    jmp @loc_7E91ED
@loc_7E92A9:
    pld
    sep #$20
    .a8
    lda f:HVBJOY
    bit #$80
    bne @loc_7E92D5
    lda a:.loword(ram_7F0010)
    bne @loc_7E92D5
    dec a:.loword(dmaActiveCount)
    lda #$00
    sta f:MDMAEN
    bra @loc_7E92D5
@loc_7E92C4:
    stz z:<DASL0
    pla
    sec
    sbc a:.loword(dmaActiveCount)
    .a16
    eor #$FFFF
    inc a
    sta a:.loword(dmaActiveCount)
    pld
    sep #$20
    .a8
@loc_7E92D5:
    ldx a:.loword(ram_7F007A)
    beq @loc_7E92DD
    jsr Dma_Submit
@loc_7E92DD:
    lda a:.loword(hdmaEnableShadow)
    sta f:HDMAEN
@loc_7E92E4:
    plx
    plb
    plp
    pld
    rts

Dma_ReleaseDone:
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
    lda a:.loword(dmaActiveCount)
    beq @loc_7E9347
    sta z:$01
    ldy a:.loword(dmaQueue)
@loc_7E9303:
    phy
    ldx a:.loword(ram_7F0000),y
    lda a:.loword(ram_7F000F),x
    and #$0008
    beq @loc_7E931B
    ldy a:.loword(ram_7F0002),x
    tyx
    jsr Mem_Free
    ply
    phy
    ldx a:.loword(ram_7F0000),y
@loc_7E931B:
    jsr Dma_FreeRequest
    ply
    iny
    iny
    dec z:$01
    bne @loc_7E9303
    lda a:.loword(dmaActiveCount)
    asl a
    rep #$20
    and #$00FF
    clc
    adc a:.loword(dmaQueue)
    tax
    lda a:.loword(dmaQueuedCount)
    sec
    sbc a:.loword(dmaActiveCount)
    sta a:.loword(dmaQueuedCount)
    asl a
    ldy a:.loword(dmaQueue)
    jsr Util_Copy
    stz a:.loword(dmaActiveCount)
@loc_7E9347:
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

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

; Exit routine of the second sequence's task. RTL.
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

; Places 4 sprite objects (type $0B, list in 7F:007E) from one of three 12-byte sets of
; the table at 7E:5EEE chosen by Rng_Below(3), and shows them (Spr_Update).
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
@loc_7E9398:
    lda #$000B
    jsr Spr_Alloc
    txa
    ldy z:$05
    sta a:.loword(ram_7F0000),y
    iny
    iny
    sty z:$05
    stz a:.loword(ram_7F0000),x
    stz a:.loword(ram_7F0002),x
    stz a:.loword(ram_7F0004),x
    stz a:.loword(ram_7F0006),x
    txy
    ldx z:$03
    sep #$20
    .a8
    lda f:$7E5EEE,x
    clc
    adc #$38
    sta a:.loword(ram_7F0002),y
    inx
    lda f:$7E5EEE,x
    sta a:.loword(ram_7F0004),y
    inx
    lda f:$7E5EEE,x
    and #$3F
    sta a:.loword(ram_7F0006),y
    lda f:$7E5EEE,x
    and #$C0
    sta a:.loword(ram_7F0000),y
    inx
    stx z:$03
    tyx
    jsr Spr_Update
    rep #$20
    .a16
    dec z:$01
    bne @loc_7E9398
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Allocates $2E object tiles and queues the DMA of 7E:5200 ($5C0 bytes) to them, loads a
; palette from 7E:5160 and allocates the two object lists 7F:007C (16) and 7F:007E (4).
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
    sta a:.loword(ram_7F000A),x
    lda #$5200
    sta a:.loword(ram_7F0002),x
    lda #$05C0
    sta a:.loword(ram_7F0005),x
    sep #$20
    .a8
    lda #$7E
    sta a:.loword(ram_7F0004),x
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
; $1C-$1F at random; keeps them in the list at 7F:007C.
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
@loc_7E946D:
    lda #$000B
    jsr Spr_Alloc
    stx z:$03
    lda #$0000
    jsr Rng_Below
    ldx z:$03
    sta a:.loword(ram_7F0004),x
    lda #$0068
    jsr Rng_Below
    clc
    adc #$0038
    ldx z:$03
    sta a:.loword(ram_7F0002),x
    lda #$0004
    jsr Rng_Below
    clc
    adc #$001C
    ldx z:$03
    sta a:.loword(ram_7F0006),x
    stz a:.loword(ram_7F0000),x
    jsr Spr_Update
    lda z:$01
    dec a
    asl a
    clc
    adc a:.loword(altStarList)
    tax
    lda z:$03
    sta a:.loword(ram_7F0000),x
    dec z:$01
    bne @loc_7E946D
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Builds a 16-line HDMA table from the counts at 7E:5ECD and the colours at 7E:51C0
; and starts two HDMA channels: CGDATA from that table (mode 2) and CGADD from 7E:5ECD.
; The result is a per-band background colour.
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
@loc_7E94ED:
    lda [$05],y
    sta a:.loword(ram_7F0000),x
    rep #$20
    .a16
    lda [$08],y
    sta a:.loword(ram_7F0001),x
    sep #$20
    .a8
    inx
    inx
    inx
    iny
    iny
    dec z:$01
    bne @loc_7E94ED
    lda #$00
    sta a:.loword(ram_7F0000),x
    lda #$00
    xba
    lda #$05
    jsr Dma_AllocRequest
    lda #$02
    sta a:.loword(ram_7F0000),x
    lda #$22
    sta a:.loword(ram_7F0001),x
    lda #$7F
    sta a:.loword(ram_7F0004),x
    php
    sei
    rep #$20
    .a16
    lda z:$03
    sta a:.loword(ram_7F0002),x
    jsr Dma_Submit
    lda #$0005
    jsr Dma_AllocRequest
    lda #$5ECD
    sta a:.loword(ram_7F0002),x
    sep #$20
    .a8
    lda #$00
    sta a:.loword(ram_7F0000),x
    lda #$21
    sta a:.loword(ram_7F0001),x
    lda #$7E
    sta a:.loword(ram_7F0004),x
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
    sta a:.loword(ram_7F0002),x
    jsr Ppu_QueueWrite
    lda #$002C
    jsr Ppu_BeginWrite
    lda #$0015
    sta a:.loword(ram_7F0002),x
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
@loc_7E95C6:
    ldx #$0004
    jsr Task_WaitMessage
    lda #$00
    jsr Ppu_BeginWrite
    lda a:.loword(ram_7F0002),x
    cmp #$0F
    bcs @loc_7E95E5
    inc a
    sta a:.loword(ram_7F0002),x
    pha
    jsr Ppu_QueueWrite
    pla
    cmp #$0F
    bcc @loc_7E95C6
@loc_7E95E5:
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
@loc_7E95F8:
    ldx #$0001
    jsr Task_WaitMessage
    ldx z:$01
    beq @loc_7E960C
    stz a:.loword(ram_7F0003),x
    jsr Spr_Update
    stz z:$01
    stz z:$02
@loc_7E960C:
    lda #$00
    jsr Rng_Below
    cmp #$10
    beq @loc_7E9633
    bcs @loc_7E95F8
    asl a
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(altStarList)
    tay
    sep #$20
    .a8
    ldx a:.loword(ram_7F0000),y
    stx z:$01
    lda #$01
    sta a:.loword(ram_7F0003),x
    jsr Spr_Update
    bra @loc_7E95F8
@loc_7E9633:
    lda #$08
    jsr Rng_Below
    cmp #$00
    bne @loc_7E95F8
    lda #$7E
    ldx #$6014
    jsr Task_Spawn
    bra @loc_7E95F8
@unreachedExit:
    pla
    pla
    plp
    pld
    rts

; Picture task set-up: output tile area and tilemap (Pic_InitOutput), Huffman tree
; memory, colour lookup (Pic_InitColours) and the quantisation table.
Pic_BeginDecode:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Pic_InitOutput
    jsr Huff_AllocTree
    jsr Pic_InitColours
    jsr Pic_CopyQuantTable
    plp
    pld
    rts

; Picture task clean-up, the reverse of Pic_BeginDecode.
Pic_EndDecode:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Pic_EndQuantTable
    jsr Pic_FreeColours
    jsr Huff_FreeTree
    jsr Pic_FreeOutput
    plp
    pld
    rts

; Exit routine of the picture task (record 7E:5F12): waits one frame, Pic_EndDecode. RTL.
Pic_TaskExit:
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
    ldx #$0001
    jsr Task_WaitMessage
    jsr Pic_EndDecode
    plb
    plp
    pld
    rtl

; Main of the picture task: builds the Huffman tree from D2:E536, opens the bit stream
; after it, reads the 232-colour palette, builds the nearest-colour lookup and uploads
; the palette, tells its creator (message type 2) and waits for the reply, decodes the
; picture (Pic_Decode), reports again (type 4) and cleans up.
Pic_TaskMain:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0005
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
    jsr Task_GetParentId
    sta z:$03
    jsr Pic_BeginDecode
    ldx #.loword(Gfx_TitlePictureStream)
    lda #^Gfx_TitlePictureStream
    jsr Huff_BuildTree
    sta z:$04
    xba
    and #$00FF
    inc a
    sta z:$01
    asl a
    clc
    adc z:$01
    clc
    adc #.loword(Gfx_TitlePictureStream)
    tay
    lda #^Gfx_TitlePictureStream
    ldx #$0080
    jsr Huff_InitStream
    ldy #$00E8
    jsr Pic_ReadPalette
    jsr Pic_BuildLookup
    jsr Pic_UploadPalette
    jsr Msg_Alloc
    lda #$0002
    sta a:.loword(ram_7F0003),x
    lda z:$03
    jsr Msg_Send
    jsr Msg_Receive
    jsr Msg_Free
    lda z:$03
    ldx #$0080
    jsr Pic_Decode
    jsr Msg_Alloc
    lda #$0004
    sta a:.loword(ram_7F0003),x
    lda z:$03
    jsr Msg_Send
    jsr Msg_Receive
    jsr Msg_Free
    jsr Pic_EndDecode
    plb
    tsc
    clc
    adc #$0005
    tcs
    plp
    pld
    rtl

; In: X = tilemap. Copies $C0 bytes from 7E:5000 into the tilemap, allocates 8
; palettes and loads the last one from 7E:5140. Called by Title_LoadGraphics.
Title_InitTilemapAndPalettes:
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
    ldy #$00C0
    phy
    lda #$7E
    pha
    ldy #$5000
    phy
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
    lda #$08
    sta z:$01
@loc_7E9744:
    lda #$08
    jsr Pal_Alloc
    dec z:$01
    bne @loc_7E9744
    phx
    lda #$7E
    ldy #$5140
    xba
    lda #$87
    jsr Pal_Load
    plx
    jsr Pal_Upload
    plb
    pla
    pla
    plp
    pld
    rts

; In: X = address in bank $7F. Copies the $100 bytes at 7E:50C0 there (the bottom rows of
; the picture's tilemap).
Pic_CopyTilemapRows:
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
    ldy #$0100
    phy
    lda #$7E
    pha
    ldy #$50C0
    phy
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
    plb
    pla
    pla
    plp
    pld
    rts

; Positions the group's 9 sprite objects: frame (local $01) selects a 9-entry list of
; 2-byte pieces at 7E:5F26 (6-bit x/y offset plus flip bits) added to the group's x/y.
Flyer_PlaceObjects:
    php
    rep #$20
    .a16
    lda z:$01
    and #$00FF
    asl a
    tax
    lda f:$7E5F26,x
    tay
    .i16
    ldx #$0000
    lda #$0009
    sta z:$20
@loc_7E97AA:
    stx z:$22
    lda z:$0C,x
    tyx
    tay
    lda f:$7E5F26,x
    and #$003F
    clc
    adc z:$07
    sta a:.loword(ram_7F0002),y
    sep #$20
    .a8
    lda f:$7E5F26,x
    inx
    eor f:$7E5F26,x
    eor z:$00
    and #$C0
    sta a:.loword(ram_7F0000),y
    rep #$20
    .a16
    lda f:$7E5F26,x
    inx
    and #$003F
    clc
    adc z:$0A
    sta a:.loword(ram_7F0004),y
    phx
    tyx
    jsr Spr_Update
    ply
    ldx z:$22
    inx
    inx
    dec z:$20
    bne @loc_7E97AA
    plp
    rts

; Frees the group's 9 sprite objects (locals $0C-$1D).
Flyer_FreeObjects:
    php
    sep #$20
    .a8
    .i16
    ldy #$0000
    lda #$09
    sta z:$01
@loc_7E97F9:
    phy
    ldx z:$0C,y
    jsr Spr_Free
    ply
    iny
    iny
    dec z:$01
    bne @loc_7E97F9
    plp
    rts

; Creates the 9 sprite objects of a group (type 1) and starts it below the screen
; (y $100, x $20-$5F) with a random velocity: x -0.5..0, y -4..-2 pixels per frame
; (8.8 fixed point in locals $02-$05).
Flyer_Init:
    php
    sep #$20
    .a8
    .i16
    ldy #$0012
    lda #$09
    sta z:$20
    lda #$F3
    sta z:$22
@loc_7E9816:
    phy
    lda #$01
    jsr Spr_Alloc
    lda z:$22
    dec a
    sta a:.loword(ram_7F0006),x
    cmp #$F0
    bne @loc_7E9828
    lda #$C0
@loc_7E9828:
    sta z:$22
    lda #$07
    sta a:.loword(ram_7F0001),x
    ply
    dey
    dey
    stx z:$0C,y
    dec z:$20
    bne @loc_7E9816
    stz z:$06
    stz z:$09
    stz z:$00
    stz z:$01
    lda #$80
    jsr Rng_Below
    ora #$80
    sta z:$02
    lda #$FF
    sta z:$03
    lda #$00
    jsr Rng_Below
    sta z:$04
    lda #$02
    jsr Rng_Below
    clc
    adc #$FC
    sta z:$05
    lda #$40
    jsr Rng_Below
    rep #$20
    .a16
    and #$00FF
    clc
    adc #$0020
    sta z:$07
    lda #$0100
    sta z:$0A
    plp
    rts

; Moves the group by its velocity (24-bit positions in locals $06-$0B) and places it.
Flyer_Move:
    php
    sep #$20
    .a8
    jsr Flyer_PlaceObjects
    lda z:$02
    clc
    adc z:$06
    sta z:$06
    lda z:$03
    adc z:$07
    sta z:$07
    lda z:$03
    and #$80
    beq @loc_7E9890
    lda #$FF
@loc_7E9890:
    adc z:$08
    sta z:$08
    lda z:$04
    clc
    adc z:$09
    sta z:$09
    lda z:$05
    adc z:$0A
    sta z:$0A
    lda z:$05
    and #$80
    beq @loc_7E98A9
    lda #$FF
@loc_7E98A9:
    adc z:$0B
    sta z:$0B
    plp
    rts

; Main of task record 7E:5F1C (ten at a time from Title_StartFlyers): waits a random
; number of frames, creates a 9-piece sprite group and moves it up every other frame,
; stepping its frame 0-9 every 4 moves, until it is above the screen; then frees it and
; tells its creator.
Flyer_TaskMain:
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
    jsr Task_SetDirectPage
    lda #$0000
    jsr Rng_Below
    tax
    jsr Task_WaitMessage
    jsr Flyer_Init
    stz z:$1E
@loc_7E98CE:
    jsr Flyer_Move
    ldx #$0002
    jsr Task_WaitMessage
    lda z:$1E
    inc a
    sta z:$1E
    and #$0003
    bne @loc_7E98F0
    sep #$20
    .a8
    lda z:$01
    inc a
    cmp #$0A
    bcc @loc_7E98EC
    lda #$00
@loc_7E98EC:
    sta z:$01
    rep #$20
    .a16
@loc_7E98F0:
    lda z:$0A
    clc
    adc #$0028
    and #$8000
    beq @loc_7E98CE
    jsr Flyer_FreeObjects
    jsr Task_GetParentId
    pha
    jsr Msg_Alloc
    pla
    jsr Msg_Send
    plb
    plp
    pld
    rtl

; Exit routine of task 7E:5F1C: frees the sprite group. RTL.
Flyer_TaskExit:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Task_SetDirectPage
    jsr Flyer_FreeObjects
    plp
    pld
    rtl

; Copies the 64-byte quantisation table from 7E:5FCA to 00:1D00 (decoder DB = 0) and
; clears 00:1D40.
Pic_CopyQuantTable:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    ldx #$0040
    phx
    lda #$7E
    pha
    ldx #$5FCA
    phx
    lda #$00
    pha
    ldx #$1D00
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
    stz a:ram_7E1D40
    plb
    plp
    pld
    rts

; Pushes the data bank, sets it to 0 and pulls the old one again: no net effect.
Pic_EndQuantTable:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    plb
    plp
    pld
    rts

; In: A = previous DC value, X = bit stream, D = 64-byte block. Reads 64 values with
; Huff_ReadValue in zigzag order into the block; the first is added to A (DC delta).
Pic_ReadCoefficients:
    sta z:$00
    jsr Huff_ReadValue
    clc
    adc z:$00
    sta z:$00
    jsr Huff_ReadValue
    sta z:$02
    jsr Huff_ReadValue
    sta z:$10
    jsr Huff_ReadValue
    sta z:$20
    jsr Huff_ReadValue
    sta z:$12
    jsr Huff_ReadValue
    sta z:$04
    jsr Huff_ReadValue
    sta z:$06
    jsr Huff_ReadValue
    sta z:$14
    jsr Huff_ReadValue
    sta z:$22
    jsr Huff_ReadValue
    sta z:$30
    jsr Huff_ReadValue
    sta z:$40
    jsr Huff_ReadValue
    sta z:$32
    jsr Huff_ReadValue
    sta z:$24
    jsr Huff_ReadValue
    sta z:$16
    jsr Huff_ReadValue
    sta z:$08
    jsr Huff_ReadValue
    sta z:$0A
    jsr Huff_ReadValue
    sta z:$18
    jsr Huff_ReadValue
    sta z:$26
    jsr Huff_ReadValue
    sta z:$34
    jsr Huff_ReadValue
    sta z:$42
    jsr Huff_ReadValue
    sta z:$50
    jsr Huff_ReadValue
    sta z:$60
    jsr Huff_ReadValue
    sta z:$52
    jsr Huff_ReadValue
    sta z:$44
    jsr Huff_ReadValue
    sta z:$36
    jsr Huff_ReadValue
    sta z:$28
    jsr Huff_ReadValue
    sta z:$1A
    jsr Huff_ReadValue
    sta z:$0C
    jsr Huff_ReadValue
    sta z:$0E
    jsr Huff_ReadValue
    sta z:$1C
    jsr Huff_ReadValue
    sta z:$2A
    jsr Huff_ReadValue
    sta z:$38
    jsr Huff_ReadValue
    sta z:$46
    jsr Huff_ReadValue
    sta z:$54
    jsr Huff_ReadValue
    sta z:$62
    jsr Huff_ReadValue
    sta z:$70
    jsr Huff_ReadValue
    sta z:$72
    jsr Huff_ReadValue
    sta z:$64
    jsr Huff_ReadValue
    sta z:$56
    jsr Huff_ReadValue
    sta z:$48
    jsr Huff_ReadValue
    sta z:$3A
    jsr Huff_ReadValue
    sta z:$2C
    jsr Huff_ReadValue
    sta z:$1E
    jsr Huff_ReadValue
    sta z:$2E
    jsr Huff_ReadValue
    sta z:$3C
    jsr Huff_ReadValue
    sta z:$4A
    jsr Huff_ReadValue
    sta z:$58
    jsr Huff_ReadValue
    sta z:$66
    jsr Huff_ReadValue
    sta z:$74
    jsr Huff_ReadValue
    sta z:$76
    jsr Huff_ReadValue
    sta z:$68
    jsr Huff_ReadValue
    sta z:$5A
    jsr Huff_ReadValue
    sta z:$4C
    jsr Huff_ReadValue
    sta z:$3E
    jsr Huff_ReadValue
    sta z:$4E
    jsr Huff_ReadValue
    sta z:$5C
    jsr Huff_ReadValue
    sta z:$6A
    jsr Huff_ReadValue
    sta z:$78
    jsr Huff_ReadValue
    sta z:$7A
    jsr Huff_ReadValue
    sta z:$6C
    jsr Huff_ReadValue
    sta z:$5E
    jsr Huff_ReadValue
    sta z:$6E
    jsr Huff_ReadValue
    sta z:$7C
    jsr Huff_ReadValue
    sta z:$7E
    lda z:$00
    rts

; Multiplies every value of the block (D) by the quantisation table byte at its position.
Pic_Dequantise:
    phd
    tdc
    sec
    .a16
    sbc #$2100
    tax
    .i16
    ldy #$1D00
    lda #$2100
    tcd
    sep #$20
    .a8
@loc_7E9AB4:
    lda a:ram_7E0000,y
    beq @loc_7E9AD2
    iny
    sta z:<M7A
    lda #$00
    sta z:<M7A
    lda z:<INIDISP,x
    sta z:<M7B
    sta z:<M7B
    lda z:<MPYL
    sta z:<INIDISP,x
    inx
    lda z:<MPYM
    sta z:<INIDISP,x
    inx
    bra @loc_7E9AB4
@loc_7E9AD2:
    pld
    rts

; 8x8 inverse Walsh-Hadamard transform of the block at D, in place.
Pic_InverseTransform:
    rep #$20
    .a16
    .i16
    ldx #$0000
@loc_7E9AD9:
    lda z:$00
    clc
    adc z:$10
    clc
    adc z:$20
    clc
    adc z:$30
    clc
    adc z:$40
    clc
    adc z:$50
    clc
    adc z:$60
    clc
    adc z:$70
    sta z:$80,x
    lda z:$00
    clc
    adc z:$10
    clc
    adc z:$20
    clc
    adc z:$30
    sec
    sbc z:$40
    sec
    sbc z:$50
    sec
    sbc z:$60
    sec
    sbc z:$70
    sta z:$82,x
    lda z:$00
    clc
    adc z:$10
    sec
    sbc z:$20
    sec
    sbc z:$30
    sec
    sbc z:$40
    sec
    sbc z:$50
    clc
    adc z:$60
    clc
    adc z:$70
    sta z:$84,x
    lda z:$00
    clc
    adc z:$10
    sec
    sbc z:$20
    sec
    sbc z:$30
    clc
    adc z:$40
    clc
    adc z:$50
    sec
    sbc z:$60
    sec
    sbc z:$70
    sta z:$86,x
    lda z:$00
    sec
    sbc z:$10
    sec
    sbc z:$20
    clc
    adc z:$30
    clc
    adc z:$40
    sec
    sbc z:$50
    sec
    sbc z:$60
    clc
    adc z:$70
    sta z:$88,x
    lda z:$00
    sec
    sbc z:$10
    sec
    sbc z:$20
    clc
    adc z:$30
    sec
    sbc z:$40
    clc
    adc z:$50
    clc
    adc z:$60
    sec
    sbc z:$70
    sta z:$8A,x
    lda z:$00
    sec
    sbc z:$10
    clc
    adc z:$20
    sec
    sbc z:$30
    sec
    sbc z:$40
    clc
    adc z:$50
    sec
    sbc z:$60
    clc
    adc z:$70
    sta z:$8C,x
    lda z:$00
    sec
    sbc z:$10
    clc
    adc z:$20
    sec
    sbc z:$30
    clc
    adc z:$40
    sec
    sbc z:$50
    clc
    adc z:$60
    sec
    sbc z:$70
    sta z:$8E,x
    txa
    clc
    adc #$000E
    tax
    tdc
    inc a
    inc a
    tcd
    and #$000F
    beq @loc_7E9BB3
    jmp @loc_7E9AD9
@loc_7E9BB3:
    tdc
    and #$FF00
    tcd
    ldx #$0000
@loc_7E9BBB:
    lda #$0004
    clc
    adc z:$80
    clc
    adc z:$90
    clc
    adc z:$A0
    clc
    adc z:$B0
    clc
    adc z:$C0
    clc
    adc z:$D0
    clc
    adc z:$E0
    clc
    adc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @loc_7E9BE1
    ora #$F000
@loc_7E9BE1:
    sta z:$00,x
    lda #$0004
    clc
    adc z:$80
    clc
    adc z:$90
    clc
    adc z:$A0
    clc
    adc z:$B0
    sec
    sbc z:$C0
    sec
    sbc z:$D0
    sec
    sbc z:$E0
    sec
    sbc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @loc_7E9C09
    ora #$F000
@loc_7E9C09:
    sta z:$02,x
    lda #$0004
    clc
    adc z:$80
    clc
    adc z:$90
    sec
    sbc z:$A0
    sec
    sbc z:$B0
    sec
    sbc z:$C0
    sec
    sbc z:$D0
    clc
    adc z:$E0
    clc
    adc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @loc_7E9C31
    ora #$F000
@loc_7E9C31:
    sta z:$04,x
    lda #$0004
    clc
    adc z:$80
    clc
    adc z:$90
    sec
    sbc z:$A0
    sec
    sbc z:$B0
    clc
    adc z:$C0
    clc
    adc z:$D0
    sec
    sbc z:$E0
    sec
    sbc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @loc_7E9C59
    ora #$F000
@loc_7E9C59:
    sta z:$06,x
    lda #$0004
    clc
    adc z:$80
    sec
    sbc z:$90
    sec
    sbc z:$A0
    clc
    adc z:$B0
    clc
    adc z:$C0
    sec
    sbc z:$D0
    sec
    sbc z:$E0
    clc
    adc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @loc_7E9C81
    ora #$F000
@loc_7E9C81:
    sta z:$08,x
    lda #$0004
    clc
    adc z:$80
    sec
    sbc z:$90
    sec
    sbc z:$A0
    clc
    adc z:$B0
    sec
    sbc z:$C0
    clc
    adc z:$D0
    clc
    adc z:$E0
    sec
    sbc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @loc_7E9CA9
    ora #$F000
@loc_7E9CA9:
    sta z:$0A,x
    lda #$0004
    clc
    adc z:$80
    sec
    sbc z:$90
    clc
    adc z:$A0
    sec
    sbc z:$B0
    sec
    sbc z:$C0
    clc
    adc z:$D0
    sec
    sbc z:$E0
    clc
    adc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @loc_7E9CD1
    ora #$F000
@loc_7E9CD1:
    sta z:$0C,x
    lda #$0004
    clc
    adc z:$80
    sec
    sbc z:$90
    clc
    adc z:$A0
    sec
    sbc z:$B0
    clc
    adc z:$C0
    sec
    sbc z:$D0
    clc
    adc z:$E0
    sec
    sbc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @loc_7E9CF9
    ora #$F000
@loc_7E9CF9:
    sta z:$0E,x
    txa
    clc
    adc #$000E
    tax
    tdc
    inc a
    inc a
    tcd
    and #$000F
    beq @loc_7E9D0D
    jmp @loc_7E9BBB
@loc_7E9D0D:
    rts

; In: X = previous DC value, D = block. Reads, dequantises and transforms one block.
; Out: X = the block's DC value (the next block's base).
Pic_DecodeBlock:
    txa
    ldx a:ram_7E0116
    jsr Pic_ReadCoefficients
    pha
    jsr Pic_Dequantise
    jsr Pic_InverseTransform
    plx
    rts

; In: X = 64 pixels of 4 bytes. Maps every pixel to a palette index (Pic_MapColour),
; turns the 8x8 indices into 8bpp tile planes and uploads them (Pic_UploadBlockTiles).
Pic_EmitBlockTiles:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    sep #$20
    .a8
    stx z:$02
    txy
    lda #$40
    sta z:$01
@loc_7E9D32:
    phx
    phy
    jsr Pic_MapColour
    ply
    plx
    sta a:ram_7E0000,y
    clc
    rep #$20
    .a16
    txa
    adc #$0004
    tax
    sep #$20
    .a8
    iny
    dec z:$01
    bne @loc_7E9D32
    ldx z:$02
    txy
    lda #$08
    sta z:$09
@loc_7E9D52:
    stx z:$04
    sty z:$06
    lda #$04
    sta z:$08
@loc_7E9D5A:
    ldx z:$04
    lda #$08
    sta z:$0A
@loc_7E9D60:
    lsr a:ram_7E0000,x
    rol a
    inx
    dec z:$0A
    bne @loc_7E9D60
    sta a:layer1PixelWidth,y
    iny
    ldx z:$04
    lda #$08
    sta z:$0A
@loc_7E9D73:
    lsr a:ram_7E0000,x
    rol a
    inx
    dec z:$0A
    bne @loc_7E9D73
    sta a:layer1PixelWidth,y
    clc
    rep #$20
    .a16
    tya
    adc #$000F
    tay
    sep #$20
    .a8
    dec z:$08
    bne @loc_7E9D5A
    rep #$20
    .a16
    lda z:$04
    clc
    adc #$0008
    tax
    ldy z:$06
    iny
    iny
    sep #$20
    .a8
    dec z:$09
    bne @loc_7E9D52
    lda z:$02
    clc
    adc #$C0
    tax
    lda #$00
    jsr Pic_UploadBlockTiles
    rep #$20
    .a16
    tsc
    clc
    adc #$000B
    tcs
    plp
    pld
    rts

; Decodes one macroblock: four luminance blocks into 00:1600-19FF (DC chain in 00:0110)
; and two colour blocks into 00:1A00 and 00:1B00 (DC chains in 00:0112, 00:0114).
Pic_DecodeMacroblock:
    phd
    .a16
    lda #$1600
    tcd
    ldx a:ram_7E0110
    jsr Pic_DecodeBlock
    lda #$1700
    tcd
    jsr Pic_DecodeBlock
    lda #$1800
    tcd
    jsr Pic_DecodeBlock
    lda #$1900
    tcd
    jsr Pic_DecodeBlock
    stx a:ram_7E0110
    lda #$1A00
    tcd
    ldx a:ram_7E0112
    jsr Pic_DecodeBlock
    stx a:ram_7E0112
    lda #$1B00
    tcd
    ldx a:ram_7E0114
    jsr Pic_DecodeBlock
    stx a:ram_7E0114
    pld
    rts

; Turns the two colour blocks into per-pixel red/green/blue offsets.
Pic_ComputeColourOffsets:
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
    ldy #$0000
    tyx
    lda #$0040
    sta z:$01
@loc_7E9E09:
    lda a:ram_7E1B00,x
    lsr a
    sta a:ram_7E1C00,y
    lsr a
    sta z:$03
    lda a:ram_7E1A00,x
    lsr a
    lsr a
    lsr a
    clc
    adc z:$03
    eor #$FFFF
    inc a
    sta a:ram_7E1C01,y
    lda a:ram_7E1A00,x
    lsr a
    sta a:ram_7E1C02,y
    inx
    inx
    iny
    iny
    iny
    iny
    dec z:$01
    bne @loc_7E9E09
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; In: X = luminance block, Y = output. Adds the colour offsets to luminance / 4 and
; clamps to 6-bit components, then emits the 8x8 tile (Pic_EmitBlockTiles).
Pic_ConvertBlockPixels:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    sep #$20
    .a8
    stx z:$06
    sty z:$08
    ldy #$0100
    lda z:$08
    clc
    adc #$70
    sta z:$08
    lda #$04
    sta z:$01
@loc_7E9E5C:
    lda #$02
    sta z:$02
@loc_7E9E60:
    lda #$04
    sta z:$03
@loc_7E9E64:
    lda #$02
    sta z:$04
@loc_7E9E68:
    rep #$20
    .a16
    lda a:ram_7E007E,x
    dex
    dex
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:$0A
    stz z:$0B
    lda #$03
    sta z:$05
    dec z:$08
    dey
@loc_7E9E7E:
    dec z:$08
    lda ($08)
    clc
    adc z:$0A
    dey
    sta ($06),y
    bit #$80
    beq @loc_7E9E98
    cmp z:$0B
    bmi @loc_7E9E94
    bvc @loc_7E9E98
    bra @loc_7E9E96
@loc_7E9E94:
    bvs @loc_7E9E98
@loc_7E9E96:
    sta z:$0B
@loc_7E9E98:
    cmp #$3F
    beq @loc_7E9EB2
    bmi @loc_7E9EA2
    bvs @loc_7E9EB2
    bra @loc_7E9EA4
@loc_7E9EA2:
    bvc @loc_7E9EB2
@loc_7E9EA4:
    cmp z:$0B
    beq @loc_7E9EB2
    bmi @loc_7E9EAE
    bvs @loc_7E9EB2
    bra @loc_7E9EB0
@loc_7E9EAE:
    bvc @loc_7E9EB2
@loc_7E9EB0:
    sta z:$0B
@loc_7E9EB2:
    dec z:$05
    bne @loc_7E9E7E
    iny
    iny
    iny
    lda #$03
    sta z:$05
    lda z:$0B
    beq @loc_7E9F28
    cmp #$3F
    bmi @loc_7E9EC9
    bvs @loc_7E9EFE
    bra @loc_7E9ECB
@loc_7E9EC9:
    bvc @loc_7E9EFE
@loc_7E9ECB:
    sec
    sbc #$3F
    sta z:$0B
@loc_7E9ED0:
    dey
    lda ($06),y
    cmp #$3F
    beq @loc_7E9EE4
    bmi @loc_7E9EDD
    bvs @loc_7E9EE4
    bra @loc_7E9EDF
@loc_7E9EDD:
    bvc @loc_7E9EE4
@loc_7E9EDF:
    sec
    sbc z:$0B
    bra @loc_7E9EF5
@loc_7E9EE4:
    clc
    adc z:$0B
    cmp #$3F
    beq @loc_7E9EF5
    bmi @loc_7E9EF1
    bvs @loc_7E9EF5
    bra @loc_7E9EF3
@loc_7E9EF1:
    bvc @loc_7E9EF5
@loc_7E9EF3:
    lda #$3F
@loc_7E9EF5:
    lsr a
    sta ($06),y
    dec z:$05
    bne @loc_7E9ED0
    bra @loc_7E9F32
@loc_7E9EFE:
    dey
    lda ($06),y
    cmp #$00
    bmi @loc_7E9F09
    bvc @loc_7E9F10
    bra @loc_7E9F0B
@loc_7E9F09:
    bvs @loc_7E9F10
@loc_7E9F0B:
    sec
    sbc z:$0B
    bra @loc_7E9F1F
@loc_7E9F10:
    clc
    adc z:$0B
    cmp #$00
    bmi @loc_7E9F1B
    bvc @loc_7E9F1F
    bra @loc_7E9F1D
@loc_7E9F1B:
    bvs @loc_7E9F1F
@loc_7E9F1D:
    lda #$00
@loc_7E9F1F:
    lsr a
    sta ($06),y
    dec z:$05
    bne @loc_7E9EFE
    bra @loc_7E9F32
@loc_7E9F28:
    dey
    lda ($06),y
    lsr a
    sta ($06),y
    dec z:$05
    bne @loc_7E9F28
@loc_7E9F32:
    lda z:$08
    clc
    adc #$04
    sta z:$08
    dec z:$04
    beq @loc_7E9F40
    jmp @loc_7E9E68
@loc_7E9F40:
    sec
    sbc #$04
    sta z:$08
    dec z:$03
    beq @loc_7E9F4C
    jmp @loc_7E9E64
@loc_7E9F4C:
    clc
    adc #$10
    sta z:$08
    dec z:$02
    beq @loc_7E9F58
    jmp @loc_7E9E60
@loc_7E9F58:
    sec
    sbc #$20
    sta z:$08
    dec z:$01
    beq @loc_7E9F64
    jmp @loc_7E9E5C
@loc_7E9F64:
    ldx z:$06
    jsr Pic_EmitBlockTiles
    rep #$20
    .a16
    tsc
    clc
    adc #$000B
    tcs
    plp
    pld
    rts

; Converts the decoded macroblock to pixels: colour offsets, then the four luminance
; blocks into the 16x16 pixel buffer at 00:1C00.
Pic_ConvertMacroblock:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Pic_ComputeColourOffsets
    ldx #$1600
    ldy #$1C00
    jsr Pic_ConvertBlockPixels
    ldx #$1700
    ldy #$1C80
    jsr Pic_ConvertBlockPixels
    ldx #$1800
    ldy #$1C90
    jsr Pic_ConvertBlockPixels
    ldx #$1900
    ldy #$1C10
    jsr Pic_ConvertBlockPixels
    plp
    pld
    rts
