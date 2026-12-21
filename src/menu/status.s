; menu/status.s
; C7:62FD-C7:6BE3
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export MagicLevels_Init, WeaponLevels_Init, Status_Init, LevelsPage_ShowDetail
.export MagicLevels_GetKnownSpells, WeaponLevels_PutLevel, Menu_TestCharacterPresent
.export Menu_NextCharacterIndex

; Set-up of state 8, the magic-level page (not for character 0): help text 6, then
; LevelsPage_InitBody. JSL.
MagicLevels_Init:
    .a8
    lda #$06
    sta a:.loword(menuHelpText)
    bra LevelsPage_InitBody

; Set-up of state 9, the weapon-level page: help text 5; body: draws the screen and the
; character name, highlight colours, the icons and the list of the page, redraws the layout.
; JSL.
WeaponLevels_Init:
    .a8
    lda #$05
    sta a:.loword(menuHelpText)

; Body shared by the two level pages.
LevelsPage_InitBody:
    jsl Menu_DrawScreenFar
    jsl Menu_DrawCharacterName
    jsl Menu_HideAllSpritesFar
    jsl Menu_LoadHighlightColours
    lda a:.loword(menuHelpText)
    .a8
    cmp #$05
    beq @weapons
    jsr MagicLevels_DrawSprites
    jsr MagicLevels_DrawList
    bra @redraw
@weapons:
    jsr WeaponLevels_DrawSprites
    jsr WeaponLevels_DrawList
@redraw:
    jsl Menu_RedrawLayoutFar
    jsl Menu_ClearTimersFar
    lda #$08
    trb a:.loword(menuModeFlags)
    rtl

; Set-up of the status screen (state 7): help text 8, bar tiles, screen, sprites, text areas,
; attributes, vitals, character picture and the flag sprites. JSL.
Status_Init:
    .a8
    lda #$08
    sta a:.loword(menuHelpText)
    jsr Status_BuildBarTiles
    jsl Menu_DrawScreenFar
    jsr Menu_LoadCharacterSprites
    jsr Status_MapTextAreas
    jsr Status_DrawAttributes
    jsr Status_DrawVitals
    jsl Menu_HideAllSpritesFar
    jsr Status_DrawCharacterSprite
    jsr Status_DrawFlagSprites
    jsl Menu_UploadOamFar
    jsl Menu_ClearTimersFar
    rtl

; When the character has no ailment: a 16x16 sprite for each event flag $90-$97 that is 1
; (tiles from $1848) or 2 (tiles from $1850), each with its own tile/palette offset
; (Status_DrawFlagSprite), 12 pixels apart from x = $10, y = $90.
Status_DrawFlagSprites:
    rep #$20
    .a16
    jsr Status_GetAilments
    bne @done
    sep #$20
    .a8
    .i16
    ldy #$0000
    lda #$90
    sta a:.loword(menuSpriteY)
    lda #$10
    sta a:.loword(menuSpriteX)
    ldx #$0100
@nextFlag:
    lda a:.loword(eventFlags+144),y
    beq @next
    dec a
    bne @checkTwo
    stz a:.loword(flagSpriteTileOffset)
    jsr Status_DrawFlagSprite
    bra @next
@checkTwo:
    dec a
    bne @next
    lda #$08
    sta a:.loword(flagSpriteTileOffset)
    jsr Status_DrawFlagSprite
@next:
    lda #$0C
    clc
    adc a:.loword(menuSpriteX)
    sta a:.loword(menuSpriteX)
    iny
    cpy #$0008
    bne @nextFlag
@done:
    sep #$20
    rts

; Adds the offsets of flag Y to flagSpriteTileOffset (palette bits Y & $0E in the high byte, tile + 4
; for odd flags) and puts the sprite (Status_PutSprite16x16).
Status_DrawFlagSprite:
    tya
    .a8
    and #$0E
    sta a:.loword(flagSpriteTileOffset+1)
    tya
    and #$01
    beq @addTile
    lda #$04
@addTile:
    clc
    adc a:.loword(flagSpriteTileOffset)
    sta a:.loword(flagSpriteTileOffset)
    jsr Status_PutSprite16x16
    rts

; Puts four OAM entries (16x16) at menuOam + X with the tiles flagSpriteTileOffset + $1848 on, at the
; position word menuSpriteX (x, y); X decreases by 16.
Status_PutSprite16x16:
    rep #$20
    .a16
    lda a:.loword(flagSpriteTileOffset)
    clc
    adc #$1848
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::tile),x
    inc a
    sta a:.loword(menuOam+OamBuffer::entries+$4+OamEntry::tile),x
    inc a
    sta a:.loword(menuOam+OamBuffer::entries+$8+OamEntry::tile),x
    inc a
    sta a:.loword(menuOam+OamBuffer::entries+$C+OamEntry::tile),x
    lda a:.loword(menuSpriteX)
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
    clc
    adc #$0008
    sta a:.loword(menuOam+OamBuffer::entries+$4+OamEntry::posX),x
    clc
    adc #$0800
    sta a:.loword(menuOam+OamBuffer::entries+$C+OamEntry::posX),x
    sec
    sbc #$0008
    sta a:.loword(menuOam+OamBuffer::entries+$8+OamEntry::posX),x
    txa
    sec
    sbc #$0010
    tax
    sep #$20
    .a8
    rts

; Paged screens, item confirmed: magic detail in state 8, weapon detail in state 9. JSL.
LevelsPage_ShowDetail:
    lda a:.loword(menuState)
    .a8
    cmp #MENU_STATE_MAGIC_LEVELS
    bne @weapons
    jsr MagicLevels_ShowDetail
    bra @done
@weapons:
    jsr WeaponLevels_ShowDetail
@done:
    rtl

; Weapon detail of type menuCursor (when owned, weaponGrades not $FF): caption C7:7BA5, the
; type name, caption C7:7BAA with the values of event flags $B0 + n and $B8 + n (+ 1), the
; weapon name from the word table at CA:0A9E (index from Inventory_GetWeaponIdEntry); then
; renders it (LevelsPage_RenderDetail).
WeaponLevels_ShowDetail:
    jsr Menu_ClearTextRows
    .a8
    lda #$00
    xba
    lda a:.loword(menuCursor)
    tax
    lda a:.loword(weaponGrades),x
    cmp #$FF
    beq @render
    .i16
    ldx #$0000
    jsr MenuText_PutSpace
    ldy #.loword(Text_StatusScreen+$359)
    jsr MenuText_PutMenuString
    lda #$04
    jsr MenuText_PutColumn
    phx
    rep #$20
    .a16
    lda a:.loword(menuCursor)
    and #$00FF
    asl a
    tax
    lda f:WeaponLevels_TypeNamePtrs,x
    tay
    sep #$20
    .a8
    plx
    jsr MenuText_PutMenuString
    jsr MenuText_EndRow
    lda #$04
    jsr MenuText_PutColumn
    ldy #.loword(Text_StatusScreen+$35E)
    jsr MenuText_PutMenuString
    jsr MenuText_PutTwoSpaces
    lda #$00
    xba
    lda a:.loword(menuCursor)
    tay
    lda a:.loword(eventFlags+176),y
    phy
    inc a
    tay
    jsr MenuText_PutNumber
    ldy #.loword(Text_StatusScreen+$369)
    jsr MenuText_PutMenuString
    ply
    lda #$00
    xba
    lda a:.loword(eventFlags+184),y
    inc a
    tay
    jsr MenuText_PutNumber
    jsr MenuText_EndRow
    rep #$20
    .a16
    phx
    lda a:.loword(menuCursor)
    and #$00FF
    tay
    jsl Inventory_GetWeaponIdEntry
    asl a
    tax
    lda f:EventScripts_High+2718,x
    tay
    plx
    sep #$20
    .a8
    jsr MenuText_PutScriptString
@render:
    jsr LevelsPage_RenderDetail
    rts

; Magic detail of spirit menuCursor: for each known spell (bits 0-5 of the known-spell byte)
; its name ($56 code), column 16, "." ($C5) and its description from the CA:0B2E table. Spell
; number = spirit * 6 + bit (detailSpellNumber); from $2A on (spirit 7) 6 is subtracted.
MagicLevels_ShowDetail:
    jsr Menu_ClearTextRows
    lda a:.loword(menuCursor)
    sta a:.loword(uiLoopCount)
    jsr MagicLevels_GetKnownSpells
    .a8
    and #$3F
    beq @render
    pha
    rep #$20
    .a16
    lda a:.loword(menuCursor)
    and #$00FF
    asl a
    sta a:.loword(mulPartial)
    asl a
    clc
    adc a:.loword(mulPartial)
    sep #$20
    .a8
    .i16
    ldy #$0006
    ldx #$0000
    sta a:.loword(detailSpellNumber)
    pla
@nextSpell:
    lsr a
    bcc @skip
    pha
    lda #$56
    sta a:.loword(menuTextBuffer),x
    inx
    lda a:.loword(detailSpellNumber)
    cmp #$2A
    bcc @putSpellIndex
    sec
    sbc #$06
@putSpellIndex:
    sta a:.loword(menuTextBuffer),x
    pha
    inx
    lda #$08
    jsr MenuText_PutColumn
    lda #$C5
    sta a:.loword(menuTextBuffer),x
    inx
    lda #$00
    xba
    pla
    rep #$20
    .a16
    asl a
    phx
    tax
    lda f:EventScripts_High+2862,x
    tay
    sep #$20
    .a8
    plx
    jsr MenuText_PutScriptString
    jsr MenuText_EndRow
    pla
@skip:
    inc a:.loword(detailSpellNumber)
    dey
    bne @nextSpell
@render:
    jsr LevelsPage_RenderDetail
    rts

; Renders 6 detail rows to VRAM $6500, redraws the layout, highlights the item (with
; menuState briefly MENU_STATE_CONTROLLER, so no cursor sound) and sets menuFlags bit 6
; (item cursor shown). In: X = end of the text.
LevelsPage_RenderDetail:
    phx
    .i16
    ldx #$6500
    stx a:.loword(textVramAddr)
    ldx #$03C0
    stx a:.loword(uiDmaSize)
    ldx #$01E0
    stx a:.loword(textRowVramStep)
    .a8
    lda #$06
    sta a:.loword(renderRowsLeft)
    plx
    jsr MenuText_Render
    jsl Menu_RedrawLayoutFar
    lda a:.loword(menuState)
    pha
    lda #MENU_STATE_CONTROLLER
    sta a:.loword(menuState)
    jsl Menu_HighlightItem
    pla
    sta a:.loword(menuState)
    lda #MENU_ITEM_CURSOR
    tsb a:.loword(menuFlags)
    rts

; Magic page list: for each of the 8 spirits with a known spell: magic level, ".", magic exp
; and the spirit name ($56 code $2A + n); renders 8 rows to VRAM $7040.
MagicLevels_DrawList:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$00
    sta a:.loword(uiLoopCount)
@nextSpirit:
    stx a:.loword(listTextPos)
    jsr MenuText_PutTwoSpaces
    jsr MenuText_PutTwoSpaces
    jsr MagicLevels_GetKnownSpells
    and #$3F
    beq @endRow
    phy
    jsr MagicLevels_PutLevel
    lda #$C5
    sta a:.loword(menuTextBuffer),x
    inx
    jsr MagicLevels_PutExp
    ply
    lda a:.loword(uiLoopCount)
    clc
    adc #$2A
    sta a:.loword(menuTextBuffer+1),x
    lda #$56
    sta a:.loword(menuTextBuffer),x
    inx
    inx
@endRow:
    jsr MenuText_EndRow
    stx a:.loword(listTextPos)
    ldx a:.loword(listTextPos)
    iny
    lda a:.loword(uiLoopCount)
    inc a
    sta a:.loword(uiLoopCount)
    cmp #$08
    bne @nextSpirit
    phx
    ldx #$7040
    stx a:.loword(textVramAddr)
    ldx #$0380
    stx a:.loword(uiDmaSize)
    ldx #$01C0
    stx a:.loword(textRowVramStep)
    lda #$08
    sta a:.loword(renderRowsLeft)
    plx
    jsr MenuText_Render
    rts

; Weapon page list: for each of the 8 weapon types owned (weaponGrades not $FF): weapon
; level, ".", exp value and the weapon name ($55 code, id from Inventory_GetWeaponIdEntry);
; renders 8 rows to VRAM $7040.
WeaponLevels_DrawList:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$00
    sta a:.loword(uiLoopCount)
@nextType:
    stx a:.loword(listTextPos)
    jsr MenuText_PutTwoSpaces
    jsr MenuText_PutTwoSpaces
    lda a:.loword(weaponGrades),y
    inc a
    beq @endRow
    phy
    jsr WeaponLevels_PutLevel
    lda #$C5
    sta a:.loword(menuTextBuffer),x
    inx
    jsr WeaponLevels_PutExp
    ply
    jsl Inventory_GetWeaponIdEntry
    sta a:.loword(menuTextBuffer+1),x
    lda #$55
    sta a:.loword(menuTextBuffer),x
    inx
    inx
@endRow:
    jsr MenuText_EndRow
    stx a:.loword(listTextPos)
    iny
    lda a:.loword(uiLoopCount)
    inc a
    sta a:.loword(uiLoopCount)
    cmp #$08
    bne @nextType
    phx
    ldx #$7040
    stx a:.loword(textVramAddr)
    ldx #$0380
    stx a:.loword(uiDmaSize)
    ldx #$01C0
    stx a:.loword(textRowVramStep)
    plx
    lda #$08
    sta a:.loword(renderRowsLeft)
    jsr MenuText_Render
    rts

; Appends the weapon exp of type uiLoopCount (weaponExp, Actor byte $1D0 + n) converted by
; Stub_Stats_SkillExpPercent, two digits.
WeaponLevels_PutExp:
    phx
    .i16
    ldx #$0050
    stx a:.loword(charFieldOffset)
    jsr Menu_GetCharacterFieldIndex
    lda a:.loword(actors+Actor::statBlock),x
    pha
    rep #$20
    .a16
    lda f:menuCharacter
    and #$00FF
    xba
    asl a
    tax
    lda a:.loword(uiLoopCount)
    and #$00FF
    tay
    sep #$20
    .a8
    pla
    jsl Stub_Stats_SkillExpPercent
    rep #$20
    .a16
    and #$00FF
    tay
    sep #$20
    .a8
    plx
    jsr MenuText_PutNumber
    rts

; Appends the magic exp of spirit uiLoopCount (magicExp, Actor byte $1D8 + n), two digits.
MagicLevels_PutExp:
    phx
    .i16
    ldx #$0058
    stx a:.loword(charFieldOffset)
    jsr Menu_GetCharacterFieldIndex
    lda a:.loword(actors+Actor::statBlock),x
    tay
    plx
    jsr MenuText_PutNumber
    rts

; Out: A = known-spell byte of spirit uiLoopCount of menuCharacter (Actor byte $1C8 + n).
; X preserved.
MagicLevels_GetKnownSpells:
    phx
    .i16
    ldx #$0048
    stx a:.loword(charFieldOffset)
    jsr Menu_GetCharacterFieldIndex
    lda a:.loword(actors+Actor::statBlock),x
    plx
    rts

; Appends the magic level of spirit uiLoopCount (magicLevels nibble) as a digit.
MagicLevels_PutLevel:
    phx
    .i16
    ldx #$0044
    stx a:.loword(charFieldOffset)
    bra Menu_PutSkillNibble

; Appends the weapon level of type uiLoopCount (weaponLevels nibble) as a digit.
WeaponLevels_PutLevel:
    phx
    .i16
    ldx #$0040
    stx a:.loword(charFieldOffset)

; Appends nibble uiLoopCount of the 4-byte nibble table at Actor::statBlock + charFieldOffset of
; menuCharacter (even index = high nibble) as a digit; the value is also left in
; shownSkillNibble.
Menu_PutSkillNibble:
    lda f:menuCharacter
    rep #$20
    .a16
    xba
    and #$FF00
    asl a
    sta a:.loword(charRecordOffset)
    lda a:.loword(uiLoopCount)
    and #$00FF
    lsr a
    php
    clc
    adc a:.loword(charRecordOffset)
    adc a:.loword(charFieldOffset)
    tax
    plp
    sep #$20
    .a8
    bcc @highNibble
    lda a:.loword(actors+Actor::statBlock),x
    and #$0F
    bra @putDigit
@highNibble:
    lda a:.loword(actors+Actor::statBlock),x
    and #$F0
    lsr a
    lsr a
    lsr a
    lsr a
@putDigit:
    sta a:.loword(shownSkillNibble)
    clc
    adc #$B5
    plx
    sta a:.loword(menuTextBuffer),x
    inx
    rts

; Out: X = menuCharacter * $200 + uiLoopCount + charFieldOffset (index of an Actor byte from $180),
; A = 0.
Menu_GetCharacterFieldIndex:
    rep #$20
    .a16
    lda f:menuCharacter
    and #$00FF
    xba
    asl a
    sta a:.loword(charRecordOffset)
    lda a:.loword(uiLoopCount)
    and #$00FF
    clc
    adc a:.loword(charRecordOffset)
    adc a:.loword(charFieldOffset)
    tax
    lda #$0000
    sep #$20
    .a8
    rts

; Status attributes: copies strength..wisdom, attack and hit values, evade, defense and magic
; defense into statusValues (ten words), then appends 15 words of statusValues in three rows
; of five (words 10-14 are not filled here), bars (VRAM from $5898) only for words 0-9;
; renders them to VRAM $68C0. Values 2 and 3 get a glyph pair ($A9 $A8, $9D $9F) over the
; space and hundreds place. The step of Y by $0B at C7:6714 is an 8-bit add (tya / adc / tay with
; the high byte still in B from the 16-bit add before it).
Status_DrawAttributes:
    .i16
    ldx #$5898
    stx a:.loword(barVramAddr)
    ldx #$0000
    jsr Menu_GetCharacterOffset
    rep #$20
    .a16
    tya
    clc
    adc #$0008
    tay
    sep #$20
    .a8
    lda #$05
    sta a:.loword(uiLoopCount3)
@copyAttributes:
    jsr Status_CopyByteValue
    dec a:.loword(uiLoopCount3)
    bne @copyAttributes
    rep #$20
    .a16
    tya
    clc
    adc #$000A
    tay
    sep #$20
    .a8
    jsr Status_CopyByteValue
    jsr Status_CopyByteValue
    tya
    clc
    adc #$0B
    tay
    sep #$20
    jsr Status_CopyByteValue
    jsr Status_CopyTwoBytes
    iny
    jsr Status_CopyTwoBytes
    jsr Status_SwapAttributeValues
    ldx #$0000
    ldy #$0000
    lda #$03
    sta a:.loword(attrRowsLeft)
    stz a:.loword(uiLoopCount)
@nextRow:
    lda #$05
    sta a:.loword(uiLoopCount3)
@nextValue:
    lda a:.loword(statusValues+1),y
    xba
    lda a:.loword(statusValues),y
    iny
    iny
    phy
    tay
    phy
    phx
    jsr Status_DrawAttributeBar
    plx
    ply
    jsr Menu_FormatNumber
    jsr MenuText_PutSpace
    jsr MenuText_PutThreeDigits
    rep #$20
    .a16
    lda a:.loword(uiLoopCount)
    and #$00FF
    cmp #$0002
    bne @checkFourthValue
    lda #$A8A9
    sta a:.loword(menuTextBuffer-4),x
    bra @countValue
@checkFourthValue:
    cmp #$0003
    bne @countValue
    lda #$9F9D
    sta a:.loword(menuTextBuffer-4),x
@countValue:
    sep #$20
    .a8
    ply
    inc a:.loword(uiLoopCount)
    dec a:.loword(uiLoopCount3)
    bne @nextValue
    jsr MenuText_EndRow
    dec a:.loword(attrRowsLeft)
    bne @nextRow
    phx
    ldx #$68C0
    stx a:.loword(textVramAddr)
    ldx #$0280
    stx a:.loword(uiDmaSize)
    ldx #$0140
    stx a:.loword(textRowVramStep)
    plx
    lda #$03
    sta a:.loword(renderRowsLeft)
    jsr MenuText_Render
    rts

; Swaps value words 5/6 and 7/8 of statusValues.
Status_SwapAttributeValues:
    ldx a:.loword(statusValues+10)
    ldy a:.loword(statusValues+12)
    stx a:.loword(statusValues+12)
    sty a:.loword(statusValues+10)
    ldx a:.loword(statusValues+14)
    ldy a:.loword(statusValues+16)
    stx a:.loword(statusValues+16)
    sty a:.loword(statusValues+14)
    rts

; Copies Actor byte $180 + Y to the value list at X as a word (high byte 0).
Status_CopyByteValue:
    lda a:.loword(actors+Actor::statBlock),y
    sta a:.loword(statusValues),x
    inx
    stz a:.loword(statusValues),x
    inx
    iny
    rts

; Copies two Actor bytes (a word) to the value list.
Status_CopyTwoBytes:
    jsr Status_CopyByte

; Copies one Actor byte to the value list.
Status_CopyByte:
    lda a:.loword(actors+Actor::statBlock),y
    sta a:.loword(statusValues),x
    inx
    iny
    rts

; For values 0-9 (uiLoopCount): scales the value Y and writes its bar.
Status_DrawAttributeBar:
    lda a:.loword(uiLoopCount)
    .a8
    cmp #$0A
    bcs @done
    jsr Status_ScaleAttribute
    jsr Status_WriteAttributeBar
@done:
    rts

; Writes a bar of Y / 16 full tiles and one partial tile for the remainder to VRAM at
; barVramAddr (then advanced 64 words); tile palette from menuCharacter. DB = 0.
Status_WriteAttributeBar:
    phb
    .a8
    lda #$00
    pha
    plb
    lda #$10
    jsr Menu_Divide
    rep #$20
    .a16
    lda f:barVramAddr
    pha
    sta a:VMADDL
    lda a:menuCharacter
    and #$00FF
    clc
    adc #$0003
    xba
    asl a
    asl a
    clc
    adc #$204E
    tax
    lda a:RDMPYL
    jsr Status_WriteBarTiles
    pla
    clc
    adc #$0040
    sta f:barVramAddr
    sep #$20
    .a8
    plb
    rts

; Writes Y full bar tiles (tile word X) to VMDATA and, when A is not 0, the partial tile
; $2030 + 2 * A with the palette of menuCharacter (read as 00:19FE: needs DB = 0). A 16-bit.
Status_WriteBarTiles:
    pha
    .i16
    cpy #$0000
    beq @partialTile
@putFullTile:
    stx a:VMDATAL
    dey
    bne @putFullTile
@partialTile:
    pla
    beq @done
    asl a
    sta f:barTileOffset
    lda a:menuCharacter
    .a16
    and #$00FF
    clc
    adc #$0003
    xba
    asl a
    asl a
    clc
    adc f:barTileOffset
    clc
    adc #$2030
    sta a:VMDATAL
@done:
    rts

; Scales the bar value: value 5 (attack) * 10 / 16 through the mode-7 multiplier, values 7
; and 9 (defense, magic defense) - 1 / 8. DB = 0.
Status_ScaleAttribute:
    phb
    .a8
    lda #$00
    pha
    plb
    lda f:uiLoopCount
    cmp #$05
    beq @scaleAttack
    cmp #$07
    beq @scaleDefense
    cmp #$09
    bne @done
@scaleDefense:
    lda #$00
    pha
    plb
    dey
    rep #$20
    .a16
    tya
    lsr a
    lsr a
    lsr a
    tay
    sep #$20
    .a8
    bra @done
@scaleAttack:
    lda #$00
    pha
    plb
    tya
    sta a:M7A
    xba
    sta a:M7A
    lda #$0A
    sta a:M7B
    ldy a:MPYL
    lda #$10
    sta a:M7B
    jsr Menu_Divide
@done:
    plb
    rts

; Status vitals: name, level, HP, MP, exp, exp to the next level, and when no ailment the
; flag count and gold, otherwise the ailment names; renders 9 or 10 rows to VRAM $6C20.
Status_DrawVitals:
    .i16
    ldx #$0000
    jsr Status_PutName
    jsr Status_PutLevel
    jsr Status_PutHp
    jsr Status_PutMp
    jsr Status_PutExp
    jsr Status_PutExpToNext
    rep #$20
    .a16
    jsr Status_GetAilments
    sep #$20
    .a8
    bne @ailments
    jsr Status_PutFlagCount
    jsr MenuText_EndRow
    jsr Status_PutGold
    bra @render
@ailments:
    jsr Status_PutAilments
@render:
    phx
    ldx #$6C20
    stx a:.loword(textVramAddr)
    ldx #$0380
    stx a:.loword(uiDmaSize)
    ldx #$01C0
    stx a:.loword(textRowVramStep)
    plx
    lda #$09
    sta a:.loword(renderRowsLeft)
    rep #$20
    .a16
    jsr Status_GetAilments
    sep #$20
    .a8
    beq @renderRows
    lda #$0A
    sta a:.loword(renderRowsLeft)
@renderRows:
    jsr MenuText_Render
    rts

; Appends the name (Menu_StatusTextPointers) of every ailment bit set in A, from bit 15 down,
; then four empty rows (ailmentRowCount is never counted up, so the list is not capped).
; In: A (16-bit) = ailment bits (Status_GetAilments). The clear of ailmentRowCount is a 16-bit
; sty: it also zeroes windowTextColumns (7E:A16A; Menu_RenderTextLine sets that again).
Status_PutAilments:
    rep #$20
    .a16
    sta a:.loword(ailmentBitsLeft)
    lda #$0010
    .i16
    ldy #$0000
    sty a:.loword(ailmentRowCount)
@nextStatusBit:
    pha
    asl a:.loword(ailmentBitsLeft)
    bcc @checkRowCount
    phy
    phx
    tya
    asl a
    tax
    lda f:Menu_StatusTextPointers,x
    tay
    plx
    sep #$20
    .a8
    jsr MenuText_PutMenuString
    jsr MenuText_EndRow
    rep #$20
    .a16
    ply
@checkRowCount:
    lda a:.loword(ailmentRowCount)
    cmp #$0004
    beq @done
    pla
    iny
    dec a
    bne @nextStatusBit
    ldy a:.loword(ailmentRowCount)
@padRows:
    sep #$20
    .a8
    jsr MenuText_EndRow
    rep #$20
    .a16
    iny
    cpy #$0004
    bne @padRows
    pha
@done:
    pla
    sep #$20
    .a8
    rts

; Appends caption Text_StatusScreen+$2ED and the experience (7 digits).
Status_PutExp:
    .i16
    ldy #.loword(Text_StatusScreen+$2ED)
    jsr MenuText_PutMenuString
    phx
    jsr Menu_GetCharacterOffset
    ldx #$0000
    .a8
    lda #$04
@copyExp:
    xba
    lda a:.loword(actors)+Actor::exp,y
    sta a:.loword(menuDigits),x
    inx
    iny
    xba
    dec a
    bne @copyExp
    jsl Gold_ToDecimal
    plx
    jsr MenuText_PutDecimal
    jsr MenuText_EndRow
    rts

; Below level 99: caption Text_StatusScreen+$2F5 and the experience still needed for the
; next level.
Status_PutExpToNext:
    lda a:.loword(statusLevelShown)
    .a8
    cmp #$63
    beq @endRow
    .i16
    ldy #.loword(Text_StatusScreen+$2F5)
    jsr MenuText_PutMenuString
    phx
    jsr Status_GetExpToNext
    jsl Gold_ToDecimal
    plx
    jsr MenuText_PutDecimal
@endRow:
    jsr MenuText_EndRow
    rts

; Appends caption Text_StatusScreen+$307 and the number of event flags $90-$97 equal to 1.
Status_PutFlagCount:
    .i16
    ldy #.loword(Text_StatusScreen+$307)
    jsr MenuText_PutMenuString
    jsl Menu_CountEventFlagsEqualOne
    jsr MenuText_PutDigit
    rts

; Appends a space and digit A, then ends the row.
MenuText_PutDigit:
    clc
    .a8
    adc #$B5
    sta a:.loword(menuTextBuffer+1),x
    lda #$80
    sta a:.loword(menuTextBuffer),x
    inx
    inx
    jsr MenuText_EndRow
    rts

; Appends caption Text_StatusScreen+$315, the gold (7 digits) and Text_StatusScreen+$31E.
Status_PutGold:
    .i16
    ldy #.loword(Text_StatusScreen+$315)
    jsr MenuText_PutMenuString
    phx
    ldy #$0000
    .a8
    lda #$04
    ldx #$0000
@copyGold:
    xba
    lda a:.loword(gold),x
    sta a:.loword(menuDigits),y
    inx
    iny
    xba
    dec a
    bne @copyGold
    jsl Gold_ToDecimal
    plx
    jsr MenuText_PutDecimal
    ldy #.loword(Text_StatusScreen+$31E)
    jsr MenuText_PutMenuString
    rts

; Appends column 8, caption Text_StatusScreen+$2E1 and HP / max HP of menuCharacter.
Status_PutHp:
    .a8
    lda #$04
    jsr MenuText_PutColumn
    .i16
    ldy #.loword(Text_StatusScreen+$2E1)
    jsr MenuText_PutMenuString
    jsr Menu_GetCharacterOffset
    phy
    rep #$20
    .a16
    lda a:.loword(actors)+Actor::hp,y
    tay
    sep #$20
    .a8
    jsr Menu_FormatNumber
    jsr MenuText_PutThreeDigits
    lda #$C1
    sta a:.loword(menuTextBuffer),x
    inx
    ply
    rep #$20
    .a16
    lda a:.loword(actors)+Actor::hpMax,y
    tay
    sep #$20
    .a8
    jsr Menu_FormatNumber
    jsr MenuText_PutThreeDigits
    jsr MenuText_EndRow
    rts

; For characters 1 and 2: column 8, caption Text_StatusScreen+$2E7 and MP / max MP.
Status_PutMp:
    lda f:menuCharacter
    beq @endRow
    .a8
    lda #$04
    jsr MenuText_PutColumn
    .i16
    ldy #.loword(Text_StatusScreen+$2E7)
    jsr MenuText_PutMenuString
    jsr Menu_GetCharacterOffset
    phy
    lda #$00
    xba
    lda a:.loword(actors)+Actor::mp,y
    tay
    jsr MenuText_PutNumber
    lda #$C1
    sta a:.loword(menuTextBuffer),x
    inx
    jsr MenuText_PutSpace
    ply
    lda #$00
    xba
    lda a:.loword(actors)+Actor::mpMax,y
    tay
    jsr MenuText_PutNumber
@endRow:
    jsr MenuText_EndRow
    rts

; Appends column 8, caption Text_StatusScreen+$2D8 and level + 1 (also kept in
; statusLevelShown).
Status_PutLevel:
    .a8
    lda #$04
    jsr MenuText_PutColumn
    .i16
    ldy #.loword(Text_StatusScreen+$2D8)
    jsr MenuText_PutMenuString
    jsr Menu_GetCharacterOffset
    lda #$00
    xba
    lda a:.loword(actors)+Actor::level,y
    inc a
    sta a:.loword(statusLevelShown)
    tay
    jsr MenuText_PutNumber
    jsr MenuText_EndRow
    rts

; Appends column 8 and the name of menuCharacter.
Status_PutName:
    .a8
    lda #$04
    jsr MenuText_PutColumn
    lda #$00
    xba
    lda f:menuCharacter
    asl a
    asl a
    sta a:.loword(mulPartial)
    asl a
    clc
    adc a:.loword(mulPartial)
    tay
    lda #$0C
@copyName:
    xba
    lda a:.loword(characterNames),y
    beq @endRow
    sta a:.loword(menuTextBuffer),x
    inx
    iny
    xba
    dec a
    bne @copyName
@endRow:
    jsr MenuText_EndRow
    rts

; Out: menuDigits (24-bit) = expNext - exp of menuCharacter. X clobbered.
Status_GetExpToNext:
    jsr Menu_GetCharacterOffset
    .a8
    lda #$03
    .i16
    ldx #$0000
    sec
@subtractByte:
    xba
    lda a:.loword(actors)+Actor::expNext,y
    sbc a:.loword(actors)+Actor::exp,y
    sta a:.loword(menuDigits),x
    iny
    inx
    xba
    dec a
    bne @subtractByte
    rts

; Out: Y = menuCharacter * $200 (Actor offset).
Menu_GetCharacterOffset:
    rep #$20
    .a16
    lda f:menuCharacter
    and #$00FF
    xba
    asl a
    tay
    sep #$20
    .a8
    rts

; Out: A (16-bit) = Actor status of menuCharacter with bits 0-1 cleared; Z set when none.
Status_GetAilments:
    phx
    lda f:menuCharacter
    xba
    .a16
    and #$FF00
    asl a
    tax
    lda a:.loword(actors)+Actor::status,x
    plx
    and #$FFFF ^ STATUS_FLINCH
    rts

; Appends the zero-terminated string at CA:Y.
MenuText_PutScriptString:
    phb
    .a8
    lda #$CA
    pha
    plb
    bra MenuText_PutString

; Appends the zero-terminated string at C7:Y.
MenuText_PutMenuString:
    phb
    .a8
    lda #$C7
    pha
    plb

; Common copy loop; restores DB.
MenuText_PutString:
    lda a:$0000,y
    beq @done
    sta f:menuTextBuffer,x
    inx
    iny
    bra MenuText_PutString
@done:
    plb
    rts

; Draws the status picture of menuCharacter (Status_CharacterDrawers).
Status_DrawCharacterSprite:
    .a8
    lda #$00
    xba
    lda f:menuCharacter
    asl a
    tax
    jsr (.loword(Status_CharacterDrawers),x)
    rts

; Maps the status text areas from tile $2050: 10 rows of 5 cells and 10 rows of 2 cells
; (a cell is two tilemap entries one above the other, rows $80 bytes apart); with an
; ailment also 4 rows of 14 cells at menuTilemap+$402 in palette 5 with border tiles
; $2022/$6022. Uploads the tilemap.
Status_MapTextAreas:
    rep #$20
    .a16
    lda #$2050
    .i16
    ldx #$00E2
    ldy #$0005
    jsr Status_MapTextArea
    ldx #$00EC
    ldy #$0002
    jsr Status_MapTextArea
    jsr Status_GetAilments
    beq @upload
    ldx #$0402
    ldy #$000E
    lda a:.loword(menuTilemap),x
    ora #$1400
    jsr Status_MapAilmentArea
    lda #$2022
    sta a:.loword(menuTilemap+1280)
    sta a:.loword(menuTilemap+1344)
    lda #$6022
    sta a:.loword(menuTilemap+1310)
    sta a:.loword(menuTilemap+1374)
@upload:
    sep #$20
    .a8
    jsl Menu_UploadTilemapFar
    rts

; Maps 4 rows of Y cells at menuTilemap + X from tile A.
Status_MapAilmentArea:
    sty a:.loword(mapRowWidth)
    .i16
    ldy #$0004
    bra Status_MapAreaRows

; Maps 10 rows of Y cells at menuTilemap + X from tile A (a cell = two entries, one above
; the other).
Status_MapTextArea:
    sty a:.loword(mapRowWidth)
    .i16
    ldy #$000A

Status_MapAreaRows:
    sty a:.loword(mapRowsLeft)
@nextRow:
    ldy a:.loword(mapRowWidth)
    phx
@putCell:
    sta a:.loword(menuTilemap),x
    inc a
    inc a
    sta a:.loword(menuTilemap+64),x
    inx
    inx
    inc a
    inc a
    dey
    bne @putCell
    tay
    pla
    clc
    .a16
    adc #$0080
    tax
    tya
    dec a:.loword(mapRowsLeft)
    bne @nextRow
    rts

; Builds 16 partially filled bar tiles (one more column each) at uiTileStaging and uploads
; them to VRAM $6180.
Status_BuildBarTiles:
    .a8
    lda #$10
    sta a:.loword(uiLoopCount)
    .i16
    ldx #$0000
    ldy #$0080
    sty a:.loword(barRowPattern)
@nextTile:
    lda a:.loword(barRowPattern)
    jsr Status_FillTileRows
    lda #$00
    jsr Status_FillTileRows
    lda a:.loword(barRowPattern+1)
    jsr Status_FillTileRows
    lda #$00
    jsr Status_FillTileRows
    sec
    ror a:.loword(barRowPattern)
    ror a:.loword(barRowPattern+1)
    dec a:.loword(uiLoopCount)
    bne @nextTile
    ldx #$0200
    stx a:.loword(uiDmaSize)
    ldx #$6180
    stx a:.loword(textVramAddr)
    jsl Menu_UploadTilesFar
    rts

; Writes A to 8 bytes (4 rows of a 2 bpp tile) at menuTilemap+1024+X (the area uploaded as
; uiTileStaging).
Status_FillTileRows:
    .i16
    ldy #$0004
@fillRow:
    sta a:.loword(menuTilemap+1024),x
    inx
    sta a:.loword(menuTilemap+1024),x
    inx
    dey
    bne @fillRow
    rts

; Out: Y = Y / A, remainder in RDMPY (hardware divider).
Menu_Divide:
    sty a:WRDIVL
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldy a:RDDIVL
    rts

; Out: A = slotState (Actor byte 0) of character A minus 1; Z set when the character is
; present. JSL.
Menu_TestCharacterPresent:
    rep #$20
    .a16
    and #$00FF
    xba
    asl a
    tax
    sep #$20
    .a8
    lda f:actors+Actor::slotState,x
    dec a
    rtl

; Out: A = A + 1, wrapping from 3 to 0. JSL.
Menu_NextCharacterIndex:
    inc a
    .a8
    cmp #$03
    bne @done
    lda #$00
@done:
    rtl

; Starts the menu text with six $7F (empty rows).
Menu_ClearTextRows:
    .i16
    ldx #$0000
    .a8
    lda #$06
@endRow:
    xba
    jsr MenuText_EndRow
    xba
    dec a
    bne @endRow
    rts

; Status pictures of characters 0-2.
Status_CharacterDrawers:
    .addr .loword(Status_DrawCharacter0Sprite)
    .addr .loword(Status_DrawCharacter1Sprite)
    .addr .loword(Status_DrawCharacter2Sprite)
