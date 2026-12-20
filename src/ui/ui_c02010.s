; ui/ui_c02010.s
; C0:2010-C0:3800
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Menu_CopyTileStrip, Menu_UploadWindowPreview, Menu_UploadTilemap, Menu_DmaVramFromRom
.export Menu_DmaVramFromRam, Menu_DmaCgramFromRom, Menu_ClearBuffers, Menu_UploadPreviewTilemap
.export Menu_InitScreen, Menu_EnterState, Menu_CountIdleFrames, Menu_FadeOut, Menu_FadeIn
.export Menu_FindCharacterController, Menu_DrawCharacterName, Ui_PlaySoundEffect
.export Event_CountFlagsEqualOne, Save_CountSlotFlags, Menu_CursorSprites, Menu_ModeStates
.export Menu_StateInits, Menu_ClearTimersFar, Menu_DrawScreenFar, Menu_HideAllSpritesFar
.export Menu_UploadOamFar, Menu_UploadTilemapFar, Menu_RenderTextLineFar, Menu_UploadTilesFar
.export Menu_RedrawLayoutFar, Ui_WaitForVblankFar, Menu_DmaVramFar, Ui_PlayCursorSoundFar
.export Menu_DrawOptionPictureFar, Menu_UploadWindowPreviewFar, Menu_WidenTilesFar
.export Ui_PlaySoundEffectFar, Menu_DispatchButtons, Menu_ReadPads, Menu_StatusTextPointers

; Uploads two tiles (D2:DA30, planes 2/3 zero) to VRAM $4200 (sprite tiles $20-$21 with
; OBSEL = 2) and 3 colours from D2:DBF0 to CGRAM $81 (sprite palette 0). DB = 0.
Menu_LoadSpriteTiles:
    phb
    .a8
    lda #$00
    pha
    plb
    .i16
    ldx #$4200
    stx a:VMADDL
    rep #$20
    .a16
    ldx #$0000
    ldy #$0002
@nextTile:
    phy
    ldy #$0008
@copyPlanes:
    lda f:Gfx_MenuFrameTiles+432,x
    sta a:VMDATAL
    inx
    inx
    dey
    bne @copyPlanes
    ldy #$0008
@zeroPlanes:
    stz a:VMDATAL
    dey
    bne @zeroPlanes
    ply
    dey
    bne @nextTile
    sep #$20
    .a8
    lda #$81
    sta a:CGADD
    ldy #$0006
    ldx #$0030
@copyColour:
    lda f:Pal_MenuColourSets,x
    sta a:CGDATA
    inx
    dey
    bne @copyColour
    plb
    rts

; Copies 4 rows of 8 bytes from C7:77E5 to menuTilemap+Y with a stride of $40.
Menu_CopyTileStrip:
    .i16
    ldx #$0000
    .a8
    lda #$04
    sta a:.loword(uiLoopCount)
@nextRow:
    lda #$08
@copyByte:
    xba
    lda f:Menu_Layouts+763,x
    sta a:.loword(menuTilemap),y
    inx
    iny
    xba
    dec a
    bne @copyByte
    rep #$20
    .a16
    tya
    clc
    adc #$0038
    tay
    sep #$20
    .a8
    dec a:.loword(uiLoopCount)
    bne @nextRow
    rts

; Window-edit state: uploads the preview window tiles ($120 bytes to VRAM $61F0) and its
; 16 colours (from 7E:A1A4) to CGRAM $18.
Menu_UploadWindowPreview:
    .i16
    ldx #$0120
    stx a:.loword(uiDmaSize)
    ldx #$61F0
    stx a:.loword(textVramAddr)
    jsr Menu_UploadTiles
    .a8
    lda #$18
    sta f:CGADD
    ldx #$A1A4
    stx a:.loword(uiDmaSource)
    ldx #$0010
    stx a:.loword(uiDmaSize)
    jsr Menu_DmaCgramFromRam
    rts

; NMI handler of the menu screens: every 4th frame scrolls BG1 one pixel diagonally.
; M/X: entered from the NMI with the interrupted code's widths (runtime: 16- and 8-bit A); the pushes before php are of that width, the listing shows one of them.
Menu_Nmi:
    phx
    phy
    phb
    pha
    php
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    lda f:RDNMI
    lda a:.loword(menuNmiCount)
    inc a
    sta a:.loword(menuNmiCount)
    and #$03
    bne @return
    lda a:.loword(menuScroll)
    inc a
    sta a:.loword(menuScroll)
    pha
    sta f:BG1HOFS
    lda #$00
    sta f:BG1HOFS
    pla
    sta f:BG1VOFS
    lda #$00
    sta f:BG1VOFS
@return:
    plp
    pla
    plb
    ply
    plx
    rti

; Loads the menu palette (colour 0 from C7:FBE0, 10 colour sets from D2:DBC0) and the
; extra colours of modes 4/5 (A = menu mode), then DMAs 64 colours to CGRAM 0.
Menu_LoadPalette:
    pha
    lda f:Pal_Menu
    sta a:.loword(menuTilemap)
    lda f:Pal_Menu+1
    sta a:.loword(menuTilemap+1)
    .i16
    ldx #$0000
    ldy #$0002
    .a8
    lda #$0A
    sta a:.loword(uiTemp)
@nextSet:
    lda #$06
@copyByte:
    xba
    lda f:Pal_MenuColourSets,x
    sta a:.loword(menuTilemap),y
    inx
    iny
    xba
    dec a
    bne @copyByte
    iny
    iny
    dec a:.loword(uiTemp)
    bne @nextSet
    pla
    jsr Menu_LoadModeColours
    lda #$00
    sta f:CGADD
    ldx #$9000
    stx a:.loword(uiDmaSource)
    ldx #$0040
    stx a:.loword(uiDmaSize)
    jsr Menu_DmaCgramFromRam
    rts

; Modes 4 and 5: copies two more colour sets from D2:DBC0 into the palette buffer.
Menu_LoadModeColours:
    .a8
    cmp #$04
    beq @copySets
    cmp #$05
    bne @done
@copySets:
    .i16
    ldx #$000C
    ldy #$0002
    lda #$06
    phy
@copyFirstSet:
    xba
    lda f:Pal_MenuColourSets,x
    sta a:.loword(menuTilemap+24),y
    sta a:.loword(menuTilemap+40),y
    inx
    iny
    xba
    dec a
    bne @copyFirstSet
    ply
    ldx #$0024
    lda #$06
@copySecondSet:
    xba
    lda f:Pal_MenuColourSets,x
    sta a:.loword(menuTilemap+16),y
    sta a:.loword(menuTilemap+32),y
    inx
    iny
    xba
    dec a
    bne @copySecondSet
@done:
    rts

; Widens the $1C x 16 bytes at menuTilemap into uiTileStaging, every pixel doubled
; horizontally (for the BG mode 5 hi-res layer).
Menu_WidenTiles:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$1C
    sta a:.loword(uiLoopCount2)
@nextTile:
    lda #$10
    sta a:.loword(uiTemp)
@nextByte:
    jsr Menu_WidenByte
    dec a:.loword(uiTemp)
    bne @nextByte
    rep #$20
    .a16
    txa
    clc
    adc #$0010
    tax
    sep #$20
    .a8
    dec a:.loword(uiLoopCount2)
    bne @nextTile
    rts

; Widens one byte (Menu_WidenTiles). Out: X += 1, Y += 1.
Menu_WidenByte:
    stz a:.loword(menuTilemap+1024),x
    stz a:.loword(menuTilemap+1040),x
    lda a:.loword(menuTilemap),y
    iny
    xba
    .a8
    lda #$04
@widenHigh:
    xba
    lsr a
    php
    ror a:.loword(menuTilemap+1040),x
    plp
    ror a:.loword(menuTilemap+1040),x
    xba
    dec a
    bne @widenHigh
    lda #$04
@widenLow:
    xba
    lsr a
    php
    ror a:.loword(menuTilemap+1024),x
    plp
    ror a:.loword(menuTilemap+1024),x
    xba
    dec a
    bne @widenLow
    inx
    rts

; Copies the 448-byte 2bpp tile block D2:D880 to menuTilemap (source of Menu_WidenTiles).
Menu_CopyFrameTiles:
    .i16
    ldx #$0000
    .a8
    lda #$1C
    sta a:.loword(uiTemp)
@nextTile:
    lda #$10
@copyByte:
    xba
    lda f:Gfx_MenuFrameTiles,x
    sta a:.loword(menuTilemap),x
    inx
    xba
    dec a
    bne @copyByte
    dec a:.loword(uiTemp)
    bne @nextTile
    rts

; Draws the whole screen of menuState: label text, help text, layout, uploads it.
Menu_DrawScreen:
    stz a:.loword(uiTemp4)
    jsr Menu_DrawLabelText
    lda a:.loword(menuState)
    .a8
    cmp #MENU_STATE_NAMING
    bne @drawHelp
@drawHelp:
    jsr Menu_DrawHelpText
    lda #$02
    bit a:.loword(menuModeFlags)
    beq Menu_RedrawLayout
    trb a:.loword(menuModeFlags)
    jsl FileMenu_DrawSlotList

; Redraws the layout of menuState: clears the buffers, draws its tiles and widgets
; (window-edit state: C7:6170 first) and uploads the tilemap.
Menu_RedrawLayout:
    jsr Menu_ClearBuffers
    lda a:.loword(menuState)
    .a8
    cmp #MENU_STATE_WINDOW_EDIT
    bne @drawTiles
    jsl WindowEdit_DrawPreview
@drawTiles:
    .i16
    ldx #$2050
    stx a:.loword(uiTemp3)
    jsr Menu_DrawLayoutTiles
    lda a:.loword(menuState)
    cmp #MENU_STATE_STATUS
    bne @drawWidgets
    ldx #$2184
    stx a:.loword(uiTemp3)
@drawWidgets:
    jsr Menu_DrawLayoutWidgets
    jsr WeaponLevels_FillTopStrip
    jsr Menu_UploadTilemap
    rts

; Draws the label text of the layout (stream = first word of menuLayoutPtr, bank C7),
; one row at a time, until the text ends (menuModeFlags bit 0).
Menu_DrawLabelText:
    stz a:.loword(textPlaceIndex)
    .a8
    lda #$C7
    sta f:textStreamPtr+2
    phb
    pha
    plb
    rep #$20
    .a16
    lda #$0050
    sta f:labelTextPos
    lda f:menuLayoutPtr
    tay
    lda a:$0000,y
    sta f:textStreamPtr
    sep #$20
    .a8
    plb
    stz a:.loword(textLineUnused)
    lda #$01
    trb a:.loword(menuModeFlags)
@nextLine:
    lda #$00
    sta f:dialogueFlags
    jsr Menu_RenderTextLine
    rep #$20
    .a16
    lda a:.loword(labelTextPos)
    pha
    asl a
    asl a
    asl a
    clc
    adc #$6000
    sta a:.loword(textVramAddr)
    lda a:.loword(textColumn)
    and #$007F
    sta a:.loword(uiScratch)
    pla
    clc
    adc a:.loword(uiScratch)
    adc a:.loword(uiScratch)
    sta a:.loword(labelTextPos)
    sep #$20
    .a8
    .i16
    ldx #$0400
    stx a:.loword(uiDmaSize)
    jsr Menu_UploadTiles
    lda a:.loword(menuModeFlags)
    and #$01
    beq @nextLine
    rts

; Draws help text menuHelpText (Menu_HelpTextPointers), alternating two columns when
; menuFlags bit 4 is set.
Menu_DrawHelpText:
    stz a:.loword(loopRows)
    .a8
    lda #$C0
    sta f:textStreamPtr+2
    rep #$20
    .a16
    stz a:.loword(uiTemp5)
    lda a:.loword(menuHelpText)
    and #$00FF
    cmp #$00FF
    bne @loadText
    jmp @done
@loadText:
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    tax
    lda f:Menu_HelpTextPointers+1,x
    sta f:textStreamPtr+1
    lda f:Menu_HelpTextPointers,x
    sta f:textStreamPtr
    sep #$20
    .a8
    stz a:.loword(textLineUnused)
    lda #$01
    trb a:.loword(menuModeFlags)
@nextLine:
    lda #$00
    sta f:dialogueFlags
    jsr Menu_RenderTextLine
    rep #$20
    .a16
    lda a:.loword(labelTextPos)
    pha
    asl a
    asl a
    asl a
    clc
    adc #$6000
    sta a:.loword(textVramAddr)
    lda a:.loword(menuFlags)
    and #$0010
    beq @oneColumn
    pla
    tax
    clc
    adc #$0040
    sta a:.loword(labelTextPos)
    lda a:.loword(uiTemp5)
    inc a
    sta a:.loword(uiTemp5)
    and #$0001
    bne @upload
    txa
    clc
    adc #$0014
    sta a:.loword(labelTextPos)
    bra @upload
@oneColumn:
    pla
    clc
    adc #$0038
    sta a:.loword(labelTextPos)
    lda a:.loword(uiTemp5)
    inc a
    sta a:.loword(uiTemp5)
    and #$0001
    beq @upload
    lda a:.loword(labelTextPos)
    clc
    adc #$0008
    sta a:.loword(labelTextPos)
@upload:
    sep #$20
    .a8
    .i16
    ldx #$0400
    stx a:.loword(uiDmaSize)
    jsr Menu_UploadTiles
    inc a:.loword(loopRows)
    lda a:.loword(loopRows)
    cmp #$10
    bne @checkEnd
    lda #$10
    trb a:.loword(menuFlags)
@checkEnd:
    lda a:.loword(menuModeFlags)
    bit #$01
    beq @nextLine
@done:
    sep #$20
    rts

; Builds and draws one 32-character row of text and converts it to 2bpp tiles.
Menu_RenderTextLine:
    .a8
    lda #$20
    sta a:.loword(windowTextColumns)
    jsr Text_BuildLine
    jsr Text_DrawLineGlyphs
    jsr Print_NoOp
    jsr Menu_ConvertGlyphsTo2bpp
    rts

; Converts the 32 glyphs in textGlyphRows to 2bpp tiles in uiTileStaging.
Menu_ConvertGlyphsTo2bpp:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$20
    sta a:.loword(uiLoopCount2)
@nextGlyph:
    jsr Menu_ConvertGlyphRows
    jsr Menu_ConvertGlyphRows
    rep #$20
    .a16
    txa
    clc
    adc #$0020
    tax
    sep #$20
    .a8
    dec a:.loword(uiLoopCount2)
    bne @nextGlyph
    rts

; Converts 6 glyph rows at Y to the two tiles of a cell at X.
Menu_ConvertGlyphRows:
    jsr Menu_ClearGlyphPadding
    .a8
    lda #$06
@copyRow:
    xba
    lda a:.loword(menuTilemap),y
    sta a:.loword(menuTilemap+1024),x
    sta a:.loword(menuTilemap+1025),x
    lda a:.loword(menuTilemap+6),y
    iny
    sta a:.loword(menuTilemap+1052),x
    sta a:.loword(menuTilemap+1053),x
    inx
    inx
    xba
    dec a
    bne @copyRow
    iny
    iny
    iny
    iny
    iny
    iny
    rts

; Zeroes 4 bytes at uiTileStaging+X and +$2C (padding rows).
Menu_ClearGlyphPadding:
    .a8
    lda #$04
@clearByte:
    stz a:.loword(menuTilemap+1024),x
    stz a:.loword(menuTilemap+1068),x
    inx
    dec a
    bne @clearByte
    rts

; DMA uiTileStaging -> VRAM textVramAddr, uiDmaSize bytes.
Menu_UploadTiles:
    rep #$20
    .a16
    lda a:.loword(textVramAddr)
    sta f:VMADDL
    lda #$9400
    sta a:.loword(uiDmaSource)
    sep #$20
    .a8
    jsr Menu_DmaVramFromRam
    rts

; Draws the tile list of the layout (third word of menuLayoutPtr, bank C7): single 1x2
; tiles, then runs. Out: 7E:A1C7 = tile base for the widgets.
Menu_DrawLayoutTiles:
    ldx a:.loword(menuLayoutPtr)
    inx
    inx
    inx
    inx
    phb
    .a8
    lda #$C7
    pha
    plb
    ldy a:$0000,x
@nextSingle:
    lda #$20
    xba
    lda a:$0000,y
    beq @runs
    iny
    ldx a:$0000,y
    iny
    iny
    sta f:menuTilemap,x
    inc a
    inc a
    sta f:menuTilemap+64,x
    xba
    sta f:menuTilemap+1,x
    sta f:menuTilemap+65,x
    bra @nextSingle
@runs:
    iny
@nextRun:
    lda a:$0000,y
    beq @setWidgetBase
    iny
    xba
    lda a:$0000,y
    iny
    ldx a:$0000,y
    iny
    iny
    xba
@putRunTile:
    xba
    sta f:menuTilemap,x
    inc a
    inc a
    sta f:menuTilemap+64,x
    inc a
    inc a
    pha
    lda #$20
    sta f:menuTilemap+1,x
    sta f:menuTilemap+65,x
    pla
    inx
    inx
    xba
    dec a
    bne @putRunTile
    bra @nextRun
@setWidgetBase:
    plb
    ora #$20
    xba
    cmp #$20
    bne @storeBase
    lda #$50
@storeBase:
    tax
    stx a:.loword(uiTemp3)
    rts

; Runs the widget list of the layout (second word): low 5 bits = widget (Menu_WidgetHandlers),
; bit 7 = frame without interior, bit 6 = record the frame. DB = $C7 for the handlers.
Menu_DrawLayoutWidgets:
    ldx a:.loword(menuLayoutPtr)
    inx
    inx
    phb
    .a8
    lda #$C7
    pha
    plb
    ldy a:$0000,x
@nextWidget:
    lda #$F7
    and f:menuFlags
    sta f:menuFlags
    lda #$00
    xba
    lda a:$0000,y
    beq @done
    iny
    pha
    and #$80
    beq @checkRecord
    lda #$18
    ora f:menuFlags
    sta f:menuFlags
@checkRecord:
    pla
    bit #$40
    beq @callHandler
    pha
    lda #$20
    ora f:menuFlags
    sta f:menuFlags
    pla
@callHandler:
    and #$1F
    dec a
    asl a
    tax
    jsr (.loword(Menu_WidgetHandlers),x)
    bra @nextWidget
@done:
    plb
    rts

; Widget 1: frame at the position word, size word = height/width; optionally recorded
; in menuFrameList (menuItemCount).
Menu_WidgetFrame:
    ldx a:$0000,y
    iny
    iny
    rep #$20
    .a16
    lda a:$0000,y
    iny
    iny
    sep #$20
    .a8
    phy
    tay
    phb
    lda #$7E
    pha
    plb
    sty a:.loword(loopRows)
    sty a:.loword(windowHeight)
    lda a:.loword(menuFlags)
    bit #$20
    beq @drawFrame
    rep #$20
    .a16
    lda a:.loword(menuItemCount)
    and #$00FF
    asl a
    asl a
    tay
    txa
    sta a:.loword(menuFrameList),y
    lda a:.loword(windowHeight)
    sta a:.loword(menuFrameList+2),y
    sep #$20
    .a8
    inc a:.loword(menuItemCount)
    lda #$20
    trb a:.loword(menuFlags)
@drawFrame:
    phx
    jsr Menu_DrawFrameTop
    jsr Menu_DrawFrameMiddle
    jsr Menu_DrawFrameBottom
    lda #$40
    trb a:.loword(menuFlags)
    plx
    plb
    ply
    rts

; Draws the middle rows of a frame.
; M/X: @rightEdge is reached with 8-bit A from Menu_FillFrameInterior and 16-bit A from Menu_SkipFrameInterior (runtime: both), so loopColumns is stored as a byte or a word there.
Menu_DrawFrameMiddle:
    phx
    rep #$20
    .a16
    lda #$2022
    sta a:.loword(menuTilemap),x
    sta a:.loword(menuTilemap+64),x
    inx
    inx
    lda a:.loword(menuFlags)
    and #$0008
    bne @skipInterior
    jsr Menu_FillFrameInterior
    bra @rightEdge
@skipInterior:
    jsr Menu_SkipFrameInterior
@rightEdge:
    lda a:.loword(windowWidth)
    sta a:.loword(loopColumns)
    rep #$20
    lda #$6022
    sta a:.loword(menuTilemap),x
    sta a:.loword(menuTilemap+64),x
    pla
    clc
    adc #$0080
    tax
    sep #$20
    .a8
    dec a:.loword(loopRows)
    dec a:.loword(loopRows)
    bne Menu_DrawFrameMiddle
    rts

; Skips the interior of a frame row (X += 2 * windowWidth).
Menu_SkipFrameInterior:
    lda a:.loword(windowWidth)
    .a16
    and #$00FF
    asl a
    stx a:.loword(uiScratch)
    clc
    adc a:.loword(uiScratch)
    tax
    rts

; Fills the interior of a frame row with consecutive tiles from 7E:A1C7.
Menu_FillFrameInterior:
    lda a:.loword(uiTemp3)
@putTile:
    rep #$20
    .a16
    sta a:.loword(menuTilemap),x
    inc a
    inc a
    sta a:.loword(menuTilemap+64),x
    inc a
    inc a
    inx
    inx
    sep #$20
    .a8
    dec a:.loword(loopColumns)
    bne @putTile
    rep #$20
    .a16
    ora #$2000
    sta a:.loword(uiTemp3)
    sep #$20
    .a8
    rts

; Draws the top edge of a frame (tiles $20/$24).
Menu_DrawFrameTop:
    rep #$20
    .a16
    phx
    lda #$2020
    sta a:.loword(menuTilemap),x
    inx
    inx
    lda #$2024
    jsr Menu_DrawFrameEdge
    lda #$6020
    sta a:.loword(menuTilemap),x
    pla
    clc
    adc #$0040
    tax
    sep #$20
    .a8
    rts

; Draws the bottom edge of a frame (vertically flipped tiles).
Menu_DrawFrameBottom:
    rep #$20
    .a16
    phx
    lda #$A020
    sta a:.loword(menuTilemap),x
    inx
    inx
    lda #$A024
    jsr Menu_DrawFrameEdge
    lda #$E020
    sta a:.loword(menuTilemap),x
    pla
    clc
    adc #$0040
    tax
    sep #$20
    .a8
    rts

; Writes tile word A loopColumns times at menuTilemap+X.
Menu_DrawFrameEdge:
    rep #$20
    .a16
    sta a:.loword(menuTilemap),x
    inx
    inx
    sep #$20
    .a8
    dec a:.loword(loopColumns)
    bne Menu_DrawFrameEdge
    lda a:.loword(windowWidth)
    sta a:.loword(loopColumns)
    rep #$20
    .a16
    rts

; DMA menuTilemap ($800 bytes) to VRAM $5800.
Menu_UploadTilemap:
    rep #$20
    .a16
    lda #$5800
    sta f:VMADDL
    lda #$0800
    sta a:.loword(uiDmaSize)
    lda #$9000
    sta a:.loword(uiDmaSource)
    sep #$20
    .a8
    jsr Menu_DmaVramFromRam
    rts

; DMA uiDmaSource (bank C7) -> VMDATA, uiDmaSize bytes.
Menu_DmaVramFromRom:
    .a8
    lda #$C7
    bra Menu_DmaVram

; DMA uiDmaSource (bank $7E) -> VMDATA, uiDmaSize bytes.
Menu_DmaVramFromRam:
    .a8
    lda #$7E

; DMA uiDmaSource (bank A) -> VMDATA, uiDmaSize bytes; channel 7.
Menu_DmaVram:
    sta f:A1B7
    rep #$20
    .a16
    lda a:.loword(uiDmaSize)
    sta f:DASL7
    lda a:.loword(uiDmaSource)
    sta f:A1TL7
    sep #$20
    .a8
    lda #$01
    sta f:DMAP7
    lda #$18
    sta f:BBAD7
    lda #$80
    sta f:MDMAEN
    rts

; DMA uiDmaSource (bank C7) -> CGDATA, uiDmaSize bytes.
Menu_DmaCgramFromRom:
    .a8
    lda #$C7
    bra Menu_DmaCgram

; DMA uiDmaSource (bank $7E) -> CGDATA, uiDmaSize bytes.
Menu_DmaCgramFromRam:
    .a8
    lda #$7E

Menu_DmaCgram:
    sta f:A1B7
    rep #$20
    .a16
    lda a:.loword(uiDmaSource)
    sta f:A1TL7
    lda a:.loword(uiDmaSize)
    sta f:DASL7
    sep #$20
    .a8
    lda #$00
    sta f:DMAP7
    lda #$22
    sta f:BBAD7
    lda #$80
    sta f:MDMAEN
    rts

; Widget 2: tile block C7:77C7 with an attribute byte ORed into every entry.
Menu_WidgetBlockWithAttr:
    ldx a:$0000,y
    iny
    iny
    lda a:$0000,y
    iny
    phy
    .i16
    ldy #.loword(Menu_Layouts+733)
    sta f:uiTemp4
    jsr Menu_DrawTileBlock
    .a8
    lda #$00
    sta f:uiTemp4
    ply
    rts

; Widget 3: tile block C7:7703, or C7:7765 when the controller of menuCharacter has a
; nonzero mode in $EE.
Menu_WidgetControllerBlock:
    ldx a:$0000,y
    iny
    iny
    phy
    .i16
    ldy #.loword(Menu_Layouts+537)
    phx
    lda f:menuCharacter
    inc a
    ldx #$FFFF
@findController:
    inx
    cpx #$0003
    beq @checkMode
    cmp z:controllerCharMask,x
    bne @findController
@checkMode:
    lda z:controllerConfig,x
    .a8
    and #$03
    beq @drawBlock
    ldy #.loword(Menu_Layouts+635)
@drawBlock:
    plx
    jsr Menu_DrawTileBlock
    ply
    rts

; Widget 4: reads the tilemap position from the widget record at Y (Y += 2) and draws the 4x4 tile
; block C7:76AF (Menu_DrawTileBlock). Used by the file, window-edit and controller screens.
Menu_WidgetBlock4x4:
    ldx a:$0000,y
    iny
    iny
    phy
    .i16
    ldy #.loword(Menu_Layouts+453)
    jsr Menu_DrawTileBlock
    ply
    rts

; Widget 5: as Menu_WidgetBlock4x4 with the 4x2 tile block C7:76E3; only the magic levels screen's
; widget list uses it.
Menu_WidgetMagicLevelsBlock:
    ldx a:$0000,y
    iny
    iny
    phy
    .i16
    ldy #.loword(Menu_Layouts+505)
    jsr Menu_DrawTileBlock
    ply
    rts

; Widget 6: as Menu_WidgetBlock4x4 with the 4x2 tile block C7:76D1 (same tiles as C7:76E3); only the
; weapon levels screen's widget list uses it.
Menu_WidgetWeaponLevelsBlock:
    ldx a:$0000,y
    iny
    iny
    phy
    .i16
    ldy #.loword(Menu_Layouts+487)
    jsr Menu_DrawTileBlock
    ply
    rts

; Widget 6: the option picture of the controller screen. Reads the tilemap position from
; the widget record at Y (Y += 2) and draws the tile block C7:76F5 (Menu_DrawTileBlock).
; Only record C7:75D2 uses it (ControllerEdit_RedrawOption through Menu_DrawOptionPictureFar).
Menu_WidgetOptionPicture:
    ldx a:$0000,y
    iny
    iny
    phy
    .i16
    ldy #.loword(Menu_Layouts+523)
    jsr Menu_DrawTileBlock
    ply
    rts

; Widget 8: as Menu_WidgetBlock4x4 with the 9x1 tile block C7:77D1 (end, ticks, centre mark, end);
; the window-edit screen draws it three times, rows 4, 6 and 8, beside its colour widgets.
Menu_WidgetSliderTrack:
    ldx a:$0000,y
    iny
    iny
    phy
    .i16
    ldy #.loword(Menu_Layouts+743)
    jsr Menu_DrawTileBlock
    ply
    rts

; Widget 9: a 4x4 grid of 4x4-tile cells in alternating attributes (the action grid).
Menu_WidgetCheckerGrid:
    ldx a:$0000,y
    iny
    iny
    phb
    .a8
    lda #$7E
    pha
    plb
    phy
    .i16
    ldy #$0038
    lda #$04
    sta a:.loword(uiTemp2)
@nextRow:
    phx
    lda #$04
    sta a:.loword(uiTemp)
@nextCell:
    phx
    tya
    phy
    jsr Menu_FillTileCell
    ply
    rep #$20
    .a16
    pla
    clc
    adc #$0008
    tax
    sep #$20
    .a8
    tya
    eor #$04
    tay
    dec a:.loword(uiTemp)
    bne @nextCell
    rep #$20
    .a16
    pla
    clc
    adc #$0100
    tax
    sep #$20
    .a8
    tya
    eor #$04
    tay
    dec a:.loword(uiTemp2)
    bne @nextRow
    ply
    plb
    rts

; Fills a 4x4 cell with tile $26, attribute B.
Menu_FillTileCell:
    xba
    .a8
    lda #$04
    sta a:.loword(uiLoopCount)
@nextRow:
    phx
    lda #$04
    sta a:.loword(uiLoopCount2)
    lda #$26
@putTile:
    sta a:.loword(menuTilemap),x
    inx
    xba
    sta a:.loword(menuTilemap),x
    xba
    inx
    dec a:.loword(uiLoopCount2)
    bne @putTile
    rep #$20
    .a16
    tay
    pla
    clc
    adc #$0040
    tax
    tya
    sep #$20
    .a8
    dec a:.loword(uiLoopCount)
    bne @nextRow
    rts

; Draws a tile block (C7: width, height, tile words) at menuTilemap+X, attribute byte
; 7E:A198 ORed in. DB = $C7.
Menu_DrawTileBlock:
    lda a:$0001,y
    sta f:uiScratch+1
    lda a:$0000,y
    sta f:uiScratch
    lda f:uiScratch+1
    sta f:uiLoopCount2
@nextRow:
    phx
    lda f:uiScratch
    sta f:uiTemp
@putTile:
    lda a:$0002,y
    sta f:menuTilemap,x
    lda a:$0003,y
    ora f:uiTemp4
    sta f:menuTilemap+1,x
    inx
    inx
    iny
    iny
    lda f:uiTemp
    dec a
    sta f:uiTemp
    bne @putTile
    rep #$20
    .a16
    pla
    clc
    adc #$0040
    tax
    sep #$20
    .a8
    lda f:uiLoopCount2
    dec a
    sta f:uiLoopCount2
    bne @nextRow
    rts

; Clears $536 bytes at 7E:9C00 (menuOam) and menuTilemap.
Menu_ClearBuffers:
    .i16
    ldx #$0000
    ldy #$0536
@clearOam:
    stz a:.loword(menuOam),x
    inx
    dey
    bne @clearOam
    ldx #$0800
    ldy #$0000
    .a8
    lda #$00
@clearTilemap:
    sta a:.loword(menuTilemap),y
    iny
    dex
    bne @clearTilemap
    rts

; Uploads the 4 tilemap rows of the window preview to VRAM $58C1.
Menu_UploadPreviewTilemap:
    .a8
    lda #$04
    sta a:.loword(uiLoopCount)
    .i16
    ldy #$58C1
    sty a:.loword(uiScratch)
    ldy #$9182
    sty a:.loword(uiDmaSource)
@nextRow:
    rep #$20
    .a16
    lda a:.loword(uiScratch)
    pha
    sta f:VMADDL
    lda #$0078
    sta a:.loword(uiDmaSize)
    sep #$20
    .a8
    jsr Menu_DmaVramFromRam
    rep #$20
    .a16
    pla
    clc
    adc #$0020
    sta a:.loword(uiScratch)
    lda a:.loword(uiDmaSource)
    clc
    adc #$0040
    sta a:.loword(uiDmaSource)
    sep #$20
    .a8
    dec a:.loword(uiLoopCount)
    bne @nextRow
    rts

; Sets up the PPU for menus: BG mode 5, BG1 map $4800, BG2 map $5800, tiles $4000/$6000,
; main and sub screen BG1+BG2+OBJ, OBSEL = 2.
Menu_SetupPpu:
    phb
    .a8
    lda #$00
    pha
    plb
    lda #$05
    sta a:BGMODE
    lda #$48
    sta a:BG1SC
    lda #$58
    sta a:BG2SC
    lda #$64
    sta a:BG12NBA
    stz a:BG2HOFS
    stz a:BG2HOFS
    stz a:MOSAIC
    lda #$FF
    sta a:BG2VOFS
    sta a:BG2VOFS
    lda #$30
    sta a:CGWSEL
    lda #$13
    sta a:TM
    sta a:TS
    lda #$02
    sta a:OBSEL
    plb
    rts

; Sets up a menu screen (A = mode): NMI only, forced blank, graphics, PPU, palette;
; saves nmiVector in menuSavedNmiVector and installs JML Menu_Nmi. Sets DB = $7E (kept).
Menu_InitScreen:
    pha
    .a8
    lda #$7E
    pha
    plb
    lda #$01
    sta f:NMITIMEN
    lda #$00
    sta f:HDMAEN
    stz a:.loword(menuScroll)
    stz a:.loword(menuFlags)
    stz a:.loword(menuCursor)
    stz a:.loword(savedMagicCursor)
    lda #$05
    sta f:dialogueBgMode
    lda #$00
    sta f:dialogueRequests
    sta f:dialogueRequestLog
    sta f:dialogueFlags
    lda #$10
    tsb a:.loword(menuModeFlags)
    lda #$80
    sta f:INIDISP
    sta f:VMAIN
    jsr Menu_LoadGraphics
    jsr Menu_SetupPpu
    jsr Menu_CopyFrameTiles
    jsr Menu_WidenTiles
    .i16
    ldx #$0420
    stx a:.loword(uiDmaSize)
    ldx #$6000
    stx a:.loword(textVramAddr)
    jsr Menu_UploadTiles
    jsr Menu_LoadSpriteTiles
    pla
    jsr Menu_LoadPalette
    rep #$20
    .a16
    lda f:nmiVector+2
    sta a:.loword(menuSavedNmiVector+2)
    lda f:nmiVector
    sta a:.loword(menuSavedNmiVector)
    lda #.loword(Menu_Nmi)
    sta f:nmiVector+1
    sep #$20
    .a8
    lda #^Menu_Nmi
    sta f:nmiVector+3
    lda #$5C
    sta f:nmiVector
    rts

; Enters menuState: forced blank, menuNextState = $FF, menuFlags = $80, menuLayoutPtr.
Menu_EnterState:
    .a8
    lda #$01
    sta f:NMITIMEN
    lda #$80
    sta f:INIDISP
    stz a:.loword(menuItemCount)
    lda #$FF
    sta a:.loword(menuNextState)
    lda #$80
    sta a:.loword(menuFlags)
    rep #$20
    .a16
    lda a:.loword(menuState)
    and #$00FF
    asl a
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    adc #.loword(Menu_Layouts+800)
    sta a:.loword(menuLayoutPtr)
    sep #$20
    .a8
    rts

; File-screen state: counts titleIdleFrames while no button is held; at $0708 leaves the
; screen (Title_RunFileSelect then restarts the title).
Menu_CountIdleFrames:
    lda a:.loword(menuState)
    .a8
    cmp #MENU_STATE_FILE_SELECT
    bne @done
    lda a:.loword(menuPreviousPads)
    ora a:.loword(menuPreviousPads+1)
    bne @buttonHeld
    ldy a:.loword(titleIdleFrames)
    iny
    .i16
    cpy #$0708
    bne @storeIdle
    lda #$01
    tsb a:.loword(menuFlags)
    bra @done
@buttonHeld:
    ldy #$0000
@storeIdle:
    sty a:.loword(titleIdleFrames)
@done:
    rts

; Waits for the start of the next vblank (HVBJOY bit 7).
Ui_WaitForVblank:
    lda f:HVBJOY
    .a8
    and #$80
    bne Ui_WaitForVblank
@waitStart:
    lda f:HVBJOY
    and #$80
    beq @waitStart
    rts

; Fades the screen out over 8 frames (skipped when menuModeFlags bit 4).
Menu_FadeOut:
    lda f:menuModeFlags
    .a8
    bit #$10
    bne @done
    lda #$0F
@fadeStep:
    pha
    jsr Ui_WaitForVblank
    pla
    sta f:INIDISP
    dec a
    dec a
    cmp #$FF
    bne @fadeStep
    lda #$00
    sta f:INIDISP
@done:
    rts

; Plays the open sound (except on the file screen) and fades the screen in.
Menu_FadeIn:
    lda a:.loword(menuState)
    beq @fadeIn
    .a8
    lda #UI_SFX_OPEN
    jsr Ui_PlaySoundEffect
@fadeIn:
    lda #$00
@fadeStep:
    pha
    jsr Ui_WaitForVblank
    pla
    sta f:INIDISP
    inc a
    inc a
    cmp #$0F
    bcc @fadeStep
    jsr Ui_WaitForVblank
    lda #$0F
    sta f:INIDISP
    rts

; menuCharacterController = the controller whose controllerCharMask has the bit of
; menuCharacter (0 if none).
Menu_FindCharacterController:
    phb
    .a8
    lda #$7E
    pha
    plb
    lda f:menuCharacter
    asl a
    bne @findController
    inc a
@findController:
    .i16
    ldx #$0000
    sta a:.loword(uiScratch)
@nextController:
    lda z:controllerCharMask,x
    and #$7F
    cmp a:.loword(uiScratch)
    beq @store
    inx
    cpx #$0003
    bne @nextController
    ldx #$0000
@store:
    txa
    sta a:.loword(menuCharacterController)
    lda #$00
    sta a:.loword(ram_7EA221)
    plb
    rts

; From Menu_RedrawLayout: on the weapon levels screen (menuState 9) with menuCharacter 0, fills
; two 10-word strips of menuTilemap (offset $68 and $A8, row 1-2 from column 20) with $1414.
WeaponLevels_FillTopStrip:
    lda a:.loword(menuState)
    .a8
    cmp #MENU_STATE_WEAPON_LEVELS
    bne @done
    lda f:menuCharacter
    bne @done
    .i16
    ldx #$0068
    ldy #$0014
    lda #$14
@fillRow:
    sta a:.loword(menuTilemap),x
    sta a:.loword(menuTilemap+64),x
    inx
    dey
    bne @fillRow
@done:
    rts

; Writes "[name menuCharacter]" to 7E:9C00 and draws it with C7:5D96 (VRAM $6360).
; JSL (from C7:630D); returns RTL.
Menu_DrawCharacterName:
    .a8
    lda #$57
    sta a:.loword(menuOam)
    lda f:menuCharacter
    sta a:.loword(menuOam+1)
    .i16
    ldx #$0002
    phx
    ldx #$6360
    stx a:.loword(textVramAddr)
    ldx #$0180
    stx a:.loword(uiDmaSize)
    ldx #$00C0
    stx a:.loword(textRowVramStep)
    lda #$01
    sta a:.loword(uiTemp)
    plx
    jsl MenuText_RenderFar
    rtl

; Plays UI sound A: copies the 4-byte command Ui_SoundCommands[A] to soundCommand and
; calls Sound_Command.
Ui_PlaySoundEffect:
    tax
    phb
    .a8
    lda #$00
    pha
    plb
    txa
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    tax
    sep #$20
    .a8
    .i16
    ldy #$0000
    lda #$04
@copyByte:
    xba
    lda f:Ui_SoundCommands,x
    sta a:soundCommand,y
    inx
    iny
    xba
    dec a
    bne @copyByte
    plb
    jsl Sound_Command
    rts

; Out: A = how many of the event flags $90-$97 (7E:CF90-CF97) equal 1. JSL, returns RTL.
Event_CountFlagsEqualOne:
    phx
    .i16
    ldx #$0000
    ldy #$0000
@nextFlag:
    lda a:$CF90,x
    inx
    .a8
    cmp #$01
    bne @next
    iny
@next:
    cpx #$0008
    bne @nextFlag
    tya
    plx
    rtl

; Counts the event flags $90-$97 whose value is 1 in a save slot: 8 nibbles in the 4 SRAM
; bytes 30:60CB+X (SaveSlot event flags start at +$83; flag $90 is byte +$CB).
; In: X = slot offset, A 8-bit. Out: Y = count. Far (RTL); caller Save_CountSavedFlags.
Save_CountSlotFlags:
    .i16
    ldy #$0000
    .a8
    lda #$04
@nextByte:
    xba
    lda f:$3060CB,x
    pha
    and #$0F
    cmp #$01
    bne @checkHighNibble
    iny
@checkHighNibble:
    pla
    and #$F0
    cmp #$10
    bne @next
    iny
@next:
    inx
    xba
    dec a
    bne @nextByte
    rtl

; UI sound commands, 4 bytes each (soundCommand + 3 operands): 0-7 sound effects
; $13 $14 $07 $A4 $0C $0D $0E $A3, 8 = play song $12.
Ui_SoundCommands:
    .byte $02, $13, $0F, $00
    .byte $02, $14, $0F, $00
    .byte $02, $07, $0F, $00
    .byte $02, $A4, $0F, $00
    .byte $02, $0C, $0F, $00
    .byte $02, $0D, $0F, $00
    .byte $02, $0E, $0F, $00
    .byte $02, $A3, $0F, $00
    .byte $01, $12, $02, $FF

; First OAM offset and sprite count of the cursor of each character (3 = editing).
Menu_CursorSprites:
    .byte $10, $08
    .byte $30, $08
    .byte $50, $10
    .byte $00, $04

; Menu mode (A of Menu_RunScreen) -> first menuState.
Menu_ModeStates:
    .byte $03, $07, $09, $04, $06, $05, $00, $01

Menu_WidgetHandlers:
    .addr .loword(Menu_WidgetFrame)
    .addr .loword(Menu_WidgetBlockWithAttr)
    .addr .loword(Menu_WidgetControllerBlock)
    .addr .loword(Menu_WidgetBlock4x4)
    .addr .loword(Menu_WidgetMagicLevelsBlock)
    .addr .loword(Menu_WidgetWeaponLevelsBlock)
    .addr .loword(Menu_WidgetOptionPicture)
    .addr .loword(Menu_WidgetSliderTrack)
    .addr .loword(Menu_WidgetCheckerGrid)

; Set-up routine of each menuState (JSL into bank C7).
Menu_StateInits:
    .addr .loword(Menu_InitFileSelect)
    .addr .loword(Menu_InitSave)
    .addr .loword(Menu_InitFileSubmenu)
    .addr .loword(Menu_InitNaming)
    .addr .loword(Menu_InitActionGrid)
    .addr .loword(Menu_InitWindowEdit)
    .addr .loword(Menu_InitControllerEdit)
    .addr .loword(Menu_InitStatus)
    .addr .loword(Menu_InitMagicLevels)
    .addr .loword(Menu_InitWeaponLevels)
    .addr .loword(Menu_InitSaveConfirm)

; Set-up of the magic-level page, state 8 (MagicLevels_Init, C7:62FD).
Menu_InitMagicLevels:
    jsl MagicLevels_Init
    rts

; Set-up of the weapon-level page, state 9 (WeaponLevels_Init, C7:6304).
Menu_InitWeaponLevels:
    jsl WeaponLevels_Init
    rts

; Set-up of the status screen (C7:633C).
Menu_InitStatus:
    jsl Status_Init
    rts

; Set-up of the action grid (C7:6BE3).
Menu_InitActionGrid:
    jsl ActionGrid_Init
    rts

; Set-up of the naming screen (C7:5000).
Menu_InitNaming:
    jsl NameEntry_Init
    rts

; Set-up of the file screen (C7:5229).
Menu_InitFileSelect:
    jsl FileMenu_Init
    rts

; Set-up of file-screen state 2 (C7:5278).
Menu_InitFileSubmenu:
    jsl FileSubmenu_Init
    rts

; Set-up of the save screen (C7:5273).
Menu_InitSave:
    jsl SaveMenu_Init
    rts

; Set-up of the save confirmation (C7:52AF).
Menu_InitSaveConfirm:
    jsl SaveConfirm_Init
    rts

; Set-up of the window-edit screen (C7:5FFD).
Menu_InitWindowEdit:
    jsl WindowEdit_Init
    rts

; Set-up of the controller-edit screen (C7:6DAB).
Menu_InitControllerEdit:
    jsl ControllerEdit_Init
    rts

; JSL wrappers (C0:2AC7-2B05) of the routines named without "Far", for bank C7.
Menu_ClearTimersFar:
    jsr Menu_ClearTimers
    rtl

Menu_DrawScreenFar:
    jsr Menu_DrawScreen
    rtl

Menu_HideAllSpritesFar:
    jsr Menu_HideAllSprites
    rtl

Menu_UploadOamFar:
    jsr Menu_UploadOam
    rtl

Menu_UploadTilemapFar:
    jsr Menu_UploadTilemap
    rtl

Menu_RenderTextLineFar:
    jsr Menu_RenderTextLine
    rtl

Menu_UploadTilesFar:
    jsr Menu_UploadTiles
    rtl

Menu_RedrawLayoutFar:
    stz a:.loword(menuItemCount)
    jsr Menu_RedrawLayout
    rtl

Ui_WaitForVblankFar:
    jsr Ui_WaitForVblank
    rtl

Menu_DmaVramFar:
    jsr Menu_DmaVram
    rtl

Ui_PlayCursorSoundFar:
    jsr Ui_PlayCursorSound
    rtl

; JSL form of Menu_WidgetOptionPicture (Y = widget record, DB = $C7 set by the caller).
Menu_DrawOptionPictureFar:
    jsr Menu_WidgetOptionPicture
    rtl

Menu_UploadWindowPreviewFar:
    jsr Menu_UploadWindowPreview
    rtl

Menu_WidenTilesFar:
    jsr Menu_WidenTiles
    rtl

Ui_PlaySoundEffectFar:
    jsr Ui_PlaySoundEffect
    rtl

; Calls the Menu_ButtonHandlers entry of every button held on the menu controller (A, X,
; L, R, B, Y, Select, Start, Up, Down, Left, Right) for menuState, the idle handler when
; none is held, then saves the pads in menuPreviousPads. D = 0.
Menu_DispatchButtons:
    jsr Menu_GetPadOffset
    phx
    stz a:.loword(menuButtonIndex)
    .a8
    lda #$80
    and z:joypadHeld,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$40
    and z:joypadHeld,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$20
    and z:joypadHeld,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$10
    and z:joypadHeld,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$80
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$40
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$20
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$10
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$08
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$04
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$02
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$01
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    jsr Menu_CallIdleHandler
    plx
    lda #$06
    .i16
    ldx #$0000
@savePads:
    xba
    lda z:joypadHeld,x
    sta a:.loword(menuPreviousPads),x
    inx
    xba
    dec a
    bne @savePads
    rts

; If A (the masked button bit) is nonzero, calls Menu_ButtonHandlers[menuButtonIndex * 11
; + menuState].
Menu_CallButtonHandler:
    phx
    beq @done
    jsr Menu_ButtonHandlerIndex
    jsr (.loword(Menu_ButtonHandlers),x)
@done:
    plx
    rts

; When no button is held: calls Menu_IdleHandlers[menuState].
Menu_CallIdleHandler:
    phx
    lda z:joypadHeld,x
    ora z:joypadHeld+1,x
    bne @done
    .a8
    lda #$00
    xba
    lda f:menuState
    asl a
    tax
    jsr (.loword(Menu_IdleHandlers),x)
@done:
    plx
    rts

; Window edit: with Left / Right held calls C7:62A5 / C7:6292 (Y = colour component).
WindowEdit_AdjustColour:
    jsr Menu_GetPadOffset
    phx
    lda z:joypadHeld+1,x
    .a8
    and #$02
    beq @checkRight
    jsl WindowEdit_DecreaseComponent
@checkRight:
    plx
    lda z:joypadHeld+1,x
    and #$01
    beq @done
    jsl WindowEdit_IncreaseComponent
    lda #$80
    tsb a:.loword(menuModeFlags)
@done:
    rts

; Waits until the automatic joypad read is finished (HVBJOY bit 0), then reads the pads
; (C0:8000, X 8-bit) into joypadHeld.
Menu_ReadPads:
    lda f:HVBJOY
    .a8
    and #$01
    bne Menu_ReadPads
    sep #$10
    .i8
    jsl Joy_PollFar
    rep #$10
    .i16
    rts

; Window edit, A held: adjust component 0.
WindowEdit_AdjustWithA:
    .i16
    ldy #$0000
    bra WindowEdit_AdjustComponent

; Window edit, X held: adjust component 2.
WindowEdit_AdjustWithX:
    .i16
    ldy #$0002
    bra WindowEdit_AdjustComponent

; Window edit, Y held: adjust component 1.
WindowEdit_AdjustWithY:
    .i16
    ldy #$0001

WindowEdit_AdjustComponent:
    jsr WindowEdit_AdjustColour
    rts

; Window edit, B/Start pressed: C7:6FA7, leave.
WindowEdit_Accept:
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    jsl Menu_StoreControllerConfig
    .a8
    lda #$01
    tsb a:.loword(menuFlags)
@done:
    rts

; Window edit, Select pressed: C7:626A; undoes the change if one is pending, else leaves.
WindowEdit_Revert:
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    jsl WindowEdit_RestoreSettings
    .a8
    lda #$80
    bit a:.loword(menuModeFlags)
    beq @leave
    jsr Ui_PlayCancelSound
    jsl WindowEdit_RedrawPreview
    lda #$80
    trb a:.loword(menuModeFlags)
    bra @done
@leave:
    lda #$01
    tsb a:.loword(menuFlags)
    jsl Menu_StoreControllerConfig
@done:
    rts

; Window edit, Up (no A/X/Y): next windowStyle.
WindowEdit_NextStyle:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    bit #$C0
    bne @done
    lda z:joypadHeld+1,x
    bit #$40
    bne @done
    lda a:.loword(windowStyle)
    inc a
    and #$07
    sta a:.loword(windowStyle)
    jsl WindowEdit_RedrawPreview
@done:
    rts

; Window edit, Down: previous windowStyle.
WindowEdit_PrevStyle:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    bit #$C0
    bne @done
    lda z:joypadHeld+1,x
    bit #$40
    bne @done
    lda a:.loword(windowStyle)
    dec a
    and #$07
    sta a:.loword(windowStyle)
    jsl WindowEdit_RedrawPreview
@done:
    rts

; Window edit, Left: previous pattern of the style.
WindowEdit_PrevPattern:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    bit #$C0
    bne @done
    lda z:joypadHeld+1,x
    bit #$40
    bne @done
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda a:.loword(windowPatterns),x
    dec a
    and #$07
    sta a:.loword(windowPatterns),x
    jsl WindowEdit_RedrawPreview
@done:
    rts

; Window edit, Right: next pattern of the style.
WindowEdit_NextPattern:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    bit #$C0
    bne @done
    lda z:joypadHeld+1,x
    bit #$40
    bne @done
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda a:.loword(windowPatterns),x
    inc a
    and #$07
    sta a:.loword(windowPatterns),x
    jsl WindowEdit_RedrawPreview
@done:
    rts

; File/save screens, Up/Select pressed alone: menuCursor - 1 (wraps), redrawing the cursor.
FileMenu_CursorUp:
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq FileMenu_CursorDone
    .a8
    and #$F0
    bne FileMenu_CursorDone
    lda f:menuState
    cmp #MENU_STATE_FILE_SELECT
    bne @moveUp
    lda f:saveSlotStatus
    inc a
    beq FileMenu_CursorDone
@moveUp:
    jsl Menu_UnhighlightItem
    lda a:.loword(menuCursor)
    dec a
    cmp #$FF
    bne @storeCursor
    lda a:.loword(menuItemCount)
    dec a
@storeCursor:
    sta a:.loword(menuCursor)
    jsl Menu_HighlightItem

FileMenu_CursorDone:
    rts

; File/save screens, Down pressed alone: menuCursor + 1 (wraps).
FileMenu_CursorDown:
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    .a8
    and #$F0
    bne FileMenu_CursorDone
    lda f:menuState
    cmp #MENU_STATE_FILE_SELECT
    bne @moveDown
    lda f:saveSlotStatus
    inc a
    beq @done
@moveDown:
    jsl Menu_UnhighlightItem
    lda a:.loword(menuCursor)
    inc a
    cmp a:.loword(menuItemCount)
    bne @storeCursor
    lda #$00
@storeCursor:
    sta a:.loword(menuCursor)
    jsl Menu_HighlightItem
@done:
    rts

; File screen, B/Start pressed (controller 0): confirm sound, C7:5F4A.
FileMenu_Confirm:
    lda z:joypadHeld+1
    cmp a:.loword(menuPreviousPads+1)
    beq @done
    jsr Ui_PlayConfirmSound
    jsl FileMenu_StartOrContinue
@done:
    rts

; Level pages, R: to the magic-level page, state 8 (not for character 0), keeping each page's cursor.
Menu_PageToMagicLevels:
    lda f:menuCharacter
    beq @done
    .a8
    lda #MENU_STATE_MAGIC_LEVELS
    sta a:.loword(menuNextState)
    lda a:.loword(menuCursor)
    sta a:.loword(savedWeaponCursor)
    lda a:.loword(savedMagicCursor)
    sta a:.loword(menuCursor)
    bra Menu_SwitchPage
@done:
    rts

; Level pages, L: to the weapon-level page, state 9.
Menu_PageToWeaponLevels:
    .a8
    lda #MENU_STATE_WEAPON_LEVELS
    sta a:.loword(menuNextState)
    lda a:.loword(menuCursor)
    sta a:.loword(savedMagicCursor)
    lda a:.loword(savedWeaponCursor)
    sta a:.loword(menuCursor)

Menu_SwitchPage:
    jsr Ui_PlayConfirmSound
    .a8
    lda #$40
    trb a:.loword(menuFlags)
    lda #$01
    tsb a:.loword(menuFlags)
    rts

; Paged screens, B/Start: first press shows the item cursor, the second confirms (C7:6401).
Menu_SelectOrConfirmItem:
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    .a8
    lda #$08
    bit a:.loword(menuModeFlags)
    bne @confirmItem
    tsb a:.loword(menuModeFlags)
    lda #$40
    and a:.loword(menuFlags)
    bne @done
    lda a:.loword(menuState)
    pha
    lda #MENU_STATE_CONTROLLER
    sta a:.loword(menuState)
    jsl Menu_HighlightItem
    pla
    jsr Ui_PlayConfirmSound
    sta a:.loword(menuState)
    lda #$40
    tsb a:.loword(menuFlags)
    bra @done
@confirmItem:
    jsr Ui_PlayConfirmSound
    jsl LevelsPage_ShowDetail
@done:
    rts

; Two-column item cursor up (menuCursor - 2, wraps). Only while the cursor is shown.
Menu_TwoColumnCursorUp:
    lda a:.loword(menuFlags)
    .a8
    bit #$40
    beq @done
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    jsl Menu_UnhighlightItem
    lda a:.loword(menuCursor)
    beq @wrapFromColumn0
    cmp #$01
    beq @wrapFromColumn1
    dec a
    dec a
    bra @storeCursor
@wrapFromColumn1:
    lda a:.loword(menuItemCount)
    dec a
    dec a
    bra @storeCursor
@wrapFromColumn0:
    lda a:.loword(menuItemCount)
    dec a
@storeCursor:
    sta a:.loword(menuCursor)
    jsl Menu_HighlightItem
@done:
    rts

; Two-column item cursor down (menuCursor + 2, wraps for 8 items).
Menu_TwoColumnCursorDown:
    lda a:.loword(menuFlags)
    .a8
    bit #$40
    beq @done
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq Menu_TwoColumnCursorLeftDone
    jsl Menu_UnhighlightItem
    lda a:.loword(menuCursor)
    cmp #$06
    beq @wrapToColumn1
    cmp #$07
    beq @wrapToColumn0
    inc a
    inc a
    bra @storeCursor
@wrapToColumn1:
    lda #$01
    bra @storeCursor
@wrapToColumn0:
    lda #$00
@storeCursor:
    sta a:.loword(menuCursor)
    jsl Menu_HighlightItem
@done:
    rts

; Item cursor left (menuCursor - 1, wraps).
Menu_TwoColumnCursorLeft:
    lda a:.loword(menuFlags)
    .a8
    bit #$40
    beq Menu_TwoColumnCursorLeftDone
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq Menu_TwoColumnCursorLeftDone
    jsl Menu_UnhighlightItem
    lda a:.loword(menuCursor)
    dec a
    cmp #$FF
    bne @storeCursor
    lda a:.loword(menuItemCount)
    dec a
@storeCursor:
    sta a:.loword(menuCursor)
    jsl Menu_HighlightItem

Menu_TwoColumnCursorLeftDone:
    rts

; Item cursor right (menuCursor + 1, wraps).
Menu_TwoColumnCursorRight:
    lda a:.loword(menuFlags)
    .a8
    bit #$40
    beq @done
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    jsl Menu_UnhighlightItem
    lda a:.loword(menuCursor)
    inc a
    cmp a:.loword(menuItemCount)
    bne @storeCursor
    lda #$00
@storeCursor:
    sta a:.loword(menuCursor)
    jsl Menu_HighlightItem
@done:
    rts

; Save screen, B/Start: to the confirmation (state $0A), confirm sound.
SaveMenu_SelectSlot:
    jsr Menu_ComparePadHigh
    beq @done
    .a8
    lda #MENU_STATE_SAVE_CONFIRM
    sta a:.loword(menuNextState)
    lda #$01
    tsb a:.loword(menuFlags)
    lda #$20
    trb a:.loword(menuModeFlags)
    jsr Ui_PlayConfirmSound
@done:
    rts

; Save confirmation, B/Start (new press): saves (C7:55D6), stores the slot in SRAM $307FFF,
; leaves with sound 2.
SaveMenu_ConfirmSave:
    jsr Menu_GetPadOffset
    lda a:.loword(menuPreviousPads+1),x
    .a8
    bit #$80
    bne @done
    jsl Save_WriteSlot
    lda a:.loword(menuCursor)
    sta f:$307FFF
    lda #$01
    tsb a:.loword(menuFlags)
    lda #$20
    trb a:.loword(menuModeFlags)
    lda #UI_SFX_SAVED
    jsr Ui_PlaySoundEffect
@done:
    rts

; Save confirmation, Y/Select: back to the save screen, cancel sound.
SaveMenu_CancelConfirm:
    jsr Menu_ComparePadHigh
    beq @done
    .a8
    lda #MENU_STATE_SAVE
    sta a:.loword(menuNextState)
    lda a:.loword(menuCursor)
    sta f:$307FFF
    lda #$01
    tsb a:.loword(menuFlags)
    jsr Ui_PlayCancelSound
@done:
    rts

; File-screen state 2, B/Start (new press): C7:557A; then C7:5F4A with menuCursor = 0
; when menuModeFlags bit 2 is set, otherwise leaves the state.
FileSubmenu_Confirm:
    jsr Menu_ComparePadHigh
    beq @clearFlag
    jsl Save_LoadSlot
    lda a:.loword(menuModeFlags)
    .a8
    bit #$04
    beq @leaveState
    stz a:.loword(menuCursor)
    jsl FileMenu_StartOrContinue
    bra @clearFlag
@leaveState:
    lda #$01
    tsb a:.loword(menuFlags)
@clearFlag:
    lda #$04
    trb a:.loword(menuModeFlags)
    rts

; Status screen, B/Start: the next valid menuCharacter (C7:6BC7 / C7:6BB7), redraw.
Status_NextCharacter:
    phy
    jsr Menu_ComparePadHigh
    beq @done
    lda f:menuCharacter
    jsl Menu_NextCharacterIndex
    tay
    jsl Menu_TestCharacterPresent
    beq @selectCharacter
    tya
    jsl Menu_NextCharacterIndex
    tay
    jsl Menu_TestCharacterPresent
    bne @done
@selectCharacter:
    tya
    sta f:menuCharacter
    .a8
    lda #MENU_STATE_STATUS
    sta a:.loword(menuNextState)
    jsr Ui_PlayConfirmSound
    lda #$01
    tsb a:.loword(menuFlags)
@done:
    ply
    rts

; Action grid, B/Start: starts editing (cursor stops blinking), or ends it and leaves.
ActionGrid_ToggleEdit:
    jsr Menu_ComparePadHigh
    beq @done
    lda a:.loword(menuModeFlags)
    .a8
    bit #$20
    bne @endEdit
    jsr Ui_PlayConfirmSound
    jsr Menu_RaiseSpritePriority
    jsl ActionGrid_DrawCaptionEdit
    lda #$20
    tsb a:.loword(menuModeFlags)
    bra @done
@endEdit:
    jsl ActionGrid_Apply
    lda #$01
    tsb a:.loword(menuFlags)
    lda #$20
    trb a:.loword(menuModeFlags)
@done:
    rts

; Action grid, Up: cell - 4 (or previous choice while editing).
ActionGrid_Up:
    jsr Menu_ComparePadHigh
    beq @done
    jsr Ui_PlayCursorSound
    lda a:.loword(menuModeFlags)
    .a8
    bit #$20
    bne @previousChoice
    lda a:.loword(actionGridCell)
    beq @wrapUp
    sec
    sbc #$04
    bcs @storeCell
@wrapUp:
    dec a
@storeCell:
    and #$0F
    sta a:.loword(actionGridCell)
    jsl Menu_DrawArgumentCharacter
    lda #$04
    tsb a:.loword(menuFlags)
    bra @done
@previousChoice:
    lda a:.loword(menuCursor)
    dec a
    cmp #$FF
    bne @storeChoice
    lda a:.loword(menuItemCount)
    dec a
@storeChoice:
    sta a:.loword(menuCursor)
    jsl ActionGrid_PlaceLevelCursor
    jsl NameEntry_DrawCursor
@done:
    rts

; Action grid, Down: cell + 4 (or next choice while editing).
ActionGrid_Down:
    jsr Menu_ComparePadHigh
    beq @done
    jsr Ui_PlayCursorSound
    lda a:.loword(menuModeFlags)
    .a8
    bit #$20
    bne @nextChoice
    lda a:.loword(actionGridCell)
    cmp #$0F
    beq @wrapDown
    clc
    adc #$04
    cmp #$10
    bcc @storeCell
@wrapDown:
    inc a
@storeCell:
    and #$0F
    sta a:.loword(actionGridCell)
    jsl Menu_DrawArgumentCharacter
    lda #$04
    tsb a:.loword(menuFlags)
    bra @done
@nextChoice:
    lda a:.loword(menuCursor)
    inc a
    cmp a:.loword(menuItemCount)
    bne @storeChoice
    lda #$00
@storeChoice:
    sta a:.loword(menuCursor)
    jsl ActionGrid_PlaceLevelCursor
    jsl NameEntry_DrawCursor
@done:
    rts

; Action grid, Left: cell - 1.
ActionGrid_Left:
    jsr Menu_ComparePadHigh
    beq @done
    lda a:.loword(menuModeFlags)
    .a8
    bit #$20
    bne @done
    lda a:.loword(actionGridCell)
    dec a
    and #$0F
    sta a:.loword(actionGridCell)
    jsl Menu_DrawArgumentCharacter
    lda #$04
    tsb a:.loword(menuFlags)
    jsr Ui_PlayCursorSound
@done:
    rts

; Action grid, Right: cell + 1.
ActionGrid_Right:
    jsr Menu_ComparePadHigh
    beq @done
    lda a:.loword(menuModeFlags)
    .a8
    bit #$20
    bne @done
    lda a:.loword(actionGridCell)
    inc a
    and #$0F
    sta a:.loword(actionGridCell)
    jsl Menu_DrawArgumentCharacter
    lda #$04
    tsb a:.loword(menuFlags)
    jsr Ui_PlayCursorSound
@done:
    rts

; Controller edit, Select: undoes a pending change (C7:6FB7 ...), else leaves.
ControllerEdit_Revert:
    .a8
    lda #$80
    bit a:.loword(menuModeFlags)
    beq Menu_ExitOnPress
    trb a:.loword(menuModeFlags)
    jsr Ui_PlayCancelSound
    jsl Menu_RevertControllerConfig
    jsl ControllerEdit_BuildOrder
    jsl ControllerEdit_RedrawOption
    jsl ControllerEdit_CopyOrder
    lda #$02
    tsb a:.loword(menuFlags)
    rts

; Controller edit, Start: C7:6FA7, leave on a new press.
ControllerEdit_Exit:
    jsl Menu_StoreControllerConfig
    jsr Menu_ComparePadHigh
    beq @done
    .a8
    lda #$01
    tsb a:.loword(menuFlags)
    lda #$20
    trb a:.loword(menuModeFlags)
@done:
    rts

; Action grid, Y/Select: stops editing (C7:6D57), or leaves.
ActionGrid_CancelOrExit:
    .a8
    lda #$20
    bit a:.loword(menuModeFlags)
    beq Menu_ExitOnPress
    pha
    jsr Menu_RaiseSpritePriority
    pla
    trb a:.loword(menuModeFlags)
    jsr Ui_PlayCancelSound
    jsl ActionGrid_DrawCaptionNormal
    rts

; Leaves the state on a new press of the high pad byte (menuFlags bit 0).
Menu_ExitOnPress:
    jsr Menu_ComparePadHigh
    beq @done
    .a8
    lda #$01
    tsb a:.loword(menuFlags)
    lda #$20
    trb a:.loword(menuModeFlags)
@done:
    rts

; Back to the file screen (state 0), cancel sound.
Menu_ReturnToFileSelect:
    .a8
    lda #MENU_STATE_FILE_SELECT
    sta a:.loword(menuNextState)
    jsr Ui_PlayCancelSound
    lda #$01
    tsb a:.loword(menuFlags)
    rts

; Controller edit, A alone: picks button 3.
ControllerEdit_PickA:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    and #$C0
    cmp #$80
    bne ControllerEdit_PickDone
    lda z:joypadHeld+1,x
    and #$C0
    bne ControllerEdit_PickDone
    lda #$03
    bra ControllerEdit_PickButton

; Controller edit, B alone: picks button 2.
ControllerEdit_PickB:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    and #$C0
    bne ControllerEdit_PickDone
    lda z:joypadHeld+1,x
    and #$C0
    cmp #$80
    bne ControllerEdit_PickDone
    lda #$02
    bra ControllerEdit_PickButton

; Controller edit, X alone: picks button 1.
ControllerEdit_PickX:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    and #$C0
    cmp #$40
    bne ControllerEdit_PickDone
    lda z:joypadHeld+1,x
    and #$C0
    bne ControllerEdit_PickDone
    lda #$01
    bra ControllerEdit_PickButton

; Controller edit, Y alone: picks button 0.
ControllerEdit_PickY:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    and #$C0
    bne ControllerEdit_PickDone
    lda z:joypadHeld+1,x
    and #$C0
    cmp #$40
    bne ControllerEdit_PickDone
    lda #$00

; Records the picked button; the same button picked twice selects it (C7:57DC).
ControllerEdit_PickButton:
    pha
    xba
    lda a:.loword(controllerEditPick+1)
    .a8
    cmp #$04
    bne @storePick
    xba
    sta a:.loword(controllerEditPick+1)
@storePick:
    pla
    sta a:.loword(controllerEditPick)
    cmp a:.loword(controllerEditPick+1)
    bne ControllerEdit_PickDone
    sta a:.loword(controllerEditPick+1)
    pha
    lda #$40
    bit a:.loword(menuModeFlags)
    bne @highlight
    tsb a:.loword(menuModeFlags)
    jsr Ui_PlayCursorSound
    pla
    sta a:.loword(menuCursor)
    pha
@highlight:
    pla
    jsl Menu_HighlightItem
    jsr ControllerEdit_HandleDpad

ControllerEdit_PickDone:
    rts

; Controller edit, nothing held after a face button: resets the pick.
ControllerEdit_Release:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    ora z:joypadHeld+1,x
    bne @done
    lda a:.loword(menuPreviousPads),x
    ora a:.loword(menuPreviousPads+1),x
    .a8
    and #$C0
    beq @done
    jsr Ui_PlayConfirmSound
    jsl Menu_UnhighlightItem
    jsl ControllerEdit_FindConfig
    jsl ControllerEdit_BuildOrder
    stz a:.loword(textLine)
    lda #$04
    sta a:.loword(controllerEditPick+1)
    lda #$02
    tsb a:.loword(menuFlags)
    lda #$40
    trb a:.loword(menuModeFlags)
@done:
    rts

; Controller edit, L/R pressed: confirm sound, C7:6F69, change pending.
ControllerEdit_ToggleOption:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    cmp a:.loword(menuPreviousPads),x
    beq @done
    jsr Ui_PlayConfirmSound
    jsl ControllerEdit_FlipOption
    .a8
    lda #$80
    tsb a:.loword(menuModeFlags)
@done:
    rts

; Controller edit, Right / Left pressed with a face button: C7:6E8B / C7:6E8F.
ControllerEdit_HandleDpad:
    jsr Menu_GetPadOffset
    phx
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    ora z:joypadHeld,x
    .a8
    and #$C0
    beq @done
    lda z:joypadHeld+1,x
    bit #$01
    beq @checkLeft
    jsl ControllerEdit_RotateNext
    jsr Ui_PlayCursorSound
@checkLeft:
    plx
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    bit #$02
    beq @done
    jsl ControllerEdit_RotatePrevious
    jsr Ui_PlayCursorSound
@done:
    plx
    rts

; Paged screens, Y/Select: hides the item cursor and leaves.
Menu_ExitSelection:
    .a8
    lda #$40
    trb a:.loword(menuFlags)
    lda #$08
    trb a:.loword(menuModeFlags)
    lda #$01
    tsb a:.loword(menuFlags)
    rts

; Naming, B: adds the character under the cursor (C7:50E0, C7:5124), up to 6.
NameEntry_AddChar:
    jsr Menu_GetPadOffset
    lda a:.loword(menuPreviousPads+1),x
    .a8
    and #$80
    bne NameEntry_AddCharDone
    lda a:.loword(nameLength)
    cmp #$06
    beq NameEntry_AddCharDone
    jsl NameEntry_GetCharUnderCursor
    bcs NameEntry_AddCharDone
    jsl NameEntry_PutPickedChar
    inc a:.loword(tileColumn)
    inc a:.loword(tileColumn)
    inc a:.loword(nameLength)
    jsr Ui_PlayConfirmSound

NameEntry_AddCharDone:
    rts

; Naming, Select (new press): deletes the last character.
NameEntry_SelectDeletes:
    jsr Menu_GetPadOffset
    lda a:.loword(menuPreviousPads+1),x
    .a8
    and #$20
    bne NameEntry_DeleteDone
    bra NameEntry_DeleteChar

; Naming, Y (new press): deletes the last character.
NameEntry_YDeletes:
    jsr Menu_GetPadOffset
    lda a:.loword(menuPreviousPads+1),x
    .a8
    and #$40
    bne NameEntry_DeleteDone

NameEntry_DeleteChar:
    lda a:.loword(nameLength)
    beq NameEntry_AddCharDone
    dec a:.loword(tileColumn)
    dec a:.loword(tileColumn)
    jsl NameEntry_ErasePickedChar
    dec a:.loword(nameLength)
    jsr Ui_PlayCancelSound

NameEntry_DeleteDone:
    rts

; Naming, Start: accepts a non-empty name (C7:507F, C7:5162; sound 7) or plays sound 3.
NameEntry_Finish:
    jsr Menu_GetPadOffset
    lda a:.loword(menuPreviousPads+1),x
    .a8
    and #$10
    bne @done
    lda a:.loword(nameLength)
    beq @rejectName
    jsl NameEntry_StoreName
    jsl NameEntry_CheckDuplicate
    lda a:.loword(uiTemp)
    beq @rejectName
    lda #UI_SFX_NAME_DONE
    jsr Ui_PlaySoundEffect
    lda #$01
    tsb a:.loword(menuFlags)
    bra @done
@rejectName:
    lda #UI_SFX_ERROR
    jsr Ui_PlaySoundEffect
@done:
    rts

; Naming, Left: cursor 8 pixels left (wraps from $13 to $DB).
NameEntry_CursorLeft:
    jsr Menu_StartRepeatDelay
    lda a:.loword(menuSpriteX)
    sec
    .a8
    sbc #$08
    cmp #$13
    bcs NameEntry_StoreCursor
    lda #$DB
    bra NameEntry_StoreCursor

; Naming, Right: cursor 8 pixels right (wraps).
NameEntry_CursorRight:
    jsr Menu_StartRepeatDelay
    lda a:.loword(menuSpriteX)
    clc
    .a8
    adc #$08
    cmp #$E0
    bcc NameEntry_StoreCursor
    lda #$13

NameEntry_StoreCursor:
    sta a:.loword(menuSpriteX)
    jsl NameEntry_DrawCursor
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    .a8
    and #$0C
    bne @done
    jsr Ui_PlayCursorSound
@done:
    rts

; Naming, nothing held: menuPollTimer = 3 (react on the next frame).
NameEntry_ResetRepeat:
    .a8
    lda #$03
    sta a:.loword(menuPollTimer)
    rts

; If no direction was held before: menuPollTimer = $F2 (auto-repeat delay).
Menu_StartRepeatDelay:
    jsr Menu_GetPadOffset
    lda a:.loword(menuPreviousPads+1),x
    .a8
    and #$0F
    bne @done
    lda #$F2
    sta a:.loword(menuPollTimer)
@done:
    rts

; X = pad offset of menuController. Out: Z set when the pad's high byte equals the
; previous dispatch (no new press).
Menu_ComparePadHigh:
    .a8
    lda #$00
    xba
    lda f:menuController
    asl a
    tax
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    rts

; X = 2 * menuController. A preserved.
Menu_GetPadOffset:
    pha
    .a8
    lda #$00
    xba
    lda f:menuController
    asl a
    tax
    pla
    rts

; X = 2 * (menuButtonIndex * 11 + menuState).
Menu_ButtonHandlerIndex:
    .a8
    lda #$00
    xba
    lda a:.loword(menuButtonIndex)
    sta a:.loword(uiScratch)
    asl a
    asl a
    asl a
    clc
    adc a:.loword(uiScratch)
    adc a:.loword(uiScratch)
    adc a:.loword(uiScratch)
    adc f:menuState
    rep #$20
    .a16
    asl a
    tax
    sep #$20
    .a8
    rts

; Empty handler (RTS).
Menu_IgnoreButton:
    rts

; Button x state matrix: 12 buttons (A X L R B Y Select Start Up Down Left Right) of 11
; states; entry = button * 11 + state.
Menu_ButtonHandlers:
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(WindowEdit_AdjustWithA)
    .addr .loword(ControllerEdit_PickA)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(WindowEdit_AdjustWithX)
    .addr .loword(ControllerEdit_PickX)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(ControllerEdit_ToggleOption)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_PageToWeaponLevels)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(ControllerEdit_ToggleOption)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_PageToMagicLevels)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(FileMenu_Confirm)
    .addr .loword(SaveMenu_SelectSlot)
    .addr .loword(FileSubmenu_Confirm)
    .addr .loword(NameEntry_AddChar)
    .addr .loword(ActionGrid_ToggleEdit)
    .addr .loword(WindowEdit_Accept)
    .addr .loword(ControllerEdit_PickB)
    .addr .loword(Status_NextCharacter)
    .addr .loword(Menu_SelectOrConfirmItem)
    .addr .loword(Menu_SelectOrConfirmItem)
    .addr .loword(SaveMenu_ConfirmSave)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_ExitOnPress)
    .addr .loword(Menu_ReturnToFileSelect)
    .addr .loword(NameEntry_YDeletes)
    .addr .loword(ActionGrid_CancelOrExit)
    .addr .loword(WindowEdit_AdjustWithY)
    .addr .loword(ControllerEdit_PickY)
    .addr .loword(Menu_ExitOnPress)
    .addr .loword(Menu_ExitSelection)
    .addr .loword(Menu_ExitSelection)
    .addr .loword(SaveMenu_CancelConfirm)
    .addr .loword(FileMenu_CursorUp)
    .addr .loword(Menu_ExitOnPress)
    .addr .loword(Menu_ReturnToFileSelect)
    .addr .loword(NameEntry_SelectDeletes)
    .addr .loword(ActionGrid_CancelOrExit)
    .addr .loword(WindowEdit_Revert)
    .addr .loword(ControllerEdit_Revert)
    .addr .loword(Menu_ExitOnPress)
    .addr .loword(Menu_ExitSelection)
    .addr .loword(Menu_ExitSelection)
    .addr .loword(SaveMenu_CancelConfirm)
    .addr .loword(FileMenu_Confirm)
    .addr .loword(SaveMenu_SelectSlot)
    .addr .loword(FileSubmenu_Confirm)
    .addr .loword(NameEntry_Finish)
    .addr .loword(ActionGrid_ToggleEdit)
    .addr .loword(WindowEdit_Accept)
    .addr .loword(ControllerEdit_Exit)
    .addr .loword(Status_NextCharacter)
    .addr .loword(Menu_SelectOrConfirmItem)
    .addr .loword(Menu_SelectOrConfirmItem)
    .addr .loword(SaveMenu_ConfirmSave)
    .addr .loword(FileMenu_CursorUp)
    .addr .loword(FileMenu_CursorUp)
    .addr .loword(FileMenu_CursorUp)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(ActionGrid_Up)
    .addr .loword(WindowEdit_NextStyle)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_TwoColumnCursorUp)
    .addr .loword(Menu_TwoColumnCursorUp)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(FileMenu_CursorDown)
    .addr .loword(FileMenu_CursorDown)
    .addr .loword(FileMenu_CursorDown)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(ActionGrid_Down)
    .addr .loword(WindowEdit_PrevStyle)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_TwoColumnCursorDown)
    .addr .loword(Menu_TwoColumnCursorDown)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(NameEntry_CursorLeft)
    .addr .loword(ActionGrid_Left)
    .addr .loword(WindowEdit_PrevPattern)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_TwoColumnCursorLeft)
    .addr .loword(Menu_TwoColumnCursorLeft)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(NameEntry_CursorRight)
    .addr .loword(ActionGrid_Right)
    .addr .loword(WindowEdit_NextPattern)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_TwoColumnCursorRight)
    .addr .loword(Menu_TwoColumnCursorRight)
    .addr .loword(Menu_IgnoreButton)

; Handler of each state when no button is held.
Menu_IdleHandlers:
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(NameEntry_ResetRepeat)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(ControllerEdit_Release)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)

; 24-bit pointers to the help texts (title_help) and the status texts.
Menu_HelpTextPointers:
    .faraddr Text_TitleHelp
    .faraddr Text_TitleHelp+157
    .faraddr Text_TitleHelp+265
    .faraddr Text_TitleHelp+403
    .faraddr Text_TitleHelp+560
    .faraddr Text_StatusScreen
    .faraddr Text_StatusScreen+136
    .faraddr Text_StatusScreen+275
    .faraddr Text_StatusScreen+476

; 16-bit pointers into the status text (bank C7).
Menu_StatusTextPointers:
    .addr .loword(Text_StatusScreen+578)
    .addr .loword(Text_StatusScreen+590)
    .addr .loword(Text_StatusScreen+599)
    .addr .loword(Text_StatusScreen+608)
    .addr .loword(Text_StatusScreen+617)
    .addr .loword(Text_StatusScreen+629)
    .addr .loword(Text_StatusScreen+639)
    .addr .loword(Text_StatusScreen+646)
    .addr .loword(Text_StatusScreen+656)
    .addr .loword(Text_StatusScreen+662)
    .addr .loword(Text_StatusScreen+672)
    .addr .loword(Text_StatusScreen+679)
    .addr .loword(Text_StatusScreen+688)
    .addr .loword(Text_StatusScreen+699)
    .addr .loword(Text_StatusScreen+711)
    .addr .loword(Text_StatusScreen+719)

Text_TitleHelp:
    .incbin "assets/event/title_help.bin"

Unused_OldStatusNames:
    .incbin "assets/misc/old_status_names.bin"
    .incbin "rom/C037AD.bin"
