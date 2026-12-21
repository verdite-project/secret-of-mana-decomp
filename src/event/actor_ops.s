; event/actor_ops.s
; C1:EE83-C1:F403  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Event_RunCombatUpdate, Event_OpSetFlag, Event_OpStartAction, Event_OpWalk
.export Event_OpSetBackdrop, Event_OpStartActionNoWait, Event_OpRedrawHud, Event_OpAddSubGold
.export Event_OpIfTrigger, Event_OpSetActorByte, Event_OpSetAnimStep, Event_OpIfController
.export Event_OpIfPlayerCount, Event_OpStall3D, Event_OpStall3E, Event_OpStall3F, Event_OpSound
.export Event_OpDrawMapPiece, Event_OpIfFlagInRange, Event_OpCombineFlag, Event_OpStall44
.export Event_OpStall45, Event_OpStall46, Event_OpStall47, Event_OpCombineFlags, Event_OpIfActorByte
.export Event_OpStall4F, Event_OpText, Field_InitDialogueWindowHdma, Event_WaitGather
.export Event_WaitText, Event_WaitTimer, Event_WaitButton, Event_WaitNone, Event_WaitMovesDone
.export Event_WaitScreenRequest, Event_WaitNoneUnused, Event_ResetActorState, Event_EndShopMenu
.export Event_BeginShopMenu

; Runs Actor_RunCombatUpdate with A = $FF on actor X (Event_OpRestore's status restore). RTS.
Event_RunCombatUpdate:
    sep #$20
    .a8
    lda #$FF
    jsl Actor_RunCombatUpdate
    rts

; Opcode $30: sets the low nibble of eventFlags[operand] to the value byte that follows (ORed in after
; clearing the low nibble). Steps 3 bytes and ends the frame.
Event_OpSetFlag:
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:flagNibble
    ldx z:eventOperand
    lda a:.loword(eventFlags),x
    .a8
    and #$F0
    ora z:flagNibble
    sta a:.loword(eventFlags),x
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0003
    sta z:eventScriptPtr
    rts

; Opcode $31: starts an action on an actor (Event_StartActorAction, which sets scriptedActionPending for
; a later wait) and continues with the next opcode.
Event_OpStartAction:
    jsr Event_StartActorAction
    brl Event_Update

; Starts a scripted action on the actor named by the operand (0 eventTriggerActor, bit 7 eventOtherActor,
; else actor slot n-1): Actor_StopMotion, actionKind = $40, animId = the byte after the operand,
; animKey = $FF, scriptedActionPending = 1. Steps 3 bytes. Out: X = actor, 8-bit A. RTS.
Event_StartActorAction:
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:actionAnimId
    rep #$30
    .a16
    .i16
    ldy z:eventScriptPtr
    iny
    iny
    iny
    sty z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    and #$00FF
    beq @haveActor
    ldx z:eventOtherActor
    bit #$0080
    bne @haveActor
    dec a
    asl a
    xba
    tax
@haveActor:
    jsr Actor_StopMotion
    .a8
    lda #$40
    sta a:.loword(actors+Actor::actionKind),x
    lda z:actionAnimId
    sta a:.loword(actors+Actor::animId),x
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),x
    lda #$01
    sta a:.loword(actors+Actor::scriptedActionPending),x
    rts

; Opcode $32: walks an actor (operand 0 eventTriggerActor, negative eventOtherActor, else actor slot n-1)
; by the byte that follows: bits 6-7 direction (0 up, $40 down, $80 right, $C0 left; sets facing), bits 0-5
; moveTimer at speed 2 (0: one frame, speed 0 = turn only). Clears actionKind, diagonalMove, aiMoveActive; sets
; scriptedActionPending. Objects (slots 3+) also get animKey $FF and animId 1 (0 when turning, or when
; typeRecord+1 bits 5-6 say so; bit 6 also facing 0). Steps 3 bytes and continues.
Event_OpWalk:
    rep #$10
    .i16
    ldy #$0002
    lda [eventScriptPtr],y
    sta z:walkOperand
    ldy z:eventScriptPtr
    iny
    iny
    iny
    sty z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    beq @haveActor
    bpl @slotGiven
    ldx z:eventOtherActor
    bra @haveActor
@slotGiven:
    dec a
    asl a
    xba
    .a8
    lda #$00
    tax
@haveActor:
    stz a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::diagonalMove),x
    lda #$FF
    sta z:walkSpeedMask
    lda z:walkOperand
    and #$3F
    bne @storeMoveTimer
    stz z:walkSpeedMask
    lda #$01
@storeMoveTimer:
    sta a:.loword(actors+Actor::moveTimer),x
    stz a:.loword(actors+Actor::aiMoveActive),x
    lda #$01
    sta a:.loword(actors+Actor::scriptedActionPending),x
    lda z:walkOperand
    and #$C0
    beq @walkUp
    cmp #$40
    beq @walkDown
    cmp #$80
    beq @walkRight
    lda #$82
    and z:walkSpeedMask
    sta a:.loword(actors+Actor::xSpeed),x
    lda #$00
    sta a:.loword(actors+Actor::ySpeed),x
    lda #FACING_LEFT
    sta a:.loword(actors+Actor::facing),x
    cpx #3*.sizeof(Actor)
    bcc @continue
    bra @objectAnim
@walkRight:
    lda #$02
    and z:walkSpeedMask
    sta a:.loword(actors+Actor::xSpeed),x
    lda #$00
    sta a:.loword(actors+Actor::ySpeed),x
    lda #FACING_RIGHT
    sta a:.loword(actors+Actor::facing),x
    cpx #3*.sizeof(Actor)
    bcc @continue
    bra @objectAnim
@walkUp:
    lda #$00
    sta a:.loword(actors+Actor::xSpeed),x
    lda #$82
    and z:walkSpeedMask
    sta a:.loword(actors+Actor::ySpeed),x
    lda #FACING_UP
    sta a:.loword(actors+Actor::facing),x
    cpx #3*.sizeof(Actor)
    bcc @continue
    bra @objectAnim
@walkDown:
    lda #$00
    sta a:.loword(actors+Actor::xSpeed),x
    lda #$02
    and z:walkSpeedMask
    sta a:.loword(actors+Actor::ySpeed),x
    lda #FACING_DOWN
    sta a:.loword(actors+Actor::facing),x
    cpx #3*.sizeof(Actor)
    bcc @continue
@objectAnim:
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),x
    lda a:.loword(actors+Actor::typeRecord+1),x
    and #$60
    beq @walkAnim
    and #$40
    beq @standAnim
    stz a:.loword(actors+Actor::facing),x
@standAnim:
    lda #$00
    bra @storeAnim
@walkAnim:
    lda #$01
    and z:walkSpeedMask
@storeAnim:
    sta a:.loword(actors+Actor::animId),x
@continue:
    brl Event_Update

; Opcode $33: sets the backdrop colour (bgPaletteShadow colour 0) to the word operand + next byte * $100.
; Steps 3 bytes and continues.
; Never runs: no event script uses opcode $33.
Event_OpSetBackdrop:
    rep #$10
    .i16
    ldy #$0002
    lda [eventScriptPtr],y
    xba
    ldy z:eventScriptPtr
    iny
    iny
    iny
    sty z:eventScriptPtr
    lda z:eventOperand
    rep #$20
    .a16
    sta a:bgPaletteShadow
    brl Event_Update

; Opcode $34: starts an action on an actor (Event_StartActorAction), then sets actionKind = $30 and clears
; scriptedActionPending so nothing waits for it; continues.
Event_OpStartActionNoWait:
    jsr Event_StartActorAction
    .a8
    lda #$30
    sta a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::scriptedActionPending),x
    brl Event_Update

; Opcode $35: steps 1 byte, redraws the HUD numbers (Hud_RedrawNumbers) and ends the frame.
Event_OpRedrawHud:
    rep #$20
    .a16
    inc z:eventScriptPtr
    jsr Hud_RedrawNumbers
    rts

; Opcodes $36/$37: add or subtract gold: Stub_Gold_AddOrSubtract with A (16-bit) = the 2 bytes after the
; opcode and X (8-bit) = the opcode. Steps 3 bytes and ends the frame.
Event_OpAddSubGold:
    rep #$20
    .a16
    .i8
    ldy #$01
    lda [eventScriptPtr],y
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    ldx z:eventOpcode
    jsl Stub_Gold_AddOrSubtract
    rts

; Opcode $38: runs the 2-byte opcode that follows only when eventTriggerActor is character operand (0-2);
; otherwise skips it (steps 4 instead of 2). Continues. A on entry is stored in opIfTriggerUnusedA, never read.
Event_OpIfTrigger:
    rep #$10
    .i16
    sta z:opIfTriggerUnusedA
    ldy z:eventScriptPtr
    iny
    iny
    lda z:eventTriggerActor+1
    lsr a
    cmp z:eventOperand
    beq @storePtr
    iny
    iny
@storePtr:
    sty z:eventScriptPtr
    brl Event_Update

; Opcode $39: writes the 4th byte into Actor field $100 + the 3rd byte of the actor named by the operand
; (0 eventTriggerActor, bit 7 eventOtherActor, else actor slot n-1). Steps 4 bytes and ends the frame.
Event_OpSetActorByte:
    rep #$30
    .a16
    .i16
    ldy #$0002
    lda [eventScriptPtr],y
    sta z:actorByteOffset
    lda z:eventScriptPtr
    clc
    adc #$0004
    sta z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    and #$00FF
    beq @haveActor
    ldx z:eventOtherActor
    bit #$0080
    bne @haveActor
    dec a
    asl a
    xba
    tax
@haveActor:
    stx z:actorByteTarget
    lda z:actorByteOffset
    and #$00FF
    clc
    adc #$0100
    ora z:actorByteTarget
    tax
    sep #$20
    .a8
    lda z:actorByteValue
    sta a:.loword(actors),x
    rts

; Opcode $3A: sets animStep (word after the operand) of the trigger actor (operand 0) or actor slot n-1.
; Steps 4 bytes and ends the frame.
; Never runs: no event script uses opcode $3A.
Event_OpSetAnimStep:
    rep #$30
    .a16
    .i16
    ldy #$0002
    lda [eventScriptPtr],y
    sta z:newAnimStep
    lda z:eventScriptPtr
    clc
    adc #$0004
    sta z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    and #$00FF
    beq @haveActor
    dec a
    asl a
    xba
    tax
@haveActor:
    lda z:newAnimStep
    sta a:.loword(actors+Actor::animStep),x
    rts

; Opcode $3B: runs the 2-byte opcode that follows only when a controller test matches, else skips it.
; Operand high nibble n: test controllerCharMask byte n-1 (n = 0: byte 2; see the trap below); low nibble =
; character bits to test (3 means 4); 0 matches when the byte is 0, else when any tested bit is set.
; Trap: with n = 0, controllerCharMask byte 0 or 1 having bit 7 branches back to @storeTestMask and loops forever.
; Never runs: no event script uses opcode $3B.
Event_OpIfController:
    lda z:eventOperand
    .a8
    and #$0F
    cmp #$03
    bne @storeTestMask
    lda #$04
@storeTestMask:
    sta z:testCharacterBits
    lda z:eventOperand
    lsr a
    lsr a
    lsr a
    lsr a
    bne @controllerGiven
    lda z:controllerCharMask
    bmi @storeTestMask
    lda z:controllerCharMask+1
    bmi @storeTestMask
    lda z:controllerCharMask+2
    bra @storeCharMask
@controllerGiven:
    dec a
    bne @notController1
    lda z:controllerCharMask
    bra @storeCharMask
@notController1:
    dec a
    bne @controller3Mask
    lda z:controllerCharMask+1
    bra @storeCharMask
@controller3Mask:
    lda z:controllerCharMask+2
@storeCharMask:
    sta z:controllerCharBits
    lda z:testCharacterBits
    beq @testNone
    and z:controllerCharBits
    bne @matched
    beq @notMatched
@testNone:
    lda z:controllerCharBits
    beq @matched
@notMatched:
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0004
    bra @storePtr
@matched:
    rep #$20
    lda z:eventScriptPtr
    clc
    adc #$0002
@storePtr:
    sta z:eventScriptPtr
    brl Event_Update

; Opcode $3C: runs the 2-byte opcode that follows only when the player count equals the operand, else skips
; it (steps 2 or 4). The count is the number of leading non-zero controllerCharMask bytes (0-3). Continues.
; Never runs: no event script uses opcode $3C.
Event_OpIfPlayerCount:
    .i8
    ldx #$00
    lda z:controllerCharMask
    beq @haveCount
    inx
    lda z:controllerCharMask+1
    beq @haveCount
    inx
    lda z:controllerCharMask+2
    beq @haveCount
    inx
@haveCount:
    txa
    rep #$10
    .i16
    ldy z:eventScriptPtr
    iny
    iny
    cmp z:eventOperand
    beq @storePtr
    iny
    iny
@storePtr:
    sty z:eventScriptPtr
    brl Event_Update

; Opcode $3D: unused, rts without stepping (the VM stops on it).
Event_OpStall3D:
    rts

; Opcode $3E: unused, rts without stepping.
Event_OpStall3E:
    rts

; Opcode $3F: unused, rts without stepping.
Event_OpStall3F:
    rts

; Opcode $40: sends a sound command: soundCommand = operand, soundOperands = the next three bytes.
; Steps 5 bytes, Sound_Command, ends the frame.
Event_OpSound:
    lda z:eventOperand
    sta a:soundCommand
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta a:soundOperands
    rep #$20
    .a16
    ldy #$03
    lda [eventScriptPtr],y
    sta a:soundOperands+1
    lda z:eventScriptPtr
    clc
    adc #$0005
    sta z:eventScriptPtr
    jsl Sound_Command
    rts

; Opcode $41 v1 v2 ww: drawPieceId = v1, v2; pieceRowAddr = ww repacked ((hi & $7F) | (lo & $7F) << 7 |
; hi bit 7 << 14, hi/lo = the word's high/low byte), then Map_RefreshLayersFar with carry clear (draws that one
; piece and redraws the screen). Steps 5 bytes and ends the frame.
; Never runs: no event script uses opcode $41.
Event_OpDrawMapPiece:
    lda z:eventOperand
    sta z:drawPieceId
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:drawPieceId+1
    iny
    rep #$20
    .a16
    lda [eventScriptPtr],y
    sta z:eventPieceWord
    lda z:eventScriptPtr
    clc
    adc #$0005
    sta z:eventScriptPtr
    lda z:eventPieceWord
    sep #$20
    .a8
    xba
    asl a
    rep #$20
    .a16
    and #$7FFF
    bcc @storeWord
    ora #$8000
@storeWord:
    lsr a
    sta z:pieceRowAddr
    clc
    jsl Map_RefreshLayersFar
    rts

; Opcode $42: runs the 2-byte opcode that follows only when the whole byte eventFlags[operand] lies in
; min..max (next byte: high nibble min, low nibble max), else skips it (steps 3 or 5). Continues.
Event_OpIfFlagInRange:
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:flagRangeByte
    .a8
    and #$0F
    sta z:flagRangeMax
    lda z:flagRangeByte
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:flagRangeMin
    ldx z:eventOperand
    rep #$10
    .i16
    ldy z:eventScriptPtr
    iny
    iny
    iny
    lda a:.loword(eventFlags),x
    cmp z:flagRangeMin
    bcc @outOfRange
    cmp z:flagRangeMax
    beq @storePtr
    bcc @storePtr
@outOfRange:
    iny
    iny
@storePtr:
    sty z:eventScriptPtr
    brl Event_Update

; Opcode $43 v f: combines the low nibble of eventFlags[f] with v: bit 4 or bit 5 of v = OR, bit 6 = EOR,
; none = the flag value itself (the low nibble of v is the value); bit 7 stores the result back. A non-zero
; result steps 3 bytes and continues; a zero result returns without stepping, so the opcode is retried
; next frame (a wait until the result is non-zero). Falls into Event_CombineFlag.
; Never runs: no event script uses opcode $43.
Event_OpCombineFlag:
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:combineFlagIndex

; In: eventOpcode = flag index, eventOperand = operation and value.
Event_CombineFlag:
    ldx z:combineFlagIndex
    lda a:.loword(eventFlags),x
    .a8
    and #$0F
    sta z:combinedFlagValue
    lda z:eventOperand
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bcs @opBit4Or
    lsr a
    bcs @opBit5Or
    lsr a
    bcc @testWrite
    lda z:eventOperand
    eor z:combinedFlagValue
    bra @storeResult
@opBit5Or:
    lda z:eventOperand
    ora z:combinedFlagValue
    bra @storeResult
@opBit4Or:
    lda z:eventOperand
    ora z:combinedFlagValue
@storeResult:
    and #$0F
    sta z:combinedFlagValue
@testWrite:
    lda z:eventOperand
    bpl @testResult
    lda a:.loword(eventFlags),x
    and #$F0
    ora z:combinedFlagValue
    sta a:.loword(eventFlags),x
@testResult:
    lda z:combinedFlagValue
    beq @done
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0003
    bra Event_StorePtrContinue
@done:
    rts

; No static reference (tier 2): steps eventScriptPtr over a 5-byte instruction and continues into
; Event_StorePtrContinue (which jump opcode's fall-through it was is not known).
Unused_Event_SkipFiveBytes:
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0005

; Stores A in eventScriptPtr and continues with the next opcode.
Event_StorePtrContinue:
    sta z:eventScriptPtr
    brl Event_Update

; Opcode $44: unused, rts without stepping (the VM stalls on it).
Event_OpStall44:
    rts

; Opcode $45: unused, rts without stepping.
Event_OpStall45:
    rts

; Opcode $46: unused, rts without stepping.
Event_OpStall46:
    rts

; Opcode $47: unused, rts without stepping.
Event_OpStall47:
    rts

; Opcode $48 v f g: as Event_OpCombineFlag on flag f, with the low nibble of v replaced by the low nibble of
; eventFlags[g]. Steps 1 byte and branches to Event_CombineFlag (3 more on success). Trap: on a zero result
; the 1-byte step is kept, so the retry next frame starts one byte into the instruction.
; Never runs: no event script uses opcode $48.
Event_OpCombineFlags:
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:combineFlagIndex
    iny
    lda [eventScriptPtr],y
    tax
    lda z:eventOperand
    .a8
    and #$F0
    sta z:eventOperand
    lda a:.loword(eventFlags),x
    and #$0F
    ora z:eventOperand
    sta z:eventOperand
    rep #$20
    .a16
    inc z:eventScriptPtr
    sep #$20
    .a8
    brl Event_CombineFlag

; Opcodes $49-$4E: run the 2-byte opcode that follows only when Actor field $100 + byte 2 of the actor named by
; the operand (0 eventTriggerActor, $80+ eventOtherActor, else actor slot n-1) passes the test against byte 3:
; $49 >=, $4A <=, $4B AND non-zero, $4C OR non-zero, $4D not equal, $4E equal (unsigned). Steps 4 when true,
; 6 when false; continues.
Event_OpIfActorByte:
    .i8
    ldy #$02
    rep #$20
    .a16
    lda [eventScriptPtr],y
    sta z:ifFieldOffset
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda z:eventOperand
    and #$00FF
    beq @haveActor
    ldx z:eventOtherActor
    cmp #$0080
    bcs @haveActor
    dec a
    asl a
    xba
    tax
@haveActor:
    txa
    ora #$0100
    sep #$20
    .a8
    lda z:ifFieldOffset
    tax
    lda a:.loword(actors),x
    sta z:ifFieldValue
    lda z:eventOpcode
    and #$07
    dec a
    beq @opGreaterEqual
    dec a
    beq @opLessEqual
    dec a
    beq @opAnd
    dec a
    beq @opOr
    dec a
    beq @opNotEqual
    lda z:ifFieldValue
    cmp z:ifCompareValue
    beq @conditionTrue
    bra @conditionFalse
@opNotEqual:
    lda z:ifFieldValue
    eor z:ifCompareValue
    bne @conditionTrue
    beq @conditionFalse
@opGreaterEqual:
    lda z:ifFieldValue
    cmp z:ifCompareValue
    bcs @conditionTrue
    bcc @conditionFalse
@opLessEqual:
    lda z:ifFieldValue
    cmp z:ifCompareValue
    beq @conditionTrue
    bcs @conditionFalse
    bcc @conditionTrue
@opAnd:
    lda z:ifFieldValue
    and z:ifCompareValue
    bne @conditionTrue
    beq @conditionFalse
@opOr:
    lda z:ifFieldValue
    ora z:ifCompareValue
    bne @conditionTrue
@conditionFalse:
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0006
    sta z:eventScriptPtr
    bra @storePtr
@conditionTrue:
    rep #$20
    lda z:eventScriptPtr
    clc
    adc #$0004
@storePtr:
    sta z:eventScriptPtr
    brl Event_Update

; Opcode $4F: unused, rts without stepping.
Event_OpStall4F:
    rts

; Opcodes $50 and up: text. Points textStreamPtr at the script, sets dialogueBgMode from mapHeaderFlags
; bits 7-6, sets textBusy and waits until the dialogue engine is done (EVENT_WAIT_TEXT). Ends the frame.
Event_OpText:
    lda z:eventScriptPtr
    sta a:textStreamPtr
    lda z:eventScriptPtr+1
    sta a:textStreamPtr+1
    lda z:eventScriptPtr+2
    sta a:textStreamPtr+2
    lda z:mapHeaderFlags
    asl a
    rol a
    rol a
    .a8
    and #$03
    sta a:dialogueBgMode
    lda #$01
    sta z:textBusy
    lda #EVENT_WAIT_TEXT
    sta z:eventState
    rts

; From Map_Load: clears screenEffects bit 4 (colour-math timer) and runs Field_CopyDialogueWindowHdma
; with DB = $7E. Entered with jsl, returns with rtl.
Field_InitDialogueWindowHdma:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda #SCREEN_FX_COLOUR_MATH_TIMER
    trb z:screenEffects
    jsr Field_CopyDialogueWindowHdma
    plb
    rtl

; Copies bgPaletteShadow colours 1-7 to bgPaletteCopy, then the HDMA tables Field_DialogueWindowHdma
; to 7E:05D0 (mvn, 40 bytes; the copy runs 7 bytes past the tables into the code after them), the
; tables Field_NmiDialogueWindow uses for the open dialogue window. Needs DB = $7E; mvn leaves DB = $7E. RTS.
Field_CopyDialogueWindowHdma:
    rep #$20
    .a16
    lda a:bgPaletteShadow+2
    sta a:.loword(bgPaletteCopy+2)
    lda a:bgPaletteShadow+4
    sta a:.loword(bgPaletteCopy+4)
    lda a:bgPaletteShadow+6
    sta a:.loword(bgPaletteCopy+6)
    lda a:bgPaletteShadow+8
    sta a:.loword(bgPaletteCopy+8)
    lda a:bgPaletteShadow+10
    sta a:.loword(bgPaletteCopy+10)
    lda a:bgPaletteShadow+12
    sta a:.loword(bgPaletteCopy+12)
    lda a:bgPaletteShadow+14
    sta a:.loword(bgPaletteCopy+14)
    phb
    rep #$30
    .i16
    ldx #.loword(Field_DialogueWindowHdma)
    ldy #$05D0
    lda #$0027
    mvn Field_DialogueWindowHdma,$7E0000
    plb
    rts

; Wait $80: until the party has gathered.
Event_WaitGather:
    lda z:eventGatherPending
    beq @gathered
    rts
@gathered:
    .a8
    lda #EVENT_STATE_RUNNING
    sta z:eventState
    brl Event_Update

; Wait $81: until the text is printed; the script continues after it.
Event_WaitText:
    lda z:textBusy
    beq @textDone
    rts
@textDone:
    lda a:textStreamPtr
    sta z:eventScriptPtr
    lda a:textStreamPtr+1
    sta z:eventScriptPtr+1
    lda a:textStreamPtr+2
    sta z:eventScriptPtr+2
    .a8
    lda #EVENT_STATE_RUNNING
    sta z:eventState
    brl Event_Update

; Wait $82: until eventWaitTimer runs out.
Event_WaitTimer:
    dec z:eventWaitTimer
    beq @expired
    rts
@expired:
    .a8
    lda #EVENT_STATE_RUNNING
    sta z:eventState
    brl Event_Update

; Wait $83: until a button (new-button bits $FC) is pressed on eventTriggerActor's controller (controller 0
; when it has none); then clears that controller's controllerNewButtons and continues.
Event_WaitButton:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::controllerMask),x
    beq @haveController
    dec a
    .a8
    cmp #$03
    bne @haveController
    lda #$02
@haveController:
    sep #$10
    .i8
    tax
    lda #$FC
    bit z:controllerNewButtons,x
    bne @pressed
    rts
@pressed:
    lda #$00
    sta z:controllerNewButtons,x
    lda #EVENT_STATE_RUNNING
    sta z:eventState
    brl Event_Update

; Wait $84: continues at once.
Event_WaitNone:
    .a8
    lda #EVENT_STATE_RUNNING
    sta z:eventState
    brl Event_Update

; Wait $85: until no live actor has scriptedActionPending: slots 11..0, or 5..0 with mapEntityMode bit 7
; (2..0 when objectSetupMode bit 7 too). Then eventState = RUNNING and continues.
Event_WaitMovesDone:
    rep #$10
    .i16
    ldx #$1600
    bit z:mapEntityMode
    bpl @nextActor
    ldx #$0A00
    bit z:objectSetupMode
    bpl @nextActor
    ldx #$0400
@nextActor:
    lda a:.loword(actors+Actor::slotState),x
    beq @actorDone
    bmi @actorDone
    lda a:.loword(actors+Actor::scriptedActionPending),x
    beq @actorDone
    rts
@actorDone:
    rep #$20
    .a16
    txa
    sec
    sbc #.sizeof(Actor)
    tax
    sep #$20
    .a8
    bpl @nextActor
    lda #EVENT_STATE_RUNNING
    sta z:eventState
    brl Event_Update

; Wait $86: until the screen request (screenEffects bit 3, camera recentre) is served; then continues.
Event_WaitScreenRequest:
    lda z:screenEffects
    .a8
    bit #SCREEN_FX_RECENTRE
    beq @served
    rts
@served:
    lda #EVENT_STATE_RUNNING
    sta z:eventState
    brl Event_Update

; Waits $87-$8F: not used; continue at once.
Event_WaitNoneUnused:
    .a8
    lda #EVENT_STATE_RUNNING
    sta z:eventState
    brl Event_Update

; Clears the action state of actor X (the character that triggered the script): chargeGauge,
; animStepActive, actionKind, padButtons, animId, diagonalMove, dashGaugeFlags (animKey = $FF), and resets its hudCharacters
; record (character * 16): bytes 0-4 cleared, bytes 6/7 = $17/$28. In: X = character actor (slot 0-2). RTS.
Event_ResetActorState:
    rep #$20
    .a16
    txa
    xba
    asl a
    asl a
    asl a
    tay
    lda #$0000
    sta a:hudCharacters,y
    sta a:hudCharacters+2,y
    sta a:hudCharacters+3,y
    sta a:.loword(actors+Actor::chargeGauge),x
    lda #$2817
    sta a:hudCharacters+6,y
    sep #$20
    .a8
    lda #$00
    sta a:.loword(actors+Actor::animStepActive),x
    sta a:.loword(actors+Actor::actionKind),x
    sta a:.loword(actors+Actor::padButtons),x
    sta a:.loword(actors+Actor::animId),x
    sta a:.loword(actors+Actor::diagonalMove),x
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),x
    stz a:.loword(actors+Actor::dashGaugeFlags),x
    rts

; Two HDMA tables, copied to 7E:05D0 by Field_CopyDialogueWindowHdma (the 40-byte copy takes 7 bytes
; of the code after them). Field_NmiDialogueWindow points channel 1 (indirect, two writes to CGDATA)
; at 7E:05D0 and channel 0 (CGADD) at 7E:05DB while the dialogue window is open: the first table
; reads $0620, $0620, then 15 lines from bgPaletteCopy+2; the second writes CGADD $10, $10, then 1-15.
Field_DialogueWindowHdma:
    .byte $7F, $20, $06, $20, $20, $06, $8F, $02, $DE, $00, $00
    .byte $7F, $10, $20, $10, $8F, $01, $02, $03, $04, $05, $06
    .byte $07, $08, $09, $0A, $0B, $0C, $0D, $0E, $0F, $00, $00

; After a shop menu opened by a script: Oam_ClearFar, then Palette_RestoreSprites. RTS.
Event_EndShopMenu:
    jsl Oam_ClearFar
    jsl Palette_RestoreSprites
    rts

; Before a shop menu opened by a script: Oam_RedrawObjectsForMenuFar, then Oam_RemapSpritePalettes.
; X and Y preserved; returns with 16-bit A and index. RTS.
Event_BeginShopMenu:
    phy
    phx
    jsl Oam_RedrawObjectsForMenuFar
    rep #$30
    .a16
    .i16
    jsr Oam_RemapSpritePalettes
    rep #$30
    plx
    ply
    rts
