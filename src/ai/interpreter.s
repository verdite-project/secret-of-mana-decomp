; ai/interpreter.s
; C1:2257-C1:280F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_SetFacingMoveAction, Ai_Run, Ai_Start, Ai_Restart, Ai_CallReaction, Ai_CommitCallDepth
.export Ai_Random, Ai_HighestSetBit, Fx_StartDarkForceThunk, Fx_StepDarkForceThunk
.export Fx_FreeDarkForceThunk

; Jump table of the 256 AI opcode handlers, indexed by opcode * 2 (Ai_Step).
Ai_OpcodeHandlers:
    .addr .loword(Ai_OpReturn)
    .addr .loword(Ai_TakeBranchAt1)
    .addr .loword(Ai_OpJnzC0)
    .addr .loword(Ai_OpJnzC1)
    .addr .loword(Ai_OpJnzC2)
    .addr .loword(Ai_OpJnzC3)
    .addr .loword(Ai_OpJzC0)
    .addr .loword(Ai_OpJzC1)
    .addr .loword(Ai_OpJzC2)
    .addr .loword(Ai_OpJzC3)
    .addr .loword(Ai_OpJneC0)
    .addr .loword(Ai_OpJneC1)
    .addr .loword(Ai_OpJneC2)
    .addr .loword(Ai_OpJneC3)
    .addr .loword(Ai_OpJeqC0)
    .addr .loword(Ai_OpJeqC1)
    .addr .loword(Ai_OpJeqC2)
    .addr .loword(Ai_OpJeqC3)
    .addr .loword(Ai_OpJgtC0)
    .addr .loword(Ai_OpJgtC1)
    .addr .loword(Ai_OpJgtC2)
    .addr .loword(Ai_OpJgtC3)
    .addr .loword(Ai_OpJltC0)
    .addr .loword(Ai_OpJltC1)
    .addr .loword(Ai_OpJltC2)
    .addr .loword(Ai_OpJltC3)
    .addr .loword(Ai_OpIncC0)
    .addr .loword(Ai_OpIncC1)
    .addr .loword(Ai_OpIncC2)
    .addr .loword(Ai_OpIncC3)
    .addr .loword(Ai_OpDecC0)
    .addr .loword(Ai_OpDecC1)
    .addr .loword(Ai_OpDecC2)
    .addr .loword(Ai_OpDecC3)
    .addr .loword(Ai_OpMovC1C0)
    .addr .loword(Ai_OpMovC2C0)
    .addr .loword(Ai_OpMovC3C0)
    .addr .loword(Ai_OpSetC0)
    .addr .loword(Ai_OpSetC1)
    .addr .loword(Ai_OpSetC2)
    .addr .loword(Ai_OpSetC3)
    .addr .loword(Ai_OpRandC0)
    .addr .loword(Ai_OpRandC1)
    .addr .loword(Ai_OpRandC2)
    .addr .loword(Ai_OpRandC3)
    .addr .loword(Ai_OpJvset)
    .addr .loword(Ai_OpJvclr)
    .addr .loword(Ai_OpJvlt)
    .addr .loword(Ai_OpJvgt)
    .addr .loword(Ai_OpJnfindPartyDist1)
    .addr .loword(Ai_OpJnfindMonsterDist1)
    .addr .loword(Ai_OpJnfindSpecialDist1)
    .addr .loword(Ai_OpJnotTargetADist1)
    .addr .loword(Ai_OpJnotTargetBDist1)
    .addr .loword(Ai_OpJnotSlotDist1)
    .addr .loword(Ai_OpJnfindPartyDist2)
    .addr .loword(Ai_OpJnfindMonsterDist2)
    .addr .loword(Ai_OpJnfindSpecialDist2)
    .addr .loword(Ai_OpJnotTargetADist2)
    .addr .loword(Ai_OpJnotTargetBDist2)
    .addr .loword(Ai_OpJnotSlotDist2)
    .addr .loword(Ai_OpJnfindPartyDist4)
    .addr .loword(Ai_OpJnfindMonsterDist4)
    .addr .loword(Ai_OpJnfindSpecialDist4)
    .addr .loword(Ai_OpJnotTargetADist4)
    .addr .loword(Ai_OpJnotTargetBDist4)
    .addr .loword(Ai_OpJnotSlotDist4)
    .addr .loword(Ai_OpJnfindPartyDist8)
    .addr .loword(Ai_OpJnfindMonsterDist8)
    .addr .loword(Ai_OpJnfindSpecialDist8)
    .addr .loword(Ai_OpJnotTargetADist8)
    .addr .loword(Ai_OpJnotTargetBDist8)
    .addr .loword(Ai_OpJnotSlotDist8)
    .addr .loword(Ai_OpJnfindPartyDistLe2)
    .addr .loword(Ai_OpJnfindMonsterDistLe2)
    .addr .loword(Ai_OpJnfindSpecialDistLe2)
    .addr .loword(Ai_OpJnotTargetADistLe2)
    .addr .loword(Ai_OpJnotTargetBDistLe2)
    .addr .loword(Ai_OpJnfindPartyDistLe4)
    .addr .loword(Ai_OpJnfindMonsterDistLe4)
    .addr .loword(Ai_OpJnfindSpecialDistLe4)
    .addr .loword(Ai_OpJnotTargetADistLe4)
    .addr .loword(Ai_OpJnotTargetBDistLe4)
    .addr .loword(Ai_OpJnfindPartyDistLe8)
    .addr .loword(Ai_OpJnfindMonsterDistLe8)
    .addr .loword(Ai_OpJnfindSpecialDistLe8)
    .addr .loword(Ai_OpJnotTargetADistLe8)
    .addr .loword(Ai_OpJnotTargetBDistLe8)
    .addr .loword(Ai_OpJnfindPartyDistLe30)
    .addr .loword(Ai_OpJnotTargetADistLe30)
    .addr .loword(Ai_OpJnotTargetADistGe10)
    .addr .loword(Ai_OpJnotTargetBDistLe30)
    .addr .loword(Ai_OpJnotTargetBDistGe10)
    .addr .loword(Ai_OpSetTargetAPartyDistGe10)
    .addr .loword(Ai_OpSetTargetBPartyDistGe10)
    .addr .loword(Ai_OpJoffscreen)
    .addr .loword(Ai_OpJonscreen)
    .addr .loword(Ai_OpTriggerTrapOnTargetA)
    .addr .loword(Ai_OpJmonsterAndPartyNear)
    .addr .loword(Ai_OpJnfindPartyInColumn)
    .addr .loword(Ai_OpJnfindMonsterInColumn)
    .addr .loword(Ai_OpJnfindSpecialInColumn)
    .addr .loword(Ai_OpJnotTargetAInColumnDistLe8)
    .addr .loword(Ai_OpJnotTargetBInColumnDistLe8)
    .addr .loword(Ai_OpJnotTargetAInColumnDistLe4)
    .addr .loword(Ai_OpJnotTargetBInColumnDistLe4)
    .addr .loword(Ai_OpJnotTargetAInColumnDistLe30)
    .addr .loword(Ai_OpJnotTargetBInColumnDistLe30)
    .addr .loword(Ai_OpJnfindPartyInRow)
    .addr .loword(Ai_OpJnfindMonsterInRow)
    .addr .loword(Ai_OpJnfindSpecialInRow)
    .addr .loword(Ai_OpJnotTargetAInRowDistLe8)
    .addr .loword(Ai_OpJnotTargetBInRowDistLe8)
    .addr .loword(Ai_OpJnotTargetAInRowDistLe4)
    .addr .loword(Ai_OpJnotTargetBInRowDistLe4)
    .addr .loword(Ai_OpJnotTargetAInRowDistLe30)
    .addr .loword(Ai_OpJnotTargetBInRowDistLe30)
    .addr .loword(Ai_OpJnotTargetAUp)
    .addr .loword(Ai_OpJnotTargetBHorizontal)
    .addr .loword(Ai_OpJnotTargetADown)
    .addr .loword(Ai_OpJnotTargetBHorizontalB)
    .addr .loword(Ai_OpJnotTargetALeft)
    .addr .loword(Ai_OpJnotTargetBHorizontalC)
    .addr .loword(Ai_OpJnotTargetARight)
    .addr .loword(Ai_OpJnotTargetBHorizontalD)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpJstill)
    .addr .loword(Ai_OpJmoved)
    .addr .loword(Ai_OpMark)
    .addr .loword(Ai_OpClearTargetA)
    .addr .loword(Ai_OpSetTargetAFromB)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpSetTargetASelf)
    .addr .loword(Ai_OpSetTargetAPartyDist1)
    .addr .loword(Ai_OpSetTargetAMonsterDist1)
    .addr .loword(Ai_OpSetTargetASpecialDist1)
    .addr .loword(Ai_OpSetTargetAPartyDist2)
    .addr .loword(Ai_OpSetTargetAMonsterDist2)
    .addr .loword(Ai_OpSetTargetASpecialDist2)
    .addr .loword(Ai_OpSetTargetAPartyDist4)
    .addr .loword(Ai_OpSetTargetAMonsterDist4)
    .addr .loword(Ai_OpSetTargetASpecialDist4)
    .addr .loword(Ai_OpSetTargetAPartyDist8)
    .addr .loword(Ai_OpSetTargetAMonsterDist8)
    .addr .loword(Ai_OpSetTargetASpecialDist8)
    .addr .loword(Ai_OpSetTargetAPartyDistLe2)
    .addr .loword(Ai_OpSetTargetAMonsterDistLe2)
    .addr .loword(Ai_OpSetTargetASpecialDistLe2)
    .addr .loword(Ai_OpSetTargetAPartyDistLe4)
    .addr .loword(Ai_OpSetTargetAMonsterDistLe4)
    .addr .loword(Ai_OpSetTargetASpecialDistLe4)
    .addr .loword(Ai_OpSetTargetAPartyDistLe8)
    .addr .loword(Ai_OpSetTargetAMonsterDistLe8)
    .addr .loword(Ai_OpSetTargetASpecialDistLe8)
    .addr .loword(Ai_OpJvset16)
    .addr .loword(Ai_OpJvclr16)
    .addr .loword(Ai_OpJvlt16)
    .addr .loword(Ai_OpJvgt16)
    .addr .loword(Ai_OpMoveToTargetAMainAxis)
    .addr .loword(Ai_OpMoveFromTargetAMainAxis)
    .addr .loword(Ai_OpClearTargetB)
    .addr .loword(Ai_OpSetTargetBFromA)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpSetTargetBSelf)
    .addr .loword(Ai_OpSetTargetBPartyDist1)
    .addr .loword(Ai_OpSetTargetBMonsterDist1)
    .addr .loword(Ai_OpSetTargetBSpecialDist1)
    .addr .loword(Ai_OpSetTargetBPartyDist2)
    .addr .loword(Ai_OpSetTargetBMonsterDist2)
    .addr .loword(Ai_OpSetTargetBSpecialDist2)
    .addr .loword(Ai_OpSetTargetBPartyDist4)
    .addr .loword(Ai_OpSetTargetBMonsterDist4)
    .addr .loword(Ai_OpSetTargetBSpecialDist4)
    .addr .loword(Ai_OpSetTargetBPartyDist8)
    .addr .loword(Ai_OpSetTargetBMonsterDist8)
    .addr .loword(Ai_OpSetTargetBSpecialDist8)
    .addr .loword(Ai_OpSetTargetBPartyDistLe2)
    .addr .loword(Ai_OpSetTargetBMonsterDistLe2)
    .addr .loword(Ai_OpSetTargetBSpecialDistLe2)
    .addr .loword(Ai_OpSetTargetBPartyDistLe4)
    .addr .loword(Ai_OpSetTargetBMonsterDistLe4)
    .addr .loword(Ai_OpJnfindSetTargetAMonsterDistLt20)
    .addr .loword(Ai_OpSetTargetBPartyDistLe8)
    .addr .loword(Ai_OpSetTargetBMonsterDistLe8)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpVor)
    .addr .loword(Ai_OpVand)
    .addr .loword(Ai_OpVset)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpAttackClearFlag)
    .addr .loword(Ai_OpMove)
    .addr .loword(Ai_OpStop)
    .addr .loword(Ai_OpAct40)
    .addr .loword(Ai_OpMoveAlongVelocity)
    .addr .loword(Ai_OpMoveToTargetA)
    .addr .loword(Ai_OpMoveToTargetB)
    .addr .loword(Ai_OpMoveFromTargetA)
    .addr .loword(Ai_OpMoveFromTargetB)
    .addr .loword(Ai_OpAttack)
    .addr .loword(Ai_OpCastSpell)
    .addr .loword(Ai_OpCastSpellOnGroup)
    .addr .loword(Ai_OpPlaySound)
    .addr .loword(Ai_OpAct03)
    .addr .loword(Ai_OpAct43)
    .addr .loword(Ai_OpDeactivate)
    .addr .loword(Ai_OpChangeType)
    .addr .loword(Ai_OpSetTargetASlot)
    .addr .loword(Ai_OpSetTargetBSlot)
    .addr .loword(Ai_OpJchargeLevel)
    .addr .loword(Ai_OpAct06)
    .addr .loword(Ai_OpAct07)
    .addr .loword(Ai_OpJmonstersGt)
    .addr .loword(Ai_OpJnoMonsterOrPartyFar)
    .addr .loword(Ai_OpAct82)
    .addr .loword(Ai_OpEnd)
    .addr .loword(Ai_OpSetAttackLevel)
    .addr .loword(Ai_OpAttackAtLevel)
    .addr .loword(Ai_OpSetAttackLevelC0)
    .addr .loword(Ai_OpToggleWeapon)
    .addr .loword(Ai_OpMoveToTargetASigns)
    .addr .loword(Ai_OpMoveFromTargetASigns)
    .addr .loword(Ai_OpCall)

; Party hold for a character's AI (Ai_Run, actor slots 0-2): when none of the three characters
; has a status bit of $C57B and the character of some pad (Ai_GetControllerCharacter 0-2) has
; animId 2 and actionKind 0, restarts this actor's script (Ai_Restart), sets aiAction to 7 on the
; first such frame and 1 while aiFlags bit 1 is already set, sets aiFlags bit 1 and returns A = 0
; (no script step this frame). Otherwise clears aiFlags bit 1 and returns A = $FF.
; In: Y = actor, DB = $7E. X is clobbered.
Ai_CheckPartyControl:
@charactersLeft = $01                   ; characters left whose status to test
@controllersLeft = $01                  ; 3 - it = the controller to test
@returnA = $02                          ; stack: high byte of the pushed X; the second PLA of the epilogue pulls it into A
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    lda #$0003
    sta z:@charactersLeft
    .i16
    ldx #$E000
@loop1:
    lda a:Actor::status,x
    and #$FFFF ^ (STATUS_TANGLED|STATUS_CONFUSED|STATUS_PYGMY|STATUS_TRANSFORMED|STATUS_MOOGLE|STATUS_POISONED)
    bne @letScriptRun
    clc
    txa
    adc #.sizeof(Actor)
    tax
    dec z:@charactersLeft
    bne @loop1
    sep #$20
    .a8
    lda #$03
    sta z:@controllersLeft
@loop2:
    lda #$03
    sec
    sbc z:@controllersLeft
    jsr Ai_GetControllerCharacter
    cpx #$0000
    beq @nextController
    lda a:Actor::animId,x
    cmp #$02
    bne @nextController
    lda a:Actor::actionKind,x
    cmp #$00
    beq @restartForLeader
@nextController:
    dec z:@controllersLeft
    bne @loop2
@letScriptRun:
    sep #$20
    lda a:Actor::aiFlags,y
    and #$FD
    sta a:Actor::aiFlags,y
    lda #$FF
    bra @return
@restartForLeader:
    lda a:Actor::aiFlags,y
    pha
    lda a:Actor::typeId,y
    tyx
    phy
    jsr Ai_Restart
    ply
    pla
    bit #$02
    beq @notHeld
    lda #$01
    bra @setAction
@notHeld:
    lda #$07
@setAction:
    sta a:Actor::aiAction,y
    lda a:Actor::aiFlags,y
    ora #$02
    sta a:Actor::aiFlags,y
    lda #$00
@return:
    sta @returnA,s
    pla
    pla
    plp
    pld
    rts

; Reverses the direction of a move action ($C1) when the actor has STATUS_CONFUSED:
; flips the horizontal (bits 0-1) and vertical (bits 2-3) direction bits in aiActionArgs,
; each pair only when it is non-zero. Does the same to aiActionArgs of a $40 action, whose
; byte is an animation number, not a direction. In: Y = actor.
Ai_ReverseActionDirection:
@flipMask = $01                         ; direction bits to flip: $0C vertical, | $03 horizontal
@returnA = $01                          ; stack: saved DB slot; the epilogue PLA pulls it into A
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda a:Actor::aiAction,y
    cmp #AI_ACTION_MOVE
    beq @testReversed
    cmp #$40
    bne @done
@testReversed:
    lda a:Actor::status,y
    and #STATUS_CONFUSED
    beq @done
    stz z:@flipMask
    lda a:Actor::aiActionArgs,y
    bit #$0C
    beq @testHorizontal
    lda #$0C
    sta z:@flipMask
    lda a:Actor::aiActionArgs,y
@testHorizontal:
    bit #$03
    beq @flip
    lda #$03
    ora z:@flipMask
    sta z:@flipMask
    lda a:Actor::aiActionArgs,y
@flip:
    eor z:@flipMask
    sta a:Actor::aiActionArgs,y
@done:
    sta @returnA,s
    pla
    plp
    pld
    rts

; Runs one AI instruction: reads the opcode at Ai_Scripts + aiScriptPos and calls its handler
; through Ai_OpcodeHandlers (A 8-bit, X = opcode * 2). In: Y = actor. Out: A = the handler's
; result (0 ends the frame in Ai_Run).
Ai_Step:
    phd
    php
    rep #$20
    .a16
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts,x
    and #$00FF
    asl a
    tax
    sep #$20
    .a8
    jsr (.loword(Ai_OpcodeHandlers),x)
    rep #$20
    .a16
    plp
    pld
    rts

; Sets the actor's action to move ($C1) in its facing direction (Ai_FacingToDirection), with
; argument bytes 1 = 0 and 2 = 5. In: Y = actor.
Ai_SetFacingMoveAction:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda #AI_ACTION_MOVE
    sta a:Actor::aiAction,y
    jsr Ai_FacingToDirection
    sta a:Actor::aiActionArgs,y
    lda #$00
    sta a:Actor::aiActionArgs+1,y
    lda #$05
    sta a:Actor::aiActionArgs+2,y
    plp
    pld
    rts

; Runs the AI of one actor for this frame (far entry Ai_RunFar), DB = $7E.
; In: X = actor (any mirror; Y = X & $1FFF | $E000). Actor slots 0-2 first pass
; Ai_CheckPartyControl. Steps the script until a handler returns 0 (at most 256 steps, then
; Ai_OpEnd restarts it), applies Ai_ReverseActionDirection and copies aiAction to aiLastAction.
; Out: A = aiAction.
Ai_Run:
@stepsLeft = $01                        ; 0 = 256 steps
@returnA = $02                          ; stack: high byte of the pushed X; the second PLA of the epilogue pulls it into A
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    txa
    and #$1FFF
    ora #$E000
    tay
    cmp #$E600
    sep #$20
    .a8
    bcs @runSteps
    jsr Ai_CheckPartyControl
    cmp #$00
    beq @endFrame
@runSteps:
    stz z:@stepsLeft
@stepLoop:
    jsr Ai_Step
    cmp #$00
    beq @endFrame
    dec z:@stepsLeft
    bne @stepLoop
    jsr Ai_OpEnd
@endFrame:
    jsr Ai_ReverseActionDirection
    lda a:Actor::aiAction,y
    sta a:Actor::aiLastAction,y
    plb
    sta @returnA,s
    pla
    pla
    plp
    pld
    rts

; For character types $80-$82: Stub_Stats_Recalculate with X = actor. In: A = AI type, Y = actor.
Ai_RecalculateCharacterStats:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    clc
    adc #$80
    cmp #$03
    bcs @return
    tyx
    jsl Stub_Stats_Recalculate
@return:
    plb
    plp
    pld
    rts

; Starts an actor's AI script (far entry Ai_StartFar): aiScriptPos = word +9 of the 16-byte
; Ai_TypeTable record A; aiTargetA word = $FFFF; clears aiCounters, aiFlags (word), aiClearedByte and
; aiCallDepth. A character (types $80-$82) with a status bit of $5760 also enters reaction 1
; (Ai_CallReaction); then Ai_RecalculateCharacterStats. In: A = AI type, X = actor.
Ai_Start:
@aiType = $01                           ; A at entry
@actor = $03                            ; X at entry, as its $E000 record
@enteredA = $03                         ; stack: A at entry, the pushed copy (copied to @aiType)
@returnA = $04                          ; stack: high byte of the pushed A; the epilogue's last PLA pulls it into A
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0002
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:@aiType
    txa
    and #$1FFF
    ora #$E000
    sta z:@actor
    tay
    lda #$FFFF
    sta a:Actor::aiTargetA,y
    lda z:@aiType
    sep #$20
    .a8
    xba
    lda #$10
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    tax
    lda f:Ai_TypeTable+9,x
    sta a:Actor::aiScriptPos,y
    lda #$0000
    sta a:Actor::aiCounters,y
    sta a:Actor::aiFlags,y
    sep #$20
    .a8
    sta a:Actor::aiClearedByte,y
    sta a:Actor::aiCallDepth,y
    rep #$20
    .a16
    lda z:@aiType
    sec
    sbc #AI_TYPE_FIRST_CHARACTER
    cmp #$0003
    bcs @notify
    lda a:Actor::status,y
    and #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_PYGMY|STATUS_BARREL|STATUS_MOOGLE|STATUS_ENGULFED
    beq @notify
    tyx
    lda #$0001
    jsr Ai_CallReaction
@notify:
    lda z:@aiType
    ldy z:@actor
    jsr Ai_RecalculateCharacterStats
    plb
    sep #$20
    .a8
    sta @returnA,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Restarts an actor's AI script: the same field resets as Ai_Start, but at the type's position + 3
; (skips the opening call), without the reaction and the stats recalculation.
; In: A = AI type, X = actor. Used by Ai_OpEnd, Ai_CheckPartyControl and on call-stack overflow.
Ai_Restart:
@aiType = $01                           ; A at entry
@returnA = $02                          ; stack: high byte of the pushed X; the second PLA of the epilogue pulls it into A
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:@aiType
    txa
    and #$1FFF
    ora #$E000
    tay
    lda #$FFFF
    sta a:Actor::aiTargetA,y
    lda z:@aiType
    sep #$20
    .a8
    xba
    lda #$10
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    tax
    lda f:Ai_TypeTable+9,x
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$0000
    sta a:Actor::aiCounters,y
    sta a:Actor::aiFlags,y
    sep #$20
    .a8
    sta a:Actor::aiClearedByte,y
    sta a:Actor::aiCallDepth,y
    plb
    sta @returnA,s
    pla
    pla
    plp
    pld
    rts

; Calls reaction script A: pushes aiScriptPos on aiCallStack (actor + $150 + 2 * aiCallDepth) and
; sets aiScriptPos from Ai_ReactionScripts entry A; aiCallDepth + 1, or Ai_Restart when it would
; reach 16. In: A = reaction, X = actor (any mirror).
Ai_CallReaction:
@reaction = $01                         ; A at entry
@enteredA = $03                         ; stack: A at entry, the pushed copy (copied to @reaction)
@stackSlot = $03                        ; $150 (Actor::aiCallStack) + 2 * aiCallDepth, with Y = the actor
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0002
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:@reaction
    txa
    and #$1FFF
    ora #$E000
    tay
    lda a:Actor::aiCallDepth,y
    asl a
    and #$00FF
    clc
    adc #$0150
    sta z:@stackSlot
    lda a:Actor::aiScriptPos,y
    sta (@stackSlot),y
    lda z:@reaction
    asl a
    and #$00FF
    tax
    lda f:Ai_ReactionScripts,x
    sta a:Actor::aiScriptPos,y
    sep #$20
    .a8
    lda a:Actor::aiCallDepth,y

; Shared tail: A = old aiCallDepth; increments it, or restarts the script when
; it would reach 16. Needs the frame set up by Ai_CallReaction.
Ai_CommitCallDepth:
@returnA = $04                          ; stack: high byte of the pushed A; the epilogue's last PLA pulls it into A
    inc a
    .a8
    cmp #$10
    bcs @overflow
    sta a:Actor::aiCallDepth,y
    bra @return
@overflow:
    lda a:Actor::typeId,y
    tyx
    jsr Ai_Restart
@return:
    plb
    sta @returnA,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Returns a random byte (Stub_Random_Next) with DB = $7E.
Ai_Random:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    jsl Stub_Random_Next
    plb
    plp
    pld
    rts

; Returns in A the index (0-15) of the highest set bit of X, or $FF if X = 0.
Ai_HighestSetBit:
    phd
    php
    rep #$30
    .a16
    .i16
    txa
    ldx #$0010
@loop:
    asl a
    bcs @found
    dex
    bne @loop
    lda #$00FF
    bra @return
@found:
    txa
    dec a
@return:
    plp
    pld
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Byte-identical copy of Ai_HighestSetBit; unreferenced.
Unused_OldCopy_Ai_HighestSetBit:
    phd
    php
    rep #$30
    .a16
    .i16
    txa
    ldx #$0010
@shift:
    asl a
    bcs @found
    dex
    bne @shift
    lda #$00FF
    bra @return
@found:
    txa
    dec a
@return:
    plp
    pld
    rts
    .incbin "rom/C12741.bin"

; Byte-identical copy of Ai_Random; unreferenced.
Unused_OldCopy_Ai_Random:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    jsl Stub_Random_Next
    plb
    plp
    pld
    rts

; Byte-identical copy of Ai_HighestSetBit; unreferenced.
Unused_OldCopy2_Ai_HighestSetBit:
    phd
    php
    rep #$30
    .a16
    .i16
    txa
    ldx #$0010
@shift:
    asl a
    bcs @found
    dex
    bne @shift
    lda #$00FF
    bra @return
@found:
    txa
    dec a
@return:
    plp
    pld
    rts

; Older copy of Ai_CommitCallDepth from its bcs on, byte for byte except that its jsr goes to
; Ai_CommitCallDepth instead of Ai_Restart; unreferenced. C1:2741-2759 holds another copy (jsr to
; Ai_CallReaction + 3).
Unused_OldCopy_Ai_CommitCallDepth:
@returnA = $04                          ; stack: as in Ai_CommitCallDepth (positions counted from this fragment's start)
    bcs @commit
    sta a:Actor::aiCallDepth,y
    bra @return
@commit:
    lda a:Actor::typeId,y
    tyx
    jsr Ai_CommitCallDepth
@return:
    plb
    sta @returnA,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Byte-identical copy of Ai_Random; unreferenced.
Unused_OldCopy2_Ai_Random:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    jsl Stub_Random_Next
    plb
    plp
    pld
    rts

; Byte-identical copy of Ai_HighestSetBit; unreferenced.
Unused_OldCopy3_Ai_HighestSetBit:
    phd
    php
    rep #$30
    .a16
    .i16
    txa
    ldx #$0010
@shift:
    asl a
    bcs @found
    dex
    bne @shift
    lda #$00FF
    bra @return
@found:
    txa
    dec a
@return:
    plp
    pld
    rts
    .res 52, $FF

; JSL Fx_StartDarkForceFar, RTS: a bank-C1 entry for the effect code; Fx_SpellKindHandlers kind 3.
Fx_StartDarkForceThunk:
    jsl Fx_StartDarkForceFar
    rts

; JSL Fx_StepDarkForceFar, RTS: a bank-C1 entry for the effect code; step handler stored by Fx_StartDarkForce.
Fx_StepDarkForceThunk:
    jsl Fx_StepDarkForceFar
    rts

; JSL Fx_FreeDarkForceFar, RTS: a bank-C1 entry for the effect code; end handler stored by Fx_StartDarkForce.
Fx_FreeDarkForceThunk:
    jsl Fx_FreeDarkForceFar
    rts
