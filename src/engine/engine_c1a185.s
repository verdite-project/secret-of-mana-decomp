; engine/engine_c1a185.s
; C1:A185-C1:A991  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Sprite_StreamObject4Tiles, Sprite_StreamObject4EffectTiles, Sprite_StreamObject5Tiles
.export Sprite_StreamObject5EffectTiles

; Streams object 4's frame tiles.
Sprite_StreamObject4Tiles:
    lda f:actors+4*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @loc_C1A18F
    brl Sprite_StreamObject4EffectTiles
@loc_C1A18F:
    .a16
    lda #$6680
    sta a:VMADDL
    lda a:tileStreamList+704
    sta z:<A1TL4
    lda a:tileStreamList+706
    sta z:<A1TL5
    lda a:tileStreamList+712
    sta z:<A1TL6
    lda a:tileStreamList+714
    sta z:<A1TL7
    lda f:actors+4*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$6780
    sta a:VMADDL
    lda a:tileStreamList+708
    sta z:<A1TL4
    lda a:tileStreamList+710
    sta z:<A1TL5
    lda a:tileStreamList+716
    sta z:<A1TL6
    lda a:tileStreamList+718
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A1EF
@loc_C1A1EC:
    brl Sprite_StreamObject4EffectTiles
@loc_C1A1EF:
    dex
    beq @loc_C1A1EC
    lda #$66C0
    sta a:VMADDL
    lda a:tileStreamList+720
    sta z:<A1TL4
    lda a:tileStreamList+722
    sta z:<A1TL5
    lda a:tileStreamList+728
    sta z:<A1TL6
    lda a:tileStreamList+730
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$67C0
    sta a:VMADDL
    lda a:tileStreamList+724
    sta z:<A1TL4
    lda a:tileStreamList+726
    sta z:<A1TL5
    lda a:tileStreamList+732
    sta z:<A1TL6
    lda a:tileStreamList+734
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A24A
@loc_C1A247:
    brl Sprite_StreamObject4EffectTiles
@loc_C1A24A:
    dex
    beq @loc_C1A247
    lda #$6800
    sta a:VMADDL
    lda a:tileStreamList+736
    sta z:<A1TL4
    lda a:tileStreamList+738
    sta z:<A1TL5
    lda a:tileStreamList+744
    sta z:<A1TL6
    lda a:tileStreamList+746
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6900
    sta a:VMADDL
    lda a:tileStreamList+740
    sta z:<A1TL4
    lda a:tileStreamList+742
    sta z:<A1TL5
    lda a:tileStreamList+748
    sta z:<A1TL6
    lda a:tileStreamList+750
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A2A5
@loc_C1A2A2:
    brl Sprite_StreamObject4EffectTiles
@loc_C1A2A5:
    dex
    beq @loc_C1A2A2
    lda #$6840
    sta a:VMADDL
    lda a:tileStreamList+752
    sta z:<A1TL4
    lda a:tileStreamList+754
    sta z:<A1TL5
    lda a:tileStreamList+760
    sta z:<A1TL6
    lda a:tileStreamList+762
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6940
    sta a:VMADDL
    lda a:tileStreamList+756
    sta z:<A1TL4
    lda a:tileStreamList+758
    sta z:<A1TL5
    lda a:tileStreamList+764
    sta z:<A1TL6
    lda a:tileStreamList+766
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A300
@loc_C1A2FD:
    brl Sprite_StreamObject4EffectTiles
@loc_C1A300:
    dex
    beq @loc_C1A2FD
    lda #$6880
    sta a:VMADDL
    lda a:tileStreamList+768
    sta z:<A1TL4
    lda a:tileStreamList+770
    sta z:<A1TL5
    lda a:tileStreamList+776
    sta z:<A1TL6
    lda a:tileStreamList+778
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6980
    sta a:VMADDL
    lda a:tileStreamList+772
    sta z:<A1TL4
    lda a:tileStreamList+774
    sta z:<A1TL5
    lda a:tileStreamList+780
    sta z:<A1TL6
    lda a:tileStreamList+782
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A35B
@loc_C1A358:
    brl Sprite_StreamObject4EffectTiles
@loc_C1A35B:
    dex
    beq @loc_C1A358
    lda #$68C0
    sta a:VMADDL
    lda a:tileStreamList+784
    sta z:<A1TL4
    lda a:tileStreamList+786
    sta z:<A1TL5
    lda a:tileStreamList+792
    sta z:<A1TL6
    lda a:tileStreamList+794
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$69C0
    sta a:VMADDL
    lda a:tileStreamList+788
    sta z:<A1TL4
    lda a:tileStreamList+790
    sta z:<A1TL5
    lda a:tileStreamList+796
    sta z:<A1TL6
    lda a:tileStreamList+798
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN

Sprite_StreamObject4EffectTiles:
    lda f:actors+4*.sizeof(Actor)+Actor::effectPieceCount
    tax
    bne @loc_C1A3BA
    brl @loc_C1A576
@loc_C1A3BA:
    .a16
    lda #$6EC0
    sta a:VMADDL
    lda a:tileStreamList+432
    sta z:<A1TL4
    lda a:tileStreamList+434
    sta z:<A1TL5
    lda a:tileStreamList+440
    sta z:<A1TL6
    lda a:tileStreamList+442
    sta z:<A1TL7
    lda #$207E
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$6FC0
    sta a:VMADDL
    lda a:tileStreamList+436
    sta z:<A1TL4
    lda a:tileStreamList+438
    sta z:<A1TL5
    lda a:tileStreamList+444
    sta z:<A1TL6
    lda a:tileStreamList+446
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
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
    lda a:tileStreamList+448
    sta z:<A1TL4
    lda a:tileStreamList+450
    sta z:<A1TL5
    lda a:tileStreamList+456
    sta z:<A1TL6
    lda a:tileStreamList+458
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7100
    sta a:VMADDL
    lda a:tileStreamList+452
    sta z:<A1TL4
    lda a:tileStreamList+454
    sta z:<A1TL5
    lda a:tileStreamList+460
    sta z:<A1TL6
    lda a:tileStreamList+462
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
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
    lda a:tileStreamList+464
    sta z:<A1TL4
    lda a:tileStreamList+466
    sta z:<A1TL5
    lda a:tileStreamList+472
    sta z:<A1TL6
    lda a:tileStreamList+474
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7140
    sta a:VMADDL
    lda a:tileStreamList+468
    sta z:<A1TL4
    lda a:tileStreamList+470
    sta z:<A1TL5
    lda a:tileStreamList+476
    sta z:<A1TL6
    lda a:tileStreamList+478
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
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
    lda a:tileStreamList+480
    sta z:<A1TL4
    lda a:tileStreamList+482
    sta z:<A1TL5
    lda a:tileStreamList+488
    sta z:<A1TL6
    lda a:tileStreamList+490
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7180
    sta a:VMADDL
    lda a:tileStreamList+484
    sta z:<A1TL4
    lda a:tileStreamList+486
    sta z:<A1TL5
    lda a:tileStreamList+492
    sta z:<A1TL6
    lda a:tileStreamList+494
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1A576
    dex
    beq @loc_C1A576
@loc_C1A524:
    lda #$70C0
    sta a:VMADDL
    lda a:tileStreamList+496
    sta z:<A1TL4
    lda a:tileStreamList+498
    sta z:<A1TL5
    lda a:tileStreamList+504
    sta z:<A1TL6
    lda a:tileStreamList+506
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$71C0
    sta a:VMADDL
    lda a:tileStreamList+500
    sta z:<A1TL4
    lda a:tileStreamList+502
    sta z:<A1TL5
    lda a:tileStreamList+508
    sta z:<A1TL6
    lda a:tileStreamList+510
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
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

; Streams object 5's frame tiles.
Sprite_StreamObject5Tiles:
    lda f:actors+5*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @loc_C1A595
    brl Sprite_StreamObject5EffectTiles
@loc_C1A595:
    .a16
    lda #$6A00
    sta a:VMADDL
    lda a:tileStreamList+800
    sta z:<A1TL4
    lda a:tileStreamList+802
    sta z:<A1TL5
    lda a:tileStreamList+808
    sta z:<A1TL6
    lda a:tileStreamList+810
    sta z:<A1TL7
    lda f:actors+5*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$6B00
    sta a:VMADDL
    lda a:tileStreamList+804
    sta z:<A1TL4
    lda a:tileStreamList+806
    sta z:<A1TL5
    lda a:tileStreamList+812
    sta z:<A1TL6
    lda a:tileStreamList+814
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A5F5
@loc_C1A5F2:
    brl Sprite_StreamObject5EffectTiles
@loc_C1A5F5:
    dex
    beq @loc_C1A5F2
    lda #$6A40
    sta a:VMADDL
    lda a:tileStreamList+816
    sta z:<A1TL4
    lda a:tileStreamList+818
    sta z:<A1TL5
    lda a:tileStreamList+824
    sta z:<A1TL6
    lda a:tileStreamList+826
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6B40
    sta a:VMADDL
    lda a:tileStreamList+820
    sta z:<A1TL4
    lda a:tileStreamList+822
    sta z:<A1TL5
    lda a:tileStreamList+828
    sta z:<A1TL6
    lda a:tileStreamList+830
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A650
@loc_C1A64D:
    brl Sprite_StreamObject5EffectTiles
@loc_C1A650:
    dex
    beq @loc_C1A64D
    lda #$6A80
    sta a:VMADDL
    lda a:tileStreamList+832
    sta z:<A1TL4
    lda a:tileStreamList+834
    sta z:<A1TL5
    lda a:tileStreamList+840
    sta z:<A1TL6
    lda a:tileStreamList+842
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6B80
    sta a:VMADDL
    lda a:tileStreamList+836
    sta z:<A1TL4
    lda a:tileStreamList+838
    sta z:<A1TL5
    lda a:tileStreamList+844
    sta z:<A1TL6
    lda a:tileStreamList+846
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A6AB
@loc_C1A6A8:
    brl Sprite_StreamObject5EffectTiles
@loc_C1A6AB:
    dex
    beq @loc_C1A6A8
    lda #$6AC0
    sta a:VMADDL
    lda a:tileStreamList+848
    sta z:<A1TL4
    lda a:tileStreamList+850
    sta z:<A1TL5
    lda a:tileStreamList+856
    sta z:<A1TL6
    lda a:tileStreamList+858
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6BC0
    sta a:VMADDL
    lda a:tileStreamList+852
    sta z:<A1TL4
    lda a:tileStreamList+854
    sta z:<A1TL5
    lda a:tileStreamList+860
    sta z:<A1TL6
    lda a:tileStreamList+862
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A706
@loc_C1A703:
    brl Sprite_StreamObject5EffectTiles
@loc_C1A706:
    dex
    beq @loc_C1A703
    lda #$6C00
    sta a:VMADDL
    lda a:tileStreamList+864
    sta z:<A1TL4
    lda a:tileStreamList+866
    sta z:<A1TL5
    lda a:tileStreamList+872
    sta z:<A1TL6
    lda a:tileStreamList+874
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6D00
    sta a:VMADDL
    lda a:tileStreamList+868
    sta z:<A1TL4
    lda a:tileStreamList+870
    sta z:<A1TL5
    lda a:tileStreamList+876
    sta z:<A1TL6
    lda a:tileStreamList+878
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A761
@loc_C1A75E:
    brl Sprite_StreamObject5EffectTiles
@loc_C1A761:
    dex
    beq @loc_C1A75E
    lda #$6C40
    sta a:VMADDL
    lda a:tileStreamList+880
    sta z:<A1TL4
    lda a:tileStreamList+882
    sta z:<A1TL5
    lda a:tileStreamList+888
    sta z:<A1TL6
    lda a:tileStreamList+890
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6D40
    sta a:VMADDL
    lda a:tileStreamList+884
    sta z:<A1TL4
    lda a:tileStreamList+886
    sta z:<A1TL5
    lda a:tileStreamList+892
    sta z:<A1TL6
    lda a:tileStreamList+894
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN

Sprite_StreamObject5EffectTiles:
    lda f:actors+5*.sizeof(Actor)+Actor::effectPieceCount
    tax
    bne @loc_C1A7C0
    brl @loc_C1A97C
@loc_C1A7C0:
    .a16
    lda #$7200
    sta a:VMADDL
    lda a:tileStreamList+512
    sta z:<A1TL4
    lda a:tileStreamList+514
    sta z:<A1TL5
    lda a:tileStreamList+520
    sta z:<A1TL6
    lda a:tileStreamList+522
    sta z:<A1TL7
    lda #$207E
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$7300
    sta a:VMADDL
    lda a:tileStreamList+516
    sta z:<A1TL4
    lda a:tileStreamList+518
    sta z:<A1TL5
    lda a:tileStreamList+524
    sta z:<A1TL6
    lda a:tileStreamList+526
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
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
    lda a:tileStreamList+528
    sta z:<A1TL4
    lda a:tileStreamList+530
    sta z:<A1TL5
    lda a:tileStreamList+536
    sta z:<A1TL6
    lda a:tileStreamList+538
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7340
    sta a:VMADDL
    lda a:tileStreamList+532
    sta z:<A1TL4
    lda a:tileStreamList+534
    sta z:<A1TL5
    lda a:tileStreamList+540
    sta z:<A1TL6
    lda a:tileStreamList+542
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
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
    lda a:tileStreamList+544
    sta z:<A1TL4
    lda a:tileStreamList+546
    sta z:<A1TL5
    lda a:tileStreamList+552
    sta z:<A1TL6
    lda a:tileStreamList+554
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7380
    sta a:VMADDL
    lda a:tileStreamList+548
    sta z:<A1TL4
    lda a:tileStreamList+550
    sta z:<A1TL5
    lda a:tileStreamList+556
    sta z:<A1TL6
    lda a:tileStreamList+558
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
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
    lda a:tileStreamList+560
    sta z:<A1TL4
    lda a:tileStreamList+562
    sta z:<A1TL5
    lda a:tileStreamList+568
    sta z:<A1TL6
    lda a:tileStreamList+570
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$73C0
    sta a:VMADDL
    lda a:tileStreamList+564
    sta z:<A1TL4
    lda a:tileStreamList+566
    sta z:<A1TL5
    lda a:tileStreamList+572
    sta z:<A1TL6
    lda a:tileStreamList+574
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1A97C
    dex
    beq @loc_C1A97C
@loc_C1A92A:
    lda #$7400
    sta a:VMADDL
    lda a:tileStreamList+576
    sta z:<A1TL4
    lda a:tileStreamList+578
    sta z:<A1TL5
    lda a:tileStreamList+584
    sta z:<A1TL6
    lda a:tileStreamList+586
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7500
    sta a:VMADDL
    lda a:tileStreamList+580
    sta z:<A1TL4
    lda a:tileStreamList+582
    sta z:<A1TL5
    lda a:tileStreamList+588
    sta z:<A1TL6
    lda a:tileStreamList+590
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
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
