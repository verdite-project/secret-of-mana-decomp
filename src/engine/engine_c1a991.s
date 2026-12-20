; engine/engine_c1a991.s
; C1:A991-C1:B93E  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Sprite_StreamObjects3To5Tiles, Sprite_StreamObjects6To8Tiles, Sprite_StreamObjects9To11Tiles
.export TileAnim_Update, TileAnim_Setup, TileAnim2_Setup, Actor_SteerAroundObstacle

; Streams the frame and effect tiles of objects 3-5 (9-object maps).
; Handler of Sprite_StreamTiles; D = $4300, returns with rtl.
Sprite_StreamObjects3To5Tiles:
    lda f:actors+3*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @loc_C1A99B
    brl @loc_C1AA4D
@loc_C1A99B:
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
    ldy #$F0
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
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1AA4D
    dex
    beq @loc_C1AA4D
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
    ldy #$F0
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
    ldy #$F0
    sty a:MDMAEN
@loc_C1AA4D:
    lda f:actors+4*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @loc_C1AA57
    brl @loc_C1AB09
@loc_C1AA57:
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
    ldy #$F0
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
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1AB09
    dex
    beq @loc_C1AB09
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
    ldy #$F0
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
    ldy #$F0
    sty a:MDMAEN
@loc_C1AB09:
    lda f:actors+5*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @loc_C1AB13
    brl @loc_C1ABC5
@loc_C1AB13:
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
    ldy #$F0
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
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1ABC5
    dex
    beq @loc_C1ABC5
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
    ldy #$F0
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
    ldy #$F0
    sty a:MDMAEN
@loc_C1ABC5:
    pld
    rtl

; Streams the frame and effect tiles of objects 6-8 (9-object maps).
Sprite_StreamObjects6To8Tiles:
    lda f:actors+6*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @loc_C1ABD1
    brl @loc_C1AC83
@loc_C1ABD1:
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
    beq @loc_C1AC83
    dex
    beq @loc_C1AC83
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
@loc_C1AC83:
    lda f:actors+7*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @loc_C1AC8D
    brl @loc_C1AD3F
@loc_C1AC8D:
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
    beq @loc_C1AD3F
    dex
    beq @loc_C1AD3F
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
@loc_C1AD3F:
    lda f:actors+8*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @loc_C1AD49
    brl @loc_C1ADFB
@loc_C1AD49:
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
    beq @loc_C1ADFB
    dex
    beq @loc_C1ADFB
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
@loc_C1ADFB:
    pld
    rtl

; Streams the frame and effect tiles of objects 9-11 (9-object maps).
Sprite_StreamObjects9To11Tiles:
    lda f:actors+9*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @loc_C1AE07
    brl @loc_C1AEB9
@loc_C1AE07:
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
    beq @loc_C1AEB9
    dex
    beq @loc_C1AEB9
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
@loc_C1AEB9:
    lda f:actors+10*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @loc_C1AEC3
    brl @loc_C1AF75
@loc_C1AEC3:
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
    beq @loc_C1AF75
    dex
    beq @loc_C1AF75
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
@loc_C1AF75:
    lda f:actors+11*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @loc_C1AF7F
    brl @loc_C1B031
@loc_C1AF7F:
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
    beq @loc_C1B031
    dex
    beq @loc_C1B031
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
@loc_C1B031:
    pld
    rtl

; Per-frame map tile animation: steps every entry of the list at 7F:8000.
; Entered with jsl (Field_RunFrame); D = $0000.
TileAnim_Update:
    sep #$30
    .a8
    .i8
    bit z:tileAnimFlags
    bvs @loc_C1B03A
    rtl
@loc_C1B03A:
    lda z:frameCounter
    and #$07
    asl a
    asl a
    asl a
    tax
    phb
    lda #$7F
    pha
    plb
    jsr TileAnim_StepEntry
    sep #$20
    plb
    lda #$C0
    sta z:tileAnimFlags
    rtl

; Steps one tile animation entry: counts down its delay, then copies the next
; frame's tiles to the VRAM upload list.
TileAnim_StepEntry:
    lda a:.loword(tileAnimEntries+TileAnimEntry::framesAddr+1),x
    bmi @loc_C1B05C
    stz z:tileAnimSource
    stz z:tileAnimSource+1
    rts
@loc_C1B05C:
    lda a:.loword(tileAnimEntries+TileAnimEntry::kind),x
    bmi @loc_C1B0A8
    asl a
    bmi @loc_C1B084
@loc_C1B064:
    rep #$20
    .a16
    lda a:.loword(tileAnimEntries+TileAnimEntry::frameOffset),x
    clc
    adc #$0080
@loc_C1B06D:
    and #$01FF
    sta a:.loword(tileAnimEntries+TileAnimEntry::frameOffset),x
@loc_C1B073:
    clc
    adc a:.loword(tileAnimEntries+TileAnimEntry::framesAddr),x
    sta z:tileAnimSource
    lda a:.loword(tileAnimEntries+TileAnimEntry::vramAddr),x
    ora #$0000
    sta z:tileAnimVram
    sep #$20
    .a8
    rts
@loc_C1B084:
    lda a:.loword(tileAnimEntries+TileAnimEntry::phase),x
    tay
    inc a
    cmp #$06
    bcc @loc_C1B08F
    lda #$00
@loc_C1B08F:
    sta a:.loword(tileAnimEntries+TileAnimEntry::phase),x
    tya
    cmp #$04
    bcc @loc_C1B09F
    bne @loc_C1B09D
    lda #$02
    bra @loc_C1B09F
@loc_C1B09D:
    lda #$01
@loc_C1B09F:
    rep #$20
    .a16
    and #$0003
    xba
    lsr a
    bra @loc_C1B073
@loc_C1B0A8:
    asl a
    bmi @loc_C1B0C8
    lda a:.loword(tileAnimEntries+TileAnimEntry::phase),x
    tay
    inc a
    .a8
    cmp #$03
    bcc @loc_C1B0B6
    lda #$00
@loc_C1B0B6:
    sta a:.loword(tileAnimEntries+TileAnimEntry::phase),x
    .i8
    cpy #$02
    bne @loc_C1B064
    rep #$20
    .a16
    lda a:.loword(tileAnimEntries+TileAnimEntry::frameOffset),x
    sec
    sbc #$0080
    bra @loc_C1B06D
@loc_C1B0C8:
    rep #$20
    lda a:.loword(tileAnimEntries+TileAnimEntry::frameOffset),x
    bne @loc_C1B064
    sep #$20
    .a8
    lda a:.loword(tileAnimEntries+TileAnimEntry::phase),x
    bpl @loc_C1B0E1
    lda z:frameCounter
    adc z:frameCounter+1
    and #$7F
    sta a:.loword(tileAnimEntries+TileAnimEntry::phase),x
    bra @loc_C1B064
@loc_C1B0E1:
    dec a
    sta a:.loword(tileAnimEntries+TileAnimEntry::phase),x
    rep #$20
    .a16
    lda #$0000
    bra @loc_C1B073

; Sets up the list-mode tile animation for a new map (map header byte 0 bit 7).
; Entered with jsl (C0:C481).
TileAnim_Setup:
    sep #$30
    .a8
    .i8
    ldx z:mapHeaderArg
    txa
    bmi @loc_C1B0F6
    stz z:tileAnimFlags
    rtl
@loc_C1B0F6:
    lda #$40
    sta z:tileAnimFlags
    txa
    and #$3F
    tax
    lda f:TileAnim_Sets+1,x
    sec
    sbc f:TileAnim_Sets,x
    asl a
    bne @loc_C1B10C
    lda #$02
@loc_C1B10C:
    sta z:ram_7E0001
    stz z:ram_7E0000
    lda f:TileAnim_Sets,x
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    tax
    ldy #$0000
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    stz a:.loword(tileAnimEntries+$10+TileAnimEntry::framesAddr+1)
    stz a:.loword(tileAnimEntries+$18+TileAnimEntry::framesAddr+1)
    stz a:.loword(tileAnimEntries+$20+TileAnimEntry::framesAddr+1)
    stz a:.loword(tileAnimEntries+$28+TileAnimEntry::framesAddr+1)
    stz a:.loword(tileAnimEntries+$30+TileAnimEntry::framesAddr+1)
    stz a:.loword(tileAnimEntries+$38+TileAnimEntry::framesAddr+1)
@nextEntry:
    lda f:TileAnim_Sets+65,x            ; next entry
    jsr TileAnim_AddEntry
    inx
    inc z:ram_7E0000
    dec z:ram_7E0001
    bne @nextEntry
    plb
    rtl

; Adds one entry to the tile animation list.
TileAnim_AddEntry:
    sta a:.loword(tileAnimEntries),y
    iny
    pha
    .a8
    lda #$00
    sta a:.loword(tileAnimEntries),y
    pla
    iny
    and #$3F
    asl a
    ora #$80
    xba
    lda #$00
    rep #$20
    .a16
    sta a:.loword(tileAnimEntries),y
    iny
    iny
    lda z:ram_7E0000
    and #$0007
    xba
    lsr a
    lsr a
    clc
    adc #$3600
    sta a:.loword(tileAnimEntries),y
    iny
    iny
    lda #$0000
    sta a:.loword(tileAnimEntries),y
    iny
    iny
    sep #$20
    .a8
    rts

; Sets up generated tile animations: reads the records (7F:8200) and builds every
; frame into 7F:8400. Entered with jsl.
TileAnim2_Setup:
    sep #$30
    .a8
    .i8
    ldx z:mapHeaderArg
    txa
    and #$40
    bne @loc_C1B18A
    stz z:tileAnim2Count
    rtl
@loc_C1B18A:
    stz z:tileAnimRecordIndex
    phb
    lda #$7F
    pha
    plb
    txa
    rep #$30
    .a16
    .i16
    and #$003F
    asl a
    tax
    lda f:data_C80602,x
    sec
    sbc f:data_C80600,x
    lsr a
    cmp #$0011
    bcc @loc_C1B1AB
    lda #$0010
@loc_C1B1AB:
    sta z:tileAnimRecordsLeft
    sep #$20
    .a8
    sta z:tileAnim2Count
    rep #$20
    .a16
    lda f:data_C80600,x
    tax
    lda #$8400
    sta z:tileAnimSrcFrame
    stz z:tileAnimRecordOffset
@nextRecord:
    phx
    jsr TileAnim2_BuildFrames
    rep #$30
    plx
    inx
    inx
    dec z:tileAnimRecordsLeft
    bne @nextRecord
    sep #$30
    .a8
    .i8
    plb
    rtl

; Builds the frames for one record. The mode (0-7 on 8px tiles, 8-15 on 16px
; two-tile frames) picks a shift, wave or mirror generator.
TileAnim2_BuildFrames:
    lda f:$C80000,x
    pha
    ldx z:tileAnimRecordOffset
    .a16
    and #$03FF
    asl a
    asl a
    asl a
    asl a
    ora #$0000
    sta a:.loword(tileAnim2Records+TileAnim2Record::vramAddr),x
    pla
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    and #$0F00
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadPending),x
    pla
    lsr a
    lsr a
    and #$0300
    sep #$20
    .a8
    bne @loc_C1B203
    lda #$01
    xba
    lda z:tileAnimRecordIndex
    and #$01
    bra @loc_C1B218
@loc_C1B203:
    xba
    cmp #$03
    bne @loc_C1B211
    sec
    rol a
    xba
    lda z:tileAnimRecordIndex
    and #$07
    bra @loc_C1B218
@loc_C1B211:
    sec
    rol a
    xba
    lda z:tileAnimRecordIndex
    and #$03
@loc_C1B218:
    inc z:tileAnimRecordIndex
    rep #$20
    .a16
    sta a:.loword(tileAnim2Records+TileAnim2Record::delayCounter),x
    lda z:tileAnimSrcFrame
    sta a:.loword(tileAnim2Records+TileAnim2Record::framesAddr),x
    lda #$0000
    sta a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    lda z:tileAnimRecordOffset
    clc
    adc #$0010
    sta z:tileAnimRecordOffset
    lda a:.loword(tileAnim2Records+TileAnim2Record::vramAddr),x
    sep #$20
    .a8
    pha
    lda #$00
    pha
    plb
    lda #$80
    sta a:VMAIN
    pla
    rep #$20
    .a16
    sta a:VMADDL
    lda #$3981
    sta a:DMAP7
    lda z:tileAnimSrcFrame
    sta a:A1TL7
    lda #$00C0
    sta a:DASL7
    lda a:VMDATALREAD
    sep #$30
    .a8
    .i8
    lda #$7F
    sta a:A1B7
    lda #$80
    sta a:MDMAEN
    lda #$7F
    pha
    plb
    lda a:.loword(tileAnim2Records+TileAnim2Record::mode),x
    cmp #$08
    bcc @loc_C1B275
    jmp TileAnim2_BuildWideFrames
@loc_C1B275:
    bra @selectMode
@mode0:
    sep #$30
    ldx #$08
@loc_C1B27B:
    jsr TileAnim2_ShiftEvenRowsLeft
    jsr TileAnim2_ShiftOddRowsLeft
    dex
    bne @loc_C1B27B
    rts
@mode1:
    sep #$30
    ldx #$08
@loc_C1B289:
    jsr TileAnim2_ShiftEvenRowsRight
    jsr TileAnim2_ShiftOddRowsRight
    dex
    bne @loc_C1B289
    rts
@mode2:
    sep #$30
    ldx #$07
@loc_C1B297:
    jsr TileAnim2_ShiftLeft
    dex
    bne @loc_C1B297
    jmp TileAnim2_NextFrame
@mode3:
    sep #$30
    ldx #$07
@loc_C1B2A4:
    jsr TileAnim2_ShiftRight
    dex
    bne @loc_C1B2A4
    jmp TileAnim2_NextFrame
@selectMode:
    cmp #$04
    bcs @loc_C1B2BF
    cmp #$00
    beq @mode0
    cmp #$01
    beq @mode1
    cmp #$02
    beq @mode2
    bra @mode3
@loc_C1B2BF:
    beq @loc_C1B2CB
    cmp #$05
    beq @loc_C1B2CE
    cmp #$06
    beq @mode6
    bra @mode7
@loc_C1B2CB:
    jmp TileAnim2_BuildHorizontalWave
@loc_C1B2CE:
    jmp TileAnim2_BuildVerticalWave
@mode6:
    sep #$30
    ldx #$07
@loc_C1B2D5:
    jsr TileAnim2_ShiftOddColumnsUp
    jsr TileAnim2_ShiftEvenColumnsUp
    dex
    bne @loc_C1B2D5
    jsr TileAnim2_ShiftOddColumnsUp
    jmp TileAnim2_NextFrame
@mode7:
    sep #$30
    ldx #$07
@loc_C1B2E8:
    jsr TileAnim2_ShiftOddColumnsDown
    jsr TileAnim2_ShiftEvenColumnsDown
    dex
    bne @loc_C1B2E8
    jsr TileAnim2_ShiftOddColumnsDown
    jmp TileAnim2_NextFrame

; Shifts the even pixel rows of a tile one pixel left (wraps around).
TileAnim2_ShiftEvenRowsLeft:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:tileAnimDstFrame
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C1B305:
    lda (tileAnimSrcFrame),y
    cmp #$80
    rol a
    sta (tileAnimDstFrame),y
    iny
    lda (tileAnimSrcFrame),y
    cmp #$80
    rol a
    sta (tileAnimDstFrame),y
    iny
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    sep #$20
    .a8
    iny
    iny
    cpy #$20
    bcc @loc_C1B305
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Shifts the even pixel rows of a tile one pixel right (wraps around; lsr / ror).
TileAnim2_ShiftEvenRowsRight:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:tileAnimDstFrame
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C1B338:
    lda (tileAnimSrcFrame),y
    pha
    lsr a
    pla
    ror a
    sta (tileAnimDstFrame),y
    iny
    lda (tileAnimSrcFrame),y
    pha
    lsr a
    pla
    ror a
    sta (tileAnimDstFrame),y
    iny
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    sep #$20
    .a8
    iny
    iny
    cpy #$20
    bcc @loc_C1B338
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Shifts the odd pixel rows of a tile one pixel left (wraps around; even rows copied).
TileAnim2_ShiftOddRowsLeft:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:tileAnimDstFrame
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C1B36D:
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    sep #$20
    .a8
    iny
    iny
    lda (tileAnimSrcFrame),y
    cmp #$80
    rol a
    sta (tileAnimDstFrame),y
    iny
    lda (tileAnimSrcFrame),y
    cmp #$80
    rol a
    sta (tileAnimDstFrame),y
    iny
    cpy #$20
    bcc @loc_C1B36D
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Shifts the odd pixel rows of a tile one pixel right.
TileAnim2_ShiftOddRowsRight:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:tileAnimDstFrame
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C1B3A0:
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    sep #$20
    .a8
    iny
    iny
    lda (tileAnimSrcFrame),y
    pha
    lsr a
    pla
    ror a
    sta (tileAnimDstFrame),y
    iny
    lda (tileAnimSrcFrame),y
    pha
    lsr a
    pla
    ror a
    sta (tileAnimDstFrame),y
    iny
    cpy #$20
    bcc @loc_C1B3A0
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Shifts every row of a tile one pixel left.
TileAnim2_ShiftLeft:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:tileAnimDstFrame
    sep #$30
    .a8
    .i8
    ldy #$1F
@loc_C1B3D5:
    lda (tileAnimSrcFrame),y
    cmp #$80
    rol a
    sta (tileAnimDstFrame),y
    dey
    bpl @loc_C1B3D5
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Shifts every row of a tile one pixel right.
TileAnim2_ShiftRight:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:tileAnimDstFrame
    sep #$30
    .a8
    .i8
    ldy #$1F
@loc_C1B3F4:
    lda (tileAnimSrcFrame),y
    pha
    lsr a
    pla
    ror a
    sta (tileAnimDstFrame),y
    dey
    bpl @loc_C1B3F4
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Advances the frame output pointer z:$06 by one 8px tile (32 bytes).
TileAnim2_NextFrame:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:tileAnimSrcFrame
    rts

; Shifts the odd pixel columns of a tile one pixel up.
TileAnim2_ShiftOddColumnsUp:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:tileAnimDstFrame
    .i8
    ldy #$00
    lda (tileAnimSrcFrame),y
    and #$5555
    sta z:shiftWrapBits
@loc_C1B424:
    iny
    iny
    lda (tileAnimSrcFrame),y
    and #$5555
    sta z:shiftNeighbourBits
    dey
    dey
    lda (tileAnimSrcFrame),y
    and #$AAAA
    ora z:shiftNeighbourBits
    sta (tileAnimDstFrame),y
    iny
    iny
    cpy #$0E
    bcc @loc_C1B424
    lda (tileAnimSrcFrame),y
    and #$AAAA
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    iny
    iny
    lda (tileAnimSrcFrame),y
    and #$5555
    sta z:shiftWrapBits
@loc_C1B450:
    iny
    iny
    lda (tileAnimSrcFrame),y
    and #$5555
    sta z:shiftNeighbourBits
    dey
    dey
    lda (tileAnimSrcFrame),y
    and #$AAAA
    ora z:shiftNeighbourBits
    sta (tileAnimDstFrame),y
    iny
    iny
    cpy #$1E
    bcc @loc_C1B450
    lda (tileAnimSrcFrame),y
    and #$AAAA
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Shifts the even pixel columns of a tile one pixel up.
TileAnim2_ShiftEvenColumnsUp:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:tileAnimDstFrame
    .i8
    ldy #$00
    lda (tileAnimSrcFrame),y
    and #$AAAA
    sta z:shiftWrapBits
@loc_C1B48B:
    iny
    iny
    lda (tileAnimSrcFrame),y
    and #$AAAA
    sta z:shiftNeighbourBits
    dey
    dey
    lda (tileAnimSrcFrame),y
    and #$5555
    ora z:shiftNeighbourBits
    sta (tileAnimDstFrame),y
    iny
    iny
    cpy #$0E
    bcc @loc_C1B48B
    lda (tileAnimSrcFrame),y
    and #$5555
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    iny
    iny
    lda (tileAnimSrcFrame),y
    and #$AAAA
    sta z:shiftWrapBits
@loc_C1B4B7:
    iny
    iny
    lda (tileAnimSrcFrame),y
    and #$AAAA
    sta z:shiftNeighbourBits
    dey
    dey
    lda (tileAnimSrcFrame),y
    and #$5555
    ora z:shiftNeighbourBits
    sta (tileAnimDstFrame),y
    iny
    iny
    cpy #$1E
    bcc @loc_C1B4B7
    lda (tileAnimSrcFrame),y
    and #$5555
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Shifts the odd pixel columns of a tile one pixel down.
TileAnim2_ShiftOddColumnsDown:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:tileAnimDstFrame
    .i8
    ldy #$1E
    lda (tileAnimSrcFrame),y
    and #$5555
    sta z:shiftWrapBits
@loc_C1B4F2:
    dey
    dey
    lda (tileAnimSrcFrame),y
    and #$5555
    sta z:shiftNeighbourBits
    iny
    iny
    lda (tileAnimSrcFrame),y
    and #$AAAA
    ora z:shiftNeighbourBits
    sta (tileAnimDstFrame),y
    dey
    dey
    cpy #$12
    bcs @loc_C1B4F2
    lda (tileAnimSrcFrame),y
    and #$AAAA
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    dey
    dey
    lda (tileAnimSrcFrame),y
    and #$5555
    sta z:shiftWrapBits
@loc_C1B51E:
    dey
    dey
    lda (tileAnimSrcFrame),y
    and #$5555
    sta z:shiftNeighbourBits
    iny
    iny
    lda (tileAnimSrcFrame),y
    and #$AAAA
    ora z:shiftNeighbourBits
    sta (tileAnimDstFrame),y
    dey
    dey
    cpy #$02
    bcs @loc_C1B51E
    lda (tileAnimSrcFrame),y
    and #$AAAA
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Shifts the even pixel columns of a tile one pixel down.
TileAnim2_ShiftEvenColumnsDown:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:tileAnimDstFrame
    .i8
    ldy #$1E
    lda (tileAnimSrcFrame),y
    and #$AAAA
    sta z:shiftWrapBits
@loc_C1B559:
    dey
    dey
    lda (tileAnimSrcFrame),y
    and #$AAAA
    sta z:shiftNeighbourBits
    iny
    iny
    lda (tileAnimSrcFrame),y
    and #$5555
    ora z:shiftNeighbourBits
    sta (tileAnimDstFrame),y
    dey
    dey
    cpy #$12
    bcs @loc_C1B559
    lda (tileAnimSrcFrame),y
    and #$5555
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    dey
    dey
    lda (tileAnimSrcFrame),y
    and #$AAAA
    sta z:shiftWrapBits
@loc_C1B585:
    dey
    dey
    lda (tileAnimSrcFrame),y
    and #$AAAA
    sta z:shiftNeighbourBits
    iny
    iny
    lda (tileAnimSrcFrame),y
    and #$5555
    ora z:shiftNeighbourBits
    sta (tileAnimDstFrame),y
    dey
    dey
    cpy #$02
    bcs @loc_C1B585
    lda (tileAnimSrcFrame),y
    and #$5555
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds vertical wave frames: transposes the tile, waves it, transposes back.
TileAnim2_BuildVerticalWave:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    pha
    jsr TileAnim2_TransposeTile
    jsr TileAnim2_BuildHorizontalWave
    rep #$20
    pla
    sta z:tileAnimSrcFrame
    sep #$30
    .a8
    .i8
    ldx #$10
@loc_C1B5C1:
    jsr TileAnim2_TransposeTile
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0040
    sta z:tileAnimSrcFrame
    sep #$20
    .a8
    dex
    bne @loc_C1B5C1
    rts

; Transposes an 8x8 4bpp tile (rows <-> columns).
TileAnim2_TransposeTile:
    sep #$30
    .a8
    .i8
    ldy #$00
    jsr TileAnim2_TransposePlane
    iny
    jsr TileAnim2_TransposePlane
    tya
    clc
    adc #$0F
    tay
    jsr TileAnim2_TransposePlane
    iny
    jsr TileAnim2_TransposePlane
    tya
    clc
    adc #$0F
    tay
    jsr TileAnim2_TransposePlane
    iny
    jsr TileAnim2_TransposePlane
    tya
    clc
    adc #$0F
    tay
    jsr TileAnim2_TransposePlane
    iny
    jsr TileAnim2_TransposePlane
    tya
    sec
    sbc #$31
    tay
    rts

; Transposes one bitplane pair of a tile.
TileAnim2_TransposePlane:
    lda (tileAnimSrcFrame),y
    jsr TileAnim2_TransposeByte
    iny
    iny
    lda (tileAnimSrcFrame),y
    jsr TileAnim2_TransposeByte
    iny
    iny
    lda (tileAnimSrcFrame),y
    jsr TileAnim2_TransposeByte
    iny
    iny
    lda (tileAnimSrcFrame),y
    jsr TileAnim2_TransposeByte
    iny
    iny
    lda (tileAnimSrcFrame),y
    jsr TileAnim2_TransposeByte
    iny
    iny
    lda (tileAnimSrcFrame),y
    jsr TileAnim2_TransposeByte
    iny
    iny
    lda (tileAnimSrcFrame),y
    jsr TileAnim2_TransposeByte
    iny
    iny
    lda (tileAnimSrcFrame),y
    jsr TileAnim2_TransposeByte
    lda z:transposeRows+7
    sta (tileAnimSrcFrame),y
    dey
    dey
    lda z:transposeRows+6
    sta (tileAnimSrcFrame),y
    dey
    dey
    lda z:transposeRows+5
    sta (tileAnimSrcFrame),y
    dey
    dey
    lda z:transposeRows+4
    sta (tileAnimSrcFrame),y
    dey
    dey
    lda z:transposeRows+3
    sta (tileAnimSrcFrame),y
    dey
    dey
    lda z:transposeRows+2
    sta (tileAnimSrcFrame),y
    dey
    dey
    lda z:transposeRows+1
    sta (tileAnimSrcFrame),y
    dey
    dey
    lda z:transposeRows
    sta (tileAnimSrcFrame),y
    rts

; Transposes one byte column of a bitplane.
TileAnim2_TransposeByte:
    asl a
    rol z:transposeRows
    asl a
    rol z:transposeRows+1
    asl a
    rol z:transposeRows+2
    asl a
    rol z:transposeRows+3
    asl a
    rol z:transposeRows+4
    asl a
    rol z:transposeRows+5
    asl a
    rol z:transposeRows+6
    asl a
    rol z:transposeRows+7
    rts

; Builds horizontal wave frames: each row rotated by its phase.
TileAnim2_BuildHorizontalWave:
    rep #$30
    .a16
    .i16
    lda z:tileAnimSrcFrame
    tax
    clc
    adc #$0040
    tay
    lda #$03C0
    mvn $7F0000,$7F0000
    sep #$30
    .a8
    .i8
    ldx #$00
@loc_C1B69B:
    jsr TileAnim2_WaveTile
    phx
    txa
    clc
    adc #$08
    cmp #$10
    bcc @loc_C1B6A9
    and #$0F
@loc_C1B6A9:
    tax
    jsr TileAnim2_WaveTile
    plx
    inx
    cpx #$10
    bcc @loc_C1B69B
    rts

; Waves one tile (both halves).
TileAnim2_WaveTile:
    phx
    jsr TileAnim2_WaveHalfTile
    plx
    phx
    jsr TileAnim2_WaveHalfTile
    plx
    rts

; Waves half a tile.
TileAnim2_WaveHalfTile:
    .i8
    ldy #$00
@loc_C1B6C1:
    lda (tileAnimSrcFrame),y
    jsr TileAnim2_RotateByPhase
    sta (tileAnimSrcFrame),y
    iny
    lda (tileAnimSrcFrame),y
    jsr TileAnim2_RotateByPhase
    sta (tileAnimSrcFrame),y
    inx
    cpx #$10
    bcc @loc_C1B6D7
    ldx #$00
@loc_C1B6D7:
    iny
    cpy #$10
    bcc @loc_C1B6C1
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0010
    sta z:tileAnimSrcFrame
    sep #$20
    .a8
    rts

; Rotates a row by the wave phase.
TileAnim2_RotateByPhase:
    sta z:rotateRowCopy
    .i8
    cpx #$08
    bcs @loc_C1B70D
    cpx #$00
    beq @loc_C1B70C
    cpx #$01
    bne @loc_C1B6FB
@loc_C1B6F7:
    lsr z:rotateRowCopy
    ror a
    rts
@loc_C1B6FB:
    cpx #$07
    beq @loc_C1B6F7
    cpx #$04
    bne @loc_C1B706
    lsr z:rotateRowCopy
    ror a
@loc_C1B706:
    lsr z:rotateRowCopy
    ror a
    lsr z:rotateRowCopy
    ror a
@loc_C1B70C:
    rts
@loc_C1B70D:
    beq @loc_C1B70C
    cpx #$09
    bne @loc_C1B717
@loc_C1B713:
    .a8
    cmp #$80
    rol a
    rts
@loc_C1B717:
    cpx #$0F
    beq @loc_C1B713
    cpx #$0C
    bne @loc_C1B722
    cmp #$80
    rol a
@loc_C1B722:
    cmp #$80
    rol a
    cmp #$80
    rol a
    rts

; Turns a blocked actor aside around an obstacle corner: tries the other axis
; according to its direction. In: X = actor. Entered with jsl; D = $0000.
Actor_SteerAroundObstacle:
    tyx
    stx z:moveActor
    sep #$20
    .a8
    lda a:.loword(actors+Actor::layerFlags),x
    cmp #$80
    and #$03
    sta z:sidestepLayerBits
    rep #$20
    .a16
    bcs @loc_C1B747
    lda #$0000
    sta z:moveLayerCells
    lda #$B800
    sta z:moveTileProps
    bra @loc_C1B751
@loc_C1B747:
    lda #$4000
    sta z:moveLayerCells
    lda #$BC00
    sta z:moveTileProps
@loc_C1B751:
    lda a:.loword(actors+Actor::xSpeed),x
    sta z:sidestepSpeedX
    beq @loc_C1B780
    lda a:.loword(actors+Actor::xPos),x
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:sidestepCell
    lda a:.loword(actors+Actor::yPos),x
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:sidestepCell
    sta z:sidestepCell
    sep #$20
    .a8
    lda #$7F
    sta z:moveLayerCells+2
    sta z:moveTileProps+2
    lda z:sidestepSpeedX
    beq @loc_C1B785
    lda z:sidestepSpeedY
    beq @loc_C1B781
    bne @loc_C1B789
@loc_C1B780:
    rtl
@loc_C1B781:
    jsr Actor_SidestepVertically
    rtl
@loc_C1B785:
    jsr Actor_SidestepHorizontally
    rtl
@loc_C1B789:
    jsr Actor_ReverseVerticalSpeed
    rtl

; Sidesteps horizontally when the vertical move is blocked: tests the tiles to
; the left and right and moves toward the free side.
Actor_SidestepHorizontally:
    sep #$20
    .a8
    lda z:sidestepCell
    asl a
    sta z:sidestepSideCell
    lda z:sidestepCell+1
    rol a
    bit z:sidestepSpeedY
    bmi @loc_C1B7A4
    inc a
    cmp z:layer1Height
    bcc @loc_C1B7AA
    sbc z:layer1Height
    bra @loc_C1B7AA
@loc_C1B7A4:
    dec a
    bpl @loc_C1B7AA
    clc
    adc z:layer1Height
@loc_C1B7AA:
    lsr a
    sta z:sidestepSideCell+1
    ror z:sidestepSideCell
    lda #$01
    sta z:sidestepTiles
    lda a:.loword(actors+46),x
    eor #$01
    sta a:.loword(actors+46),x
    lsr a
    bcs @loc_C1B7DF
    jsr Map_TestSidestepRight
    bcc @loc_C1B7D9
    inc z:sidestepTiles
    jsr Map_TestSidestepRight
    bcc @loc_C1B7D9
    inc z:sidestepTiles
    jsr Map_TestSidestepRight
    bcc @loc_C1B7D9
    inc z:sidestepTiles
    jsr Map_TestSidestepRight
    bcc @loc_C1B7D9
    rts
@loc_C1B7D9:
    sep #$20
    lda #$03
    bra @loc_C1B7FE
@loc_C1B7DF:
    jsr Map_TestSidestepLeft
    bcc @loc_C1B7FA
    inc z:sidestepTiles
    jsr Map_TestSidestepLeft
    bcc @loc_C1B7FA
    inc z:sidestepTiles
    jsr Map_TestSidestepLeft
    bcc @loc_C1B7FA
    inc z:sidestepTiles
    jsr Map_TestSidestepLeft
    bcc @loc_C1B7FA
    rts
@loc_C1B7FA:
    sep #$20
    lda #$83
@loc_C1B7FE:
    sta a:.loword(actors+Actor::xSpeed),x
    lda z:sidestepTiles
    asl a
    sta z:sidestepTiles
    asl a
    adc z:sidestepTiles
    clc
    adc #$02
    sta a:.loword(actors+Actor::moveTimer),x
    rts

; Tests whether the tiles to the left are free. Branches to the shared test.
Map_TestSidestepLeft:
    sep #$20
    .a8
    lda z:sidestepCell
    and #$7F
    dec a
    bpl Map_TestSidestepColumn
    clc
    adc z:layer1Width
    bra Map_TestSidestepColumn

; Tests whether the tiles to the right are free.
Map_TestSidestepRight:
    sep #$20
    .a8
    lda z:sidestepCell
    and #$7F
    inc a
    cmp z:layer1Width
    bcc Map_TestSidestepColumn
    sbc z:layer1Width

; Shared: tests a column of tiles for the sidestep.
Map_TestSidestepColumn:
    bit z:sidestepCell
    bpl @loc_C1B831
    .a8
    ora #$80
@loc_C1B831:
    sta z:sidestepCell
    and #$7F
    bit z:sidestepSideCell
    bpl @loc_C1B83B
    ora #$80
@loc_C1B83B:
    sta z:sidestepSideCell

; Shared: tests the tiles from the given position.
Map_TestSidestepTiles:
    rep #$20
    .a16
    ldy z:sidestepSideCell
    jsr Map_IsTileSolid
    bcc @loc_C1B847
    rts
@loc_C1B847:
    rep #$20
    ldy z:sidestepCell

; Tests whether the map tile at [$0A],y blocks the sidestep: looks up its
; collision attributes in [$0D] (shape 3, shape 1/2 matching z:$04, or high
; nibble $10 = solid). Out: carry set = solid.
Map_IsTileSolid:
    lda [moveLayerCells],y
    .a16
    and #$00FF
    asl a
    asl a
    tay
    sep #$20
    .a8
    lda [moveTileProps],y
    and #$07
    beq @loc_C1B869
    cmp #$04
    bcs @loc_C1B869
    cmp #$03
    beq @loc_C1B875
    eor z:sidestepLayerBits
    cmp #$03
    beq @loc_C1B875
@loc_C1B869:
    iny
    iny
    lda [moveTileProps],y
    and #$F0
    cmp #$10
    beq @loc_C1B875
    clc
    rts
@loc_C1B875:
    sec
    rts

; Sidesteps vertically when the horizontal move is blocked.
Actor_SidestepVertically:
    sep #$20
    .a8
    lda z:sidestepCell
    and #$7F
    bit z:sidestepSpeedX
    bmi @loc_C1B88A
    inc a
    cmp z:layer1Width
    bcc @loc_C1B890
    sbc z:layer1Width
    bra @loc_C1B890
@loc_C1B88A:
    dec a
    bpl @loc_C1B890
    clc
    adc z:layer1Width
@loc_C1B890:
    bit z:sidestepCell
    bpl @loc_C1B896
    ora #$80
@loc_C1B896:
    sta z:sidestepSideCell
    lda #$01
    sta z:sidestepTiles
    lda a:.loword(actors+46),x
    eor #$01
    sta a:.loword(actors+46),x
    lsr a
    bcs @loc_C1B8C8
    jsr Map_TestSidestepDown
    bcc @loc_C1B8C2
    inc z:sidestepTiles
    jsr Map_TestSidestepDown
    bcc @loc_C1B8C2
    inc z:sidestepTiles
    jsr Map_TestSidestepDown
    bcc @loc_C1B8C2
    inc z:sidestepTiles
    jsr Map_TestSidestepDown
    bcc @loc_C1B8C2
    rts
@loc_C1B8C2:
    sep #$20
    lda #$03
    bra @loc_C1B8E7
@loc_C1B8C8:
    jsr Map_TestSidestepUp
    bcc @loc_C1B8E3
    inc z:sidestepTiles
    jsr Map_TestSidestepUp
    bcc @loc_C1B8E3
    inc z:sidestepTiles
    jsr Map_TestSidestepUp
    bcc @loc_C1B8E3
    inc z:sidestepTiles
    jsr Map_TestSidestepUp
    bcc @loc_C1B8E3
    rts
@loc_C1B8E3:
    sep #$20
    lda #$83
@loc_C1B8E7:
    sta a:.loword(actors+Actor::ySpeed),x
    lda z:sidestepTiles
    asl a
    sta z:sidestepTiles
    asl a
    adc z:sidestepTiles
    clc
    adc #$08
    sta a:.loword(actors+Actor::moveTimer),x
    rts

; Tests whether the tiles above are free.
Map_TestSidestepUp:
    sep #$20
    .a8
    asl z:sidestepSideCell
    asl z:sidestepCell
    lda z:sidestepCell+1
    rol a
    dec a
    bpl Map_TestSidestepRow
    clc
    adc z:layer1Height
    bra Map_TestSidestepRow

; Tests whether the tiles below are free.
Map_TestSidestepDown:
    sep #$20
    .a8
    asl z:sidestepSideCell
    asl z:sidestepCell
    lda z:sidestepCell+1
    rol a
    inc a
    cmp z:layer1Height
    bcc Map_TestSidestepRow
    sbc z:layer1Height

; Shared: tests a row of tiles for the sidestep.
Map_TestSidestepRow:
    lsr a
    sta z:sidestepCell+1
    sta z:sidestepSideCell+1
    ror z:sidestepCell
    lda z:sidestepCell
    asl a
    ror z:sidestepSideCell
    brl Map_TestSidestepTiles

; Reverses the actor's vertical speed (bit 7 of ySpeed), clears controllerMask+1
; and sets the sidestep timer $0A = $20.
Actor_ReverseVerticalSpeed:
    sep #$20
    .a8
    lda #$00
    sta a:.loword(actors+Actor::controllerMask+1),x
    lda a:.loword(actors+Actor::ySpeed),x
    eor #$80
    sta a:.loword(actors+Actor::ySpeed),x
    lda #$20
    sta a:.loword(actors+Actor::moveTimer),x
    rts
