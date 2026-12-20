; boot/boot_7ebf6e.s
; 7E:BF6E-7E:D6D3
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Ppu_InitQueue, Ppu_LoadDefaults, Ppu_GetShadow, Ppu_BeginWrite, Ppu_QueueWrite
.export Ppu_CountQueued, Ppu_FlushQueue, Ppu_CommitShadow, Rng_Below, Rng_Seed, Util_BitMask
.export Util_HighestBit, Util_Fill, Util_Copy, Util_CopyFar, sub_7EC6B1, sub_7EC76D, sub_7EC826
.export sub_7EC870, sub_7EC8C8, sub_7EC9E5, Timer_InitPool, Timer_Alloc, Timer_Free
.export Timer_FreeOwnedBy, Timer_Start, Timer_Stop, Timer_Resume, Timer_TickBeforeVblank
.export Timer_TickRemaining, sub_7ED52F, sub_7ED5C4, sub_7ED5F3, sub_7ED678, sub_7ED6B3

Ppu_InitQueue:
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
    lda #$0000
    ldx #$0060
    jsr Mem_AllocFilled
    stx a:$02E2
    sep #$20
    .a8
    lda #$0F
    sta a:$0000,x
    lda #$30
    sta a:displaySettingByte,x
    lda #$E0
    sta a:$0032,x
    ldx #$0100
    jsr Mem_Alloc
    rep #$20
    .a16
    stx a:$02D6
    txa
    clc
    adc #$0004
    sta a:$02D8
    tax
    ldy #$003E
@loc_7EBFB2:
    clc
    adc #$0004
    sta a:$0000,x
    tax
    dey
    bne @loc_7EBFB2
    stz a:$0000,x
    stz a:$02DE
    lda #$02DE
    sta a:$02E0
    stz a:$02DA
    lda #$02DA
    sta a:$02DC
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

Ppu_LoadDefaults:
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
    lda #$7F
    pha
    plb
    ldx #$6072
    stx z:$02
    lda #$7E
    sta z:$04
    lda #$26
    sta z:$01
@loc_7EBFF9:
    lda [$02]
    jsr Ppu_BeginWrite
    ldy #$0001
    lda [$02],y
    sta a:$0002,x
    stz a:$0003,x
    jsr Ppu_QueueWrite
    ldx z:$02
    inx
    inx
    stx z:$02
    dec z:$01
    bne @loc_7EBFF9
    plb
    pla
    pla
    pla
    pla
    plp
    pld
    rts

Ppu_GetShadow:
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
    ldx a:$02E2
    plb
    plp
    pld
    rts

Ppu_BeginWrite:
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
    ldx a:$02D8
    beq @loc_7EC073
    php
    sei
    and #$00FF
    pha
    lda a:$0000,x
    sta a:$02D8
    pla
    sta a:$0000,x
    txy
    tax
    lda f:effectTileBuffer+16446,x
    and #$00FF
    beq @loc_7EC065
    cmp #$0001
    beq @loc_7EC065
    tax
@loc_7EC065:
    txa
    clc
    adc a:$02E2
    tax
    lda a:$0000,x
    sta a:$0002,y
    tyx
    plp
@loc_7EC073:
    plb
    plp
    pld
    rts

Ppu_CancelWrite:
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
    beq @loc_7EC093
    php
    sei
    lda a:$02D8
    sta a:$0000,x
    stx a:$02D8
    plp
@loc_7EC093:
    plb
    plp
    pld
    rts

Ppu_QueueWrite:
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
    beq @loc_7EC0BE
    php
    sei
    sec
    sbc a:$02D6
    sep #$20
    .a8
    ldy a:$02E0
    sta a:$0001,y
    stz a:$0001,x
    rep #$20
    .a16
    stx a:$02E0
    plp
@loc_7EC0BE:
    plb
    plp
    pld
    rts

Ppu_CountQueued:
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
    ldx #$0000
    ldy #$02DA
@loc_7EC0D5:
    lda a:$0001,y
    and #$00FF
    beq @loc_7EC0E5
    clc
    adc a:$02D6
    tay
    inx
    bra @loc_7EC0D5
@loc_7EC0E5:
    ldy #$02DE
@loc_7EC0E8:
    lda a:$0001,y
    and #$00FF
    beq @loc_7EC0F8
    clc
    adc a:$02D6
    tay
    inx
    bra @loc_7EC0E8
@loc_7EC0F8:
    txa
    plb
    plp
    pld
    rts

Ppu_FlushQueue:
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
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    lda #$2100
    sta z:$01
    lda #$0000
    sta z:$03
    ldy #$02DA
@loc_7EC11E:
    lda a:$0001,y
    and #$00FF
    beq @loc_7EC14E
    clc
    adc a:$02D6
    tay
    pha
    lda a:$0000,y
    and #$00FF
    tax
    lda a:$0002,y
    sep #$20
    .a8
    txy
    sta [$01],y
    lda f:effectTileBuffer+16446,x
    beq @loc_7EC149
    cmp #$01
    bne @loc_7EC146
    iny
@loc_7EC146:
    xba
    sta [$01],y
@loc_7EC149:
    ply
    rep #$20
    .a16
    bra @loc_7EC11E
@loc_7EC14E:
    ldy #$02DE
@loc_7EC151:
    lda a:$0001,y
    and #$00FF
    beq @loc_7EC181
    clc
    adc a:$02D6
    tay
    pha
    lda a:$0000,y
    and #$00FF
    tax
    lda a:$0002,y
    sep #$20
    .a8
    txy
    sta [$01],y
    lda f:effectTileBuffer+16446,x
    beq @loc_7EC17C
    cmp #$01
    bne @loc_7EC179
    iny
@loc_7EC179:
    xba
    sta [$01],y
@loc_7EC17C:
    ply
    rep #$20
    .a16
    bra @loc_7EC151
@loc_7EC181:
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

Ppu_CommitShadow:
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
    lda a:$02E2
    sta z:$01
    ldy #$02DA
@loc_7EC1A3:
    lda a:$0001,y
    and #$00FF
    beq @loc_7EC1E7
    clc
    adc a:$02D6
    tax
    pha
    lda a:$0000,x
    and #$00FF
    tay
    lda a:$0002,x
    sep #$20
    .a8
    sta ($01),y
    tyx
    lda f:effectTileBuffer+16446,x
    beq @loc_7EC1E2
    cmp #$01
    bne @loc_7EC1D0
    iny
    xba
    sta ($01),y
    bra @loc_7EC1E2
@loc_7EC1D0:
    lda ($01),y
    rep #$20
    .a16
    pha
    lda f:effectTileBuffer+16446,x
    and #$00FF
    tay
    pla
    sta ($01),y
    sep #$20
    .a8
@loc_7EC1E2:
    ply
    rep #$20
    .a16
    bra @loc_7EC1A3
@loc_7EC1E7:
    ldy #$02DE
@loc_7EC1EA:
    lda a:$0001,y
    and #$00FF
    beq @loc_7EC23C
    clc
    adc a:$02D6
    tax
    pha
    cpy #$02DE
    beq @loc_7EC206
    lda a:$02D8
    sta a:$0000,y
    sty a:$02D8
@loc_7EC206:
    lda a:$0000,x
    and #$00FF
    tay
    lda a:$0002,x
    sep #$20
    .a8
    sta ($01),y
    tyx
    lda f:effectTileBuffer+16446,x
    beq @loc_7EC237
    cmp #$01
    bne @loc_7EC225
    iny
    xba
    sta ($01),y
    bra @loc_7EC237
@loc_7EC225:
    lda ($01),y
    rep #$20
    .a16
    pha
    lda f:effectTileBuffer+16446,x
    and #$00FF
    tay
    pla
    sta ($01),y
    sep #$20
    .a8
@loc_7EC237:
    ply
    rep #$20
    .a16
    bra @loc_7EC1EA
@loc_7EC23C:
    cpy #$02DE
    beq @loc_7EC24A
    lda a:$02D8
    sta a:$0000,y
    sty a:$02D8
@loc_7EC24A:
    stz a:$02DE
    lda #$02DE
    sta a:$02E0
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

Rng_Step:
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
    xba
    lda a:$02E4
    tay
    sep #$20
    inc a
    cmp #$0F
    bcc @loc_7EC276
    lda #$00
@loc_7EC276:
    sta a:$02E4
    tax
    lda a:$02E5,y
    sec
    sbc a:$02E5,x
    sta a:$02E5,x
    plb
    plp
    pld
    rts

Rng_Below:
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
    rep #$20
    .a16
    and #$00FF
    bne @loc_7EC2A9
    lda #$0100
@loc_7EC2A9:
    sta z:$01
    dec a
    beq @loc_7EC2CD
    tax
    jsr Util_HighestBit
    sec
    sbc #$0008
    eor #$FFFF
    inc a
    tay
    lda #$01FF
@loc_7EC2BE:
    lsr a
    dey
    bne @loc_7EC2BE
    sta z:$03
@loc_7EC2C4:
    jsr Rng_Step
    and z:$03
    cmp z:$01
    bcs @loc_7EC2C4
@loc_7EC2CD:
    plb
    sep #$20
    .a8
    sta $04,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

Rng_Seed:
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
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    txa
    bne @loc_7EC2F3
    lda #$7524
@loc_7EC2F3:
    sta z:$03
@loc_7EC2F5:
    ldx #$02E5
    sep #$20
    .a8
    lda #$0F
    sta z:$01
@loc_7EC2FE:
    rep #$20
    .a16
    lda z:$03
    and #$4001
    beq @loc_7EC316
    eor #$4001
    beq @loc_7EC316
    lda z:$03
    ora #$8000
    lsr a
    sta z:$03
    bra @loc_7EC31B
@loc_7EC316:
    lda z:$03
    lsr a
    sta z:$03
@loc_7EC31B:
    bit #$0001
    beq @loc_7EC2FE
    lsr a
    sep #$20
    .a8
    sta a:$0000,x
    inx
    dec z:$01
    bne @loc_7EC2FE
    sep #$20
    ldx #$02E5
    lda #$0F
    sta z:$01
    lda #$00
@loc_7EC336:
    ora a:$0000,x
    inx
    dec z:$01
    bne @loc_7EC336
    cmp #$FF
    bne @loc_7EC2F5
    stz a:$02E4
    plb
    pla
    pla
    pla
    pla
    plp
    pld
    rts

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
    beq @loc_7EC361
@loc_7EC35D:
    asl a
    dex
    bne @loc_7EC35D
@loc_7EC361:
    tax
    plp
    pld
    rts

Util_HighestBit:
    phd
    php
    rep #$30
    .a16
    .i16
    txa
    ldx #$0010
@loc_7EC36D:
    asl a
    bcs @loc_7EC378
    dex
    bne @loc_7EC36D
    lda #$00FF
    bra @loc_7EC37A
@loc_7EC378:
    txa
    dec a
@loc_7EC37A:
    plp
    pld
    rts

Util_Fill:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    cpy #$0000
    beq @loc_7EC3BC
    sta a:$0000,x
    cpy #$0081
    bcc @loc_7EC39F
    rep #$20
    .a16
    tya
    txy
    iny
    dec a
    sep #$20
    .a8
    beq @loc_7EC3BC
    jsr Util_Copy
    bra @loc_7EC3BC
@loc_7EC39F:
    pha
    tya
    and #$01
    beq @loc_7EC3AB
    pla
    inx
    dey
    beq @loc_7EC3BC
    pha
@loc_7EC3AB:
    lda $01,s
    xba
    pla
    rep #$20
    .a16
@loc_7EC3B1:
    sta a:$0000,x
    inx
    inx
    dey
    dey
    bne @loc_7EC3B1
    sep #$20
    .a8
@loc_7EC3BC:
    plp
    pld
    rts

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
    bne @loc_7EC3D5
    jmp loc_7EC445
@loc_7EC3D5:
    cmp #$0015
    bcc loc_7EC41E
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

loc_7EC3F2:
    php
    .a8
    lda #$7E
    pha
    rep #$20
    .a16
    lda #$C411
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

sub_7EC412:
    plp
    sta z:$05
    dec z:$06
    bne loc_7EC3F2
    plb
    rep #$20
    .a16
    bra loc_7EC445

loc_7EC41E:
    .a16
    bit #$0001
    beq @loc_7EC434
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
    beq loc_7EC445
@loc_7EC434:
    lsr a
    sta z:$05
@loc_7EC437:
    lda a:$0000,x
    sta a:$0000,y
    inx
    inx
    iny
    iny
    dec z:$05
    bne @loc_7EC437

loc_7EC445:
    tsc
    clc
    .a16
    adc #$0006
    tcs
    plp
    pld
    rts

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
    beq loc_7EC4D2
    cmp #$0011
    bcc loc_7EC4B3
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

loc_7EC486:
    php
    .a8
    lda #$7E
    pha
    rep #$20
    .a16
    lda #$C4A5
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

sub_7EC4A6:
    xba
    plp
    xba
    sta z:$10
    dec z:$11
    bne loc_7EC486
    rep #$20
    .a16
    bra loc_7EC4D2

loc_7EC4B3:
    .i16
    ldy #$0000
    .a16
    bit #$0001
    beq @loc_7EC4C7
    sep #$20
    .a8
    lda [$0D],y
    sta [$0A],y
    rep #$20
    .a16
    iny
    dec a
    beq loc_7EC4D2
@loc_7EC4C7:
    lsr a
    tax
@loc_7EC4C9:
    lda [$0D],y
    sta [$0A],y
    iny
    iny
    dex
    bne @loc_7EC4C9

loc_7EC4D2:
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

sub_7EC4DC:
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
    bne @loc_7EC4F2
    jmp loc_7EC57A
@loc_7EC4F2:
    cmp #$0015
    bcc loc_7EC545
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

loc_7EC521:
    php
    rep #$20
    .a16
    lda #$C536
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

sub_7EC537:
    xba
    plp
    xba
    sta z:$05
    dec z:$06
    bne loc_7EC521
    plb
    rep #$20
    .a16
    bra loc_7EC57A

loc_7EC545:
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
    beq @loc_7EC569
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
    beq loc_7EC57A
@loc_7EC569:
    lsr a
    sta z:$05
@loc_7EC56C:
    dex
    dex
    dey
    dey
    lda a:$0000,x
    sta a:$0000,y
    dec z:$05
    bne @loc_7EC56C

loc_7EC57A:
    tsc
    clc
    .a16
    adc #$0006
    tcs
    plp
    pld
    rts

sub_7EC583:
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
    beq @loc_7EC5C5
    clc
    adc z:$01
    sta z:$03
    clc
    adc z:$01
@loc_7EC59E:
    ror a
    and #$FFFE
    tax
    tya
    cmp a:$0000,x
    beq @loc_7EC5C8
    bcc @loc_7EC5B9
    inx
    inx
    stx z:$01
    txa
    cmp z:$03
    beq @loc_7EC5C5
    clc
    adc z:$03
    bra @loc_7EC59E
@loc_7EC5B9:
    stx z:$03
    txa
    cmp z:$01
    beq @loc_7EC5C5
    clc
    adc z:$01
    bra @loc_7EC59E
@loc_7EC5C5:
    ldy #$0000
@loc_7EC5C8:
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_7EC5D1:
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
    beq @loc_7EC60F
    jsr sub_7EC583
    txa
    sec
    sbc z:$01
    lsr a
    sec
    sbc z:$05
    beq @loc_7EC60F
    eor #$FFFF
    inc a
    asl a
    txy
    iny
    iny
    phx
    jsr sub_7EC4DC
    plx
@loc_7EC60F:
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

sub_7EC621:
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
    lda a:$0004,x
    cmp a:$0004,y
    bcc @loc_7EC647
    lda a:$0004,y
@loc_7EC647:
    sta z:$07
    lda a:$0006,x
    cmp a:$0006,y
    bcc @loc_7EC654
    lda a:$0006,y
@loc_7EC654:
    sta z:$09
    lda a:$0000,x
    cmp a:$0000,y
    bcs @loc_7EC661
    lda a:$0000,y
@loc_7EC661:
    cmp z:$07
    bcs @loc_7EC693
    sta z:$03
    lda a:$0002,x
    cmp a:$0002,y
    bcs @loc_7EC672
    lda a:$0002,y
@loc_7EC672:
    cmp z:$09
    bcs @loc_7EC693
    sta z:$05
    ldx z:$01
    lda z:$03
    sta a:$0000,x
    lda z:$05
    sta a:$0002,x
    lda z:$07
    sta a:$0004,x
    lda z:$09
    sta a:$0006,x
    lda #$0001
    bra @loc_7EC6A4
@loc_7EC693:
    ldx z:$01
    stz a:$0000,x
    stz a:$0002,x
    stz a:$0004,x
    stz a:$0006,x
    lda #$0000
@loc_7EC6A4:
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

sub_7EC6B1:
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
    stx a:$02F4
    plb
    plp
    pld
    rts

sub_7EC6CB:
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
    ldy a:$02F4
    beq @loc_7EC70A
    lda #$04
    sta z:$01
@loc_7EC6E2:
    ldx a:$0002,y
    beq @loc_7EC6EC
    phy
    jsr Mem_Free
    ply
@loc_7EC6EC:
    lda a:$0000,y
    beq @loc_7EC6F6
    phy
    jsr sub_7ED678
    ply
@loc_7EC6F6:
    clc
    rep #$20
    .a16
    tya
    adc #$0008
    tay
    sep #$20
    .a8
    dec z:$01
    bne @loc_7EC6E2
    ldx a:$02F4
    jsr Mem_Free
@loc_7EC70A:
    plb
    pla
    pla
    plp
    pld
    rts

sub_7EC710:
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
    adc a:$02F4
    plp
    pld
    rts

sub_7EC73B:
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
    sta z:$01
    stx z:$03
    ldx a:$02F4
@loc_7EC750:
    lda a:$0002,x
    cmp z:$03
    beq @loc_7EC764
    clc
    txa
    adc #$0008
    tax
    dec z:$01
    bne @loc_7EC750
    ldx #$0000
@loc_7EC764:
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_7EC76D:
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
    jsr sub_7EC710
    sta z:$02
    sep #$20
    .a8
    lda z:$01
    and #$03
    ldx #$0800
    cmp #$00
    beq @loc_7EC7A8
    ldx #$1000
    cmp #$01
    beq @loc_7EC7A8
    cmp #$02
    beq @loc_7EC7A8
    ldx #$2000
@loc_7EC7A8:
    phx
    lda #$00
    jsr Mem_AllocFilled
    rep #$20
    .a16
    txa
    ldx z:$02
    sta a:$0002,x
    stz a:$0004,x
    stz a:$0006,x
    pla
    xba
    sep #$20
    .a8
    sta a:$0001,x
    lsr a
    lsr a
    lsr a
    xba
    lda z:$01
    and #$FC
    xba
    jsr sub_7ED5F3
    ldx z:$02
    sta a:$0000,x
    asl a
    asl a
    sta z:$06
    lda z:$01
    and #$03
    ora z:$06
    sta z:$06
    lda z:$01
    lsr a
    lsr a
    and #$03
    sta z:$04
    clc
    adc #$07
    jsr Ppu_BeginWrite
    lda z:$06
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda z:$04
    asl a
    clc
    adc #$0D
    jsr Ppu_BeginWrite
    rep #$20
    .a16
    stz a:$0002,x
    jsr Ppu_QueueWrite
    lda z:$04
    asl a
    clc
    adc #$000E
    jsr Ppu_BeginWrite
    stz a:$0002,x
    jsr Ppu_QueueWrite
    ldy z:$02
    ldx a:$0002,y
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

sub_7EC826:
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
    jsr sub_7EC73B
    stx z:$01
    ldy a:$0002,x
    stz a:$0002,x
    tyx
    jsr Mem_Free
    ldx z:$01
    lda a:$0000,x
    stz a:$0000,x
    jsr sub_7ED678
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_7EC858:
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
    jsr sub_7EC710
    ldy a:$0002,x
    tyx
    plb
    plp
    pld
    rts

sub_7EC870:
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
    jsr sub_7EC73B
    lda a:$0000,x
    and #$00FF
    xba
    asl a
    asl a
    sta z:$01
    lda a:$0001,x
    and #$00FF
    xba
    sta z:$05
    lda #$0001
    jsr Dma_AllocRequest
    lda z:$01
    sta a:$000A,x
    lda z:$03
    sta a:$0002,x
    lda z:$05
    sta a:$0005,x
    sep #$20
    .a8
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

sub_7EC8C8:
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
    stx a:$02F6
    txa
    clc
    adc #$0008
    sta a:$02F8
    tax
    ldy #$001E
@loc_7EC8ED:
    clc
    adc #$0008
    sta a:$0000,x
    tax
    dey
    bne @loc_7EC8ED
    stz a:$0000,x
    stz a:$02FE
    lda #$02FE
    sta a:$0300
    stz a:$02FA
    lda #$02FA
    sta a:$02FC
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_7EC915:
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
    ldx a:$02F8
    beq @loc_7EC936
    php
    sei
    lda a:$0000,x
    sta a:$02F8
    lda #$007F
    sta a:$0003,x
    plp
@loc_7EC936:
    plb
    plp
    pld
    rts

sub_7EC93A:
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
    beq @loc_7EC956
    php
    sei
    lda a:$02F8
    sta a:$0000,x
    stx a:$02F8
    plp
@loc_7EC956:
    plb
    plp
    pld
    rts

sub_7EC95A:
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
    beq @loc_7EC981
    php
    sei
    sec
    sbc a:$02F6
    sep #$20
    .a8
    ldy a:$0300
    sta a:$0000,y
    stz a:$0000,x
    rep #$20
    .a16
    stx a:$0300
    plp
@loc_7EC981:
    plb
    plp
    pld
    rts

sub_7EC985:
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
    lda a:$0004,x
    and #$00FF
    bne @loc_7EC99B
    lda #$0100
@loc_7EC99B:
    cmp #$0004
    bcs @loc_7EC9BE
    sta z:$01
    lda a:$0001,x
    sta z:$02
    sep #$20
    .a8
    lda a:$0003,x
    sta z:$04
    ldy #$0000
@loc_7EC9B1:
    lda a:$0005,x
    sta [$02],y
    inx
    iny
    dec z:$01
    bne @loc_7EC9B1
    bra @loc_7EC9DE
@loc_7EC9BE:
    pha
    ldy a:$0005,x
    phy
    sep #$20
    lda a:$0007,x
    pha
    ldy a:$0001,x
    phy
    lda a:$0003,x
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
@loc_7EC9DE:
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_7EC9E5:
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
@loc_7EC9F9:
    lda a:$0000,x
    and #$00FF
    beq @loc_7ECA0D
    clc
    adc a:$02F6
    tax
    phx
    jsr sub_7EC985
    plx
    bra @loc_7EC9F9
@loc_7ECA0D:
    ldx #$02FE
    lda a:$0000,x
    and #$00FF
    beq @loc_7ECA2F
@loc_7ECA18:
    clc
    adc a:$02F6
    tax
    phx
    jsr sub_7EC985
    plx
    lda a:$0000,x
    pha
    jsr sub_7EC93A
    pla
    and #$00FF
    bne @loc_7ECA18
@loc_7ECA2F:
    stz a:$02FE
    lda #$02FE
    sta a:$0300
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    plp
    pld
    rts

sub_7ECA41:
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
    jsr sub_7ECAF8
    jsr sub_7ECB2B
    plb
    plp
    pld
    rtl

sub_7ECA56:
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

sub_7ECA65:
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
    lda #$0042
    ldx #$0011
    jsr sub_7E809B
    stx z:$07
    lda #$0001
    jsr Dma_AllocRequest
    lda z:$07
    sta a:$000A,x
    lda #$57C0
    sta a:$0002,x
    lda #$0220
    sta a:$0005,x
    sep #$20
    .a8
    lda #$7E
    sta a:$0004,x
    jsr Dma_Submit
    lda #$00
    jsr Pal_Alloc
    phx
    lda #$7E
    xba
    lda #$1E
    ldy #$51A0
    jsr Pal_Load
    plx
    jsr Pal_Upload
    asl a
    asl a
    ora #$20
    sta z:$06
    rep #$20
    .a16
    lda #$0010
    jsr sub_7EC76D
    stx z:$03
    txy
    ldx #$0000
    sep #$20
    .a8
    lda #$1D
    sta z:$01
@loc_7ECACB:
    lda #$20
    sta z:$09
    lda z:$05
@loc_7ECAD1:
    lda f:effectTileBuffer+16584,x
    inx
    sta a:$0000,y
    iny
    lda z:$06
    sta a:$0000,y
    iny
    dec z:$09
    bne @loc_7ECAD1
    dec z:$01
    bne @loc_7ECACB
    ldx z:$03
    jsr sub_7EC870
    rep #$20
    .a16
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

sub_7ECAF8:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr sub_7ECA65
    lda #$30
    jsr Ppu_BeginWrite
    lda #$00
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda #$31
    jsr Ppu_BeginWrite
    lda #$81
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda #$32
    jsr Ppu_BeginWrite
    lda #$FF
    sta a:$0002,x
    jsr Ppu_QueueWrite
    plp
    pld
    rts

sub_7ECB2B:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    ldx #$0168
    jsr Task_WaitMessage
@loc_7ECB37:
    lda #$32
    jsr Ppu_BeginWrite
    lda a:$0002,x
    and #$1F
    beq @loc_7ECB49
    dec a
    ora #$E0
    sta a:$0002,x
@loc_7ECB49:
    jsr Ppu_QueueWrite
    ldx #$0004
    jsr Task_WaitMessage
    bra @loc_7ECB37

sub_7ECB54:
    plp
    pld
    rts

Timer_InitPool:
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
    ldx #$0080
    jsr Mem_AllocFilled
    stx a:$0302
    plb
    plp
    pld
    rts

Timer_FreePool:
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
    ldx a:$0302
    jsr Mem_Free
    plb
    plp
    pld
    rts

Timer_Alloc:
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
    sta z:$01
    ldy #$0020
    ldx a:$0302
    php
    sei
@loc_7ECBA3:
    lda a:$0000,x
    beq @loc_7ECBBA
    clc
    rep #$20
    .a16
    txa
    adc #$0004
    tax
    sep #$20
    .a8
    dey
    bne @loc_7ECBA3
    ldx #$0000
    bra @loc_7ECBC4
@loc_7ECBBA:
    lda z:$01
    sta a:$0001,x
    lda #$01
    sta a:$0000,x
@loc_7ECBC4:
    plp
    plb
    pla
    plp
    pld
    rts

Timer_Free:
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
    stz a:$0000,x
    plb
    plp
    pld
    rts

Timer_FreeOwnedBy:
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
    sta z:$01
    ldy #$0020
    ldx a:$0302
    php
    sei
@loc_7ECBF9:
    lda z:$01
    cmp a:$0001,x
    bne @loc_7ECC03
    stz a:$0000,x
@loc_7ECC03:
    clc
    rep #$20
    .a16
    txa
    adc #$0004
    tax
    sep #$20
    .a8
    dey
    bne @loc_7ECBF9
    plp
    plb
    pla
    plp
    pld
    rts

Timer_Start:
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
    rep #$20
    .a16
    tya
    sta a:$0002,x
    sep #$20
    .a8
    xba
    sta z:$01
    lda #$02
    sta a:$0000,x
    tya
    ora z:$01
    bne @loc_7ECC3E
    lda #$01
    sta a:$0000,x
@loc_7ECC3E:
    plb
    pla
    plp
    pld
    rts

Timer_Stop:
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
    lda #$01
    sta a:$0000,x
    plb
    plp
    pld
    rts

Timer_Resume:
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
    lda #$02
    sta a:$0000,x
    lda a:$0002,x
    ora a:$0003,x
    bne @loc_7ECC74
    lda #$01
    sta a:$0000,x
@loc_7ECC74:
    plb
    plp
    pld
    rts

sub_7ECC78:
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
    lda #$01
    sta a:$0000,x
    plb
    plp
    pld
    rts

Timer_Expire:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    ldx z:$01
    jsr Msg_Alloc
    lda z:$01
    sta a:$0004,x
    tay
    sep #$20
    .a8
    lda #$FF
    sta a:$0002,x
    lda a:$0001,y
    jsr Msg_Send
    ldx z:$01
    lda #$01
    sta a:$0000,x
    pla
    pla
    plp
    pld
    rts

Timer_TickBeforeVblank:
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
    ldx a:$0302
    lda #$20
    sta z:$01
@loc_7ECCCC:
    lda f:SLHV
    lda f:OPVCT
    xba
    lda f:OPVCT
    xba
    cmp #$DE
    bcs @loc_7ECCFB
    lda a:$0000,x
    cmp #$02
    rep #$20
    .a16
    bne @loc_7ECCEF
    dec a:$0002,x
    bne @loc_7ECCEF
    jsr Timer_Expire
@loc_7ECCEF:
    clc
    txa
    adc #$0004
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_7ECCCC
@loc_7ECCFB:
    lda z:$01
    sta a:$0304
    plb
    pla
    plp
    pld
    rts

Timer_TickRemaining:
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
    lda a:$0304
    beq @loc_7ECD48
    sta z:$01
    sec
    sbc #$0020
    eor #$FFFF
    inc a
    asl a
    asl a
    clc
    adc a:$0302
    tax
@loc_7ECD2B:
    lda a:$0000,x
    and #$00FF
    cmp #$0002
    bne @loc_7ECD3E
    dec a:$0002,x
    bne @loc_7ECD3E
    jsr Timer_Expire
@loc_7ECD3E:
    clc
    txa
    adc #$0004
    tax
    dec z:$01
    bne @loc_7ECD2B
@loc_7ECD48:
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

Title_TaskMain:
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
    lda #$0F01
    jsr Spr_Init
    lda #$0000
    ldx #$0100
    ldy #$00E0
    jsr sub_7E87DF
    jsr Title_LoadGraphics
    jsr sub_7ECE62
    jsr sub_7EA4C2
    jsr Title_RunSequence
    jsr sub_7EA4D7
    plb
    plp
    pld
    rtl

Title_DrawTextPage:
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
    lda a:$0310
    sta z:$03
    ldy a:$0306
    lda #$1D
    sta z:$02
@loc_7ECD98:
    lda #$20
    sta z:$01
@loc_7ECD9C:
    lda f:effectTileBuffer+17574,x
    inx
    sta a:$0000,y
    iny
    lda z:$03
    sta a:$0000,y
    iny
    dec z:$01
    bne @loc_7ECD9C
    dec z:$02
    bne @loc_7ECD98
    ldx a:$0306
    jsr sub_7EC870
    pla
    pla
    pla
    plp
    pld
    rts

Title_LoadGraphics:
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
    lda #$46
    ldx #$0080
    jsr sub_7E809B
    lda #$46
    jsr sub_7E81D6
    stx a:$0308
    rep #$20
    .a16
    lda #$0001
    jsr Dma_AllocRequest
    lda #$4000
    sta a:$0002,x
    lda a:$0308
    sta a:$000A,x
    lda #$1000
    sta a:$0005,x
    sep #$20
    .a8
    lda #$7E
    sta a:$0004,x
    jsr Dma_Submit
    lda #$00
    jsr Pal_Alloc
    stx a:$030A
    lda #$7E
    ldy #$5120
    xba
    lda #$1D
    jsr Pal_Load
    ldx a:$030A
    jsr Pal_Upload
    asl a
    asl a
    ora #$20
    sta a:$0310
    lda #$14
    jsr sub_7EC76D
    stx a:$0306
    rep #$20
    .a16
    lda a:$0306
    clc
    adc #$0740
    tax
    jsr sub_7E9716
    sep #$20
    .a8
    lda #$2C
    jsr Ppu_BeginWrite
    lda a:$0002,x
    ora #$02
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda #$05
    jsr Ppu_BeginWrite
    lda #$03
    sta a:$0002,x
    jsr Ppu_QueueWrite
    ldx #$0009
    lda #$00
    jsr Mem_AllocFilled
    stx a:$030C
    pla
    pla
    pla
    plp
    pld
    rts

sub_7ECE62:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    plp
    pld
    rts

sub_7ECE6B:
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
    tya
    asl a
    tay
    stx z:$05
    sec
    sbc z:$05
    bcs @loc_7ECE83
    lda #$0000
@loc_7ECE83:
    lsr a
    sta z:$01
    tya
    clc
    adc z:$05
    cmp #$01C0
    bcc @loc_7ECE92
    lda #$01BF
@loc_7ECE92:
    lsr a
    sta z:$03
    sec
    sbc z:$01
    sta z:$05
    lda #$002C
    jsr Ppu_BeginWrite
    stx z:$07
    ldy a:$030C
    sep #$20
    .a8
    lda z:$01
    beq @loc_7ECF19
    cmp #$80
    bcc @loc_7ECEDD
    phy
    lda a:$0002,x
    and #$EE
    pha
    jsr sub_7EC915
    lda #$7F
    sta a:$0005,x
    pla
    sta a:$0006,x
    lda #$02
    sta a:$0004,x
    rep #$20
    .a16
    lda $01,s
    sta a:$0001,x
    sep #$20
    .a8
    jsr sub_7EC95A
    ldx z:$07
    ply
    iny
    iny
    lda z:$01
    sec
    sbc #$7F
@loc_7ECEDD:
    phy
    pha
    lda a:$0002,x
    and #$EE
    pha
    sta a:$0002,x
    jsr sub_7EC915
    pla
    sta a:$0006,x
    pla
    sta a:$0005,x
    lda #$02
    sta a:$0004,x
    rep #$20
    .a16
    lda $01,s
    sta a:$0001,x
    sep #$20
    .a8
    jsr sub_7EC95A
    ldx z:$07
    ply
    iny
    iny
    lda z:$03
    cmp #$DF
    bcc @loc_7ECF21
    lda z:$05
    beq @loc_7ECF21
    dec z:$05
    dec z:$03
    bra @loc_7ECF21
@loc_7ECF19:
    lda a:$0002,x
    ora #$11
    sta a:$0002,x
@loc_7ECF21:
    lda z:$05
    beq @loc_7ECF7E
    cmp #$80
    bcc @loc_7ECF57
    phy
    lda a:$0002,x
    ora #$11
    pha
    jsr sub_7EC915
    pla
    sta a:$0006,x
    lda #$7F
    sta a:$0005,x
    lda #$02
    sta a:$0004,x
    rep #$20
    .a16
    lda $01,s
    sta a:$0001,x
    sep #$20
    .a8
    jsr sub_7EC95A
    ldx z:$07
    ply
    iny
    iny
    lda z:$05
    sec
    sbc #$7F
@loc_7ECF57:
    phy
    pha
    lda a:$0002,x
    ora #$11
    pha
    jsr sub_7EC915
    pla
    sta a:$0006,x
    pla
    sta a:$0005,x
    lda #$02
    sta a:$0004,x
    rep #$20
    .a16
    lda $01,s
    sta a:$0001,x
    sep #$20
    .a8
    jsr sub_7EC95A
    ply
    iny
    iny
@loc_7ECF7E:
    phy
    jsr sub_7EC915
    ldy z:$07
    lda #$01
    sta a:$0005,x
    lda a:$0002,y
    sta a:$0006,x
    stz a:$0007,x
    lda #$03
    sta a:$0004,x
    rep #$20
    .a16
    lda $01,s
    sta a:$0001,x
    sep #$20
    .a8
    jsr sub_7EC95A
    ply
    ldx z:$07
    jsr Ppu_QueueWrite
    ldx a:$030E
    bne @loc_7ECFD3
    rep #$20
    .a16
    lda #$0005
    jsr Dma_AllocRequest
    stx a:$030E
    lda a:$030C
    sta a:$0002,x
    sep #$20
    .a8
    lda #$00
    sta a:$0000,x
    lda #$2C
    sta a:$0001,x
    lda #$7F
    sta a:$0004,x
    jsr Dma_Submit
@loc_7ECFD3:
    ldx z:$01
    ldy z:$03
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

sub_7ECFE2:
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
    lda a:$0003,x
    sta z:$01
    lda a:$0004,x
    sta z:$02
    jsr Msg_Free
    lda z:$01
    cmp #$01
    beq @loc_7ED01C
    cmp #$02
    beq @loc_7ED01C
    cmp #$04
    beq @loc_7ED01C
    jsr Msg_Alloc
    lda z:$02
    cmp #$04
    bne @loc_7ED014
    lda #$01
    sta a:$0003,x
@loc_7ED014:
    lda a:$0311
    jsr Msg_Send
    lda #$00
@loc_7ED01C:
    sta $02,s
    pla
    pla
    plp
    pld
    rts

sub_7ED023:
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
    lda a:$0002,x
    sta z:$02
    jsr Msg_Free
    ldx #$0318
    lda #$14
    sta z:$01
    lda z:$02
@loc_7ED03D:
    cmp a:$0000,x
    beq @loc_7ED049
    inx
    dec z:$01
    bne @loc_7ED03D
    bra @loc_7ED04C
@loc_7ED049:
    stz a:$0000,x
@loc_7ED04C:
    pla
    pla
    plp
    pld
    rts

sub_7ED051:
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
    lda #$0A
    sta z:$01
    ldx #$0318
@loc_7ED061:
    phx
    lda #$7E
    ldx #$5F1C
    jsr Task_Spawn
    plx
    xba
@loc_7ED06C:
    lda a:$0000,x
    beq @loc_7ED074
    inx
    bra @loc_7ED06C
@loc_7ED074:
    xba
    sta a:$0000,x
    inx
    dec z:$01
    bne @loc_7ED061
    pla
    plp
    pld
    rts

sub_7ED081:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:$0003,x
    pha
    jsr Msg_Free
    pla
    cmp #$01
    beq @loc_7ED098
    stz a:$0312
    bra @loc_7ED0AB
@loc_7ED098:
    jsr Msg_Alloc
    rep #$20
    .a16
    lda a:$0306
    sta a:$0004,x
    sep #$20
    .a8
    lda a:$0312
    jsr Msg_Send
@loc_7ED0AB:
    plp
    pld
    rts

sub_7ED0AE:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Msg_Free
    lda #$05
    jsr Joy_Claim
    lda #$05
    ldx #$F0F0
    jsr Joy_SetMask
    lda #$01
    sta a:$0316
    plp
    pld
    rts

sub_7ED0CC:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:$0317
    bne @loc_7ED121
@loc_7ED0D7:
    lda #$00
    jsr Ppu_BeginWrite
    lda a:$0002,x
    beq @loc_7ED0F1
    dec a:$0002,x
    beq @loc_7ED0F1
    jsr Ppu_QueueWrite
    ldx #$0001
    jsr Task_WaitMessage
    bra @loc_7ED0D7
@loc_7ED0F1:
    ldx #$0000
    jsr Title_DrawTextPage
@loc_7ED0F7:
    lda #$00
    jsr Ppu_BeginWrite
    lda a:$0002,x
    cmp #$0F
    beq @loc_7ED11B
    lda a:$0002,x
    inc a
    sta a:$0002,x
    pha
    jsr Ppu_QueueWrite
    pla
    cmp #$0F
    beq @loc_7ED11B
    ldx #$0001
    jsr Task_WaitMessage
    bra @loc_7ED0F7
@loc_7ED11B:
    ldx #$001E
    jsr Task_WaitMessage
@loc_7ED121:
    lda #$00
    jsr Ppu_BeginWrite
    lda a:$0002,x
    beq @loc_7ED13B
    dec a:$0002,x
    beq @loc_7ED13B
    jsr Ppu_QueueWrite
    ldx #$0004
    jsr Task_WaitMessage
    bra @loc_7ED121
@loc_7ED13B:
    jsr Ppu_QueueWrite
    jsr Task_GetParentId
    pha
    jsr Msg_Alloc
    pla
    jsr Msg_Send
    plp
    pld
    rtl

sub_7ED14C:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:$0314
    bne @loc_7ED17C
    lda a:$0316
    beq @loc_7ED16C
    lda #$80
    sta f:soundCommand
    lda #$20
    sta f:soundOperands
    jsl Sound_Command
@loc_7ED16C:
    lda #$7E
    ldx #$6492
    jsr Task_Spawn
    sta a:$0314
    lda #$05
    jsr Joy_Release
@loc_7ED17C:
    plp
    pld
    rts

Title_WaitFrames:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    bra @loc_7ED18A
@loc_7ED187:
    ldx #$0000
@loc_7ED18A:
    jsr sub_7EAEC4
    cpx #$0000
    beq @loc_7ED1CB
    lda a:$0002,x
    cmp a:$0312
    beq @loc_7ED1BA
    cmp a:$0314
    beq @loc_7ED1BF
    cmp a:$0315
    beq @loc_7ED1C6
    cmp a:$0311
    beq @loc_7ED1AE
    jsr sub_7ED023
    bra @loc_7ED187
@loc_7ED1AE:
    jsr sub_7ECFE2
    cmp #$00
    beq @loc_7ED187
    ldx #$0000
    bra @loc_7ED1D7
@loc_7ED1BA:
    jsr sub_7ED081
    bra @loc_7ED187
@loc_7ED1BF:
    stz a:$0314
    lda #$00
    bra @loc_7ED1D7
@loc_7ED1C6:
    jsr sub_7ED0AE
    bra @loc_7ED187
@loc_7ED1CB:
    cmp #$00
    bne @loc_7ED1D7
    jsr sub_7ED14C
    lda a:$0314
    bne @loc_7ED187
@loc_7ED1D7:
    plp
    pld
    rts

Title_FadeOut:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
@loc_7ED1E0:
    ldx #$0004
    jsr Title_WaitFrames
    cmp #$00
    beq @loc_7ED20A
    lda a:$0314
    bne @loc_7ED1E0
    lda #$00
    jsr Ppu_BeginWrite
    lda a:$0002,x
    cmp #$00
    beq @loc_7ED208
    dec a
    sta a:$0002,x
    pha
    jsr Ppu_QueueWrite
    pla
    cmp #$00
    bne @loc_7ED1E0
@loc_7ED208:
    lda #$01
@loc_7ED20A:
    plp
    pld
    rts

Title_FadeIn:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
@loc_7ED213:
    ldx #$0004
    jsr Title_WaitFrames
    cmp #$00
    beq @loc_7ED23B
    lda a:$0314
    bne @loc_7ED213
    lda #$00
    jsr Ppu_BeginWrite
    lda a:$0002,x
    cmp #$0F
    bcs @loc_7ED23B
    inc a
    sta a:$0002,x
    pha
    jsr Ppu_QueueWrite
    pla
    cmp #$0F
    bcc @loc_7ED213
@loc_7ED23B:
    plp
    pld
    rts

sub_7ED23E:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    ldx #$5F12
    lda #$7E
    jsr Task_Spawn
    sta a:$0311
    ldx #$03A0
    jsr Title_DrawTextPage
    jsr Title_FadeIn
    cmp #$00
    bne @loc_7ED25F
@loc_7ED25C:
    jmp @loc_7ED2F9
@loc_7ED25F:
    lda a:$0316
    bne @loc_7ED273
@loc_7ED264:
    ldx #$0001
    jsr Title_WaitFrames
    cmp #$00
    beq @loc_7ED25C
    lda a:$0316
    beq @loc_7ED264
@loc_7ED273:
    lda #$01
    sta f:soundCommand
    lda #$2D
    sta f:soundOperands
    lda #$0B
    sta f:soundOperands+1
    lda #$0F
    sta f:soundOperands+2
    jsl Sound_Command
    ldx #$7FFF
    jsr Title_WaitFrames
    cmp #$00
    beq @loc_7ED2F9
    jsr Msg_Free
    jsr Msg_Alloc
    lda a:$0311
    jsr Msg_Send
    ldx #$010E
    jsr Title_WaitFrames
    cmp #$00
    beq @loc_7ED2F9
    jsr Title_FadeOut
    cmp #$00
    beq @loc_7ED2F9
    ldx #$0000
    jsr Title_DrawTextPage
    ldx #$001E
    jsr Title_WaitFrames
    cmp #$00
    beq @loc_7ED2F9
    lda #$01
    sta f:soundCommand
    lda #$2C
    sta f:soundOperands
    lda #$0F
    sta f:soundOperands+1
    lda #$0F
    sta f:soundOperands+2
    jsl Sound_Command
    jsr Title_FadeIn
    cmp #$00
    beq @loc_7ED2F9
    lda #$01
    sta a:$0317
    ldx #$5EAA
    lda #$7E
    jsr Task_Spawn
    sta a:$0312
@loc_7ED2F9:
    plp
    pld
    rts

sub_7ED2FC:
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
    lda #$0E
    jsr Ppu_BeginWrite
    lda #$2F
    sta a:$0002,x
    jsr Ppu_QueueWrite
    ldx #$5EA0
    lda #$7E
    jsr Task_Spawn
    sta a:$0312
    ldx #$0000
    stx z:$02
@loc_7ED323:
    ldx z:$02
    inx
    inx
    cpx #$0040
    beq @loc_7ED32E
    bcs @loc_7ED340
@loc_7ED32E:
    stx z:$02
    ldy #$0070
    jsr sub_7ECE6B
    ldx #$0003
    jsr Title_WaitFrames
    cmp #$00
    bne @loc_7ED323
@loc_7ED340:
    sta $03,s
    pla
    pla
    pla
    plp
    pld
    rts

sub_7ED348:
    phd
    php
    rep #$30
    .a16
    .i16
@loc_7ED34C:
    lda #$000E
    jsr Ppu_BeginWrite
    lda a:$0002,x
    dec a
    sta a:$0002,x
    pha
    jsr Ppu_QueueWrite
    pla
    cmp #$FFF0
    beq @loc_7ED371
    ldx #$0008
    jsr Title_WaitFrames
    and #$00FF
    bne @loc_7ED34C
    lda #$0080
@loc_7ED371:
    eor #$0080
    plp
    pld
    rts

sub_7ED377:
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
    ldx #$0040
    stx z:$02
@loc_7ED386:
    ldx z:$02
    inx
    stx z:$02
    ldy #$0070
    jsr sub_7ECE6B
    lda #$01
    cpx #$0010
    beq @loc_7ED3A2
    ldx #$0003
    jsr Title_WaitFrames
    cmp #$00
    bne @loc_7ED386
@loc_7ED3A2:
    sta $03,s
    pla
    pla
    pla
    plp
    pld
    rts

sub_7ED3AA:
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
    ldx a:$030E
    jsr Dma_FreeRequest
    stz a:$030E
    stz a:$030F
    lda #$2C
    jsr Ppu_BeginWrite
    lda a:$0002,x
    and #$FE
    sta a:$0002,x
    jsr Ppu_QueueWrite
    lda #$14
    sta z:$01
    ldx #$0318
@loc_7ED3D6:
    phx
    lda a:$0000,x
    jsr Task_Kill
    plx
    stz a:$0000,x
    inx
    dec z:$01
    bne @loc_7ED3D6
    pla
    plp
    pld
    rts

Title_TaskCleanup:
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
    ldx a:$030E
    beq @loc_7ED3FD
    jsr sub_7ED3AA
@loc_7ED3FD:
    lda a:$0312
    jsr Task_Kill
    lda a:$0311
    jsr Task_Kill
    plb
    plp
    pld
    rtl

sub_7ED40D:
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
    jsr Title_FadeOut
    cmp #$00
    beq @loc_7ED43F
    ldx #$0004
    jsr Title_WaitFrames
    cmp #$00
    beq @loc_7ED43F
    jsr Msg_Alloc
    lda a:$0311
    jsr Msg_Send
    stz a:$0312
    stz a:$0311
    jsr sub_7ED3AA
    ldx #$00B4
    jsr Title_WaitFrames
@loc_7ED43F:
    sta $01,s
    pla
    plp
    pld
    rts

Title_CheckRegion:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda f:STAT78
    and #$10
    cmp #$00
    beq @loc_7ED470
    lda #$00
    jsr Ppu_BeginWrite
    lda #$0F
    sta a:$0002,x
    jsr Ppu_QueueWrite
    ldx a:$0306
    jsr sub_7E8EA6
    ldx a:$0306
    jsr sub_7EC870
@loc_7ED46E:
    bra @loc_7ED46E
@loc_7ED470:
    plp
    pld
    rts

Title_RunSequence:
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
    lda #$7E
    ldx #$649C
    jsr Task_Spawn
    sta a:$0315
    stz a:$0316
    jsr Title_CheckRegion
@loc_7ED48D:
    jsr sub_7ED23E
    cmp #$00
    beq @loc_7ED4F5
    ldx #$0564
    jsr Title_WaitFrames
    cmp #$00
    beq @loc_7ED4F5
    jsr sub_7ED2FC
    cmp #$00
    beq @loc_7ED4F5
    ldx #$00F0
    jsr Title_WaitFrames
    cmp #$00
    beq @loc_7ED4F5
    jsr sub_7ED348
    cmp #$00
    beq @loc_7ED4F5
    ldx #$00C6
    jsr Title_WaitFrames
    cmp #$00
    beq @loc_7ED4F5
    jsr sub_7ED377
    cmp #$00
    beq @loc_7ED4F5
    lda #$02
    sta z:$01
@loc_7ED4CB:
    lda #$03
    sta z:$02
@loc_7ED4CF:
    jsr sub_7ED051
    ldx #$012C
    jsr Title_WaitFrames
    cmp #$00
    beq @loc_7ED4F5
    dec z:$02
    bne @loc_7ED4CF
    ldx #$012C
    jsr Title_WaitFrames
    cmp #$00
    beq @loc_7ED4F5
    dec z:$01
    bne @loc_7ED4CB
    jsr sub_7ED40D
    cmp #$00
    bne @loc_7ED48D
@loc_7ED4F5:
    lda a:$0316
    beq @loc_7ED503
    lda a:$0315
    jsr Task_Kill
    stz a:$0315
@loc_7ED503:
    jsr Title_FadeOut
@loc_7ED506:
    lda a:$0316
    bne @loc_7ED513
    ldx #$0001
    jsr Title_WaitFrames
    bra @loc_7ED506
@loc_7ED513:
    lda a:$0315
    jsr Task_Kill
    lda a:$0311
    beq @loc_7ED527
    jsr Task_Kill
    lda a:$0312
    jsr Task_Kill
@loc_7ED527:
    jsr sub_7ED3AA
    pla
    pla
    plp
    pld
    rts

sub_7ED52F:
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
    ldx a:$0306
    jsr sub_7E8EE0
    ldx a:$0306
    jsr sub_7EC870
    plb
    plp
    pld
    rts

Title_SoundTaskMain:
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
    lda #$00F0
    sta f:soundCommand
    jsl Sound_Init
    jsr Task_GetParentId
    pha
    jsr Msg_Alloc
    pla
    jsr Msg_Send
@loc_7ED56F:
    ldx a:$030A
    bne @loc_7ED57C
    ldx #$0001
    jsr Task_WaitMessage
    bra @loc_7ED56F
@loc_7ED57C:
    ldx a:$030A
    lda #$0B08
    lda #$0002
    jsr Dma_AllocRequest
    lda a:$030A
    clc
    adc #$0010
    sta a:$0002,x
    lda #$0008
    sta a:$0005,x
    sep #$20
    .a8
    lda #$08
    sta a:$000A,x
    lda #$7F
    sta a:$0004,x
    rep #$20
    .a16
    jsr Dma_Submit
    ldx #$0006
    jsr Task_WaitMessage
    bra @loc_7ED57C

sub_7ED5B1:
    plb
    plp
    pld
    rtl

sub_7ED5B5:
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

sub_7ED5C4:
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
    stx a:$032C
    plb
    plp
    pld
    rts

sub_7ED5DE:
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
    ldx a:$032C
    jsr Mem_Free
    plb
    plp
    pld
    rts

sub_7ED5F3:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    lda $07,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    sta z:$02
    xba
    sta z:$04
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$05
    stz z:$06
    lda #$20
    sta z:$01
    lda z:$05
    ldx a:$032C
@loc_7ED620:
    lsr a
    bcs @loc_7ED627
    lsr z:$01
    bra @loc_7ED620
@loc_7ED627:
    lda a:$0000,x
    bne @loc_7ED63E
    stx z:$07
    lda z:$02
    sta z:$03
@loc_7ED632:
    dec z:$03
    beq @loc_7ED64F
    inx
    lda a:$0000,x
    beq @loc_7ED632
    ldx z:$07
@loc_7ED63E:
    clc
    rep #$20
    .a16
    txa
    adc z:$05
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_7ED627
    lda #$FF
    bra @loc_7ED669
@loc_7ED64F:
    lda z:$02
    sta z:$01
    ldx z:$07
    lda z:$04
@loc_7ED657:
    sta a:$0000,x
    inx
    dec z:$01
    bne @loc_7ED657
    rep #$20
    .a16
    lda z:$07
    sec
    sbc a:$032C
    sep #$20
    .a8
@loc_7ED669:
    plb
    rep #$20
    .a16
    sta $07,s
    tsc
    clc
    adc #$0006
    tcs
    pla
    plp
    pld
    rts

sub_7ED678:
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
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:$032C
    tax
    sep #$20
    .a8
    lda #$20
    sta z:$01
    lda a:$0000,x
    ldx a:$032C
@loc_7ED6A1:
    cmp a:$0000,x
    bne @loc_7ED6A9
    stz a:$0000,x
@loc_7ED6A9:
    inx
    dec z:$01
    bne @loc_7ED6A1
    plb
    pla
    plp
    pld
    rts

sub_7ED6B3:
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
    and #$FC00
    xba
    lsr a
    lsr a
    clc
    adc a:$032C
    tax
    lda a:$0000,x
    plb
    plp
    pld
    rts
