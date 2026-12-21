; actor/type_records.s
; C1:DFCF-C1:E06F  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Object_LoadTypeRecordFar, Object_LoadTypeRecord, Actor_LoadPaletteFar, Actor_LoadPalette

; Far entry of Object_LoadTypeRecord.
Object_LoadTypeRecordFar:
    jsr Object_LoadTypeRecord
    rtl

; Copies the 16-byte type record of typeId from Ai_TypeTable into typeRecord and derives
; attackAnimTable (record word at +7), tileBase (record word 0 & $3FF, * $40) and tileBank ($D5 +
; bits 2-4 of record byte 1). In: X = actor. Y preserved; returns with 8-bit A. RTS.
Object_LoadTypeRecord:
    rep #$20
    .a16
    phy
    lda #$0008
    sta z:typeRecordWordsLeft
    lda a:.loword(actors+Actor::typeId),x
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    phx
    txy
    tax
@copyLoop:
    lda f:Ai_TypeTable,x
    sta a:.loword(actors+Actor::typeRecord),y
    inx
    inx
    iny
    iny
    dec z:typeRecordWordsLeft
    bne @copyLoop
    plx
    lda a:.loword(actors+Actor::typeRecord+7),x
    sta a:.loword(actors+Actor::attackAnimTable),x
    lda a:.loword(actors+Actor::typeRecord),x
    and #$03FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:.loword(actors+Actor::tileBase),x
    sep #$20
    .a8
    lda a:.loword(actors+Actor::typeRecord+1),x
    lsr a
    lsr a
    and #$07
    clc
    adc #$D5
    sta a:.loword(actors+Actor::tileBank),x
    ply
    rts

; Far entry of Actor_LoadPalette.
Actor_LoadPaletteFar:
    jsr Actor_LoadPalette
    rtl

; Loads the actor's sprite palette (15 colours of Pal_Sprites + id * 30) into its palette row of both
; spritePaletteShadow and spritePaletteCopy. The id is typeId (and colorCycle is cleared); for a
; character (slots 0-2) with status+1 bit 5 set it is $E7 + slot instead. In: X = actor.
; X and Y preserved; returns with 16-bit A. RTS.
Actor_LoadPalette:
    sep #$20
    .a8
    phy
    .i16
    cpx #3*.sizeof(Actor)
    bcs @typePalette
    lda a:.loword(actors+Actor::status+1),x
    bit #.hibyte(STATUS_POISONED)
    beq @typePalette
    phx
    pla
    pla
    lsr a
    clc
    adc #$E7
    bra @havePalette
@typePalette:
    lda a:.loword(actors+Actor::typeId),x
    stz a:.loword(actors+Actor::colorCycle),x
@havePalette:
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    ldy a:.loword(actors+Actor::paletteOffset),x
    rep #$20
    .a16
    lda #$000F
    sta z:rowColoursLeft
    phx
    lda f:RDMPYL
    tax
@copyLoop:
    lda f:Pal_Sprites,x
    sta a:spritePaletteShadow,y
    sta a:.loword(spritePaletteCopy),y
    iny
    iny
    inx
    inx
    dec z:rowColoursLeft
    bne @copyLoop
    plx
    ply
    rts
