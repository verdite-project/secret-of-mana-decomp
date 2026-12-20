; engine/engine_c1a991.s
; C1:A991-C1:B93E  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Sprite_StreamObjects3To5Tiles, Sprite_StreamObjects6To8Tiles, Sprite_StreamObjects9To11Tiles
.export TileAnim_Update, TileAnim_Setup, TileAnim2_Setup, Actor_SteerAroundObstacle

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
@done:
    pld
    rtl

; Per-frame map tile animation: with DB = $7F, steps entry (frameCounter & 7) of tileAnimEntries
; (TileAnim_StepEntry), then sets tileAnimFlags = $C0. Skipped unless tileAnimFlags bit 6.
; Entered with jsl (Field_RunFrame); D = $0000.
TileAnim_Update:
    sep #$30
    .a8
    .i8
    bit z:tileAnimFlags
    bvs @enabled
    rtl
@enabled:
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

; Picks the next frame of tile animation entry X: sets tileAnimSource = framesAddr + frame offset
; and tileAnimVram = vramAddr for the upload (inactive entry, framesAddr bit 15 clear: source 0).
; Kind bits 7/6: 00 = frames 0-3 in a loop; 01 = ping-pong 0,1,2,3,2,1; 10 = two forward, one
; back; 11 = hold frame 0 for a random 0-127 steps, then run frames 1-3. Frames are $80 bytes.
; In: X = entry offset (8 bytes each), DB = $7F. A 8-bit on exit.
TileAnim_StepEntry:
    lda a:.loword(tileAnimEntries+TileAnimEntry::framesAddr+1),x
    bmi @active
    stz z:tileAnimSource
    stz z:tileAnimSource+1
    rts
@active:
    lda a:.loword(tileAnimEntries+TileAnimEntry::kind),x
    bmi @twoForwardOneBack
    asl a
    bmi @pingPong
@advanceFrame:
    rep #$20
    .a16
    lda a:.loword(tileAnimEntries+TileAnimEntry::frameOffset),x
    clc
    adc #$0080
@storeFrameOffset:
    and #$01FF
    sta a:.loword(tileAnimEntries+TileAnimEntry::frameOffset),x
@setSource:
    clc
    adc a:.loword(tileAnimEntries+TileAnimEntry::framesAddr),x
    sta z:tileAnimSource
    lda a:.loword(tileAnimEntries+TileAnimEntry::vramAddr),x
    ora #$0000
    sta z:tileAnimVram
    sep #$20
    .a8
    rts
@pingPong:
    lda a:.loword(tileAnimEntries+TileAnimEntry::phase),x
    tay
    inc a
    cmp #$06
    bcc @storePingPongPhase
    lda #$00
@storePingPongPhase:
    sta a:.loword(tileAnimEntries+TileAnimEntry::phase),x
    tya
    cmp #$04
    bcc @phaseToOffset
    bne @backToFrame1
    lda #$02
    bra @phaseToOffset
@backToFrame1:
    lda #$01
@phaseToOffset:
    rep #$20
    .a16
    and #$0003
    xba
    lsr a
    bra @setSource
@twoForwardOneBack:
    asl a
    bmi @pauseOnFirstFrame
    lda a:.loword(tileAnimEntries+TileAnimEntry::phase),x
    tay
    inc a
    .a8
    cmp #$03
    bcc @storeStepPhase
    lda #$00
@storeStepPhase:
    sta a:.loword(tileAnimEntries+TileAnimEntry::phase),x
    .i8
    cpy #$02
    bne @advanceFrame
    rep #$20
    .a16
    lda a:.loword(tileAnimEntries+TileAnimEntry::frameOffset),x
    sec
    sbc #$0080
    bra @storeFrameOffset
@pauseOnFirstFrame:
    rep #$20
    lda a:.loword(tileAnimEntries+TileAnimEntry::frameOffset),x
    bne @advanceFrame
    sep #$20
    .a8
    lda a:.loword(tileAnimEntries+TileAnimEntry::phase),x
    bpl @countPause
    lda z:frameCounter
    adc z:frameCounter+1
    and #$7F
    sta a:.loword(tileAnimEntries+TileAnimEntry::phase),x
    bra @advanceFrame
@countPause:
    dec a
    sta a:.loword(tileAnimEntries+TileAnimEntry::phase),x
    rep #$20
    .a16
    lda #$0000
    bra @setSource

; Sets up the list-mode tile animation for a new map when mapHeaderArg bit 7 (else tileAnimFlags =
; 0): tileAnimFlags = $40; set = mapHeaderArg & $3F; entries 2-7 marked inactive, then one
; TileAnim_AddEntry per TileAnim_Entries byte of the set (2 * the TileAnim_Sets difference, at
; least 2). Entered with jsl (Map_LoadHeader); restores DB.
TileAnim_Setup:
    sep #$30
    .a8
    .i8
    ldx z:mapHeaderArg
    txa
    bmi @enabled
    stz z:tileAnimFlags
    rtl
@enabled:
    lda #$40
    sta z:tileAnimFlags
    txa
    and #$3F
    tax
    lda f:TileAnim_Sets+1,x
    sec
    sbc f:TileAnim_Sets,x
    asl a
    bne @storeCount
    lda #$02
@storeCount:
    sta z:tileAnimEntriesLeft
    stz z:tileAnimEntryIndex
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
    lda f:TileAnim_Entries,x            ; next entry
    jsr TileAnim_AddEntry
    inx
    inc z:tileAnimEntryIndex
    dec z:tileAnimEntriesLeft
    bne @nextEntry
    plb
    rtl

; Writes tile animation entry Y from byte A: kind = A, phase 0, framesAddr = $8000 + (A & $3F) *
; $200, vramAddr = $3600 + (tileAnimEntryIndex & 7) * $40, frameOffset 0; Y += 8. DB = $7F.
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
    lda z:tileAnimEntryIndex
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

; Sets up the generated tile animations when mapHeaderArg bit 6 (else tileAnim2Count = 0): up to
; 16 record words from bank $C8 (TileAnim2_FramePtrs, set mapHeaderArg & $3F) become
; tileAnim2Records, each record's frames built from tileAnimSrcFrame = $8400 on (TileAnim2_BuildFrames).
; DB = $7F during the build. Entered with jsl (Map_LoadHeader).
TileAnim2_Setup:
    sep #$30
    .a8
    .i8
    ldx z:mapHeaderArg
    txa
    and #$40
    bne @enabled
    stz z:tileAnim2Count
    rtl
@enabled:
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
    lda f:TileAnim2_FramePtrs+2,x
    sec
    sbc f:TileAnim2_FramePtrs,x
    lsr a
    cmp #$0011
    bcc @storeCount
    lda #$0010
@storeCount:
    sta z:tileAnimRecordsLeft
    sep #$20
    .a8
    sta z:tileAnim2Count
    rep #$20
    .a16
    lda f:TileAnim2_FramePtrs,x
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

; Builds tile animation record tileAnimRecordOffset from the word at C8:0000 + X: bits 0-9 * 16 =
; vramAddr, bits 12-15 = mode, bits 10-11 = delay (reload 1/3/5/7, start staggered by
; tileAnimRecordIndex). framesAddr = tileAnimSrcFrame. Reads $C0 bytes of VRAM at vramAddr into
; 7F:tileAnimSrcFrame (DMA channel 7), then by mode: 0/1 = rows left/right, 2/3 = shift left/right,
; 4/5 = horizontal/vertical wave, 6/7 = columns up/down; 8 and up -> TileAnim2_BuildWideFrames.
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
    bne @delayNotOne
    lda #$01
    xba
    lda z:tileAnimRecordIndex
    and #$01
    bra @storeDelay
@delayNotOne:
    xba
    cmp #$03
    bne @delayMask3
    sec
    rol a
    xba
    lda z:tileAnimRecordIndex
    and #$07
    bra @storeDelay
@delayMask3:
    sec
    rol a
    xba
    lda z:tileAnimRecordIndex
    and #$03
@storeDelay:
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
    bcc @narrowMode
    jmp TileAnim2_BuildWideFrames
@narrowMode:
    bra @selectMode
@mode0:
    sep #$30
    ldx #$08
@mode0Loop:
    jsr TileAnim2_ShiftEvenRowsLeft
    jsr TileAnim2_ShiftOddRowsLeft
    dex
    bne @mode0Loop
    rts
@mode1:
    sep #$30
    ldx #$08
@mode1Loop:
    jsr TileAnim2_ShiftEvenRowsRight
    jsr TileAnim2_ShiftOddRowsRight
    dex
    bne @mode1Loop
    rts
@mode2:
    sep #$30
    ldx #$07
@mode2Loop:
    jsr TileAnim2_ShiftLeft
    dex
    bne @mode2Loop
    jmp TileAnim2_NextFrame
@mode3:
    sep #$30
    ldx #$07
@mode3Loop:
    jsr TileAnim2_ShiftRight
    dex
    bne @mode3Loop
    jmp TileAnim2_NextFrame
@selectMode:
    cmp #$04
    bcs @modeAbove3
    cmp #$00
    beq @mode0
    cmp #$01
    beq @mode1
    cmp #$02
    beq @mode2
    bra @mode3
@modeAbove3:
    beq @mode4
    cmp #$05
    beq @mode5
    cmp #$06
    beq @mode6
    bra @mode7
@mode4:
    jmp TileAnim2_BuildHorizontalWave
@mode5:
    jmp TileAnim2_BuildVerticalWave
@mode6:
    sep #$30
    ldx #$07
@mode6Loop:
    jsr TileAnim2_ShiftOddColumnsUp
    jsr TileAnim2_ShiftEvenColumnsUp
    dex
    bne @mode6Loop
    jsr TileAnim2_ShiftOddColumnsUp
    jmp TileAnim2_NextFrame
@mode7:
    sep #$30
    ldx #$07
@mode7Loop:
    jsr TileAnim2_ShiftOddColumnsDown
    jsr TileAnim2_ShiftEvenColumnsDown
    dex
    bne @mode7Loop
    jsr TileAnim2_ShiftOddColumnsDown
    jmp TileAnim2_NextFrame

; Builds the next frame (tileAnimSrcFrame + $20) from the current tile: even pixel rows rotated
; one pixel left, odd rows copied; then tileAnimSrcFrame = the new frame.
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
@rowPairLoop:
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
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next frame (+$20): even pixel rows rotated one pixel right, odd rows copied; then
; tileAnimSrcFrame = the new frame.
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
@rowPairLoop:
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
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next frame (+$20): odd pixel rows rotated one pixel left, even rows copied; then
; tileAnimSrcFrame = the new frame.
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
@rowPairLoop:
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
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next frame (+$20): odd pixel rows rotated one pixel right, even rows copied; then
; tileAnimSrcFrame = the new frame.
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
@rowPairLoop:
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
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next frame (+$20) with every row rotated one pixel left; then tileAnimSrcFrame = it.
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
@byteLoop:
    lda (tileAnimSrcFrame),y
    cmp #$80
    rol a
    sta (tileAnimDstFrame),y
    dey
    bpl @byteLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next frame (+$20) with every row rotated one pixel right; then tileAnimSrcFrame = it.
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
@byteLoop:
    lda (tileAnimSrcFrame),y
    pha
    lsr a
    pla
    ror a
    sta (tileAnimDstFrame),y
    dey
    bpl @byteLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Advances tileAnimSrcFrame by one 8x8 tile ($20 bytes).
TileAnim2_NextFrame:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:tileAnimSrcFrame
    rts

; Builds the next frame (+$20): odd pixel columns (1, 3, 5, 7) moved up one row (top row wraps to
; the bottom), even columns copied; then tileAnimSrcFrame = the new frame.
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
@planes01Loop:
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
    bcc @planes01Loop
    lda (tileAnimSrcFrame),y
    and #$AAAA
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    iny
    iny
    lda (tileAnimSrcFrame),y
    and #$5555
    sta z:shiftWrapBits
@planes23Loop:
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
    bcc @planes23Loop
    lda (tileAnimSrcFrame),y
    and #$AAAA
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next frame (+$20): even pixel columns moved up one row (wrapping), odd columns copied;
; then tileAnimSrcFrame = the new frame.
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
@planes01Loop:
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
    bcc @planes01Loop
    lda (tileAnimSrcFrame),y
    and #$5555
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    iny
    iny
    lda (tileAnimSrcFrame),y
    and #$AAAA
    sta z:shiftWrapBits
@planes23Loop:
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
    bcc @planes23Loop
    lda (tileAnimSrcFrame),y
    and #$5555
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next frame (+$20): odd pixel columns moved down one row (wrapping), even columns
; copied; then tileAnimSrcFrame = the new frame.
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
@planes23Loop:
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
    bcs @planes23Loop
    lda (tileAnimSrcFrame),y
    and #$AAAA
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    dey
    dey
    lda (tileAnimSrcFrame),y
    and #$5555
    sta z:shiftWrapBits
@planes01Loop:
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
    bcs @planes01Loop
    lda (tileAnimSrcFrame),y
    and #$AAAA
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Builds the next frame (+$20): even pixel columns moved down one row (wrapping), odd columns
; copied; then tileAnimSrcFrame = the new frame.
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
@planes23Loop:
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
    bcs @planes23Loop
    lda (tileAnimSrcFrame),y
    and #$5555
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    dey
    dey
    lda (tileAnimSrcFrame),y
    and #$AAAA
    sta z:shiftWrapBits
@planes01Loop:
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
    bcs @planes01Loop
    lda (tileAnimSrcFrame),y
    and #$5555
    ora z:shiftWrapBits
    sta (tileAnimDstFrame),y
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Vertical wave: transposes the two-tile frame at tileAnimSrcFrame, builds 16 horizontal-wave frames
; from it (TileAnim2_BuildHorizontalWave), then transposes each of the 16 frames back ($40 apart).
; tileAnimSrcFrame is left at the start of the frames.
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
@transposeLoop:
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
    bne @transposeLoop
    rts

; Transposes (rows <-> columns) both 8x8 4bpp tiles of the $40-byte frame at tileAnimSrcFrame,
; each bitplane by TileAnim2_TransposePlane. Y = 0 on exit.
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

; Transposes one bitplane in place: the 8 bytes at tileAnimSrcFrame + Y, Y+2 ... Y+14, through
; transposeRows. Y unchanged on exit.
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

; Shifts the 8 bits of A (bit 7 first) into bit 0 of transposeRows+0 ... +7.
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

; Horizontal wave: copies the first $40-byte frame (two tiles) into the next 15 frames, then for
; frame n rotates the rows of tile 1 by wave phase n and of tile 2 by phase n + 8 (each row one
; phase further). Ends with tileAnimSrcFrame past the 16 frames.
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
@tileLoop:
    jsr TileAnim2_WaveTile
    phx
    txa
    clc
    adc #$08
    cmp #$10
    bcc @havePairPhase
    and #$0F
@havePairPhase:
    tax
    jsr TileAnim2_WaveTile
    plx
    inx
    cpx #$10
    bcc @tileLoop
    rts

; Waves one tile: TileAnim2_WaveHalfTile for planes 0-1, then 2-3, both from phase X.
TileAnim2_WaveTile:
    phx
    jsr TileAnim2_WaveHalfTile
    plx
    phx
    jsr TileAnim2_WaveHalfTile
    plx
    rts

; Rotates the 8 rows (16 bytes) at tileAnimSrcFrame by phase X, X+1 ... (mod 16)
; (TileAnim2_RotateByPhase), then tileAnimSrcFrame += $10.
TileAnim2_WaveHalfTile:
    .i8
    ldy #$00
@rowLoop:
    lda (tileAnimSrcFrame),y
    jsr TileAnim2_RotateByPhase
    sta (tileAnimSrcFrame),y
    iny
    lda (tileAnimSrcFrame),y
    jsr TileAnim2_RotateByPhase
    sta (tileAnimSrcFrame),y
    inx
    cpx #$10
    bcc @phaseWrapped
    ldx #$00
@phaseWrapped:
    iny
    cpy #$10
    bcc @rowLoop
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0010
    sta z:tileAnimSrcFrame
    sep #$20
    .a8
    rts

; Rotates the row byte A by wave phase X (0-15): right by 0,1,2,2,3,2,2,1 for phases 0-7 and left
; by the same amounts for phases 8-15. Out: A.
TileAnim2_RotateByPhase:
    sta z:rotateRowCopy
    .i8
    cpx #$08
    bcs @leftPhases
    cpx #$00
    beq @done
    cpx #$01
    bne @testPhase7
@rotateRight1:
    lsr z:rotateRowCopy
    ror a
    rts
@testPhase7:
    cpx #$07
    beq @rotateRight1
    cpx #$04
    bne @rotateRight2
    lsr z:rotateRowCopy
    ror a
@rotateRight2:
    lsr z:rotateRowCopy
    ror a
    lsr z:rotateRowCopy
    ror a
@done:
    rts
@leftPhases:
    beq @done
    cpx #$09
    bne @testPhase15
@rotateLeft1:
    .a8
    cmp #$80
    rol a
    rts
@testPhase15:
    cpx #$0F
    beq @rotateLeft1
    cpx #$0C
    bne @rotateLeft2
    cmp #$80
    rol a
@rotateLeft2:
    cmp #$80
    rol a
    cmp #$80
    rol a
    rts

; Party follower blocked by a wall: moveActor = Y, picks the layer's cell and tile-property maps
; (layerFlags bit 7: layer 2) and the cell under the actor (sidestepCell), then by its speeds:
; only x -> Actor_SidestepVertically, only y -> Actor_SidestepHorizontally, both ->
; Actor_ReverseVerticalSpeed, none -> nothing. In: Y = actor. Entered with jsl; D = $0000; RTL.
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
    bcs @layer2
    lda #$0000
    sta z:moveLayerCells
    lda #$B800
    sta z:moveTileProps
    bra @haveLayer
@layer2:
    lda #$4000
    sta z:moveLayerCells
    lda #$BC00
    sta z:moveTileProps
@haveLayer:
    lda a:.loword(actors+Actor::xSpeed),x
    sta z:sidestepSpeedX
    beq @notMoving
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
    beq @onlyVertical
    lda z:sidestepSpeedY
    beq @onlyHorizontal
    bne @diagonal
@notMoving:
    rtl
@onlyHorizontal:
    jsr Actor_SidestepVertically
    rtl
@onlyVertical:
    jsr Actor_SidestepHorizontally
    rtl
@diagonal:
    jsr Actor_ReverseVerticalSpeed
    rtl

; Follower moving only vertically: sidestepSideCell = the cell one row ahead in its y direction
; (wrapping at layer1Height). Toggles actors+46 bit 0 to pick one side per call (alternating right
; and left) and tests up to 4 columns that way; at the first free one sets xSpeed = 3 (right) or $83
; (left) and moveTimer = 6 * columns + 2. All 4 blocked: nothing. In: X = actor, sidestepCell.
Actor_SidestepHorizontally:
    sep #$20
    .a8
    lda z:sidestepCell
    asl a
    sta z:sidestepSideCell
    lda z:sidestepCell+1
    rol a
    bit z:sidestepSpeedY
    bmi @rowAbove
    inc a
    cmp z:layer1Height
    bcc @haveSideRow
    sbc z:layer1Height
    bra @haveSideRow
@rowAbove:
    dec a
    bpl @haveSideRow
    clc
    adc z:layer1Height
@haveSideRow:
    lsr a
    sta z:sidestepSideCell+1
    ror z:sidestepSideCell
    lda #$01
    sta z:sidestepTiles
    lda a:.loword(actors+Actor::trailHitMask),x
    eor #$01
    sta a:.loword(actors+Actor::trailHitMask),x
    lsr a
    bcs @tryLeft
    jsr Map_TestSidestepRight
    bcc @rightFree
    inc z:sidestepTiles
    jsr Map_TestSidestepRight
    bcc @rightFree
    inc z:sidestepTiles
    jsr Map_TestSidestepRight
    bcc @rightFree
    inc z:sidestepTiles
    jsr Map_TestSidestepRight
    bcc @rightFree
    rts
@rightFree:
    sep #$20
    lda #$03
    bra @setSpeed
@tryLeft:
    jsr Map_TestSidestepLeft
    bcc @leftFree
    inc z:sidestepTiles
    jsr Map_TestSidestepLeft
    bcc @leftFree
    inc z:sidestepTiles
    jsr Map_TestSidestepLeft
    bcc @leftFree
    inc z:sidestepTiles
    jsr Map_TestSidestepLeft
    bcc @leftFree
    rts
@leftFree:
    sep #$20
    lda #$83
@setSpeed:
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

; Moves sidestepCell and sidestepSideCell one column left (wrapping at layer1Width) and tests both
; (Map_TestSidestepColumn). Out: carry set = blocked.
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

; Moves sidestepCell and sidestepSideCell one column right (wrapping) and tests both. Out: carry set
; = blocked.
Map_TestSidestepRight:
    sep #$20
    .a8
    lda z:sidestepCell
    and #$7F
    inc a
    cmp z:layer1Width
    bcc Map_TestSidestepColumn
    sbc z:layer1Width

; Stores column A into sidestepCell and sidestepSideCell (each keeps its row), then falls into
; Map_TestSidestepTiles.
Map_TestSidestepColumn:
    bit z:sidestepCell
    bpl @storeCell
    .a8
    ora #$80
@storeCell:
    sta z:sidestepCell
    and #$7F
    bit z:sidestepSideCell
    bpl @storeSideCell
    ora #$80
@storeSideCell:
    sta z:sidestepSideCell

; Tests sidestepSideCell, then sidestepCell (falling into Map_IsTileSolid with Y = sidestepCell).
; Out: carry set = either is solid.
Map_TestSidestepTiles:
    rep #$20
    .a16
    ldy z:sidestepSideCell
    jsr Map_IsTileSolid
    bcc @sideFree
    rts
@sideFree:
    rep #$20
    ldy z:sidestepCell

; Tests whether the cell Y of [moveLayerCells] is solid for the sidestep: tile properties at
; [moveTileProps] + tile * 4: shape (byte 0 & 7) 3, or 1/2 when shape ^ sidestepLayerBits = 3, or
; byte 2 high nibble $1 = solid. Out: carry set = solid; A 8-bit.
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
    beq @testSolidNibble
    cmp #$04
    bcs @testSolidNibble
    cmp #$03
    beq @solid
    eor z:sidestepLayerBits
    cmp #$03
    beq @solid
@testSolidNibble:
    iny
    iny
    lda [moveTileProps],y
    and #$F0
    cmp #$10
    beq @solid
    clc
    rts
@solid:
    sec
    rts

; Follower moving only horizontally: sidestepSideCell = the cell one column ahead in its x
; direction. Toggles actors+46 bit 0 to pick down or up (alternating) and tests up to 4 rows that way;
; at the first free one sets ySpeed = 3 (down) or $83 (up) and moveTimer = 6 * rows + 8. All 4
; blocked: nothing. In: X = actor, sidestepCell.
Actor_SidestepVertically:
    sep #$20
    .a8
    lda z:sidestepCell
    and #$7F
    bit z:sidestepSpeedX
    bmi @columnLeft
    inc a
    cmp z:layer1Width
    bcc @haveSideColumn
    sbc z:layer1Width
    bra @haveSideColumn
@columnLeft:
    dec a
    bpl @haveSideColumn
    clc
    adc z:layer1Width
@haveSideColumn:
    bit z:sidestepCell
    bpl @storeSideCell
    ora #$80
@storeSideCell:
    sta z:sidestepSideCell
    lda #$01
    sta z:sidestepTiles
    lda a:.loword(actors+Actor::trailHitMask),x
    eor #$01
    sta a:.loword(actors+Actor::trailHitMask),x
    lsr a
    bcs @tryUp
    jsr Map_TestSidestepDown
    bcc @downFree
    inc z:sidestepTiles
    jsr Map_TestSidestepDown
    bcc @downFree
    inc z:sidestepTiles
    jsr Map_TestSidestepDown
    bcc @downFree
    inc z:sidestepTiles
    jsr Map_TestSidestepDown
    bcc @downFree
    rts
@downFree:
    sep #$20
    lda #$03
    bra @setSpeed
@tryUp:
    jsr Map_TestSidestepUp
    bcc @upFree
    inc z:sidestepTiles
    jsr Map_TestSidestepUp
    bcc @upFree
    inc z:sidestepTiles
    jsr Map_TestSidestepUp
    bcc @upFree
    inc z:sidestepTiles
    jsr Map_TestSidestepUp
    bcc @upFree
    rts
@upFree:
    sep #$20
    lda #$83
@setSpeed:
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

; Moves sidestepCell and sidestepSideCell one row up (wrapping at layer1Height) and tests both
; (Map_TestSidestepRow). Out: carry set = blocked.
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

; Moves sidestepCell and sidestepSideCell one row down (wrapping) and tests both. Out: carry set =
; blocked.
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

; Stores row A into sidestepCell and sidestepSideCell (each keeps its column), then
; Map_TestSidestepTiles (brl).
Map_TestSidestepRow:
    lsr a
    sta z:sidestepCell+1
    sta z:sidestepSideCell+1
    ror z:sidestepCell
    lda z:sidestepCell
    asl a
    ror z:sidestepSideCell
    brl Map_TestSidestepTiles

; Follower moving diagonally: clears controllerMask+1, flips the sign of ySpeed (bit 7) and sets
; moveTimer = $20. In: X = actor.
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
