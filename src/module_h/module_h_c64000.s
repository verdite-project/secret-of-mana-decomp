; module_h/module_h_c64000.s
; C6:4000-C6:46EA
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C6"

.export Mode7Scene_Run

; Runs the scene: saves direct page 7E:0020-004F to sceneSavedDirectPage (MVN, which also
; sets DB = 0), runs Mode7Scene_Main and restores it. JSL from C0:B5B3, which then sets
; $E8 = $83 and continues at C0:B03F.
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
    lda #$8F
    sta a:INIDISP
    lda #$01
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
    lda #$80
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
    lda #$11
    sta a:TM
    stz a:TS
    stz a:TMW
    stz a:TSW
    stz a:CGWSEL
    stz a:CGADSUB
    lda #$E0
    sta a:COLDATA
    jsr Mode7Scene_LoadGraphics
    lda #$00
    sta a:DMAP6
    lda #$21
    sta a:BBAD6
    .i16
    ldx #sceneCgaddHdma
    stx a:A1TL6
    stz a:A1B6
    lda #$02
    sta a:DMAP7
    lda #$22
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
    lda #$C0
    sta a:HDMAEN
    lda #$0F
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
    bra @loc_C64122
@slowLoop:
    ; Phase 2: slowing scroll.
    jsr Mode7Scene_BuildSprites
    jsr Mode7Scene_WaitVblank
@loc_C64122:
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
    ; Phase 3: rotate and shrink.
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
    bpl @loc_C641BA
    lda #$47
    sta z:sceneAngle
@loc_C641BA:
    ldx z:sceneZoomStep
    stx z:sceneMathValue
    lda z:sceneZoomPhase
    sta z:ram_7E0033
    jsr Mode7Scene_Multiply
    rep #$20
    .a16
    lda z:sceneMathValue
    lsr z:ram_7E0032
    ror a
    lsr z:ram_7E0032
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
    bcc @loc_C641EE
    asl z:sceneZoomStep
    rol z:sceneZoomStep+1
    stz z:sceneZoomPhase
@loc_C641EE:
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
    bcs @loc_C64215
    sta z:ram_7E0000,x
    sta a:ram_7E0000,y
    stz z:ram_7E0001,x
    lda z:sceneBackdropColour
    sta a:ram_7E0001,y
    lda z:sceneBackdropColour+1
    sta a:ram_7E0002,y
    bra @loc_C6423C
@loc_C64215:
    sbc #$7F
    sta z:ram_7E0000,x
    sta a:ram_7E0000,y
    stz z:ram_7E0001,x
    lda #$7F
    sta z:ram_7E0002,x
    sta a:ram_7E0003,y
    stz z:ram_7E0003,x
    lda z:sceneBackdropColour
    sta a:ram_7E0001,y
    sta a:ram_7E0004,y
    lda z:sceneBackdropColour+1
    sta a:ram_7E0002,y
    sta a:ram_7E0005,y
    inx
    inx
    iny
    iny
    iny
@loc_C6423C:
    lda #$E0
    sec
    sbc z:sceneScroll
    cmp #$80
    bcs @loc_C6425D
    sta z:ram_7E0002,x
    sta a:ram_7E0003,y
    stz z:ram_7E0003,x
    lda #$00
    sta a:ram_7E0004,y
    sta a:ram_7E0005,y
    stz z:ram_7E0004,x
    lda #$00
    sta a:ram_7E0006,y
    bra @loc_C64284
@loc_C6425D:
    sbc #$7F
    sta z:ram_7E0002,x
    sta a:ram_7E0003,y
    stz z:ram_7E0003,x
    lda #$7F
    sta z:ram_7E0004,x
    sta a:ram_7E0006,y
    stz z:ram_7E0005,x
    lda #$00
    sta a:ram_7E0004,y
    sta a:ram_7E0005,y
    sta a:ram_7E0007,y
    sta a:ram_7E0008,y
    stz z:ram_7E0006,x
    lda #$00
    sta a:ram_7E0009,y
@loc_C64284:
    rts

; Builds the sprites of the frame: clears the record count; while on screen, a 32x32 block
; of four 16x16 sprites at x $B4 (tiles 0, 2, $22, $20); then the 8 entries of C7:FBA0
; (x byte, y word: 32x8 strips of four 8x8 sprites from tile 4) and the 8 of C7:FBB8
; (one 16x16 sprite, tile 8), each y relative to sceneCameraY; then Mode7Scene_BuildOam.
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
    bcc @loc_C642EA
    sbc #$0020
    cmp #$00E0
    bcs @loc_C642EA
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
@loc_C642EA:
    ldy #.loword(Mode7Scene_StripSprites)
    lda #$0008
    sta z:ram_7E0028
@loc_C642F2:
    lda a:$0001,y
    clc
    adc #$0010
    sec
    sbc z:sceneCameraY
    bcc @loc_C64345
    sbc #$0010
    cmp #$00E0
    bcs @loc_C64345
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
@loc_C64345:
    iny
    iny
    iny
    dec z:ram_7E0028
    bne @loc_C642F2
    ldy #.loword(Mode7Scene_StripSprites+24)
    lda #$0008
    sta z:ram_7E0028
@loc_C64354:
    lda a:$0001,y
    clc
    adc #$0020
    sec
    sbc z:sceneCameraY
    bcc @loc_C64380
    sbc #$0020
    cmp #$00E0
    bcs @loc_C64380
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
@loc_C64380:
    iny
    iny
    iny
    dec z:ram_7E0028
    bne @loc_C64354
    sep #$20
    .a8
    plb
    jsl Mode7Scene_BuildOam
    rts

; Loads the scene graphics: mode 7 tilemap with tiles 1-16 in a 4x4 block at the top left
; and 0 elsewhere; the 16 mode 7 tiles from C6:6A00 (two pixels per byte, low nibble first);
; 16 colours from C6:75D0 (the first kept in sceneBackdropColour) and 8 sprite colours
; from C6:75F0 (CGRAM $80); sprite tiles from C6:6700 to VRAM $4000-$4380.
Mode7Scene_LoadGraphics:
    stz a:VMAIN
    stz a:VMADDL
    stz a:VMADDH
    .a8
    lda #$01
    sta z:sceneSpriteX
    stz z:sceneSpriteHigh
    lda #$08
    sta a:DMAP0
    lda #$18
    sta a:BBAD0
    .i16
    ldx #$0021
    stx a:A1TL0
    stz a:A1B0
    ldy #$0004
@loc_C643B4:
    ldx #$0004
@loc_C643B7:
    lda z:sceneSpriteX
    sta a:VMDATAL
    inc z:sceneSpriteX
    dex
    bne @loc_C643B7
    ldx #$007C
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    dey
    bne @loc_C643B4
    ldx #$3E00
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    lda #$80
    sta a:VMAIN
    stz a:VMADDL
    stz a:VMADDH
    ldx #$0020
@loc_C643E8:
    stz a:VMDATAH
    stz a:VMDATAH
    dex
    bne @loc_C643E8
    phb
    lda #$C6
    pha
    plb
    ldx #.loword(Mode7Scene_Tiles)
    ldy #$0200
@loc_C643FC:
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
    bne @loc_C643FC
    jsr Mode7Scene_WaitVblankLong
    ldx #.loword(Mode7Scene_Colours)
    lda #$00
    sta f:CGADD
    lda a:$0000,x
    sta z:sceneBackdropColour
    lda a:$0001,x
    sta z:sceneBackdropColour+1
    ldy #$0010
@loc_C6442C:
    lda a:$0000,x
    sta f:CGDATA
    lda a:$0001,x
    sta f:CGDATA
    inx
    inx
    dey
    bne @loc_C6442C
    lda #$80
    sta f:CGADD
    ldx #.loword(Mode7Scene_SpriteColours)
    ldy #$0008
@loc_C6444B:
    lda a:$0000,x
    sta f:CGDATA
    lda a:$0001,x
    sta f:CGDATA
    inx
    inx
    dey
    bne @loc_C6444B
    plb
    ldx #$4000
    stx a:VMADDL
    lda #$01
    sta a:DMAP0
    lda #$18
    sta a:BBAD0
    ldx #.loword(Mode7Scene_SpriteTiles)
    stx a:A1TL0
    lda #^Mode7Scene_SpriteTiles
    sta a:A1B0
    ldx #$0080
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    ldx #$4100
    stx a:VMADDL
    ldx #$0080
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    ldx #$4200
    stx a:VMADDL
    ldx #$0080
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    ldx #$4300
    stx a:VMADDL
    ldx #$0080
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    ldx #$4040
    stx a:VMADDL
    ldx #$00C0
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    ldx #$4180
    stx a:VMADDL
    ldx #$0040
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    rts

; Sets the mode 7 matrix from sceneAngle and the scales: M7A = cos / sceneScaleA,
; M7B = sin / sceneScaleA, M7C = -sin / sceneScaleD, M7D = cos / sceneScaleD (sine table
; C6:46EA, 72 words, cosine = entry + $12).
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
    bcc @loc_C644F3
    sbc #$0048
@loc_C644F3:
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

; Out: A = sine value z:$30 divided by A (sign of the sine kept, positive results capped at
; $7FFF); 24-step long division of |sine| * $100 by A.
Mode7Scene_DivideSine:
    sta z:ram_7E0032
    lda z:sceneMathValue
    bpl @loc_C64560
    .a16
    eor #$FFFF
    inc a
@loc_C64560:
    sta z:ram_7E0036
    stz z:ram_7E0034
    .i16
    ldx #$0018
    stz z:ram_7E0038
@loc_C64569:
    rol z:ram_7E0034
    rol z:ram_7E0036
    rol z:ram_7E0038
    lda z:ram_7E0038
    bcc @loc_C6457A
    sbc z:ram_7E0032
    sta z:ram_7E0038
    sec
    bra @loc_C64582
@loc_C6457A:
    cmp z:ram_7E0032
    bcc @loc_C64582
    sbc z:ram_7E0032
    sta z:ram_7E0038
@loc_C64582:
    dex
    bne @loc_C64569
    lda z:sceneMathValue
    bpl @loc_C64591
    lda z:ram_7E0034
    eor #$FFFF
    inc a
    bra @loc_C6459B
@loc_C64591:
    lda z:ram_7E0034
    cmp #$8000
    bcc @loc_C6459B
    lda #$7FFF
@loc_C6459B:
    rts

; Waits for the start of the next vblank (HVBJOY bit 7, DB = 0).
Mode7Scene_WaitVblank:
    .a8
    lda #$80
@loc_C6459E:
    bit a:HVBJOY
    bne @loc_C6459E
@loc_C645A3:
    bit a:HVBJOY
    beq @loc_C645A3
    rts

; Same as Mode7Scene_WaitVblank with long addressing (used while DB = $C6).
Mode7Scene_WaitVblankLong:
    lda f:HVBJOY
    .a8
    bit #$80
    bne Mode7Scene_WaitVblankLong
@loc_C645B1:
    lda f:HVBJOY
    bit #$80
    beq @loc_C645B1
    rts

; Fades the screen out: two frames, then INIDISP brightness $0F down to 0, one step a frame.
Mode7Scene_FadeOut:
    jsr Mode7Scene_WaitVblank
    jsr Mode7Scene_WaitVblank
    .a8
    lda #$0F
    sta a:INIDISP
    lda #$0E
@loc_C645C7:
    pha
    jsr Mode7Scene_WaitVblank
    pla
    sta a:INIDISP
    dec a
    bpl @loc_C645C7
    rts

; Out: z:$30-$32 = the 16-bit z:$30 times the 8-bit z:$33 (hardware multiplier).
Mode7Scene_Multiply:
    phx
    lda z:ram_7E0033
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
    sta z:ram_7E0032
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
    sta z:ram_7E0000,x
    lda z:sceneSpriteX
    sta z:ram_7E0001,x
    lda z:sceneSpriteY
    sta z:ram_7E0002,x
    lda z:sceneSpriteTile
    sta z:ram_7E0003,x
    lda z:sceneSpriteTile+1
    sta z:ram_7E0004,x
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
@loc_C64636:
    sta a:ram_7E0000,x
    stz a:ram_7E0002,x
    inx
    inx
    inx
    inx
    dey
    bne @loc_C64636
    ldy #$0008
@loc_C64646:
    stz a:ram_7E0000,x
    stz a:ram_7E0002,x
    inx
    inx
    inx
    inx
    dey
    bne @loc_C64646
    lda z:sceneSpriteCount
    beq @loc_C646C2
    sta z:sceneMathValue
    ldy #sceneSprites
    ldx #sceneOam
    lda #sceneOam+$200
    sta z:ram_7E0032
    stz z:ram_7E0034
@loc_C64666:
    lda a:ram_7E0001,y
    sta z:ram_7E0000,x
    lda a:ram_7E0003,y
    sta z:ram_7E0002,x
    sep #$20
    .a8
    phx
    ldx z:ram_7E0032
    lda z:ram_7E0034
    beq @loc_C646A8
    cmp #$01
    beq @loc_C6469F
    cmp #$02
    beq @loc_C64694
    lda a:ram_7E0000,y
    ror a
    ror a
    ror a
    and #$C0
    ora z:ram_7E0000,x
    sta z:ram_7E0000,x
    inx
    stx z:ram_7E0032
    stz z:ram_7E0034
    bra @loc_C646AF
@loc_C64694:
    lda a:ram_7E0000,y
    asl a
    asl a
    asl a
    asl a
    ora z:ram_7E0000,x
    bra @loc_C646AB
@loc_C6469F:
    lda a:ram_7E0000,y
    asl a
    asl a
    ora z:ram_7E0000,x
    bra @loc_C646AB
@loc_C646A8:
    lda a:ram_7E0000,y
@loc_C646AB:
    sta z:ram_7E0000,x
    inc z:ram_7E0034
@loc_C646AF:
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
    bne @loc_C64666
@loc_C646C2:
    sep #$20
    .a8
    rtl

; DMAs sceneOam ($220 bytes) to OAM. JSL.
Mode7Scene_UploadOam:
    stz a:OAMADDL
    stz a:OAMADDH
    .a8
    lda #$00
    sta a:DMAP0
    lda #$04
    sta a:BBAD0
    .i16
    ldx #sceneOam
    stx a:A1TL0
    stz a:A1B0
    ldx #$0220
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    rtl
