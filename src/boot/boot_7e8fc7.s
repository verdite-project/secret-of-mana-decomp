; boot/boot_7e8fc7.s
; 7E:8FC7-7E:9FA4
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Dma_AllocRequest, Dma_FreeRequest, Dma_Submit, Dma_Kick, Dma_RunQueue, Dma_ReleaseDone
.export sub_7E9716, sub_7E9763, sub_7E9DB6, sub_7E9F74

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
    ldx a:$0064
    ldy #$0020
@loc_7E8FE4:
    lda a:$000F,x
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
    sta a:$000F,x
    xba
    sta a:$000D,x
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
    adc a:$0068
    tax
    sep #$20
    .a8
    inc a:$0000,x
@loc_7E9034:
    plx
    lda #$00
    xba
    lda a:$000F,x
    and #$07
    dec a
    txy
    tax
    lda f:effectTileBuffer+16052,x
    sta a:$0000,y
    lda f:effectTileBuffer+16057,x
    sta a:$0009,y
    lda f:effectTileBuffer+16062,x
    sta a:$0001,y
    tyx
    lda a:$000F,x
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
    lda a:$000D,x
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
    adc a:$0068
    tay
    sep #$20
    .a8
    lda a:$0000,y
    dec a
    cmp #$01
    beq @loc_7E9098
    bcs @loc_7E909A
@loc_7E9098:
    lda #$00
@loc_7E909A:
    sta a:$0000,y
@loc_7E909D:
    lda a:$000F,x
    cmp #$05
    bne @loc_7E90D3
    lda a:$0009,x
    eor #$FF
    and a:$0070
    sta a:$0070
    lda a:$0009,x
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
    stz a:$0072,x
    plx
    lda a:$0009,x
    cmp #$01
    bne @loc_7E90D3
    stz a:$007A
    stz a:$007B
@loc_7E90D3:
    stz a:$000F,x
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
    lda a:$000F,x
    cmp #$05
    beq @loc_7E9118
    ora #$80
    sta a:$000F,x
    php
    sei
    rep #$20
    .a16
    lda a:row1LengthA
    asl a
    clc
    adc a:$0066
    tax
    lda z:$01
    sta a:$0000,x
    sep #$20
    .a8
    inc a:row1LengthA
    plp
    bra @loc_7E915E
@loc_7E9118:
    lda a:$0009,x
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
    lda a:$0000,y
    sta f:DMAP0,x
    lda a:$0001,y
    sta f:BBAD0,x
    lda a:$0004,y
    sta f:A1B0,x
    rep #$20
    lda a:$0002,y
    sta f:A1TL0,x
    sep #$20
    .a8
    lda a:$0009,y
    ora a:$0070
    sta a:$0070
    lda a:$0009,y
    cmp #$01
    bne @loc_7E915E
    sty a:$007A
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
    ldx a:$0064
    beq @loc_7E9188
    lda a:row1LengthA
    beq @loc_7E9188
    lda a:$0010
    bne @loc_7E9185
    jsr sub_7E9193
    bra @loc_7E9188
@loc_7E9185:
    jsr sub_7E91A2
@loc_7E9188:
    inc a:drawnY2
    plp
    dec a:drawnY2
    plb
    plp
    pld
    rts

sub_7E9193:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:row1LengthA
    sta a:row2LengthA
    plp
    pld
    rts

sub_7E91A2:
    phd
    php
    rep #$30
    .a16
    .i16
    lda a:row1LengthA
    sta a:row2LengthA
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
    lda a:row2LengthA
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
    lda a:row2LengthA
    ldy a:$0066
@loc_7E91ED:
    pha
    phy
    ldx a:$0000,y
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
    adc a:$0005,x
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
    lda a:$0000,x
    sta z:$00
    rep #$20
    .a16
    lda a:$0001,x
    sta z:$01
    lda a:$0003,x
    sta z:$03
    lda a:$0005,x
    sta z:$05
    plx
    lda #$2100
    tcd
    sep #$20
    .a8
    lda a:$0009,x
    sta z:$15
    lda a:$000F,x
    and #$07
    dec a
    beq @loc_7E9279
    dec a
    beq @loc_7E9272
    dec a
    beq @loc_7E9261
    rep #$20
    .a16
    lda a:$000A,x
    sta z:$02
    sep #$20
    .a8
    bra @loc_7E9282
@loc_7E9261:
    lda a:$000A,x
    sta z:$81
    lda a:$000B,x
    sta z:$82
    lda a:$000C,x
    sta z:$83
    bra @loc_7E9282
@loc_7E9272:
    lda a:$000A,x
    sta z:$21
    bra @loc_7E9282
@loc_7E9279:
    rep #$20
    .a16
    lda a:$000A,x
    sta z:$16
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
    lda z:$05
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
    lda a:$0010
    bne @loc_7E92D5
    dec a:row2LengthA
    lda #$00
    sta f:MDMAEN
    bra @loc_7E92D5
@loc_7E92C4:
    stz z:$05
    pla
    sec
    sbc a:row2LengthA
    .a16
    eor #$FFFF
    inc a
    sta a:row2LengthA
    pld
    sep #$20
    .a8
@loc_7E92D5:
    ldx a:$007A
    beq @loc_7E92DD
    jsr Dma_Submit
@loc_7E92DD:
    lda a:$0070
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
    lda a:row2LengthA
    beq @loc_7E9347
    sta z:$01
    ldy a:$0066
@loc_7E9303:
    phy
    ldx a:$0000,y
    lda a:$000F,x
    and #$0008
    beq @loc_7E931B
    ldy a:$0002,x
    tyx
    jsr Mem_Free
    ply
    phy
    ldx a:$0000,y
@loc_7E931B:
    jsr Dma_FreeRequest
    ply
    iny
    iny
    dec z:$01
    bne @loc_7E9303
    lda a:row2LengthA
    asl a
    rep #$20
    and #$00FF
    clc
    adc a:$0066
    tax
    lda a:row1LengthA
    sec
    sbc a:row2LengthA
    sta a:row1LengthA
    asl a
    ldy a:$0066
    jsr Util_Copy
    stz a:row2LengthA
@loc_7E9347:
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_7E934F:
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
    jsr sub_7E9558
    jsr sub_7E95E8
    plb
    plp
    pld
    rtl

sub_7E9364:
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

sub_7E9373:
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
    lda a:$007E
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
    jsr sub_7EB6D0
    txa
    ldy z:$05
    sta a:$0000,y
    iny
    iny
    sty z:$05
    stz a:$0000,x
    stz a:$0002,x
    stz a:$0004,x
    stz a:$0006,x
    txy
    ldx z:$03
    sep #$20
    .a8
    lda f:effectTileBuffer+16110,x
    clc
    adc #$38
    sta a:$0002,y
    inx
    lda f:effectTileBuffer+16110,x
    sta a:$0004,y
    inx
    lda f:effectTileBuffer+16110,x
    and #$3F
    sta a:$0006,y
    lda f:effectTileBuffer+16110,x
    and #$C0
    sta a:$0000,y
    inx
    stx z:$03
    tyx
    jsr sub_7EB7B9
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

sub_7E93F4:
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
    jsr sub_7E809B
    stx z:$03
    lda #$0001
    jsr Dma_AllocRequest
    lda z:$03
    sta a:$000A,x
    lda #$5200
    sta a:$0002,x
    lda #$05C0
    sta a:$0005,x
    sep #$20
    .a8
    lda #$7E
    sta a:$0004,x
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
    stx a:oamIndex
    ldx #$0008
    lda #$00
    jsr Mem_AllocFilled
    stx a:$007E
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_7E945D:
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
    jsr sub_7EB6D0
    stx z:$03
    lda #$0000
    jsr Rng_Below
    ldx z:$03
    sta a:$0004,x
    lda #$0068
    jsr Rng_Below
    clc
    adc #$0038
    ldx z:$03
    sta a:$0002,x
    lda #$0004
    jsr Rng_Below
    clc
    adc #$001C
    ldx z:$03
    sta a:$0006,x
    stz a:$0000,x
    jsr sub_7EB7B9
    lda z:$01
    dec a
    asl a
    clc
    adc a:oamIndex
    tax
    lda z:$03
    sta a:$0000,x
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

sub_7E94BF:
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
    bne @loc_7E94ED
    lda #$00
    sta a:$0000,x
    lda #$00
    xba
    lda #$05
    jsr Dma_AllocRequest
    lda #$02
    sta a:$0000,x
    lda #$22
    sta a:$0001,x
    lda #$7F
    sta a:$0004,x
    php
    sei
    rep #$20
    .a16
    lda z:$03
    sta a:$0002,x
    jsr Dma_Submit
    lda #$0005
    jsr Dma_AllocRequest
    lda #$5ECD
    sta a:$0002,x
    sep #$20
    .a8
    lda #$00
    sta a:$0000,x
    lda #$21
    sta a:$0001,x
    lda #$7E
    sta a:$0004,x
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

sub_7E9558:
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
    jsr sub_7E87DF
    jsr sub_7E94BF
    jsr sub_7E93F4
    jsr sub_7E945D
    jsr sub_7E9373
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
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda #$002C
    jsr Ppu_BeginWrite
    lda #$0015
    sta a:$0002,x
    jsr Ppu_QueueWrite
    tsc
    clc
    adc #$000C
    tcs
    plp
    pld
    rts

sub_7E95C0:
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
    lda a:$0002,x
    cmp #$0F
    bcs @loc_7E95E5
    inc a
    sta a:$0002,x
    pha
    jsr Ppu_QueueWrite
    pla
    cmp #$0F
    bcc @loc_7E95C6
@loc_7E95E5:
    plp
    pld
    rts

sub_7E95E8:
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
    jsr sub_7E95C0
    stz z:$01
    stz z:$02
@loc_7E95F8:
    ldx #$0001
    jsr Task_WaitMessage
    ldx z:$01
    beq @loc_7E960C
    stz a:$0003,x
    jsr sub_7EB7B9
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
    adc a:oamIndex
    tay
    sep #$20
    .a8
    ldx a:$0000,y
    stx z:$01
    lda #$01
    sta a:$0003,x
    jsr sub_7EB7B9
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

sub_7E9646:
    pla
    pla
    plp
    pld
    rts

sub_7E964B:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr sub_7EBE5B
    jsr sub_7EA061
    jsr sub_7E833E
    jsr sub_7E991C
    plp
    pld
    rts

sub_7E9660:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr sub_7E994D
    jsr sub_7E8363
    jsr sub_7EA07B
    jsr sub_7EBF10
    plp
    pld
    rts

sub_7E9675:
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
    jsr sub_7E9660
    plb
    plp
    pld
    rtl

sub_7E968D:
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
    jsr sub_7E964B
    ldx #$E536
    lda #$00D2
    jsr sub_7EA090
    sta z:$04
    xba
    and #$00FF
    inc a
    sta z:$01
    asl a
    clc
    adc z:$01
    clc
    adc #$E536
    tay
    lda #$00D2
    ldx #$0080
    jsr sub_7EA12E
    ldy #$00E8
    jsr sub_7E83AD
    jsr sub_7E8621
    jsr sub_7E8686
    jsr Msg_Alloc
    lda #$0002
    sta a:$0003,x
    lda z:$03
    jsr Msg_Send
    jsr Msg_Receive
    jsr Msg_Free
    lda z:$03
    ldx #$0080
    jsr sub_7EA009
    jsr Msg_Alloc
    lda #$0004
    sta a:$0003,x
    lda z:$03
    jsr Msg_Send
    jsr Msg_Receive
    jsr Msg_Free
    jsr sub_7E9660
    plb
    tsc
    clc
    adc #$0005
    tcs
    plp
    pld
    rtl

sub_7E9716:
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

sub_7E9763:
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

sub_7E9793:
    php
    rep #$20
    .a16
    lda z:$01
    and #$00FF
    asl a
    tax
    lda f:effectTileBuffer+16166,x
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
    lda f:effectTileBuffer+16166,x
    and #$003F
    clc
    adc z:$07
    sta a:$0002,y
    sep #$20
    .a8
    lda f:effectTileBuffer+16166,x
    inx
    eor f:effectTileBuffer+16166,x
    eor z:$00
    and #$C0
    sta a:$0000,y
    rep #$20
    .a16
    lda f:effectTileBuffer+16166,x
    inx
    and #$003F
    clc
    adc z:$0A
    sta a:$0004,y
    phx
    tyx
    jsr sub_7EB7B9
    ply
    ldx z:$22
    inx
    inx
    dec z:$20
    bne @loc_7E97AA
    plp
    rts

sub_7E97EF:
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
    jsr sub_7EB786
    ply
    iny
    iny
    dec z:$01
    bne @loc_7E97F9
    plp
    rts

sub_7E9808:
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
    jsr sub_7EB6D0
    lda z:$22
    dec a
    sta a:$0006,x
    cmp #$F0
    bne @loc_7E9828
    lda #$C0
@loc_7E9828:
    sta z:$22
    lda #$07
    sta a:$0001,x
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

sub_7E9875:
    php
    sep #$20
    .a8
    jsr sub_7E9793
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

sub_7E98AF:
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
    jsr sub_7E9808
    stz z:$1E
@loc_7E98CE:
    jsr sub_7E9875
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
    jsr sub_7E97EF
    jsr Task_GetParentId
    pha
    jsr Msg_Alloc
    pla
    jsr Msg_Send
    plb
    plp
    pld
    rtl

sub_7E990D:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Task_SetDirectPage
    jsr sub_7E97EF
    plp
    pld
    rtl

sub_7E991C:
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
    stz a:$1D40
    plb
    plp
    pld
    rts

sub_7E994D:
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

sub_7E995C:
    sta z:$00
    jsr sub_7EA1A7
    clc
    adc z:$00
    sta z:$00
    jsr sub_7EA1A7
    sta z:$02
    jsr sub_7EA1A7
    sta z:$10
    jsr sub_7EA1A7
    sta z:$20
    jsr sub_7EA1A7
    sta z:$12
    jsr sub_7EA1A7
    sta z:$04
    jsr sub_7EA1A7
    sta z:$06
    jsr sub_7EA1A7
    sta z:$14
    jsr sub_7EA1A7
    sta z:$22
    jsr sub_7EA1A7
    sta z:$30
    jsr sub_7EA1A7
    sta z:$40
    jsr sub_7EA1A7
    sta z:$32
    jsr sub_7EA1A7
    sta z:$24
    jsr sub_7EA1A7
    sta z:$16
    jsr sub_7EA1A7
    sta z:$08
    jsr sub_7EA1A7
    sta z:$0A
    jsr sub_7EA1A7
    sta z:$18
    jsr sub_7EA1A7
    sta z:$26
    jsr sub_7EA1A7
    sta z:$34
    jsr sub_7EA1A7
    sta z:$42
    jsr sub_7EA1A7
    sta z:$50
    jsr sub_7EA1A7
    sta z:$60
    jsr sub_7EA1A7
    sta z:$52
    jsr sub_7EA1A7
    sta z:$44
    jsr sub_7EA1A7
    sta z:$36
    jsr sub_7EA1A7
    sta z:$28
    jsr sub_7EA1A7
    sta z:$1A
    jsr sub_7EA1A7
    sta z:$0C
    jsr sub_7EA1A7
    sta z:$0E
    jsr sub_7EA1A7
    sta z:$1C
    jsr sub_7EA1A7
    sta z:$2A
    jsr sub_7EA1A7
    sta z:$38
    jsr sub_7EA1A7
    sta z:$46
    jsr sub_7EA1A7
    sta z:$54
    jsr sub_7EA1A7
    sta z:$62
    jsr sub_7EA1A7
    sta z:$70
    jsr sub_7EA1A7
    sta z:$72
    jsr sub_7EA1A7
    sta z:$64
    jsr sub_7EA1A7
    sta z:$56
    jsr sub_7EA1A7
    sta z:$48
    jsr sub_7EA1A7
    sta z:$3A
    jsr sub_7EA1A7
    sta z:$2C
    jsr sub_7EA1A7
    sta z:$1E
    jsr sub_7EA1A7
    sta z:$2E
    jsr sub_7EA1A7
    sta z:$3C
    jsr sub_7EA1A7
    sta z:$4A
    jsr sub_7EA1A7
    sta z:$58
    jsr sub_7EA1A7
    sta z:$66
    jsr sub_7EA1A7
    sta z:$74
    jsr sub_7EA1A7
    sta z:$76
    jsr sub_7EA1A7
    sta z:$68
    jsr sub_7EA1A7
    sta z:$5A
    jsr sub_7EA1A7
    sta z:$4C
    jsr sub_7EA1A7
    sta z:$3E
    jsr sub_7EA1A7
    sta z:$4E
    jsr sub_7EA1A7
    sta z:$5C
    jsr sub_7EA1A7
    sta z:$6A
    jsr sub_7EA1A7
    sta z:$78
    jsr sub_7EA1A7
    sta z:$7A
    jsr sub_7EA1A7
    sta z:$6C
    jsr sub_7EA1A7
    sta z:$5E
    jsr sub_7EA1A7
    sta z:$6E
    jsr sub_7EA1A7
    sta z:$7C
    jsr sub_7EA1A7
    sta z:$7E
    lda z:$00
    rts

sub_7E9AA4:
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
    lda a:$0000,y
    beq @loc_7E9AD2
    iny
    sta z:$1B
    lda #$00
    sta z:$1B
    lda z:$00,x
    sta z:$1C
    sta z:$1C
    lda z:$34
    sta z:$00,x
    inx
    lda z:$35
    sta z:$00,x
    inx
    bra @loc_7E9AB4
@loc_7E9AD2:
    pld
    rts

sub_7E9AD4:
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

sub_7E9D0E:
    txa
    ldx a:$0116
    jsr sub_7E995C
    pha
    jsr sub_7E9AA4
    jsr sub_7E9AD4
    plx
    rts

sub_7E9D1E:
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
    jsr sub_7E87C9
    ply
    plx
    sta a:$0000,y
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
    lsr a:$0000,x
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
    lsr a:$0000,x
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
    jsr sub_7EBF2A
    rep #$20
    .a16
    tsc
    clc
    adc #$000B
    tcs
    plp
    pld
    rts

sub_7E9DB6:
    phd
    .a16
    lda #$1600
    tcd
    ldx a:$0110
    jsr sub_7E9D0E
    lda #$1700
    tcd
    jsr sub_7E9D0E
    lda #$1800
    tcd
    jsr sub_7E9D0E
    lda #$1900
    tcd
    jsr sub_7E9D0E
    stx a:$0110
    lda #$1A00
    tcd
    ldx a:$0112
    jsr sub_7E9D0E
    stx a:$0112
    lda #$1B00
    tcd
    ldx a:$0114
    jsr sub_7E9D0E
    stx a:$0114
    pld
    rts

sub_7E9DF5:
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
    lda a:$1B00,x
    lsr a
    sta a:$1C00,y
    lsr a
    sta z:$03
    lda a:$1A00,x
    lsr a
    lsr a
    lsr a
    clc
    adc z:$03
    eor #$FFFF
    inc a
    sta a:$1C01,y
    lda a:$1A00,x
    lsr a
    sta a:$1C02,y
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

sub_7E9E3D:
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
    lda a:$007E,x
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
    jsr sub_7E9D1E
    rep #$20
    .a16
    tsc
    clc
    adc #$000B
    tcs
    plp
    pld
    rts

sub_7E9F74:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr sub_7E9DF5
    ldx #$1600
    ldy #$1C00
    jsr sub_7E9E3D
    ldx #$1700
    ldy #$1C80
    jsr sub_7E9E3D
    ldx #$1800
    ldy #$1C90
    jsr sub_7E9E3D
    ldx #$1900
    ldy #$1C10
    jsr sub_7E9E3D
    plp
    pld
    rts
