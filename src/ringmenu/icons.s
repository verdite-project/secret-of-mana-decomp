; ringmenu/icons.s
; D0:C800-D0:CEDF
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export RingMenu_GetInventoryList, RingMenu_HideSprites, Icons_UploadList, RingMenu_UploadIconsFar
.export Icons_ExpandTile, RingMenu_BuildPalettes, RingMenu_AnimatePalettes, RingMenu_DimScreen
.export RingMenu_DimPalette, RingMenu_RestorePalette, RingMenu_UploadFrameTiles
.export RingMenu_GetSelectedSpell, RingMenu_GetSpellMenuInfo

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
    sbc #RING_HEAD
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
    ldx #.loword(oamBuffer+11*4+1)
    sep #$20
    .a8
    lda #$E8
@hideLoop:
    sta z:$00,x
    inx
    inx
    inx
    inx
    cpx #.loword(oamBuffer+30*4)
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
    ldx #DMAP_1REG
    stx a:DMAP5
    ldx #<CGDATA
    stx a:BBAD5
    lda #.loword(spritePaletteShadow+$80)
    sta a:A1TL5
    ldx #$00
    stx a:A1B5
    lda #$0080
    sta a:DASL5
    ldx #DMA_CH5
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

; Uploads the icons of the ring's entries from X (= ringEntryWords): 8 at VRAM $6E00 and 4 at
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
; RingMenu_UploadEntryIcons (inside): the normal ring, 8 icons at VRAM $6E00 and 4 at $7000,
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
    ldx #DMAP_2REGS
    stx a:DMAP5
    ldx #<VMDATAL
    stx a:BBAD5
    lda #.loword(iconBuffer)
    sta a:A1TL5
    ldx #$00
    stx a:A1B5
    lda #$0040
    sta a:DASL5
    ldx #DMA_CH5
    stx a:MDMAEN
    lda a:iconVramAddr
    clc
    adc #$0100
    sta a:VMADDL
    ldx #DMAP_2REGS
    stx a:DMAP5
    ldx #<VMDATAL
    stx a:BBAD5
    lda #.loword(iconBuffer+$40)
    sta a:A1TL5
    ldx #$00
    stx a:A1B5
    lda #$0040
    sta a:DASL5
    ldx #DMA_CH5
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
    sty a:iconExpandDest
    ldy #$18C0
    lda #$08
@copyRows:
    pha
    lda f:Gfx_WeaponTiles,x
    sta a:$0000,y
    inx
    lda f:Gfx_WeaponTiles,x
    sta a:$0001,y
    inx
    lda f:Gfx_WeaponTiles,x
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
    ldx a:iconExpandDest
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
@iconTimes32 = $01                      ; stack: icon * 32: + icon * 64 is the icon's offset (96 bytes each)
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
    adc @iconTimes32,s
    tax
    pla
    ldy #.loword(iconBuffer)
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
    ldy #.loword(iconTileBuffer)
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
; entries 3, 6, 9 (not stored when that entry is empty). Written through pbWritePtr from
; spritePaletteShadow+2 (or +$82 with ringFlags bit 0; RingMenu_BuildPalettesAt always +$82),
; then requests the upload and saves the result
; (RingMenu_SaveIconPalettes). An empty entry ($FFFF) leaves X at its RAM address, so 5 unrelated
; words are copied for it. Far (RTL).
RingMenu_BuildPalettes:
    rep #$30
    .a16
    .i16
    ldx #.loword(spritePaletteShadow+2)
    lda a:ringFlags
    and #$0001
    beq RingMenu_BuildPalettesFrom

RingMenu_BuildPalettesAt:
    .i16
    ldx #.loword(spritePaletteShadow+$82)

RingMenu_BuildPalettesFrom:
@colourOffset = $01                     ; stack: X: offset of the entry's colours; 0 (the greys) when disabled
@paletteNumber = $01                    ; stack: high byte of the entry word; * 10 is its offset in RingMenu_IconColours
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
    adc #.loword(ringEntryWords)
    tax
    clc
    adc #$0020
    sta a:entryFlagsPtr
    lda z:$00,x
    cmp #$FFFF
    beq @checkDisabled
    xba
    and #$00FF
    pha
    asl a
    asl a
    clc
    adc @paletteNumber,s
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
    ldx a:entryFlagsPtr
    lda z:$00,x
    and #$4000
    beq @copyColours
    lda #$0000
    sta @colourOffset,s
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
; the entry flags at entryFlagsPtr have bit 14; X += 2. Falls through into RingMenu_StoreColour.
RingMenu_CopyIconColour:
@colour = $01                           ; stack: RingMenu_IconColours,x; the disabled grey when entryFlags bit 14
@colourOffset = $03                     ; stack: X at entry
    lda f:RingMenu_IconColours,x
    phx
    pha
    ldx a:entryFlagsPtr
    lda z:$00,x
    .a16
    and #$4000
    beq @storeColour
    lda @colourOffset,s
    tax
    lda f:RingMenu_DisabledColours,x
    sta @colour,s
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
; of the colour animation; also clears pulseColourIndex and spColour.
RingMenu_SaveIconPalettes:
    rep #$20
    .a16
    stz a:spColour
    stz a:pulseColourIndex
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
    and #RING_SPIRIT_SPELLS
    beq @pulse
    jsr RingMenu_CycleSpellColours
    rtl
@pulse:
    jsr RingMenu_PulseSpiritColours
@done:
    rtl

; Every third frame sets colour 1 of each of the three icons of the first three palette rows of
; savedIconPalettes to the next of ten colours (RingMenu_SpiritPulseColours, index in pulseColourIndex)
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
    lda a:pulseColourIndex
    inc a
    cmp #$000A
    bcc @storeColourIndex
    lda #$0000
@storeColourIndex:
    sta a:pulseColourIndex
    asl a
    tax
    lda f:RingMenu_SpiritPulseColours,x
    sta a:spColour
    .i16
    ldx #.loword(savedIconPalettes)
    lda #$0003
@setRowColours:
    pha
    inx
    inx
    lda a:spColour
    sta f:^savedIconPalettes << 16,x
    sta f:$0A + (^savedIconPalettes << 16),x
    sta f:$14 + (^savedIconPalettes << 16),x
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
    ldx #.loword(savedIconPalettes+2)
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
    lda f:^savedIconPalettes << 16,x
    pha
    lda f:2 + (^savedIconPalettes << 16),x
    sta f:^savedIconPalettes << 16,x
    lda f:4 + (^savedIconPalettes << 16),x
    sta f:2 + (^savedIconPalettes << 16),x
    lda f:6 + (^savedIconPalettes << 16),x
    sta f:4 + (^savedIconPalettes << 16),x
    lda f:8 + (^savedIconPalettes << 16),x
    sta f:6 + (^savedIconPalettes << 16),x
    pla
    sta f:8 + (^savedIconPalettes << 16),x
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
    lda #RING_TEXT_OFF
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
; RingMenu_GetPaletteIndex(0): 0 when ringFlags bit 0, else 4, which puts the copy at 7E:0F02,
; outside the palette shadow (the index is shifted as for an OAM attribute, 9 places, not 5).
; The 16th colour comes from the next 30-byte record. No upload request on that path.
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
    lda #NMI_REQUEST_PALETTE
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

; Uploads the 10 64-byte blocks of RingMenu_FrameTiles (bank D2; cursor and marker tiles) to VRAM
; $6000 + 16 * (RingMenu_FrameTileSlots[i] + $100) by DMA channel 5. Far (RTL).
RingMenu_UploadFrameTiles:
    rep #$30
    .a16
    .i16
    lda #$00D2
    sta a:frameTilesBank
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
    lda #DMAP_2REGS
    sta a:DMAP5
    lda #<VMDATAL
    sta a:BBAD5
    lda a:frameTilesBank
    sta a:A1B5
    lda #DMA_CH5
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
; ringSubIndex = spirit. Then falls into RingMenu_GetSpellMenuInfo.
RingMenu_GetSelectedSpell:
@spellId = $01                          ; stack: spirit * 2, then spirit * 6 (the spirit's first spell), + cursor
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
    adc @spellId,s
    cmp #$2A
    bcc @storeSpellBase
    sec
    sbc #$06
@storeSpellBase:
    sta @spellId,s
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
    adc @spellId,s
    sta @spellId,s
    lda a:spellCursors,x
    and #$03
@addIndex:
    clc
    adc @spellId,s
    sta @spellId,s
    pla
    sta a:ringSelectedId
    sta a:menuResultId
    txa
    sta a:ringSubIndex
    lda a:ringSelectedId

; Spell record of A (64 bytes in Stats_Spells): menuSpellCost = byte $3F, menuTargeting =
; byte $38. In: A (low byte) = spell. Out: A = ringSelectedId (8-bit), X = spell * 64. Far (RTL).
RingMenu_GetSpellMenuInfo:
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
