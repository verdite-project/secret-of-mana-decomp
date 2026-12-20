; engine/engine_c1a185.s
; C1:A185-C1:A991  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export sub_C1A185, loc_C1A3B0, sub_C1A58B, loc_C1A7B6

sub_C1A185:
    lda f:actors+2179
    tax
    bne @loc_C1A18F
    brl loc_C1A3B0
@loc_C1A18F:
    .a16
    lda #$6680
    sta a:VMADDL
    lda a:$0EC0
    sta z:$42
    lda a:$0EC2
    sta z:$52
    lda a:$0EC8
    sta z:$62
    lda a:$0ECA
    sta z:$72
    lda f:actors+2178
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$6780
    sta a:VMADDL
    lda a:$0EC4
    sta z:$42
    lda a:$0EC6
    sta z:$52
    lda a:$0ECC
    sta z:$62
    lda a:$0ECE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A1EF
@loc_C1A1EC:
    brl loc_C1A3B0
@loc_C1A1EF:
    dex
    beq @loc_C1A1EC
    lda #$66C0
    sta a:VMADDL
    lda a:$0ED0
    sta z:$42
    lda a:$0ED2
    sta z:$52
    lda a:$0ED8
    sta z:$62
    lda a:$0EDA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$67C0
    sta a:VMADDL
    lda a:$0ED4
    sta z:$42
    lda a:$0ED6
    sta z:$52
    lda a:$0EDC
    sta z:$62
    lda a:$0EDE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A24A
@loc_C1A247:
    brl loc_C1A3B0
@loc_C1A24A:
    dex
    beq @loc_C1A247
    lda #$6800
    sta a:VMADDL
    lda a:$0EE0
    sta z:$42
    lda a:$0EE2
    sta z:$52
    lda a:$0EE8
    sta z:$62
    lda a:$0EEA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6900
    sta a:VMADDL
    lda a:$0EE4
    sta z:$42
    lda a:$0EE6
    sta z:$52
    lda a:$0EEC
    sta z:$62
    lda a:$0EEE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A2A5
@loc_C1A2A2:
    brl loc_C1A3B0
@loc_C1A2A5:
    dex
    beq @loc_C1A2A2
    lda #$6840
    sta a:VMADDL
    lda a:$0EF0
    sta z:$42
    lda a:$0EF2
    sta z:$52
    lda a:$0EF8
    sta z:$62
    lda a:$0EFA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6940
    sta a:VMADDL
    lda a:$0EF4
    sta z:$42
    lda a:$0EF6
    sta z:$52
    lda a:$0EFC
    sta z:$62
    lda a:$0EFE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A300
@loc_C1A2FD:
    brl loc_C1A3B0
@loc_C1A300:
    dex
    beq @loc_C1A2FD
    lda #$6880
    sta a:VMADDL
    lda a:$0F00
    sta z:$42
    lda a:$0F02
    sta z:$52
    lda a:$0F08
    sta z:$62
    lda a:$0F0A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6980
    sta a:VMADDL
    lda a:$0F04
    sta z:$42
    lda a:$0F06
    sta z:$52
    lda a:$0F0C
    sta z:$62
    lda a:$0F0E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A35B
@loc_C1A358:
    brl loc_C1A3B0
@loc_C1A35B:
    dex
    beq @loc_C1A358
    lda #$68C0
    sta a:VMADDL
    lda a:$0F10
    sta z:$42
    lda a:$0F12
    sta z:$52
    lda a:$0F18
    sta z:$62
    lda a:$0F1A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$69C0
    sta a:VMADDL
    lda a:$0F14
    sta z:$42
    lda a:$0F16
    sta z:$52
    lda a:$0F1C
    sta z:$62
    lda a:$0F1E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN

loc_C1A3B0:
    lda f:actors+2180
    tax
    bne @loc_C1A3BA
    brl @loc_C1A576
@loc_C1A3BA:
    .a16
    lda #$6EC0
    sta a:VMADDL
    lda a:$0DB0
    sta z:$42
    lda a:$0DB2
    sta z:$52
    lda a:$0DB8
    sta z:$62
    lda a:$0DBA
    sta z:$72
    lda #$207E
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$6FC0
    sta a:VMADDL
    lda a:$0DB4
    sta z:$42
    lda a:$0DB6
    sta z:$52
    lda a:$0DBC
    sta z:$62
    lda a:$0DBE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A413
@loc_C1A410:
    brl @loc_C1A576
@loc_C1A413:
    dex
    beq @loc_C1A410
    lda #$7000
    sta a:VMADDL
    lda a:$0DC0
    sta z:$42
    lda a:$0DC2
    sta z:$52
    lda a:$0DC8
    sta z:$62
    lda a:$0DCA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7100
    sta a:VMADDL
    lda a:$0DC4
    sta z:$42
    lda a:$0DC6
    sta z:$52
    lda a:$0DCC
    sta z:$62
    lda a:$0DCE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A46E
@loc_C1A46B:
    brl @loc_C1A576
@loc_C1A46E:
    dex
    beq @loc_C1A46B
    lda #$7040
    sta a:VMADDL
    lda a:$0DD0
    sta z:$42
    lda a:$0DD2
    sta z:$52
    lda a:$0DD8
    sta z:$62
    lda a:$0DDA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7140
    sta a:VMADDL
    lda a:$0DD4
    sta z:$42
    lda a:$0DD6
    sta z:$52
    lda a:$0DDC
    sta z:$62
    lda a:$0DDE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A4C9
@loc_C1A4C6:
    brl @loc_C1A576
@loc_C1A4C9:
    dex
    beq @loc_C1A4C6
    lda #$7080
    sta a:VMADDL
    lda a:$0DE0
    sta z:$42
    lda a:$0DE2
    sta z:$52
    lda a:$0DE8
    sta z:$62
    lda a:$0DEA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7180
    sta a:VMADDL
    lda a:$0DE4
    sta z:$42
    lda a:$0DE6
    sta z:$52
    lda a:$0DEC
    sta z:$62
    lda a:$0DEE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1A576
    dex
    beq @loc_C1A576
@loc_C1A524:
    lda #$70C0
    sta a:VMADDL
    lda a:$0DF0
    sta z:$42
    lda a:$0DF2
    sta z:$52
    lda a:$0DF8
    sta z:$62
    lda a:$0DFA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$71C0
    sta a:VMADDL
    lda a:$0DF4
    sta z:$42
    lda a:$0DF6
    sta z:$52
    lda a:$0DFC
    sta z:$62
    lda a:$0DFE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C1A576:
    lda f:actors+2189
    tax
    beq @loc_C1A589
    and #$FF00
    sta f:actors+2189
    ldx #$04
    brl @loc_C1A524
@loc_C1A589:
    pld
    rtl

sub_C1A58B:
    lda f:actors+2691
    tax
    bne @loc_C1A595
    brl loc_C1A7B6
@loc_C1A595:
    .a16
    lda #$6A00
    sta a:VMADDL
    lda a:$0F20
    sta z:$42
    lda a:$0F22
    sta z:$52
    lda a:$0F28
    sta z:$62
    lda a:$0F2A
    sta z:$72
    lda f:actors+2690
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$6B00
    sta a:VMADDL
    lda a:$0F24
    sta z:$42
    lda a:$0F26
    sta z:$52
    lda a:$0F2C
    sta z:$62
    lda a:$0F2E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A5F5
@loc_C1A5F2:
    brl loc_C1A7B6
@loc_C1A5F5:
    dex
    beq @loc_C1A5F2
    lda #$6A40
    sta a:VMADDL
    lda a:$0F30
    sta z:$42
    lda a:$0F32
    sta z:$52
    lda a:$0F38
    sta z:$62
    lda a:$0F3A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6B40
    sta a:VMADDL
    lda a:$0F34
    sta z:$42
    lda a:$0F36
    sta z:$52
    lda a:$0F3C
    sta z:$62
    lda a:$0F3E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A650
@loc_C1A64D:
    brl loc_C1A7B6
@loc_C1A650:
    dex
    beq @loc_C1A64D
    lda #$6A80
    sta a:VMADDL
    lda a:$0F40
    sta z:$42
    lda a:$0F42
    sta z:$52
    lda a:$0F48
    sta z:$62
    lda a:$0F4A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6B80
    sta a:VMADDL
    lda a:$0F44
    sta z:$42
    lda a:$0F46
    sta z:$52
    lda a:$0F4C
    sta z:$62
    lda a:$0F4E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A6AB
@loc_C1A6A8:
    brl loc_C1A7B6
@loc_C1A6AB:
    dex
    beq @loc_C1A6A8
    lda #$6AC0
    sta a:VMADDL
    lda a:$0F50
    sta z:$42
    lda a:$0F52
    sta z:$52
    lda a:$0F58
    sta z:$62
    lda a:$0F5A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6BC0
    sta a:VMADDL
    lda a:$0F54
    sta z:$42
    lda a:$0F56
    sta z:$52
    lda a:$0F5C
    sta z:$62
    lda a:$0F5E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A706
@loc_C1A703:
    brl loc_C1A7B6
@loc_C1A706:
    dex
    beq @loc_C1A703
    lda #$6C00
    sta a:VMADDL
    lda a:$0F60
    sta z:$42
    lda a:$0F62
    sta z:$52
    lda a:$0F68
    sta z:$62
    lda a:$0F6A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6D00
    sta a:VMADDL
    lda a:$0F64
    sta z:$42
    lda a:$0F66
    sta z:$52
    lda a:$0F6C
    sta z:$62
    lda a:$0F6E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A761
@loc_C1A75E:
    brl loc_C1A7B6
@loc_C1A761:
    dex
    beq @loc_C1A75E
    lda #$6C40
    sta a:VMADDL
    lda a:$0F70
    sta z:$42
    lda a:$0F72
    sta z:$52
    lda a:$0F78
    sta z:$62
    lda a:$0F7A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6D40
    sta a:VMADDL
    lda a:$0F74
    sta z:$42
    lda a:$0F76
    sta z:$52
    lda a:$0F7C
    sta z:$62
    lda a:$0F7E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN

loc_C1A7B6:
    lda f:actors+2692
    tax
    bne @loc_C1A7C0
    brl @loc_C1A97C
@loc_C1A7C0:
    .a16
    lda #$7200
    sta a:VMADDL
    lda a:$0E00
    sta z:$42
    lda a:$0E02
    sta z:$52
    lda a:$0E08
    sta z:$62
    lda a:$0E0A
    sta z:$72
    lda #$207E
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$7300
    sta a:VMADDL
    lda a:$0E04
    sta z:$42
    lda a:$0E06
    sta z:$52
    lda a:$0E0C
    sta z:$62
    lda a:$0E0E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A819
@loc_C1A816:
    brl @loc_C1A97C
@loc_C1A819:
    dex
    beq @loc_C1A816
    lda #$7240
    sta a:VMADDL
    lda a:$0E10
    sta z:$42
    lda a:$0E12
    sta z:$52
    lda a:$0E18
    sta z:$62
    lda a:$0E1A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7340
    sta a:VMADDL
    lda a:$0E14
    sta z:$42
    lda a:$0E16
    sta z:$52
    lda a:$0E1C
    sta z:$62
    lda a:$0E1E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A874
@loc_C1A871:
    brl @loc_C1A97C
@loc_C1A874:
    dex
    beq @loc_C1A871
    lda #$7280
    sta a:VMADDL
    lda a:$0E20
    sta z:$42
    lda a:$0E22
    sta z:$52
    lda a:$0E28
    sta z:$62
    lda a:$0E2A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7380
    sta a:VMADDL
    lda a:$0E24
    sta z:$42
    lda a:$0E26
    sta z:$52
    lda a:$0E2C
    sta z:$62
    lda a:$0E2E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A8CF
@loc_C1A8CC:
    brl @loc_C1A97C
@loc_C1A8CF:
    dex
    beq @loc_C1A8CC
    lda #$72C0
    sta a:VMADDL
    lda a:$0E30
    sta z:$42
    lda a:$0E32
    sta z:$52
    lda a:$0E38
    sta z:$62
    lda a:$0E3A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$73C0
    sta a:VMADDL
    lda a:$0E34
    sta z:$42
    lda a:$0E36
    sta z:$52
    lda a:$0E3C
    sta z:$62
    lda a:$0E3E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1A97C
    dex
    beq @loc_C1A97C
@loc_C1A92A:
    lda #$7400
    sta a:VMADDL
    lda a:$0E40
    sta z:$42
    lda a:$0E42
    sta z:$52
    lda a:$0E48
    sta z:$62
    lda a:$0E4A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7500
    sta a:VMADDL
    lda a:$0E44
    sta z:$42
    lda a:$0E46
    sta z:$52
    lda a:$0E4C
    sta z:$62
    lda a:$0E4E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C1A97C:
    lda f:actors+2701
    tax
    beq @loc_C1A98F
    and #$FF00
    sta f:actors+2701
    ldx #$04
    brl @loc_C1A92A
@loc_C1A98F:
    pld
    rtl
