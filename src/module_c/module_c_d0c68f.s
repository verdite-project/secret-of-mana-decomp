; module_c/module_c_d0c68f.s
; D0:C68F-D0:D66F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Pieces_Caster_b, RingMenu_GetInventoryList, RingMenu_HideSprites, Icons_UploadList
.export RingMenu_UploadIconsFar, Icons_ExpandTile, RingMenu_BuildPalettes, RingMenu_AnimatePalettes
.export RingMenu_DimScreen, RingMenu_DimPalette, RingMenu_RestorePalette, RingMenu_UploadFrameTiles
.export RingMenu_GetSelectedSpell, RingMenu_SoundCursor, RingMenu_SoundRefuse, RingMenu_SoundConfirm
.export RingMenu_SoundRotate, RingMenu_SoundSwitchRing, RingMenu_SoundSwitchRingBack
.export RingMenu_SoundPaid, RingMenu_SoundSwapStart, RingMenu_SoundSwapEnd, RingMenu_SoundAccept
.export RingMenu_LoadEntries, Magic_FindSpiritOfSlot1, Magic_FindSpiritOfSlot2
.export RingMenu_GetEntryItemId, RingMenu_SetEntryOwnerFar, RingMenu_UpdateHelpText
.export RingMenu_GetListPosition, RingMenu_OpenTextWindow, RingMenu_ShowGold
.export RingMenu_CloseTextWindow, RingMenu_PrintText, RingMenu_WaitDialogue

Pieces_Caster_b:
    .incbin "assets/anim/pieces_d0_b.bin"

; Inventory list of the current ring (ringIndex). Out: X = offset from 7E:CC00 of the list
; (RING_HEAD $24, RING_BODY and ring 7 $30, RING_ACCESSORY $3C, other rings $54 = weaponGrades),
; Y = offset from actor + $180 of the character's slot ($60-$63 = $1E0-$1E3),
; A = armour index of the ring's first piece (0, 21, 42; 0 for weapons). Far (RTL), 16-bit.
RingMenu_GetInventoryList:
    rep #$30
    .a16
    .i16
    lda a:ringIndex
    and #$00FF
    sec
    sbc #$0004
    beq @headRing
    dec a
    beq @bodyRing
    dec a
    beq @accessoryRing
    dec a
    beq @bodyRing
    ldx #$0054
    ldy #$0063
    lda #$0000
    rtl
@headRing:
    ldx #$0024
    ldy #$0060
    lda #$0000
    rtl
@bodyRing:
    ldx #$0030
    ldy #$0061
    lda #$0015
    rtl
@accessoryRing:
    ldx #$003C
    ldy #$0062
    lda #$002A
    rtl

; Hides OAM entries 11-29 (y = $E8). Far (RTL).
RingMenu_HideSprites:
    rep #$30
    .a16
    .i16
    ldx #$082D
    sep #$20
    .a8
    lda #$E8
@hideLoop:
    sta z:$00,x
    inx
    inx
    inx
    inx
    cpx #$0878
    bcc @hideLoop
    rep #$30
    .a16
    rtl

; Uploads 12 icons and their palettes for the levels page (LevelsPage_FinishSprites, through
; Icons_UploadListEntry / Icons_UploadListFar). In: X = VRAM word address; the 12 icon ids at
; ringEntrySprites, $FF = blank. Far; saves P, DB, D and sets D = DB = 0 (RingMenu_ZeroDpAndBank).
; Icons_UploadListDone is also the common exit of Icons_ExpandTile.
Icons_UploadList:
    php
    phb
    phd
    jsl RingMenu_ZeroDpAndBank
    rep #$30
    .a16
    .i16
    stx a:iconVramAddr
    jsr Icons_LoadEntryWords
    jsr Icons_UploadAll

Icons_UploadListDone:
    pld
    plb
    plp
    rtl

; Turns the 12 ids at ringEntrySprites into entry words at ringEntryWords: the word at
; RingMenu_EntryGroupOffsets + (second group offset, RingMenu_EntryGroupOffsets+2) + 2 * id;
; $FF gives $FFFF. Called with A 16-bit; leaves A 8-bit.
Icons_LoadEntryWords:
    sep #$20
    .a8
    .i16
    ldy #.loword(ringEntrySprites)
    ldx #.loword(ringEntryWords)
    lda #$0C
@nextId:
    pha
    phx
    lda a:$0000,y
    iny
    cmp #$FF
    bne @lookUpWord
    rep #$20
    .a16
    lda #$FFFF
    bra @storeWord
@lookUpWord:
    rep #$20
    and #$00FF
    asl a
    clc
    adc f:RingMenu_EntryGroupOffsets+2
    tax
    lda f:RingMenu_EntryGroupOffsets,x
@storeWord:
    plx
    sta z:$00,x
    inx
    inx
    sep #$20
    .a8
    pla
    dec a
    bne @nextId
    rts

; Uploads the 12 icons of ringEntryWords to iconVramAddr (8 on a row, then the next
; tile row), palette offsets 0, 5, 10 in turn, builds their palettes (Icons_BuildPalettes) and copies
; the 128 bytes of spritePaletteShadow+$80 to CGRAM colours 192-255 by DMA channel 5.
Icons_UploadAll:
    sep #$20
    .a8
    lda #$FB
    sta a:iconPaletteOffset
    .i16
    ldx #.loword(ringEntryWords)
    lda #$0C
@nextIcon:
    pha
    jsr RingMenu_UploadNextIcon
    sep #$20
    pla
    cmp #$05
    bne @countDown
    pha
    rep #$20
    .a16
    lda a:iconVramAddr
    clc
    adc #$0100
    sta a:iconVramAddr
    sep #$20
    .a8
    pla
@countDown:
    dec a
    bne @nextIcon
    jsl Icons_BuildPalettes
    rep #$20
    .a16
    sep #$10
    .i8
    ldx #$C0
    stx a:CGADD
    ldx #$00
    stx a:DMAP5
    ldx #$22
    stx a:BBAD5
    lda #.loword(spritePaletteShadow+$80)
    sta a:A1TL5
    ldx #$00
    stx a:A1B5
    lda #$0080
    sta a:DASL5
    ldx #$20
    stx a:MDMAEN
    rts

; JSL form of RingMenu_UploadIcons: sets iconPaletteOffset so that the first icon gets offset 0
; and X = ringEntryWords.
RingMenu_UploadIconsFar:
    rep #$10
    .i16
    sep #$20
    .a8
    lda #$FB
    sta a:iconPaletteOffset
    ldx #.loword(ringEntryWords)
    jsr RingMenu_UploadIcons
    rtl

; Uploads the icons of the ring's entries from X (= ringEntryWords): 8 at VRAM $6E00 and 3 at
; $7000 (RingMenu_UploadEntryIcons); in a spell list (ringModeFlags bit 7) three spell icons at
; $6E00 through RingMenu_UploadSpiritIcon (called twice, then falls through into it).
RingMenu_UploadIcons:
    lda a:ringModeFlags
    bpl RingMenu_UploadEntryIcons
    rep #$20
    .a16
    lda #$6E00
    sta a:iconVramAddr
    jsr RingMenu_UploadSpiritIcon
    jsr RingMenu_UploadSpiritIcon

; Uploads one spell-list icon (RingMenu_UploadNextIcon) and, when its entry word is not $FFFF and
; its ringEntryFlags high byte is non-zero, icon + 1 at iconVramAddr + $1E0 (iconVramAddr restored).
; In/Out: X = entry word pointer, += 2.
; RingMenu_UploadEntryIcons (inside): the normal ring, 8 icons at VRAM $6E00 and 3 at $7000,
; ending with a bra into RingMenu_UploadNextIcon.
RingMenu_UploadSpiritIcon:
    rep #$20
    .a16
    jsr RingMenu_UploadNextIcon
    lda a:iconVramAddr
    pha
    clc
    adc #$01E0
    sta a:iconVramAddr
    phx
    dex
    dex
    lda z:$00,x
    cmp #$FFFF
    beq @restoreAddr
    lda z:$20,x
    and #$FF00
    beq @restoreAddr
    lda z:$00,x
    inc a
    jsr Icons_Upload
@restoreAddr:
    plx
    pla
    sta a:iconVramAddr
    rts

RingMenu_UploadEntryIcons:
    rep #$20
    .a16
    lda #$6E00
    jsr RingMenu_UploadIconAt
    jsr RingMenu_UploadNextIcon
    jsr RingMenu_UploadNextIcon
    jsr RingMenu_UploadNextIcon
    jsr RingMenu_UploadNextIcon
    jsr RingMenu_UploadNextIcon
    jsr RingMenu_UploadNextIcon
    jsr RingMenu_UploadNextIcon
    lda #$7000
    jsr RingMenu_UploadIconAt
    jsr RingMenu_UploadNextIcon
    jsr RingMenu_UploadNextIcon
    bra RingMenu_UploadNextIcon

; iconVramAddr = A, then RingMenu_UploadNextIcon.
RingMenu_UploadIconAt:
    sta a:iconVramAddr

; Uploads the icon of entry word X (low byte; $FF = icon 0) with the next palette offset; falls
; through into Icons_Upload. X += 2.
RingMenu_UploadNextIcon:
    jsr Icons_NextPaletteOffset
    sep #$20
    .a8
    lda z:$00,x
    cmp #$FF
    bne Icons_Upload
    lda #$00

; Builds icon A (Icons_Build) into iconBuffer and uploads it by DMA channel 5: 64 bytes to
; iconVramAddr, 64 bytes to iconVramAddr + $100; waits for the vertical blank unless a
; full-screen menu was opened. iconVramAddr += $20, X += 2.
Icons_Upload:
    phx
    jsr Icons_Build
    sep #$20
    .a8
    lda a:menuResultKind
    cmp #MENU_RESULT_SCREEN
    beq @upload
@waitVblank:
    lda a:HVBJOY
    bpl @waitVblank
@upload:
    rep #$20
    .a16
    sep #$10
    .i8
    lda a:iconVramAddr
    sta a:VMADDL
    ldx #$01
    stx a:DMAP5
    ldx #$18
    stx a:BBAD5
    lda #$1900
    sta a:A1TL5
    ldx #$00
    stx a:A1B5
    lda #$0040
    sta a:DASL5
    ldx #$20
    stx a:MDMAEN
    lda a:iconVramAddr
    clc
    adc #$0100
    sta a:VMADDL
    ldx #$01
    stx a:DMAP5
    ldx #$18
    stx a:BBAD5
    lda #$1940
    sta a:A1TL5
    ldx #$00
    stx a:A1B5
    lda #$0040
    sta a:DASL5
    ldx #$20
    stx a:MDMAEN
    rep #$30
    .i16
    lda a:iconVramAddr
    clc
    adc #$0020
    sta a:iconVramAddr
    plx
    inx
    inx
    rts

; iconPaletteOffset = (iconPaletteOffset + 5) mod 15: 0, 5, 10 for three icons a palette row.
Icons_NextPaletteOffset:
    sep #$20
    .a8
    lda a:iconPaletteOffset
    clc
    adc #$05
    cmp #$0F
    bcc @storeOffset
    lda #$00
@storeOffset:
    sta a:iconPaletteOffset
    rep #$30
    .a16
    .i16
    rts

; Expands one 3bpp tile of Gfx_WeaponTiles (offset X) to 4bpp at 7E:0000 + Y, colour offset A.
; In: A (low byte) = colour offset, X = source offset, Y = destination. Out: X = X + 24 (next tile),
; Y = Y + 32. Far (saves P, DB, D; D = DB = 0; exits through Icons_UploadListDone). Only
; reachable from the unreferenced stub Icons_ExpandTileEntry.
Icons_ExpandTile:
    php
    phb
    phd
    jsl RingMenu_ZeroDpAndBank
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phx
    sta a:iconPaletteOffset
    sty a:ringTemp
    ldy #$18C0
    lda #$08
@copyRows:
    pha
    lda f:$D40000,x
    sta a:$0000,y
    inx
    lda f:$D40000,x
    sta a:$0001,y
    inx
    lda f:$D40000,x
    sta a:$0010,y
    inx
    iny
    iny
    pla
    dec a
    bne @copyRows
    jsr Icons_ConvertTile
    rep #$30
    .a16
    ldx a:ringTemp
    ldy #$18E0
    lda #$0010
@expandRows:
    pha
    lda a:$0000,y
    sta f:$7E0000,x
    inx
    inx
    iny
    iny
    pla
    dec a
    bne @expandRows
    txy
    pla
    clc
    adc #$0018
    tax
    jmp Icons_UploadListDone

; Builds icon A (low byte) into iconBuffer: the four 24-byte tiles at Gfx_MenuIcons + A * 96
; (three calls, then falls through into Icons_ExpandIconTile).
Icons_Build:
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    pha
    asl a
    clc
    adc $01,s
    tax
    pla
    ldy #$1900
    jsr Icons_ExpandIconTile
    jsr Icons_ExpandIconTile
    jsr Icons_ExpandIconTile

; Expands one 3bpp row-interleaved tile (X = source offset in Gfx_MenuIcons) through
; iconTileBuffer into 32 bytes of 4bpp at Y. Out: X += 24, Y += 32.
Icons_ExpandIconTile:
    rep #$30
    .a16
    .i16
    phx
    sep #$20
    .a8
    phy
    ldy #$18C0
    lda #$08
@copyRows:
    pha
    lda f:Gfx_MenuIcons,x
    sta a:$0000,y
    inx
    lda f:Gfx_MenuIcons,x
    sta a:$0001,y
    inx
    lda f:Gfx_MenuIcons,x
    sta a:$0010,y
    inx
    iny
    iny
    pla
    dec a
    bne @copyRows
    ply
    jsr Icons_ConvertTile
    rep #$30
    .a16
    ldx #$18E0
    lda #$0010
@storeRows:
    pha
    lda z:$00,x
    sta a:$0000,y
    inx
    inx
    iny
    iny
    pla
    dec a
    bne @storeRows
    pla
    clc
    adc #$0018
    tax
    rts

; Converts the 3bpp tile at iconTileBuffer (planes 0/1 interleaved at +0/+1, plane 2 at +$10)
; into a 4bpp tile at iconTileBuffer + $20: colour 7 becomes 0 (transparent), others get
; iconPaletteOffset added. The source rows are shifted out (left zero). D = 0.
Icons_ConvertTile:
    sep #$20
    .a8
    .i16
    ldx #$18C0
    lda #$08
@nextRow:
    pha
    lda #$08
@nextPixel:
    pha
    lda #$00
    clc
    rol a
    asl z:$10,x
    rol a
    asl z:$01,x
    rol a
    asl z:$00,x
    rol a
    cmp #$07
    bne @addPaletteOffset
    lda #$00
    bra @storePixel
@addPaletteOffset:
    clc
    adc a:iconPaletteOffset
@storePixel:
    lsr a
    rol z:$20,x
    lsr a
    rol z:$21,x
    lsr a
    rol z:$30,x
    lsr a
    rol z:$31,x
    pla
    dec a
    bne @nextPixel
    inx
    inx
    pla
    dec a
    bne @nextRow
    rts

; Palettes of the 12 icons of Icons_UploadList: ringEntryCount 12, flags cleared, then
; RingMenu_BuildPalettesAt with the second palette set.
Icons_BuildPalettes:
    sep #$20
    .a8
    lda #$0C
    sta a:ringEntryCount
    jsr RingMenu_ClearEntryFlags
    rep #$30
    .a16
    .i16
    bra RingMenu_BuildPalettesAt

; Builds the icon palettes of the ring: for each of ringEntryCount entries the 5 colours of its
; palette (RingMenu_IconColours + 10 * high byte of the entry word), the first 5 greys of
; RingMenu_DisabledColours when ringEntryFlags bit 14 (disabled); colour 0 of the palette row before
; entries 3, 6, 9. Written through pbWritePtr from spritePaletteShadow+2 (or +$82 with ringFlags
; bit 0; RingMenu_BuildPalettesAt always +$82), then requests the upload and saves the result
; (RingMenu_SaveIconPalettes). An empty entry ($FFFF) leaves X at its RAM address, so 5 unrelated
; words are copied for it. Far (RTL).
RingMenu_BuildPalettes:
    rep #$30
    .a16
    .i16
    ldx #$0702
    lda a:ringFlags
    and #$0001
    beq RingMenu_BuildPalettesFrom

RingMenu_BuildPalettesAt:
    .i16
    ldx #$0782

RingMenu_BuildPalettesFrom:
    txa
    sta a:pbWritePtr
    .i16
    ldy #$0000
    lda a:ringEntryCount
    .a16
    and #$00FF
@nextEntry:
    pha
    tya
    asl a
    clc
    adc #$1880
    tax
    clc
    adc #$0020
    sta a:ringTemp
    lda z:$00,x
    cmp #$FFFF
    beq @checkDisabled
    xba
    and #$00FF
    pha
    asl a
    asl a
    clc
    adc $01,s
    asl a
    tax
    pla
    rep #$20
    cpy #$0003
    beq @clearFirstColour
    cpy #$0006
    beq @clearFirstColour
    cpy #$0009
    bne @checkDisabled
@clearFirstColour:
    lda #$0000
    jsr RingMenu_StoreColour
@checkDisabled:
    phx
    ldx a:ringTemp
    lda z:$00,x
    and #$4000
    beq @copyColours
    lda #$0000
    sta $01,s
@copyColours:
    plx
    jsr RingMenu_CopyIconColour
    jsr RingMenu_CopyIconColour
    jsr RingMenu_CopyIconColour
    jsr RingMenu_CopyIconColour
    jsr RingMenu_CopyIconColour
    iny
    pla
    dec a
    bne @nextEntry
    jsr Palette_RequestUpload
    jsr RingMenu_SaveIconPalettes
    rtl

; Copies one icon colour (RingMenu_IconColours + X), or the grey at RingMenu_DisabledColours + X when
; the entry at ringTemp has ringEntryFlags bit 14; X += 2. Falls through into RingMenu_StoreColour.
RingMenu_CopyIconColour:
    lda f:RingMenu_IconColours,x
    phx
    pha
    ldx a:ringTemp
    lda z:$00,x
    .a16
    and #$4000
    beq @storeColour
    lda $03,s
    tax
    lda f:RingMenu_DisabledColours,x
    sta $01,s
@storeColour:
    pla
    plx
    inx
    inx

; Stores colour A at the address in pbWritePtr (bank 0) and advances pbWritePtr by 2. X preserved.
RingMenu_StoreColour:
    phx
    ldx a:pbWritePtr
    sta z:$00,x
    inx
    inx
    stx a:pbWritePtr
    plx
    rts

; Five greys used for the colours of a disabled entry.
RingMenu_DisabledColours:
    .word $5294, $4210, $35AD, $294A, $1084

; Copies the 128 bytes of icon palettes (RingMenu_GetPaletteShadow) to savedIconPalettes, the base
; of the colour animation; also clears ringTemp (pulse colour index) and 7E:1810.
RingMenu_SaveIconPalettes:
    rep #$20
    .a16
    stz a:spColour
    stz a:ringTemp
    jsr RingMenu_GetPaletteShadow
    tay
    .i16
    ldx #$0000
@copyLoop:
    lda a:$0000,y
    sta f:savedIconPalettes,x
    inx
    inx
    iny
    iny
    cpx #$0080
    bcc @copyLoop
    rts

; Animates the icon colours on the magic ring: spirit icons pulse (RingMenu_PulseSpiritColours),
; a spell list cycles its colours (RingMenu_CycleSpellColours). Far (RTL).
RingMenu_AnimatePalettes:
    rep #$30
    .a16
    .i16
    lda a:ringIndex
    and #$00FF
    dec a
    bne @done
    lda a:ringModeFlags
    and #$0080
    beq @pulse
    jsr RingMenu_CycleSpellColours
    rtl
@pulse:
    jsr RingMenu_PulseSpiritColours
@done:
    rtl

; Every third frame sets colour 1 of each of the three icons of the first three palette rows of
; savedIconPalettes to the next of ten colours (RingMenu_SpiritPulseColours, index in ringTemp)
; and copies all 128 bytes to the palette shadow, then requests the upload.
; RingMenu_PulseSpiritColoursDone (the rts) is also the early exit of RingMenu_CycleSpellColours.
RingMenu_PulseSpiritColours:
    sep #$20
    .a8
    lda a:paletteAnimTimer
    inc a
    cmp #$03
    bcc @storeTimer
    lda #$00
@storeTimer:
    sta a:paletteAnimTimer
    rep #$20
    .a16
    bne RingMenu_PulseSpiritColoursDone
    lda a:ringTemp
    inc a
    cmp #$000A
    bcc @storeColourIndex
    lda #$0000
@storeColourIndex:
    sta a:ringTemp
    asl a
    tax
    lda f:RingMenu_SpiritPulseColours,x
    sta a:spColour
    .i16
    ldx #$8100
    lda #$0003
@setRowColours:
    pha
    inx
    inx
    lda a:spColour
    sta f:$7E0000,x
    sta f:$7E000A,x
    sta f:$7E0014,x
    txa
    clc
    adc #$001E
    tax
    pla
    dec a
    bne @setRowColours
    jsr RingMenu_GetPaletteShadow
    tay
    ldx #$0000
@copyLoop:
    lda f:savedIconPalettes,x
    sta a:$0000,y
    inx
    inx
    iny
    iny
    cpx #$0080
    bcc @copyLoop
    jsr Palette_RequestUpload

RingMenu_PulseSpiritColoursDone:
    rts

; Every twelfth frame toggles scPhase between 0 and $20; every sixth frame rotates the five
; colours of each of the three spell icons in savedIconPalettes (not for entries with
; ringEntryFlags bit 15) and copies the first palette row (32 bytes) back; tail-jumps to
; Palette_RequestUpload.
RingMenu_CycleSpellColours:
    sep #$20
    .a8
    lda a:paletteAnimTimer2
    inc a
    cmp #$0C
    bcc @storeTimer2
    rep #$20
    .a16
    .i16
    ldx #$0000
    lda a:scPhase
    bne @storePhase
    ldx #$0020
@storePhase:
    stx a:scPhase
    sep #$20
    .a8
    lda #$00
@storeTimer2:
    sta a:paletteAnimTimer2
    lda a:paletteAnimTimer
    inc a
    cmp #$06
    bcc @storeTimer
    lda #$00
@storeTimer:
    sta a:paletteAnimTimer
    rep #$20
    .a16
    bne RingMenu_PulseSpiritColoursDone
    lda #$0000
    ldx #$8102
    jsr RingMenu_RotateIconColours
    jsr RingMenu_RotateIconColours
    jsr RingMenu_RotateIconColours
    jsr RingMenu_GetPaletteShadow
    rep #$20
    tay
    ldx #$0000
@copyLoop:
    lda f:savedIconPalettes,x
    sta a:$0000,y
    inx
    inx
    iny
    iny
    cpx #$0020
    bcc @copyLoop
    jmp Palette_RequestUpload

; Rotates the 5 colours at 7E:0000 + X one place toward the first (the first moves to the end)
; unless entry A / 2 has ringEntryFlags bit 15. In: A = 2 * entry, X = first colour.
; Out: A += 2, X += 10.
RingMenu_RotateIconColours:
    pha
    phx
    phx
    tax
    lda a:ringEntryFlags+1,x
    plx
    .a16
    and #$0080
    bne @next
    lda f:$7E0000,x
    pha
    lda f:$7E0002,x
    sta f:$7E0000,x
    lda f:$7E0004,x
    sta f:$7E0002,x
    lda f:$7E0006,x
    sta f:$7E0004,x
    lda f:$7E0008,x
    sta f:$7E0006,x
    pla
    sta f:$7E0008,x
@next:
    plx
    txa
    clc
    adc #$000A
    tax
    pla
    inc a
    inc a
    rts

; Out: A = palette shadow of the icons, $0700 or $0780 (ringFlags bit 0).
RingMenu_GetPaletteShadow:
    rep #$20
    .a16
    lda a:ringFlags
    xba
    and #$0100
    lsr a
    clc
    adc #$0700
    rts

; Loads the ring's sprite palette (RingMenu_LoadSpritePalette), then falls through into
; RingMenu_DimPalette.
RingMenu_DimScreen:
    jsr RingMenu_LoadSpritePalette

; Saves and halves the background palette (Palette_SaveAndDim: colours 1-15 kept unless
; ringModeFlags bit 0), requests the upload and waits a frame. Far (RTL).
RingMenu_DimPalette:
    jsr Palette_SaveAndDim
    jsr Palette_RequestUpload
    jsl RingMenu_WaitFrameFar
    rtl

; Saves bgPaletteShadow to savedBgPalette and halves colour 0 and colours 16-127; colours 1-15 are
; only saved. With ringModeFlags bit 0 all 128 colours are halved.
Palette_SaveAndDim:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$0001
    bit a:ringModeFlags
    bne @dimLoop
    jsr Palette_SaveAndDimColour
@saveLoop:
    lda a:bgPaletteShadow,x
    sta f:savedBgPalette,x
    inx
    inx
    cpx #$0020
    bcc @saveLoop
@dimLoop:
    jsr Palette_SaveAndDimColour
    cpx #$0100
    bcc @dimLoop
    rts

; Saves colour X and halves its three components; X += 2.
Palette_SaveAndDimColour:
    lda a:bgPaletteShadow,x
    sta f:savedBgPalette,x
    lsr a
    .a16
    and #$3DEF
    sta a:bgPaletteShadow,x
    inx
    inx
    rts

; Copies savedBgPalette back to bgPaletteShadow (colour 0, then 16-127) and requests the
; upload. Colours 1-15 are not restored (they stay halved after a ringModeFlags bit 0 dim). Far (RTL).
RingMenu_RestorePalette:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda f:savedBgPalette,x
    sta a:bgPaletteShadow,x
    ldx #$0020
@restoreLoop:
    lda f:savedBgPalette,x
    sta a:bgPaletteShadow,x
    inx
    inx
    cpx #$0100
    bcc @restoreLoop
    jsr Palette_RequestUpload
    rtl

; Ring sprite palette: in the field menu the 15 colours at Pal_Sprites+3690 into spritePaletteShadow
; colours 1-15 (row 0), then falls through into Palette_RequestUpload. In a shop (shopMode)
; RingMenu_LoadShopkeeperPalette: shopkeeperType = typeId of actor ringArgX and 16 colours from
; Pal_Sprites + typeId * 30 to spritePaletteShadow+2 + index * $200, index =
; RingMenu_GetPaletteIndex(0) (0 when ringFlags bit 0); no upload request on that path.
RingMenu_LoadSpritePalette:
    rep #$30
    .a16
    .i16
    lda a:shopMode
    and #$00FF
    bne RingMenu_LoadShopkeeperPalette
    ldx #$0000
@copyLoop:
    lda f:Pal_Sprites+3690,x
    sta a:spritePaletteShadow+2,x
    inx
    inx
    cpx #$001E
    bcc @copyLoop

; Requests the palette upload (nmiRequest bit 2). Returns A 16-bit. Contains
; RingMenu_LoadShopkeeperPalette (see RingMenu_LoadSpritePalette).
Palette_RequestUpload:
    sep #$20
    .a8
    lda #$04
    tsb z:nmiRequest
    rep #$20
    .a16
    rts

RingMenu_LoadShopkeeperPalette:
    rep #$30
    .a16
    .i16
    ldx a:ringArgX
    sep #$20
    .a8
    lda f:actors+Actor::typeId,x
    sta a:shopkeeperType
    sta a:M7A
    stz a:M7A
    lda #$1E
    sta a:M7B
    ldx a:MPYL
    sta a:M7B
    rep #$20
    .a16
    lda #$0000
    jsl RingMenu_GetPaletteIndexFar
    rep #$20
    and #$00FF
    xba
    asl a
    tay
    lda #$0010
@copyLoop:
    pha
    lda f:Pal_Sprites,x
    phx
    tyx
    sta a:spritePaletteShadow+2,x
    plx
    inx
    inx
    iny
    iny
    pla
    dec a
    bne @copyLoop
    rts

; Uploads the 10 64-byte blocks of Unused_Sprites16x16 (bank D2; cursor and marker tiles) to VRAM
; $6000 + 16 * (RingMenu_FrameTileSlots[i] + $100) by DMA channel 5. Far (RTL).
RingMenu_UploadFrameTiles:
    rep #$30
    .a16
    .i16
    lda #$00D2
    sta a:ringTemp
    lda #$0000
    tax
@nextBlock:
    pha
    phx
    clc
    adc #.loword(RingMenu_FrameTiles)
    pha
    lda f:RingMenu_FrameTileSlots,x
    and #$00FF
    clc
    adc #$0100
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    tay
    lda #$0040
    plx
    sty a:VMADDL
    stx a:A1TL5
    sta a:DASL5
    sep #$20
    .a8
    lda #$01
    sta a:DMAP5
    lda #$18
    sta a:BBAD5
    lda a:ringTemp
    sta a:A1B5
    lda #$20
    sta a:MDMAEN
    rep #$30
    .a16
    plx
    pla
    inx
    clc
    adc #$0040
    cmp #$0280
    bcc @nextBlock
    rtl

; Tile slot of each block uploaded by RingMenu_UploadFrameTiles.
RingMenu_FrameTileSlots:
    .byte $08, $18, $0A, $1A, $0C, $1C, $0E, $1E, $20, $30

; Spell under the cursor of a spell list: spell = spirit * 6 + spell index. ringCharacter odd:
; spirit from Magic_FindSpiritOfSlot1, index = spellCursors bits 4-5 + 3, and spirit 7 counts 6
; less; even: Magic_FindSpiritOfSlot2, index = bits 0-1. ringSelectedId = menuResultId = spell,
; ringSubIndex = spirit. Then falls into Spell_GetMenuInfo.
RingMenu_GetSelectedSpell:
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:ringCharacter
    and #$01
    beq @character2
    jsl Magic_FindSpiritOfSlot1
    rep #$20
    .a16
    txa
    and #$00FF
    tax
    sep #$20
    .a8
    asl a
    pha
    asl a
    clc
    adc $01,s
    cmp #$2A
    bcc @storeSpellBase
    sec
    sbc #$06
@storeSpellBase:
    sta $01,s
    lda a:spellCursors,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$03
    clc
    adc #$03
    bra @addIndex
@character2:
    jsl Magic_FindSpiritOfSlot2
    rep #$20
    .a16
    txa
    and #$00FF
    tax
    sep #$20
    .a8
    asl a
    pha
    asl a
    clc
    adc $01,s
    sta $01,s
    lda a:spellCursors,x
    and #$03
@addIndex:
    clc
    adc $01,s
    sta $01,s
    pla
    sta a:ringSelectedId
    sta a:menuResultId
    txa
    sta a:ringSubIndex
    lda a:ringSelectedId

; Spell record of A (64 bytes in Stats_Spells): menuSpellCost = byte $3F, menuTargeting =
; byte $38. In: A (low byte) = spell. Out: A = ringSelectedId (8-bit), X = spell * 64. Far (RTL).
Spell_GetMenuInfo:
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    lda f:Stats_Spells+$3F,x
    sta a:menuSpellCost
    lda f:Stats_Spells+$38,x
    sta a:menuTargeting
    lda a:ringSelectedId
    rtl

; Plays sound effect A (sound command 2, operands A, $0F, 0), then PLP / PLA / RTL: the
; tail of RingMenu_SoundCursor and its nine siblings, which push A and P first.
; M/X: the closing pla runs with the caller's widths restored by plp (runtime: every combination).
RingMenu_PlaySound:
    sep #$20
    .a8
    sta a:soundOperands
    lda #$02
    sta a:soundCommand
    lda #$0F
    sta a:soundOperands+1
    stz a:soundOperands+2
    jsl Sound_Command
    plp
    pla
    rtl

; Sound $0C (cursor). Far; preserves A and P.
RingMenu_SoundCursor:
    pha
    php
    sep #$20
    .a8
    lda #$0C
    bra RingMenu_PlaySound

; Sound $0D (refused / cancel). Far; preserves A and P.
; M/X: pha/php run with the caller's widths (runtime: 16- and 8-bit A); RingMenu_PlaySound undoes them.
RingMenu_SoundRefuse:
    pha
    php
    sep #$20
    .a8
    lda #$0D
    bra RingMenu_PlaySound

; Sound $0E (confirm). Far; preserves A and P.
; M/X: pha/php run with the caller's widths (runtime: 16- and 8-bit A); RingMenu_PlaySound undoes them.
RingMenu_SoundConfirm:
    pha
    php
    sep #$20
    .a8
    lda #$0E
    bra RingMenu_PlaySound

; Sound $29, played at the end of each rotation step. Far.
RingMenu_SoundRotate:
    pha
    php
    sep #$20
    .a8
    lda #$29
    bra RingMenu_PlaySound

; Sound $2A, ring switch. Far.
; M/X: pha/php run with the caller's widths (runtime: 16- and 8-bit A); RingMenu_PlaySound undoes them.
RingMenu_SoundSwitchRing:
    pha
    php
    sep #$20
    .a8
    lda #$2A
    bra RingMenu_PlaySound

; Sound $2B, ring switch while ringAnimState is 3 (RingMenu_PlaySwitchSound). Far; preserves A and P.
RingMenu_SoundSwitchRingBack:
    pha
    php
    sep #$20
    .a8
    lda #$2B
    bra RingMenu_PlaySound

; Sound $2C, paid in a shop. Far.
RingMenu_SoundPaid:
    pha
    php
    sep #$20
    .a8
    lda #$2C
    bra RingMenu_PlaySound

; Sound $4B, start of the equipment swap animation. Far.
RingMenu_SoundSwapStart:
    pha
    php
    sep #$20
    .a8
    lda #$4B
    bra RingMenu_PlaySound

; Sound $28, end of the equipment swap animation. Far.
RingMenu_SoundSwapEnd:
    pha
    php
    sep #$20
    .a8
    lda #$28
    bra RingMenu_PlaySound

; Sound $A3, a target given to the character's AI (settings ring entry 1). Far.
RingMenu_SoundAccept:
    pha
    php
    sep #$20
    .a8
    lda #$A3
    bra RingMenu_PlaySound

; Loads the entries of the current ring into ringEntryWords: ringFirstEntry and ringCursor = 0;
; shopMode 1 (buy) from the shop list, else per ring. Far (RTL).
RingMenu_LoadEntries:
    rep #$30
    .a16
    .i16
    stz a:ringFirstEntry
    sep #$20
    .a8
    stz a:ringCursor
    lda a:shopMode
    cmp #$01
    beq @shopEntries
    jsr RingMenu_LoadRingEntries
    rtl
@shopEntries:
    jsr RingMenu_LoadShopEntries
    rtl

; Buy shop entries: for each id of the shop list in bank D8 (at shopListPtr; at most 12, $FF
; ends) the word RingMenu_Entries[id - 1], then $FFFF; flags cleared first. Tail-jumps to
; RingMenu_RotateToCursor.
RingMenu_LoadShopEntries:
    rep #$30
    .a16
    .i16
    jsr RingMenu_ClearEntryFlags
    ldx a:shopListPtr
    ldy #$1880
@nextId:
    txa
    sec
    sbc a:shopListPtr
    cmp #$000C
    beq @endList
    lda f:$D80000,x
    inx
    and #$00FF
    cmp #$00FF
    beq @endList
    phx
    dec a
    asl a
    tax
    lda f:RingMenu_Entries,x
    sta a:$0000,y
    iny
    iny
    plx
    bra @nextId
@endList:
    lda #$FFFF
    sta a:$0000,y
    jmp RingMenu_RotateToCursor

; Ring entries: ringEntryGroup = RingMenu_EntryGroupOffsets[ringIndex], the ring's list
; (RingMenu_CollectEntries), $FFFF end, disabled entries marked, rotated to the cursor.
RingMenu_LoadRingEntries:
    sep #$30
    .a8
    .i8
    lda a:ringIndex
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda f:RingMenu_EntryGroupOffsets,x
    sta a:ringEntryGroup
    ldy #$1880
    jsr RingMenu_CollectEntries
    rep #$30
    lda #$FFFF
    sta a:$0000,y
    jsl RingMenu_DisableEntriesFar
    jmp RingMenu_RotateToCursor

; Builds the entry list of the ring at Y (ringEntryWords) through RingMenu_EntryLoaders, or the
; spell list of a spirit (ringModeFlags bit 7), after clearing the flags. The sell shop (shopMode 2)
; lists nothing on rings 1-3 (returns at once, A 8-bit). Out: Y = past the last entry word.
RingMenu_CollectEntries:
    sep #$20
    .a8
    lda a:shopMode
    cmp #$02
    bne @collect
    lda a:ringIndex
    beq @collect
    cmp #$04
    bcs @collect
    rts
@collect:
    jsr RingMenu_ClearEntryFlags
    rep #$30
    .a16
    .i16
    lda a:ringModeFlags
    bit #$0080
    bne RingMenu_LoadSpellEntries
    lda a:ringIndex
    and #$00FF
    asl a
    tax
    jmp (.loword(RingMenu_EntryLoaders),x)

; Entry loaders per ring: items, spirits, settings, weapons, armour x3.
RingMenu_EntryLoaders:
    .addr .loword(RingMenu_LoadItemEntries)
    .addr .loword(RingMenu_LoadSpiritEntries)
    .addr .loword(RingMenu_LoadSettingEntries)
    .addr .loword(RingMenu_LoadWeaponEntries)
    .addr .loword(RingMenu_LoadArmorEntries)
    .addr .loword(RingMenu_LoadArmorEntries)
    .addr .loword(RingMenu_LoadArmorEntries)

; Spell list of the spirit under the cursor (inside RingMenu_CollectEntries): known-spell bits
; from Magic_FindSpiritOfSlot1 (ringCharacter 1) or Magic_FindSpiritOfSlot2, ringFirstEntry from
; spellCursors (bits 4-7 / 0-3), slSpellId = spirit * 6 (+3 for odd ringCharacter; spirit 7 as 6),
; ringEntryGroup = RingMenu_SpiritSpellGroups[spirit], then three RingMenu_AddSpellEntry.
RingMenu_LoadSpellEntries:
    lda a:ringCharacter
    .a16
    and #$00FF
    dec a
    bne @character2
    jsl Magic_FindSpiritOfSlot1
    pha
    lda a:spellCursors,x
    and #$00F0
    lsr a
    lsr a
    lsr a
    lsr a
    bra @storeFirst
@character2:
    jsl Magic_FindSpiritOfSlot2
    pha
    lda a:spellCursors,x
    and #$000F
@storeFirst:
    sta a:ringFirstEntry
    .i16
    cpx #$0007
    bne @spellBase
    dex
@spellBase:
    txa
    asl a
    pha
    asl a
    clc
    adc $01,s
    sta $01,s
    lda a:ringCharacter
    bit #$0001
    beq @storeSpellId
    lda $01,s
    inc a
    inc a
    inc a
    sta $01,s
@storeSpellId:
    pla
    sta a:slSpellId
    txa
    asl a
    tax
    lda f:RingMenu_SpiritSpellGroups,x
    sta a:ringEntryGroup
    pla
    ldx #$0000
    jsr RingMenu_AddSpellEntry
    jsr RingMenu_AddSpellEntry

; Adds spell entry X / 2 of the group (X / 2 + 3 when ringCharacter is 1) when bit 0 of A is set:
; entry word from bank D8 at ringEntryGroup + X with bit 7 cleared, that bit moved to
; ringEntryFlags bit 15 (no colour cycling); bit 14 (disabled) when RingMenu_CheckSpellCost
; returns carry clear for spell slSpellId. Out: A >> 1 (next bit), X += 2, slSpellId + 1,
; Y += 2 when an entry was added.
RingMenu_AddSpellEntry:
    pha
    phx
    .a16
    and #$0001
    beq @nextBit
    lda a:ringCharacter
    and #$00FF
    dec a
    bne @addEntry
    txa
    clc
    adc #$0006
    tax
@addEntry:
    txa
    clc
    adc a:ringEntryGroup
    tax
    lda f:$D80000,x
    and #$FF7F
    sta a:$0000,y
    sep #$20
    .a8
    lda f:$D80000,x
    and #$80
    sta a:.loword(ringEntryFlags-ringEntryWords+1),y
    lda a:slSpellId
    jsl Spell_GetMenuInfo
    rep #$30
    .a16
    .i16
    jsl RingMenu_CheckSpellCost
    bcs @nextEntry
    rep #$30
    lda a:.loword(ringEntryFlags-ringEntryWords),y
    ora #$4000
    sta a:.loword(ringEntryFlags-ringEntryWords),y
@nextEntry:
    rep #$30
    iny
    iny
@nextBit:
    inc a:slSpellId
    plx
    inx
    inx
    pla
    lsr a
    rts

; Spirit at the magic cursor of character 1: the n-th spirit, n = min(ringCursors+1 + 1, 7), whose
; byte at actor 1 + $1C8 + spirit has bits 3-5 set (does not end if fewer). Out: X = spirit,
; A = that byte >> 3 (16-bit). Far (RTL).
Magic_FindSpiritOfSlot1:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$0000
    lda a:ringCursors+1
    inc a
    cmp #$07
    bcc @nextSpirit
    lda #$07
@nextSpirit:
    pha
@skipUnknown:
    lda f:actors+.sizeof(Actor)+$1C8,x
    inx
    and #$38
    beq @skipUnknown
    pla
    dec a
    bne @nextSpirit
    dex
    lda f:actors+.sizeof(Actor)+$1C8,x
    lsr a
    lsr a
    lsr a
    rep #$20
    .a16
    rtl

; As Magic_FindSpiritOfSlot1 for character 2: n = ringCursors+2 + 1 (not capped), bits 0-2 of the
; byte at actor 2 + $1C8 + spirit. Out: X = spirit, A = the whole byte (16-bit). Far (RTL).
Magic_FindSpiritOfSlot2:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$0000
    lda a:ringCursors+2
    inc a
@nextSpirit:
    pha
@skipUnknown:
    lda f:actors+2*.sizeof(Actor)+$1C8,x
    inx
    and #$07
    beq @skipUnknown
    pla
    dec a
    bne @nextSpirit
    dex
    lda f:actors+2*.sizeof(Actor)+$1C8,x
    rep #$20
    .a16
    rtl

; Item ring: one entry (RingMenu_AddEntry, A = id) per inventoryItems slot (12) whose id (low 5
; bits, $FF = empty) is below $0D; ringFirstEntry = ringCursors. RingMenu_LoadItemEntriesDone (the
; rts) is also the empty exit of RingMenu_LoadSpiritEntries.
RingMenu_LoadItemEntries:
    .i16
    ldx #$0000
    .a16
    lda #$000C
@nextSlot:
    pha
    lda f:inventoryItems,x
    and #$00FF
    cmp #$00FF
    beq @skipSlot
    and #$001F
    cmp #$000D
    bcs @skipSlot
    jsr RingMenu_AddEntry
@skipSlot:
    inx
    pla
    dec a
    bne @nextSlot
    lda a:ringCursors
    and #$00FF
    sta a:ringFirstEntry

RingMenu_LoadItemEntriesDone:
    rts

; Magic ring of character 1 or 2 (nothing for character 0): one entry per spirit (7) whose
; byte at actor + $1C8 is non-zero (character 1's seventh reads the eighth byte); the entry word
; is group entry = spirit, except that character 1's seventh takes group entry 7.
; ringFirstEntry = ringCursors+1 (character 1) or ringCursors+2.
RingMenu_LoadSpiritEntries:
    lda a:ringCharacter
    .a16
    and #$00FF
    ora #$0000
    beq RingMenu_LoadItemEntriesDone
    .i16
    ldx #$0000
    lda #$0007
@nextSpirit:
    pha
    sep #$20
    .a8
    lda a:ringCharacter
    dec a
    bne @character2
    lda f:actors+.sizeof(Actor)+$1C8,x
    cpx #$0006
    bne @checkKnown
    lda f:actors+.sizeof(Actor)+$1C9,x
    bra @checkKnown
@character2:
    lda f:actors+2*.sizeof(Actor)+$1C8,x
@checkKnown:
    inx
    rep #$20
    .a16
    and #$00FF
    beq @next
    phx
    txa
    dec a
    pha
    asl a
    clc
    adc a:ringEntryGroup
    tax
    lda $01,s
    cmp #$0006
    bcc @storeEntry
    inx
    inx
    lda a:ringCharacter
    and #$00FF
    cmp #$0002
    bne @storeEntry
    lda $01,s
    cmp #$0006
    bne @storeEntry
    dex
    dex
@storeEntry:
    lda f:RingMenu_EntryGroupOffsets,x
    sta a:$0000,y
    iny
    iny
    plx
    plx
@next:
    pla
    dec a
    bne @nextSpirit
    lda a:ringCursors+1
    tax
    lda a:ringCharacter
    and #$00FF
    cmp #$0001
    beq @storeCursor
    lda a:ringCursors+2
    tax
@storeCursor:
    txa
    and #$00FF
    sta a:ringFirstEntry
    rts

; Settings ring: the 7 fixed entries of the group; cursor from ringCursors.
RingMenu_LoadSettingEntries:
    lda a:ringEntryGroup
    tax
    .a16
    lda #$0007
@copyLoop:
    pha
    lda f:RingMenu_EntryGroupOffsets,x
    sta a:$0000,y
    iny
    iny
    inx
    inx
    pla
    dec a
    bne @copyLoop
    lda a:ringCursors+3
    and #$00FF
    sta a:ringFirstEntry
    rts

; Weapon ring: one entry per owned weapon type (weaponGrades), with its owner.
RingMenu_LoadWeaponEntries:
    .a16
    lda #$0063
    sta a:equipSlotPtr
    .i16
    ldx #$0054
    stx a:inventoryEntry
    lda #$0008
@nextType:
    pha
    lda f:inventoryHead-$24,x
    and #$00FF
    cmp #$00FF
    beq @skipType
    jsl RingMenu_GetEntryItemId
    jsr RingMenu_SetEntryOwner
    jsr RingMenu_AddEntry
@skipType:
    inx
    pla
    dec a
    bne @nextType
    rts

; Item id of an inventory byte A & $3F; on the weapon ring the weapon record
; (X - $54) * 9 + grade. Far (RTL); preserves X.
RingMenu_GetEntryItemId:
    php
    rep #$30
    .a16
    .i16
    and #$003F
    phx
    pha
    lda a:ringIndex
    and #$00FF
    cmp #$0003
    bne @done
    pla
    pha
    txa
    sec
    sbc #$0054
    sep #$20
    .a8
    pha
    asl a
    asl a
    asl a
    clc
    adc $01,s
    sta $01,s
    pla
    rep #$20
    .a16
    and #$00FF
    clc
    adc $01,s
    sta $01,s
@done:
    pla
    plx
    plp
    rtl

; Armour rings: for each of the 11 bytes of the ring's inventory list (RingMenu_GetInventoryList;
; $FF = empty) an entry = armour index - first index of the ring, with its owner
; (RingMenu_SetEntryOwner). Keeps the list offset in inventoryEntry, the slot in equipSlotPtr and
; the first index in shopListPtr (reused as scratch).
RingMenu_LoadArmorEntries:
    rep #$30
    .a16
    .i16
    phy
    jsl RingMenu_GetInventoryList
    stx a:inventoryEntry
    sty a:equipSlotPtr
    sta a:shopListPtr
    ply
    lda #$000B
@nextPiece:
    pha
    lda f:inventoryHead-$24,x
    and #$00FF
    cmp #$00FF
    beq @skipPiece
    and #$003F
    jsr RingMenu_SetEntryOwner
    sec
    sbc a:shopListPtr
    jsr RingMenu_AddEntry
@skipPiece:
    inx
    pla
    dec a
    bne @nextPiece
    rts

; Appends entry A (16-bit) of ringEntryGroup to the list at Y (Y += 2). X preserved.
RingMenu_AddEntry:
    phx
    asl a
    clc
    adc a:ringEntryGroup
    tax
    lda f:RingMenu_EntryGroupOffsets,x
    sta a:$0000,y
    iny
    iny
    plx
    rts

; JSL form of RingMenu_SetEntryOwner.
RingMenu_SetEntryOwnerFar:
    jsr RingMenu_SetEntryOwner
    rtl

; ringEntryFlags of the entry of inventory byte X (on the weapon ring: the count of owned types
; before X): owner = byte bits 6-7 >> 6 (character + 1, 0 = none). The entry worn by ringCharacter
; becomes ringFirstEntry unless ringModeFlags bit 1; with bit 1 the index is taken relative to
; ringFirstEntry (negative wraps by ringEntryCount - 1). Preserves A, X, Y, P.
RingMenu_SetEntryOwner:
    php
    rep #$30
    .a16
    .i16
    phy
    pha
    phx
    txa
    sec
    sbc a:inventoryEntry
    asl a
    tay
    sep #$20
    .a8
    lda f:inventoryHead-$24,x
    pha
    tyx
    lda a:ringIndex
    cmp #$03
    bne @readOwner
    ldx a:inventoryEntry
    ldy #$0000
@countOwned:
    rep #$20
    .a16
    txa
    cmp $02,s
    beq @haveIndex
    sep #$20
    .a8
    lda f:inventoryHead-$24,x
    inx
    cmp #$FF
    beq @countOwned
    iny
    bra @countOwned
@haveIndex:
    rep #$30
    .a16
    tya
    asl a
    tax
@readOwner:
    sep #$20
    .a8
    pla
    ldy #$0000
    and #$C0
    beq @checkRelative
    rep #$20
    .a16
    and #$00C0
    asl a
    asl a
    xba
    tay
    sep #$20
    .a8
    dec a
    cmp a:ringCharacter
    bne @checkRelative
    lda #$02
    bit a:ringModeFlags
    bne @checkRelative
    rep #$30
    .a16
    txa
    lsr a
    sta a:ringFirstEntry
    bra @storeFlags
@checkRelative:
    sep #$20
    .a8
    lda #$02
    bit a:ringModeFlags
    beq @storeFlags
    txa
    lsr a
    sec
    sbc a:ringFirstEntry
    bpl @storeIndex
    clc
    adc a:ringEntryCount
    dec a
@storeIndex:
    rep #$30
    .a16
    and #$00FF
    asl a
    tax
@storeFlags:
    rep #$30
    tya
    sta a:ringEntryFlags,x
    plx
    pla
    ply
    plp
    rts

; Clears the 16 ringEntryFlags. Returns A/X 16-bit, X = $20.
RingMenu_ClearEntryFlags:
    rep #$30
    .a16
    .i16
    lda #$0000
    tax
@clearLoop:
    sta a:ringEntryFlags,x
    inx
    inx
    cpx #$0020
    bcc @clearLoop
    rts

; Rotates the entry list (words and flags) so that ringFirstEntry comes first (forge, shopMode 3:
; ringSubIndex); field armour rings (ringIndex 4-6, shopMode 0) get RingMenu_DiscardEntryWord
; appended before the $FFFF end.
RingMenu_RotateToCursor:
    sep #$20
    .a8
    lda a:shopMode
    cmp #$03
    bne @checkFirst
    lda a:ringSubIndex
    rep #$30
    .a16
    .i16
    and #$00FF
    sta a:ringFirstEntry
@checkFirst:
    rep #$30
    lda a:ringFirstEntry
    beq @checkDiscard
    lda a:ringFirstEntry
@rotateLoop:
    pha
    ldx #$0000
    lda a:ringEntryWords,x
    pha
    lda a:ringEntryFlags,x
    pha
@shiftLoop:
    lda a:ringEntryWords+2,x
    cmp #$FFFF
    beq @moveFirstToEnd
    sta a:ringEntryWords,x
    lda a:ringEntryFlags+2,x
    sta a:ringEntryFlags,x
    inx
    inx
    bra @shiftLoop
@moveFirstToEnd:
    pla
    sta a:ringEntryFlags,x
    pla
    sta a:ringEntryWords,x
    pla
    dec a
    bne @rotateLoop
@checkDiscard:
    lda a:ringIndex
    and #$00FF
    cmp #$0004
    bcc @done
    lda a:shopMode
    and #$00FF
    bne @done
    ldx #$0000
@findEnd:
    lda a:ringEntryWords,x
    cmp #$FFFF
    beq @addDiscard
    inx
    inx
    bra @findEnd
@addDiscard:
    sta a:ringEntryWords+2,x
    lda f:RingMenu_DiscardEntryWord
    sta a:ringEntryWords,x
    lda #$FFFF
    sta a:ringEntryWords+2,x
@done:
    rts

; Per frame: when ringFlags bit 2 asks for it (cleared here; skipped with ringModeFlags bit 4),
; builds the help line ringHelpText (line break, clear, name code of the selected entry, details)
; and starts printing it in the one-line window; while dialogueRequests bit 0 is set it keeps
; the line updating. Far (RTL); preserves X, Y, P.
RingMenu_UpdateHelpText:
    phx
    phy
    php
    sep #$20
    .a8
    lda #$04
    bit a:ringFlags
    beq @checkDialogue
    trb a:ringFlags
    lda a:ringModeFlags
    bit #$10
    bne @checkDialogue
    rep #$30
    .a16
    .i16
    lda #$527F
    sta a:ringHelpText
    lda #$0055
    sta a:ringHelpText+2
    stz a:ringHelpText+4
    jsl RingMenu_GetSelectedIndex
    sep #$20
    .a8
    sta a:ringHelpText+3
    jsr RingMenu_SetNameCode
    jsr RingMenu_AppendDetails
    rep #$30
    .a16
    ldx #.loword(ringHelpText)
    lda #$0000
    jsr RingMenu_SetTextStream
    bra @printLine
@checkDialogue:
    sep #$20
    .a8
    lda #$01
    bit a:dialogueRequests
    beq @done
@printLine:
    sep #$20
    stz a:dialogueUpdating
    jsl Jump_Dialogue_UpdateSingleLine
@done:
    plp
    ply
    plx
    rtl

; Name code of the help line (ringHelpText+2 code, +3 index): while choosing a target
; (ringModeFlags bit 5) $57 + character for a party member, $54 + typeId for a monster (code
; $54 $56 for typeId $EA), $55 $9C for "all"; in the buy shop the shop item; otherwise per ring
; the string of the item / spirit or spell / setting / weapon / armour (RingMenu_NameSources);
; an empty slot gives $9B, or no name (code 0) in a shop.
RingMenu_SetNameCode:
    sep #$20
    .a8
    lda a:ringModeFlags
    bit #$20
    beq @checkShop
    rep #$30
    .a16
    .i16
    ldx a:targetCursor
    lda z:$00,x
    cmp #$FFFF
    bne @checkCharacter
    lda #$9C55
    sta a:ringHelpText+2
    rts
@checkCharacter:
    cmp #$E600
    bcs @monster
    ldx #$0057
    stx a:ringHelpText+2
    xba
    lsr a
    and #$0003
    bra @toStore
@monster:
    ldx #$0054
    stx a:ringHelpText+2
    tax
    lda f:$7E0000+Actor::typeId,x
    and #$00FF
    cmp #$00EA
    bne @monsterName
    lda #$5654
    sta a:ringHelpText+2
    stz a:ringHelpText+4
    rts
@monsterName:
    lda f:$7E0000+Actor::typeId,x
@toStore:
    jmp @storeIndex
@checkShop:
    sep #$20
    .a8
    lda a:shopMode
    dec a
    bne @perRing
    rep #$30
    .a16
    lda a:ringHelpText+3
    and #$00FF
    clc
    adc a:shopListPtr
    tax
    lda f:$D80000,x
    sep #$20
    .a8
    cmp #$BA
    bcs @itemCode
    clc
    adc #$CD
    bra @toStoreShop
@itemCode:
    sec
    sbc #$32
@toStoreShop:
    jmp @storeIndex
@perRing:
    rep #$30
    .a16
    lda a:ringIndex
    and #$00FF
    asl a
    clc
    adc #.loword(RingMenu_NameSources)
    tax
    sep #$20
    .a8
    stx a:ncSourcePtr
    lda a:ringIndex
    dec a
    beq @magicRing
    dec a
    beq @addSourceBase
    dec a
    bne @inventoryRing
    jmp @weaponRing
@inventoryRing:
    lda f:RingMenu_NameSources & $FF0000,x
    sep #$30
    .i8
    clc
    adc a:ringHelpText+3
    ldx a:ringIndex
    beq @readEntry
    sec
    sbc a:ringHelpText+3
    jsr RingMenu_GetListPosition
@readEntry:
    tax
    lda f:inventoryHead-$24,x
    cmp #$FE
    bcc @itemIndex
    cmp #$FF
    bne @noneName
    lda a:shopMode
    beq @noneName
    stz a:ringHelpText+2
    rts
@noneName:
    lda #$9B
    bra @storeIndex
@itemIndex:
    and #$3F
    ldy a:ringIndex
    bne @storeIndexByte
    and #$1F
@storeIndexByte:
    sep #$20
    sta a:ringHelpText+3
@addSourceBase:
    rep #$10
    .i16
    ldx a:ncSourcePtr
    lda f:1+(RingMenu_NameSources & $FF0000),x
    clc
    adc a:ringHelpText+3
@storeIndex:
    sta a:ringHelpText+3
    rep #$30
    .a16
    rts
@magicRing:
    rep #$20
    lda #$0056
    sta a:ringHelpText+2
    lda a:ringModeFlags
    and #$0080
    bne @spellName
    lda a:ringCharacter
    and #$0001
    beq @character2Spirit
    jsl Magic_FindSpiritOfSlot1
    bra @spiritName
@character2Spirit:
    jsl Magic_FindSpiritOfSlot2
@spiritName:
    txa
    sep #$20
    .a8
    clc
    adc #$2A
    bra @storeIndex
@spellName:
    rep #$20
    .a16
    jsl RingMenu_GetSelectedSpell
    bra @storeIndex
@weaponRing:
    lda f:RingMenu_NameSources & $FF0000,x
    sep #$30
    .a8
    .i8
    tax
    ldy a:ringHelpText+3
@findWeapon:
    lda f:inventoryHead-$24,x
    inx
    cmp #$FF
    beq @findWeapon
    dey
    bpl @findWeapon
    and #$3F
    dex
    jsl RingMenu_GetEntryItemId
    bra @storeIndexByte

; Adds the list position of the entry at the cursor to A: RingMenu_GetSelectedIndex in the sell
; shop, else ringCursor + ringFirstEntry with wrap (past the end: + 1 - ringEntryCount, and
; ringEntryCount - 1 when that lands on ringFirstEntry). Leaves A/X/Y 8-bit.
; Followed by the RingMenu_NameSources table and RingMenu_WaitDialogueThenOpen (waits a frame and
; falls into RingMenu_OpenTextWindow).
RingMenu_GetListPosition:
    sep #$30
    .a8
    .i8
    pha
    lda a:shopMode
    cmp #$02
    bne @cursorPosition
    jsl RingMenu_GetSelectedIndex
    bra @addToA
@cursorPosition:
    lda a:ringCursor
    clc
    adc a:ringFirstEntry
    tax
    inc a
    cmp a:ringEntryCount
    bcc @addPosition
    sec
    sbc a:ringEntryCount
    tax
    cmp a:ringFirstEntry
    bne @addPosition
    ldx a:ringEntryCount
    dex
@addPosition:
    txa
@addToA:
    clc
    adc $01,s
    sta $01,s
    pla
    rts

; Per ring: offset of its inventory list in 7E:CC00 and the string base of its names.
RingMenu_NameSources:
    .byte $48, $88
    .byte $00, $00
    .byte $00, $94
    .byte $54, $00
    .byte $24, $48
    .byte $30, $48
    .byte $3C, $48

RingMenu_WaitDialogueThenOpen:
    jsl RingMenu_WaitFrameFar

; Opens the one-line text window (RingMenu_WindowCodes [open]): in a shop at once; in the field
; menu after the dialogue engine is idle (loops through RingMenu_WaitDialogueThenOpen), or not
; at all when dialogueRequestLog bit 5 (then sets ringModeFlags bit 0). Far (RTL).
RingMenu_OpenTextWindow:
    sep #$20
    .a8
    lda a:shopMode
    bne @openWindow
    lda a:dialogueRequests
    bit #$01
    bne RingMenu_WaitDialogueThenOpen
    lda a:dialogueRequestLog
    bit #$20
    beq @openWindow
    lda #$01
    tsb a:ringModeFlags
    bra RingMenu_TextReturn
@openWindow:
    rep #$30
    .a16
    .i16
    ldx #.loword(RingMenu_WindowCodes)
    bra RingMenu_PrintBankD0

; Shows the gold window ([gold]). Far.
RingMenu_ShowGold:
    rep #$30
    .a16
    .i16
    ldx #.loword(RingMenu_WindowCodes+4)
    bra RingMenu_PrintBankD0

; Closes the text window ([close]) unless it was never opened (ringModeFlags bit 0). Far.
; RingMenu_PrintBankD0 (at the end): A = $D0, falls into RingMenu_PrintText.
RingMenu_CloseTextWindow:
    sep #$20
    .a8
    lda #$01
    bit a:ringModeFlags
    bne RingMenu_TextReturn
    rep #$30
    .a16
    .i16
    jsl RingMenu_WaitFrameFar
    ldx #.loword(RingMenu_WindowCodes+2)

RingMenu_PrintBankD0:
    .a16
    lda #$00D0

; Prints text at A:X through the dialogue engine (one line), then falls into RingMenu_WaitDialogue
; to wait until it is done. Far (RTL).
RingMenu_PrintText:
    jsr RingMenu_SetTextStream
    sep #$20
    .a8
    stz a:dialogueUpdating
    jsl Jump_Dialogue_UpdateSingleLine

; Waits frames until the dialogue engine releases the stream (dialogueRequests bit 0). Far.
RingMenu_WaitDialogue:
    jsl RingMenu_WaitFrameFar
    sep #$20
    .a8
    lda #$01
    bit a:dialogueRequests
    bne RingMenu_WaitDialogue

RingMenu_TextReturn:
    rep #$20
    .a16
    rtl

; Three tiny texts: [open], [close], [gold], each followed by 0.
RingMenu_WindowCodes:
    .byte $50, $00
    .byte $51, $00
    .byte $5F, $00

; Points textStreamPtr at A:X (resetting the dialogue engine first when it is busy).
RingMenu_SetTextStream:
    rep #$10
    .i16
    sep #$20
    .a8
    pha
    phx
    lda #$01
    bit a:dialogueRequests
    beq @setStream
    jsl Jump_Dialogue_ResetState
@setStream:
    plx
    pla
    sta a:textStreamPtr+2
    stx a:textStreamPtr
    rep #$20
    .a16
    rts

; Details after the name: shops -> Shop_AppendPrice (tail jump); in the field per ring
; (RingMenu_DetailHandlers) unless a target is being chosen (ringModeFlags bit 5) or the name is
; the empty one ($9B).
RingMenu_AppendDetails:
    sep #$30
    .a8
    .i8
    lda a:shopMode
    beq @fieldDetails
    jmp Shop_AppendPrice
@fieldDetails:
    lda #$20
    bit a:ringModeFlags
    bne @done
    lda a:ringHelpText+3
    cmp #$9B
    bne @callHandler
@done:
    rts
@callHandler:
    lda a:ringIndex
    asl a
    tax
    rep #$30
    .a16
    .i16
    jmp (.loword(RingMenu_DetailHandlers),x)

RingMenu_DetailHandlers:
    .addr .loword(RingMenu_AppendItemCount)
    .addr .loword(RingMenu_AppendSpellCost)
    .addr .loword(RingMenu_AppendNothing)
    .addr .loword(RingMenu_AppendWeaponAttack)
    .addr .loword(RingMenu_AppendArmorDefense)
    .addr .loword(RingMenu_AppendArmorDefense)
    .addr .loword(RingMenu_AppendArmorDefense)

; Item count after the name: code $59 $1A, the 'x' character and one digit (Inventory_GetItemCount),
; then the end; not for items 6-9 (id low 5 bits).
RingMenu_AppendItemCount:
    jsl RingMenu_GetSelectedIndex
    rep #$30
    .a16
    .i16
    and #$00FF
    jsr Inventory_GetItemSlot
    and #$001F
    cmp #$0006
    bcc @appendCount
    cmp #$000A
    bcc @done
@appendCount:
    lda #$1A59
    sta a:ringHelpText+4
    ldx #$19D6
    lda #$00CD
    sta z:$00,x
    jsl RingMenu_GetSelectedIndex
    rep #$20
    and #$00FF
    jsr Inventory_GetItemCount
    pha
    lda #$0010
    tsb a:ringFlags
    pla
    and #$000F
    sep #$20
    .a8
    ldx #$19D7
    jsr Text_AppendDigit
    lda #$00
    sta z:$01,x
@done:
    rts
