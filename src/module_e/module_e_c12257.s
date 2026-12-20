; module_e/module_e_c12257.s
; C1:2257-C1:3297
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_SetFacingMoveAction, Ai_Run, Ai_Start, Ai_Restart, Ai_CallReaction, Ai_CommitCallDepth
.export Ai_Random, Ai_HighestSetBit, Fx_StartDarkForceThunk, Fx_StepDarkForceThunk
.export Fx_FreeDarkForceThunk, Fx_InitDmaQueue, Fx_AllocDmaDescriptor, Fx_SubmitDmaDescriptor
.export Fx_StartFireballThunk, Fx_StepFireballThunk, Fx_FreeFireballThunk, Fx_StartEvilGateThunk
.export Fx_FreeEvilGateThunk, Fx_StepEvilGateThunk, Fx_StartTargetBurstsThunk
.export Fx_StartTargetBurstsFar, Fx_AllocFilledFar, Fx_FreeFar, Fx_AllocSpriteFar, Fx_DrawSpriteFar
.export Fx_FreeSpriteFar, Fx_HideSpriteFar, Fx_LoadEffectFar, Fx_SetSpriteFromFrameFar
.export Fx_GetActorPositionFar, Fx_AllocSpriteListFar, Fx_FreeSpriteListFar, Fx_PlaySoundFar
.export Fx_ScaleByteByCosineFar, Fx_ScaleByteBySineFar, Fx_ScaleBySineFar, Fx_ScaleByCosineFar
.export Fx_RandomBelowFar, Fx_NewRegisterWriteFar, Fx_SubmitRegisterWriteFar
.export Fx_StartFireBouquetThunk, Fx_FreeFireBouquetThunk, Fx_StepFireBouquetThunk
.export Fx_InstallNmiHandler, Fx_RestoreNmiHandler, Fx_WaitFrame, Fx_ExpandEffectTiles
.export Fx_QueueVramBlocks, Fx_FreePalettesByMask, Fx_PickSetupObjPalettes, Fx_PickActorPalettes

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
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    lda #$0003
    sta z:$01
    .i16
    ldx #$E000
@loop1:
    lda a:Actor::status,x
    and #$C57B
    bne @letScriptRun
    clc
    txa
    adc #$0200
    tax
    dec z:$01
    bne @loop1
    sep #$20
    .a8
    lda #$03
    sta z:$01
@loop2:
    lda #$03
    sec
    sbc z:$01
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
    dec z:$01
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
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Reverses the direction of a move/turn action ($C1 or $40) when the actor has
; status bit 7 set: flips the horizontal (bits 0-1) and vertical (bits 2-3)
; direction bits in aiActionArgs. In: Y = actor.
Ai_ReverseActionDirection:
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
    cmp #$C1
    beq @testReversed
    cmp #$40
    bne @done
@testReversed:
    lda a:Actor::status,y
    and #$80
    beq @done
    stz z:$01
    lda a:Actor::aiActionArgs,y
    bit #$0C
    beq @testHorizontal
    lda #$0C
    sta z:$01
    lda a:Actor::aiActionArgs,y
@testHorizontal:
    bit #$03
    beq @flip
    lda #$03
    ora z:$01
    sta z:$01
    lda a:Actor::aiActionArgs,y
@flip:
    eor z:$01
    sta a:Actor::aiActionArgs,y
@done:
    sta $01,s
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
    lda #$C1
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
    stz z:$01
@stepLoop:
    jsr Ai_Step
    cmp #$00
    beq @endFrame
    dec z:$01
    bne @stepLoop
    jsr Ai_OpEnd
@endFrame:
    jsr Ai_ReverseActionDirection
    lda a:Actor::aiAction,y
    sta a:Actor::aiLastAction,y
    plb
    sta $02,s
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
; Ai_TypeTable record A; aiTargetA word = $FFFF; clears aiCounters, aiFlags (word), byte $14E and
; aiCallDepth. A character (types $80-$82) with a status bit of $5760 also enters reaction 1
; (Ai_CallReaction); then Ai_RecalculateCharacterStats. In: A = AI type, X = actor.
Ai_Start:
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
    lda $03,s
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
    sta z:$01
    txa
    and #$1FFF
    ora #$E000
    sta z:$03
    tay
    lda #$FFFF
    sta a:Actor::aiTargetA,y
    lda z:$01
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
    sta a:ram_7E014E,y
    sta a:Actor::aiCallDepth,y
    rep #$20
    .a16
    lda z:$01
    sec
    sbc #AI_TYPE_FIRST_CHARACTER
    cmp #$0003
    bcs @notify
    lda a:Actor::status,y
    and #$5760
    beq @notify
    tyx
    lda #$0001
    jsr Ai_CallReaction
@notify:
    lda z:$01
    ldy z:$03
    jsr Ai_RecalculateCharacterStats
    plb
    sep #$20
    .a8
    sta $04,s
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
    sta z:$01
    txa
    and #$1FFF
    ora #$E000
    tay
    lda #$FFFF
    sta a:Actor::aiTargetA,y
    lda z:$01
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
    sta a:ram_7E014E,y
    sta a:Actor::aiCallDepth,y
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Calls reaction script A: pushes aiScriptPos on aiCallStack (actor + $150 + 2 * aiCallDepth) and
; sets aiScriptPos from Ai_ReactionScripts entry A; aiCallDepth + 1, or Ai_Restart when it would
; reach 16. In: A = reaction, X = actor (any mirror).
Ai_CallReaction:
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
    lda $03,s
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
    sta z:$01
    txa
    and #$1FFF
    ora #$E000
    tay
    lda a:Actor::aiCallDepth,y
    asl a
    and #$00FF
    clc
    adc #$0150
    sta z:$03
    lda a:Actor::aiScriptPos,y
    sta ($03),y
    lda z:$01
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
    sta $04,s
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
    bcs @commit
    sta a:Actor::aiCallDepth,y
    bra @return
@commit:
    lda a:Actor::typeId,y
    tyx
    jsr Ai_CommitCallDepth
@return:
    plb
    sta $04,s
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

; Allocates the Fx DMA queue on the Fx heap: the descriptor array (32 x 16 bytes, zeroed),
; fxDmaPending ($60 bytes zeroed; fxDmaGroupCounts = its last $20 bytes) and fxDmaSpareBlock
; ($C0 bytes); fxDmaPendingCount = 0. HDMA channel use is not touched.
Fx_InitDmaQueue:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    .i16
    ldx #$0200
    lda #$00
    jsr Fx_AllocFilled
    stx a:.loword(fxDmaDescriptors)
    lda #$00
    ldx #$0060
    jsr Fx_AllocFilled
    stx a:.loword(fxDmaPending)
    rep #$20
    .a16
    clc
    txa
    adc #$0040
    tax
    stx a:.loword(fxDmaGroupCounts)
    ldx #$00C0
    jsr Fx_Alloc
    stx a:.loword(fxDmaSpareBlock)
    stz a:.loword(fxDmaPendingCount)
    plb
    plp
    pld
    rts

; Frees the descriptor array, fxDmaPending and fxDmaSpareBlock.
Fx_FreeDmaQueue:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    ldx a:.loword(fxDmaDescriptors)
    jsr Fx_Free
    ldx a:.loword(fxDmaPending)
    jsr Fx_Free
    ldx a:.loword(fxDmaSpareBlock)
    jsr Fx_Free
    plb
    plp
    pld
    rts

; Unreferenced: scans fxDmaGroupCounts for a group with no live descriptor (up to 32), counts it as
; used and returns its number in A. The loop never advances X, so only the first group is tested.
Unused_Fx_FindFreeDmaGroup:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    ldx a:.loword(fxDmaGroupCounts)
    .i16
    ldy #$0020
@scan:
    lda a:$0000,x
    beq @stop
    dey
    bne @scan
@stop:
    tya
    beq @count
    inc a:$0000,x
@count:
    sec
    sbc #$20
    eor #$FF
    inc a
    inc a
    plb
    plp
    pld
    rts

; Claims a free DMA descriptor (kind 0) of the 32; when none is free it kicks the queue
; (Fx_KickDmaQueue), waits a frame and searches again. In: A low byte = kind, high byte = group
; (1-$20 counted in fxDmaGroupCounts). Out: X = descriptor with kind, group and the kind's
; default dmap / vmain / bbad (Fx_DmaKindDmap / Fx_DmaKindVmain / Fx_DmaKindBbad).
Fx_AllocDmaDescriptor:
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
    pha
    sep #$20
    .a8
@searchAgain:
    ldx a:.loword(fxDmaDescriptors)
    ldy #$0020
@searchLoop:
    lda a:FxDma::kind,x
    beq @found
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dey
    bne @searchLoop
    jsr Fx_KickDmaQueue
    jsr Fx_WaitFrame
    bra @searchAgain
@found:
    rep #$20
    .a16
    pla
    sep #$20
    .a8
    sta a:FxDma::kind,x
    xba
    sta a:FxDma::group,x
    phx
    cmp #$00
    beq @setDefaults
    cmp #$20
    beq @countInGroup
    bcs @setDefaults
@countInGroup:
    dec a
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(fxDmaGroupCounts)
    tax
    sep #$20
    .a8
    inc a:$0000,x
@setDefaults:
    plx
    lda #$00
    xba
    lda a:FxDma::kind,x
    and #$07
    dec a
    txy
    tax
    lda f:Fx_DmaKindDmap,x
    sta a:FxDma::dmap,y
    lda f:Fx_DmaKindVmain,x
    sta a:FxDma::vmain,y
    lda f:Fx_DmaKindBbad,x
    sta a:FxDma::bbad,y
    tyx
    lda a:FxDma::kind,x
    cmp #FX_DMA_HDMA
    bne @done
@done:
    plb
    pla
    pla
    plp
    pld
    rts

; Releases DMA descriptor X (0 = nothing): uncounts its group (a count that would drop to 1 or
; below becomes 0); for FX_DMA_HDMA removes the channel mask (held in vmain) from fxHdmaChannels,
; clears its fxHdmaChannelUse byte and, for mask $80, fxHdmaChannel7Desc; then kind = 0.
; Frees no memory.
Fx_ReleaseDmaDescriptor:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    .i16
    cpx #$0000
    beq @done
    lda a:FxDma::group,x
    beq @checkHdma
    cmp #$20
    beq @uncountGroup
    bcs @checkHdma
@uncountGroup:
    dec a
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(fxDmaGroupCounts)
    tay
    sep #$20
    .a8
    lda a:$0000,y
    dec a
    cmp #$01
    beq @clampZero
    bcs @storeCount
@clampZero:
    lda #$00
@storeCount:
    sta a:$0000,y
@checkHdma:
    lda a:FxDma::kind,x
    cmp #FX_DMA_HDMA
    bne @clearType
    lda a:FxDma::vmain,x
    eor #$FF
    and a:.loword(fxHdmaChannels)
    sta a:.loword(fxHdmaChannels)
    lda a:FxDma::vmain,x
    phx
    rep #$20
    .a16
    and #$00FF
    tax
    jsr Fx_HighestSetBit
    and #$0007
    tax
    sep #$20
    .a8
    stz a:.loword(fxHdmaChannelUse),x
    plx
    lda a:FxDma::vmain,x
    cmp #$80
    bne @clearType
    stz a:.loword(fxHdmaChannel7Desc)
    stz a:.loword(fxHdmaChannel7Desc+1)
@clearType:
    stz a:FxDma::kind,x
@done:
    plb
    plp
    pld
    rts

; Queues a filled-in DMA descriptor X (0 = nothing): sets FX_DMA_QUEUED and appends it to
; fxDmaPending (fxDmaPendingCount + 1). FX_DMA_HDMA descriptors are programmed at once instead:
; DMAP / BBAD / source written at DMAP7 + 16 * (highest set bit of the channel mask in vmain),
; the mask ORed into fxHdmaChannels, fxHdmaChannel7Desc = X for mask $80.
Fx_SubmitDmaDescriptor:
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
    .i16
    cpx #$0000
    bne @haveDescriptor
    jmp @done
@haveDescriptor:
    stx z:$01
    lda a:FxDma::kind,x
    cmp #FX_DMA_HDMA
    beq @programHdma
    ora #FX_DMA_QUEUED
    sta a:FxDma::kind,x
    rep #$20
    .a16
    lda a:.loword(fxDmaPendingCount)
    asl a
    clc
    adc a:.loword(fxDmaPending)
    tax
    lda z:$01
    sta a:$0000,x
    sep #$20
    .a8
    inc a:.loword(fxDmaPendingCount)
    bra @done
@programHdma:
    lda a:FxDma::vmain,x
    rep #$20
    .a16
    and #$00FF
    tax
    jsr Fx_HighestSetBit
    asl a
    asl a
    asl a
    asl a
    tax
    ldy z:$01
    lda a:FxDma::dmap,y
    sta f:DMAP7,x
    lda a:FxDma::bbad,y
    sta f:BBAD7,x
    lda a:FxDma::source+2,y
    sta f:A1B7,x
    rep #$20
    lda a:FxDma::source,y
    sta f:A1TL7,x
    sep #$20
    .a8
    lda a:FxDma::vmain,y
    ora a:.loword(fxHdmaChannels)
    sta a:.loword(fxHdmaChannels)
    lda a:FxDma::vmain,y
    cmp #$80
    bne @done
    sty a:.loword(fxHdmaChannel7Desc)
@done:
    plb
    pla
    pla
    plp
    pld
    rts

; When the queue exists and has pending descriptors: runs it now if fxDmaImmediate is set,
; else schedules it for the NMI (Fx_ScheduleDmaQueue). Interrupts are off meanwhile.
Fx_KickDmaQueue:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    php
    sei
    ldx a:.loword(fxDmaDescriptors)
    beq @done
    lda a:.loword(fxDmaPendingCount)
    beq @done
    lda a:.loword(fxDmaImmediate)
    bne @runNow
    jsr Fx_ScheduleDmaQueue
    bra @done
@runNow:
    jsr Fx_RunDmaQueueNow
@done:
    inc a:.loword(fxFramesPending)
    plp
    dec a:.loword(fxFramesPending)
    plb
    plp
    pld
    rts

; Marks the queue to run at the next NMI: fxDmaRunCount = fxDmaPendingCount.
Fx_ScheduleDmaQueue:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:.loword(fxDmaPendingCount)
    sta a:.loword(fxDmaRunCount)
    plp
    pld
    rts

; Runs the queue at once (outside the NMI) and releases the descriptors.
Fx_RunDmaQueueNow:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    lda a:.loword(fxDmaPendingCount)
    sta a:.loword(fxDmaRunCount)
    jsr Fx_ExecuteDmaQueue
    jsr Fx_RetireDmaQueue
    rep #$20
    .a16
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Executes the first fxDmaRunCount descriptors of fxDmaPending on DMA channel 7, each with the
; dmap / bbad / vmain / source / size stored in it and the destination register chosen by kind
; (1 VRAM address, 2 CGRAM, 3 WRAM 24-bit, others OAM address); D = $4300 / $2100 meanwhile.
; After each transfer it stops once the vertical blank is over (scanline below $E0, HVBJOY bit 7
; clear or DASL7 not 0) and stores the number of loop steps run in fxDmaRunCount. HDMA descriptors
; never reach this queue.
Fx_ExecuteDmaQueue:
    phd
    php
    rep #$20
    .a16
    phb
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
    lda a:.loword(fxDmaRunCount)
    bne @haveQueue
    jmp @done
@haveQueue:
    phd
    lda #$4300
    tcd
    lda a:.loword(fxDmaRunCount)
    ldy a:.loword(fxDmaPending)
@nextDescriptor:
    pha
    phy
    ldx a:$0000,y
    phx
    sep #$20
    .a8
    lda #$00
    sta f:MDMAEN
    lda a:FxDma::dmap,x
    sta z:<DMAP7
    rep #$20
    .a16
    lda a:FxDma::bbad,x
    sta z:<BBAD7
    lda a:FxDma::source+1,x
    sta z:<A1TH7
    lda a:FxDma::size,x
    sta z:<DASL7
    plx
    lda #$2100
    tcd
    sep #$20
    .a8
    lda a:FxDma::vmain,x
    sta z:<VMAIN
    lda a:FxDma::kind,x
    and #$07
    dec a
    beq @setVramAddress
    dec a
    beq @setCgramAddress
    dec a
    beq @setWramAddress
    rep #$20
    .a16
    lda a:FxDma::dest,x
    sta z:<OAMADDL
    sep #$20
    .a8
    bra @startTransfer
@setWramAddress:
    lda a:FxDma::dest,x
    sta z:<WMADDL
    lda a:FxDma::dest+1,x
    sta z:<WMADDM
    lda a:FxDma::dest+2,x
    sta z:<WMADDH
    bra @startTransfer
@setCgramAddress:
    lda a:FxDma::dest,x
    sta z:<CGADD
    bra @startTransfer
@setVramAddress:
    rep #$20
    .a16
    lda a:FxDma::dest,x
    sta z:<VMADDL
    sep #$20
    .a8
@startTransfer:
    lda #$80
    sta f:MDMAEN
    nop
    nop
    nop
    nop
    rep #$20
    .a16
    ply
    iny
    iny
    lda #$4300
    tcd
    sep #$20
    .a8
    lda f:SLHV
    lda f:OPVCT
    xba
    lda f:OPVCT
    rep #$20
    .a16
    cmp #$E000
    bcc @outOfVblank
    lda f:HVBJOY
    bit #$0080
    beq @outOfVblank
    lda z:<DASL7
    bne @outOfVblank
    pla
    dec a
    beq @queueDone
    jmp @nextDescriptor
@queueDone:
    pld
    sep #$20
    .a8
    lda f:HVBJOY
    bit #$80
    bne @done
    lda a:.loword(fxDmaImmediate)
    bne @done
    dec a:.loword(fxDmaRunCount)
    lda #$00
    sta f:MDMAEN
    bra @done
@outOfVblank:
    stz z:<DASL7
    pla
    sec
    sbc a:.loword(fxDmaRunCount)
    .a16
    eor #$FFFF
    inc a
    sta a:.loword(fxDmaRunCount)
    pld
@done:
    rep #$20
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    plp
    pld
    rts

; Retires the fxDmaRunCount descriptors that have run: frees the source block of those with
; FX_DMA_FREE_SOURCE (Fx_Free), releases each (Fx_ReleaseDmaDescriptor), moves the rest of
; fxDmaPending to its start, fxDmaPendingCount -= fxDmaRunCount and fxDmaRunCount = 0.
Fx_RetireDmaQueue:
    phd
    php
    rep #$20
    .a16
    phb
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
    lda a:.loword(fxDmaRunCount)
    beq @done
    sta z:$01
    ldy a:.loword(fxDmaPending)
@nextDescriptor:
    phy
    ldx a:$0000,y
    lda a:FxDma::kind,x
    and #FX_DMA_FREE_SOURCE
    beq @release
    ldy a:FxDma::source,x
    tyx
    jsr Fx_Free
    ply
    phy
    ldx a:$0000,y
@release:
    jsr Fx_ReleaseDmaDescriptor
    ply
    iny
    iny
    dec z:$01
    bne @nextDescriptor
    lda a:.loword(fxDmaRunCount)
    asl a
    rep #$20
    and #$00FF
    clc
    adc a:.loword(fxDmaPending)
    tax
    lda a:.loword(fxDmaPendingCount)
    sec
    sbc a:.loword(fxDmaRunCount)
    sta a:.loword(fxDmaPendingCount)
    asl a
    ldy a:.loword(fxDmaPending)
    jsr Fx_CopyBytes
    stz a:.loword(fxDmaRunCount)
@done:
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    plp
    pld
    rts

; JSL Fx_StartFireballFar, RTS: a bank-C1 entry for the effect code; Fx_SpellKindHandlers kind 0.
Fx_StartFireballThunk:
    jsl Fx_StartFireballFar
    rts

; JSL Fx_StepFireballFar, RTS: a bank-C1 entry for the effect code; step handler stored by Fx_StartFireball.
Fx_StepFireballThunk:
    jsl Fx_StepFireballFar
    rts

; JSL Fx_FreeFireballFar, RTS: a bank-C1 entry for the effect code; end handler stored by Fx_StartFireball.
Fx_FreeFireballThunk:
    jsl Fx_FreeFireballFar
    rts

; JSL Fx_StartEvilGateFar, RTS: a bank-C1 entry for the effect code; Fx_SpellKindHandlers kind 2.
Fx_StartEvilGateThunk:
    jsl Fx_StartEvilGateFar
    rts

; JSL Fx_FreeEvilGateFar, RTS: a bank-C1 entry for the effect code; end handler stored by Fx_StartEvilGate.
Fx_FreeEvilGateThunk:
    jsl Fx_FreeEvilGateFar
    rts

; JSL Fx_StepEvilGateFar, RTS: a bank-C1 entry for the effect code; step handler stored by Fx_StartEvilGate.
Fx_StepEvilGateThunk:
    jsl Fx_StepEvilGateFar
    rts

; JSL Fx_StartTargetBurstsFar, RTS: a bank-C1 entry for the effect code; Fx_SpellKindHandlers kinds 1 and 5.
Fx_StartTargetBurstsThunk:
    jsl Fx_StartTargetBurstsFar
    rts

; End handler of a target burst: frees it (Fx_FreeTargetBurst).
Fx_EndTargetBurstHandler:
    jsl Fx_FreeTargetBurstFar
    rts

; Step handler of a target burst (Fx_StepTargetBurst).
Fx_StepTargetBurstHandler:
    jsl Fx_StepTargetBurstFar
    rts

; Far wrapper of Fx_StartTargetBursts.
Fx_StartTargetBurstsFar:
    jsr Fx_StartTargetBursts
    rtl

; Starts the bursts of a spell effect: loads a palette layer into slot 3 (Fx_LoadEffectFar of
; Fx_BurstEffects for kind 1, Fx_BurstData+124 for kind 3, +156 when repeat is set, else +140),
; then one target burst (Fx_AllocTargetBurst) per target into slots 0.. with the burst step/end
; handlers. For other kinds with repeat 0 every burst is on the caster and repeat is set to 1.
; In: Y = FxSpellEffect.
Fx_StartTargetBursts:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000A
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    sty z:$02
    stz z:$0A
    lda #$FF
    sta z:$09
    .i16
    ldx #.loword(Fx_BurstEffects)
    lda a:FxSpellEffect::kind,y
    cmp #$01
    beq @loadDefinition
    ldx #.loword(Fx_BurstEffects+16)
    cmp #$03
    beq @loadDefinition
    lda a:FxSpellEffect::repeat,y
    beq @perCaster
    ldx #.loword(Fx_BurstEffects+48)
    bra @loadDefinition
@perCaster:
    lda #$01
    sta z:$0A
    lda a:FxSpellEffect::caster+1,y
    and #$1E
    lsr a
    sta z:$09
    ldx #.loword(Fx_BurstEffects+32)
@loadDefinition:
    jsl Fx_LoadEffectFar
    stx z:$07
    ldy z:$02
    lda z:$0A
    sta a:FxSpellEffect::repeat,y
    rep #$20
    .a16
    txa
    ldx z:$02
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::arg,x
    lda #$0000
    sta a:FxSpellEffect::frameLimit,x
    lda #.loword(Fx_StepPaletteLayer)
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::stepHandler,x
    lda #.loword(Fx_EndPaletteLayer)
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::endHandler,x
    sep #$20
    .a8
    lda a:FxSpellEffect::targetCount,x
    sta z:$01
@nextTarget:
    stx z:$04
    lda z:$09
    cmp #$FF
    bne @haveTarget
    lda a:FxEffectSlot::target,x
@haveTarget:
    ldx z:$07
    jsr Fx_AllocTargetBurst
    rep #$20
    .a16
    txa
    ldx z:$04
    sta a:FxEffectSlot::arg,x
    lda #.loword(Fx_StepTargetBurstHandler)
    sta a:FxEffectSlot::stepHandler,x
    lda #.loword(Fx_EndTargetBurstHandler)
    sta a:FxEffectSlot::endHandler,x
    clc
    txa
    adc #$0008
    tax
    sep #$20
    .a8
    dec z:$01
    bne @nextTarget
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; Allocates a target burst: a zeroed $3A-byte record, the target's position at +$34
; (Fx_GetActorPositionFar), burstsLeft 20, both half frames 10 (so both start at once) and two
; lists of 10 sprites (+0 and +$1A) in palette colourSelect bits 4-6 of the layer.
; In: A = target, X = palette layer. Out: X = burst.
Fx_AllocTargetBurst:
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
    lda $03,s
    sep #$20
    .a8
    sta z:$01
    lda a:FxPaletteLayer::colourSelect,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:$04
    ldx #$003A
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:$02
    clc
    rep #$20
    .a16
    txa
    adc #$0034
    tax
    sep #$20
    .a8
    lda z:$01
    jsl Fx_GetActorPositionFar
    ldx z:$02
    lda #$14
    sta a:FxTargetBurst::burstsLeft,x
    lda #$0A
    sta a:FxTargetBurst::frame,x
    sta a:FxTargetBurst::frame2,x
    lda z:$04
    xba
    lda #$0A
    jsl Fx_AllocSpriteListFar
    rep #$20
    .a16
    lda z:$02
    clc
    adc #$001A
    tax
    sep #$20
    .a8
    lda z:$04
    xba
    lda #$0A
    jsl Fx_AllocSpriteListFar
    ldx z:$02
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Far wrapper of Fx_FreeTargetBurst.
Fx_FreeTargetBurstFar:
    jsr Fx_FreeTargetBurst
    rtl

; Frees target burst X: its two sprite lists and the record.
Fx_FreeTargetBurst:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    stx z:$01
    lda #$000A
    jsl Fx_FreeSpriteListFar
    lda z:$01
    clc
    adc #$001A
    tax
    lda #$000A
    jsl Fx_FreeSpriteListFar
    ldx z:$01
    jsl Fx_FreeFar
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Draws one half of a burst (10 sprites from X) at its position with the frame's pieces
; (Fx_BurstFrames + frame * 20). In: X = FxBurstHalf.
Fx_DrawBurstFrame:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    sep #$20
    .a8
    lda a:FxBurstHalf::frame,x
    sta z:$01
    asl a
    asl a
    clc
    adc z:$01
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    clc
    adc #.loword(Fx_BurstFrames)
    sec
    sbc #.loword(Fx_EffectData)
    txy
    tax
    lda a:FxBurstHalf::posY,y
    pha
    lda a:FxBurstHalf::posX,y
    pha
    sep #$20
    .a8
    lda #$0A
    sta z:$04
@loop:
    sty z:$02
    jsl Fx_SetSpriteFromFrameFar
    ldy z:$02
    iny
    iny
    dec z:$04
    bne @loop
    ply
    ply
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Restarts a burst half at a random place within +-32 pixels of the target position and with a
; random start delay of 0-3 frames (frame = -n). In: X = FxBurstHalf, Y = FxPosition.
Fx_RandomizeBurst:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:$01
    sty z:$03
    lda #$0040
    jsl Fx_RandomBelowFar
    sec
    sbc #$0020
    ldy z:$03
    clc
    adc a:FxPosition::posX,y
    ldx z:$01
    sta a:FxBurstHalf::posX,x
    lda #$0040
    jsl Fx_RandomBelowFar
    sec
    sbc #$0020
    ldy z:$03
    clc
    adc a:FxPosition::posY,y
    ldx z:$01
    sta a:FxBurstHalf::posY,x
    sep #$20
    .a8
    lda #$04
    jsl Fx_RandomBelowFar
    eor #$FF
    inc a
    ldx z:$01
    sta a:FxBurstHalf::frame,x
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Far wrapper of Fx_StepTargetBurst.
Fx_StepTargetBurstFar:
    jsr Fx_StepTargetBurst
    rtl

; Advances a burst one frame, one half per call in turn: a half whose frame passed 9 restarts
; (Fx_RandomizeBurst) and costs one of burstsLeft; the last ones park at frame $80. In: X = burst.
; Out: A = $FF while burstsLeft is not 0, else 0.
Fx_StepTargetBurst:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    sep #$20
    .a8
    lda a:FxTargetBurst::burstsLeft,x
    beq @return
    stx z:$01
    lda a:FxTargetBurst::phase,x
    eor #$FF
    sta a:FxTargetBurst::phase,x
    beq @secondHalf
    clc
    rep #$20
    .a16
    txa
    adc #$001A
    tax
    sep #$20
    .a8
@secondHalf:
    stx z:$03
@loop:
    lda a:FxBurstHalf::frame,x
    bmi @nextFrame
    cmp #$0A
    bcc @drawFrame
    ldy z:$01
    lda a:FxTargetBurst::burstsLeft,y
    dec a
    sta a:FxTargetBurst::burstsLeft,y
    cmp #$02
    bcc @lastBurst
    clc
    rep #$20
    .a16
    tya
    adc #$0034
    tay
    sep #$20
    .a8
    jsr Fx_RandomizeBurst
    ldx z:$03
    bra @loop
@lastBurst:
    lda #$80
    sta a:FxBurstHalf::frame,x
    bra @nextFrame
@drawFrame:
    jsr Fx_DrawBurstFrame
    ldx z:$03
@nextFrame:
    inc a:FxBurstHalf::frame,x
    ldx z:$01
    lda a:FxTargetBurst::burstsLeft,x
    beq @return
    lda #$FF
@return:
    sta $04,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Far wrapper: JSR Fx_AllocFilled, RTL (for the effect code in D3/DC).
Fx_AllocFilledFar:
    jsr Fx_AllocFilled
    rtl

; Far wrapper: JSR Fx_Free, RTL.
Fx_FreeFar:
    jsr Fx_Free
    rtl

; Far wrapper: JSR Fx_AllocSprite, RTL.
Fx_AllocSpriteFar:
    jsr Fx_AllocSprite
    rtl

; Far wrapper: JSR Fx_DrawSprite, RTL.
Fx_DrawSpriteFar:
    jsr Fx_DrawSprite
    rtl

; Far wrapper: JSR Fx_FreeSprite, RTL.
Fx_FreeSpriteFar:
    jsr Fx_FreeSprite
    rtl

; Far wrapper: JSR Fx_HideSprite, RTL.
Fx_HideSpriteFar:
    jsr Fx_HideSprite
    rtl

; Far wrapper: JSR Fx_LoadEffect, RTL.
Fx_LoadEffectFar:
    jsr Fx_LoadEffect
    rtl

; Far wrapper of Fx_SetSpriteFromFrame: pushes the two words the far caller left on the stack (read
; through D = S + 1 at $08 / $0A) as its stack arguments, calls it, drops them, restores P and D. RTL.
Fx_SetSpriteFromFrameFar:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    lda z:$0A
    pha
    lda z:$08
    pha
    jsr Fx_SetSpriteFromFrame
    pla
    pla
    sep #$20
    .a8
    sta $01,s
    pla
    plp
    pld
    rtl

; Far wrapper: JSR Fx_GetActorPosition, RTL.
Fx_GetActorPositionFar:
    jsr Fx_GetActorPosition
    rtl

; Far wrapper: JSR Fx_AllocSpriteList, RTL.
Fx_AllocSpriteListFar:
    jsr Fx_AllocSpriteList
    rtl

; Far wrapper: JSR Fx_FreeSpriteList, RTL.
Fx_FreeSpriteListFar:
    jsr Fx_FreeSpriteList
    rtl

; Far wrapper: JSR Fx_PlaySound, RTL.
Fx_PlaySoundFar:
    jsr Fx_PlaySound
    rtl

; Far wrapper: JSR Fx_ScaleByteByCosine, RTL.
Fx_ScaleByteByCosineFar:
    jsr Fx_ScaleByteByCosine
    rtl

; Far wrapper: JSR Fx_ScaleByteBySine, RTL.
Fx_ScaleByteBySineFar:
    jsr Fx_ScaleByteBySine
    rtl

; Far wrapper: JSR Fx_ScaleBySine, RTL.
Fx_ScaleBySineFar:
    jsr Fx_ScaleBySine
    rtl

; Far wrapper: JSR Fx_ScaleByCosine, RTL.
Fx_ScaleByCosineFar:
    jsr Fx_ScaleByCosine
    rtl

; Far wrapper: JSR Fx_RandomBelow, RTL.
Fx_RandomBelowFar:
    jsr Fx_RandomBelow
    rtl

; Far wrapper: JSR Fx_NewRegisterWrite, RTL.
Fx_NewRegisterWriteFar:
    jsr Fx_NewRegisterWrite
    rtl

; Far wrapper: JSR Fx_SubmitRegisterWrite, RTL.
Fx_SubmitRegisterWriteFar:
    jsr Fx_SubmitRegisterWrite
    rtl

; JSL Fx_StartFireBouquetFar, RTS: a bank-C1 entry for the effect code; Fx_SpellKindHandlers kind 4.
Fx_StartFireBouquetThunk:
    jsl Fx_StartFireBouquetFar
    rts

; JSL Fx_FreeFireBouquetFar, RTS: a bank-C1 entry for the effect code; end handler stored by Fx_StartFireBouquet.
Fx_FreeFireBouquetThunk:
    jsl Fx_FreeFireBouquetFar
    rts

; JSL Fx_StepFireBouquetFar, RTS: a bank-C1 entry for the effect code; step handler stored by Fx_StartFireBouquet.
Fx_StepFireBouquetThunk:
    jsl Fx_StepFireBouquetFar
    rts

; Installs Fx_Nmi: saves the 4 NMI vector bytes (fxSavedNmiVector), writes a JML Fx_Nmi in their
; place, increments fxNmiDepth, sets VTIME = $C0 and clears RDNMI. Every call saves and rewrites
; the vector (a second call would save the JML itself).
Fx_InstallNmiHandler:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$00C0
    sta f:VTIMEL
    lda f:nmiVector
    sta a:.loword(fxSavedNmiVector)
    lda f:nmiVector+2
    sta a:.loword(fxSavedNmiVector+2)
    sep #$20
    .a8
    lda #$5C
    sta f:nmiVector
    lda #.lobyte(Fx_Nmi)
    sta f:nmiVector+1
    lda #.hibyte(Fx_Nmi)
    sta f:nmiVector+2
    lda #.bankbyte(Fx_Nmi)
    sta f:nmiVector+3
    inc a:.loword(fxNmiDepth)
    lda f:RDNMI
    plb
    plp
    pld
    rts

; Restores the saved NMI vector when fxNmiDepth drops to 0 (or is already 0).
Fx_RestoreNmiHandler:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda a:.loword(fxNmiDepth)
    beq @restore
    dec a:.loword(fxNmiDepth)
    bne @done
@restore:
    rep #$20
    .a16
    lda a:.loword(fxSavedNmiVector)
    sta f:nmiVector
    lda a:.loword(fxSavedNmiVector+2)
    sta f:nmiVector+2
    sep #$20
    .a8
@done:
    plb
    plp
    pld
    rts

; NMI handler of the effect engine: copies the TM / TS / BGMODE shadows, then, while fxNmiDepth is
; not 0 and no frame is pending (fxFramesPending 0), under forced blank: kicks and executes the DMA
; queue, writes the queued PPU registers, then retires the queue, commits the register shadows,
; queues the OAM upload and a CGRAM upload of colours 0-11 from bgPaletteShadow; fxFramesPending + 1.
; Clears nmiRequest. RTI.
Fx_Nmi:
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
    rep #$20
    .a16
    pha
    phx
    phy
    sep #$20
    .a8
    lda f:tmShadow
    sta f:TM
    lda f:tsShadow
    sta f:TS
    lda f:bgModeShadow
    sta f:BGMODE
    lda a:.loword(fxNmiDepth)
    beq @done
    lda a:.loword(fxFramesPending)
    bne @countFrame
    lda f:RDNMI
    lda #$00
    sta f:nmiRequest
    lda #$80
    sta f:INIDISP
    jsr Fx_KickDmaQueue
    jsr Fx_ExecuteDmaQueue
    jsr Fx_WriteQueuedRegisters
    lda #$0F
    sta f:INIDISP
    jsr Fx_RetireDmaQueue
    jsr Fx_CommitRegisterShadows
    jsr Fx_QueueOamUpload
    lda #FX_DMA_CGRAM
    jsr Fx_AllocDmaDescriptor
    stz a:FxDma::source+2,x
    stz a:FxDma::dest,x
    rep #$20
    .a16
    lda #$0600
    sta a:FxDma::source,x
    lda #$0018
    sta a:FxDma::size,x
    jsr Fx_SubmitDmaDescriptor
@countFrame:
    inc a:.loword(fxFramesPending)
@done:
    rep #$20
    ply
    plx
    pla
    plb
    plp
    pld
    rti

; Waits for the next Fx_Nmi frame: fxWaitingForFrame + 1 while waiting, then consumes one
; fxFramesPending.
Fx_WaitFrame:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    inc a:.loword(fxWaitingForFrame)
@wait:
    lda f:TIMEUP
    lda a:.loword(fxFramesPending)
    beq @wait
    dec a:.loword(fxFramesPending)
    dec a:.loword(fxWaitingForFrame)
    plb
    plp
    pld
    rts

; Calls Gfx_ExpandTilesWithColorSet (Stub_Gfx_ExpandTilesWithColorSet) with DB = $D4, D = 0 and X - $2000;
; A is passed through. Used by Fx_LoadEffect. Saves D, P and DB.
Fx_ExpandEffectTiles:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$D4
    pha
    plb
    pla
    rep #$20
    .a16
    pha
    lda #$0000
    tcd
    sec
    txa
    sbc #$2000
    tax
    pla
    sep #$20
    .a8
    jsl Stub_Gfx_ExpandTilesWithColorSet
    plb
    plp
    pld
    rts

; A zero word used as a DMA source to clear VRAM.
Fx_ZeroWord:
    .word $0000

; Queues VRAM blocks as DMA descriptors from the 3-byte list at Y (bank of Fx_EffectData):
; byte 0 = VRAM word $7000 + 16 * n; byte 1 = source X + 32 * n in bank $7E, or $FF to clear
; the block (fixed source Fx_ZeroWord); byte 2 bits 0-6 = size in 32-byte units, bit 7 = read the
; block from VRAM into the source instead (dmap $81, bbad $39). In: A low byte = block count,
; X = source base, Y = list.
Fx_QueueVramBlocks:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda $05,s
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
    stx z:$03
    and #$00FF
    sta z:$01
    tya
    sec
    sbc #.loword(Fx_EffectData)
    tax
@nextBlock:
    stx z:$05
    lda #FX_DMA_VRAM
    jsr Fx_AllocDmaDescriptor
    txy
    ldx z:$05
    lda f:Fx_EffectData,x
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$7000
    sta a:FxDma::dest,y
    lda f:Fx_EffectData+1,x
    and #$00FF
    cmp #$00FF
    beq @clearBlock
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$03
    sta a:FxDma::source,y
    sep #$20
    .a8
    lda f:Fx_EffectData+2,x
    and #$80
    beq @setSourceBank
    lda #$81
    sta a:FxDma::dmap,y
    lda #$39
    sta a:FxDma::bbad,y
@setSourceBank:
    lda #$7E
    sta a:FxDma::source+2,y
    rep #$20
    .a16
    bra @setSize
@clearBlock:
    lda #.loword(Fx_ZeroWord)
    sta a:FxDma::source,y
    sep #$20
    .a8
    lda #.bankbyte(Fx_ZeroWord)
    sta a:FxDma::source+2,y
    lda #$09
    sta a:FxDma::dmap,y
    rep #$20
    .a16
@setSize:
    lda f:Fx_EffectData+2,x
    and #$007F
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:FxDma::size,y
    tyx
    jsr Fx_SubmitDmaDescriptor
    ldx z:$05
    inx
    inx
    inx
    dec z:$01
    beq @done
    jmp @nextBlock
@done:
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Frees the palettes of the words at X whose bit is set in the mask (Fx_FreePalette) and clears
; those words. In: A low byte = mask (bit 0 = first word), X = word array.
Fx_FreePalettesByMask:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    sep #$20
    .a8
    sta z:$01
    phx
    dex
    dex
@nextBit:
    inx
    inx
    lsr z:$01
    bcc @bitClear
    ldy a:$0000,x
    beq @nextBit
    phx
    tyx
    jsr Fx_FreePalette
    plx
    stz a:$0000,x
    stz a:$0001,x
    bra @nextBit
@bitClear:
    bne @nextBit
    plx
    pla
    plp
    pld
    rts

; Picks palettes for a set-up object target (actor = slot 0 target): allocates 8 palettes with
; Fx_AllocPalette(0) and 8 with (8), gives the layer the 9th (13th when the effect argument is
; $C0 or more), then the ones the object's 4 paletteRows bytes name, and frees the rest.
; In: A = effect argument, X = FxPaletteLayer, Y = FxSpellEffect.
Fx_PickSetupObjPalettes:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    lda $0C,s
    sep #$20
    .a8
    sta z:$01
    stx z:$02
    sty z:$04
    lda a:FxSpellEffect::slots+FxEffectSlot::target,y
    rep #$20
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    sta z:$08
    ldx #$0020
    lda #$0000
    jsr Fx_AllocFilled
    stx z:$06
    lda #$0008
    sta z:$0A
@allocLow:
    stx z:$0C
    lda #$0000
    jsr Fx_AllocPalette
    txa
    ldx z:$0C
    sta a:$0000,x
    inx
    inx
    dec z:$0A
    bne @allocLow
    lda #$0008
    sta z:$0A
@allocHigh:
    stx z:$0C
    lda #$0008
    jsr Fx_AllocPalette
    txa
    ldx z:$0C
    sta a:$0000,x
    inx
    inx
    dec z:$0A
    bne @allocHigh
    ldx z:$06
    ldy z:$02
    lda z:$01
    and #$00FF
    cmp #$00C0
    bcc @argBelowC0
    lda a:$0018,x
    sta a:FxPaletteLayer::palettes,y
    stz a:$0018,x
    bra @copyRows
@argBelowC0:
    lda a:$0010,x
    sta a:FxPaletteLayer::palettes,y
    stz a:$0010,x
@copyRows:
    iny
    iny
    sty z:$0C
    lda #$0004
    sta z:$0A
@nextRow:
    ldx z:$08
    lda a:SetupObject::paletteRows,x
    inx
    stx z:$08
    and #$00FF
    beq @skipRow
    asl a
    clc
    adc z:$06
    tax
    lda a:$0000,x
    beq @skipRow
    sta a:$0000,y
    iny
    iny
    stz a:$0000,x
@skipRow:
    dec z:$0A
    bne @nextRow
    ldy z:$06
    lda #$0010
    sta z:$0A
@freeUnused:
    ldx a:$0000,y
    beq @nextSlot
    phy
    jsr Fx_FreePalette
    ply
@nextSlot:
    iny
    iny
    dec z:$0A
    bne @freeUnused
    tsc
    clc
    adc #$000D
    tcs
    plp
    pld
    rts

; Picks palettes for any other target: allocates 8 palettes (Fx_AllocPalette(8)) into the layer;
; with an effect argument of $C0 or more frees slots 0 and 5-7 and moves slot 4 to 0 and 1-3 to
; 5-7; frees slots 1-4; then gives each target the palette of slot 4 + (target & 7) - 2 (moved up
; behind slot 0) and frees what is left of slots 4-7 (Fx_FreePalettesByMask).
; In: A = effect argument, X = FxPaletteLayer, Y = FxSpellEffect.
Fx_PickActorPalettes:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    lda $0A,s
    sep #$20
    .a8
    stx z:$02
    sty z:$04
    sta z:$01
    rep #$20
    .a16
    lda #$0008
    sta z:$08
@allocPalette:
    stx z:$06
    lda #$0008
    jsr Fx_AllocPalette
    txa
    ldx z:$06
    sta a:$0000,x
    inx
    inx
    dec z:$08
    bne @allocPalette
    ldx z:$02
    lda z:$01
    and #$00FF
    cmp #$00C0
    bcc @freeSlots1To4
    lda #$00E1
    jsr Fx_FreePalettesByMask
    lda a:FxPaletteLayer::palettes+8,x
    sta a:FxPaletteLayer::palettes,x
    lda a:FxPaletteLayer::palettes+2,x
    sta a:FxPaletteLayer::palettes+10,x
    lda a:FxPaletteLayer::palettes+4,x
    sta a:FxPaletteLayer::palettes+12,x
    lda a:FxPaletteLayer::palettes+6,x
    sta a:FxPaletteLayer::palettes+14,x
    stz a:FxPaletteLayer::palettes+2,x
    stz a:FxPaletteLayer::palettes+4,x
    stz a:FxPaletteLayer::palettes+6,x
    stz a:FxPaletteLayer::palettes+8,x
@freeSlots1To4:
    lda #$001E
    jsr Fx_FreePalettesByMask
    ldy z:$02
    iny
    iny
    ldx z:$04
    lda a:FxSpellEffect::targetCount,x
    and #$00FF
    sta z:$08
@nextTarget:
    stx z:$0A
    lda a:FxEffectSlot::target,x
    and #$0007
    dec a
    dec a
    asl a
    clc
    adc z:$02
    tax
    lda a:$0008,x
    beq @skipTarget
    sta a:$0000,y
    stz a:$0008,x
    iny
    iny
@skipTarget:
    lda z:$0A
    clc
    adc #$0008
    tax
    dec z:$08
    bne @nextTarget
    ldx z:$02
    lda #$00F0
    jsr Fx_FreePalettesByMask
    tsc
    clc
    adc #$000B
    tcs
    plp
    pld
    rts
