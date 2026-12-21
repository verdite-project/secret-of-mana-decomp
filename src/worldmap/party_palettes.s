; worldmap/party_palettes.s
; C1:FCF7-C1:FD37  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export World_LoadPartyPalettes

; Loads the world-map palettes of the three characters: sprite palettes $80 / $81 / $82 into sprite rows 5 / 6
; / 7 (offsets $A2 / $C2 / $E2); falls through into Palette_LoadSpriteRow for the last.
World_LoadPartyPalettes:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$80
    ldy #$00A2
    jsr Palette_LoadSpriteRow
    lda #$81
    ldy #$00C2
    jsr Palette_LoadSpriteRow
    lda #$82
    ldy #$00E2

; Loads 15 colours of sprite palette A (Pal_Sprites + A * 30) into spritePaletteShadow from offset Y.
; In: A (8-bit) = palette id, Y = byte offset. X clobbered; returns with 8-bit A. RTS.
Palette_LoadSpriteRow:
    sep #$20
    .a8
    sta a:WRMPYA
    lda #$1E
    sta a:WRMPYB
    lda #$0F
    sta z:rowColoursLeft
    stz z:rowColoursLeft+1
    rep #$20
    .a16
    ldx a:RDMPYL
@copyLoop:
    lda f:Pal_Sprites,x
    sta a:spritePaletteShadow,y
    iny
    iny
    inx
    inx
    dec z:rowColoursLeft
    bne @copyLoop
    sep #$20
    .a8
    rts
