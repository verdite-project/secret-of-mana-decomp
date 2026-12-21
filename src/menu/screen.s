; menu/screen.s
; C0:1D97-C0:2227
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Menu_RunScreen, Menu_RaiseSpritePriority, Menu_HideAllSprites, Menu_UploadOam
.export Menu_ClearTimers, Menu_LoadGraphics, Menu_LoadSpriteTiles, Menu_UploadWindowPreview
.export Menu_Nmi, Menu_LoadPalette, Menu_WidenTiles, Menu_CopyFrameTiles, Menu_DrawScreen
.export Menu_RedrawLayout

; Runs a full-screen menu (BG mode 5) until it is left. JSL, returns RTL; P, DB, D preserved.
; In: A = menu mode (Menu_ModeStates: 0 naming, 6 file screen, 7 save, 1-5 from the ring
; menu), X (16-bit) = argument (character to name) -> menuArgument, stored as a word (7E:A22C
; too) and stored again from Y at every state change (FileMenu_StartOrContinue leaves Y = 0
; for the naming state; any other handler leaves whatever its Y holds). Per state: fade out,
; Menu_EnterState and the state's Menu_StateInits routine, NMI on, fade in; then each frame
; the vblank uploads, idle counter and blinking, and every 4 frames (menuPollTimer) the
; buttons (Menu_DispatchButtons). Changes state when a handler sets menuFlags bit 0
; (menuNextState, $FF = leave). On leaving: close sound (not after save-confirm or naming),
; tilemap cleared, NMI vector restored, dialogueBgMode = 1, windowKind, dialogueRequests and
; dialogueFlags = 0, menuCharacter restored; with eventFlags+246 set also calls C7:D000
; (MENU_LEAVE_HOOK: a fixed address, not a label; C7:D000 holds sprite frame data in this build,
; inside SetupFrames_C7, so the call would run data; it stays at C7:D000 in shifted builds). D = 0 inside.
Menu_RunScreen:
    php
    phb
    phd
    sep #$20
    .a8
    rep #$10
    .i16
    phx
    pha
    ldy #$0000
    phy
    pld
    lda f:menuCharacter
    sta f:menuSavedCharacter
    jsr Menu_FadeOut
    jsr Menu_FindCharacterController
    jsl Dialogue_ResetState
    pla
    pha
    jsr Menu_InitScreen
    pla
    rep #$20
    .a16
    and #$00FF
    sep #$20
    .a8
    tax
    lda f:Menu_ModeStates,x
    ply
@enterState:
    sta f:menuState
    sty a:.loword(menuArgument)
    pha
    jsr Menu_FadeOut
    lda #MENU_SKIP_FADES
    trb a:.loword(menuModeFlags)
    jsr Menu_EnterState
    lda #$00
    xba
    pla
    asl a
    tax
    jsr (.loword(Menu_StateInits),x)    ; state set-up routine (C7)
    lda #NMITIMEN_JOYPAD|NMITIMEN_NMI
    sta f:NMITIMEN
    jsr Menu_FadeIn
@waitVblankEnd:
    lda f:HVBJOY
    and #HVBJOY_VBLANK
    bne @waitVblankEnd
@waitVblankStart:
    lda f:HVBJOY
    and #HVBJOY_VBLANK
    beq @waitVblankStart
    jsr Menu_UploadPending
    jsr Menu_CountIdleFrames
    jsr Menu_BlinkSprites
    lda a:.loword(menuPollTimer)
    inc a
    sta a:.loword(menuPollTimer)
    cmp #$04
    bne @checkExit
    stz a:.loword(menuPollTimer)
    jsr Menu_ReadPads
    jsr Menu_DispatchButtons
@checkExit:
    lda a:.loword(menuFlags)
    and #MENU_LEAVE_STATE
    beq @waitVblankEnd
    lda a:.loword(menuNextState)
    cmp #MENU_STATE_EXIT
    beq @leaveScreen
    sta a:.loword(menuState)
    jmp @enterState
@leaveScreen:
    jsr Menu_FadeOut
    lda a:.loword(menuState)
    cmp #MENU_STATE_SAVE_CONFIRM
    beq @restoreScreen
    cmp #MENU_STATE_NAMING
    beq @restoreScreen
    lda #UI_SFX_CLOSE
    jsr Ui_PlaySoundEffect
@restoreScreen:
    lda #MENU_SETTING_UP
    tsb a:.loword(menuFlags)
    jsr Menu_ClearBuffers
    jsr Menu_UploadTilemap
    lda #MENU_SETTING_UP
    trb a:.loword(menuFlags)
    lda #NMITIMEN_JOYPAD
    sta f:NMITIMEN
    rep #$20
    .a16
    lda a:.loword(menuSavedNmiVector+2)
    sta f:nmiVector+2
    lda a:.loword(menuSavedNmiVector)
    sta f:nmiVector
    sep #$20
    .a8
    lda #$01
    sta f:dialogueBgMode
    lda #WINDOW_KIND_DIALOGUE
    sta f:windowKind
    sta f:dialogueRequests
    sta f:dialogueFlags
    lda a:.loword(menuSavedCharacter)
    sta f:menuCharacter
    lda f:eventFlags+246
    beq @return
    jsl MENU_LEAVE_HOOK
@return:
    pld
    plb
    plp
    rtl

; Vblank uploads of the menu: tilemap (or the window preview in the window-edit state)
; when menuFlags bit 1; OAM and CGRAM colour $1E (windowPreviewColour) when bit 2. Clears
; both bits.
Menu_UploadPending:
    .a8
    lda #MENU_UPLOAD_TILEMAP
    bit a:.loword(menuFlags)
    beq @checkOam
    lda a:.loword(menuState)
    cmp #MENU_STATE_WINDOW_EDIT
    bne @uploadTilemap
    jsr Menu_UploadWindowPreview
    jsr Menu_UploadPreviewTilemap
    bra @checkOam
@uploadTilemap:
    jsr Menu_UploadTilemap
@checkOam:
    lda #MENU_UPLOAD_OAM
    bit a:.loword(menuFlags)
    beq @clearFlags
    jsr Menu_UploadOam
    lda #$1E
    sta f:CGADD
    lda a:.loword(windowPreviewColour)
    sta f:CGDATA
    lda a:.loword(windowPreviewColour+1)
    sta f:CGDATA
@clearFlags:
    lda #MENU_UPLOAD_TILEMAP|MENU_UPLOAD_OAM
    trb a:.loword(menuFlags)
    rts

; Action-grid state: every 10 frames toggles the priority bits of the cursor sprites
; (blinking) and requests the OAM upload.
Menu_BlinkSprites:
    lda a:.loword(menuState)
    .a8
    cmp #MENU_STATE_ACTION_GRID
    bne @done
    dec a:.loword(menuBlinkTimer)
    bne @done
    lda #$00
    xba
    jsr Menu_GetCursorSprites
@toggleSprite:
    lda a:.loword(menuOam+OamBuffer::entries+OamEntry::attr),x
    eor #$30
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::attr),x
    inx
    inx
    inx
    inx
    dey
    bne @toggleSprite
    lda #$0A
    sta a:.loword(menuBlinkTimer)
    lda #MENU_UPLOAD_OAM
    tsb a:.loword(menuFlags)
@done:
    rts

; Sets the priority bits of the cursor sprites (ends the blinking).
Menu_RaiseSpritePriority:
    .a8
    lda #$00
    xba
    jsr Menu_GetCursorSprites
@raiseSprite:
    lda a:.loword(menuOam+OamBuffer::entries+OamEntry::attr),x
    ora #$30
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::attr),x
    inx
    inx
    inx
    inx
    dey
    bne @raiseSprite
    lda #MENU_UPLOAD_OAM
    tsb a:.loword(menuFlags)
    rts

; Out: X = first OAM offset, Y = count of the cursor sprites of menuCharacter (entry 3
; while editing), from Menu_CursorSprites. In: B (high byte of A) = 0; both callers clear it.
Menu_GetCursorSprites:
    lda a:.loword(menuModeFlags)
    .a8
    bit #MENU_EDITING
    beq @currentCharacter
    lda #$03
    bra @lookUp
@currentCharacter:
    lda f:menuCharacter
@lookUp:
    asl a
    tax
    lda f:Menu_CursorSprites,x
    pha
    lda f:Menu_CursorSprites+1,x
    tay
    pla
    tax
    rts

; Fills menuOam with off-screen sprites ($F8,$F8) and clears its high table.
Menu_HideAllSprites:
    .i16
    ldx #$0000
    ldy #$0080
    rep #$20
    .a16
    lda #$F8F8
@hideSprite:
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
    inx
    inx
    stz a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
    inx
    inx
    dey
    bne @hideSprite
    sep #$20
    .a8
    ldy #$0020
@clearHighTable:
    stz a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
    inx
    dey
    bne @clearHighTable
    rts

; DMA menuOam ($220 bytes) to OAM.
Menu_UploadOam:
    phb
    .a8
    lda #$00
    pha
    plb
    .i16
    ldx #$0000
    stx a:OAMADDL
    lda #DMAP_1REG
    sta a:DMAP7
    lda #<OAMDATA
    sta a:BBAD7
    ldx #.loword(menuOam)
    stx a:A1TL7
    lda #$7E
    sta a:A1B7
    ldx #$0220
    stx a:DASL7
    lda #DMA_CH7
    sta a:MDMAEN
    plb
    rts

; Clears menuFlags bit 7, menuNmiCount and menuPollTimer.
Menu_ClearTimers:
    .a8
    lda #MENU_SETTING_UP
    trb a:.loword(menuFlags)
    lda #$00
    sta a:.loword(menuNmiCount)
    xba
    stz a:.loword(menuPollTimer)
    rts

; Loads the menu graphics: $400 bytes Gfx_MenuBgTiles -> VRAM $4000, $20 bytes (16
; colours) Pal_Menu -> CGRAM colour $20, and $800 bytes built in menuTilemap from 8 x 8
; copies of Menu_FileTileStrip (Menu_CopyTileStrip) -> VRAM $4800.
Menu_LoadGraphics:
    rep #$20
    .a16
    lda #$4000
    sta f:VMADDL
    lda #$0400
    sta a:.loword(uiDmaSize)
    lda #.loword(Gfx_MenuBgTiles)
    sta a:.loword(uiDmaSource)
    sep #$20
    .a8
    jsr Menu_DmaVramFromRom
    lda #$20
    sta f:CGADD
    .i16
    ldx #.loword(Pal_Menu)
    stx a:.loword(uiDmaSource)
    ldx #$0020
    stx a:.loword(uiDmaSize)
    jsr Menu_DmaCgramFromRom
    ldy #$0000
    lda #$08
    sta a:.loword(stripBandsLeft)
@nextBand:
    lda #$08
    sta a:.loword(tileStripsLeft)
@nextStrip:
    phy
    jsr Menu_CopyTileStrip
    rep #$20
    .a16
    pla
    clc
    adc #$0008
    tay
    sep #$20
    .a8
    dec a:.loword(tileStripsLeft)
    bne @nextStrip
    rep #$20
    .a16
    tya
    clc
    adc #$00C0
    tay
    sep #$20
    .a8
    dec a:.loword(stripBandsLeft)
    bne @nextBand
    rep #$20
    .a16
    lda #$4800
    sta f:VMADDL
    lda #$0800
    sta a:.loword(uiDmaSize)
    lda #.loword(menuTilemap)
    sta a:.loword(uiDmaSource)
    sep #$20
    .a8
    jsr Menu_DmaVramFromRam
    rts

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
; and its 8 colours ($10 bytes of windowEditColours) to CGRAM $18. A 8-bit, X 16-bit.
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
    ldx #.loword(windowEditColours)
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
    sta a:.loword(widenTilesLeft)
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
    dec a:.loword(widenTilesLeft)
    bne @nextTile
    rts

; Widens the byte at menuTilemap+Y: high nibble doubled into menuTilemap+1024+X, low nibble
; into menuTilemap+1040+X (the second half of menuTilemap, uploaded as uiTileStaging).
; Out: X += 1, Y += 1; A 8-bit.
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
