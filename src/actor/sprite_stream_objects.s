; actor/sprite_stream_objects.s
; C1:A185-C1:B033  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Sprite_StreamObject4Tiles, Sprite_StreamObject4EffectTiles, Sprite_StreamObject5Tiles
.export Sprite_StreamObject5EffectTiles, Sprite_StreamObjects3To5Tiles
.export Sprite_StreamObjects6To8Tiles, Sprite_StreamObjects9To11Tiles

; Streams object 4's frame tiles (up to 12 pieces) to VRAM $6680-$68C0, then falls into
; Sprite_StreamObject4EffectTiles. Same scheme as Sprite_StreamObject3Tiles.
Sprite_StreamObject4Tiles:
    lda f:actors+4*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @stream
    brl Sprite_StreamObject4EffectTiles
@stream:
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces3To4
@toEffect2:
    brl Sprite_StreamObject4EffectTiles
@pieces3To4:
    dex
    beq @toEffect2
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces5To6
@toEffect4:
    brl Sprite_StreamObject4EffectTiles
@pieces5To6:
    dex
    beq @toEffect4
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces7To8
@toEffect6:
    brl Sprite_StreamObject4EffectTiles
@pieces7To8:
    dex
    beq @toEffect6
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces9To10
@toEffect8:
    brl Sprite_StreamObject4EffectTiles
@pieces9To10:
    dex
    beq @toEffect8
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces11To12
@toEffect10:
    brl Sprite_StreamObject4EffectTiles
@pieces11To12:
    dex
    beq @toEffect10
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN

; Object 4's effect tiles (up to 10 pieces) to VRAM $6EC0-$70C0, with the trailRestream repeat.
; Restores D. RTL. Also reached by brl from Sprite_StreamAltObject.
Sprite_StreamObject4EffectTiles:
    lda f:actors+4*.sizeof(Actor)+Actor::effectPieceCount
    tax
    bne @stream
    brl @extraTiles
@stream:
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces3To4
@toExtra2:
    brl @extraTiles
@pieces3To4:
    dex
    beq @toExtra2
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces5To6
@toExtra4:
    brl @extraTiles
@pieces5To6:
    dex
    beq @toExtra4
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces7To8
@toExtra6:
    brl @extraTiles
@pieces7To8:
    dex
    beq @toExtra6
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @extraTiles
    dex
    beq @extraTiles
@lastPiecePair:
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@extraTiles:
    lda f:actors+$800+Actor::trailRestream
    tax
    beq @done
    and #$FF00
    sta f:actors+$800+Actor::trailRestream
    ldx #$04
    brl @lastPiecePair
@done:
    pld
    rtl

; Streams object 5's frame tiles (up to 12 pieces) to VRAM $6A00-$6C40, then falls into
; Sprite_StreamObject5EffectTiles. Same scheme as Sprite_StreamObject3Tiles.
Sprite_StreamObject5Tiles:
    lda f:actors+5*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @stream
    brl Sprite_StreamObject5EffectTiles
@stream:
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces3To4
@toEffect2:
    brl Sprite_StreamObject5EffectTiles
@pieces3To4:
    dex
    beq @toEffect2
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces5To6
@toEffect4:
    brl Sprite_StreamObject5EffectTiles
@pieces5To6:
    dex
    beq @toEffect4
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces7To8
@toEffect6:
    brl Sprite_StreamObject5EffectTiles
@pieces7To8:
    dex
    beq @toEffect6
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces9To10
@toEffect8:
    brl Sprite_StreamObject5EffectTiles
@pieces9To10:
    dex
    beq @toEffect8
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces11To12
@toEffect10:
    brl Sprite_StreamObject5EffectTiles
@pieces11To12:
    dex
    beq @toEffect10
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN

; Object 5's effect tiles (up to 10 pieces) to VRAM $7200-$7400, with the trailRestream repeat.
; Restores D. RTL. Also reached by brl from Sprite_StreamAltObject.
Sprite_StreamObject5EffectTiles:
    lda f:actors+5*.sizeof(Actor)+Actor::effectPieceCount
    tax
    bne @stream
    brl @extraTiles
@stream:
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces3To4
@toExtra2:
    brl @extraTiles
@pieces3To4:
    dex
    beq @toExtra2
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces5To6
@toExtra4:
    brl @extraTiles
@pieces5To6:
    dex
    beq @toExtra4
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces7To8
@toExtra6:
    brl @extraTiles
@pieces7To8:
    dex
    beq @toExtra6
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @extraTiles
    dex
    beq @extraTiles
@lastPiecePair:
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@extraTiles:
    lda f:actors+$A00+Actor::trailRestream
    tax
    beq @done
    and #$FF00
    sta f:actors+$A00+Actor::trailRestream
    ldx #$04
    brl @lastPiecePair
@done:
    pld
    rtl

; Handler of Sprite_StreamTiles (9-object maps): streams the frame tiles of objects 3, 4 and 5 from
; tileStreamList: framePieceCount pieces each (up to 4, two 16x16 pieces per DMA pair, bank tileBank)
; to VRAM $6400/$6480/$6600 (rows below at +$100). No effect tiles. D = $4300; restores D. RTL.
Sprite_StreamObjects3To5Tiles:
    lda f:actors+3*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @streamObject3
    brl @testObject4
@streamObject3:
    .a16
    lda #$6400
    sta a:VMADDL
    lda a:tileStreamList+608
    sta z:<A1TL4
    lda a:tileStreamList+610
    sta z:<A1TL5
    lda a:tileStreamList+616
    sta z:<A1TL6
    lda a:tileStreamList+618
    sta z:<A1TL7
    lda f:actors+3*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6500
    sta a:VMADDL
    lda a:tileStreamList+612
    sta z:<A1TL4
    lda a:tileStreamList+614
    sta z:<A1TL5
    lda a:tileStreamList+620
    sta z:<A1TL6
    lda a:tileStreamList+622
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @testObject4
    dex
    beq @testObject4
    lda #$6440
    sta a:VMADDL
    lda a:tileStreamList+624
    sta z:<A1TL4
    lda a:tileStreamList+626
    sta z:<A1TL5
    lda a:tileStreamList+632
    sta z:<A1TL6
    lda a:tileStreamList+634
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6540
    sta a:VMADDL
    lda a:tileStreamList+628
    sta z:<A1TL4
    lda a:tileStreamList+630
    sta z:<A1TL5
    lda a:tileStreamList+636
    sta z:<A1TL6
    lda a:tileStreamList+638
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@testObject4:
    lda f:actors+4*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @streamObject4
    brl @testObject5
@streamObject4:
    lda #$6480
    sta a:VMADDL
    lda a:tileStreamList+640
    sta z:<A1TL4
    lda a:tileStreamList+642
    sta z:<A1TL5
    lda a:tileStreamList+648
    sta z:<A1TL6
    lda a:tileStreamList+650
    sta z:<A1TL7
    lda f:actors+4*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6580
    sta a:VMADDL
    lda a:tileStreamList+644
    sta z:<A1TL4
    lda a:tileStreamList+646
    sta z:<A1TL5
    lda a:tileStreamList+652
    sta z:<A1TL6
    lda a:tileStreamList+654
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @testObject5
    dex
    beq @testObject5
    lda #$64C0
    sta a:VMADDL
    lda a:tileStreamList+656
    sta z:<A1TL4
    lda a:tileStreamList+658
    sta z:<A1TL5
    lda a:tileStreamList+664
    sta z:<A1TL6
    lda a:tileStreamList+666
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$65C0
    sta a:VMADDL
    lda a:tileStreamList+660
    sta z:<A1TL4
    lda a:tileStreamList+662
    sta z:<A1TL5
    lda a:tileStreamList+668
    sta z:<A1TL6
    lda a:tileStreamList+670
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@testObject5:
    lda f:actors+5*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @streamObject5
    brl @done
@streamObject5:
    lda #$6600
    sta a:VMADDL
    lda a:tileStreamList+672
    sta z:<A1TL4
    lda a:tileStreamList+674
    sta z:<A1TL5
    lda a:tileStreamList+680
    sta z:<A1TL6
    lda a:tileStreamList+682
    sta z:<A1TL7
    lda f:actors+5*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6700
    sta a:VMADDL
    lda a:tileStreamList+676
    sta z:<A1TL4
    lda a:tileStreamList+678
    sta z:<A1TL5
    lda a:tileStreamList+684
    sta z:<A1TL6
    lda a:tileStreamList+686
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @done
    dex
    beq @done
    lda #$6640
    sta a:VMADDL
    lda a:tileStreamList+688
    sta z:<A1TL4
    lda a:tileStreamList+690
    sta z:<A1TL5
    lda a:tileStreamList+696
    sta z:<A1TL6
    lda a:tileStreamList+698
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6740
    sta a:VMADDL
    lda a:tileStreamList+692
    sta z:<A1TL4
    lda a:tileStreamList+694
    sta z:<A1TL5
    lda a:tileStreamList+700
    sta z:<A1TL6
    lda a:tileStreamList+702
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@done:
    pld
    rtl

; Same as Sprite_StreamObjects3To5Tiles for objects 6, 7 and 8 (VRAM $6680/$6800/$6880).
Sprite_StreamObjects6To8Tiles:
    lda f:actors+6*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @streamObject6
    brl @testObject7
@streamObject6:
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
    lda f:actors+6*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @testObject7
    dex
    beq @testObject7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@testObject7:
    lda f:actors+7*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @streamObject7
    brl @testObject8
@streamObject7:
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
    lda f:actors+7*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @testObject8
    dex
    beq @testObject8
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@testObject8:
    lda f:actors+8*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @streamObject8
    brl @done
@streamObject8:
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
    lda f:actors+8*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @done
    dex
    beq @done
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@done:
    pld
    rtl

; Same as Sprite_StreamObjects3To5Tiles for objects 9, 10 and 11 (VRAM $6A00/$6A80/$6C00).
Sprite_StreamObjects9To11Tiles:
    lda f:actors+9*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @streamObject9
    brl @testObject10
@streamObject9:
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
    lda f:actors+9*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @testObject10
    dex
    beq @testObject10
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@testObject10:
    lda f:actors+10*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @streamObject10
    brl @testObject11
@streamObject10:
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
    lda f:actors+10*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @testObject11
    dex
    beq @testObject11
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@testObject11:
    lda f:actors+11*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @streamObject11
    brl @done
@streamObject11:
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
    lda f:actors+11*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @done
    dex
    beq @done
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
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
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@done:
    pld
    rtl
