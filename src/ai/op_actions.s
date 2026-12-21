; ai/op_actions.s
; C1:19F1-C1:1FEB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_OpSetAttackLevel, Ai_OpMoveToTargetA, Ai_OpMoveToTargetB, Ai_OpMoveFromTargetA
.export Ai_OpMoveFromTargetB, Ai_OpMoveToTargetAMainAxis, Ai_OpMoveFromTargetAMainAxis
.export Ai_OpMoveToTargetASigns, Ai_OpMoveFromTargetASigns, Ai_OpMoveAlongVelocity, Ai_OpMove
.export Ai_OpJmonsterAndPartyNear, Ai_OpJnoMonsterOrPartyFar, Ai_OpStop, Ai_OpAttack
.export Ai_OpAttackClearFlag, Ai_OpAttackAtLevel, Ai_OpAct03, Ai_OpAct07, Ai_OpAct06
.export Ai_OpDeactivate, Ai_OpAct40, Ai_OpCastSpell, Ai_OpCastSpellOnGroup, Ai_OpAct43
.export Ai_OpChangeType, Ai_OpPlaySound, Ai_OpAct82, Ai_OpTriggerTrapOnTargetA, Ai_OpSetTargetASlot
.export Ai_OpSetTargetBSlot

; Opcode F9 set_19b $v: attackLevel = v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetAttackLevel:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::attackLevel,y
    jmp Ai_Advance2

; Opcode E4 act_c1 to_ta, $p, $q: when target A is valid, aiAction = AI_ACTION_MOVE and aiActionArgs =
; direction to target A (Ai_GetDirection low byte, diagonal-aware), p, q (yields); otherwise skips the operands and continues.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpMoveToTargetA:
    jsr Ai_GetTargetA
    bne @invalidTarget
    jsr Ai_GetDirection
    .a8
    and #$0F
    sta a:Actor::aiActionArgs,y
    lda #AI_ACTION_MOVE
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs+1,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::aiActionArgs+2,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$0000
    bra @return
@invalidTarget:
    rep #$20
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
@return:
    rts

; Opcode E5 act_c1 to_tb, $p, $q: when target B is valid, aiAction = AI_ACTION_MOVE and aiActionArgs =
; direction to target B, p, q (yields); otherwise skips the operands and continues.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpMoveToTargetB:
    jsr Ai_GetTargetB
    bne @invalidTarget
    jsr Ai_GetDirection
    .a8
    and #$0F
    sta a:Actor::aiActionArgs,y
    lda #AI_ACTION_MOVE
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs+1,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::aiActionArgs+2,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$0000
    bra @return
@invalidTarget:
    rep #$20
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
@return:
    rts

; Opcode E6 act_c1 from_ta, $p, $q: when target A is valid, aiAction = AI_ACTION_MOVE and aiActionArgs =
; direction from target A to the actor, p, q (yields); otherwise skips the operands and continues.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpMoveFromTargetA:
    jsr Ai_GetTargetA
    bne @invalidTarget
    phx
    tyx
    ply
    jsr Ai_GetDirection
    .a8
    and #$0F
    txy
    sta a:Actor::aiActionArgs,y
    lda #AI_ACTION_MOVE
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs+1,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::aiActionArgs+2,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$0000
    bra @return
@invalidTarget:
    rep #$20
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
@return:
    rts

; Opcode E7 act_c1 from_tb, $p, $q: when target B is valid, aiAction = AI_ACTION_MOVE and aiActionArgs =
; direction from target B to the actor, p, q (yields); otherwise skips the operands and continues.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpMoveFromTargetB:
    jsr Ai_GetTargetB
    bne @invalidTarget
    phx
    tyx
    ply
    jsr Ai_GetDirection
    .a8
    and #$0F
    txy
    sta a:Actor::aiActionArgs,y
    lda #AI_ACTION_MOVE
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs+1,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::aiActionArgs+2,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$0000
    bra @return
@invalidTarget:
    rep #$20
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
@return:
    rts

; Opcode BE act_c1 to_ta4, $p, $q: when target A is valid, aiAction = AI_ACTION_MOVE and aiActionArgs =
; main-axis direction to target A (high byte), p, q (yields); otherwise skips the operands and continues.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpMoveToTargetAMainAxis:
    jsr Ai_GetTargetA
    bne @invalidTarget
    jsr Ai_GetDirection
    xba
    .a8
    and #$0F
    sta a:Actor::aiActionArgs,y
    lda #AI_ACTION_MOVE
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs+1,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::aiActionArgs+2,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$0000
    bra @return
@invalidTarget:
    rep #$20
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
@return:
    rts

; Opcode BF act_c1 from_ta4, $p, $q: when target A is valid, aiAction = AI_ACTION_MOVE and aiActionArgs =
; main-axis direction from target A, p, q (yields); otherwise skips the operands and continues.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpMoveFromTargetAMainAxis:
    jsr Ai_GetTargetA
    bne @invalidTarget
    phx
    tyx
    ply
    jsr Ai_GetDirection
    txy
    xba
    .a8
    and #$0F
    sta a:Actor::aiActionArgs,y
    lda #AI_ACTION_MOVE
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs+1,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::aiActionArgs+2,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$0000
    bra @return
@invalidTarget:
    rep #$20
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
@return:
    rts

; Opcode FD act_c1 to_ta_sign, $p, $q: when target A is valid, aiAction = AI_ACTION_MOVE and aiActionArgs =
; both sign bits of the offset to target A, p, q (yields); otherwise skips the operands and continues.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpMoveToTargetASigns:
    jsr Ai_GetTargetA
    bne @invalidTarget
    jsr Ai_GetDirection
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:Actor::aiActionArgs,y
    .a8
    lda #AI_ACTION_MOVE
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs+1,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::aiActionArgs+2,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$0000
    bra @return
@invalidTarget:
    rep #$20
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
@return:
    rts

; Opcode FE act_c1 from_ta_sign, $p, $q: when target A is valid, aiAction = AI_ACTION_MOVE and aiActionArgs =
; both sign bits of the offset from target A, p, q (yields); otherwise skips the operands and continues.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpMoveFromTargetASigns:
    jsr Ai_GetTargetA
    bne @invalidTarget
    phx
    tyx
    ply
    jsr Ai_GetDirection
    lsr a
    lsr a
    lsr a
    lsr a
    txy
    sta a:Actor::aiActionArgs,y
    .a8
    lda #AI_ACTION_MOVE
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs+1,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::aiActionArgs+2,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$0000
    bra @return
@invalidTarget:
    rep #$20
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
@return:
    rts

; Opcode E3 act_c1 moving, $p, $q: AI_ACTION_MOVE in the direction of the
; actor's xSpeed/ySpeed signs, or of its facing (Ai_FacingToDirection) when
; both are 0; aiActionArgs = direction, p, q. The sign tests are bit z:$80 (a
; byte of the stack frame), not bit #$80: an original slip. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = 0 (the script yields until the next frame).
Ai_OpMoveAlongVelocity:
@direction = $01                        ; AI_DIR_* bits from the speed signs
@returnA = $01                          ; stack: saved DB slot; the epilogue PLA pulls it into A
@staleStackByte = $80                   ; whatever lies 124 bytes above the entry S: read by bit z:$80, meant as bit #$80
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    stz z:@direction
    lda a:Actor::xSpeed,y
    beq @testY
    bit z:@staleStackByte               ; bit z:$80 tests a stack-frame byte, not the sign of the speed (original slip)
    beq @right
    lda #AI_DIR_LEFT
    sta z:@direction
    bra @testY
@right:
    lda #AI_DIR_RIGHT
    sta z:@direction
@testY:
    lda a:Actor::ySpeed,y
    beq @testNone
    bit z:@staleStackByte               ; same slip for ySpeed
    beq @down
    lda z:@direction
    ora #AI_DIR_UP
    sta z:@direction
    bra @testNone
@down:
    lda z:@direction
    ora #AI_DIR_DOWN
    sta z:@direction
@testNone:
    lda z:@direction
    bne @setAction
    jsr Ai_FacingToDirection
@setAction:
    sta a:Actor::aiActionArgs,y
    lda #AI_ACTION_MOVE
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs+1,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::aiActionArgs+2,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$0000
    sep #$20
    .a8
    sta @returnA,s
    pla
    plp
    pld
    rts

; Opcode E0 act_c1 $d, $p, $q: aiAction = AI_ACTION_MOVE, aiActionArgs = d, p, q.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = 0 (the script yields until the next frame).
Ai_OpMove:
    .a8
    lda #AI_ACTION_MOVE
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::aiActionArgs+1,y
    lda f:Ai_Scripts+3,x
    sta a:Actor::aiActionArgs+2,y
    lda #$04
    jmp Ai_AdvanceAndYield

; Opcode 62 op_62 L: branches when some monster (slots 3-5) is valid
; (Ai_IsValidMonster) and no controller-driven character is at distance
; AI_DIST_FAR from the actor. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJmonsterAndPartyNear:
@controllersLeft = $01                  ; 3 - it = the controller to test
@monstersLeft = $01                     ; monster slots left to test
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
    lda #$03
    sta z:@monstersLeft
    .i16
    ldx #.loword(actors)+3*.sizeof(Actor)
@loop:
    jsr Ai_IsValidMonster
    bcc @checkParty
    clc
    rep #$20
    .a16
    txa
    adc #.sizeof(Actor)
    tax
    sep #$20
    .a8
    dec z:@monstersLeft
    bne @loop
    bra @skipBranch
@checkParty:
    lda #$03
    sta z:@controllersLeft
@partyLoop:
    lda #$03
    sec
    sbc z:@controllersLeft
    jsr Ai_GetControllerCharacter
    cpx #$0000
    beq @nextCharacter
    jsr Ai_GetDistanceClass
    bit #AI_DIST_FAR ^ AI_DIST_WITHIN_96
    bne @skipBranch
@nextCharacter:
    dec z:@controllersLeft
    bne @partyLoop
    jsr Ai_TakeBranchAt1
    bra @exit
@skipBranch:
    jsr Ai_SkipBranchAt1
@exit:
    sta @returnA,s
    pla
    plp
    pld
    rts

; Opcode F6 op_F6 L: branches when no monster (slots 3-5) is valid, or
; no controller-driven character is nearer than AI_DIST_FAR. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnoMonsterOrPartyFar:
@controllersLeft = $01                  ; 3 - it = the controller to test
@monstersLeft = $01                     ; monster slots left to test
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
    lda #$03
    sta z:@monstersLeft
    .i16
    ldx #.loword(actors)+3*.sizeof(Actor)
@loop:
    jsr Ai_IsValidMonster
    bcc @checkParty
    clc
    rep #$20
    .a16
    txa
    adc #.sizeof(Actor)
    tax
    sep #$20
    .a8
    sep #$20
    dec z:@monstersLeft
    bne @loop
    bra @takeBranch
@checkParty:
    sep #$20
    lda #$03
    sta z:@controllersLeft
@partyLoop:
    lda #$03
    sec
    sbc z:@controllersLeft
    jsr Ai_GetControllerCharacter
    cpx #$0000
    beq @nextCharacter
    jsr Ai_GetDistanceClass
    bit #AI_DIST_FAR ^ AI_DIST_WITHIN_96
    beq @skipBranch
@nextCharacter:
    dec z:@controllersLeft
    bne @partyLoop
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @exit
@skipBranch:
    jsr Ai_SkipBranchAt1
@exit:
    sta @returnA,s
    pla
    plp
    pld
    rts

; Opcode E1 act_01: aiAction = AI_ACTION_STOP. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = 0 (the script yields until the next frame).
Ai_OpStop:
    .a8
    lda #AI_ACTION_STOP
    sta a:Actor::aiAction,y
    lda #$01
    jmp Ai_AdvanceAndYield

; Opcode E8 act_02: unless attackRecoveryTimer is set, attackLevel = weaponLevels byte 0
; and aiAction = AI_ACTION_ATTACK (yields); with attackRecoveryTimer set it only continues.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpAttack:
    lda a:Actor::attackRecoveryTimer,y
    beq @attack
    jmp Ai_Advance1
@attack:
    lda a:Actor::weaponLevels,y
    sta a:Actor::attackLevel,y
    .a8
    lda #AI_ACTION_ATTACK
    sta a:Actor::aiAction,y
    lda #$01
    jmp Ai_AdvanceAndYield

; Opcode DF act_02_clear: unless attackRecoveryTimer is set, clears aiFlags bit 0
; and sets aiAction = AI_ACTION_ATTACK (yields); otherwise continues.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpAttackClearFlag:
    lda a:Actor::attackRecoveryTimer,y
    beq @attack
    jmp Ai_Advance1
@attack:
    lda a:Actor::aiFlags,y
    .a8
    and #$FE
    sta a:Actor::aiFlags,y
    lda #AI_ACTION_ATTACK
    sta a:Actor::aiAction,y
    lda #$01
    jmp Ai_AdvanceAndYield

; Opcode FA act_02 $v: unless attackRecoveryTimer is set, attackLevel = v and
; aiAction = AI_ACTION_ATTACK (yields); otherwise skips the operand and continues.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpAttackAtLevel:
    lda a:Actor::attackRecoveryTimer,y
    beq @attack
    jmp Ai_Advance2
@attack:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::attackLevel,y
    .a8
    lda #AI_ACTION_ATTACK
    sta a:Actor::aiAction,y
    lda #$02
    jmp Ai_AdvanceAndYield

; Opcode EC act_03: aiAction = 3 (carried out by Ai_RunAndApplyAction for characters
; only). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = 0 (the script yields until the next frame).
Ai_OpAct03:
    .a8
    lda #$03
    sta a:Actor::aiAction,y
    lda #$01
    jmp Ai_AdvanceAndYield

; Opcode F4 act_07: if aiFlags bit 0 is set, clears it and sets aiAction = 7 (yields; Ai_RunAndApplyAction
; then calls Actor_ResetAttackCharge); otherwise continues. In: Y = running actor record, DB = $7E, A 8-bit,
; index 16-bit (Ai_Step).
Ai_OpAct07:
    lda a:Actor::aiFlags,y
    .a8
    bit #$01
    beq @continue
    and #$FE
    sta a:Actor::aiFlags,y
    lda #$07
    sta a:Actor::aiAction,y
    lda #$01
    jmp Ai_AdvanceAndYield
@continue:
    jmp Ai_Advance1

; Opcode F3 act_06: if aiChargeLevel of the actor's slot is non-zero and aiFlags bit 0 is clear, sets the
; bit and aiAction = 6 (yields; Ai_RunAndApplyAction treats 6 like 3, a swing for slots 0-2); otherwise
; continues. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpAct06:
    rep #$20
    .a16
    tya
    sec
    sbc #.loword(actors)
    lsr a
    xba
    tax
    sep #$20
    .a8
    lda f:aiChargeLevel,x
    beq @continue
    lda a:Actor::aiFlags,y
    bit #$01
    bne @continue
    ora #$01
    sta a:Actor::aiFlags,y
    lda #$06
    sta a:Actor::aiAction,y
    lda #$01
    jmp Ai_AdvanceAndYield
@continue:
    jmp Ai_Advance1

; Opcode EE act_04: aiAction = AI_ACTION_DEACTIVATE. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = 0 (the script yields until the next frame).
Ai_OpDeactivate:
    .a8
    lda #AI_ACTION_DEACTIVATE
    sta a:Actor::aiAction,y
    lda #$01
    jmp Ai_AdvanceAndYield

; Opcode E2 act_40 $v: aiAction = $40, aiActionArgs = v (Ai_RunAndApplyAction plays animation v and stops
; the actor). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = 0 (the script yields until the next frame).
Ai_OpAct40:
    .a8
    lda #$40
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs,y
    lda #$02
    jmp Ai_AdvanceAndYield

; jsl Stub_Spell_BeginCast (-> Spell_BeginCast) with X = the running actor (Y) and DB = $7E.
; Saves P, D, DB and Y.
Ai_BeginSpellCast:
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
    phy
    tyx
    jsl Stub_Spell_BeginCast
    ply
    plb
    plp
    pld
    rts

; Compares the actor's mp with the MP cost (Stats_Spells byte $3F) of the spell
; in the second operand byte. Returns carry set when mp >= cost.
Ai_CheckSpellMp:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+2,x
    rep #$20
    .a16
    and #$00FF
    xba
    lsr a
    lsr a
    tax
    sep #$20
    .a8
    lda a:Actor::mp,y
    sec
    sbc f:Stats_Spells+$3F,x
    rts

; Opcode E9 act_44 $a, $s: if target B is valid, mp covers spell s, the actor is
; not confused and its effectState is not EFFECT_MISSILES: aiAction = AI_ACTION_CAST, aiActionArgs
; = a, spellId = s, one target (aiTargetB + 1), Ai_BeginSpellCast; otherwise
; Ai_SetFacingMoveAction. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = 0 (the script yields until the next frame).
Ai_OpCastSpell:
    jsr Ai_GetTargetB
    bne @fail
    jsr Ai_CheckSpellMp
    bcc @fail
    lda a:Actor::status,y
    .a8
    and #.lobyte(STATUS_CONFUSED)
    bne @fail
    lda a:Actor::effectState,y
    cmp #EFFECT_MISSILES
    beq @fail
    lda #AI_ACTION_CAST
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::spellId,y
    tyx
    stz a:Actor::spellSpirit,x
    lda a:Actor::aiTargetB,x
    inc a
    sta a:Actor::spellTargets,x
    stz a:Actor::spellTargets+1,x
    stz a:Actor::spellTargets+2,x
    lda #$01
    sta a:Actor::spellTargetCount,x
    jsr Ai_BeginSpellCast
    bra @advance
@fail:
    jsr Ai_SetFacingMoveAction
@advance:
    lda #$03
    jmp Ai_AdvanceAndYield

; Opcode EA act_44_all $a, $s: as Ai_OpCastSpell with target B's group
; (slots 0-2 when aiTargetB < 3, else 3-5) as targets. Original slips: with
; enough MP the confusion / effectState tests are skipped, without enough MP the cast
; still goes ahead unless one of them fails; and the target loop never advances
; X, so it tests the group's first record three times (all three targets or
; none). Needs no valid target B. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = 0 (the script yields until the next frame).
Ai_OpCastSpellOnGroup:
@slotsLeft = $01                        ; stack: 3, counted down; the target slot is 7 (or 4) minus it
    jsr Ai_CheckSpellMp
    bcs @pickTargets
    lda a:Actor::effectState,y
    .a8
    cmp #EFFECT_MISSILES
    beq @blocked
    lda a:Actor::status,y
    and #.lobyte(STATUS_CONFUSED)
    beq @pickTargets
@blocked:
    jmp @fail
@pickTargets:
    tyx
    stz a:Actor::spellTargetCount,x
    stz a:Actor::spellSpirit,x
    stz a:Actor::spellTargets,x
    stz a:Actor::spellTargets+1,x
    stz a:Actor::spellTargets+2,x
    .i16
    ldx #.loword(actors)
    phy
    lda #$03
    pha
    cmp a:Actor::aiTargetB,y
    beq @monsterGroup
    bcs @partyLoop
@monsterGroup:
    ldx #.loword(actors)+3*.sizeof(Actor)
@monsterLoop:
    jsr Ai_IsValidMonster
    bcs @nextMonster
    lda #$07
    sec
    sbc @slotsLeft,s
    sta a:Actor::spellTargets,y
    iny
@nextMonster:
    pla
    dec a
    pha
    bne @monsterLoop
    pla
    ply
    bra @countTargets
@partyLoop:
    jsr Ai_IsValidOther
    bne @nextPartyMember
    lda #$04
    sec
    sbc @slotsLeft,s
    sta a:Actor::spellTargets,y
    iny
@nextPartyMember:
    pla
    dec a
    pha
    bne @partyLoop
    pla
    ply
@countTargets:
    lda a:Actor::spellTargets,y
    beq @fail
    tyx
    inc a:Actor::spellTargetCount,x
    lda a:Actor::spellTargets+1,y
    beq @setAction
    inc a:Actor::spellTargetCount,x
    lda a:Actor::spellTargets+2,y
    beq @setAction
    inc a:Actor::spellTargetCount,x
@setAction:
    lda #AI_ACTION_CAST
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::spellId,y
    jsr Ai_BeginSpellCast
    bra @advance
@fail:
    jsr Ai_SetFacingMoveAction
@advance:
    lda #$03
    jmp Ai_AdvanceAndYield

; Opcode ED act_43 $v: aiAction = $43, aiActionArgs = v. Ai_RunAndApplyAction then copies the actor into a
; free or off-screen slot (Object_FindFreeOrOffscreenSlot, Object_CloneActor) and gives the copy typeId v,
; slotState 1 and removeWhenOffscreen; the actor itself is unchanged. In: Y = running actor record,
; DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = 0 (the script yields until the next frame).
Ai_OpAct43:
    .a8
    lda #$43
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs,y
    lda #$02
    jmp Ai_AdvanceAndYield

; Opcode EF act_81 $a, $t: aiAction = AI_ACTION_CHANGE_TYPE, aiActionArgs = a, t
; (Ai_RunAndApplyAction makes t the actor's typeId). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = 0 (the script yields until the next frame).
Ai_OpChangeType:
    .a8
    lda #AI_ACTION_CHANGE_TYPE
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::aiActionArgs+1,y
    lda #$03
    jmp Ai_AdvanceAndYield

; Opcode EB act_c0 $a, $b: aiAction = AI_ACTION_SOUND, aiActionArgs = a, b and a
; pan clamp((screenX low byte / 2 + 4) / 8, 1, 15) (Ai_RunAndApplyAction sends them as
; soundCommand / soundOperands). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = 0 (the script yields until the next frame).
Ai_OpPlaySound:
    .a8
    lda #AI_ACTION_SOUND
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::aiActionArgs+1,y
    lda a:Actor::screenX,y
    lsr a
    clc
    adc #$04
    lsr a
    lsr a
    lsr a
    bne @clampHigh
    lda #$01
@clampHigh:
    cmp #$10
    bcc @storePan
    lda #$0F
@storePan:
    sta a:Actor::aiActionArgs+2,y
    lda #$03
    jmp Ai_AdvanceAndYield

; Opcode F7 act_82 $a, $b: aiAction = $82, aiActionArgs = a, b (Ai_RunAndApplyAction has no case for $82
; and ignores it). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = 0 (the script yields until the next frame).
Ai_OpAct82:
    .a8
    lda #$82
    sta a:Actor::aiAction,y
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiActionArgs,y
    lda f:Ai_Scripts+2,x
    sta a:Actor::aiActionArgs+1,y
    lda #$03
    jmp Ai_AdvanceAndYield

; jsl Stub_Treasure_TriggerTrap (-> Treasure_TriggerTrap) with DB = $7E, X as given, Y preserved.
; Saves P, D and DB.
Ai_ApplyTreasureTrap:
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
    phy
    jsl Stub_Treasure_TriggerTrap
    ply
    plb
    plp
    pld
    rts

; Opcode 61 op_61: Ai_GetTargetA, then Ai_ApplyTreasureTrap with X = that
; record (not checked for validity) and Y = the actor. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpTriggerTrapOnTargetA:
    jsr Ai_GetTargetA
    jsr Ai_ApplyTreasureTrap
    jmp Ai_Advance1

; Opcode F0 seta $s: aiTargetA = s. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetASlot:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiTargetA,y
    jmp Ai_Advance2

; Opcode F1 setb $s: aiTargetB = s. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBSlot:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiTargetB,y
    jmp Ai_Advance2
