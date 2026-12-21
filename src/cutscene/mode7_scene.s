; cutscene/mode7_scene.s
; C6:4000-C6:46EA
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C6"

.export Mode7Scene_Run

; Runs the scene: saves direct page 7E:0020-004F to sceneSavedDirectPage (MVN, which also
; sets DB = 0), runs Mode7Scene_Main and restores it; P and DB restored. JSL from
; Field_UpdateMapChange, which then sets mapChangeFlags and goes to Field_RunMainLoop.
Mode7Scene_Run:
    php
    phb
    rep #$30
    .a16
    .i16
    ldx #$0020
    ldy #sceneSavedDirectPage
    lda #$002F
    mvn $000000,$000000
    sep #$20
    .a8
    jsr Mode7Scene_Main
    rep #$20
    .a16
    ldx #sceneSavedDirectPage
    ldy #$0020
    lda #$002F
    mvn $000000,$000000
    sep #$20
    .a8
    plb
    plp
    rtl

; Scene body: screen off, NMI off (joypad auto-read only), BG mode 7 with identity matrix,
; BG1 and sprites on the main screen, loads the graphics, sets up HDMA channels 6 (CGADD)
; and 7 (CGDATA) on the band tables, plays sound command $01 / $28 $0E $FF, screen on.
; Three phases: (1) sceneScroll += $10 per frame up to $E0 (band and sprites move);
; (2) HDMA off, backdrop = sceneBackdropColour, sceneScroll grows by a slowing step
; ($10 down to 2, three frames each); (3) BG1 scrolled to the picture, angle $30, then per
; frame BG1VOFS -1, angle -1 (wrapping $47), scale = sceneZoomStep * (1 + phase / 4),
; sceneZoomStep doubling every 4 frames until it overflows. Ends with Mode7Scene_FadeOut.
Mode7Scene_Main:
    .a8
    lda #INIDISP_BRIGHTNESS_MAX|INIDISP_FORCE_BLANK
    sta a:INIDISP
    lda #NMITIMEN_JOYPAD
    sta a:NMITIMEN
    stz a:HDMAEN
    lda #$02
    sta a:OBSEL
    lda #$07
    sta a:BGMODE
    stz a:MOSAIC
    stz a:BG1HOFS
    stz a:BG1HOFS
    lda #$FF
    sta a:BG1VOFS
    lda #$FE
    sta a:BG1VOFS
    lda #M7SEL_OUTSIDE_TRANSPARENT
    sta a:M7SEL
    lda #$01
    stz a:M7A
    sta a:M7A
    stz a:M7B
    stz a:M7B
    stz a:M7C
    stz a:M7C
    stz a:M7D
    sta a:M7D
    stz a:M7X
    stz a:M7X
    stz a:M7Y
    stz a:M7Y
    lda #LAYER_BG1|LAYER_OBJ
    sta a:TM
    stz a:TS
    stz a:TMW
    stz a:TSW
    stz a:CGWSEL
    stz a:CGADSUB
    lda #COLDATA_RED|COLDATA_GREEN|COLDATA_BLUE
    sta a:COLDATA
    jsr Mode7Scene_LoadGraphics
    lda #DMAP_1REG
    sta a:DMAP6
    lda #<CGADD
    sta a:BBAD6
    .i16
    ldx #sceneCgaddHdma
    stx a:A1TL6
    stz a:A1B6
    lda #DMAP_1REG_TWICE
    sta a:DMAP7
    lda #<CGDATA
    sta a:BBAD7
    ldx #sceneColourHdma
    stx a:A1TL7
    stz a:A1B7
    stz z:sceneScroll
    stz z:sceneScroll+1
    jsr Mode7Scene_WriteHdmaTables
    ldx #$2801
    stx a:soundCommand
    ldx #$FF0E
    stx a:soundOperands+1
    jsl Sound_Command
    jsr Mode7Scene_WaitVblank
    lda #DMA_CH6|DMA_CH7
    sta a:HDMAEN
    lda #INIDISP_BRIGHTNESS_MAX
    sta a:INIDISP
@wipeLoop:
    ; Phase 1: band and sprites scroll.
    jsr Mode7Scene_BuildSprites
    jsr Mode7Scene_WaitVblank
    jsr Mode7Scene_WriteHdmaTables
    jsl Mode7Scene_UploadOam
    lda z:sceneScroll
    clc
    adc #$10
    sta z:sceneScroll
    cmp #$E0
    bne @wipeLoop
    jsr Mode7Scene_BuildSprites
    jsr Mode7Scene_WaitVblank
    stz a:HDMAEN
    stz a:CGADD
    lda z:sceneBackdropColour
    sta a:CGDATA
    lda z:sceneBackdropColour+1
    sta a:CGDATA
    lda #$03
    sta z:sceneStepFrames
    ldx #$0010
    stx z:sceneScrollSpeed
    bra @uploadOam
@slowLoop:
    ; Phase 2: slowing scroll.
    jsr Mode7Scene_BuildSprites
    jsr Mode7Scene_WaitVblank
@uploadOam:
    jsl Mode7Scene_UploadOam
    rep #$20
    .a16
    lda z:sceneScroll
    clc
    adc z:sceneScrollSpeed
    sta z:sceneScroll
    sep #$20
    .a8
    dec z:sceneStepFrames
    bne @slowLoop
    lda #$03
    sta z:sceneStepFrames
    dec z:sceneScrollSpeed
    lda z:sceneScrollSpeed
    cmp #$01
    bne @slowLoop
    jsr Mode7Scene_BuildSprites
    jsr Mode7Scene_WaitVblank
    jsl Mode7Scene_UploadOam
    lda #$4C
    sta a:BG1HOFS
    lda #$FF
    sta a:BG1HOFS
    lda #$D9
    sta z:sceneBgVScroll
    sta a:BG1VOFS
    lda #$FF
    sta a:BG1VOFS
    sta a:M7X
    stz a:M7X
    sta a:M7Y
    stz a:M7Y
    lda #$30
    sta z:sceneAngle
    ldx #$0001
    stx z:sceneScaleA
    stx z:sceneScaleD
    stx z:sceneZoomStep
    jsr Mode7Scene_SetMatrix
    rep #$20
    .a16
    lda z:sceneScroll
    clc
    adc #$0001
    sta z:sceneScroll
    sep #$20
    .a8
    stz z:sceneZoomPhase
@zoomLoop:
    ; Phase 3: rotate and grow (the matrix shrinks).
    jsr Mode7Scene_BuildSprites
    jsr Mode7Scene_WaitVblank
    jsl Mode7Scene_UploadOam
    lda z:sceneBgVScroll
    sta a:BG1VOFS
    lda #$FF
    sta a:BG1VOFS
    dec z:sceneBgVScroll
    lda #$10
    sta a:M7X
    stz a:M7X
    sta a:M7Y
    stz a:M7Y
    jsr Mode7Scene_SetMatrix
    dec z:sceneAngle
    bpl @scaleZoom
    lda #$47
    sta z:sceneAngle
@scaleZoom:
    ldx z:sceneZoomStep
    stx z:sceneMathValue
    lda z:sceneZoomPhase
    sta z:smFactor
    jsr Mode7Scene_Multiply
    rep #$20
    .a16
    lda z:sceneMathValue
    lsr z:smProductHigh
    ror a
    lsr z:smProductHigh
    ror a
    clc
    adc z:sceneZoomStep
    sta z:sceneScaleA
    sta z:sceneScaleD
    lda z:sceneScroll
    clc
    adc #$0001
    sta z:sceneScroll
    sep #$20
    .a8
    inc z:sceneZoomPhase
    lda z:sceneZoomPhase
    cmp #$04
    bcc @checkZoomDone
    asl z:sceneZoomStep
    rol z:sceneZoomStep+1
    stz z:sceneZoomPhase
@checkZoomDone:
    ldx z:sceneZoomStep
    bne @zoomLoop
    jsr Mode7Scene_FadeOut
    rts

; Writes the two HDMA tables for the backdrop band: a top band of sceneScroll lines with
; colour sceneBackdropColour, then $E0 - sceneScroll lines of black (each part split in
; two entries when longer than $7F lines).
Mode7Scene_WriteHdmaTables:
    .i16
    ldx #sceneCgaddHdma
    ldy #sceneColourHdma
    lda z:sceneScroll
    .a8
    cmp #$80
    bcs @longTopBand
    sta z:$00,x
    sta a:$0000,y
    stz z:$01,x
    lda z:sceneBackdropColour
    sta a:$0001,y
    lda z:sceneBackdropColour+1
    sta a:$0002,y
    bra @blackBand
@longTopBand:
    sbc #$7F
    sta z:$00,x
    sta a:$0000,y
    stz z:$01,x
    lda #$7F
    sta z:$02,x
    sta a:$0003,y
    stz z:$03,x
    lda z:sceneBackdropColour
    sta a:$0001,y
    sta a:$0004,y
    lda z:sceneBackdropColour+1
    sta a:$0002,y
    sta a:$0005,y
    inx
    inx
    iny
    iny
    iny
@blackBand:
    lda #$E0
    sec
    sbc z:sceneScroll
    cmp #$80
    bcs @longBlackBand
    sta z:$02,x
    sta a:$0003,y
    stz z:$03,x
    lda #$00
    sta a:$0004,y
    sta a:$0005,y
    stz z:$04,x
    lda #$00
    sta a:$0006,y
    bra @return
@longBlackBand:
    sbc #$7F
    sta z:$02,x
    sta a:$0003,y
    stz z:$03,x
    lda #$7F
    sta z:$04,x
    sta a:$0006,y
    stz z:$05,x
    lda #$00
    sta a:$0004,y
    sta a:$0005,y
    sta a:$0007,y
    sta a:$0008,y
    stz z:$06,x
    lda #$00
    sta a:$0009,y
@return:
    rts

; Builds the sprites of the frame: sceneCameraY = $320 - sceneScroll, clears the record
; count; while on screen, a 32x32 block of four 16x16 sprites at x $B4 (tiles 0, 2, $22,
; $20); then the 8 entries of Mode7Scene_StripSprites (x byte, y word: 32x8 strips of four
; 8x8 sprites from tile 4) and the 8 of Mode7Scene_Sprites (one 16x16 sprite,
; tile 8), each y relative to sceneCameraY; then Mode7Scene_BuildOam.
Mode7Scene_BuildSprites:
    phb
    .a8
    lda #$C7
    pha
    plb
    rep #$20
    .a16
    stz z:sceneSpriteCount
    lda #$0320
    sec
    sbc z:sceneScroll
    sta z:sceneCameraY
    lda #$00F0
    sec
    sbc z:sceneCameraY
    bcc @stripSprites
    sbc #$0020
    cmp #$00E0
    bcs @stripSprites
    sep #$20
    .a8
    sta z:sceneSpriteY
    lda #$B4
    sta z:sceneSpriteX
    lda #$02
    sta z:sceneSpriteHigh
    .i16
    ldx #$0000
    stx z:sceneSpriteTile
    jsl Mode7Scene_AddSprite
    lda z:sceneSpriteX
    clc
    adc #$10
    sta z:sceneSpriteX
    lda #$02
    sta z:sceneSpriteTile
    jsl Mode7Scene_AddSprite
    lda z:sceneSpriteY
    clc
    adc #$10
    sta z:sceneSpriteY
    lda #$22
    sta z:sceneSpriteTile
    jsl Mode7Scene_AddSprite
    lda z:sceneSpriteX
    sec
    sbc #$10
    sta z:sceneSpriteX
    lda #$20
    sta z:sceneSpriteTile
    jsl Mode7Scene_AddSprite
    rep #$20
    .a16
@stripSprites:
    ldy #.loword(Mode7Scene_StripSprites)
    lda #$0008
    sta z:sceneEntriesLeft
@stripLoop:
    lda a:$0001,y
    clc
    adc #$0010
    sec
    sbc z:sceneCameraY
    bcc @nextStrip
    sbc #$0010
    cmp #$00E0
    bcs @nextStrip
    sep #$20
    .a8
    sta z:sceneSpriteY
    lda a:$0000,y
    sta z:sceneSpriteX
    lda #$00
    sta z:sceneSpriteHigh
    ldx #$0004
    stx z:sceneSpriteTile
    jsl Mode7Scene_AddSprite
    lda z:sceneSpriteX
    clc
    adc #$08
    sta z:sceneSpriteX
    inc z:sceneSpriteTile
    jsl Mode7Scene_AddSprite
    lda z:sceneSpriteX
    clc
    adc #$08
    sta z:sceneSpriteX
    inc z:sceneSpriteTile
    jsl Mode7Scene_AddSprite
    lda z:sceneSpriteX
    clc
    adc #$08
    sta z:sceneSpriteX
    inc z:sceneSpriteTile
    jsl Mode7Scene_AddSprite
    rep #$20
    .a16
@nextStrip:
    iny
    iny
    iny
    dec z:sceneEntriesLeft
    bne @stripLoop
    ldy #.loword(Mode7Scene_Sprites)
    lda #$0008
    sta z:sceneEntriesLeft
@singleLoop:
    lda a:$0001,y
    clc
    adc #$0020
    sec
    sbc z:sceneCameraY
    bcc @nextSingle
    sbc #$0020
    cmp #$00E0
    bcs @nextSingle
    sep #$20
    .a8
    sta z:sceneSpriteY
    lda a:$0000,y
    sta z:sceneSpriteX
    lda #$02
    sta z:sceneSpriteHigh
    ldx #$0008
    stx z:sceneSpriteTile
    jsl Mode7Scene_AddSprite
    rep #$20
    .a16
@nextSingle:
    iny
    iny
    iny
    dec z:sceneEntriesLeft
    bne @singleLoop
    sep #$20
    .a8
    plb
    jsl Mode7Scene_BuildOam
    rts

; Loads the scene graphics: mode 7 tilemap with tiles 1-16 in a 4x4 block at the top left
; and 0 elsewhere; tile 0 cleared and the 16 mode 7 tiles from Mode7Scene_Tiles (two
; pixels per byte, low nibble first); 16 colours from Mode7Scene_Colours (the first kept in
; sceneBackdropColour) and 8 from Mode7Scene_SpriteColours at CGRAM $80; sprite tiles from
; Mode7Scene_SpriteTiles in six DMA pieces (VRAM $4000, $4100, $4200, $4300, $4040,
; $4180).
Mode7Scene_LoadGraphics:
    stz a:VMAIN
    stz a:VMADDL
    stz a:VMADDH
    .a8
    lda #$01
    sta z:sceneMapTile
    stz z:sceneZeroByte
    lda #DMAP_1REG|DMAP_FIXED
    sta a:DMAP0
    lda #<VMDATAL
    sta a:BBAD0
    .i16
    ldx #$0021
    stx a:A1TL0
    stz a:A1B0
    ldy #$0004
@rowLoop:
    ldx #$0004
@tileLoop:
    lda z:sceneMapTile
    sta a:VMDATAL
    inc z:sceneMapTile
    dex
    bne @tileLoop
    ldx #$007C
    stx a:DASL0
    lda #DMA_CH0
    sta a:MDMAEN
    dey
    bne @rowLoop
    ldx #$3E00
    stx a:DASL0
    lda #DMA_CH0
    sta a:MDMAEN
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    stz a:VMADDL
    stz a:VMADDH
    ldx #$0020
@clearTileLoop:
    stz a:VMDATAH
    stz a:VMDATAH
    dex
    bne @clearTileLoop
    phb
    lda #$C6
    pha
    plb
    ldx #.loword(Mode7Scene_Tiles)
    ldy #$0200
@pixelLoop:
    lda a:$0000,x
    pha
    and #$0F
    sta f:VMDATAH
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta f:VMDATAH
    inx
    dey
    bne @pixelLoop
    jsr Mode7Scene_WaitVblankLong
    ldx #.loword(Mode7Scene_Colours)
    lda #$00
    sta f:CGADD
    lda a:$0000,x
    sta z:sceneBackdropColour
    lda a:$0001,x
    sta z:sceneBackdropColour+1
    ldy #$0010
@colourLoop:
    lda a:$0000,x
    sta f:CGDATA
    lda a:$0001,x
    sta f:CGDATA
    inx
    inx
    dey
    bne @colourLoop
    lda #$80
    sta f:CGADD
    ldx #.loword(Mode7Scene_SpriteColours)
    ldy #$0008
@spriteColourLoop:
    lda a:$0000,x
    sta f:CGDATA
    lda a:$0001,x
    sta f:CGDATA
    inx
    inx
    dey
    bne @spriteColourLoop
    plb
    ldx #$4000
    stx a:VMADDL
    lda #DMAP_2REGS
    sta a:DMAP0
    lda #<VMDATAL
    sta a:BBAD0
    ldx #.loword(Mode7Scene_SpriteTiles)
    stx a:A1TL0
    lda #^Mode7Scene_SpriteTiles
    sta a:A1B0
    ldx #$0080
    stx a:DASL0
    lda #DMA_CH0
    sta a:MDMAEN
    ldx #$4100
    stx a:VMADDL
    ldx #$0080
    stx a:DASL0
    lda #DMA_CH0
    sta a:MDMAEN
    ldx #$4200
    stx a:VMADDL
    ldx #$0080
    stx a:DASL0
    lda #DMA_CH0
    sta a:MDMAEN
    ldx #$4300
    stx a:VMADDL
    ldx #$0080
    stx a:DASL0
    lda #DMA_CH0
    sta a:MDMAEN
    ldx #$4040
    stx a:VMADDL
    ldx #$00C0
    stx a:DASL0
    lda #DMA_CH0
    sta a:MDMAEN
    ldx #$4180
    stx a:VMADDL
    ldx #$0040
    stx a:DASL0
    lda #DMA_CH0
    sta a:MDMAEN
    rts

; Sets the mode 7 matrix from sceneAngle and the scales: M7A = cos / sceneScaleA,
; M7B = sin / sceneScaleA, M7C = -sin / sceneScaleD, M7D = cos / sceneScaleD (sine table
; Mode7Scene_Sine, 72 words, cosine = entry + $12).
Mode7Scene_SetMatrix:
    phb
    .a8
    lda #$C6
    pha
    plb
    rep #$20
    .a16
    lda z:sceneAngle
    and #$00FF
    clc
    adc #$0012
    cmp #$0048
    bcc @readCosine
    sbc #$0048
@readCosine:
    asl a
    tax
    lda a:Mode7Scene_Sine,x
    sta z:sceneMathValue
    lda z:sceneScaleA
    jsr Mode7Scene_DivideSine
    sep #$20
    .a8
    sta f:M7A
    xba
    sta f:M7A
    rep #$20
    .a16
    lda z:sceneScaleD
    jsr Mode7Scene_DivideSine
    sep #$20
    .a8
    sta f:M7D
    xba
    sta f:M7D
    rep #$20
    .a16
    lda z:sceneAngle
    and #$00FF
    asl a
    tax
    lda a:Mode7Scene_Sine,x
    sta z:sceneMathValue
    lda z:sceneScaleA
    jsr Mode7Scene_DivideSine
    sep #$20
    .a8
    sta f:M7B
    xba
    sta f:M7B
    rep #$20
    .a16
    lda z:sceneMathValue
    eor #$FFFF
    inc a
    sta z:sceneMathValue
    lda z:sceneScaleD
    jsr Mode7Scene_DivideSine
    sep #$20
    .a8
    sta f:M7C
    xba
    sta f:M7C
    plb
    rts

; Out: A = sceneMathValue (sine) divided by A (sign of the sine kept, positive results
; capped at $7FFF); 24-step long division of |sine| * $80 by A (the 48-bit rol chain
; stops one shift short of * $100). sceneMathValue kept, X = 0. A 16-bit.
Mode7Scene_DivideSine:
    sta z:sdDivisor
    lda z:sceneMathValue
    bpl @storeDividend
    .a16
    eor #$FFFF
    inc a
@storeDividend:
    sta z:sdDividend
    stz z:sdQuotient
    .i16
    ldx #$0018
    stz z:sdRemainder
@divideLoop:
    rol z:sdQuotient
    rol z:sdDividend
    rol z:sdRemainder
    lda z:sdRemainder
    bcc @compare
    sbc z:sdDivisor
    sta z:sdRemainder
    sec
    bra @nextBit
@compare:
    cmp z:sdDivisor
    bcc @nextBit
    sbc z:sdDivisor
    sta z:sdRemainder
@nextBit:
    dex
    bne @divideLoop
    lda z:sceneMathValue
    bpl @positive
    lda z:sdQuotient
    eor #$FFFF
    inc a
    bra @return
@positive:
    lda z:sdQuotient
    cmp #$8000
    bcc @return
    lda #$7FFF
@return:
    rts

; Waits for the start of the next vblank (HVBJOY bit 7, DB = 0).
Mode7Scene_WaitVblank:
    .a8
    lda #$80
@waitVblankEnd:
    bit a:HVBJOY
    bne @waitVblankEnd
@waitVblankStart:
    bit a:HVBJOY
    beq @waitVblankStart
    rts

; Same as Mode7Scene_WaitVblank with long addressing (used while DB = $C6).
Mode7Scene_WaitVblankLong:
    lda f:HVBJOY
    .a8
    bit #HVBJOY_VBLANK
    bne Mode7Scene_WaitVblankLong
@waitVblankStart:
    lda f:HVBJOY
    bit #HVBJOY_VBLANK
    beq @waitVblankStart
    rts

; Fades the screen out: two frames, then INIDISP brightness $0F down to 0, one step a frame.
Mode7Scene_FadeOut:
    jsr Mode7Scene_WaitVblank
    jsr Mode7Scene_WaitVblank
    .a8
    lda #INIDISP_BRIGHTNESS_MAX
    sta a:INIDISP
    lda #$0E
@fadeLoop:
    pha
    jsr Mode7Scene_WaitVblank
    pla
    sta a:INIDISP
    dec a
    bpl @fadeLoop
    rts

; Out: sceneMathValue (low word) and smProductHigh = the 16-bit sceneMathValue times the
; 8-bit smFactor (hardware multiplier). X preserved.
Mode7Scene_Multiply:
    phx
    lda z:smFactor
    sta a:WRMPYA
    lda z:sceneMathValue
    sta a:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda a:RDMPYL
    tax
    sep #$20
    .a8
    lda z:sceneMathValue+1
    sta a:WRMPYB
    nop
    nop
    nop
    stx z:sceneMathValue
    lda a:RDMPYL
    clc
    adc z:sceneMathValue+1
    sta z:sceneMathValue+1
    lda a:RDMPYH
    adc #$00
    sta z:smProductHigh
    plx
    rts

; Appends a sprite record (sceneSpriteHigh, sceneSpriteX, sceneSpriteY, sceneSpriteTile)
; to sceneSprites. JSL.
Mode7Scene_AddSprite:
    rep #$20
    .a16
    lda z:sceneSpriteCount
    asl a
    asl a
    clc
    adc z:sceneSpriteCount
    clc
    adc #sceneSprites
    tax
    inc z:sceneSpriteCount
    sep #$20
    .a8
    lda z:sceneSpriteHigh
    sta z:SceneSprite::highBits,x
    lda z:sceneSpriteX
    sta z:SceneSprite::posX,x
    lda z:sceneSpriteY
    sta z:SceneSprite::posY,x
    lda z:sceneSpriteTile
    sta z:SceneSprite::tile,x
    lda z:sceneSpriteTile+1
    sta z:SceneSprite::tile+1,x
    rtl

; Builds sceneOam: all 128 sprites hidden (y $E0), high table cleared, then one entry per
; record with its two high bits packed four to a byte. JSL.
Mode7Scene_BuildOam:
    rep #$20
    .a16
    .i16
    ldx #sceneOam
    ldy #$0080
    lda #$E000
@hideLoop:
    sta a:OamEntry::posX,x
    stz a:OamEntry::tile,x
    inx
    inx
    inx
    inx
    dey
    bne @hideLoop
    ldy #$0008
@clearHighLoop:
    stz a:OamEntry::posX,x
    stz a:OamEntry::tile,x
    inx
    inx
    inx
    inx
    dey
    bne @clearHighLoop
    lda z:sceneSpriteCount
    beq @return
    sta z:sceneMathValue
    ldy #sceneSprites
    ldx #sceneOam
    lda #sceneOam+$200
    sta z:sceneHighTablePtr
    stz z:sceneHighSlot
@spriteLoop:
    lda a:SceneSprite::posX,y
    sta z:OamEntry::posX,x
    lda a:SceneSprite::tile,y
    sta z:OamEntry::tile,x
    sep #$20
    .a8
    phx
    ldx z:sceneHighTablePtr
    lda z:sceneHighSlot
    beq @firstOfFour
    cmp #$01
    beq @secondOfFour
    cmp #$02
    beq @thirdOfFour
    lda a:SceneSprite::highBits,y
    ror a
    ror a
    ror a
    and #$C0
    ora z:$00,x
    sta z:$00,x
    inx
    stx z:sceneHighTablePtr
    stz z:sceneHighSlot
    bra @nextSprite
@thirdOfFour:
    lda a:SceneSprite::highBits,y
    asl a
    asl a
    asl a
    asl a
    ora z:$00,x
    bra @storeHighBits
@secondOfFour:
    lda a:SceneSprite::highBits,y
    asl a
    asl a
    ora z:$00,x
    bra @storeHighBits
@firstOfFour:
    lda a:SceneSprite::highBits,y
@storeHighBits:
    sta z:$00,x
    inc z:sceneHighSlot
@nextSprite:
    plx
    rep #$20
    .a16
    txa
    clc
    adc #$0004
    tax
    tya
    clc
    adc #$0005
    tay
    dec z:sceneMathValue
    bne @spriteLoop
@return:
    sep #$20
    .a8
    rtl

; DMAs sceneOam ($220 bytes) to OAM. JSL.
Mode7Scene_UploadOam:
    stz a:OAMADDL
    stz a:OAMADDH
    .a8
    lda #DMAP_1REG
    sta a:DMAP0
    lda #<OAMDATA
    sta a:BBAD0
    .i16
    ldx #sceneOam
    stx a:A1TL0
    stz a:A1B0
    ldx #$0220
    stx a:DASL0
    lda #DMA_CH0
    sta a:MDMAEN
    rtl
