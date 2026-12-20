; engine/engine_c0a462.s
; C0:A462-C0:B4FE  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Globe_Show, Field_RunMainLoop, sub_C0B21C, Actor_StartAttackFar, sub_C0B295, sub_C0B29F
.export sub_C0B31F, sub_C0B32A, sub_C0B330

; Field overlay state machine on $52 (called every field frame from Field_RunFrame).
; It scrolls BG3 ($3E/$40), builds a table at 7F:FF00 from C6:7400/C6:7520 that
; Field_NmiUploadHudAndTiles uploads, and in state 5 sets mapChangeState = $80
; (enter the world map) and fades out. Purpose of the sequence not settled.
sub_C0A462:
    sep #$30
    .a8
    .i8
    lda z:$52
    bne @loc_C0A469
@loc_C0A468:
    rts
@loc_C0A469:
    bmi @loc_C0A468
    cmp #$03
    bcs @loc_C0A4CA
    lda z:$3E
    clc
    adc #$08
    sta z:$3E
    beq @loc_C0A488
    cmp #$C0
    bne sub_C0A4EE
    lda z:$52
    cmp #$02
    bcs @loc_C0A48C
    jsr sub_C0A4EE
    jmp sub_C0C059
@loc_C0A488:
    inc z:$52
    bra sub_C0A4EE
@loc_C0A48C:
    stz z:$52
    ldx #$1D
    lda #$00
@loc_C0A492:
    sta a:bgPaletteShadow+2,x
    sta f:bgPaletteCopy+2,x
    dex
    bpl @loc_C0A492
    ldx #$03
@loc_C0A49E:
    lda f:data_D27E00,x
    sta a:bgPaletteShadow+4,x
    sta f:bgPaletteCopy+4,x
    dex
    bpl @loc_C0A49E
    stz z:$3E
    stz z:$40
    lda #$02
    sta z:$EC
@loc_C0A4B4:
    bit z:$EC
    bne @loc_C0A4B4
    lda #$58
    sta a:BG3SC
    stz a:BG3HOFS
    stz a:BG3HOFS
    stz a:BG3VOFS
    stz a:BG3VOFS
    rts
@loc_C0A4CA:
    lda z:$3E
    sec
    sbc #$08
    sta z:$3E
    bne sub_C0A4EE
    lda z:$52
    inc a
    sta z:$52
    cmp #$05
    bcc @loc_C0A4E1
    lda #$00
    sta z:$52
    rts
@loc_C0A4E1:
    lda #$80
    sta z:$FF
    lda #$00
    sta z:$E0
    jsr Fade_Out
    sep #$30

sub_C0A4EE:
    lda z:$52
    lsr a
    bcc @loc_C0A500
    lda z:$3E
    bpl @loc_C0A4F9
    .a8
    eor #$FF
@loc_C0A4F9:
    eor #$7F
    lsr a
    lsr a
    lsr a
    sta z:$40
@loc_C0A500:
    lda z:$52
    cmp #$03
    bcs @loc_C0A51E
    lda z:$3E
    lsr a
    lsr a
    lsr a
    tax
    clc
    adc #$1F
    and #$1F
    tay
    lda z:$52
    cmp #$02
    beq @loc_C0A531
    .i8
    cpx #$18
    bcs @loc_C0A531
    bcc @loc_C0A551
@loc_C0A51E:
    lda z:$3E
    lsr a
    lsr a
    lsr a
    tay
    eor #$1F
    tax
    lda z:$52
    cmp #$04
    beq @loc_C0A531
    cpx #$18
    bcc @loc_C0A54D
@loc_C0A531:
    rep #$20
    .a16
    lda #$0000
    tax
@loc_C0A537:
    sta f:$7FFF00,x
    inx
    inx
    cpx #$24
    bcc @loc_C0A537
    rep #$20
    tya
    clc
    adc #$5D00
    sta z:$74
    sep #$20
    .a8
    rts
@loc_C0A54D:
    lda #$04
    bra @loc_C0A553
@loc_C0A551:
    lda #$00
@loc_C0A553:
    sta z:$04
    rep #$20
    .a16
    tya
    clc
    adc #$5D00
    sta z:$74
    stx z:$02
    rep #$10
    .i16
    ldy #$0000
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
@loc_C0A56C:
    lda f:data_C67400,x
    bpl @loc_C0A576
    lda #$20
    bra @loc_C0A579
@loc_C0A576:
    clc
    adc #$20
@loc_C0A579:
    sta a:$FF00,y
    iny
    iny
    rep #$20
    .a16
    txa
    clc
    adc #$0018
    tax
    sep #$20
    .a8
    cpy #$0024
    bcc @loc_C0A56C
    sep #$10
    .i8
    stz z:$00
    lda z:$02
    lsr a
    ror z:$00
    tax
    ldy #$01
@loc_C0A599:
    lda f:data_C67520,x
    bit z:$00
    bpl @loc_C0A5A5
    lsr a
    lsr a
    lsr a
    lsr a
@loc_C0A5A5:
    and #$0F
    eor z:$04
    sta z:$02
    and #$03
    sta z:$03
    lda z:$02
    and #$0C
    ora #$02
    asl a
    asl a
    ora z:$03
    asl a
    sec
    rol a
    sta a:$FF00,y
    txa
    clc
    adc #$0C
    tax
    iny
    iny
    cpy #$18
    bcc @loc_C0A599
    plb
    rts

; World overview, globe view (Start during flight). Forces blank, Globe_InitPpu
; (BGMODE 7), installs Globe_Nmi in place of the world-map NMI (the old vector
; is kept on the stack), draws the map and runs Globe_Run.
Globe_Show:
    jsr Screen_ForceBlank
    sep #$30
    .a8
    .i8
    lda a:nmiVector
    pha
    lda a:nmiVector+1
    pha
    lda a:nmiVector+2
    pha
    jsr Globe_InitPpu
    jsl Map_InitMarkerSprites
    jsr WorldMap_InstallUnpacker
    jsr Globe_BuildRowTables
    rep #$20
    .a16
    sep #$10
    lda z:$FA
    lsr a
    lsr a
    lsr a
    sta z:$08
    lda z:$FC
    lsr a
    lsr a
    lsr a
    sta z:$0A
    stz z:$1E
    jsr Globe_InstallNmi
    rep #$20
    lda #$0001
    stz z:$0E
    sta z:$0C
    sep #$20
    .a8
    jsr Globe_ClearMap
    jsr Globe_DrawMap
    jmp Globe_Run

; Clears the globe map buffer and recomputes the rotation matrix (Globe_CalcMatrix).
Globe_ClearMap:
    sep #$30
    .a8
    .i8
    inc z:$1E
    sep #$30
    lda #$01
    stz a:WMADDL
    stz a:WMADDM
    sta a:WMADDH
    ldx #$40
    ldy #$00
    lda #$C0
@loc_C0A62C:
    sta a:WMDATA
    iny
    bne @loc_C0A62C
    dex
    bne @loc_C0A62C
    jmp Globe_CalcMatrix

; Copies the jml at Globe_NmiTrampoline to nmiVector ($0100).
Globe_InstallNmi:
    sep #$30
    .a8
    .i8
    ldx #$03
@loc_C0A63C:
    lda a:$A646,x
    sta a:nmiVector,x
    dex
    bpl @loc_C0A63C
    rts

; Data: jml Globe_Nmi, copied to $0100 by Globe_InstallNmi; never executed here.
Globe_NmiTrampoline:
    jml Globe_Nmi

; Globe NMI: Mode 7 matrix, fade, map upload, then C2:A801.
Globe_Nmi:
    rep #$30
    .a16
    .i16
    pha
    phx
    phy
    phd
    phb
    sep #$30
    .a8
    .i8
    lda f:RDNMI
    lda #$00
    pha
    plb
    rep #$20
    .a16
    lda #$0000
    tcd
    lda z:$F4
    inc a
    sta z:$F4
    jsl Globe_UploadMarkerOam
    sep #$20
    .a8
    lda z:$0D
    beq @loc_C0A679
    lda z:$0C
    beq @loc_C0A679
    jsr Globe_NmiFade
    bra @loc_C0A686
@loc_C0A679:
    lda z:$0E
    beq @loc_C0A686
    tay
    inc a
    and #$03
    sta z:$0E
    jsr Globe_NmiUploadMap
@loc_C0A686:
    jsr Globe_NmiSetMatrix
    rep #$30
    .a16
    .i16
    plb
    pld
    ply
    plx
    pla
    rti

; NMI part: writes M7A-M7D and the centre from the values of Globe_CalcMatrix.
Globe_NmiSetMatrix:
    sep #$30
    .a8
    .i8
    lda z:$0E
    beq @loc_C0A698
@loc_C0A697:
    rts
@loc_C0A698:
    lda z:$0D
    beq @loc_C0A697
    lda z:$1E
    bne @loc_C0A697
    stz z:$1F
    lda z:$36
    sta a:M7A
    lda z:$37
    sta a:M7A
    lda z:$36
    sta a:M7D
    lda z:$37
    sta a:M7D
    lda z:$38
    sta a:M7B
    lda z:$39
    sta a:M7B
    lda z:$38
    eor #$FF
    clc
    adc #$01
    sta a:M7C
    lda z:$39
    eor #$FF
    adc #$00
    sta a:M7C
    rts

; NMI part: steps the INIDISP brightness towards the target (fade in / out).
Globe_NmiFade:
    tax
    bmi @loc_C0A6DE
    inc a
    .a8
    and #$3F
    sta z:$0C
    bra @loc_C0A6E4
@loc_C0A6DE:
    inc a
    sta z:$0C
    bne @loc_C0A6E4
    rts
@loc_C0A6E4:
    txa
    cmp #$80
    bcc @loc_C0A6EB
    eor #$FF
@loc_C0A6EB:
    cmp #$40
    bcs @loc_C0A6F4
    lsr a
    lsr a
    sta a:INIDISP
@loc_C0A6F4:
    rts

; NMI part: DMA of the rebuilt globe rows to VRAM.
Globe_NmiUploadMap:
    stz a:VMAIN
    .a8
    lda #$7F
    sta a:A1B7
    rep #$20
    .a16
    lda #$1800
    sta a:DMAP7
    lda #$1556
    sta a:DASL7
    dey
    bne @loc_C0A713
    lda #$0000
    bra @loc_C0A727
@loc_C0A713:
    dey
    bne @loc_C0A71B
    lda #$1555
    bra @loc_C0A727
@loc_C0A71B:
    lda #$2AAA
    .i8
    ldx #$00
    stx a:HDMAEN
    ldx #$01
    stx z:$0D
@loc_C0A727:
    sta a:A1TL7
    sta a:VMADDL
    ldx #$80
    stx a:MDMAEN
    rts

; Globe main loop: input, matrix, wait for NMI; L/R switches to FlatMap_Show, B
; returns to the flight with the saved NMI vector.
Globe_Run:
    sep #$20
    .a8
@loc_C0A735:
    lda a:RDNMI
    bpl @loc_C0A735
@loc_C0A73A:
    lda a:RDNMI
    bmi @loc_C0A73A
    lda #$81
    sta a:NMITIMEN
@loc_C0A744:
    rep #$20
    .a16
    sep #$30
    .a8
    .i8
@loc_C0A748:
    lda z:$0E
    bne @loc_C0A748
    lda z:$0C
    bne @loc_C0A748
@loc_C0A750:
    jsr Globe_HandleInput
    bcs @loc_C0A772
    sep #$20
    cmp #$01
    bcs @loc_C0A76D
    lda #$01
    bit z:$F4
    beq @loc_C0A767
@loc_C0A761:
    bit z:$F4
    bne @loc_C0A761
    bra @loc_C0A750
@loc_C0A767:
    bit z:$F4
    beq @loc_C0A767
    bra @loc_C0A750
@loc_C0A76D:
    jsr Globe_DrawMap
    bra @loc_C0A744
@loc_C0A772:
    sep #$20
    cmp #$01
    bcc @loc_C0A789
    sep #$20
    pla
    sta a:nmiVector+2
    pla
    sta a:nmiVector+1
    pla
    sta a:nmiVector
    jmp FlatMap_Show
@loc_C0A789:
    sep #$20
    pla
    sta a:nmiVector+2
    pla
    sta a:nmiVector+1
    pla
    sta a:nmiVector
    rts
    .incbin "rom/C0A798.bin"

; Globe input: reads the pad and updates the globe angle used by Globe_CalcMatrix.
Globe_HandleInput:
    jsr Joy_PollForLeader
    sep #$30
    .a8
    .i8
    lda #$10
    trb z:$CC
    beq @loc_C0A7E7
    lda #$01
    sec
    rts
@loc_C0A7E7:
    lda #$08
    trb z:$CC
    beq @loc_C0A7F1
    lda #$00
    sec
    rts
@loc_C0A7F1:
    lda z:$43
    and #$03
    beq @loc_C0A803
    lda z:$1F
    bne @loc_C0A803
    inc z:$1F
    jsr WorldMap_Turn
    jsr Globe_CalcMatrix
@loc_C0A803:
    sep #$30
    lda z:$43
    and #$0C
    bne @loc_C0A80D
    clc
    rts
@loc_C0A80D:
    ldx #$0B
    stx z:$5E
    jsr WorldMap_CalcVelocity
    sep #$30
    lda z:$43
    and #$04
    rep #$20
    .a16
    beq @loc_C0A82E
    lda z:$0A
    clc
    adc z:$68
    sta z:$0A
    lda z:$08
    clc
    adc z:$66
    sta z:$08
    bra @loc_C0A83C
@loc_C0A82E:
    lda z:$0A
    sec
    sbc z:$68
    sta z:$0A
    lda z:$08
    sec
    sbc z:$66
    sta z:$08
@loc_C0A83C:
    lda #$0001
    clc
    rts

; PPU set-up for the globe: BGMODE 7, Mode 7 tile data, palette, DMA channel 4
; parameters from C0:A92A.
Globe_InitPpu:
    sep #$30
    .a8
    .i8
    ldy #$06
    stz a:M7A
    sty a:M7A
    ldy #$08
    stz a:M7B
    stz a:M7B
    stz a:M7C
    stz a:M7C
    stz a:M7D
    sty a:M7D
    lda #$80
    sta a:M7SEL
    lda #$01
    sta a:CGWSEL
    lda #$11
    sta a:TM
    lda #$80
    sta a:VMAIN
    stz a:VMADDL
    stz a:VMADDH
    lda #$00
    tay
    ldx #$CE
@loc_C0A87E:
    sta z:$00,x
    dex
    bne @loc_C0A87E
@loc_C0A883:
    ldy #$40
    lda f:data_C64780,x
@loc_C0A889:
    sta a:VMDATAH
    dey
    bne @loc_C0A889
    inc a
    inx
    cpx #$C0
    bcc @loc_C0A883
    ldy #$40
@loc_C0A897:
    stz a:VMDATAH
    dey
    bne @loc_C0A897
    lda #$F1
    sta a:CGADD
    lda #$FF
    sta a:CGDATA
    sta a:CGDATA
    stz a:CGADD
    stz a:CGDATA
    stz a:CGDATA
    sep #$20
    lda #$02
    stz a:M7X
    sta a:M7X
    stz a:M7Y
    sta a:M7Y
    lda #$07
    sta a:BGMODE
    lda #$00
    sta a:CGADSUB
    ldx #$80
    ldy #$90
    lda #$01
    stx a:BG1HOFS
    sta a:BG1HOFS
    sty a:BG1VOFS
    sta a:BG1VOFS
    rep #$20
    .a16
    ldx #$00
    ldy #$7E
@loc_C0A8E5:
    lda a:$A961,x
    asl a
    asl a
    asl a
    sta a:$1180,x
    sta a:$1100,y
    dey
    dey
    inx
    inx
    cpx #$80
    bcc @loc_C0A8E5
    ldx #$00
@loc_C0A8FB:
    lda a:$A932,x
    sta a:$1080,x
    lda a:$A93F,x
    sta a:$1200,x
    inx
    cpx #$30
    bcc @loc_C0A8FB
    ldx #$00
@loc_C0A90E:
    lda a:$A92A,x
    sta a:DMAP4,x
    inx
    inx
    cpx #$08
    bcc @loc_C0A90E
    sep #$20
    .a8
    lda #$B0
    sta a:CGADD
    stz a:CGDATA
    lda #$70
    sta a:CGDATA
    rts

sub_C0A92A:
    rti
    .incbin "rom/C0A92B.bin"

; Rotation / scale matrix of the globe from the current angle.
Globe_CalcMatrix:
    rep #$30
    .a16
    .i16
    lda z:$F6
    jsr WorldMap_LookupSinCos
    jsr WorldMap_SetQuadrantSigns
    sep #$30
    .a8
    .i8
    sep #$30
    stz z:$00
    stz z:$01
    lda #$00
    xba
    lda #$FF
    jsr WorldMap_SetRotationMatrix
    rep #$20
    .a16
    lda z:$36
    asl a
    ror z:$36
    asl a
    sec
    sbc z:$36
    sta z:$36
    lda z:$38
    asl a
    ror z:$38
    asl a
    sec
    sbc z:$38
    sta z:$38
    rts

; Draws the visible part of the world map onto the globe.
Globe_DrawMap:
    rep #$20
    .a16
    stz z:$10
    stz z:$12
    sep #$20
    .a8
    lda #$01
    sta a:WMADDH
@loc_C0AA21:
    sep #$30
    .i8
    lda z:$10
    bpl @loc_C0AA29
    eor #$FE
@loc_C0AA29:
    pha
    eor #$7E
    lsr a
    tax
    lda a:$A798,x
    rep #$20
    .a16
    and #$00FF
    ldx z:$10
    bmi @loc_C0AA3E
    eor #$FFFF
    inc a
@loc_C0AA3E:
    clc
    adc z:$0A
    and #$01FF
    rep #$30
    .i16
    tay
    lda #$0B00
    tcd
    lda #$FE00
    sta a:WMADDL
    jsr WorldMap_UnpackRowAt
    sep #$30
    .a8
    .i8
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    plx
    lda a:$5000,x
    sta z:$02
    lda a:$5080,x
    sta z:$00
    lda z:$10
    xba
    lsr a
    lsr a
    adc #$0040
    sec
    sbc z:$00
    sta f:WMADDL
    sep #$20
    .a8
    lda #$01
    sta f:WMADDH
    rep #$20
    .a16
    lda z:$00
    asl a
    sta z:$04
    tay
    dey
    dey
    rep #$10
    .i16
@loc_C0AA8A:
    lda z:$08
    sec
    sbc ($02),y
    and #$01FF
    tax
    sep #$20
    .a8
    lda a:$FE00,x
    sta f:WMDATA
    rep #$20
    .a16
    dey
    dey
    bpl @loc_C0AA8A
    iny
    iny
@loc_C0AAA4:
    lda ($02),y
    clc
    adc z:$08
    and #$01FF
    tax
    sep #$20
    .a8
    lda a:$FE00,x
    sta f:WMDATA
    rep #$20
    .a16
    iny
    iny
    cpy z:$04
    bcc @loc_C0AAA4
    sep #$30
    .a8
    .i8
    lda #$00
    pha
    plb
    inc z:$10
    inc z:$10
    beq @loc_C0AACD
    jmp @loc_C0AA21
@loc_C0AACD:
    inc z:$0E
    stz z:$1E
    rts

; Builds the per-row lookup tables used by Globe_DrawMap.
Globe_BuildRowTables:
    sep #$10
    .i8
    rep #$20
    .a16
    stz z:$04
    lda #$5100
    sta z:$08
@loc_C0AADD:
    sep #$30
    .a8
    lda z:$05
    eor #$7E
    lsr a
    tax
    lda a:$AB73,x
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    eor #$01FE
    tax
    lda a:$FD22,x
    sta z:$32
    sep #$30
    .a8
    .i8
    lda z:$33
    beq @loc_C0AB01
    lda #$40
    bra @loc_C0AB05
@loc_C0AB01:
    lda z:$32
    lsr a
    lsr a
@loc_C0AB05:
    sta z:$07
    ldx z:$05
    stz z:$06
    ldy #$00
    rep #$20
    .a16
    lda z:$08
    sta f:$7F5000,x
    lda z:$07
    and #$00FF
    sta f:$7F5080,x
    lda z:$08
    sta a:WMADDL
    ldx #$01
    stx a:WMADDH
@loc_C0AB28:
    rep #$20
    tya
    xba
    lsr a
    lsr a
    sta a:WRDIVL
    ldx z:$07
    stx a:WRDIVB
    sep #$20
    .a8
    iny
    cpy z:$07
    bcs @loc_C0AB4F
    nop
    nop
    nop
    nop
    ldx a:RDDIVL
    lda a:$A798,x
    sta a:WMDATA
    stz a:WMDATA
    bra @loc_C0AB28
@loc_C0AB4F:
    ldx #$3F
    lda a:$A798,x
    sta a:WMDATA
    stz a:WMDATA
    rep #$20
    .a16
    lda z:$07
    and #$00FF
    asl a
    clc
    adc z:$08
    sta z:$08
    sep #$20
    .a8
    inc z:$05
    inc z:$05
    bmi @loc_C0AB72
    jmp @loc_C0AADD
@loc_C0AB72:
    rts
    .incbin "rom/C0AB73.bin"

; World overview, flat map (BGMODE 3). Same shape as Globe_Show: blank, PPU set-up,
; FlatMap_Nmi installed, map rendered to VRAM, FlatMap_Run.
FlatMap_Show:
    jsr Screen_ForceBlank
    sep #$30
    .a8
    .i8
    lda a:nmiVector
    pha
    lda a:nmiVector+1
    pha
    lda a:nmiVector+2
    pha
    jsr FlatMap_InitPpu
    jsl Map_InitMarkerSprites
    jsr WorldMap_InstallUnpacker
    rep #$20
    .a16
    sep #$10
    lda z:$FA
    lsr a
    lsr a
    lsr a
    sta z:$08
    lda z:$FC
    lsr a
    lsr a
    lsr a
    sta z:$0A
    stz z:$1E
    jsr FlatMap_InstallNmi
    rep #$20
    lda #$0F00
    sta z:$0C
    stz z:$0E
    sep #$20
    .a8
@loc_C0ABF0:
    lda a:RDNMI
    bpl @loc_C0ABF0
@loc_C0ABF5:
    lda a:RDNMI
    bmi @loc_C0ABF5
    lda #$81
    sta a:NMITIMEN
    jsr FlatMap_Build
    rep #$20
    .a16
    lda z:$0A
    and #$01FE
    cmp #$0180
    bcc @loc_C0AC11
    jsr FlatMap_ShowLowerHalf
@loc_C0AC11:
    jmp FlatMap_Run

; Copies the jml at FlatMap_NmiTrampoline to nmiVector ($0100).
FlatMap_InstallNmi:
    sep #$30
    .a8
    .i8
    ldx #$03
@loc_C0AC18:
    lda a:$AC22,x
    sta a:nmiVector,x
    dex
    bpl @loc_C0AC18
    rts

; Data: jml FlatMap_Nmi, copied to $0100 by FlatMap_InstallNmi.
FlatMap_NmiTrampoline:
    jml FlatMap_Nmi

; Flat map NMI: fade step and the half-screen scroll.
FlatMap_Nmi:
    sep #$20
    .a8
    pha
    phb
    lda #$00
    pha
    plb
    lda a:RDNMI
    inc a:frameCounter
    lda a:$000E
    and a:$000F
    beq @loc_C0AC41
    bmi @loc_C0AC41
    jsr FlatMap_NmiFade
@loc_C0AC41:
    lda #$00
    sta a:$000E
    plb
    pla
    rti

; NMI part: brightness step towards the target.
FlatMap_NmiFade:
    lda a:$000C
    cmp a:$000D
    beq @loc_C0AC5A
    bcs @loc_C0AC56
    inc a
    bra @loc_C0AC57
@loc_C0AC56:
    dec a
@loc_C0AC57:
    sta a:$000C
@loc_C0AC5A:
    sta a:INIDISP
    rts

; Flat map main loop; L/R switches to Globe_Show, B returns to the flight.
FlatMap_Run:
    sep #$30
    .a8
    .i8
    lda #$01
    sta z:$0E
@loc_C0AC64:
    bit z:$0E
    bne @loc_C0AC64
    jsl FlatMap_UploadMarkerOam
    jsr FlatMap_HandleInput
    bcc FlatMap_Run
    cmp #$00
    beq @loc_C0AC86
    sep #$20
    pla
    sta a:nmiVector+2
    pla
    sta a:nmiVector+1
    pla
    sta a:nmiVector
    jmp Globe_Show
@loc_C0AC86:
    sep #$20
    pla
    sta a:nmiVector+2
    pla
    sta a:nmiVector+1
    pla
    sta a:nmiVector
    rts

; Flat map input: chooses between the upper and the lower half of the map.
FlatMap_HandleInput:
    jsr Joy_PollForLeader
    sep #$30
    .a8
    .i8
    lda #$20
    trb z:$CC
    beq @loc_C0ACA4
    lda #$01
    sec
    rts
@loc_C0ACA4:
    lda #$08
    trb z:$CC
    beq @loc_C0ACAE
    lda #$00
    sec
    rts
@loc_C0ACAE:
    lda z:$43
    and #$03
    beq @loc_C0ACCC
    lsr a
    rep #$20
    .a16
    bcc @loc_C0ACC1
    lda z:$08
    clc
    adc #$0004
    bra @loc_C0ACC7
@loc_C0ACC1:
    lda z:$08
    sec
    sbc #$0004
@loc_C0ACC7:
    and #$01FC
    sta z:$08
@loc_C0ACCC:
    sep #$30
    .a8
    lda z:$43
    and #$0C
    bne @loc_C0ACD6
    clc
    rts
@loc_C0ACD6:
    bit #$04
    rep #$20
    .a16
    bne @loc_C0ACFB
    lda z:$0A
    sec
    sbc #$0004
    and #$01FC
    sta z:$0A
    cmp #$01FC
    beq @loc_C0AD12
    cmp #$0080
    bne @loc_C0ACF9
    lda z:$15
    lsr a
    bcc @loc_C0ACF9
@loc_C0ACF6:
    jsr FlatMap_ShowUpperHalf
@loc_C0ACF9:
    clc
    rts
@loc_C0ACFB:
    lda z:$0A
    clc
    adc #$0004
    and #$01FC
    sta z:$0A
    beq @loc_C0ACF6
    cmp #$0180
    bne @loc_C0AD15
    lda z:$15
    lsr a
    bcs @loc_C0ACF9
@loc_C0AD12:
    jsr FlatMap_ShowLowerHalf
@loc_C0AD15:
    clc
    rts

; PPU set-up for the flat map: BGMODE 3 (256-colour BG1).
FlatMap_InitPpu:
    sep #$30
    .a8
    .i8
    lda #$80
    sta a:VMAIN
    tay
    ldx #$CE
@loc_C0AD21:
    stz z:$00,x
    dex
    bne @loc_C0AD21
    stz a:BG1HOFS
    stz a:BG1HOFS
    stz a:BG1VOFS
    stz a:BG1VOFS
    lda #$03
    sta a:BGMODE
    stz a:CGADSUB
    lda #$78
    sta a:BG1SC
    stz a:BG12NBA
    lda #$01
    sta a:CGWSEL
    lda #$11
    sta a:TM
    lda #$80
    sta a:VMAIN
    stz a:A1B7
    rep #$20
    .a16
    stz z:$00
    stz a:VMADDL
    stz a:A1TL7
    lda #$1809
    sta a:DMAP7
    lda #$F000
    sta a:DASL7
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
    rep #$30
    .a16
    .i16
    lda #$7800
    sta a:VMADDL
    ldx #$0000
@loc_C0AD7C:
    stx a:VMDATAL
    inx
    cpx #$03C0
    bcc @loc_C0AD7C
    ldx #$0000
@loc_C0AD88:
    stx a:VMDATAL
    inx
    cpx #$0040
    bcc @loc_C0AD88
    sep #$30
    .a8
    .i8
    ldx #$00
@loc_C0AD95:
    lda f:data_C64780,x
    pha
    and #$07
    sta f:$7FD800,x
    pla
    pha
    and #$38
    sta f:$7FD900,x
    pla
    and #$C0
    lsr a
    lsr a
    sta f:$7FDA00,x
    inx
    cpx #$C0
    bne @loc_C0AD95
    lda #$00
    sta f:$7FD800,x
    sta f:$7FD900,x
    sta f:$7FDA00,x
    lda #$F1
    sta a:CGADD
    lda #$FF
    sta a:CGDATA
    sta a:CGDATA
    lda #$1F
    sta a:CGDATA
    stz a:CGDATA
    stz a:CGADD
    stz a:CGDATA
    stz a:CGDATA
    rts

; Scrolls to the lower half of the map.
FlatMap_ShowLowerHalf:
    sep #$20
    .a8
    lda #$01
    sta z:$15
    rep #$20
    .a16
    lda #$2000
    bra FlatMap_UploadHalf

; Scrolls to the upper half of the map.
FlatMap_ShowUpperHalf:
    sep #$20
    .a8
    stz z:$15
    rep #$20
    .a16
    lda #$1000

FlatMap_UploadHalf:
    sta a:A1TL7
    .a16
    lda #$1801
    sta a:DMAP7
    lda #$1000
    sta a:DASL7
    sep #$20
    .a8
    lda #$7F
    sta a:A1B7
    lda #$80
    sta z:$0E
@loc_C0AE13:
    bit z:$0E
    bne @loc_C0AE13
    lda #$80
    sta a:VMAIN
    stz a:VMADDL
    stz a:VMADDH
    lda #$80
    sta a:MDMAEN
    lda z:$15
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:BG1VOFS
    stz a:BG1VOFS
    rts

; Renders the whole flat map into VRAM, a block row at a time.
FlatMap_RenderAll:
    rep #$20
    .a16
    lda #$001E
    sta z:$12
    lda #$0010
    sta z:$14
    stz z:$10

FlatMap_RenderRows:
    sep #$20
    .a8
    lda #$80
    sta a:VMAIN
    lda #$7F
    sta a:A1B7
    rep #$20
    .a16
    lda #$1801
    sta a:DMAP7
    lda #$0040
    sta a:A1TL7
@loc_C0AE5D:
    sep #$20
    .a8
    lda #$01
    sta a:WMADDH
    rep #$30
    .a16
    .i16
    lda z:$10
    tay
    and #$000F
    xba
    asl a
    clc
    adc #$E000
    sta a:WMADDL
    phb
    rep #$30
    lda #$0B00
    tcd
    jsr WorldMap_UnpackRowAt
    plb
    rep #$30
    lda z:$10
    inc a
    sta z:$10
    and #$000F
    bne @loc_C0AE5D
    jsr FlatMap_RenderBlockRow
    sep #$20
    .a8
    dec z:$12
    bne @loc_C0AE5D
    rts

; Renders one row of 8x8 blocks of the flat map from the world map rows.
FlatMap_RenderBlockRow:
    rep #$20
    .a16
    lda z:$10
    sec
    sbc z:$14
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:VMADDL
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$10
    .i16
    ldy #$0000
@loc_C0AEB2:
    sep #$20
    lda #$00
    xba
    lda a:$E000,y
    tax
    lda a:$D800,x
    sta z:$00
    lda a:$D900,x
    sta z:$01
    lda a:$DA00,x
    sta z:$02
    lda a:$E001,y
    tax
    lda a:$D800,x
    clc
    adc z:$00
    sta z:$00
    lda a:$D900,x
    clc
    adc z:$01
    sta z:$01
    lda a:$DA00,x
    clc
    adc z:$02
    sta z:$02
    lda a:$E200,y
    tax
    lda a:$D800,x
    clc
    adc z:$00
    sta z:$00
    lda a:$D900,x
    clc
    adc z:$01
    sta z:$01
    lda a:$DA00,x
    clc
    adc z:$02
    sta z:$02
    lda a:$E201,y
    tax
    lda a:$D800,x
    clc
    adc z:$00
    lsr a
    lsr a
    sta z:$00
    lda a:$D900,x
    clc
    adc z:$01
    lsr a
    lsr a
    and #$38
    ora z:$00
    sta z:$00
    lda a:$DA00,x
    clc
    adc z:$02
    and #$C0
    ora z:$00
    sta z:$00
    rep #$20
    .a16
    tya
    and #$0030
    asl a
    asl a
    sta z:$02
    tya
    xba
    lsr a
    and #$000E
    ora z:$02
    tax
    sep #$20
    .a8
    lda z:$00
    lsr a
    rol a:$0000,x
    lsr a
    rol a:$0001,x
    lsr a
    rol a:$0010,x
    lsr a
    rol a:$0011,x
    lsr a
    rol a:$0020,x
    lsr a
    rol a:tmShadow,x
    lsr a
    rol a:displaySettingByte,x
    lsr a
    rol a:$0031,x
    rep #$20
    .a16
    tya
    clc
    adc #$0400
    cmp #$2000
    bcs @loc_C0AF71
    tay
    brl @loc_C0AEB2
@loc_C0AF71:
    and #$03FF
    inc a
    inc a
    tay
    and #$003F
    bne @loc_C0AF99
    jsr FlatMap_WaitNmi
    rep #$20
    lda #$0100
    sta f:DASL7
    lda #$0000
    sta f:A1TL7
    sep #$20
    .a8
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
@loc_C0AF99:
    cpy #$0200
    bcs @loc_C0AFA1
    brl @loc_C0AEB2
@loc_C0AFA1:
    plb
    rts

; Requests an NMI and waits for it.
FlatMap_WaitNmi:
    sep #$20
    .a8
    lda #$01
    sta z:$0E
@loc_C0AFA9:
    bit z:$0E
    bne @loc_C0AFA9
    rts

; Builds the flat map: saves VRAM it overwrites, clears it, renders the rows.
FlatMap_Build:
    jsr FlatMap_RenderTopRows
    rep #$20
    .a16
    lda #$2000
    jsr FlatMap_SaveVram
    jsr FlatMap_ClearVram
    jsr FlatMap_RenderAll
    rep #$20
    lda #$1000

; Saves the VRAM area used by the flat map so the flight can be restored.
FlatMap_SaveVram:
    sta a:A1TL7
    .a16
    lda #$3981
    sta a:DMAP7
    lda #$1000
    sta a:DASL7
    sep #$20
    .a8
    lda #$7F
    sta a:A1B7
    lda #$80
    sta z:$0E
@loc_C0AFDE:
    bit z:$0E
    bne @loc_C0AFDE
    stz a:VMADDL
    stz a:VMADDH
    lda #$80
    sta a:VMAIN
    lda a:VMDATAHREAD
    lda a:CGDATAREAD
    lda #$80
    sta a:MDMAEN
    rts

; Renders the first block rows (shown while the rest is built).
FlatMap_RenderTopRows:
    rep #$20
    .a16
    lda #$0002
    sta z:$12
    lda #$01F0
    sta z:$14
    lda #$01E0
    sta z:$10
    brl FlatMap_RenderRows

; Clears the VRAM area used by the flat map.
FlatMap_ClearVram:
    sep #$20
    .a8
    lda #$80
    sta z:$0E
    sta a:VMAIN
@loc_C0B016:
    bit z:$0E
    bne @loc_C0B016
    rep #$20
    .a16
    stz z:$00
    stz a:VMADDL
    stz a:A1TL7
    lda #$1809
    sta a:DMAP7
    lda #$1000
    sta a:DASL7
    sep #$20
    .a8
    stz a:A1B7
    lda #$80
    sta a:MDMAEN
    lda #$FF
    sta z:$0F
    rts

; Field main loop (entered with jmp; never returns). S = $01FF, sei,
; Screen_ForceBlank, Field_ClearDirectPage, Map_Load, C0:E9F8, Trigger_SetupForMap;
; waits for vblank, NMITIMEN = $B1 (NMI + V/H IRQ + auto pad read), then per frame:
; Field_RunFrame, nmiRequest bit 0 and wait for Field_Nmi to clear it, then
; fieldFramePhase = (fieldFramePhase + 1) mod 5.
Field_RunMainLoop:
    rep #$10
    .i16
    ldx #$01FF
    txs
    sei
    jsr Screen_ForceBlank
    jsr Field_ClearDirectPage
    jsr Map_Load
    jsr Party_LoadWeaponGraphics
    jsr Trigger_SetupForMap
    sep #$30
    .a8
    .i8
@loc_C0B057:
    bit a:RDNMI
    bpl @loc_C0B057
    bit a:RDNMI
    lda #$B1
    sta a:NMITIMEN
    lda #$02
    sta z:nmiRequest
@loc_C0B068:
    bit z:nmiRequest
    bne @loc_C0B068
    stz z:fieldFramePhase
    stz z:$57
@loc_C0B070:
    jsr Field_RunFrame
    sep #$20
    lda #$01
    tsb z:nmiRequest
@loc_C0B079:
    bit z:nmiRequest
    bne @loc_C0B079
    lda z:fieldFramePhase
    inc a
    sta z:fieldFramePhase
    cmp #$05
    bcc @loc_C0B08A
    lda #$00
    sta z:fieldFramePhase
@loc_C0B08A:
    bra @loc_C0B070

; One field frame, in this order: C2:C786; Event_UpdateFar (when an event runs,
; only in phase 3); Oam_BeginFrame; the $52 overlay (C0:A462);
; Screen_UpdateEffects; C0:DB1E; Joy_Poll; Field_ApplyPads; C0:D5C0;
; Field_UpdateMapChange; Map_UpdateScrollRequests; C1:B033; C1:BFE0; C2:BAD6;
; C0:EB06; Field_RunPhaseTask; C0:E38E; Oam_HideUnused.
Field_RunFrame:
    jsl Dialogue_RunFrame
    sep #$20
    .a8
    lda z:eventState
    beq @loc_C0B0A0
    lda z:fieldFramePhase
    cmp #$03
    bne @loc_C0B0A0
    jsl Event_UpdateFar
@loc_C0B0A0:
    jsr Oam_BeginFrame
    jsr sub_C0A462
    jsr Screen_UpdateEffects
    jsr Layer_AutoScroll
    jsr Joy_Poll
    jsr Field_ApplyPads
    jsr Field_MoveActors
    jsr Field_UpdateMapChange
    jsr Map_UpdateScrollRequests
    jsl TileAnim_Update
    jsl TileAnim2_Update
    jsl PaletteAnim_Update
    jsr Party_UpdateFrame
    jsr Field_RunPhaseTask
    jsr Object_DrawAll
    brl Oam_HideUnused

; Spreads the slower jobs over the 5 phases: 0 C0:FC8C + C0:E8D7, 1 C0:B102 +
; C0:FCB5, 2 C0:FCDE + Field_HandleMenuButtons, 3 C0:F4AB, 4 C2:C820 (when $2A)
; then C0:F1AE.
Field_RunPhaseTask:
    sep #$20
    .a8
    lda z:fieldFramePhase
    beq @loc_C0B0F0
    dec a
    beq @loc_C0B0F6
    dec a
    beq @loc_C0B0FC
    dec a
    beq @loc_C0B0ED
    lda z:paletteAltSource
    beq @loc_C0B0EA
    jsl Palette_StepTint
@loc_C0B0EA:
    jmp Party_BuildWeaponPiecesSlots12
@loc_C0B0ED:
    jmp Field_AnimateParty
@loc_C0B0F0:
    jsr Field_AnimateObjectsGroup1
    jmp Object_SortDrawLists
@loc_C0B0F6:
    jsr sub_C0B102
    jmp Field_AnimateObjectsGroup2
@loc_C0B0FC:
    jsr Field_AnimateObjectsGroup3
    jmp Field_HandleMenuButtons

sub_C0B102:
    sep #$20
    .a8
    bit z:partyScriptControl
    bvs @loc_C0B109
@loc_C0B108:
    rts
@loc_C0B109:
    rep #$10
    .i16
    ldx #$0A00
    bit z:mapEntityMode
    bmi @loc_C0B115
    ldx #$0400
@loc_C0B115:
    lda f:actors,x
    beq @loc_C0B125
    bmi @loc_C0B125
    lda f:actors+96,x
    cmp #$C0
    bcs @loc_C0B108
@loc_C0B125:
    rep #$20
    .a16
    txa
    sec
    sbc #$0200
    tax
    sep #$20
    .a8
    bpl @loc_C0B115
    lda #$40
    trb z:partyScriptControl
    rts

; Menu buttons of each controller, run in phase 2: opens the ring menu
; (Field_OpenRingMenu) or changes the controller's character (Controller_ToggleCharacter).
Field_HandleMenuButtons:
    sep #$30
    .a8
    .i8
    lda f:eventFlags
    bne @loc_C0B13F
    rts
@loc_C0B13F:
    lda z:eventState
    bne @loc_C0B151
    lda #$10
    trb z:controllerNewButtons
    beq @loc_C0B151
    eor z:joypadHeld
    eor #$A0
    bne @loc_C0B151
    inc z:$2B
@loc_C0B151:
    lda z:screenEffects
    asl a
    asl a
    ora z:mapChangeFlags
    and #$04
    ora z:partyScriptControl
    ora z:mapChangeState
    ora z:eventState
    ora z:$52
    beq @loc_C0B164
    rts
@loc_C0B164:
    ldx #$00
    bit z:joypadHeld+1
    bpl @loc_C0B170
    lda #$F7
    trb z:controllerNewButtons
    bra @loc_C0B191
@loc_C0B170:
    lda z:controllerCharMask
    beq @loc_C0B191
    lda #$04
    trb z:controllerNewButtons
    beq @loc_C0B17D
    brl @loc_C0B207
@loc_C0B17D:
    lda #$40
    trb z:controllerNewButtons
    beq @loc_C0B186
    brl @loc_C0B215
@loc_C0B186:
    lda #$02
    trb z:controllerNewButtons
    beq @loc_C0B191
    ldy #$00
    brl Controller_SwitchCharacter
@loc_C0B191:
    lda #$01
    trb z:controllerNewButtons
    beq @loc_C0B19A
    brl Controller_ToggleCharacter
@loc_C0B19A:
    ldx #$01
    bit z:joypadHeld+3
    bpl @loc_C0B1A6
    lda #$F7
    trb z:controllerNewButtons+1
    bra @loc_C0B1C7
@loc_C0B1A6:
    lda z:controllerCharMask+1
    beq @loc_C0B1C7
    lda #$04
    trb z:controllerNewButtons+1
    beq @loc_C0B1B3
    brl @loc_C0B207
@loc_C0B1B3:
    lda #$40
    trb z:controllerNewButtons+1
    beq @loc_C0B1BC
    brl @loc_C0B215
@loc_C0B1BC:
    lda #$02
    trb z:controllerNewButtons+1
    beq @loc_C0B1C7
    ldy #$01
    brl Controller_SwitchCharacter
@loc_C0B1C7:
    lda #$01
    trb z:controllerNewButtons+1
    beq @loc_C0B1D0
    brl Controller_ToggleCharacter
@loc_C0B1D0:
    ldx #$02
    bit z:joypadHeld+5
    bpl @loc_C0B1DC
    lda #$F7
    trb z:controllerNewButtons+2
    bra @loc_C0B1FD
@loc_C0B1DC:
    lda z:controllerCharMask+2
    beq @loc_C0B1FD
    lda #$04
    trb z:controllerNewButtons+2
    beq @loc_C0B1E9
    brl @loc_C0B207
@loc_C0B1E9:
    lda #$40
    trb z:controllerNewButtons+2
    beq @loc_C0B1F2
    brl @loc_C0B215
@loc_C0B1F2:
    lda #$02
    trb z:controllerNewButtons+2
    beq @loc_C0B1FD
    ldy #$02
    brl Controller_SwitchCharacter
@loc_C0B1FD:
    lda #$01
    trb z:controllerNewButtons+2
    beq @loc_C0B206
    brl Controller_ToggleCharacter
@loc_C0B206:
    rts
@loc_C0B207:
    lda z:controllerCharMask,x
    and #$06
    xba
    lda #$00
    rep #$30
    .a16
    .i16
    tax
    tay
@loc_C0B212:
    brl Field_OpenRingMenu
@loc_C0B215:
    jsl Field_SelectNextCharacter
    bcc @loc_C0B212
    rts

sub_C0B21C:
    rep #$10
    .i16
    .a8
    and #$06
    xba
    lda #$00
    tax
    lda f:actors+96,x
    cmp #$40
    beq @loc_C0B247
    lda f:actors+411,x
    bne @loc_C0B248
    lda f:actors+28,x
    bne @loc_C0B247
    lda f:actors+26,x
    beq @loc_C0B247
    lda #$00
    sta f:actors+26,x
    brl Hud_ClearCharacterRecord
@loc_C0B247:
    rts
@loc_C0B248:
    stz z:$00

; Starts an attack for actor X when it is idle (+$60, +$61, +$1C all zero):
; +$30 = $FF, +$1C = $80, stops it, direction from C1:E40E to +$11, then
; C1:CA04 (through C0:B313).
Actor_StartAttack:
    lda f:actors+96,x
    ora f:actors+97,x
    ora f:actors+28,x
    beq @loc_C0B259
    rts
@loc_C0B259:
    .a8
    lda #$FF
    sta f:actors+48,x
    lda #$80
    sta f:actors+28,x
    lda #$00
    sta f:actors+54,x
    sta f:actors+29,x
    sta f:actors+6,x
    sta f:actors+7,x
    asl z:$00
    jsl sub_C1E40E
    sep #$20
    sta f:actors+17,x
    jsr sub_C0B313
    rts

; Far entry (jml from Ai_RunAndApplyAction for AI_ACTION_ATTACK) with DB = 0.
Actor_StartAttackFar:
    .a8
    lda #$FF
    sta z:$00
    phb
    lda #$00
    pha
    plb
    jsr Actor_StartAttack
    plb
    rtl

sub_C0B295:
    phb
    .a8
    lda #$00
    pha
    plb
    jsr sub_C0B2A7
    plb
    rtl

sub_C0B29F:
    rep #$10
    .i16
    .a8
    and #$06
    xba
    lda #$00
    tax

sub_C0B2A7:
    lda f:actors+28,x
    ora f:actors+97,x
    beq @loc_C0B2B2
    rts
@loc_C0B2B2:
    .a8
    lda #$FF
    sta f:actors+48,x
    lda #$20
    sta f:actors+28,x
    lda #$00
    sta f:actors+54,x
    sta f:actors+6,x
    sta f:actors+7,x
    lda f:actors+401,x
    bit #$02
    beq @loc_C0B2DB
    lda z:frameCounter
    lsr a
    and #$01
    bra @loc_C0B2E2
@loc_C0B2DB:
    clc
    jsl sub_C1E40E
    sep #$20
@loc_C0B2E2:
    sta f:actors+17,x
    jsr sub_C0B313
    lda f:actors+493,x
    bne Hud_ClearCharacterRecord
    lda #$01
    sta f:actors+26,x
    rts

; Resets the HUD record of the character in X (hudCharacters + 16 * n).
Hud_ClearCharacterRecord:
    rep #$20
    .a16
    txa
    xba
    asl a
    asl a
    asl a
    tay
    lda #$2817
    sta a:hudCharacters+6,y
    lda #$0000
    sta a:hudCharacters,y
    sta a:hudCharacters+2,y
    sta a:hudCharacters+3,y
    sep #$20
    .a8
    rts

sub_C0B313:
    phb
    .a8
    lda #$7E
    pha
    plb
    sec
    jsl Character_SetPaletteCycle
    plb
    rts

sub_C0B31F:
    phb
    .a8
    lda #$7E
    pha
    plb
    jsl Party_ReloadWeaponsIfFlagged
    plb
    rts

sub_C0B32A:
    jsr sub_C0B330
    sep #$20
    .a8
    rts

sub_C0B330:
    rep #$10
    .i16
    ldx #$0000
    txy
    lsr a
    bcs @loc_C0B348
    ldx #$0200
    ldy #$0010
    lsr a
    bcs @loc_C0B348
    ldx #$0400
    ldy #$0020
@loc_C0B348:
    lda f:actors+44,x
    beq @loc_C0B35C
    .a8
    lda #$00
    sta f:actors+133,x
    lda f:actors+412,x
    beq @loc_C0B380
    bne @loc_C0B381
@loc_C0B35C:
    cpx #$0000
    bne @loc_C0B369
    lda f:aiChargeLevel
    beq @loc_C0B37C
    bne @loc_C0B381
@loc_C0B369:
    cpx #$0200
    bne @loc_C0B376
    lda f:aiChargeLevel+1
    beq @loc_C0B37C
    bne @loc_C0B381
@loc_C0B376:
    lda f:aiChargeLevel+2
    bne @loc_C0B381
@loc_C0B37C:
    sta f:actors+133,x
@loc_C0B380:
    rts
@loc_C0B381:
    sta z:$01
    lda f:actors+401,x
    and #$02
    ora f:actors+28,x
    ora f:actors+97,x
    ora f:actors+493,x
    bne @loc_C0B380
    lda f:actors+31,x
    dec a
    sta f:actors+31,x
    bmi @loc_C0B3A5
@loc_C0B3A2:
    brl @loc_C0B4CB
@loc_C0B3A5:
    stz z:$00
    lda #$01
    sta f:actors+31,x
    lda z:$01
    xba
    lda #$2C
    rep #$20
    .a16
    cmp f:actors+26,x
    beq @loc_C0B3A2
@loc_C0B3BA:
    lda f:actors+26,x
    xba
    sta z:$02
    sta z:$03
    xba
    sep #$20
    .a8
    inc a
    cmp #$2D
    bcc @loc_C0B3DF
    lda #$A8
    jsr sub_C0BB27
    lda #$00
    xba
    inc a
    sta z:$02
    cmp z:$01
    xba
    bcc @loc_C0B3DF
    lda #$2C
    inc z:$00
@loc_C0B3DF:
    rep #$20
    .a16
    sta f:actors+26,x
    sep #$20
    .a8
    and #$03
    cmp #$01
    bne @loc_C0B3F2
    lda #$A7
    jsr sub_C0BB27
@loc_C0B3F2:
    lda z:$04
    sta a:WRDIVL
    stz a:WRDIVH
    lda #$09
    sta a:WRDIVB
    lda #$00
    xba
    sta f:actors+411,x
    lda z:$02
    clc
    adc #$18
    sta a:hudCharacters+6,y
    lda f:actors+412,x
    clc
    adc #$28
    sta a:hudCharacters+7,y
    tya
    clc
    adc a:RDDIVL
    phy
    tay
    lda z:$03
    asl a
    asl a
    asl a
    clc
    adc z:$03
    adc #$38
    adc a:RDMPYL
    sta a:hudCharacters,y
    xba
    lda z:bgModeShadow
    bit #$04
    bne @loc_C0B44F
    bit #$02
    beq @loc_C0B44F
    cpx #$0000
    beq @loc_C0B44F
    lda #$48
    cpx #$0200
    beq @loc_C0B448
    lda #$90
@loc_C0B448:
    clc
    adc a:hudCharacters,y
    sta a:hudCharacters,y
@loc_C0B44F:
    ply
    xba
    cmp #$40
    bne @loc_C0B465
    lda z:$01
    xba
    lda #$2C
    rep #$20
    .a16
    cmp f:actors+26,x
    beq @loc_C0B465
    brl @loc_C0B3BA
@loc_C0B465:
    sep #$20
    .a8
    lda z:$00
    beq @loc_C0B483
    rep #$20
    .a16
    lda f:data_D27E28
    sta a:hudCharacters+8,y
    sta a:hudCharacters+10,y
    lda f:data_D27E2A
    sta a:hudCharacters+12,y
    sta a:hudCharacters+14,y
    bra @loc_C0B4CB
@loc_C0B483:
    lda z:$02
    asl a
    asl a
    lsr z:$02
    rep #$20
    and #$003F
    tax
    bcc @loc_C0B4AB
    lda f:data_D27E04,x
    sta a:hudCharacters+8,y
    lda f:data_D27E06,x
    sta a:hudCharacters+12,y
    lda f:data_D27E00,x
    sta a:hudCharacters+10,y
    sta a:hudCharacters+14,y
    bra @loc_C0B4CB
@loc_C0B4AB:
    lda f:data_D27E04,x
    sta a:hudCharacters+10,y
    lda f:data_D27E06,x
    sta a:hudCharacters+14,y
    lda #$0000
    cpx #$0000
    beq @loc_C0B4C5
    lda f:data_D27E00,x
@loc_C0B4C5:
    sta a:hudCharacters+8,y
    sta a:hudCharacters+12,y
@loc_C0B4CB:
    rep #$20
    tya
    lsr a
    tax
    lda z:frameCounter
    lsr a
    bcc @loc_C0B4D9
    iny
    iny
    iny
    iny
@loc_C0B4D9:
    lda f:dialogueRequests
    and #$0020
    bne @loc_C0B4EF
    lda a:hudCharacters+8,y
    sta a:bgPaletteShadow+12,x
    lda a:hudCharacters+10,y
    sta a:bgPaletteShadow+14,x
    rts
@loc_C0B4EF:
    lda a:hudCharacters+8,y
    sta f:bgPaletteCopy+12,x
    lda a:hudCharacters+10,y
    sta f:bgPaletteCopy+14,x
    rts
