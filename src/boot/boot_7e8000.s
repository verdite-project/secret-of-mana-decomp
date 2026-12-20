; boot/boot_7e8000.s
; 7E:8000-7E:8FC7
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export sub_7E8000, sub_7E809B, sub_7E81AA, sub_7E81D6, sub_7E82D4, sub_7E833E, sub_7E8363
.export sub_7E83AD, sub_7E8621, sub_7E8686, sub_7E87C9, sub_7E87DF, sub_7E8EA6, sub_7E8EE0, Dma_Init
.export Dma_AllocHdmaChannel

sub_7E8000:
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
    ldx #$0040
    jsr Mem_AllocFilled
    stx a:$0016
    plb
    plp
    pld
    rts

sub_7E801A:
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
    ldy a:$0016
    beq @loc_7E8059
    lda #$08
    sta z:$01
@loc_7E8031:
    ldx a:$0006,y
    beq @loc_7E803B
    phy
    jsr Mem_Free
    ply
@loc_7E803B:
    lda a:$0000,y
    beq @loc_7E8045
    phy
    jsr sub_7ED678
    ply
@loc_7E8045:
    clc
    rep #$20
    .a16
    tya
    adc #$0008
    tay
    sep #$20
    .a8
    dec z:$01
    bne @loc_7E8031
    ldx a:$0016
    jsr Mem_Free
@loc_7E8059:
    plb
    pla
    pla
    plp
    pld
    rts

sub_7E805F:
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
    lsr a
    lsr a
    sta z:$01
    lsr a
    lsr a
    ora z:$01
    and #$07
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
    adc a:$0016
    sep #$20
    .a8
    sta $01,s
    pla
    plp
    pld
    rts

sub_7E809B:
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
    sta z:$01
    stx z:$02
    jsr sub_7E805F
    rep #$20
    sta z:$04
    ldx z:$02
    lda #$0000
    jsr Mem_AllocFilled
    txa
    ldx z:$04
    sta a:$0006,x
    sta a:$0004,x
    sep #$20
    .a8
    lda z:$01
    and #$03
    sta a:$0002,x
    dec a
    jsr Util_BitMask
    rep #$20
    .a16
    txa
@loc_7E80E0:
    lsr a
    bcs @loc_7E80E7
    asl z:$02
    bra @loc_7E80E0
@loc_7E80E7:
    lda z:$02
    clc
    adc #$007F
    and #$FF80
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    ldx z:$04
    sta a:$0001,x
    xba
    lda z:$01
    and #$FC
    xba
    jsr sub_7ED5F3
    ldx z:$04
    sta a:$0000,x
    lsr a
    lsr a
    sta z:$06
    lda z:$01
    and #$FC
    cmp #$80
    beq @loc_7E8178
    cmp #$40
    beq @loc_7E8167
    cmp #$44
    beq @loc_7E814E
    cmp #$48
    beq @loc_7E813D
    lda z:$06
    asl a
    asl a
    asl a
    asl a
    sta z:$06
    lda #$0C
    jsr Ppu_BeginWrite
    lda a:$0002,x
    and #$0F
    ora z:$06
    sta a:$0002,x
    bra @loc_7E818C
@loc_7E813D:
    lda #$0C
    jsr Ppu_BeginWrite
    lda a:$0002,x
    and #$F0
    ora z:$06
    sta a:$0002,x
    bra @loc_7E818C
@loc_7E814E:
    lda z:$06
    asl a
    asl a
    asl a
    asl a
    sta z:$06
    lda #$0B
    jsr Ppu_BeginWrite
    lda a:$0002,x
    and #$0F
    ora z:$06
    sta a:$0002,x
    bra @loc_7E818C
@loc_7E8167:
    lda #$0B
    jsr Ppu_BeginWrite
    lda a:$0002,x
    and #$F0
    ora z:$06
    sta a:$0002,x
    bra @loc_7E818C
@loc_7E8178:
    lda z:$06
    lsr a
    sta z:$06
    lda #$01
    jsr Ppu_BeginWrite
    lda a:$0002,x
    and #$F8
    ora z:$06
    sta a:$0002,x
@loc_7E818C:
    jsr Ppu_QueueWrite
    ldx z:$04
    lda a:$0000,x
    asl a
    asl a
    xba
    rep #$20
    .a16
    and #$FF00
    tax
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

sub_7E81AA:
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
    jsr sub_7E805F
    tax
    ldy a:$0006,x
    stz a:$0006,x
    lda a:$0000,x
    stz a:$0000,x
    tyx
    pha
    jsr Mem_Free
    pla
    jsr sub_7ED678
    plb
    plp
    pld
    rts

sub_7E81D6:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    lda $08,s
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
    jsr sub_7E805F
    sta z:$08
    tax
    lda a:$0004,x
    sta z:$04
    lda a:$0006,x
    sta z:$02
    lda a:$0002,x
    and #$00FF
    tay
    lda a:$0001,x
    and #$00FF
    xba
@loc_7E820D:
    lsr a
    dey
    bne @loc_7E820D
    clc
    adc z:$02
    sta z:$06
    ldx z:$04
    sep #$20
    .a8
@loc_7E821A:
    lda a:$0000,x
    beq @loc_7E822F
    inx
    cpx z:$06
    bcc @loc_7E8226
    ldx z:$02
@loc_7E8226:
    cpx z:$04
    bne @loc_7E821A
    ldx #$FFFF
    bra @loc_7E826B
@loc_7E822F:
    stx z:$04
    jsr Task_GetCurrentId
    ldy z:$04
    sta a:$0000,y
    rep #$20
    .a16
    tya
    ldx z:$08
    sta a:$0004,x
    sec
    sbc z:$02
    asl a
    asl a
    asl a
    asl a
    asl a
    sta z:$04
    lda a:$0002,x
    cmp #$0003
    beq @loc_7E825C
    lsr z:$04
    cmp #$0002
    beq @loc_7E825C
    lsr z:$04
@loc_7E825C:
    lda a:$0000,x
    and #$00FF
    asl a
    asl a
    xba
    clc
    adc z:$04
    tax
    sep #$20
    .a8
@loc_7E826B:
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0009
    tcs
    plp
    pld
    rts

sub_7E8277:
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
    stx z:$03
    jsr sub_7ED6B3
    jsr sub_7E805F
    sta z:$01
    tax
    lda a:$0002,x
    and #$0003
    sta z:$05
    lda a:$0000,x
    and #$00FF
    xba
    asl a
    asl a
    sec
    sbc z:$03
    eor #$FFFF
    inc a
    lsr a
    lsr a
    lsr a
    dec z:$05
    beq @loc_7E82BB
    lsr a
    dec z:$05
    beq @loc_7E82BB
    lsr a
@loc_7E82BB:
    clc
    adc a:$0006,x
    sta a:$0004,x
    tax
    sep #$20
    .a8
    stz a:$0000,x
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

sub_7E82D4:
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
    stx z:$02
    sty z:$04
    sta z:$01
    xba
    rep #$20
    .a16
    bit #$00FF
    bne @loc_7E82FE
    lda #$0001
    bra @loc_7E8301
@loc_7E82FE:
    lda #$0009
@loc_7E8301:
    jsr Dma_AllocRequest
    stx z:$06
    ldx z:$02
    jsr sub_7ED6B3
    jsr sub_7E805F
    tax
    lda a:$0002,x
    jsr Util_BitMask
    txa
    asl a
    asl a
    asl a
    ldx z:$06
    sta a:$0005,x
    lda z:$02
    sta a:$000A,x
    lda z:$04
    sta a:$0002,x
    sep #$20
    .a8
    lda z:$01
    sta a:$0004,x
    jsr Dma_Submit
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

sub_7E833E:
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
    ldx #$0034
    jsr Mem_AllocFilled
    stx a:$0018
    lda #$00
    ldx #$0400
    jsr Mem_AllocFilled
    stx a:$001A
    plb
    plp
    pld
    rts

sub_7E8363:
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
    ldx a:$0018
    jsr Mem_Free
    ldx a:$001A
    jsr Mem_Free
    plb
    plp
    pld
    rts

sub_7E837E:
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
    sta z:$01
    stz z:$02
@loc_7E838D:
    phy
    jsr sub_7EA1A7
    ply
    clc
    adc z:$02
    sta a:$0000,y
    sta z:$02
    clc
    rep #$20
    .a16
    tya
    adc #$0004
    tay
    sep #$20
    .a8
    dec z:$01
    bne @loc_7E838D
    pla
    pla
    plp
    pld
    rts

sub_7E83AD:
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
    stx z:$01
    ldy a:$001A
    lda #$E8
    jsr sub_7E837E
    ldy a:$001A
    iny
    ldx z:$01
    lda #$E8
    jsr sub_7E837E
    ldy a:$001A
    iny
    iny
    ldx z:$01
    lda #$E8
    jsr sub_7E837E
    plb
    pla
    pla
    plp
    pld
    rts

sub_7E83E2:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    lda a:$0000,x
    and #$001E
    lsr a
    sta z:$01
    lda a:$0001,x
    and #$001E
    asl a
    asl a
    asl a
    ora z:$01
    sta z:$01
    lda a:$0002,x
    and #$001E
    xba
    lsr a
    ora z:$01
    tax
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_7E8411:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    lda a:$0000,x
    and #$001F
    sta z:$01
    lda a:$0001,x
    and #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    ora z:$01
    sta z:$01
    lda a:$0002,x
    and #$001F
    xba
    asl a
    asl a
    ora z:$01
    tax
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

sub_7E8444:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    stx z:$06
    lda a:$0018
    sta z:$04
    lda a:$001A
    sta z:$08
    stz z:$02
    sep #$20
    .a8
    lda #$E8
    sta z:$01
@loc_7E8463:
    ldy #$0000
    ldx #$0003
@loc_7E8469:
    lda ($08),y
    clc
    adc ($06),y
    bit #$E0
    bne @loc_7E848E
    sta ($04),y
    iny
    dex
    bne @loc_7E8469
    ldx z:$04
    jsr sub_7E83E2
    lda f:$7F8000,x
    bne @loc_7E848E
    lda #$F7
    sec
    sbc z:$01
    sta f:$7F8000,x
    inc z:$02
@loc_7E848E:
    rep #$20
    .a16
    lda z:$08
    clc
    adc #$0004
    sta z:$08
    sep #$20
    .a8
    dec z:$01
    bne @loc_7E8463
    rep #$20
    .a16
    lda z:$02
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts

sub_7E84AE:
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
@loc_7E84B9:
    cpy z:$01
    bcs @loc_7E84E2
    lda a:$0000,y
    cmp a:$0000,x
    bne @loc_7E84D6
    lda a:$0001,y
    cmp a:$0001,x
    bne @loc_7E84D6
    lda a:$0002,y
    sec
    sbc a:$0002,x
    beq @loc_7E84E4
@loc_7E84D6:
    clc
    rep #$20
    .a16
    tya
    adc #$0004
    tay
    sep #$20
    .a8
    bra @loc_7E84B9
@loc_7E84E2:
    lda #$01
@loc_7E84E4:
    sta $02,s
    pla
    pla
    plp
    pld
    rts

sub_7E84EB:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    stx z:$06
    lda a:$0018
    clc
    adc #$0004
    tax
    sta z:$04
    sta z:$08
    stz z:$02
    sep #$20
    .a8
    lda #$00
@loc_7E850A:
    sta z:$01
    ldy z:$06
    xba
    lda a:$0000,y
    xba
    bit #$01
    beq @loc_7E851C
    xba
    eor #$FF
    inc a
    xba
@loc_7E851C:
    xba
    sta a:$0000,x
    lda a:$0001,y
    xba
    bit #$02
    beq @loc_7E852D
    xba
    eor #$FF
    inc a
    xba
@loc_7E852D:
    xba
    sta a:$0001,x
    lda a:$0002,y
    xba
    bit #$04
    beq @loc_7E853E
    xba
    eor #$FF
    inc a
    xba
@loc_7E853E:
    xba
    sta a:$0002,x
    ldy z:$08
    jsr sub_7E84AE
    cmp #$00
    beq @loc_7E8560
    jsr sub_7E8444
    rep #$20
    .a16
    clc
    adc z:$02
    sta z:$02
    lda z:$04
    clc
    adc #$0004
    sta z:$04
    tax
    sep #$20
    .a8
@loc_7E8560:
    lda z:$01
    inc a
    cmp #$08
    bcc @loc_7E850A
    rep #$20
    .a16
    lda z:$02
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts

sub_7E8577:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    stx z:$06
    txy
    lda a:$0018
    clc
    adc #$0024
    tax
    sta z:$04
    sta z:$08
    sep #$20
    .a8
    lda a:$0000,y
    sta a:$0000,x
    rep #$20
    .a16
    lda a:$0001,y
    sta a:$0001,x
    jsr sub_7E84EB
    sta z:$02
    lda z:$04
    clc
    adc #$0004
    sta z:$04
    tax
    ldy z:$06
    lda a:$0000,y
    sta a:$0001,x
    sep #$20
    .a8
    lda a:$0002,y
    sta a:$0000,x
    ldy z:$08
    jsr sub_7E84AE
    cmp #$00
    beq @loc_7E85F7
    jsr sub_7E84EB
    rep #$20
    .a16
    clc
    adc z:$02
    sta z:$02
    lda z:$04
    clc
    adc #$0004
    sta z:$04
    tax
    ldy z:$06
    lda a:$0001,y
    sta a:$0000,x
    sep #$20
    .a8
    lda a:$0000,y
    sta a:$0002,x
    rep #$20
    .a16
    jsr sub_7E84EB
    clc
    adc z:$02
    sta z:$02
    sep #$20
    .a8
@loc_7E85F7:
    rep #$20
    .a16
    lda z:$02
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts

sub_7E8607:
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
    ldx #$8000
    ldy #$8000
    jsr Util_Fill
    plb
    plp
    pld
    rts

sub_7E8621:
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
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    jsr sub_7E8607
    lda a:$0018
    clc
    adc #$0030
    sta z:$07
    lda #$0008
    sta z:$01
    ldx #$0000
    stz z:$03
@loc_7E864B:
    stx z:$05
    ldy z:$07
    lda f:effectTileBuffer+14816,x
    sta a:$0000,y
    lda f:effectTileBuffer+14818,x
    sta a:$0002,y
    tyx
    jsr sub_7E8577
    clc
    adc z:$03
    sta z:$03
    cmp #$8000
    bcs @loc_7E8679
    lda z:$05
    clc
    adc #$0003
    tax
    dec z:$01
    bne @loc_7E864B
    lda #$0000
@loc_7E8679:
    plb
    sta $07,s
    tsc
    clc
    adc #$0006
    tcs
    pla
    plp
    pld
    rts

sub_7E8686:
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
    lda #$0000
    ldx #$0200
    jsr Mem_AllocFilled
    stx a:$001C
    txy
    lda #$00E8
    sta z:$01
    ldx a:$001A
@loc_7E86AF:
    phx
    phy
    jsr sub_7E8411
    ply
    sta a:$0000,y
    iny
    iny
    pla
    clc
    adc #$0004
    tax
    dec z:$01
    bne @loc_7E86AF
    lda #$000A
    jsr Dma_AllocRequest
    lda a:$001C
    sta a:$0002,x
    lda #$01D0
    sta a:$0005,x
    sep #$20
    .a8
    lda #$0F
    sta a:$000A,x
    lda #$7F
    sta a:$0004,x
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

sub_7E86F1:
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
    lda a:$0000,y
    sta z:$07
    lda a:$0001,y
    sta z:$08
    lda a:$0002,y
    sta z:$09
    phb
    lda #$7F
    pha
    plb
    lda #$F7
    sta z:$04
    lda #$FF
    sta z:$02
    lda #$E8
    sta z:$01
    ldy a:$001A
@loc_7E8721:
    lda a:$0000,y
    sec
    sbc z:$07
    bcs @loc_7E872C
    eor #$FF
    inc a
@loc_7E872C:
    sta z:$06
    rep #$20
    .a16
    php
    sei
    sep #$20
    .a8
    xba
    lda z:$06
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    plp
    sta z:$0A
    sep #$20
    .a8
    lda a:$0001,y
    sec
    sbc z:$08
    bcs @loc_7E8753
    eor #$FF
    inc a
@loc_7E8753:
    sta z:$06
    rep #$20
    .a16
    php
    sei
    sep #$20
    .a8
    xba
    lda z:$06
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    plp
    clc
    adc z:$0A
    sta z:$0A
    sep #$20
    .a8
    lda a:$0002,y
    sec
    sbc z:$09
    bcs @loc_7E877D
    eor #$FF
    inc a
@loc_7E877D:
    sta z:$06
    rep #$20
    .a16
    php
    sei
    sep #$20
    .a8
    xba
    lda z:$06
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    plp
    clc
    adc z:$0A
    cmp z:$02
    bcs @loc_7E87A2
    sta z:$02
    lda z:$01
    sta z:$04
@loc_7E87A2:
    clc
    tya
    adc #$0004
    tay
    sep #$20
    .a8
    dec z:$01
    beq @loc_7E87B1
    jmp @loc_7E8721
@loc_7E87B1:
    lda #$F7
    sec
    sbc z:$04
    sta f:$7F8000,x
    plb
    rep #$20
    .a16
    sta $0A,s
    tsc
    clc
    adc #$0009
    tcs
    pla
    plp
    pld
    rts

sub_7E87C9:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    txy
    jsr sub_7E83E2
    lda f:$7F8000,x
    bne @loc_7E87DC
    jsr sub_7E86F1
@loc_7E87DC:
    plp
    pld
    rts

sub_7E87DF:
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
    sta a:$0020
    stz a:tmShadow
    and #$80
    beq @loc_7E87F9
    dec a:tmShadow
@loc_7E87F9:
    xba
    sta a:$001E
    stz a:$001F
    and #$80
    beq @loc_7E8807
    dec a:$001F
@loc_7E8807:
    stx a:$0024
    sty a:tsShadow
    stz a:$0026
    stz a:$0034
    ldx #$0020
    jsr Mem_Alloc
    stx a:displaySettingByte
    plb
    plp
    pld
    rts

sub_7E8820:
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
    lda f:effectTileBuffer+14840,x
    beq @loc_7E8866
    sta z:$01
    sta z:$02
    lda #$60
@loc_7E8835:
    sta a:$0000,y
    iny
    iny
    dec z:$01
    bne @loc_7E8835
@loc_7E883E:
    inx
    lda f:effectTileBuffer+14840,x
    beq @loc_7E8854
    cmp #$20
    bne @loc_7E884B
    lda #$60
@loc_7E884B:
    sta a:$0000,y
    iny
    iny
    inc z:$02
    bra @loc_7E883E
@loc_7E8854:
    inx
@loc_7E8855:
    lda z:$02
    cmp #$20
    bcs @loc_7E8869
    lda #$60
    sta a:$0000,y
    iny
    iny
    inc z:$02
    bra @loc_7E8855
@loc_7E8866:
    ldx #$0000
@loc_7E8869:
    pla
    pla
    plp
    pld
    rts

sub_7E886E:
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
    stx z:$01
    ldx #$0034
    phx
    lda #$7E
    pha
    phy
    jsr Mem_Alloc
    stx z:$03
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
    lda #$05
    jsr Dma_AllocRequest
    rep #$20
    .a16
    lda z:$03
    sta a:$0002,x
    ldy z:$01
    sta a:$0000,y
    txa
    sta a:$0002,y
    sep #$20
    .a8
    lda #$7F
    sta a:$0004,x
    lda #$22
    sta a:$0001,x
    lda #$02
    sta a:$0000,x
    jsr Dma_Submit
    rep #$20
    .a16
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

sub_7E88CF:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phx
    ldy a:$0002,x
    tyx
    jsr Dma_FreeRequest
    ply
    ldx a:$0000,y
    jsr Mem_Free
    plp
    pld
    rts

sub_7E88E7:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda #$78
    sta a:fieldFramePhase
    lda #$1F
    sta a:oamHighBit
    lda #$38
    sta a:objectSetupMode
    lda #$01
    sta a:shakeOffsetY
    stz a:$0062
    rep #$20
    .a16
    stz a:$0057
    stz a:oamHighIndex
    stz a:$005D
    stz a:$0060
    lda #$0005
    jsr Dma_AllocRequest
    stx a:eventOtherActor
    lda #$0056
    sta a:$0002,x
    sep #$20
    .a8
    lda #$7F
    sta a:$0004,x
    lda #$10
    sta a:$0001,x
    lda #$02
    sta a:$0000,x
    jsr Dma_Submit
    php
    sei
    ldy #$5CFB
    ldx #$004A
    jsr sub_7E886E
    ldy #$5CC7
    ldx #$0046
    jsr sub_7E886E
    ldy #$5C93
    ldx #$0042
    jsr sub_7E886E
    lda #$05
    jsr Dma_AllocRequest
    stx a:bg3ScrollY
    rep #$20
    .a16
    lda #$5C75
    sta a:$0002,x
    sep #$20
    .a8
    lda #$7E
    sta a:$0004,x
    lda #$21
    sta a:$0001,x
    lda #$00
    sta a:$0000,x
    jsr Dma_Submit
    plp
    ldx #$0011
    phx
    lda #$7E
    pha
    ldy #$5C64
    phy
    jsr Mem_Alloc
    stx a:$0054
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
    lda #$05
    jsr Dma_AllocRequest
    stx a:bg3ScrollX
    rep #$20
    .a16
    lda a:$0054
    sta a:$0002,x
    sep #$20
    .a8
    lda #$7F
    sta a:$0004,x
    lda #$2D
    sta a:$0001,x
    lda #$00
    sta a:$0000,x
    jsr Dma_Submit
    ldx #$0011
    phx
    lda #$7E
    pha
    ldy #$5C53
    phy
    jsr Mem_Alloc
    stx a:bg3SceneState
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
    lda #$05
    jsr Dma_AllocRequest
    stx a:$003C
    rep #$20
    .a16
    lda a:bg3SceneState
    sta a:$0002,x
    sep #$20
    .a8
    lda #$7F
    sta a:$0004,x
    lda #$27
    sta a:$0001,x
    lda #$00
    sta a:$0000,x
    jsr Dma_Submit
    lda #$26
    jsr Ppu_BeginWrite
    lda #$00
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda #$27
    jsr Ppu_BeginWrite
    lda #$FF
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda #$30
    jsr Ppu_BeginWrite
    lda #$02
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda #$31
    jsr Ppu_BeginWrite
    lda #$31
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda #$2E
    jsr Ppu_BeginWrite
    lda #$02
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda #$23
    jsr Ppu_BeginWrite
    lda #$30
    sta a:$0002,x
    jsr Ppu_QueueWrite
    plp
    pld
    rts

sub_7E8A54:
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
    stx z:$01
    ldx #$000D
    phx
    lda #$7E
    pha
    phy
    jsr Mem_Alloc
    stx z:$03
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
    lda #$05
    jsr Dma_AllocRequest
    rep #$20
    .a16
    lda z:$03
    sta a:$0002,x
    ldy z:$01
    sta a:$0000,y
    txa
    sta a:$0002,y
    sep #$20
    .a8
    lda #$7F
    sta a:$0004,x
    lda #$22
    sta a:$0001,x
    lda #$02
    sta a:$0000,x
    jsr Dma_Submit
    rep #$20
    .a16
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

sub_7E8AB5:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    php
    sei
    ldy #$5D86
    ldx #$004A
    jsr sub_7E8A54
    ldy #$5D79
    ldx #$0046
    jsr sub_7E8A54
    ldy #$5D6C
    ldx #$0042
    jsr sub_7E8A54
    lda #$05
    jsr Dma_AllocRequest
    stx a:bg3ScrollY
    rep #$20
    .a16
    lda #$5D63
    sta a:$0002,x
    sep #$20
    .a8
    lda #$7E
    sta a:$0004,x
    lda #$21
    sta a:$0001,x
    lda #$00
    sta a:$0000,x
    jsr Dma_Submit
    plp
    plp
    pld
    rts

sub_7E8B00:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phx
@loc_7E8B07:
    jsr sub_7EA814
    and #$40
    bne @loc_7E8B07
    plx
    jsr Task_WaitMessage
    plp
    pld
    rts

sub_7E8B15:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    stx z:$01
    lda f:effectTileBuffer+15776,x
    ldx a:joypadHeld
    beq @loc_7E8B2A
    sta a:$0004,x
@loc_7E8B2A:
    ldx z:$01
    lda f:effectTileBuffer+15840,x
    ldx a:joypadHeld+4
    beq @loc_7E8B38
    sta a:$0004,x
@loc_7E8B38:
    ldx z:$01
    lda f:effectTileBuffer+15904,x
    ldx a:$004A
    beq @loc_7E8B46
    sta a:$0004,x
@loc_7E8B46:
    ldx z:$01
    lda f:effectTileBuffer+15968,x
    ldx a:eventGatherPending
    beq @loc_7E8B54
    sta a:$0004,x
@loc_7E8B54:
    ldx z:$01
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_7E8B5D:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    stx z:$01
    lda f:effectTileBuffer+15776,x
    ldx a:joypadHeld
    beq @loc_7E8B72
    sta a:$0007,x
@loc_7E8B72:
    ldx z:$01
    lda f:effectTileBuffer+15840,x
    ldx a:joypadHeld+4
    beq @loc_7E8B80
    sta a:$0007,x
@loc_7E8B80:
    ldx z:$01
    lda f:effectTileBuffer+15904,x
    ldx a:$004A
    beq @loc_7E8B8E
    sta a:$0007,x
@loc_7E8B8E:
    ldx z:$01
    lda f:effectTileBuffer+15968,x
    ldx a:eventGatherPending
    beq @loc_7E8B9C
    sta a:$0007,x
@loc_7E8B9C:
    ldx z:$01
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_7E8BA5:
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
    stx z:$03
    lda a:$0063
    inc a
    sta a:$0063
    cmp #$26
    bcc @loc_7E8BD8
    cmp #$2B
    bcc @loc_7E8BF4
    bne @loc_7E8BD8
    jmp @loc_7E8C42
@loc_7E8BC8:
    sep #$20
    ldx a:bg3SceneState
    lda #$FF
    sta a:$0003,x
    ldx a:$0054
    stz a:$0003,x
@loc_7E8BD8:
    rep #$20
    .a16
    ldx #$0001
    jsr sub_7E8B00
    lda #$FFF8
    sta a:$005D
@loc_7E8BE6:
    ldx #$0008
    jsr sub_7E8B00
    inc a:$005D
    bne @loc_7E8BE6
    jmp @loc_7E8C9D
@loc_7E8BF4:
    rep #$20
    ldx a:joypadHeld+4
    lda a:$0004,x
    cmp f:effectTileBuffer+15902
    beq @loc_7E8BC8
    lda z:$03
    clc
    adc #$0080
    tay
    ldx #$01A0
    jsr sub_7E8820
    ldx #$0001
    jsr sub_7E8B00
    lda #$FFF8
    sta a:$005D
    lda #$0020
    sta z:$01
    stz z:$05
@loc_7E8C22:
    ldx #$0002
    jsr sub_7E8B00
    ldx z:$05
    jsr sub_7E8B15
    inx
    inx
    stx z:$05
    lda z:$01
    and #$0003
    dec a
    bne @loc_7E8C3C
    inc a:$005D
@loc_7E8C3C:
    dec z:$01
    bne @loc_7E8C22
    bra @loc_7E8C9D
@loc_7E8C42:
    ldx a:bg3SceneState
    stz a:$0003,x
    ldx a:$0054
    .a8
    lda #$02
    sta a:$0003,x
    rep #$20
    .a16
    ldx #$0001
    jsr sub_7E8B00
    lda #$FFF8
    sta a:$005D
    ldx #$0001
    jsr sub_7E8B00
    lda #$FFF8
    sta a:$005D
    lda #$0020
    sta z:$01
    asl a
    sta z:$05
@loc_7E8C72:
    ldx #$0002
    jsr sub_7E8B00
    ldx z:$05
    dex
    dex
    jsr sub_7E8B15
    stx z:$05
    lda z:$01
    and #$0003
    dec a
    bne @loc_7E8C8C
    inc a:$005D
@loc_7E8C8C:
    dec z:$01
    bne @loc_7E8C72
    lda z:$03
    clc
    adc #$0080
    tay
    ldx #$019E
    jsr sub_7E8820
@loc_7E8C9D:
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

sub_7E8CA6:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    ldx a:eventOtherActor
    jsr Dma_FreeRequest
    ldx #$004A
    jsr sub_7E88CF
    ldx #$0046
    jsr sub_7E88CF
    ldx #$0042
    jsr sub_7E88CF
    ldx a:bg3ScrollY
    jsr Dma_FreeRequest
    ldx a:bg3ScrollX
    jsr Dma_FreeRequest
    ldx a:$003C
    jsr Dma_FreeRequest
    lda #$26
    jsr Ppu_BeginWrite
    lda #$00
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda #$30
    jsr Ppu_BeginWrite
    lda #$30
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda #$31
    jsr Ppu_BeginWrite
    lda #$00
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda #$2E
    jsr Ppu_BeginWrite
    lda #$00
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda #$23
    jsr Ppu_BeginWrite
    lda #$00
    sta a:$0002,x
    jsr Ppu_QueueWrite
    plp
    pld
    rts

sub_7E8D1A:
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
    stz a:$0063
    jsr Task_GetParentId
    sta z:$01
    jsr Msg_Alloc
    lda #$01
    sta a:$0003,x
    lda z:$01
    jsr Msg_Send
    jsr Msg_Receive
    rep #$20
    .a16
    lda a:$0004,x
    sta z:$02
    jsr Msg_Free
    jsr sub_7E88E7
    ldx #$0000
    stx z:$04
@loc_7E8D51:
    lda z:$02
    clc
    adc #$0480
    tay
    lda z:$02
    clc
    adc #$04C0
    tax
    lda #$0200
    jsr Util_Copy
    ldx z:$02
    jsr sub_7EC870
    lda z:$02
    clc
    adc #$0680
    tay
    ldx z:$04
    jsr sub_7E8820
    stx z:$04
    ldx z:$02
    jsr sub_7E8BA5
    lda z:$04
    bne @loc_7E8D51
    ldx z:$02
    jsr sub_7EC870
    jsr sub_7E8CA6
    jsr Msg_Alloc
    lda #$0002
    sta a:$0003,x
    lda z:$01
    jsr Msg_Send
    tsc
    clc
    adc #$0005
    tcs
    plp
    pld
    rtl

sub_7E8DA0:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr sub_7E8CA6
    plp
    pld
    rts

sub_7E8DAC:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    ldx #$004A
    jsr sub_7E88CF
    ldx #$0046
    jsr sub_7E88CF
    ldx #$0042
    jsr sub_7E88CF
    ldx a:bg3ScrollY
    jsr Dma_FreeRequest
    plp
    pld
    rts

sub_7E8DCD:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    sep #$20
    .a8
    jsr Task_GetParentId
    sta z:$01
    jsr Msg_Alloc
    lda #$01
    sta a:$0003,x
    lda z:$01
    jsr Msg_Send
    jsr Msg_Receive
    rep #$20
    .a16
    lda a:$0004,x
    sta z:$02
    clc
    adc #$0440
    sta z:$04
    jsr Msg_Free
    ldx #$003C
    jsr sub_7E8B00
    jsr sub_7E8AB5
    sep #$20
    .a8
    ldx #$01BE
    stx z:$08
@loc_7E8E0F:
    ldy z:$04
    jsr sub_7E8820
    cpx #$0000
    beq @loc_7E8E66
    stx z:$08
    ldx z:$02
    jsr sub_7EC870
    lda #$1F
    sta z:$06
@loc_7E8E24:
    ldx #$0001
    jsr sub_7E8B00
    lda #$20
    sec
    sbc z:$06
    asl a
    rep #$20
    .a16
    and #$00FF
    tax
    jsr sub_7E8B5D
    sep #$20
    .a8
    dec z:$06
    bne @loc_7E8E24
    ldx #$00F0
    jsr sub_7E8B00
    lda #$1F
    sta z:$06
@loc_7E8E49:
    ldx #$0001
    jsr sub_7E8B00
    lda z:$06
    dec a
    asl a
    rep #$20
    .a16
    and #$00FF
    tax
    jsr sub_7E8B5D
    sep #$20
    .a8
    dec z:$06
    bne @loc_7E8E49
    ldx z:$08
    bne @loc_7E8E0F
@loc_7E8E66:
    ldx #$019E
    ldy z:$04
    jsr sub_7E8820
    ldx z:$02
    jsr sub_7EC870
    ldx #$0001
    jsr sub_7E8B00
    jsr sub_7E8DAC
    jsr Msg_Alloc
    lda #$02
    sta a:$0003,x
    lda z:$01
    jsr Msg_Send
    rep #$20
    .a16
    tsc
    clc
    adc #$0009
    tcs
    plp
    pld
    rtl

sub_7E8E94:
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
    jsr sub_7E8DAC
    plb
    plp
    pld
    rtl

sub_7E8EA6:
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
    txa
    sta z:$01
    clc
    adc #$03C0
    tay
    ldx #$0215
    jsr sub_7E8820
    lda z:$01
    clc
    adc #$0440
    tay
    jsr sub_7E8820
    lda z:$01
    clc
    adc #$04C0
    tay
    jsr sub_7E8820
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_7E8EE0:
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
    txy
    ldx #$01A2
    and #$00FF
    bne @loc_7E8EFB
    ldx #$019E
@loc_7E8EFB:
    clc
    tya
    adc #$03C0
    tay
    jsr sub_7E8820
    plb
    plp
    pld
    rts

Dma_Init:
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
    ldx #$0200
    lda #$00
    jsr Mem_AllocFilled
    stx a:$0064
    lda #$00
    ldx #$0060
    jsr Mem_AllocFilled
    stx a:$0066
    rep #$20
    .a16
    clc
    txa
    adc #$0040
    tax
    stx a:$0068
    ldx #$00C0
    jsr Mem_Alloc
    stx a:$006A
    stz a:row1LengthA
    plb
    plp
    pld
    rts

Dma_Shutdown:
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
    ldx a:$0064
    jsr Mem_Free
    ldx a:$0066
    jsr Mem_Free
    ldx a:$006A
    jsr Mem_Free
    plb
    plp
    pld
    rts

sub_7E8F65:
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
    ldx a:$0068
    ldy #$0020
@loc_7E8F76:
    lda a:$0000,x
    beq @loc_7E8F7E
    dey
    bne @loc_7E8F76
@loc_7E8F7E:
    tya
    beq @loc_7E8F84
    inc a:$0000,x
@loc_7E8F84:
    sec
    sbc #$20
    eor #$FF
    inc a
    inc a
    plb
    plp
    pld
    rts

Dma_AllocHdmaChannel:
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
    ldx #$0008
@loc_7E8F9D:
    lda a:$0071,x
    beq @loc_7E8FAF
    dex
    bne @loc_7E8F9D
    ldx z:$01
    stz a:$000F,x
    ldx #$0000
    bra @loc_7E8FC2
@loc_7E8FAF:
    phx
    jsr Task_GetCurrentId
    plx
    sta a:$0071,x
    txa
    dec a
    jsr Util_BitMask
    txa
    ldx z:$01
    sta a:$0009,x
@loc_7E8FC2:
    pla
    pla
    plp
    pld
    rts
