; object/tile_blocks.s
; DB:F900-DB:F9A8
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DB"

.export Vram_UploadTileBlocks

; Uploads the cell graphics of the set-up engine to VRAM (Setup_RunPhase2): for each of the
; $4D cellSlotTiles bytes without bit 7, Vram_UploadTileBlock with the byte as source cell
; and its index as destination slot. Programs DMA channels 6 and 7 (bank $7F source).
; JSL from any width; returns with A/X 16-bit and DB = 0 (set, not restored). D = $0200.
Vram_UploadTileBlocks:
    sep #$30
    .a8
    .i8
    lda #$00
    pha
    plb
    ldx #DMAP_2REGS
    stx a:DMAP6
    stx a:DMAP7
    ldx #<VMDATAL
    stx a:BBAD6
    stx a:BBAD7
    ldx #$7F
    stx a:A1B6
    stx a:A1B7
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

; Uploads one 16x16 block by DMA: source cell tileBlockSourceCell of the sheet in bank $7F
; (8 cells per row of $400 bytes from 7F:2000, offsets from $2000 moved up by $2000 so
; 7F:4000-5FFF is skipped); destination VRAM word address $6000 + 16 *
; SetupObj_CellVramTiles[slot]. Channel 6 copies the top 64 bytes to dest, channel 7 the
; bytes at source + $200 to dest + $100. Leaves source and dest in cellUploadQueue.
; In: A (8-bit) = destination slot; X 8-bit; DB = 0; DMA channels set up by the caller.
Vram_UploadTileBlock:
    sta z:<tileBlockDestSlot
    rep #$20
    .a16
    lda z:<tileBlockSourceCell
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
    adc #$2000
    sta f:$7E0000+cellUploadQueue
    lda z:<tileBlockDestSlot
    asl a
    tax
    lda f:SetupObj_CellVramTiles,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    sta f:$7E0000+cellUploadQueue+2
    lda #$0040
    sta a:DASL6
    sta a:DASL7
    lda f:$7E0000+cellUploadQueue
    sta a:A1TL6
    clc
    adc #$0200
    sta a:A1TL7
    lda f:$7E0000+cellUploadQueue+2
    sta a:VMADDL
    .i8
    ldx #DMA_CH6
    stx a:MDMAEN
    clc
    adc #$0100
    sta a:VMADDL
    ldx #DMA_CH7
    stx a:MDMAEN
    sep #$20
    .a8
    rts
