; menu/file_slots.s
; C7:5979-C7:5FFD
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export FileMenu_DrawSlotList, MenuText_PutColumn, MenuText_PutSavedHp, MenuText_PutThreeDigits
.export MenuText_PutSavedLevelValue, MenuText_PutNumber, Save_CountSavedFlags, Save_GetSavedMp
.export Save_GetSavedMpMax, Save_CheckAllSlots, Save_ComputeChecksum, Save_GetListSlotOffset
.export Menu_FormatNumber, MenuText_RenderFar, MenuText_Render, Menu_SelectActiveController
.export Menu_LoadCharacterSprites, SaveConfirm_DrawCharacterSprites, Menu_DrawCharacter0Sprite
.export Menu_DrawCharacter1Sprite, Status_DrawCharacter0Sprite, Status_DrawCharacter1Sprite
.export Status_DrawCharacter2Sprite, Menu_DrawCharacter2Sprite, FileMenu_StartOrContinue
.export SaveConfirm_FieldBuilders, SaveConfirm_FieldVramAddresses, SaveConfirm_FieldSizes
.export Menu_SpriteTiles

; Draws the four save slots of the file screens (called by Menu_DrawScreen): per slot the
; level, the name of character 0 (or the empty-slot word), HP, the location and the save
; count, as two renders of two text rows (FileMenu_RenderSlotRows). Clears menuFlags bit 1. JSL.
FileMenu_DrawSlotList:
    .a8
    lda #$00
    sta a:.loword(listedFileSlot)
    jsr Save_CheckAllSlots
    lda a:.loword(saveSlotStatus)
    sta a:.loword(saveSlotBits)
@nextSlot:
    stz a:.loword(choiceCount)
    jsr FileMenu_PutSlotLevel
    jsr FileMenu_PutSlotName
    jsr MenuText_EndRow
    jsr MenuText_PutTwoSpaces
    jsr MenuText_PutSpace
    stz a:.loword(savedCharIndex)
    jsr MenuText_PutSavedHp
    .i16
    ldy #$0000
    sty a:.loword(textRowVramStep)
    jsr FileMenu_RenderSlotRows
    ldx #$0000
    lda #$05
    jsr MenuText_PutColumn
    jsr FileMenu_PutLocation
    jsr MenuText_EndRow
    lda #$03
    jsr MenuText_PutColumn
    jsr MenuText_PutSpace
    jsr FileMenu_PutSaveCount
    ldy #$02A0
    sty a:.loword(textRowVramStep)
    jsr FileMenu_RenderSlotRows
    lsr a:.loword(saveSlotBits)
    lsr a:.loword(saveSlotBits)
    inc a:.loword(listedFileSlot)
    lda #SAVE_SLOT_COUNT
    cmp a:.loword(listedFileSlot)
    bne @nextSlot
    lda #MENU_UPLOAD_TILEMAP
    trb a:.loword(menuFlags)
    rtl

; Appends the column code $5C with column A * 2 at X.
MenuText_PutColumn:
    asl a
    sta a:.loword(menuTextBuffer+1),x
    .a8
    lda #$5C
    sta a:.loword(menuTextBuffer),x
    inx
    inx
    rts

; For a usable slot: appends the level mark and the level of character 0.
FileMenu_PutSlotLevel:
    .i16
    ldx #$0000
    lda a:.loword(saveSlotBits)
    .a8
    and #$03
    cmp #$03
    beq @done
    jsr FileMenu_PutLevelMark
@done:
    rts

; For a usable slot: saved HP, "/", saved max HP of character savedCharIndex (3 digits
; each).
MenuText_PutSavedHp:
    lda a:.loword(saveSlotBits)
    .a8
    and #$03
    cmp #$03
    beq @done
    jsr Save_GetSavedHp
    jsr Menu_FormatNumber
    jsr MenuText_PutThreeDigits
    lda #$C1
    sta a:.loword(menuTextBuffer),x
    inx
    jsr Save_GetSavedHpMax
    jsr Menu_FormatNumber
    jsr MenuText_PutThreeDigits
@done:
    rts

; Appends the hundreds digit (space when 0) and then the last two digits of the number
; formatted by Menu_FormatNumber.
MenuText_PutThreeDigits:
    lda a:.loword(numberDigits+8)
    bne @putHundreds
    .a8
    lda #$80
    sta a:.loword(menuTextBuffer),x
    bra @putRest
@putHundreds:
    sta a:.loword(menuTextBuffer),x
@putRest:
    inx
    jsr MenuText_PutTwoDigits
    rts

; For a usable slot: appends the location (SaveConfirm_PutLocation).
FileMenu_PutLocation:
    lda a:.loword(saveSlotBits)
    .a8
    and #$03
    cmp #$03
    beq FileMenu_PutLocationDone

; Appends a space and the location name of slot fileListSlot: index = event flag $FD * 16 +
; flag $FE (from the packed flags), name string through the word table at CA:0B82.
SaveConfirm_PutLocation:
    phx
    rep #$20
    .a16
    jsr Save_GetListSlotOffset
    sep #$20
    .a8
    lda #$00
    xba
    lda f:SRAM_SLOTS+SaveSlot::packedFlags+$7E,x
    and #$0F
    asl a
    asl a
    asl a
    asl a
    sta a:.loword(locationIdHigh)
    lda f:SRAM_SLOTS+SaveSlot::packedFlags+$7F,x
    and #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc a:.loword(locationIdHigh)
    asl a
    tay
    plx
    phb
    lda #$CA
    pha
    plb
    rep #$20
    .a16
    lda a:EventScripts_High+2946,y
    tay
    sep #$20
    .a8
    lda #$80
    sta f:menuTextBuffer,x
    inx
@copyName:
    lda a:$0000,y
    beq @restoreBank
    sta f:menuTextBuffer,x
    inx
    iny
    bra @copyName
@restoreBank:
    plb

; Shared return.
FileMenu_PutLocationDone:
    rts

; Summary field: X = 0, then FileMenu_PutSaveCount.
SaveConfirm_PutSaveCount:
    .i16
    ldx #$0000

; For a usable slot: a space and the slot's saveCount (2 digits).
FileMenu_PutSaveCount:
    lda a:.loword(saveSlotBits)
    .a8
    and #$03
    cmp #$03
    beq @done
    phx
    rep #$20
    .a16
    jsr Save_GetListSlotOffset
    lda f:SRAM_SLOTS+SaveSlot::saveCount,x
    and #$007F
    tay
    sep #$20
    .a8
    plx
    jsr MenuText_PutSpace
    jsr MenuText_PutNumber
@done:
    rts

; Column 5 and the saved name of character 0, or the 5-byte empty-slot word at
; Menu_EmptySlotWord.
FileMenu_PutSlotName:
    .a8
    lda #$05
    jsr MenuText_PutColumn
    lda a:.loword(saveSlotBits)
    and #$03
    cmp #$03
    bne @name
    txy
    .i16
    ldx #$0000
    lda #$05
@emptyWord:
    xba
    lda f:Menu_EmptySlotWord,x
    sta a:.loword(menuTextBuffer),y
    iny
    inx
    xba
    dec a
    bne @emptyWord
    tyx
    bra @done
@name:
    rep #$20
    .a16
    phx
    jsr Save_GetListSlotOffset
    sep #$20
    .a8
    ply
    lda #$0C
@copyName:
    xba
    lda f:SRAM_SLOTS+SaveSlot::gameState,x
    beq @nameEnd
    sta a:.loword(menuTextBuffer),y
    inx
    iny
    xba
    dec a
    bne @copyName
@nameEnd:
    tyx
@done:
    rts

; Appends a space and the level mark, then (falling into MenuText_PutSavedLevelValue) the
; level of character 0 (savedCharIndex = 0).
FileMenu_PutLevelMark:
    jsr MenuText_PutSpace
    .a8
    lda #$A6
    sta a:.loword(menuTextBuffer),x
    stz a:.loword(savedCharIndex)

; Steps over one byte, then appends the 2-digit saved level of character savedCharIndex
; (falls into MenuText_PutNumber).
MenuText_PutSavedLevelValue:
    inx
    jsr Save_GetSavedLevel

; Appends the number Y as two digits (Menu_FormatNumber, then falls into
; MenuText_PutTwoDigits).
MenuText_PutNumber:
    jsr Menu_FormatNumber

; Appends the tens digit (space when 0) and the units digit formatted by Menu_FormatNumber.
MenuText_PutTwoDigits:
    lda a:.loword(numberDigits+9)
    bne @putTens
    .a8
    lda #$80
    sta a:.loword(menuTextBuffer),x
    bra @putUnits
@putTens:
    sta a:.loword(menuTextBuffer),x
@putUnits:
    inx
    lda a:.loword(numberDigits+10)
    sta a:.loword(menuTextBuffer),x
    inx
    rts

; Out: Y = number of event flags $90-$97 equal to 1 in slot fileListSlot
; (Save_CountSlotFlags). X preserved.
Save_CountSavedFlags:
    rep #$20
    .a16
    phx
    jsr Save_GetListSlotOffset
    sep #$20
    .a8
    jsl Save_CountSlotFlags
    plx
    rts

; Out: Y = saved level + 1 of character savedCharIndex of slot fileListSlot. X preserved.
Save_GetSavedLevel:
    rep #$20
    .a16
    phx
    jsr Save_GetListSlotOffset
    stx a:.loword(savedSlotOffset)
    lda a:.loword(savedCharIndex)
    and #$00FF
    xba
    lsr a
    clc
    adc a:.loword(savedSlotOffset)
    tax
    lda f:SRAM_SLOTS+SaveSlot::character0+Actor::level-$180,x
    inc a
    and #$00FF
    plx
    tay
    sep #$20
    .a8
    rts

; Out: Y = saved HP of character savedCharIndex of slot fileListSlot. X preserved.
Save_GetSavedHp:
    rep #$20
    .a16
    phx
    jsr Save_GetListSlotOffset
    stx a:.loword(savedSlotOffset)
    lda a:.loword(savedCharIndex)
    and #$00FF
    xba
    lsr a
    clc
    adc a:.loword(savedSlotOffset)
    tax
    lda f:SRAM_SLOTS+SaveSlot::character0+Actor::hp-$180,x
    plx
    tay
    sep #$20
    .a8
    rts

; Out: Y = saved max HP of character savedCharIndex of slot fileListSlot. X preserved.
Save_GetSavedHpMax:
    rep #$20
    .a16
    phx
    jsr Save_GetListSlotOffset
    stx a:.loword(savedSlotOffset)
    lda a:.loword(savedCharIndex)
    and #$00FF
    xba
    lsr a
    clc
    adc a:.loword(savedSlotOffset)
    tax
    lda f:SRAM_SLOTS+SaveSlot::character0+Actor::hpMax-$180,x
    plx
    tay
    sep #$20
    .a8
    rts

; Out: Y = saved MP of character savedCharIndex of slot fileListSlot. X preserved.
Save_GetSavedMp:
    rep #$20
    .a16
    phx
    jsr Save_GetListSlotOffset
    stx a:.loword(savedSlotOffset)
    lda a:.loword(savedCharIndex)
    and #$00FF
    xba
    lsr a
    clc
    adc a:.loword(savedSlotOffset)
    tax
    lda f:SRAM_SLOTS+SaveSlot::character0+Actor::mp-$180,x
    and #$00FF
    plx
    tay
    sep #$20
    .a8
    rts

; Out: Y = saved max MP of character savedCharIndex of slot fileListSlot. X preserved.
Save_GetSavedMpMax:
    rep #$20
    .a16
    phx
    jsr Save_GetListSlotOffset
    stx a:.loword(savedSlotOffset)
    lda a:.loword(savedCharIndex)
    and #$00FF
    xba
    lsr a
    clc
    adc a:.loword(savedSlotOffset)
    tax
    lda f:SRAM_SLOTS+SaveSlot::character0+Actor::mpMax-$180,x
    and #$00FF
    plx
    tay
    sep #$20
    .a8
    rts

; Checks the four save slots: markers, comparison of the two copies, checksums. Out:
; saveSlotStatus (2 bits per slot: bit 0 primary bad, bit 1 backup bad).
Save_CheckAllSlots:
    stz a:.loword(saveSlotStatus)
    stz a:.loword(saveSlotBits)
    jsr Save_CheckMarkers
    jsr Save_CompareCopies
    jsr Save_CheckChecksums
    rts

; Shifts one bit per copy (primary, backup of slots 0-3) into saveSlotBits: 1 = marker bad.
Save_CheckMarkers:
    .a8
    lda #SAVE_SLOT_COUNT
    sta a:.loword(uiLoopCount)
    .i16
    ldx #$0000
@nextSlot:
    phx
    phx
    jsr Save_CheckMarker
    rep #$20
    .a16
    pla
    clc
    adc #SAVE_BACKUP_OFFSET
    tax
    sep #$20
    .a8
    jsr Save_CheckMarker
    rep #$20
    .a16
    pla
    clc
    adc #SAVE_SLOT_SIZE
    tax
    sep #$20
    .a8
    dec a:.loword(uiLoopCount)
    bne @nextSlot
    rts

; Shifts 1 into saveSlotBits when the copy at X lacks the head or tail marker, else 0.
Save_CheckMarker:
    lda f:SRAM_SLOTS+SaveSlot::headMarker,x
    .a8
    cmp #SAVE_HEAD_MARKER
    bne @bad
    lda f:SRAM_SLOTS+SaveSlot::tailMarker,x
    cmp #SAVE_TAIL_MARKER
    beq @good
@bad:
    sec
    ror a:.loword(saveSlotBits)
    bra @done
@good:
    clc
    ror a:.loword(saveSlotBits)
@done:
    rts

; Runs Save_CheckSlotChecksums for the four slots.
Save_CheckChecksums:
    .i16
    ldx #$0000
    .a8
    lda #SAVE_SLOT_COUNT
    sta a:.loword(uiLoopCount)
@nextSlot:
    phx
    jsr Save_CheckSlotChecksums
    rep #$20
    .a16
    pla
    clc
    adc #SAVE_SLOT_SIZE
    tax
    sep #$20
    .a8
    dec a:.loword(uiLoopCount)
    bne @nextSlot
    rts

; For both copies of the slot at X: shifts 1 into saveSlotStatus when its marker is bad or its
; checksum differs, else 0.
Save_CheckSlotChecksums:
    .a8
    lda #$02
@nextCopy:
    pha
    ror a:.loword(saveSlotBits)
    bcs @bad
    jsr Save_ComputeChecksum
    lda a:.loword(saveChecksum)
    cmp f:SRAM_SLOTS+SaveSlot::checksum,x
    bne @bad
    lda a:.loword(saveChecksum+1)
    cmp f:SRAM_SLOTS+SaveSlot::checksum+1,x
    bne @bad
    clc
    bra @good
@bad:
    sec
    ror a:.loword(saveSlotStatus)
    bra @nextBackup
@good:
    clc
    ror a:.loword(saveSlotStatus)
@nextBackup:
    rep #$20
    .a16
    txa
    clc
    adc #SAVE_BACKUP_OFFSET
    tax
    sep #$20
    .a8
    pla
    dec a
    bne @nextCopy
    rts

; Compares the two copies of each slot byte by byte up to the tail marker and shifts two bits
; per slot into saveSlotStatus (these are shifted out again by Save_CheckChecksums).
; Runs with DB = $30 (SRAM) and restores DB; saveSlotBits is preserved.
Save_CompareCopies:
    lda a:.loword(saveSlotBits)
    pha
    phb
    .a8
    lda #$30
    pha
    plb
    .i16
    ldx #$0000
    lda #SAVE_SLOT_COUNT
    sta f:uiLoopCount
@nextSlot:
    phx
    lda f:saveSlotBits
    ror a
    bcs @primaryBad
    ror a
    sta f:saveSlotBits
    bcs @bad
    ldy #SaveSlot::tailMarker
@compare:
    lda a:.loword(SRAM_SLOTS),x
    cmp a:.loword(SRAM_SLOTS_BACKUP),x
    bne @bad
    inx
    dey
    bne @compare
    lda f:saveSlotStatus
    ror a
    ror a
    sta f:saveSlotStatus
    bra @next
@primaryBad:
    ror a
    sta f:saveSlotBits
@bad:
    lda f:saveSlotStatus
    sec
    ror a
    sec
    ror a
    sta f:saveSlotStatus
@next:
    rep #$20
    .a16
    pla
    clc
    adc #SAVE_SLOT_SIZE
    tax
    sep #$20
    .a8
    lda f:uiLoopCount
    dec a
    sta f:uiLoopCount
    bne @nextSlot
    plb
    pla
    sta a:.loword(saveSlotBits)
    rts

; Out: saveChecksum = 16-bit sum of the SAVE_CHECKSUM_BYTES bytes from gameState of the slot at
; X. X preserved; checksumBytesLeft clobbered.
Save_ComputeChecksum:
    phx
    rep #$20
    .a16
    lda #SAVE_CHECKSUM_BYTES
    sta a:.loword(checksumBytesLeft)
    stz a:.loword(saveChecksum)
@add:
    lda f:SRAM_SLOTS+SaveSlot::gameState,x
    and #$00FF
    clc
    adc a:.loword(saveChecksum)
    sta a:.loword(saveChecksum)
    inx
    dec a:.loword(checksumBytesLeft)
    bne @add
    sep #$20
    .a8
    plx
    rts

; Out: X = offset of slot fileListSlot, + SAVE_BACKUP_OFFSET when saveSlotBits bit 0 is set.
; Entered with A 16-bit.
Save_GetListSlotOffset:
    lda a:.loword(fileListSlot)
    .a16
    and #$00FF
    xba
    asl a
    asl a
    tax
    lda a:.loword(saveSlotBits)
    lsr a
    bcc @done
    txa
    clc
    adc #SAVE_BACKUP_OFFSET
    tax
@done:
    rts

; Formats Y (0-65535) as decimal digit characters ($B5 + digit) into numberDigits + 6-10,
; leading positions 0; Y = 0 gives a single "0". Uses the hardware divider (DB = 0). X preserved,
; Y = 0 on return.
Menu_FormatNumber:
    phx
    .i16
    ldx #$0000
    .a8
    lda #$0D
@clearDigits:
    stz a:.loword(numberDigits),x
    inx
    dec a
    bne @clearDigits
    phb
    lda #$00
    pha
    plb
    cpy #$0000
    beq @zero
    ldx #$000B
    lda #$05
@nextDigit:
    xba
    sty a:WRDIVL
    lda #$0A
    sta a:WRDIVB
    dex
    lda #$B5
    cpy #$0000
    beq @done
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    clc
    adc a:RDMPYL
    sta f:numberDigits,x
    ldy a:RDDIVL
    xba
    dec a
    bne @nextDigit
    bra @done
@zero:
    lda #$B5
    sta f:numberDigits+10
@done:
    plb
    plx
    rts

; Renders two text rows of the slot being listed (listedFileSlot; the cell is fileListSlot in
; the other file-screen code and windowKind outside the menus) at
; FileMenu_SlotVramAddresses[slot] + textRowVramStep; leaves textRowVramStep = $1C0.
; In: X = end of the text.
FileMenu_RenderSlotRows:
    rep #$20
    .a16
    phx
    lda a:.loword(listedFileSlot)
    and #$00FF
    asl a
    tax
    lda f:FileMenu_SlotVramAddresses,x
    clc
    adc a:.loword(textRowVramStep)
    sta a:.loword(textVramAddr)
    sep #$20
    .a8
    .i16
    ldx #$0380
    stx a:.loword(uiDmaSize)
    ldx #$01C0
    stx a:.loword(textRowVramStep)
    lda #$02
    sta a:.loword(renderRowsLeft)
    plx
    jsr MenuText_Render
    rts

; Far wrapper of MenuText_Render (Menu_DrawCharacterName). JSL.
MenuText_RenderFar:
    jsr MenuText_Render
    rtl

; Terminates the menu text at X with 0 and renders renderRowsLeft rows of it: points textStreamPtr
; at menuTextBuffer, clears menuModeFlags bit 0 and dialogueFlags, and per row runs
; Menu_RenderTextLine, waits for vblank and uploads the tiles to textVramAddr (advanced by
; textRowVramStep).
MenuText_Render:
    stz a:.loword(menuTextBuffer),x
    .a8
    lda #$7E
    sta f:textStreamPtr+2
    rep #$20
    .a16
    lda #.loword(menuTextBuffer)
    sta f:textStreamPtr
    sep #$20
    .a8
    stz a:.loword(textLineUnused)
    lda #MENU_TEXT_ENDED
    trb a:.loword(menuModeFlags)
    lda #$00
    sta f:dialogueFlags
@nextRow:
    jsl Menu_RenderTextLineFar
    jsl Ui_WaitForVblankFar
    jsl Menu_UploadTilesFar
    rep #$20
    .a16
    lda a:.loword(textVramAddr)
    clc
    adc a:.loword(textRowVramStep)
    sta a:.loword(textVramAddr)
    sep #$20
    .a8
    dec a:.loword(renderRowsLeft)
    bne @nextRow
    rts

; Picks the first controller (0-2) whose controllerCharMask has bit 7 set (0 if none) as
; menuCharacterController and menuController.
Menu_SelectActiveController:
    .i16
    ldx #$0000
@findController:
    .a8
    lda #$80
    and f:controllerCharMask,x
    bne @store
    inx
    cpx #$0003
    bne @findController
    ldx #$0000
@store:
    txa
    sta a:.loword(menuCharacterController)
    sta f:menuController
    rts

; Loads the menu sprite graphics: the first $100 bytes of each of Gfx_ObjTiles_ShadowX1, ShadowX2 and ShadowX3 to VRAM
; $4300 on; on the status screen also Gfx_StatusFlagSprites ($200 bytes, on at VRAM $4480 =
; sprite tiles $48-$57) and the 64 colours of Pal_StatusFlagSprites to CGRAM $C0; then 3 palettes to CGRAM $90: colour 0 gets junk ($C8C8,
; then $0202 and $0101; transparent anyway), colours 1-15 come from Pal_Sprites+$F00 on
; (DB = $C8 for that copy).
Menu_LoadCharacterSprites:
    rep #$20
    .a16
    lda #$4300
    sta f:VMADDL
    sep #$20
    .a8
    .i16
    ldx #.loword(Gfx_ObjTiles_ShadowX1)
    stx a:.loword(uiDmaSource)
    ldx #$0100
    stx a:.loword(uiDmaSize)
    lda #^Gfx_ObjTiles_ShadowX1
    jsl Menu_DmaVramFar
    ldx #.loword(Gfx_ObjTiles_ShadowX2)
    stx a:.loword(uiDmaSource)
    lda #^Gfx_ObjTiles_ShadowX2
    jsl Menu_DmaVramFar
    ldx #.loword(Gfx_ObjTiles_ShadowX3)
    stx a:.loword(uiDmaSource)
    lda #^Gfx_ObjTiles_ShadowX3
    jsl Menu_DmaVramFar
    lda a:.loword(menuState)
    cmp #MENU_STATE_STATUS
    bne @loadPalettes
    ldx #$0200
    stx a:.loword(uiDmaSize)
    ldx #.loword(Gfx_StatusFlagSprites)
    stx a:.loword(uiDmaSource)
    lda #^Gfx_StatusFlagSprites
    jsl Menu_DmaVramFar
    lda #$C0
    sta f:CGADD
    ldy #$0080
    ldx #$0000
@copyStatusColour:
    lda f:Pal_StatusFlagSprites,x
    sta f:CGDATA
    inx
    dey
    bne @copyStatusColour
@loadPalettes:
    lda #$03
    sta a:.loword(uiLoopCount)
    lda #$90
    sta f:CGADD
    ldx #$0F00
    phb
    lda #$C8
    pha
    plb
@nextPalette:
    ldy #$001E
    sta f:CGDATA
    sta f:CGDATA
@copyColour:
    lda a:Pal_Sprites,x
    sta f:CGDATA
    inx
    dey
    bne @copyColour
    lda f:uiLoopCount
    dec a
    sta f:uiLoopCount
    bne @nextPalette
    plb
    rts

; For a usable slot: draws the pictures of the saved characters that are present
; (SaveSlot::actorHead0 byte 0 = 1): sprite pictures 4, 5, 6.
SaveConfirm_DrawCharacterSprites:
    lda a:.loword(saveSlotBits)
    .a8
    and #$03
    eor #$03
    beq @done
    rep #$20
    .a16
    jsr Save_GetListSlotOffset
    sep #$20
    .a8
    lda f:SRAM_SLOTS+SaveSlot::actorHead0,x
    phx
    dec a
    bne @checkCharacter1
    jsr SaveConfirm_DrawCharacter0Sprite
@checkCharacter1:
    plx
    lda f:SRAM_SLOTS+SaveSlot::actorHead1,x
    phx
    dec a
    bne @checkCharacter2
    jsr SaveConfirm_DrawCharacter1Sprite
@checkCharacter2:
    plx
    lda f:SRAM_SLOTS+SaveSlot::actorHead2,x
    dec a
    bne @done
    jsr SaveConfirm_DrawCharacter2Sprite
@done:
    rts

; Draws sprite picture 0 (character 0, naming screen and action grid).
Menu_DrawCharacter0Sprite:
    .a8
    lda #$00
    bra Menu_DrawCharacterSprite

; Draws sprite picture 1 (character 1, naming screen and action grid).
Menu_DrawCharacter1Sprite:
    .a8
    lda #$01
    bra Menu_DrawCharacterSprite

; Draws sprite picture 8 (character 0, status screen).
Status_DrawCharacter0Sprite:
    .a8
    lda #$08
    bra Menu_DrawCharacterSprite

; Draws sprite picture 9 (character 1, status screen).
Status_DrawCharacter1Sprite:
    .a8
    lda #$09
    bra Menu_DrawCharacterSprite

; Draws sprite picture 4 (character 0, save confirmation).
SaveConfirm_DrawCharacter0Sprite:
    .a8
    lda #$04
    bra Menu_DrawCharacterSprite

; Draws sprite picture 5 (character 1, save confirmation).
SaveConfirm_DrawCharacter1Sprite:
    .a8
    lda #$05

; Draws sprite picture A as a 16x32 block (Menu_LocateCharacterSprite, Menu_PutSprite16x32).
Menu_DrawCharacterSprite:
    jsr Menu_LocateCharacterSprite
    bra Menu_PutSprite16x32

; Draws sprite picture 10 (character 2, status screen).
Status_DrawCharacter2Sprite:
    .a8
    lda #$0A
    bra Menu_DrawWideCharacterSprite

; Draws sprite picture 2 (character 2, naming screen and action grid).
Menu_DrawCharacter2Sprite:
    .a8
    lda #$02
    bra Menu_DrawWideCharacterSprite

; Draws sprite picture 6 (character 2, save confirmation).
SaveConfirm_DrawCharacter2Sprite:
    .a8
    lda #$06

; Draws sprite picture A as two 16x32 columns with the tile list at Menu_SpriteTiles+$20,
; then hides four of its 8x8 sprites (y = $F8).
Menu_DrawWideCharacterSprite:
    jsr Menu_LocateCharacterSprite
    lda a:.loword(menuSpriteRow)
    pha
    .i16
    ldx #.loword(Menu_SpriteTiles+$20)
    jsr Menu_PutSprite16x32
    pla
    sta a:.loword(menuSpriteRow)
    inc a:.loword(menuSpriteColumn)
    jsr Menu_PutSprite16x32
    .a8
    lda #$F8
    sta a:.loword(menuOam+OamBuffer::entries+$68+OamEntry::posY)
    sta a:.loword(menuOam+OamBuffer::entries+$6C+OamEntry::posY)
    sta a:.loword(menuOam+OamBuffer::entries+$88+OamEntry::posY)
    sta a:.loword(menuOam+OamBuffer::entries+$8C+OamEntry::posY)
    rts

; Puts a 16x32 sprite (two Menu_PutSprite16x16 blocks, one under the other) at column
; menuSpriteColumn, row menuSpriteRow (8-pixel units). In: X = tile list, Y = OAM offset;
; both advanced.
Menu_PutSprite16x32:
    jsr Menu_PutSprite16x16
    inc a:.loword(menuSpriteRow)
    dec a:.loword(menuSpriteColumn)
    jsr Menu_PutSprite16x16
    rts

; Sets up sprite picture A: menuSpriteRow and menuSpriteColumn from
; Menu_SpritePositions[A], X = tile list Menu_SpriteTiles + (A & 3) * 16, Y = OAM offset
; ((A & 3) * 2 + 1) * 16; on the action grid the position follows the selected cell
; (ActionGrid_PlaceCharacterSprite).
Menu_LocateCharacterSprite:
    rep #$20
    .a16
    and #$00FF
    pha
    asl a
    tax
    lda f:Menu_SpritePositions,x
    sta a:.loword(menuSpriteRow)
    pla
    and #$0003
    asl a
    pha
    asl a
    asl a
    asl a
    clc
    adc #.loword(Menu_SpriteTiles)
    tax
    pla
    inc a
    asl a
    asl a
    asl a
    asl a
    tay
    sep #$20
    .a8
    jsr ActionGrid_PlaceCharacterSprite
    rts

; File screen, confirm: new-game state (NewGame_InitState), last slot made valid. menuCursor
; 0 (new game): clears the 256 eventFlags, calls Stub_Party_InitNewGame and goes to the
; naming screen; otherwise goes to the slot list (state 2). Sets menuNextState, menuCursor
; = 0, menuFlags bit 0. The new-game path returns Y = 0, which Menu_RunScreen stores in
; menuArgument at the state change (character 0 is named). JSL (FileMenu_Confirm,
; FileSubmenu_Confirm).
FileMenu_StartOrContinue:
    jsr NewGame_InitState
    lda f:SRAM_LAST_SLOT
    .a8
    cmp #SAVE_SLOT_COUNT
    bcc @checkNewGame
    lda #$00
    sta f:SRAM_LAST_SLOT
@checkNewGame:
    lda #MENU_STATE_FILE_SUBMENU
    xba
    lda a:.loword(menuCursor)
    bne @setNextState
    .i16
    ldx #$0100
    lda #$00
@clearFlags:
    sta a:.loword(eventFlags-1),x
    dex
    bne @clearFlags
    php
    jsl Stub_Party_InitNewGame
    plp
    ldy #$0000
    lda #MENU_STATE_NAMING
    xba
@setNextState:
    xba
    sta a:.loword(menuNextState)
    stz a:.loword(menuCursor)
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
    rtl

; VRAM word address of the text rows of each of the four slots (FileMenu_RenderSlotRows).
FileMenu_SlotVramAddresses:
    .word $6380, $68C0, $6E00, $7340

; Builders of the four save-confirmation summary fields: location, gold, save count, flag count.
SaveConfirm_FieldBuilders:
    .addr .loword(SaveConfirm_PutLocation)
    .addr .loword(SaveConfirm_PutGold)
    .addr .loword(SaveConfirm_PutSaveCount)
    .addr .loword(SaveConfirm_PutFlagCount)

; VRAM word address of each summary field.
SaveConfirm_FieldVramAddresses:
    .word $63A0, $65E0, $67E0, $6920

; Upload size in bytes of each summary field.
SaveConfirm_FieldSizes:
    .word $0240, $0200, $0080, $0040

; Tile/attribute words of the character pictures: 16 bytes (two 16x16 blocks) per picture & 3;
; the second half (C7:5FC7) is used by Menu_DrawWideCharacterSprite.
Menu_SpriteTiles:
    .word $3230, $3231, $3232, $3233, $3234, $3235, $3236, $3237
    .word $3438, $7438, $3439, $7439, $343A, $343B, $343C, $343D
    .word $3640, $3641, $3642, $3643, $3644, $3645, $0644, $0645
    .word $7641, $7640, $7643, $7642, $7645, $7644, $0645, $0644

; Row, column (8-pixel units) of each sprite picture 0-10.
Menu_SpritePositions:
    .byte $02, $12
    .byte $02, $12
    .byte $02, $11
    .byte $00, $00
    .byte $04, $04
    .byte $0A, $04
    .byte $10, $03
    .byte $00, $00
    .byte $04, $02
    .byte $04, $02
    .byte $05, $01
