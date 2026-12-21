; text/upload.s
; C0:1BF7-C0:1D97
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Dialogue_UploadVram

; Vblank part of the dialogue engine: uploads pending tiles and the window tilemap
; (DMA channel 7), then clears dialogueRequests bits 1-4 and 6 (bits 1, 3, 4, 6 in BG
; mode 7). JSL, returns RTL; DB = 0 inside, P and DB preserved.
Dialogue_UploadVram:
    php
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$00
    pha
    plb
    jsr Dialogue_UploadTiles
    jsr Dialogue_UploadTilemap
    lda a:dialogueBgMode
    cmp #$07
    bne @normalMode
    lda #$5A
    bra @clearRequests
@normalMode:
    lda #$5E
@clearRequests:
    trb a:dialogueRequests
    plb
    plp
    rtl

; Uploads the window tilemap (not in BG mode 7): first clears it in VRAM when dialogueDmaFlags
; bit 3 (Dialogue_ClearTilemapVram); then, when dialogueRequests bit 6, DMAs
; dialogueTilemapSize bytes of windowTilemap to VRAM $5820, or of uiTileStaging to $5800
; (dialogueDmaFlags bit 0), and clears request bits 1 and 6. DB = 0.
Dialogue_UploadTilemap:
    lda a:dialogueBgMode
    .a8
    cmp #$07
    beq @done
    lda a:dialogueDmaFlags
    and #DIALOGUE_DMA_CLEAR_TILEMAP
    beq @checkRequest
    jsr Dialogue_ClearTilemapVram
@checkRequest:
    lda a:dialogueRequests
    and #DIALOGUE_REQ_TILEMAP
    beq @done
    .i16
    ldx #$5820
    lda a:dialogueDmaFlags
    and #DIALOGUE_DMA_STAGING_TILEMAP
    beq @windowTilemap
    ldx #$5800
    stx a:VMADDL
    ldx #.loword(uiTileStaging)
    bra @startDma
@windowTilemap:
    stx a:VMADDL
    ldx #.loword(windowTilemap)
@startDma:
    stx a:A1TL7
    ldx a:dialogueTilemapSize
    stx a:DASL7
    sep #$20
    lda #DMAP_2REGS
    sta a:DMAP7
    lda #<VMDATAL
    sta a:BBAD7
    lda #$7E
    sta a:A1B7
    lda a:dialogueRequests
    and #$FF ^ (DIALOGUE_REQ_TILES|DIALOGUE_REQ_TILEMAP)
    sta a:dialogueRequests
    lda #DMA_CH7
    sta a:MDMAEN
@done:
    rts

; Clears the window tilemap in VRAM (fixed-source DMA of the zero word stored at
; textGlyphRows, dialogueTilemapSize bytes to $5820); clears request bit 6 (and bit 5 unless
; the gold window is open) and dialogueDmaFlags bit 3. DB = 0.
Dialogue_ClearTilemapVram:
    lda f:dialogueWindowFlags
    .a8
    and #$01
    bne @clearTilemap
    lda #DIALOGUE_REQ_WINDOW|DIALOGUE_REQ_TILEMAP
    trb a:dialogueRequests
@clearTilemap:
    lda #DIALOGUE_REQ_TILEMAP
    trb a:dialogueRequests
    lda #DIALOGUE_DMA_CLEAR_TILEMAP
    trb a:dialogueDmaFlags
    rep #$20
    .a16
    .i16
    ldx #$5820
    stx a:VMADDL
    lda #$0000
    sta f:textGlyphRows
    lda #.loword(textGlyphRows)
    sta a:A1TL7
    lda a:dialogueTilemapSize
    sta a:DASL7
    sep #$20
    .a8
    lda #DMAP_2REGS|DMAP_FIXED
    sta a:DMAP7
    lda #<VMDATAL
    sta a:BBAD7
    lda #$7E
    sta a:A1B7
    lda #DMA_CH7
    sta a:MDMAEN
    rts

; Uploads the credits tiles (dialogueDmaFlags bit 2) and the pending tiles (dialogueRequests
; bit 1, then clears request bits 1 and 3). DB = 0.
Dialogue_UploadTiles:
    lda a:dialogueDmaFlags
    .a8
    and #DIALOGUE_DMA_CREDITS_TILES
    beq @checkTiles
    jsr Dialogue_UploadCreditsTiles
@checkTiles:
    lda a:dialogueRequests
    and #DIALOGUE_REQ_TILES
    beq @done
    jsr Dialogue_UploadTileRowsMode7
    jsr Dialogue_UploadTileBlock
    lda a:dialogueRequests
    and #$F5
    sta a:dialogueRequests
@done:
    rts

; BG mode 7 only: uploads two rows of dialogueTileSize bytes from uiTileStaging to
; dialogueTileVram and dialogueTileVram + dialogueTileRowStep.
Dialogue_UploadTileRowsMode7:
    lda a:dialogueBgMode
    .a8
    cmp #$07
    bne @done
    .i16
    ldy #.loword(uiTileStaging)
    ldx a:dialogueTileVram
    lda #$02
@uploadRow:
    pha
    phx
    stx a:VMADDL
    ldx a:dialogueTileSize
    stx a:DASL7
    lda #DMAP_2REGS
    sta a:DMAP7
    lda #<VMDATAL
    sta a:BBAD7
    sty a:A1TL7
    lda #$7E
    sta a:A1B7
    lda #DMA_CH7
    sta a:MDMAEN
    rep #$20
    .a16
    pla
    clc
    adc a:dialogueTileRowStep
    tax
    tya
    clc
    adc a:dialogueTileSize
    tay
    sep #$20
    .a8
    pla
    dec a
    bne @uploadRow
@done:
    rts

; Other BG modes: uploads dialogueTileSize bytes from uiTileStaging to dialogueTileVram.
Dialogue_UploadTileBlock:
    lda a:dialogueBgMode
    .a8
    cmp #$07
    beq @done
    ldx a:dialogueTileVram
    stx a:VMADDL
    ldx a:dialogueTileSize
    stx a:DASL7
    lda #DMAP_2REGS
    sta a:DMAP7
    lda #<VMDATAL
    sta a:BBAD7
    .i16
    ldx #.loword(uiTileStaging)
    stx a:A1TL7
    lda #$7E
    sta a:A1B7
    lda #DMA_CH7
    sta a:MDMAEN
@done:
    rts

; Uploads the staff-roll tiles staged by Credits_LoadTiles (dialogueDmaFlags bit 2, cleared
; here): $100 bytes of uiTileStaging to VRAM $7440, then a fixed-source fill of $100 bytes
; from uiTileStaging+$100 to $7540; falls through into Ui_StartVramDma256 for the second DMA. DB = 0.
Dialogue_UploadCreditsTiles:
    lda f:dialogueDmaFlags
    .a8
    and #$FF ^ DIALOGUE_DMA_CREDITS_TILES
    sta f:dialogueDmaFlags
    .i16
    ldx #$7440
    stx a:VMADDL
    lda #DMAP_2REGS
    sta a:DMAP7
    ldx #.loword(uiTileStaging)
    stx a:A1TL7
    jsr Ui_StartVramDma256
    ldx #$7540
    stx a:VMADDL
    lda #DMAP_2REGS|DMAP_FIXED
    sta a:DMAP7
    ldx #.loword(uiTileStaging+$100)
    stx a:A1TL7

; Starts DMA channel 7 of $100 bytes from bank $7E to VMDATA.
Ui_StartVramDma256:
    .i16
    ldx #$0100
    stx a:DASL7
    .a8
    lda #<VMDATAL
    sta a:BBAD7
    lda #$7E
    sta a:A1B7
    lda #DMA_CH7
    sta a:MDMAEN
    rts
