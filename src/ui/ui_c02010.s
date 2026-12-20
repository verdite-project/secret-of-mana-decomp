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

; Uploads two tiles (Gfx_MenuFrameTiles+432, planes 2/3 zero) to VRAM $4200 (sprite tiles
; $20-$21 with OBSEL = 2) and 3 colours from Pal_MenuColourSets+$30 to CGRAM $81 (sprite
; palette 0). DB = 0 inside, saved.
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

; Copies the 4 rows of 8 bytes of Menu_FileTileStrip (from its start each call) to
; menuTilemap+Y with a stride of $40. Out: Y += $100 (Menu_LoadGraphics keeps its own Y).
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
    lda f:Menu_FileTileStrip,x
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

; Window-edit state: uploads the preview window tiles ($120 bytes of uiTileStaging to VRAM $61F0)
; and its 8 colours ($10 bytes at 7E:A1A4) to CGRAM $18. A 8-bit, X 16-bit.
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

; Builds the menu palette in menuTilemap: colour 0 from Pal_Menu, then 10 sets of 3 colours
; from Pal_MenuColourSets at colours 1-3 of each 4-colour palette, the mode 4/5 extras
; (Menu_LoadModeColours, In A = menu mode), and DMAs the first $40 bytes (32 colours, so
; sets 1-8) to CGRAM 0. A 8-bit, X/Y 16-bit.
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
    sta a:.loword(paletteSetsLeft)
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
    dec a:.loword(paletteSetsLeft)
    bne @nextSet
    pla
    jsr Menu_LoadModeColours
    lda #$00
    sta f:CGADD
    ldx #.loword(menuTilemap)
    stx a:.loword(uiDmaSource)
    ldx #$0040
    stx a:.loword(uiDmaSize)
    jsr Menu_DmaCgramFromRam
    rts

; Menu modes 4 and 5 (In A = mode): copies set 3 of Pal_MenuColourSets (+$0C) to palettes 3
; and 5 and set 7 (+$24) to palettes 2 and 4 of the buffer built by Menu_LoadPalette.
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

; Widens the $1C tiles (16 bytes each) at menuTilemap into uiTileStaging for the BG mode 5
; hi-res layer: every pixel doubled, each tile becoming a left and a right tile ($20 bytes).
Menu_WidenTiles:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$1C
    sta a:.loword(uiLoopCount2)
@nextTile:
    lda #$10
    sta a:.loword(widenBytesLeft)
@nextByte:
    jsr Menu_WidenByte
    dec a:.loword(widenBytesLeft)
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

; Widens the byte at menuTilemap+Y: high nibble doubled into uiTileStaging+X, low nibble into
; uiTileStaging+$10+X. Out: X += 1, Y += 1; A 8-bit.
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

; Copies the $1C 2bpp tiles (448 bytes) of Gfx_MenuFrameTiles to menuTilemap (source of
; Menu_WidenTiles).
Menu_CopyFrameTiles:
    .i16
    ldx #$0000
    .a8
    lda #$1C
    sta a:.loword(frameTilesLeft)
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
    dec a:.loword(frameTilesLeft)
    bne @nextTile
    rts

; Draws the whole screen of menuState: clears menuBlockAttr, draws the label and help text,
; the save-slot list (FileMenu_DrawSlotList) when menuModeFlags bit 1 (cleared), then falls
; through into Menu_RedrawLayout.
Menu_DrawScreen:
    stz a:.loword(menuBlockAttr)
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

; Redraws the layout of menuState: clears the buffers, draws the window preview first in the
; window-edit state (WindowEdit_DrawPreview), the layout tiles (they set menuWidgetTileBase;
; the status state then forces $2184), the widgets and WeaponLevels_FillTopStrip, and
; uploads the tilemap. A 8-bit, X/Y 16-bit.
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
    stx a:.loword(menuWidgetTileBase)
    jsr Menu_DrawLayoutTiles
    lda a:.loword(menuState)
    cmp #MENU_STATE_STATUS
    bne @drawWidgets
    ldx #$2184
    stx a:.loword(menuWidgetTileBase)
@drawWidgets:
    jsr Menu_DrawLayoutWidgets
    jsr WeaponLevels_FillTopStrip
    jsr Menu_UploadTilemap
    rts

; Draws the label text of the layout (stream = first word at menuLayoutPtr, bank C7) one row
; at a time until menuModeFlags bit 0: labelTextPos starts at $50, each row goes to VRAM
; $6000 + 8 * labelTextPos ($400 bytes) and moves labelTextPos on by twice its width.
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
    sta a:.loword(labelTextWidth)
    pla
    clc
    adc a:.loword(labelTextWidth)
    adc a:.loword(labelTextWidth)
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

; Draws help text menuHelpText ($FF = none; 3-byte stream pointers in Menu_HelpTextPointers,
; bank C0), continuing at labelTextPos, until menuModeFlags bit 0. One column: rows $38 apart,
; +8 after odd lines; menuFlags bit 4: two columns (+$40, then back +$14), the bit cleared
; after 16 lines. Out: A 8-bit.
Menu_DrawHelpText:
    stz a:.loword(loopRows)
    .a8
    lda #$C0
    sta f:textStreamPtr+2
    rep #$20
    .a16
    stz a:.loword(helpLineCount)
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
    lda a:.loword(helpLineCount)
    inc a
    sta a:.loword(helpLineCount)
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
    lda a:.loword(helpLineCount)
    inc a
    sta a:.loword(helpLineCount)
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

; Converts 64 12-byte glyphs from 7E:9000 into $800 bytes of 2bpp tiles at uiTileStaging, two
; glyphs per $40 bytes (top tiles +$00/+$10, bottom tiles +$20/+$30); only the first $400
; are uploaded by the callers.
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

; Converts the 8x12 glyph at menuTilemap+Y into a tile pair at uiTileStaging+X, both planes
; set: rows 0-5 into rows 2-7 of the top tile, rows 6-11 into rows 0-5 of the tile at +$20
; (Menu_ClearGlyphPadding zeroes the other rows). Out: X += $10, Y += 12.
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

; Zeroes 4 bytes at uiTileStaging+X and +$2C+X (the blank rows of a glyph tile pair). Out: X += 4.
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
    lda #.loword(uiTileStaging)
    sta a:.loword(uiDmaSource)
    sep #$20
    .a8
    jsr Menu_DmaVramFromRam
    rts

; Draws the tile list of the layout (third word at menuLayoutPtr, bank C7) into menuTilemap,
; attribute $20: single entries (tile byte, 0 ends; position word; tile+2 below), then runs
; (count byte, 0 ends; first tile; position word; +4 per column). Out: menuWidgetTileBase =
; $20 : tile after the last run ($2050 when there are no runs); DB kept.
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
    stx a:.loword(menuWidgetTileBase)
    rts

; Runs the widget list of the layout (second word at menuLayoutPtr, DB = $C7): low 5 bits =
; widget (1-based, Menu_WidgetHandlers), bit 7 = frame without interior (menuFlags |= $18),
; bit 6 = record the frame (menuFlags |= $20); menuFlags bit 3 is cleared before each.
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

; Widget 1: a frame at the record's position word with height (low byte) and width (high
; byte) from the next word (Y += 4); when menuFlags bit 5 the position and size are recorded
; in menuFrameList[menuItemCount++] and the bit is cleared; clears menuFlags bit 6. DB = $7E inside.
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

; Draws the middle rows of a frame, two tilemap rows per pass, loopRows / 2 passes: edge tile
; $22 (right edge h-flipped), interior filled (Menu_FillFrameInterior) or skipped when menuFlags
; bit 3. In: X = tilemap offset; Out: X past the last row, A 8-bit.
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

; Skips the interior of a frame row: X += 2 * windowWidth. A 16-bit.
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

; Fills the interior of a frame row (loopColumns tiles) from menuWidgetTileBase: top tile,
; tile+2 below, +4 per column; stores the next tile (attribute bit $2000 set) back so the next
; row continues. In: A 16-bit; Out: X advanced, A 8-bit.
Menu_FillFrameInterior:
    lda a:.loword(menuWidgetTileBase)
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
    sta a:.loword(menuWidgetTileBase)
    sep #$20
    .a8
    rts

; Draws the top edge of a frame: corner $20, loopColumns edge tiles $24, h-flipped corner.
; Out: X = start + $40, A 8-bit.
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

; Draws the bottom edge of a frame: as Menu_DrawFrameTop with the tiles v-flipped.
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

; Writes tile word A loopColumns times at menuTilemap+X, then reloads loopColumns from
; windowWidth. Out: X advanced, A 16-bit.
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
    lda #.loword(menuTilemap)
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

; DMA uiDmaSource (bank A) -> CGDATA, uiDmaSize bytes; channel 7.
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

; Widget 2: tile block Menu_AttrBlock at the record's position word with the record's third byte
; as menuBlockAttr (cleared afterwards). Y += 3.
Menu_WidgetBlockWithAttr:
    ldx a:$0000,y
    iny
    iny
    lda a:$0000,y
    iny
    phy
    .i16
    ldy #.loword(Menu_AttrBlock)
    sta f:menuBlockAttr
    jsr Menu_DrawTileBlock
    .a8
    lda #$00
    sta f:menuBlockAttr
    ply
    rts

; Widget 3: tile block Menu_ControllerBlock, or Menu_ControllerModeBlock when the controller whose
; controllerCharMask equals menuCharacter + 1 has controllerConfig bits 0-1 set. Y += 2.
Menu_WidgetControllerBlock:
    ldx a:$0000,y
    iny
    iny
    phy
    .i16
    ldy #.loword(Menu_ControllerBlock)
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
    ldy #.loword(Menu_ControllerModeBlock)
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
    ldy #.loword(Menu_TileBlocks)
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
    ldy #.loword(Menu_MagicLevelsBlock)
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
    ldy #.loword(Menu_WeaponLevelsBlock)
    jsr Menu_DrawTileBlock
    ply
    rts

; Widget 7: the option picture of the controller screen: tile block Menu_OptionPictureBlock at the record's
; position word (Y += 2); also called by Menu_DrawOptionPictureFar.
Menu_WidgetOptionPicture:
    ldx a:$0000,y
    iny
    iny
    phy
    .i16
    ldy #.loword(Menu_OptionPictureBlock)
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
    ldy #.loword(Menu_SliderTrackBlock)
    jsr Menu_DrawTileBlock
    ply
    rts

; Widget 9: a 4x4 grid of 4x4-tile cells (tile $26) at the record's position word, attributes
; $38/$3C alternating like a checkerboard (the action grid). Y += 2; DB = $7E inside.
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
    sta a:.loword(gridRowsLeft)
@nextRow:
    phx
    lda #$04
    sta a:.loword(gridCellsLeft)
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
    dec a:.loword(gridCellsLeft)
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
    dec a:.loword(gridRowsLeft)
    bne @nextRow
    ply
    plb
    rts

; Fills a 4x4 cell at menuTilemap+X with tile $26, attribute byte A. Out: X = start + $100.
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

; Draws a tile block (width byte, height byte, tile words; DB = $C7) at menuTilemap+X with
; menuBlockAttr ORed into every attribute byte. In: Y = block. A 8-bit.
Menu_DrawTileBlock:
    lda a:$0001,y
    sta f:blockHeight
    lda a:$0000,y
    sta f:blockWidth
    lda f:blockHeight
    sta f:uiLoopCount2
@nextRow:
    phx
    lda f:blockWidth
    sta f:blockColumnsLeft
@putTile:
    lda a:$0002,y
    sta f:menuTilemap,x
    lda a:$0003,y
    ora f:menuBlockAttr
    sta f:menuTilemap+1,x
    inx
    inx
    iny
    iny
    lda f:blockColumnsLeft
    dec a
    sta f:blockColumnsLeft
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

; Clears $536 bytes of menuOam and $800 bytes of menuTilemap. Out: A 8-bit.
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

; Uploads the window preview: 4 tilemap rows of $78 bytes from menuTilemap+$182 (stride $40)
; to VRAM $58C1 (stride $20).
Menu_UploadPreviewTilemap:
    .a8
    lda #$04
    sta a:.loword(uiLoopCount)
    .i16
    ldy #$58C1
    sty a:.loword(previewVramAddr)
    ldy #.loword(menuTilemap+$182)
    sty a:.loword(uiDmaSource)
@nextRow:
    rep #$20
    .a16
    lda a:.loword(previewVramAddr)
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
    sta a:.loword(previewVramAddr)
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
; BG2 scroll 0/-1, mosaic off, CGWSEL $30, main and sub screen BG1+BG2+OBJ, OBSEL = 2. DB = 0 inside.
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

; Sets up a menu screen (In A = menu mode): sets DB = $7E (kept), NMI only, no HDMA, clears
; menuScroll, menuFlags, menuCursor, savedMagicCursor and the dialogue requests, dialogueBgMode
; = 5, sets menuModeFlags bit 4, forced blank; loads graphics, PPU, frame tiles (widened, $420
; bytes to VRAM $6000), sprite tiles and palette; saves nmiVector in menuSavedNmiVector and
; installs JML Menu_Nmi.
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

; Enters menuState: NMI only, forced blank, menuItemCount = 0, menuNextState = $FF, menuFlags =
; $80, menuLayoutPtr = Menu_LayoutRecords + 6 * menuState. Out: A 8-bit.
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
    adc #.loword(Menu_LayoutRecords)
    sta a:.loword(menuLayoutPtr)
    sep #$20
    .a8
    rts

; File-screen state: counts titleIdleFrames while no button is held (menuPreviousPads = 0;
; reset otherwise); on reaching $0708 sets menuFlags bit 0 (leave the screen) instead.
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

; menuCharacterController = the first controller (0-2) whose controllerCharMask (bits 0-6)
; equals the bit of menuCharacter (1, 2 or 4), 0 if none; clears 7E:A221. DB = $7E inside.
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
    sta a:.loword(targetCharMask)
@nextController:
    lda z:controllerCharMask,x
    and #$7F
    cmp a:.loword(targetCharMask)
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

; From Menu_RedrawLayout: on the weapon levels screen with menuCharacter 0, fills two 10-word
; strips of menuTilemap (offset $68 and $A8, rows 1-2 from column 20) with $1414.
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

; Writes the 2-byte text stream $57, menuCharacter (the character's name) to menuOam and draws
; it with MenuText_RenderFar at VRAM $6360 (X = 2, uiTemp = 1, $180 bytes, row step $C0).
; JSL, returns RTL.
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

; Out: A = how many of the event flags $90-$97 (eventFlags, DB = $7E) equal 1; Y = A. JSL,
; returns RTL.
Event_CountFlagsEqualOne:
    phx
    .i16
    ldx #$0000
    ldy #$0000
@nextFlag:
    lda a:.loword(eventFlags+$90),x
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

; Menu_StateInits entry of state 8 (magic levels): MagicLevels_Init.
Menu_InitMagicLevels:
    jsl MagicLevels_Init
    rts

; Menu_StateInits entry of state 9 (weapon levels): WeaponLevels_Init.
Menu_InitWeaponLevels:
    jsl WeaponLevels_Init
    rts

; Menu_StateInits entry of state 7 (status): Status_Init.
Menu_InitStatus:
    jsl Status_Init
    rts

; Menu_StateInits entry of state 4 (action grid): ActionGrid_Init.
Menu_InitActionGrid:
    jsl ActionGrid_Init
    rts

; Menu_StateInits entry of state 3 (naming): NameEntry_Init.
Menu_InitNaming:
    jsl NameEntry_Init
    rts

; Menu_StateInits entry of state 0 (file select): FileMenu_Init.
Menu_InitFileSelect:
    jsl FileMenu_Init
    rts

; Menu_StateInits entry of state 2 (file submenu): FileSubmenu_Init.
Menu_InitFileSubmenu:
    jsl FileSubmenu_Init
    rts

; Menu_StateInits entry of state 1 (save): SaveMenu_Init.
Menu_InitSave:
    jsl SaveMenu_Init
    rts

; Menu_StateInits entry of state 10 (save confirmation): SaveConfirm_Init.
Menu_InitSaveConfirm:
    jsl SaveConfirm_Init
    rts

; Menu_StateInits entry of state 5 (window edit): WindowEdit_Init.
Menu_InitWindowEdit:
    jsl WindowEdit_Init
    rts

; Menu_StateInits entry of state 6 (controller edit): ControllerEdit_Init.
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

; JSL form of Menu_RedrawLayout that first clears menuItemCount.
Menu_RedrawLayoutFar:
    stz a:.loword(menuItemCount)
    jsr Menu_RedrawLayout
    rtl

Ui_WaitForVblankFar:
    jsr Ui_WaitForVblank
    rtl

; JSL form of Menu_DmaVram (A = source bank).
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

; Window edit: with Left held calls WindowEdit_DecreaseComponent, with Right held
; WindowEdit_IncreaseComponent and sets menuModeFlags bit 7 (change pending); In: Y = component.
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

; Waits until the automatic joypad read is finished (HVBJOY bit 0), then reads the pads into
; joypadHeld (Joy_PollFar, called with X 8-bit). Out: A 8-bit, X/Y 16-bit.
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

; Window edit, B/Start (high pad byte changed): Menu_StoreControllerConfig, then leave
; (menuFlags bit 0).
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

; Window edit, Select (high pad byte changed): WindowEdit_RestoreSettings; if a change is pending
; (menuModeFlags bit 7, cleared) cancel sound and WindowEdit_RedrawPreview, else leave
; (menuFlags bit 0) and Menu_StoreControllerConfig.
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

; Window edit, Up without A, X or Y held: windowStyle + 1 (mod 8), WindowEdit_RedrawPreview.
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

; Window edit, Down without A, X or Y held: windowStyle - 1 (mod 8), WindowEdit_RedrawPreview.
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

; Window edit, Left without A, X or Y held: windowPatterns[windowStyle] - 1 (mod 8),
; WindowEdit_RedrawPreview.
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

; Window edit, Right without A, X or Y held: windowPatterns[windowStyle] + 1 (mod 8),
; WindowEdit_RedrawPreview.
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

; File, save and file-submenu states, Up (high pad byte changed, B/Y/Select/Start not held):
; menuCursor - 1, wrapping to menuItemCount - 1, redrawing the highlight; in the file-select
; state nothing when saveSlotStatus = $FF. Also the Select entry of state 0, which therefore
; never moves the cursor.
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

; File, save and file-submenu states, Down: as FileMenu_CursorUp with menuCursor + 1, wrapping
; to 0 at menuItemCount.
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

; File-select state, B/Start (controller 0's high pad byte changed): confirm sound,
; FileMenu_StartOrContinue.
FileMenu_Confirm:
    lda z:joypadHeld+1
    cmp a:.loword(menuPreviousPads+1)
    beq @done
    jsr Ui_PlayConfirmSound
    jsl FileMenu_StartOrContinue
@done:
    rts

; Weapon-level page, R: to the magic-level page (not for menuCharacter 0), saving the cursor in
; savedWeaponCursor and restoring savedMagicCursor; continues in Menu_SwitchPage (confirm
; sound, hides the item cursor (menuFlags bit 6), leaves (bit 0)).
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

; Magic-level page, L: to the weapon-level page, swapping the saved cursors the other way;
; falls through into Menu_SwitchPage.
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

; Level pages, B/Start (high pad byte changed): the first press sets menuModeFlags bit 3 and
; shows the item cursor (Menu_HighlightItem run with menuState = 6, confirm sound, menuFlags
; bit 6); once bit 3 is set: confirm sound, LevelsPage_ShowDetail.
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

; Level pages, Up while the item cursor is shown: menuCursor - 2; 0 wraps to menuItemCount - 1,
; 1 to menuItemCount - 2.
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

; Level pages, Down while the item cursor is shown: menuCursor + 2; 6 wraps to 1, 7 to 0.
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

; Level pages, Left while the item cursor is shown (menuFlags bit 6), high pad byte changed:
; menuCursor - 1, wrapping to menuItemCount - 1.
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

; Level pages, Right while the item cursor is shown: menuCursor + 1, wrapping to 0 at menuItemCount.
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

; Save state, B/Start (Menu_ComparePadHigh): menuNextState = save confirmation, leave (menuFlags
; bit 0), clears menuModeFlags bit 5, confirm sound.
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

; Save confirmation, B/Start, unless B was held the frame before: Save_WriteSlot, stores menuCursor
; in SRAM 30:7FFF, leaves (menuFlags bit 0, menuModeFlags bit 5 cleared), sound UI_SFX_SAVED.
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

; Save confirmation, Y/Select (Menu_ComparePadHigh): back to the save state, stores menuCursor in
; SRAM 30:7FFF, leaves, cancel sound.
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

; File submenu, B/Start (Menu_ComparePadHigh): Save_LoadSlot; then FileMenu_StartOrContinue with
; menuCursor = 0 when menuModeFlags bit 2, otherwise leaves the state; bit 2 is cleared always.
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

; Status screen, B/Start (Menu_ComparePadHigh): the next character after menuCharacter that is
; present (Menu_NextCharacterIndex, Menu_TestCharacterPresent; two tries), then redraws the status
; state with confirm sound. Y preserved.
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

; Action grid, B/Start (Menu_ComparePadHigh): when not editing (menuModeFlags bit 5) starts editing:
; confirm sound, Menu_RaiseSpritePriority, ActionGrid_DrawCaptionEdit, sets bit 5; while editing:
; ActionGrid_Apply, leave, clears bit 5.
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

; Action grid, Up (Menu_ComparePadHigh), cursor sound: actionGridCell - 4 (wrapping into the previous
; column), Menu_DrawArgumentCharacter, menuFlags bit 2; while editing instead menuCursor - 1
; (wraps), ActionGrid_PlaceLevelCursor, NameEntry_DrawCursor.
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

; Action grid, Down: as ActionGrid_Up with actionGridCell + 4 (wrapping into the next column) and
; menuCursor + 1.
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

; Action grid, Left when not editing (Menu_ComparePadHigh): actionGridCell - 1 (mod 16),
; Menu_DrawArgumentCharacter, menuFlags bit 2, cursor sound.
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

; Action grid, Right when not editing: actionGridCell + 1 (mod 16), as ActionGrid_Left.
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

; Controller edit, Select: if a change is pending (menuModeFlags bit 7, cleared): cancel sound,
; Menu_RevertControllerConfig, ControllerEdit_BuildOrder, ControllerEdit_RedrawOption,
; ControllerEdit_CopyOrder, menuFlags bit 1; otherwise branches to Menu_ExitOnPress.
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

; Controller edit, Start: Menu_StoreControllerConfig, then leave when Menu_ComparePadHigh
; (menuFlags bit 0, menuModeFlags bit 5 cleared).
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

; Action grid, Y/Select: while editing (menuModeFlags bit 5, cleared): Menu_RaiseSpritePriority,
; cancel sound, ActionGrid_DrawCaptionNormal; otherwise branches to Menu_ExitOnPress.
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

; Leaves the state when Menu_ComparePadHigh (menuFlags bit 0, menuModeFlags bit 5 cleared). Y/Select
; of the save and status states.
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

; File submenu, Y/Select: menuNextState = file select, cancel sound, leave.
Menu_ReturnToFileSelect:
    .a8
    lda #MENU_STATE_FILE_SELECT
    sta a:.loword(menuNextState)
    jsr Ui_PlayCancelSound
    lda #$01
    tsb a:.loword(menuFlags)
    rts

; Controller edit, A as the only face button held: picks button 3 (ControllerEdit_PickButton).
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

; Controller edit, B as the only face button held: picks button 2.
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

; Controller edit, X as the only face button held: picks button 1.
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

; Controller edit, Y as the only face button held: picks button 0.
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

; Records the picked button A in controllerEditPick, and in controllerEditPick+1 when that is 4
; (none yet); while the two match: the first time sets menuModeFlags bit 6, cursor sound and
; menuCursor = A; Menu_HighlightItem, ControllerEdit_HandleDpad.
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

; Controller edit, idle handler: when nothing is held and a face button was held the frame before:
; confirm sound, Menu_UnhighlightItem, ControllerEdit_FindConfig, ControllerEdit_BuildOrder,
; clears textLine, controllerEditPick+1 = 4, menuFlags bit 1, clears menuModeFlags bit 6.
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

; Controller edit, L/R (low pad byte changed): confirm sound, ControllerEdit_FlipOption, change
; pending (menuModeFlags bit 7).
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

; Controller edit, high pad byte changed with a face button held: Right ControllerEdit_RotateNext,
; Left ControllerEdit_RotatePrevious, each with cursor sound. When Left is not held X is pulled
; twice, dropping the return into ControllerEdit_PickButton (harmless: its next instruction is rts).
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

; Level pages, Y/Select: hides the item cursor (menuFlags bit 6), clears menuModeFlags bit 3, leaves.
Menu_ExitSelection:
    .a8
    lda #$40
    trb a:.loword(menuFlags)
    lda #$08
    trb a:.loword(menuModeFlags)
    lda #$01
    tsb a:.loword(menuFlags)
    rts

; Naming, B, unless B was held the frame before: with fewer than 6 characters, adds the character
; under the cursor (NameEntry_GetCharUnderCursor, carry set = none; NameEntry_PutPickedChar),
; tileColumn += 2, nameLength + 1, confirm sound.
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

; Naming, Start, unless Start was held the frame before: with a non-empty name NameEntry_StoreName
; and NameEntry_CheckDuplicate; if that leaves nameCheckResult nonzero, sound UI_SFX_NAME_DONE and
; leave (menuFlags bit 0), otherwise (or with no characters) sound UI_SFX_ERROR.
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
    lda a:.loword(nameCheckResult)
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

; Stores the naming cursor X position A in menuSpriteX, NameEntry_DrawCursor, cursor sound unless
; Up or Down is held.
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

; Out: X = 2 * menuController (pad offset); Z set when the pad's high byte equals its value at the
; previous dispatch (menuPreviousPads+1). A 8-bit, high byte cleared.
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
