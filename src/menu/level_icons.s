; menu/level_icons.s
; C7:7001-C7:7129
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export MagicLevels_DrawSprites, WeaponLevels_DrawSprites

; Magic page icons: OAM size bits, an icon per spirit with a known spell, icon tiles loaded.
MagicLevels_DrawSprites:
    jsr LevelsPage_InitSprites
    .a8
    lda #$AA
    sta a:.loword(menuOam+OamBuffer::highTable)
    lda #$2A
    sta a:.loword(menuOam+OamBuffer::highTable+1)
    jsr MagicLevels_PutIcons
    jsr LevelsPage_FinishSprites
    jsl Menu_UploadOamFar
    rts

; Weapon page icons: OAM size bits, an icon per owned weapon type, icon tiles loaded.
WeaponLevels_DrawSprites:
    jsr LevelsPage_InitSprites
    .a8
    lda #$AA
    sta a:.loword(menuOam+OamBuffer::highTable)
    sta a:.loword(menuOam+OamBuffer::highTable+1)
    jsr WeaponLevels_PutIcons
    jsr LevelsPage_FinishSprites
    jsl Menu_UploadOamFar
    rts

; Ends the icon list with $FF and loads the icon graphics to VRAM $4300
; (Icons_UploadListEntry).
LevelsPage_FinishSprites:
    .a8
    lda #$FF
    ldx a:.loword(levelsIconListPtr)
    sta f:$000000,x
    .i16
    ldx #$4300
    jsl Icons_UploadListEntry
    rts

; Starts the icon column at row 4 (menuSpriteRow), column 1 (menuSpriteColumn); icon list pointer
; levelsIconListPtr from RingMenu_EntrySpritesAddr; tile levelsIconTile = $3030; icon counters cleared.
LevelsPage_InitSprites:
    .a8
    lda #$04
    sta a:.loword(menuSpriteRow)
    lda #$01
    sta a:.loword(menuSpriteColumn)
    lda #$00
    sta a:.loword(levelsIconCount)
    stz a:.loword(levelsIconStep)
    stz a:.loword(levelsIconIndex)
    rep #$20
    .a16
    lda f:RingMenu_EntrySpritesAddr
    sta a:.loword(levelsIconListPtr)
    sep #$20
    .a8
    .i16
    ldx #$3030
    stx a:.loword(levelsIconTile)
    rts

; For each of the 8 weapon types owned (weaponGrades not $FF): icon number
; (Inventory_GetWeaponIdEntry) + 8 into the list and a sprite; the position advances for
; every type.
WeaponLevels_PutIcons:
    .i16
    ldx #$0008
    ldy #$0000
@nextType:
    lda a:.loword(weaponGrades),y
    inc a
    beq @nextPosition
    jsl Inventory_GetWeaponIdEntry
    clc
    .a8
    adc #$08
    phx
    ldx a:.loword(levelsIconListPtr)
    sta f:$000000,x
    inx
    stx a:.loword(levelsIconListPtr)
    jsr LevelsPage_PutIcon
    plx
@nextPosition:
    jsr LevelsPage_NextIconPosition
    iny
    dex
    bne @nextType
    rts

; For each of the 8 spirits with a known spell: icon number = spirit into the list and a
; sprite; the position advances for every spirit.
MagicLevels_PutIcons:
    stz a:.loword(uiLoopCount)
    .i16
    ldy #$0008
@nextSpirit:
    jsr MagicLevels_GetKnownSpells
    .a8
    and #$3F
    beq @nextPosition
    lda a:.loword(uiLoopCount)
    ldx a:.loword(levelsIconListPtr)
    sta f:$000000,x
    inx
    stx a:.loword(levelsIconListPtr)
    jsr LevelsPage_PutIcon
@nextPosition:
    jsr LevelsPage_NextIconPosition
    inc a:.loword(uiLoopCount)
    dey
    bne @nextSpirit
    rts

; Next icon position: menuSpriteColumn $11, or 1 for every second icon (then menuSpriteRow + 4).
LevelsPage_NextIconPosition:
    .a8
    lda #$11
    sta a:.loword(menuSpriteColumn)
    lda a:.loword(levelsIconStep)
    bit #$01
    beq @advance
    lda #$01
    sta a:.loword(menuSpriteColumn)
    lda a:.loword(menuSpriteRow)
    inc a
    inc a
    inc a
    inc a
    sta a:.loword(menuSpriteRow)
@advance:
    inc a:.loword(levelsIconStep)
    rts

; Puts the next icon sprite (OAM entry levelsIconCount) at column menuSpriteColumn,
; row menuSpriteRow (times 8) with tile levelsIconTile (+2 per icon) and palette 4 + levelsIconIndex / 3.
LevelsPage_PutIcon:
    lda a:.loword(levelsIconIndex)
    sta f:WRDIVL
    .a8
    lda #$00
    sta f:WRDIVH
    xba
    lda #$03
    sta f:WRDIVB
    lda a:.loword(levelsIconCount)
    asl a
    asl a
    tax
    lda a:.loword(menuSpriteColumn)
    asl a
    asl a
    asl a
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
    inx
    lda a:.loword(menuSpriteRow)
    asl a
    asl a
    asl a
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
    inx
    rep #$20
    .a16
    lda f:RDDIVL
    xba
    asl a
    adc #$0800
    ora a:.loword(levelsIconTile)
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
    inc a:.loword(levelsIconTile)
    inc a:.loword(levelsIconTile)
    inx
    inx
    sep #$20
    .a8
    inc a:.loword(levelsIconIndex)
    inc a:.loword(levelsIconCount)
    rts
