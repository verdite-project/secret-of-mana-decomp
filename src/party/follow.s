; party/follow.s
; C0:EE8C-C0:F1AE  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Party_FollowLeader, Party_GatherToTrigger

; Makes the two followers walk after the leader. The leader is the trigger character while
; eventGatherPending, else (only when partyScriptControl is 0) the first character in the masks of
; controllerCharMask bytes 0-2; none: no-op. Sets leaderActor, followLeaderX/Y/Speed and the
; follow gap ($40 on each axis, 0 on the other axis while the leader moves along one axis only, none while gathering
; or with the leader's layerFlags bit 3). Each follower that is free (no controller, actionKind,
; effectState or aiMoveActive, unless partyScriptControl and eventGatherPending both have bit 7), active and
; with moveTimer 0 gets Party_ComputeFollowSpeed's speed; after 6 blocked frames (blockedStepCount)
; it steers instead (Party_SteerFollowerAroundObstacle). The gap doubles for the second follower only when the first
; follower passed those tests this frame (got a speed or steered); otherwise the second keeps the $40 gap.
Party_FollowLeader:
    sep #$20
    .a8
    lda z:eventGatherPending
    beq @notGathering
    lda z:eventTriggerActor+1
    and #$07
    beq @leader0
    cmp #$02
    beq @leader1
    bra @leader2
@notGathering:
    lda z:partyScriptControl
    beq @controller0
    rts
@controller0:
    lda z:controllerCharMask
    and #$0F
    beq @controller1
    lsr a
    bcs @leader0
    lsr a
    bcs @leader1
    bra @leader2
@controller1:
    lda z:controllerCharMask+1
    and #$0F
    beq @controller2
    lsr a
    bcs @leader0
    lsr a
    bcs @leader1
    bra @leader2
@controller2:
    lda z:controllerCharMask+2
    and #$0F
    beq @noController
    lsr a
    bcs @leader0
    lsr a
    bcs @leader1
    bra @leader2
@noController:
    rts
@leader0:
    rep #$30
    .a16
    .i16
    ldx #$0000
    ldy #$0200
    sty z:followSecondActor
    ldy #$0400
    lda #$0000
    bra @setLeader
@leader1:
    rep #$30
    ldx #$0200
    ldy #$0400
    sty z:followSecondActor
    ldy #$0000
    lda #$0200
    bra @setLeader
@leader2:
    rep #$30
    ldx #$0400
    ldy #$0200
    sty z:followSecondActor
    ldy #$0000
    lda #$0400
@setLeader:
    sta z:leaderActor
    stx z:followLeaderUnread
    lda a:.loword(actors+Actor::xPos),x
    sta z:followLeaderX
    lda a:.loword(actors+Actor::yPos),x
    sta z:followLeaderY
    lda a:.loword(actors+Actor::xSpeed),x
    and #$7F7F
    sta z:followLeaderSpeed
    lda z:eventGatherPending
    bne @noGap
    lda a:.loword(actors+Actor::layerFlags),x
    and #$0008
    beq @setGap
@noGap:
    stz z:followGapX
    stz z:followGapY
    bra @firstFollower
@setGap:
    lda #$0040
    sta z:followGapX
    lda #$0040
    sta z:followGapY
    lda z:followLeaderSpeed
    beq @firstFollower
    and #$007F
    beq @leaderNotMovingX
    lda z:followLeaderSpeed
    and #$7F00
    bne @firstFollower
    stz z:followGapY
    bra @firstFollower
@leaderNotMovingX:
    lda z:followLeaderSpeed
    and #$7F00
    beq @firstFollower
    stz z:followGapX
@firstFollower:
    sep #$20
    .a8
    lda z:partyScriptControl
    and z:eventGatherPending
    bmi @firstSlotCheck
    lda a:.loword(actors+Actor::controllerMask),y
    ora a:.loword(actors+Actor::actionKind),y
    ora a:.loword(actors+Actor::effectState),y
    ora a:.loword(actors+Actor::aiMoveActive),y
    bne @secondFollower
@firstSlotCheck:
    lda a:.loword(actors+Actor::slotState),y
    beq @secondFollower
    bmi @secondFollower
    lda a:.loword(actors+Actor::moveTimer),y
    bne @secondFollower
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),y
    sta z:followerX
    lda a:.loword(actors+Actor::yPos),y
    sta z:followerY
    phy
    jsr Party_ComputeFollowSpeed
    rep #$30
    ply
    lda z:followSpeed
    bne @firstMoving
    sta a:.loword(actors+Actor::xSpeed),y
    sep #$20
    .a8
    sta a:.loword(actors+Actor::blockedStepCount),y
    bra @widenGap
@firstMoving:
    sep #$20
    lda a:.loword(actors+Actor::blockedStepCount),y
    cmp #$06
    bcc @firstSetSpeed
    lda #$00
    sta a:.loword(actors+Actor::blockedStepCount),y
    jsl Party_SteerFollowerAroundObstacle
    bra @widenGap
@firstSetSpeed:
    rep #$20
    .a16
    lda z:followSpeed
    sta a:.loword(actors+Actor::xSpeed),y
@widenGap:
    rep #$20
    lda z:followGapX
    beq @widenGapY
    lda #$0080
    sta z:followGapX
@widenGapY:
    lda z:followGapY
    beq @secondFollower
    lda #$0080
    sta z:followGapY
@secondFollower:
    rep #$30
    ldy z:followSecondActor
    sep #$20
    .a8
    lda z:partyScriptControl
    and z:eventGatherPending
    bmi @secondSlotCheck
    lda a:.loword(actors+Actor::controllerMask),y
    ora a:.loword(actors+Actor::actionKind),y
    ora a:.loword(actors+Actor::effectState),y
    ora a:.loword(actors+Actor::aiMoveActive),y
    bne @done
@secondSlotCheck:
    lda a:.loword(actors+Actor::slotState),y
    beq @done
    bmi @done
    lda a:.loword(actors+Actor::moveTimer),y
    bne @done
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),y
    sta z:followerX
    lda a:.loword(actors+Actor::yPos),y
    sta z:followerY
    phy
    jsr Party_ComputeFollowSpeed
    rep #$30
    ply
    lda z:followSpeed
    bne @secondMoving
    sta a:.loword(actors+Actor::xSpeed),y
    sep #$20
    .a8
    sta a:.loword(actors+Actor::blockedStepCount),y
    bra @done
@secondMoving:
    sep #$20
    lda a:.loword(actors+Actor::blockedStepCount),y
    cmp #$06
    bcc @secondSetSpeed
    lda #$00
    sta a:.loword(actors+Actor::blockedStepCount),y
    jsl Party_SteerFollowerAroundObstacle
    rts
@secondSetSpeed:
    rep #$20
    .a16
    lda z:followSpeed
    sta a:.loword(actors+Actor::xSpeed),y
@done:
    rts

; Gathers the party on the trigger character (eventTriggerActor) before an event runs: clears
; aiMoveActive of the three characters, and for each other character that is uncontrolled (or always when
; partyScriptControl bit 7) calls a Gather_Require* check, which returns straight to
; Party_UpdateCharacters (pops this routine's return) while that character is not yet on the
; trigger character's spot. Once all are there: clears eventGatherPending, copies the trigger
; character's facing, layerFlags and groundAttr to all three and, outside a map change, zeroes their
; x/y speeds. A 8-bit on entry; 16-bit at the exit that zeroes the speeds.
Party_GatherToTrigger:
    stz a:.loword(actors+Actor::aiMoveActive)
    stz a:.loword(actors+$200+Actor::aiMoveActive)
    stz a:.loword(actors+$400+Actor::aiMoveActive)
    lda z:eventTriggerActor+1
    bne @triggerNotSlot0
    bit z:partyScriptControl
    bmi @gather1To0
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::controllerMask)
    bne @check2To0
@gather1To0:
    jsr Gather_RequireSlot1WithSlot0
@check2To0:
    bit z:partyScriptControl
    bmi @gather2To0
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::controllerMask)
    bne @gatheredTo0
@gather2To0:
    jsr Gather_RequireSlot2WithSlot0
@gatheredTo0:
    stz z:eventGatherPending
    bra @copyTriggerState
@triggerNotSlot0:
    .a8
    cmp #$02
    bne @trigger2
    bit z:partyScriptControl
    bmi @gather0To1
    lda a:.loword(actors+Actor::controllerMask)
    bne @check2To1
@gather0To1:
    jsr Gather_RequireSlot0WithSlot1
@check2To1:
    bit z:partyScriptControl
    bmi @gather2To1
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::controllerMask)
    bne @gatheredTo1
@gather2To1:
    jsr Gather_RequireSlot2WithSlot1
@gatheredTo1:
    stz z:eventGatherPending
    bra @copyTriggerState
@trigger2:
    bit z:partyScriptControl
    bmi @gather0To2
    lda a:.loword(actors+Actor::controllerMask)
    bne @check1To2
@gather0To2:
    jsr Gather_RequireSlot0WithSlot2
@check1To2:
    bit z:partyScriptControl
    bmi @gather1To2
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::controllerMask)
    bne @gatheredTo2
@gather1To2:
    jsr Gather_RequireSlot1WithSlot2
@gatheredTo2:
    stz z:eventGatherPending
@copyTriggerState:
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::facing),x
    sta a:.loword(actors+Actor::facing)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::facing)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::facing)
    lda a:.loword(actors+Actor::layerFlags),x
    sta a:.loword(actors+Actor::layerFlags)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::layerFlags)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::layerFlags)
    lda a:.loword(actors+Actor::groundAttr),x
    sta a:.loword(actors+Actor::groundAttr)
    sta a:.loword(actors+$200+Actor::groundAttr)
    sta a:.loword(actors+$400+Actor::groundAttr)
    lda z:mapChangeState
    bne @return
    rep #$20
    .a16
    stz a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    stz a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    stz a:.loword(actors+Actor::xSpeed)
@return:
    rts

; Gather check: if character 0 is active, tests it against character 1's spot
; (Gather_ComparePosSlots0And1, bpl into the next routine); absent: plain rts.
Gather_RequireSlot0WithSlot1:
    lda a:.loword(actors+Actor::slotState)
    beq @absent
    bpl Gather_ComparePosSlots0And1
@absent:
    rts

; Gather check: if character 1 is active, tests whether characters 0 and 1 stand on the same spot.
Gather_RequireSlot1WithSlot0:
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::slotState)
    beq Gather_Slots0And1Done
    bmi Gather_Slots0And1Done

; Compares characters 0 and 1: when xPos or yPos differ (low bytes only, A is 8-bit) it pulls two
; bytes (the return into Party_GatherToTrigger), so the rts goes to that routine's caller.
Gather_ComparePosSlots0And1:
    lda a:.loword(actors+Actor::xPos)
    cmp a:.loword(actors+1*.sizeof(Actor)+Actor::xPos)
    bne @notThere
    lda a:.loword(actors+Actor::yPos)
    cmp a:.loword(actors+1*.sizeof(Actor)+Actor::yPos)
    beq Gather_Slots0And1Done
@notThere:
    pla
    pla

; Shared rts of the slot 0/1 gather checks.
Gather_Slots0And1Done:
    rts

; Gather check: if character 0 is active, tests it against character 2's spot
; (Gather_ComparePosSlots0And2, bpl into the next routine).
Gather_RequireSlot0WithSlot2:
    lda a:.loword(actors+Actor::slotState)
    beq @absent
    bpl Gather_ComparePosSlots0And2
@absent:
    rts

; Gather check: if character 2 is active, tests whether characters 0 and 2 stand on the same spot.
Gather_RequireSlot2WithSlot0:
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::slotState)
    beq Gather_Slots0And2Done
    bmi Gather_Slots0And2Done

; Compares characters 0 and 2 (low bytes of xPos, yPos): when they differ, pops the return into
; Party_GatherToTrigger, as Gather_ComparePosSlots0And1.
Gather_ComparePosSlots0And2:
    lda a:.loword(actors+Actor::xPos)
    cmp a:.loword(actors+2*.sizeof(Actor)+Actor::xPos)
    bne @notThere
    lda a:.loword(actors+Actor::yPos)
    cmp a:.loword(actors+2*.sizeof(Actor)+Actor::yPos)
    beq Gather_Slots0And2Done
@notThere:
    pla
    pla

; Shared rts of the slot 0/2 gather checks.
Gather_Slots0And2Done:
    rts

; Gather check: if character 1 is active, tests it against character 2's spot
; (Gather_ComparePosSlots1And2, bpl into the next routine).
Gather_RequireSlot1WithSlot2:
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::slotState)
    beq @absent
    bpl Gather_ComparePosSlots1And2
@absent:
    rts

; Gather check: if character 2 is active, tests whether characters 1 and 2 stand on the same spot.
Gather_RequireSlot2WithSlot1:
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::slotState)
    beq Gather_Slots1And2Done
    bmi Gather_Slots1And2Done

; Compares characters 1 and 2 (low bytes of xPos, yPos): when they differ, pops the return into
; Party_GatherToTrigger, as Gather_ComparePosSlots0And1.
Gather_ComparePosSlots1And2:
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::xPos)
    cmp a:.loword(actors+2*.sizeof(Actor)+Actor::xPos)
    bne @notThere
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::yPos)
    cmp a:.loword(actors+2*.sizeof(Actor)+Actor::yPos)
    beq Gather_Slots1And2Done
@notThere:
    pla
    pla

; Shared rts of the slot 1/2 gather checks.
Gather_Slots1And2Done:
    rts

; Follow speed of one follower toward the leader's current position (followLeaderX/Y), per axis:
; d = leader - follower, taken the short way round the layer; no step while 2|d| <= the follow gap;
; else speed = |d| - gap / 2 when that is 1-3, otherwise the leader's speed on that axis (at least
; 3), with the sign toward the leader. In: followerX/Y, followLeaderX/Y/Speed, followGapX/Y.
; Out: followSpeed (x byte, y byte, sign-magnitude), carry set. X 8-bit; A 8-bit except on the zero y-step exit (A still 16-bit).
Party_ComputeFollowSpeed:
    sep #$10
    .i8
    rep #$20
    .a16
    stz z:followSpeed
    ldx #$00
    lda z:followLeaderX
    sec
    sbc z:followerX
    bpl @checkWrapX
    ldx #$80
    eor #$FFFF
    inc a
@checkWrapX:
    asl a
    cmp z:layer1PixelWidth
    bcc @subtractGapX
    sta z:followDistDoubled
    txa
    eor #$0080
    tax
    lda z:layer1PixelWidth
    asl a
    sec
    sbc z:followDistDoubled
@subtractGapX:
    sec
    sbc z:followGapX
    bmi @yAxis
    beq @yAxis
    lsr a
    cmp #$0004
    sep #$20
    .a8
    bcc @setSignX
    lda z:followLeaderSpeed
    cmp #$03
    bcs @setSignX
    lda #$03
@setSignX:
    cpx #$80
    bcc @storeX
    ora #$80
@storeX:
    sta z:followSpeed
@yAxis:
    rep #$20
    .a16
    ldx #$00
    lda z:followLeaderY
    sec
    sbc z:followerY
    bpl @checkWrapY
    ldx #$80
    eor #$FFFF
    inc a
@checkWrapY:
    asl a
    cmp z:layer1PixelHeight
    bcc @subtractGapY
    sta z:followDistDoubled
    txa
    eor #$0080
    tax
    lda z:layer1PixelHeight
    asl a
    sec
    sbc z:followDistDoubled
@subtractGapY:
    sec
    sbc z:followGapY
    bmi @done
    beq @done
    lsr a
    cmp #$0004
    sep #$20
    .a8
    bcc @setSignY
    lda z:followLeaderSpeed+1
    cmp #$03
    bcs @setSignY
    lda #$03
@setSignY:
    cpx #$80
    bcc @storeY
    ora #$80
@storeY:
    sta z:followSpeed+1
@done:
    sec
    rts
