; text/choice.s
; C0:1A46-C0:1BF7
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Dialogue_ChoiceStep, Ui_PlayConfirmSound, Ui_PlayCursorSound, Ui_PlayCancelSound
.export Window_ClearTile, Window_PutTile

; Control code $5A in the dispatcher (after [choose]): runs one Choice_Steps step (choiceStep).
Dialogue_ChoiceStep:
    .a8
    lda #$00
    xba
    lda a:.loword(choiceStep)
    asl a
    tax
    jsr (.loword(Choice_Steps),x)
    rts

; Choice step 0: finds the controller that triggered the event (the highest of the three
; controllerCharMask bytes with bit 7, controller 0 if none), stores its joypad offset
; (2 * controller) in choicePadOffset, highlights choice 0 and clears menuPollTimer.
Choice_Init:
    .i16
    ldx #$0003
@findTrigger:
    lda z:controllerCharMask-1,x
    .a8
    and #$80
    bne @storePad
    dex
    bne @findTrigger
    inx
@storePad:
    dex
    lda #$00
    xba
    txa
    asl a
    tax
    stx a:.loword(choicePadOffset)
    stz a:.loword(choiceHighlight)
    jsr Choice_ToggleHighlight
    stz a:.loword(menuPollTimer)
    inc a:.loword(choiceStep)
    rts

; Choice step 1: reads the input.
Choice_Wait:
    jsr Choice_ReadInput
    rts

; Choice step 2: sets dialogueRequests bit 7 (the stream continues at choiceSlotPtr), clears
; the input latch (dialogueWindowFlags bit 1), ends the choice and closes the window
; (dialogueCode = [close]).
Choice_Finish:
    phb
    .a8
    lda #$00
    pha
    plb
    lda #DIALOGUE_REQ_CHOICE
    tsb a:dialogueRequests
    plb
    lda #$02
    trb a:.loword(dialogueWindowFlags)
    stz a:.loword(choiceStep)
    stz a:.loword(dialogueCode)
    lda #TEXT_CODE_CLOSE
    sta a:.loword(dialogueCode)
    rts

; Reads the triggering controller's pad (high byte of joypadHeld, once per press, latched in
; dialogueWindowFlags bit 1): exactly B = confirm, Y = cancel, Left / Right = move. Each
; handler is called with the Z flag of its compare and keeps A.
Choice_ReadInput:
    sep #$10
    .i8
    jsl Joypad_PollFar
    rep #$10
    .i16
    ldx a:.loword(choicePadOffset)
    lda z:joypadHeld+1,x
    bne @checkLatch
    .a8
    lda #$02
    trb a:.loword(dialogueWindowFlags)
    bra @done
@checkLatch:
    xba
    lda a:.loword(dialogueWindowFlags)
    bit #$02
    bne @done
    xba
    cmp #$80
    jsr Choice_Confirm
    cmp #$40
    jsr Choice_Cancel
    cmp #$02
    jsr Choice_MoveLeft
    cmp #$01
    jsr Choice_MoveRight
    lda #$02
    tsb a:.loword(dialogueWindowFlags)
@done:
    rts

; Confirm (Z set on entry): choiceSlotPtr += 2 * (choice + 1), stream there, next step,
; confirm sound. A preserved.
Choice_Confirm:
    bne @done
    pha
    rep #$20
    .a16
    lda a:.loword(choiceHighlight)
    and #$00FF
    inc a
    asl a
    clc
    adc a:.loword(choiceSlotPtr)
    sta a:.loword(choiceSlotPtr)
    sta f:textStreamPtr
    sep #$20
    .a8
    inc a:.loword(choiceStep)
    jsr Ui_PlayConfirmSound
    pla
@done:
    rts

; Cancel (Z set on entry): if the slot after [choose] is not two zero bytes, continues there
; and goes to the next step with the cancel sound. A preserved.
Choice_Cancel:
    bne @done
    pha
    ldx a:.loword(choiceSlotPtr)
    phb
    lda a:textStreamPtr+2
    pha
    plb
    lda a:$0000,x
    ora a:$0001,x
    beq @restoreBank
    rep #$20
    .a16
    lda f:choiceSlotPtr
    sta f:textStreamPtr
    sep #$20
    .a8
    lda f:choiceStep
    inc a
    sta f:choiceStep
    jsr Ui_PlayCancelSound
@restoreBank:
    plb
    pla
@done:
    rts

; Left (Z set on entry): highlight the previous choice (wraps).
Choice_MoveLeft:
    bne @done
    pha
    jsr Choice_ToggleHighlight
    lda a:.loword(choiceHighlight)
    dec a
    .a8
    cmp #$FF
    bne @storeHighlight
    lda a:.loword(choiceCount)
    dec a
@storeHighlight:
    sta a:.loword(choiceHighlight)
    tay
    jsr Choice_ToggleHighlight
    pla
@done:
    rts

; Right (Z set on entry): highlight the next choice (wraps).
Choice_MoveRight:
    bne @done
    pha
    jsr Choice_ToggleHighlight
    lda a:.loword(choiceHighlight)
    inc a
    cmp a:.loword(choiceCount)
    bcc @storeHighlight
    .a8
    lda #$00
@storeHighlight:
    sta a:.loword(choiceHighlight)
    tay
    jsr Choice_ToggleHighlight
    pla
@done:
    rts

; Toggles the highlight of choice choiceHighlight: flips bit 3 of the high byte (palette) of the
; windowTilemap entries from its start column (choiceStartColumn) to its end column on both
; tile rows of textLine; requests the tilemap upload ($44); cursor sound.
Choice_ToggleHighlight:
    jsr Ui_PlayCursorSound
    .a8
    lda #$00
    xba
    lda a:.loword(choiceHighlight)
    tax
    lda a:.loword(choiceColumns),x
    sta a:.loword(choiceStartColumn)
    lda a:.loword(choiceColumns+1),x
    sec
    sbc a:.loword(choiceStartColumn)
    tay
    stz a:.loword(choiceStartColumn+1)
    lda a:.loword(textLine)
    rep #$20
    .a16
    xba
    lsr a
    clc
    adc #$0044
    clc
    adc a:.loword(choiceStartColumn)
    adc a:.loword(choiceStartColumn)
    tax
    sep #$20
    .a8
@flipEntry:
    lda a:.loword(windowTilemap+1),x
    eor #$08
    sta a:.loword(windowTilemap+1),x
    lda a:.loword(windowTilemap+65),x
    eor #$08
    sta a:.loword(windowTilemap+65),x
    inx
    inx
    dey
    bne @flipEntry
    lda f:dialogueRequests
    ora #DIALOGUE_REQ_TILEMAP|DIALOGUE_REQ_UPLOAD
    sta f:dialogueRequests
    rts

; Plays UI sound 6 (confirm). A preserved.
Ui_PlayConfirmSound:
    pha
    .a8
    lda #UI_SFX_CONFIRM
    bra Ui_PlaySoundKeepA

; Plays UI sound 4 (cursor). A preserved.
Ui_PlayCursorSound:
    pha
    .a8
    lda #UI_SFX_CURSOR
    bra Ui_PlaySoundKeepA

; Plays UI sound 5 (cancel). A preserved.
Ui_PlayCancelSound:
    pha
    .a8
    lda #UI_SFX_CANCEL

; Plays UI sound A, keeping the A pushed by the caller.
Ui_PlaySoundKeepA:
    jsr Ui_PlaySoundEffect
    pla
    rts

Choice_Steps:
    .addr .loword(Choice_Init)
    .addr .loword(Choice_Wait)
    .addr .loword(Choice_Finish)

; Blanks the cell at (tileRow, tileColumn): Window_PutTile with X = 0.
Window_ClearTile:
    .i16
    ldx #$0000

; Writes tilemap entry X (priority bit $2000 inverted) to windowTilemap at row tileRow
; (1-based), column tileColumn (added as a word: tileColumnHigh must be 0). Out: X = the entry it replaced (priority bit cleared).
; Requests uploads $44. Y and DB preserved.
Window_PutTile:
    phb
    phy
    .a8
    lda #$7E
    pha
    plb
    lda #$00
    xba
    lda a:.loword(tileRow)
    dec a
    rep #$20
    .a16
    asl a
    asl a
    asl a
    asl a
    asl a
    adc a:.loword(tileColumn)
    asl a
    clc
    adc #.loword(windowTilemap)
    tay
    lda a:$0000,y
    pha
    txa
    eor #$2000
    sta a:$0000,y
    pla
    and #$DFFF
    tax
    sep #$20
    .a8
    ply
    plb
    lda #DIALOGUE_REQ_TILEMAP|DIALOGUE_REQ_UPLOAD
    jsr Dialogue_RequestUpload
    rts
