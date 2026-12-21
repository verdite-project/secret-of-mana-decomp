; menu/draw.s
; C0:2227-C0:28FF
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Menu_DrawLabelText, Menu_DrawHelpText, Menu_RenderTextLine, Menu_UploadTiles
.export Menu_DrawLayoutTiles, Menu_DrawLayoutWidgets, Menu_WidgetFrame, Menu_UploadTilemap
.export Menu_DmaVramFromRom, Menu_DmaVramFromRam, Menu_DmaVram, Menu_DmaCgramFromRom
.export Menu_DmaCgramFromRam, Menu_WidgetBlockWithAttr, Menu_WidgetControllerBlock
.export Menu_WidgetBlock4x4, Menu_WidgetMagicLevelsBlock, Menu_WidgetWeaponLevelsBlock
.export Menu_WidgetOptionPicture, Menu_WidgetSliderTrack, Menu_WidgetCheckerGrid, Menu_ClearBuffers
.export Menu_UploadPreviewTilemap, Menu_InitScreen, Menu_EnterState, Menu_CountIdleFrames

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
    lda #MENU_TEXT_ENDED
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
    and #MENU_TEXT_ENDED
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
    sta a:.loword(mulPartial)
    asl a
    clc
    adc a:.loword(mulPartial)
    tax
    lda f:Menu_HelpTextPointers+1,x
    sta f:textStreamPtr+1
    lda f:Menu_HelpTextPointers,x
    sta f:textStreamPtr
    sep #$20
    .a8
    stz a:.loword(textLineUnused)
    lda #MENU_TEXT_ENDED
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
    bit #MENU_TEXT_ENDED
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

; Converts 64 12-byte glyphs from menuTilemap into $800 bytes of 2bpp tiles at uiTileStaging, two
; glyphs per $40 bytes (top tiles +$00/+$10, bottom tiles +$20/+$30); only the first $400
; are uploaded by the callers.
Menu_ConvertGlyphsTo2bpp:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$20
    sta a:.loword(glyphPairsLeft)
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
    dec a:.loword(glyphPairsLeft)
    bne @nextGlyph
    rts

; Converts the 8x12 glyph at menuTilemap+Y into a tile pair at menuTilemap+1024+X (uploaded as
; uiTileStaging), both planes set: rows 0-5 into rows 2-7 of the top tile, rows 6-11 into
; rows 0-5 of the tile at +$20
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

; Zeroes 4 bytes at menuTilemap+1024+X and +1068+X (the blank rows of a glyph tile pair, in
; the area uploaded as uiTileStaging). Out: X += 4.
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
    lda #MENU_ITEM_CURSOR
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
    stx a:.loword(tilemapRowPos)
    clc
    adc a:.loword(tilemapRowPos)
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
    lda #DMAP_2REGS
    sta f:DMAP7
    lda #<VMDATAL
    sta f:BBAD7
    lda #DMA_CH7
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
    lda #DMAP_1REG
    sta f:DMAP7
    lda #<CGDATA
    sta f:BBAD7
    lda #DMA_CH7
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
; controllerCharMask equals menuCharacter + 1 (the number 1-3, not the character's bit 1/2/4)
; has controllerConfig bits 0-1 set; when none matches, the byte after controllerConfig is
; tested. Y += 2.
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
; block Menu_TileBlocks (Menu_DrawTileBlock). Used by the file, window-edit and controller screens.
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

; Widget 5: as Menu_WidgetBlock4x4 with the 4x2 tile block Menu_MagicLevelsBlock; only the magic levels screen's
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

; Widget 6: as Menu_WidgetBlock4x4 with the 4x2 tile block Menu_WeaponLevelsBlock (same tiles as Menu_MagicLevelsBlock); only the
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

; Widget 8: as Menu_WidgetBlock4x4 with the 9x1 tile block Menu_SliderTrackBlock (end, ticks, centre mark, end);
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
    sta a:.loword(cellColumnsLeft)
    lda #$26
@putTile:
    sta a:.loword(menuTilemap),x
    inx
    xba
    sta a:.loword(menuTilemap),x
    xba
    inx
    dec a:.loword(cellColumnsLeft)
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
    sta f:blockRowsLeft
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
    lda f:blockRowsLeft
    dec a
    sta f:blockRowsLeft
    bne @nextRow
    rts

; Clears $536 bytes of menuOam and $800 bytes of menuTilemap. Out: A 8-bit.
Menu_ClearBuffers:
    .i16
    ldx #$0000
    ldy #$0536
@clearOam:
    stz a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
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
    lda #CGWSEL_MATH_NEVER
    sta a:CGWSEL
    lda #LAYER_BG1|LAYER_BG2|LAYER_OBJ
    sta a:TM
    sta a:TS
    lda #$02
    sta a:OBSEL
    plb
    rts

; Sets up a menu screen (In A = menu mode): sets DB = $7E (kept), NMI off (NMITIMEN = auto-joypad only), no HDMA, clears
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
    lda #NMITIMEN_JOYPAD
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
    lda #MENU_SKIP_FADES
    tsb a:.loword(menuModeFlags)
    lda #INIDISP_FORCE_BLANK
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

; Enters menuState: NMI off (NMITIMEN = auto-joypad only), forced blank, menuItemCount = 0, menuNextState = $FF, menuFlags =
; $80, menuLayoutPtr = Menu_LayoutRecords + 6 * menuState. Out: A 8-bit.
Menu_EnterState:
    .a8
    lda #NMITIMEN_JOYPAD
    sta f:NMITIMEN
    lda #INIDISP_FORCE_BLANK
    sta f:INIDISP
    stz a:.loword(menuItemCount)
    lda #MENU_STATE_EXIT
    sta a:.loword(menuNextState)
    lda #MENU_SETTING_UP
    sta a:.loword(menuFlags)
    rep #$20
    .a16
    lda a:.loword(menuState)
    and #$00FF
    asl a
    sta a:.loword(mulPartial)
    asl a
    clc
    adc a:.loword(mulPartial)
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
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
    bra @done
@buttonHeld:
    ldy #$0000
@storeIdle:
    sty a:.loword(titleIdleFrames)
@done:
    rts
