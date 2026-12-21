; text/dialogue.s
; C0:00A5-C0:0261
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Dialogue_BindWindowObjectFar, Ui_NoOp, Menu_RunSaveScreen, Title_RunFileSelect
.export Dialogue_UpdateSingleLine, Dialogue_Update, Dialogue_CodeOpen

; Far wrapper of Dialogue_BindWindowObject: saves DB, X, A and P, sets DB = $7E, 8-bit A and
; 16-bit X for the call. Entered with 16-bit A and X (DialogueAnchor_Update), so the pushes
; are words (forced by `setmx` in text/trace.txt). A and X are preserved.
Dialogue_BindWindowObjectFar:
    phb
    phx
    pha
    php
    rep #$10
    .i16
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    jsr Dialogue_BindWindowObject
    plp
    pla
    plx
    plb
    rtl

; RTL. Target of Jump_Ui_NoOp.
Ui_NoOp:
    rtl

; Runs the save screen: stores A (16-bit, the current entrance) in menuEntrance and
; enters Menu_RunScreen with A = 7 (MENU_MODE_SAVE). Ends with JML; returns RTL from there.
Menu_RunSaveScreen:
    php
    rep #$20
    .a16
    sta f:menuEntrance
    lda #MENU_MODE_SAVE
    plp
    jml Menu_RunScreen

; Title hand-off, entered by JML from the boot program; never returns. Clears menuController
; and eventFlags+246, sets menuModeFlags bit 4 (skip fades), clears the party RAM, sets
; mapHeaderByte4 = $FF and runs the file screen (Menu_RunScreen mode 6). If the screen was
; left by the idle timeout (titleIdleFrames = $0707) it restarts through Boot_ResetFar;
; otherwise it sends the music volume, calls Setup_InitGameFar with A = loadedSaveChecksum
; and jumps to Field_StartFromFileSelect with A = menuEntrance.
Title_RunFileSelect:
    php
    sep #$20
    .a8
    lda #$00
    sta f:menuController
    sta f:eventFlags+246
    lda f:menuModeFlags
    ora #MENU_SKIP_FADES
    sta f:menuModeFlags
    jsr Title_ClearPartyRam
    lda #$FF
    sta f:mapHeaderByte4
    ; file screen
    lda #MENU_MODE_FILE_SELECT
    jsl Menu_RunScreen
    rep #$20
    .a16
    lda f:titleIdleFrames
    cmp #$0707
    beq @restartTitle
    jsr Title_SendMusicVolume
    lda f:loadedSaveChecksum
    jsl Setup_InitGameFar
    lda f:menuEntrance
    plp
    jml Field_StartFromFileSelect
@restartTitle:
    ; idle timeout: back to the title program
    plp
    jml Boot_ResetFar

; Dialogue_Update for the one-line window: unless the gold window is current, selects
; WINDOW_KIND_SINGLE_LINE and sets dialogueSingleLine bit 0, then continues in
; Dialogue_UpdateBody (its PHP is pulled there). JSL (via Jump_Dialogue_UpdateSingleLine);
; returns RTL. Used by the battle messages, the shop and the ring menu.
Dialogue_UpdateSingleLine:
    php
    sep #$20
    .a8
    rep #$10
    .i16
    lda f:windowKind
    cmp #WINDOW_KIND_GOLD
    beq Dialogue_UpdateBody
    lda #WINDOW_KIND_SINGLE_LINE
    sta f:windowKind
    sta f:dialogueSingleLine
    bra Dialogue_UpdateBody

; Runs the dialogue engine for one frame (JSL, returns RTL; any M/X, P/D/DB preserved).
; Unless the gold window is current: sets dialogueUpdating = 2 and, when dialogueSingleLine
; bit 0 was left set, clears it and restarts the window (Dialogue_ForceReopen) if the code in
; progress is [close] or request bit 5 was logged; then selects WINDOW_KIND_DIALOGUE.
; Body (Dialogue_UpdateBody): sets D = 0, dialogueBgMode = bgModeShadow & 7 (mode 7 forces
; the one-line window), skips the frame while a tile upload is pending (dialogueRequests
; bit 1), else takes the stream (bit 0) and continues dialogueCode or fetches the byte at
; textStreamPtr: $7D (or code $7D in progress) runs Credits_Update, $50-$5F go through
; Dialogue_CodeHandlers, $60+ are printed as code $53. A byte below $50 ends the text:
; continues at choiceSlotPtr if a choice was made, gives the stream back, and when the page
; ended (dialogueFlags bit 7) clears the end flags (and the single-line state unless the
; gold window is open). Handlers run with DB = $7E, Y = stream offset.
Dialogue_Update:
    php
    sep #$20
    .a8
    rep #$10
    .i16
    lda f:windowKind
    cmp #WINDOW_KIND_GOLD
    beq Dialogue_UpdateBody
    lda #$02
    sta f:dialogueUpdating
    lda f:dialogueSingleLine
    bit #$01
    beq @clearKind
    lda #$00
    sta f:dialogueSingleLine
    lda f:dialogueCode
    cmp #TEXT_CODE_CLOSE
    beq @forceReopen
    lda a:dialogueRequestLog
    bit #DIALOGUE_REQ_WINDOW
    beq @clearKind
@forceReopen:
    jsr Dialogue_ForceReopen
@clearKind:
    lda #WINDOW_KIND_DIALOGUE
    sta f:windowKind

; Common body of Dialogue_Update and Dialogue_UpdateSingleLine (A 8-bit, X 16-bit).
Dialogue_UpdateBody:
    phb
    phd
    .i16
    ldx #$0000
    phx
    pld
    .a8
    lda #$00
    pha
    plb
    lda z:bgModeShadow
    and #$07
    sta a:dialogueBgMode
    cmp #$07
    bne @checkTilesRequest
    lda #WINDOW_KIND_SINGLE_LINE
    sta f:windowKind
@checkTilesRequest:
    lda #$00
    xba
    lda a:dialogueRequests
    and #DIALOGUE_REQ_TILES
    beq @fetchByte
    brl @done
@fetchByte:
    lda #DIALOGUE_REQ_STREAM
    tsb a:dialogueRequests
    lda a:textStreamPtr+2
    ldy a:textStreamPtr
    pha
    plb
    lda f:dialogueCode
    cmp #TEXT_CODE_CREDITS
    bne @checkPending
    jsl Credits_Update                  ; continue a staff-roll block
    bra @done
@checkPending:
    cmp #$00
    bne @runCode
    lda a:$0000,y
    cmp #TEXT_CODE_CREDITS
    bne @classifyByte
    jsl Credits_Update
    bra @done
@classifyByte:
    cmp #TEXT_CODE_OPEN
    bcc @endOfText
    cmp #$60
    bcc @runCode
    ; $60+ is text: print it
    lda #TEXT_CODE_PRINT
@runCode:
    pha
    sec
    sbc #TEXT_CODE_OPEN
    asl a
    tax
    lda #$7E
    pha
    plb
    pla
    sta a:.loword(dialogueCode)
    jsr (.loword(Dialogue_CodeHandlers),x)
    bra @done
@endOfText:
    lda #$00
    pha
    plb
    lda a:dialogueRequests
    and #DIALOGUE_REQ_CHOICE
    beq @releaseStream
    ; a choice was made: continue at its slot
    rep #$20
    .a16
    lda f:choiceSlotPtr
    sta a:textStreamPtr
    sep #$20
    .a8
@releaseStream:
    lda #$00
    sta f:printStep
    lda #DIALOGUE_REQ_STREAM
    trb a:dialogueRequests
    lda #DIALOGUE_GOLD_PENDING
    trb a:dialogueFlags
    lda #$80
    bit a:dialogueFlags
    beq @done
    trb a:dialogueFlags
    trb a:dialogueRequests
    lda f:dialogueWindowFlags
    bit #$01
    bne @done
    lda #DIALOGUE_REQ_WINDOW
    trb a:dialogueRequests
    trb a:dialogueRequestLog
    lda #$01
    trb a:dialogueSingleLine
@done:
    lda #$00
    sta f:dialogueUpdating
    pld
    plb
    plp
    rtl

; Control code $50 [open]: runs one step (windowOpenStep) of the window-open sequence
; per frame: Window_OpenSteps, or in BG mode 7 SpriteWindow_OpenSteps (window kind 0 is
; turned into the one-line window, spriteWindowClearing cleared, upload request $20).
; In: Y = stream offset of the code. DB = $7E.
Dialogue_CodeOpen:
    tyx
    inx
    lda f:textStreamPtr+2
    phb
    pha
    plb
    lda a:$0000,x
    plb
    .a8
    lda #$00
    xba
    lda a:.loword(windowOpenStep)
    asl a
    tax
    lda f:dialogueBgMode
    cmp #$07
    beq @spriteWindow
    jsr (.loword(Window_OpenSteps),x)
    bra @done
@spriteWindow:
    lda a:.loword(windowKind)
    bne @haveKind
    lda #WINDOW_KIND_SINGLE_LINE
    sta a:.loword(windowKind)
@haveKind:
    stz a:.loword(spriteWindowClearing)
    jsr (.loword(SpriteWindow_OpenSteps),x)
    lda #DIALOGUE_REQ_WINDOW
    jsr Dialogue_RequestUpload
@done:
    rts
