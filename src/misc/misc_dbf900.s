; misc/misc_dbf900.s
; DB:F900-DB:F9A8
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DB"

.export Vram_UploadTileBlocks, loc_DBF91B, loc_DBF93C, loc_DBF95B, loc_DBF97C, loc_DBF99A

; Uploads 16x16 tile blocks to VRAM, called once by Setup_RunPhase2 (C2:01DB): for each of
; the $4D bytes of 7E:0F55 without bit 7, Vram_UploadTileBlock with the byte as source
; cell and its index as destination. DMA channels 6 and 7, DB = 0. JSL; returns 16-bit.
Vram_UploadTileBlocks:
    sep #$30
    .a8
    .i8
    lda #$00
    pha
    plb
    ldx #$01
    stx a:DMAP6
    stx a:DMAP7
    ldx #$18
    stx a:BBAD6
    stx a:BBAD7
    ldx #$7F
    stx a:A1B6

loc_DBF91B:
    stx a:A1B7
    .i8
    ldx #$00
@cellLoop:
    lda f:$7E0000+cellSlotTiles,x
    bmi @nextCell
    sta z:<tileBlockSourceCell
    txa
    phx
    jsr Vram_UploadTileBlock
    plx
@nextCell:
    inx
    cpx #$4D
    bne @cellLoop
    rep #$30
    .a16
    .i16
    rtl

; Uploads one 16x16 block: source = cell z:$68 of a sheet in bank 7F at $2000 (16 cells per
; $800, sheet rows of 8 cells, $2000-$3FFF skipped), destination VRAM word address $6000 +
; 16 * D9:7F35[index A]; the two 64-byte rows go to dest and dest + $100. Uses 7E:0E7D/0E7F.
Vram_UploadTileBlock:
    sta z:<tileBlockDestSlot
    rep #$20
    .a16
    lda z:<tileBlockSourceCell

loc_DBF93C:
    .a16
    and #$00F8
    asl a
    asl a
    sta z:<tileBlockRowOffset
    lda z:<tileBlockSourceCell
    and #$0007
    asl a
    clc
    adc z:<tileBlockRowOffset
    asl a
    asl a
    asl a
    asl a
    asl a
    cmp #$2000
    bcc @addSheetBase
    clc
    adc #$2000
@addSheetBase:
    clc

loc_DBF95B:
    .a16
    adc #$2000
    sta f:$7E0000+cellUploadQueue
    lda z:<tileBlockDestSlot
    asl a
    tax
    lda f:Math_SineQuarterBytes+341,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    sta f:$7E0000+cellUploadQueue+2
    lda #$0040
    sta a:DASL6

loc_DBF97C:
    sta a:DASL7
    lda f:$7E0000+cellUploadQueue
    sta a:A1TL6
    clc
    .a16
    adc #$0200
    sta a:A1TL7
    lda f:$7E0000+cellUploadQueue+2
    sta a:VMADDL
    .i8
    ldx #$40
    stx a:MDMAEN
    clc

loc_DBF99A:
    .a16
    adc #$0100
    sta a:VMADDL
    .i8
    ldx #$80
    stx a:MDMAEN
    sep #$20
    .a8
    rts
