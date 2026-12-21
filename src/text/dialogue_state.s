; text/dialogue_state.s
; C0:0E2A-C0:113F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Ui_ReverseBits, Ui_Init, Dialogue_ResetState, Dialogue_RestoreStream, Title_ClearPartyRam
.export Title_SendMusicVolume, Dialogue_ForceReopen, Dialogue_RequestUpload
.export Dialogue_BindWindowObject, Dialogue_Reset, SpriteWindow_ClearSteps, SpriteWindow_CloseSteps
.export SpriteWindow_OpenSteps, Window_ClearSteps, Window_OpenSteps, Window_CloseSteps
.export Dialogue_CodeHandlers, SpriteWindow_TileExpanders, SpriteWindow_RowVramAddrs
.export SpriteWindow_ClearRowVramAddrs

; Reverses the bit order of A (8-bit) into A, using bitReverseAcc. B preserved.
Ui_ReverseBits:
    xba
    pha
    stz a:.loword(bitReverseAcc)
    .a8
    lda #$08
@nextBit:
    xba
    asl a
    ror a:.loword(bitReverseAcc)
    xba
    dec a
    bne @nextBit
    pla
    xba
    lda a:.loword(bitReverseAcc)
    rts

; Initialises the UI: clears 256 bytes of page $1D from $1D00 + X (X is not set: the count
; is overwritten, see the inline note), sets dialogueTilemapSize low byte = 1, clears
; 7E:9000-A25F, builds windowColours, sets windowTilemapPtr, textLineFullEnds = 1,
; creditsStep = 6 and the window styles' patterns to 0-7. JSL, returns RTL.
Ui_Init:
    php
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$00
    pha
    plb
    lda #$30
    lda #$00                            ; original bug: overwrites the count, so 256 bytes from $1D00+X are cleared
@clearPage:
    stz a:dialogueFlags,x
    inx
    dec a
    bne @clearPage
    lda #$01
    sta a:dialogueTilemapSize
    lda #$7E
    pha
    plb
    ldy #$1260
    ldx #$0000
@clearUiRam:
    stz a:.loword(textGlyphRows),x
    inx
    dey
    bne @clearUiRam
    jsr Window_InitColourTable
    ldx #.loword(windowTilemap)
    stx a:.loword(windowTilemapPtr)
    lda #$01
    sta a:.loword(textLineFullEnds)
    lda #$06
    sta a:.loword(creditsStep)
    ldx #$0008
    lda #$07
@setPattern:
    sta a:.loword(windowPatterns-1),x   ; X = 8 down to 1: windowPatterns 7 .. 0
    dec a
    dex
    bne @setPattern
    plb
    plp
    rtl

; Builds windowColours: for each of the 8 styles the colour at Pal_WindowColourSets + 2 +
; 6 * Window_StyleColoursA[style].
Window_InitColourTable:
    .a8
    lda #$08
    sta a:.loword(uiLoopCount)
    .i16
    ldx #$0000
    ldy #$0000
@nextStyle:
    phx
    lda #$00
    xba
    lda f:Window_StyleColoursA,x
    asl a
    sta a:.loword(mulPartial)
    asl a
    clc
    adc a:.loword(mulPartial)
    tax
    rep #$20
    .a16
    lda f:Pal_WindowColourSets+2,x
    sta a:.loword(windowColours),y
    plx
    sep #$20
    .a8
    iny
    iny
    inx
    dec a:.loword(uiLoopCount)
    bne @nextStyle
    rts

; Resets the print state: cursor to the window origin, first text tile $122, all step
; counters, swTileFlags, dialogueCode and the line counters to 0, clears dialogueSingleLine
; bit 0. JSL, returns RTL; A, P and DB preserved, X is not (left $0122).
Dialogue_ResetState:
    pha
    phb
    php
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$7E
    pha
    plb
    lda a:.loword(windowOriginRow)
    sta a:.loword(textCursorRow)
    lda a:.loword(windowOriginColumn)
    sta a:.loword(textCursorColumn)
    ldx #$0122
    stx a:.loword(textNextTile)
    stz a:.loword(windowOpenStep)
    stz a:.loword(printStep)
    stz a:.loword(windowCloseStep)
    stz a:.loword(windowClearStep)
    stz a:.loword(swTileFlags)
    stz a:.loword(choiceStep)
    stz a:.loword(dialogueCode)
    stz a:.loword(textPlaceIndex)
    stz a:.loword(textCharsPlaced)
    stz a:.loword(textLineBuffer)
    lda f:dialogueSingleLine
    and #$FE
    sta f:dialogueSingleLine
    plp
    plb
    pla
    rtl

; Saves textStreamPtr+1 in textSavedStream and windowKind in savedWindowKind, unless the
; gold window is already the current one.
Dialogue_SaveStream:
    lda f:windowKind
    .a8
    cmp #WINDOW_KIND_GOLD
    beq @done
    rep #$20
    .a16
    lda f:textStreamPtr
    inc a
    sta a:.loword(textSavedStream)
    sep #$20
    .a8
    lda f:textStreamPtr+2
    sta a:.loword(textSavedStream+2)
    lda f:windowKind
    sta f:savedWindowKind
@done:
    rts

; If the gold window is current: restores windowKind and the stream saved by
; Dialogue_SaveStream and reloads the geometry and print cursor.
Dialogue_RestoreStream:
    phb
    .a8
    lda #$7E
    pha
    plb
    lda a:.loword(windowKind)
    cmp #WINDOW_KIND_GOLD
    bne @done
    lda a:.loword(savedWindowKind)
    sta f:windowKind
    jsr Window_LoadGeometry
    jsr Print_ResetCursor
    rep #$20
    .a16
    lda a:.loword(textSavedStream)
    sta f:textStreamPtr
    sep #$20
    .a8
    lda a:.loword(textSavedStream+2)
    sta f:textStreamPtr+2
@done:
    plb
    rts

; Control code $5E [close_gold]: if the gold window is open, switches to it (saving the
; stream) and lets the close sequence run on it; otherwise jumps to close step 4.
Dialogue_CodeCloseGold:
    .a8
    lda #TEXT_CODE_CLOSE
    sta a:.loword(dialogueCode)
    lda a:.loword(dialogueWindowFlags)
    and #$01
    bne Dialogue_SwitchToGoldWindow
    lda #$04
    sta a:.loword(windowCloseStep)
    bra Dialogue_GoldCodeDone

; Control code $5D [open_gold]: unless already open, marks the gold window open and switches
; to it, so the open sequence draws it.
Dialogue_CodeOpenGold:
    .a8
    lda #TEXT_CODE_OPEN
    sta a:.loword(dialogueCode)
    lda a:.loword(dialogueWindowFlags)
    and #$01
    bne Dialogue_GoldCodeDone
    lda #$01
    tsb a:.loword(dialogueWindowFlags)

Dialogue_SwitchToGoldWindow:
    jsr Dialogue_SaveStream
    .a8
    lda #WINDOW_KIND_GOLD
    sta f:windowKind

Dialogue_GoldCodeDone:
    rts

; Control code $5F [gold]: switches to the gold window (saving the stream), builds the gold
; string, loads the geometry and print cursor and prints it (dialogueCode = $53);
; sets dialogueFlags bit 2 and clears bit 6.
Dialogue_CodeGold:
    jsr Dialogue_SaveStream
    .a8
    lda #WINDOW_KIND_GOLD
    sta a:.loword(windowKind)
    jsr Text_BuildGoldString
    jsr Window_LoadGeometry
    jsr Print_ResetCursor
    lda #TEXT_CODE_PRINT
    sta a:.loword(dialogueCode)
    lda f:dialogueFlags
    ora #DIALOGUE_GOLD_PENDING
    and #$FF ^ DIALOGUE_PAGE_CLEAR
    sta f:dialogueFlags
    rts

; Clears the direct page, the three character records (actors 0-2) and characterNames,
; then stores 1 in z:$D9 (controllerCharMask when D = 0: controller 1 has character 0)
; and in actor 0's slotState. DB saved.
Title_ClearPartyRam:
    .i16
    ldx #$0000
@clearDirectPage:
    stz z:$00,x
    inx
    cpx #$0100
    bne @clearDirectPage
    phb
    .a8
    lda #$7E
    pha
    plb
    ldx #$0600
@clearCharacters:
    stz a:.loword(actors-1),x
    dex
    bne @clearCharacters
    ldx #$0080
@clearNames:
    stz a:.loword(characterNames-1),x
    dex
    bne @clearNames
    lda #$01
    sta z:$D9
    sta a:.loword(actors+Actor::slotState)
    plb
    rts

; Sends sound command $80 (music volume) with operand $20. A 16-bit.
Title_SendMusicVolume:
    .a16
    lda #$2080
    sta f:soundCommand
    jsl Sound_Command
    rts

; Restarts the window: resets the print state, window kind 0, stores dialogueCode = [open], and
; clears the window (Dialogue_Reset, whose Dialogue_ResetState zeroes dialogueCode again: it is 0 on return).
Dialogue_ForceReopen:
    phb
    .a8
    lda #$7E
    pha
    plb
    jsl Dialogue_ResetState
    lda #WINDOW_KIND_DIALOGUE
    sta a:.loword(windowKind)
    lda #TEXT_CODE_OPEN
    sta a:.loword(dialogueCode)
    jsl Dialogue_Reset
    plb
    rts

; Requests VRAM uploads: A = dialogueRequests bits. Always logged in dialogueRequestLog;
; set in dialogueRequests unless the one-line window is current in a normal BG mode with
; the gold window closed. A 8-bit; DB saved.
Dialogue_RequestUpload:
    phb
    xba
    .a8
    lda #$00
    pha
    plb
    xba
    pha
    tsb a:dialogueRequestLog
    pla
    xba
    lda a:dialogueBgMode
    cmp #$07
    beq @setRequest
    lda f:dialogueWindowFlags
    bit #$01
    bne @setRequest
    lda f:windowKind
    cmp #WINDOW_KIND_SINGLE_LINE
    beq @done
@setRequest:
    xba
    tsb a:dialogueRequests
@done:
    plb
    rts

; Takes the current set-up object (setupCurObject) as the sprite window object: clears its
; byte 0, stores it in windowObjectPtr (setupCurPieces in windowObjectSprites) and
; initialises its fields. DB = $7E, X 16-bit.
Dialogue_BindWindowObject:
    sep #$20
    .a8
    ldx a:setupCurObject
    stz a:Actor::slotState,x
    rep #$20
    .a16
    txa
    sta f:windowObjectPtr
    lda a:setupCurPieces
    sta f:windowObjectSprites
    lda #$07FF
    sta a:Actor::screenY,x
    lda #$0068
    sta a:SetupObject::mapX,x
    stz a:SetupObject::mapY,x
    lda #$017A
    sta a:SetupObject::animScript,x
    stz a:SetupObject::animPos,x
    lda #$0001
    sta a:SetupObject::animDelay,x
    sep #$20
    .a8
    sta a:Actor::layerFlags,x
    lda #$CA
    sta a:SetupObject::framePtr+2,x
    rts

; Clears the window: dialogueRequests/Flags/RequestLog = 0 (the LDA #0 comes before the PHP / SEP, so A
; must be 8-bit on entry), windowTilemap cleared ($536 bytes), tilemap upload requested ($44), gold window
; closed, Dialogue_ResetState. JSL, returns RTL; P and DB preserved, A = 0, X clobbered.
Dialogue_Reset:
    .a8
    lda #$00
    sta f:dialogueRequests
    sta f:dialogueFlags
    sta f:dialogueRequestLog
    php
    sep #$20
    rep #$10
    .i16
    phb
    lda #$7E
    pha
    plb
    ldx #$0536
@clearTilemap:
    stz a:.loword(windowTilemap-1),x
    dex
    bne @clearTilemap
    lda f:dialogueRequests
    ora #DIALOGUE_REQ_TILEMAP|DIALOGUE_REQ_UPLOAD
    sta f:dialogueRequests
    stz a:.loword(dialogueWindowFlags)
    jsl Dialogue_ResetState
    plb
    plp
    rtl

SpriteWindow_ClearSteps:
    .addr .loword(SpriteWindow_OpenStart)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(Window_FinishClear)

SpriteWindow_CloseSteps:
    .addr .loword(SpriteWindow_Close)
    .addr .loword(Window_CloseFinish)

SpriteWindow_OpenSteps:
    .addr .loword(SpriteWindow_OpenStart)
    .addr .loword(SpriteWindow_DrawEdgeRow)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(SpriteWindow_DrawEdgeRow)
    .addr .loword(SpriteWindow_DrawEdgeRow)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(SpriteWindow_DrawEdgeRow)
    .addr .loword(Window_AdvanceOpenStep)
    .addr .loword(Window_OpenFinish)

Window_ClearSteps:
    .addr .loword(Window_ClearFromOrigin)
    .addr .loword(Window_ClearFromCursor)
    .addr .loword(Window_FinishClear)

Window_OpenSteps:
    .addr .loword(Window_OpenStart)
    .addr .loword(Window_OpenDrawSeed)
    .addr .loword(Window_OpenWiden)
    .addr .loword(Window_OpenDrawEdges)
    .addr .loword(Window_OpenGrowHeight)
    .addr .loword(Window_OpenFinish)

Window_CloseSteps:
    .addr .loword(Window_CloseCollapseRows)
    .addr .loword(Window_CloseDrawBar)
    .addr .loword(Window_CloseShrinkBar)
    .addr .loword(Window_CloseClearCenter)
    .addr .loword(Window_CloseFinish)

Dialogue_CodeHandlers:
    .addr .loword(Dialogue_CodeOpen)
    .addr .loword(Dialogue_CodeClose)
    .addr .loword(Dialogue_CodeClear)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_ChoiceStep)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodeOpenGold)
    .addr .loword(Dialogue_CodeCloseGold)
    .addr .loword(Dialogue_CodeGold)

SpriteWindow_TileExpanders:
    .addr .loword(SpriteWindow_ExpandTilePlain)
    .addr .loword(SpriteWindow_ExpandTileHFlip)
    .addr .loword(SpriteWindow_ExpandTileVFlip)
    .addr .loword(SpriteWindow_ExpandTileHVFlip)

SpriteWindow_RowVramAddrs:
    .word $6480, $6580, $6680, $6780, $6880, $6980, $6A80, $6B80

SpriteWindow_ClearRowVramAddrs:
    .word $6580, $6680, $6980, $6A80

; Control code $53 (printing): if the page must be cleared first (dialogueFlags bit 6)
; switches to [clear]; otherwise runs one Print_Steps step (printStep).
Dialogue_CodePrint:
    lda f:dialogueFlags
    .a8
    and #DIALOGUE_PAGE_CLEAR
    beq @runStep
    lda f:dialogueFlags
    and #$FF ^ DIALOGUE_PAGE_CLEAR
    sta f:dialogueFlags
    lda #TEXT_CODE_CLEAR
    sta a:.loword(dialogueCode)
    bra @done
@runStep:
    lda #$00
    xba
    lda a:.loword(printStep)
    asl a
    tax
    jsr (.loword(Print_Steps),x)
@done:
    rts
