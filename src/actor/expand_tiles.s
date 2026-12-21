; actor/expand_tiles.s
; C1:C583-C1:C9F1  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Gfx_ExpandTilesWithColorSet, Gfx_ExpandTilesForActor

; Far (Stub_Gfx_ExpandTilesWithColorSet): expandTileCount = A low; expands with expander A high (0,
; 1, else 2) from DB:Y into effectTileBuffer + X. RTL.
Gfx_ExpandTilesWithColorSet:
    sep #$20
    .a8
    sta z:expandTileCount
    xba
    bne @notSet0
    jsr Gfx_ExpandTilesColorSet0
    rtl
@notSet0:
    dec a
    bne @set2
    jsr Gfx_ExpandTilesColorSet1
    rtl
@set2:
    jsr Gfx_ExpandTilesColorSet2
    rtl

; Far: expands expandTileCount packed 3bpp tiles from bank A (-> DB), offset Y, into actor X's
; effectTileBuffer slot at expandDestOffset + slot * $1000 (the slot nibble is ORed into the high byte and the low byte is taken as 0). The expander goes by slot: 0/3 ->
; Gfx_ExpandTilesColorSet0, 1/4 -> ...Set1, others -> ...Set2. Restores DB; RTL.
Gfx_ExpandTilesForActor:
    sep #$20
    .a8
    phb
    pha
    plb
    rep #$10
    .i16
    stx z:expandActor
    lda z:expandActor+1
    lsr a
    sta z:expandActorSlot
    asl a
    asl a
    asl a
    asl a
    ora z:expandDestOffset+1
    sta z:expandDestOffset+1
    stz z:expandDestOffset
    ldx z:expandDestOffset
    lda z:expandActorSlot
    cmp #$03
    bcc @haveSet
    sbc #$03
@haveSet:
    cmp #$00
    beq @set0
    dec a
    beq @set1
    jsr Gfx_ExpandTilesColorSet2
    plb
    rtl
@set1:
    jsr Gfx_ExpandTilesColorSet1
    plb
    rtl
@set0:
    jsr Gfx_ExpandTilesColorSet0
    plb
    rtl

; Expands expandTileCount 3bpp tiles (24 bytes at DB:Y) to 4bpp (32 bytes at effectTileBuffer + X),
; pixel values 6-7 becoming 0, plane 3 clear. X/Y advance per tile.
Gfx_ExpandTilesColorSet0:
    lda a:Tile3bpp::row0+1,y
    and a:Tile3bpp::row0+2,y
    .a8
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row0,y
    sta f:effectTileBuffer,x
    lda a:Tile3bpp::row0+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+1,x
    lda a:Tile3bpp::row0+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+16,x
    lda #$00
    sta f:effectTileBuffer+17,x
    lda a:Tile3bpp::row1+1,y
    and a:Tile3bpp::row1+2,y
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row1,y
    sta f:effectTileBuffer+2,x
    lda a:Tile3bpp::row1+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+3,x
    lda a:Tile3bpp::row1+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+18,x
    lda #$00
    sta f:effectTileBuffer+19,x
    lda a:Tile3bpp::row2+1,y
    and a:Tile3bpp::row2+2,y
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row2,y
    sta f:effectTileBuffer+4,x
    lda a:Tile3bpp::row2+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+5,x
    lda a:Tile3bpp::row2+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+20,x
    lda #$00
    sta f:effectTileBuffer+21,x
    lda a:Tile3bpp::row3+1,y
    and a:Tile3bpp::row3+2,y
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row3,y
    sta f:effectTileBuffer+6,x
    lda a:Tile3bpp::row3+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+7,x
    lda a:Tile3bpp::row3+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+22,x
    lda #$00
    sta f:effectTileBuffer+23,x
    lda a:Tile3bpp::row4+1,y
    and a:Tile3bpp::row4+2,y
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row4,y
    sta f:effectTileBuffer+8,x
    lda a:Tile3bpp::row4+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+9,x
    lda a:Tile3bpp::row4+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+24,x
    lda #$00
    sta f:effectTileBuffer+25,x
    lda a:Tile3bpp::row5+1,y
    and a:Tile3bpp::row5+2,y
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row5,y
    sta f:effectTileBuffer+10,x
    lda a:Tile3bpp::row5+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+11,x
    lda a:Tile3bpp::row5+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+26,x
    lda #$00
    sta f:effectTileBuffer+27,x
    lda a:Tile3bpp::row6+1,y
    and a:Tile3bpp::row6+2,y
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row6,y
    sta f:effectTileBuffer+12,x
    lda a:Tile3bpp::row6+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+13,x
    lda a:Tile3bpp::row6+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+28,x
    lda #$00
    sta f:effectTileBuffer+29,x
    lda a:Tile3bpp::row7+1,y
    and a:Tile3bpp::row7+2,y
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row7,y
    sta f:effectTileBuffer+14,x
    lda a:Tile3bpp::row7+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+15,x
    lda a:Tile3bpp::row7+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+30,x
    lda #$00
    sta f:effectTileBuffer+31,x
    rep #$20
    .a16
    txa
    clc
    adc #$0020
    tax
    tya
    clc
    adc #$0018
    tay
    sep #$20
    .a8
    dec z:expandTileCount
    beq @done
    brl Gfx_ExpandTilesColorSet0
@done:
    rts

; Expands expandTileCount 3bpp tiles (DB:Y) to 4bpp at effectTileBuffer + X with colour-set-1 bit
; mapping (all four planes formed from the three). X/Y advance per tile.
Gfx_ExpandTilesColorSet1:
    lda a:Tile3bpp::row0,y
    .a8
    eor #$FF
    sta f:effectTileBuffer,x
    eor #$FF
    eor a:Tile3bpp::row0+1,y
    sta f:effectTileBuffer+1,x
    lda a:Tile3bpp::row0+2,y
    eor #$FF
    and f:effectTileBuffer+1,x
    sta f:effectTileBuffer+16,x
    lda a:Tile3bpp::row0,y
    and a:Tile3bpp::row0+1,y
    eor a:Tile3bpp::row0+2,y
    sta f:effectTileBuffer+17,x
    lda a:Tile3bpp::row1,y
    eor #$FF
    sta f:effectTileBuffer+2,x
    eor #$FF
    eor a:Tile3bpp::row1+1,y
    sta f:effectTileBuffer+3,x
    lda a:Tile3bpp::row1+2,y
    eor #$FF
    and f:effectTileBuffer+3,x
    sta f:effectTileBuffer+18,x
    lda a:Tile3bpp::row1,y
    and a:Tile3bpp::row1+1,y
    eor a:Tile3bpp::row1+2,y
    sta f:effectTileBuffer+19,x
    lda a:Tile3bpp::row2,y
    eor #$FF
    sta f:effectTileBuffer+4,x
    eor #$FF
    eor a:Tile3bpp::row2+1,y
    sta f:effectTileBuffer+5,x
    lda a:Tile3bpp::row2+2,y
    eor #$FF
    and f:effectTileBuffer+5,x
    sta f:effectTileBuffer+20,x
    lda a:Tile3bpp::row2,y
    and a:Tile3bpp::row2+1,y
    eor a:Tile3bpp::row2+2,y
    sta f:effectTileBuffer+21,x
    lda a:Tile3bpp::row3,y
    eor #$FF
    sta f:effectTileBuffer+6,x
    eor #$FF
    eor a:Tile3bpp::row3+1,y
    sta f:effectTileBuffer+7,x
    lda a:Tile3bpp::row3+2,y
    eor #$FF
    and f:effectTileBuffer+7,x
    sta f:effectTileBuffer+22,x
    lda a:Tile3bpp::row3,y
    and a:Tile3bpp::row3+1,y
    eor a:Tile3bpp::row3+2,y
    sta f:effectTileBuffer+23,x
    lda a:Tile3bpp::row4,y
    eor #$FF
    sta f:effectTileBuffer+8,x
    eor #$FF
    eor a:Tile3bpp::row4+1,y
    sta f:effectTileBuffer+9,x
    lda a:Tile3bpp::row4+2,y
    eor #$FF
    and f:effectTileBuffer+9,x
    sta f:effectTileBuffer+24,x
    lda a:Tile3bpp::row4,y
    and a:Tile3bpp::row4+1,y
    eor a:Tile3bpp::row4+2,y
    sta f:effectTileBuffer+25,x
    lda a:Tile3bpp::row5,y
    eor #$FF
    sta f:effectTileBuffer+10,x
    eor #$FF
    eor a:Tile3bpp::row5+1,y
    sta f:effectTileBuffer+11,x
    lda a:Tile3bpp::row5+2,y
    eor #$FF
    and f:effectTileBuffer+11,x
    sta f:effectTileBuffer+26,x
    lda a:Tile3bpp::row5,y
    and a:Tile3bpp::row5+1,y
    eor a:Tile3bpp::row5+2,y
    sta f:effectTileBuffer+27,x
    lda a:Tile3bpp::row6,y
    eor #$FF
    sta f:effectTileBuffer+12,x
    eor #$FF
    eor a:Tile3bpp::row6+1,y
    sta f:effectTileBuffer+13,x
    lda a:Tile3bpp::row6+2,y
    eor #$FF
    and f:effectTileBuffer+13,x
    sta f:effectTileBuffer+28,x
    lda a:Tile3bpp::row6,y
    and a:Tile3bpp::row6+1,y
    eor a:Tile3bpp::row6+2,y
    sta f:effectTileBuffer+29,x
    lda a:Tile3bpp::row7,y
    eor #$FF
    sta f:effectTileBuffer+14,x
    eor #$FF
    eor a:Tile3bpp::row7+1,y
    sta f:effectTileBuffer+15,x
    lda a:Tile3bpp::row7+2,y
    eor #$FF
    and f:effectTileBuffer+15,x
    sta f:effectTileBuffer+30,x
    lda a:Tile3bpp::row7,y
    and a:Tile3bpp::row7+1,y
    eor a:Tile3bpp::row7+2,y
    sta f:effectTileBuffer+31,x
    rep #$20
    .a16
    txa
    clc
    adc #$0020
    tax
    tya
    clc
    adc #$0018
    tay
    sep #$20
    .a8
    dec z:expandTileCount
    beq @done
    brl Gfx_ExpandTilesColorSet1
@done:
    rts

; Expands expandTileCount 3bpp tiles (DB:Y) to 4bpp at effectTileBuffer + X with colour-set-2 bit
; mapping. X/Y advance per tile.
Gfx_ExpandTilesColorSet2:
    lda a:Tile3bpp::row0+1,y
    and a:Tile3bpp::row0+2,y
    .a8
    eor #$FF
    sta f:effectTileBuffer+17,x
    and a:Tile3bpp::row0,y
    sta f:effectTileBuffer,x
    lda a:Tile3bpp::row0+1,y
    eor #$FF
    sta f:effectTileBuffer+1,x
    lda a:Tile3bpp::row0+1,y
    eor a:Tile3bpp::row0+2,y
    sta f:effectTileBuffer+16,x
    lda a:Tile3bpp::row1+1,y
    and a:Tile3bpp::row1+2,y
    eor #$FF
    sta f:effectTileBuffer+19,x
    and a:Tile3bpp::row1,y
    sta f:effectTileBuffer+2,x
    lda a:Tile3bpp::row1+1,y
    eor #$FF
    sta f:effectTileBuffer+3,x
    lda a:Tile3bpp::row1+1,y
    eor a:Tile3bpp::row1+2,y
    sta f:effectTileBuffer+18,x
    lda a:Tile3bpp::row2+1,y
    and a:Tile3bpp::row2+2,y
    eor #$FF
    sta f:effectTileBuffer+21,x
    and a:Tile3bpp::row2,y
    sta f:effectTileBuffer+4,x
    lda a:Tile3bpp::row2+1,y
    eor #$FF
    sta f:effectTileBuffer+5,x
    lda a:Tile3bpp::row2+1,y
    eor a:Tile3bpp::row2+2,y
    sta f:effectTileBuffer+20,x
    lda a:Tile3bpp::row3+1,y
    and a:Tile3bpp::row3+2,y
    eor #$FF
    sta f:effectTileBuffer+23,x
    and a:Tile3bpp::row3,y
    sta f:effectTileBuffer+6,x
    lda a:Tile3bpp::row3+1,y
    eor #$FF
    sta f:effectTileBuffer+7,x
    lda a:Tile3bpp::row3+1,y
    eor a:Tile3bpp::row3+2,y
    sta f:effectTileBuffer+22,x
    lda a:Tile3bpp::row4+1,y
    and a:Tile3bpp::row4+2,y
    eor #$FF
    sta f:effectTileBuffer+25,x
    and a:Tile3bpp::row4,y
    sta f:effectTileBuffer+8,x
    lda a:Tile3bpp::row4+1,y
    eor #$FF
    sta f:effectTileBuffer+9,x
    lda a:Tile3bpp::row4+1,y
    eor a:Tile3bpp::row4+2,y
    sta f:effectTileBuffer+24,x
    lda a:Tile3bpp::row5+1,y
    and a:Tile3bpp::row5+2,y
    eor #$FF
    sta f:effectTileBuffer+27,x
    and a:Tile3bpp::row5,y
    sta f:effectTileBuffer+10,x
    lda a:Tile3bpp::row5+1,y
    eor #$FF
    sta f:effectTileBuffer+11,x
    lda a:Tile3bpp::row5+1,y
    eor a:Tile3bpp::row5+2,y
    sta f:effectTileBuffer+26,x
    lda a:Tile3bpp::row6+1,y
    and a:Tile3bpp::row6+2,y
    eor #$FF
    sta f:effectTileBuffer+29,x
    and a:Tile3bpp::row6,y
    sta f:effectTileBuffer+12,x
    lda a:Tile3bpp::row6+1,y
    eor #$FF
    sta f:effectTileBuffer+13,x
    lda a:Tile3bpp::row6+1,y
    eor a:Tile3bpp::row6+2,y
    sta f:effectTileBuffer+28,x
    lda a:Tile3bpp::row7+1,y
    and a:Tile3bpp::row7+2,y
    eor #$FF
    sta f:effectTileBuffer+31,x
    and a:Tile3bpp::row7,y
    sta f:effectTileBuffer+14,x
    lda a:Tile3bpp::row7+1,y
    eor #$FF
    sta f:effectTileBuffer+15,x
    lda a:Tile3bpp::row7+1,y
    eor a:Tile3bpp::row7+2,y
    sta f:effectTileBuffer+30,x
    rep #$20
    .a16
    txa
    clc
    adc #$0020
    tax
    tya
    clc
    adc #$0018
    tay
    sep #$20
    .a8
    dec z:expandTileCount
    beq @done
    brl Gfx_ExpandTilesColorSet2
@done:
    rts
