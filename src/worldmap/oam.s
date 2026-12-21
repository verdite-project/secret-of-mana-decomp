; worldmap/oam.s
; C1:FDB8-C1:FF3A  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export WorldMap_UploadCompassTiles, World_BuildOam

; From WorldMap_Init: DMA of the $A0 bytes of Gfx_WorldMapCompassTiles to VRAM $7000 (VMAIN $80). RTL.
WorldMap_UploadCompassTiles:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    ldx #$7000
    stx a:VMADDL
    ldx #DMAP_2REGS | (<VMDATAL << 8)
    stx a:DMAP7
    ldx #.loword(Gfx_WorldMapCompassTiles)
    stx a:A1TL7
    lda #^Gfx_WorldMapCompassTiles
    sta a:A1B7
    ldx #$00A0
    stx a:DASL7
    lda #DMA_CH7
    sta a:MDMAEN
    rtl

; Builds the world-map object sprites from OAM entry 64 on: unless flightView bit 7 (overhead view) or
; the word autoFlightActive / autoFlightSigns is nonzero, for each of the 8 World_ObjectSpriteLists entries (lists in bank $01) whose bearing is
; within -$80..$7F of flightHeading (wrapped at $400) it calls World_AddObjectSprites, then
; WorldMap_DrawRoamingSprite; the rest of entries 64-83 are hidden (y = $E0). Clears oamHighBuffer bytes
; 16-19 and worldOamClearedWord only when the objects are drawn (not in the skip case). RTL.
World_BuildOam:
    rep #$30
    .a16
    .i16
    ldy #$0100
    lda z:flightView-1                  ; 16-bit lda: N = flightView bit 7
    bmi @hideRest
    lda z:autoFlightActive              ; 16-bit lda: autoFlightSigns (the next byte) counts too
    bne @hideRest
    stz z:worldOamClearedWord
    stz z:objectListOffset
    stz a:oamHighBuffer+16
    stz a:oamHighBuffer+18
    ldx z:objectListOffset
@nextObject:
    rep #$20
    lda f:World_ObjectSpriteLists,x
    tax
    lda f:$3FFFFF & (^World_ObjectSpriteLists << 16),x
    sta z:objectBearing
    sec
    sbc z:flightHeading
    bcc @leftOfCamera
    cmp #$0200
    bcc @testOnScreen
    sbc #$0400
    bra @testOnScreen
@leftOfCamera:
    cmp #$FE00
    bcs @testOnScreen
    adc #$0400
@testOnScreen:
    cmp #$0080
    bcc @addSprites
    cmp #$FF80
    bcc @skipObject
@addSprites:
    jsr World_AddObjectSprites
@skipObject:
    ldx z:objectListOffset
    inx
    inx
    stx z:objectListOffset
    cpx #$0010
    bcc @nextObject
    jsl WorldMap_DrawRoamingSprite
@hideRest:
    rep #$20
    tya
    eor #$FFFF
    sec
    adc #$0150
    lsr a
    lsr a
    tax
@hideLoop:
    lda #$E0FF
    sta a:oamBuffer+OamEntry::posX,y
    iny
    iny
    iny
    iny
    dex
    bne @hideLoop
    rtl

; Adds one world-map object's sprites (3, or 4 when objectBearing bit 7) 8 pixels apart around screen x
; $80 - 1.5 * the relative bearing, at y = $10; tile words follow in the list. Sprites 1-8 pixels off the
; left edge get their x high bit in oamHighBuffer; those further off are skipped.
; In: A = relative bearing, X = list offset (bank $01) at the bearing word, Y = OAM offset. Out: Y advanced. RTS.
World_AddObjectSprites:
    inx
    inx
    sta z:objSpriteX
    .a16
    cmp #$8000
    ror a
    clc
    adc z:objSpriteX
    eor #$FFFF
    sec
    adc #$0080
    sta z:objSpriteX
    lda #$0080
    bit z:objectBearing
    beq @threeSprites
    lda #$0004
    sta z:objSpritesLeft
    lda #$FFF0
    bra @nextSprite
@threeSprites:
    lda #$0003
    sta z:objSpritesLeft
    lda #$FFF4
@nextSprite:
    clc
    adc z:objSpriteX
    sta z:objSpriteX
    cmp #$0100
    bcc @storeSprite
    cmp #$FFF8
    bcc @skipSprite
    and #$00FF
    pha
    phy
    tya
    lsr a
    lsr a
    lsr a
    lsr a
    pha
    tya
    sep #$20
    .a8
    and #$0C
    beq @firstInByte
    cmp #$04
    beq @secondInByte
    cmp #$08
    beq @thirdInByte
    lda #$40
    bra @setXHighBit
@thirdInByte:
    lda #$10
    bra @setXHighBit
@secondInByte:
    lda #$04
    bra @setXHighBit
@firstInByte:
    lda #$01
@setXHighBit:
    ply
    ora a:oamHighBuffer,y
    sta a:oamHighBuffer,y
    rep #$20
    .a16
    ply
    pla
@storeSprite:
    ora #$1000
    sta a:oamBuffer+OamEntry::posX,y
    lda f:$3FFFFF & (^World_ObjectSpriteLists << 16),x
    sta a:oamBuffer+OamEntry::tile,y
    iny
    iny
    iny
    iny
@skipSprite:
    inx
    inx
    lda #$0008
    dec z:objSpritesLeft
    bne @nextSprite
    rts

World_ObjectSpriteLists:
    ; 8 pointers to sprite lists
    .addr .loword(World_ObjectSpriteListData)
    .addr .loword(World_ObjectSpriteListData+8)
    .addr .loword(World_ObjectSpriteListData+18)
    .addr .loword(World_ObjectSpriteListData+26)
    .addr .loword(World_ObjectSpriteListData+36)
    .addr .loword(World_ObjectSpriteListData+44)
    .addr .loword(World_ObjectSpriteListData+54)
    .addr .loword(World_ObjectSpriteListData+62)

; Sprite lists of the world-map objects, addressed by World_ObjectSpriteLists (World_AddObjectSprites).
World_ObjectSpriteListData:
    .word $0000, $3104, $3100, $7104, $0080, $3104, $3100, $3101
    .word $7104, $0100, $3104, $3101, $7104, $0180, $3104, $3102
    .word $3101, $7104, $0200, $3104, $3102, $7104, $0280, $3104
    .word $3102, $3103, $7104, $0300, $3104, $3103, $7104, $0380
    .word $3104, $3100, $3103, $7104
