; worldmap/oam.s
; C1:FCF7-C1:FF3A  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export World_LoadPartyPalettes, Party_WrapX, Map_SetBgRegistersFar, Map_SetBgRegisters
.export WorldMap_UploadCompassTiles, World_BuildOam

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

; Moves the party $400 pixels left: character 0's xPos - $400 is stored in all three characters' xPos
; (Field_ShiftPartyAndPanCamera). RTL.
Party_WrapX:
    rep #$20
    .a16
    lda f:actors+Actor::xPos
    sec
    sbc #$0400
    sta f:actors+Actor::xPos
    sta f:actors+1*.sizeof(Actor)+Actor::xPos
    sta f:actors+2*.sizeof(Actor)+Actor::xPos
    rtl

; Far entry of Map_SetBgRegisters.
Map_SetBgRegistersFar:
    jsr Map_SetBgRegisters
    rtl

; Sets the BG registers for a map: BGMODE 9 (mode 1, BG3 priority; bgModeShadow too), BG1SC $51, BG2SC
; $39, BG3SC $58 ($5C with mapChangeFlags bit 0), BG4SC 0, BG12NBA 0, BG34NBA 4. When mapHeaderFlags bits
; 3-7 are all set it switches to mode 7 with the identity matrix and enables interrupts (cli). RTS.
Map_SetBgRegisters:
    sep #$30
    .a8
    .i8
    lda #$09
    sta z:bgModeShadow
    sta a:BGMODE
    lda #$51
    sta a:BG1SC
    lda #$39
    sta a:BG2SC
    lda z:mapChangeFlags
    lsr a
    lda #$58
    bcc @storeBg3Sc
    lda #$5C
@storeBg3Sc:
    sta a:BG3SC
    stz a:BG4SC
    lda #$00
    and #$F0
    sta z:bgTileBaseNibble
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:bgTileBaseNibble
    sta a:BG12NBA
    lda #$40
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:BG34NBA
    lda z:mapHeaderFlags
    and #$F8
    cmp #$F8
    beq @mode7
    rts
@mode7:
    lda #$07
    sta z:bgModeShadow
    sta a:BGMODE
    lda #$01
    stz a:M7A
    sta a:M7A
    stz a:M7B
    stz a:M7B
    stz a:M7C
    stz a:M7C
    stz a:M7D
    sta a:M7D
    cli
    rts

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

; Builds the world-map object sprites from OAM entry 64 on: unless partyScriptControl bit 7 or
; autoFlightActive, for each of the 8 World_ObjectSpriteLists entries (lists in bank $01) whose bearing is
; within -$80..$7F of flightHeading (wrapped at $400) it calls World_AddObjectSprites, then
; WorldMap_DrawRoamingSprite; the rest of entries 64-83 are hidden (y = $E0). Clears oamHighBuffer bytes
; 16-19 and worldOamClearedWord only when the objects are drawn (not in the skip case). RTL.
World_BuildOam:
    rep #$30
    .a16
    .i16
    ldy #$0100
    lda z:partyScriptControl
    bmi @hideRest
    lda z:autoFlightActive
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
