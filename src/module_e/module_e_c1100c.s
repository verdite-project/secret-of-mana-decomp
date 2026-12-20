; module_e/module_e_c1100c.s
; C1:100C-C1:2257
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_OpJnotTargetAInRowDistLe30, Ai_OpJnotTargetBInColumnDistLe8
.export Ai_OpJnotTargetBInColumnDistLe4, Ai_OpJnotTargetBInColumnDistLe30
.export Ai_OpJnotTargetBInRowDistLe8, Ai_OpJnotTargetBInRowDistLe4, Ai_OpJnotTargetBInRowDistLe30
.export Ai_OpJnotTargetAUp, Ai_OpJnotTargetADown, Ai_OpJnotTargetALeft, Ai_OpJnotTargetARight
.export Ai_OpJnotTargetBHorizontal, Ai_OpJnotTargetBHorizontalB, Ai_OpJnotTargetBHorizontalC
.export Ai_OpJnotTargetBHorizontalD, Ai_OpJnotTargetADist1, Ai_OpJnotTargetADist2
.export Ai_OpJnotTargetADist4, Ai_OpJnotTargetADist8, Ai_OpJnotTargetADistLe2
.export Ai_OpJnotTargetADistLe4, Ai_OpJnotTargetADistLe8, Ai_OpJnotTargetADistLe30
.export Ai_OpJnotTargetADistGe10, Ai_OpJnotTargetBDistLe30, Ai_OpJnotTargetBDistGe10
.export Ai_OpJnotTargetBDist1, Ai_OpJnotTargetBDist2, Ai_OpJnotTargetBDist4, Ai_OpJnotTargetBDist8
.export Ai_OpJnotTargetBDistLe2, Ai_OpJnotTargetBDistLe4, Ai_OpJnotTargetBDistLe8
.export Ai_OpSetTargetAPartyDist1, Ai_OpSetTargetAPartyDist2, Ai_OpSetTargetAPartyDist4
.export Ai_OpSetTargetAPartyDist8, Ai_OpSetTargetAPartyDistGe10, Ai_OpSetTargetAPartyDistLe2
.export Ai_OpSetTargetAPartyDistLe4, Ai_OpSetTargetAPartyDistLe8, Ai_OpSetTargetAMonsterDist1
.export Ai_OpSetTargetAMonsterDist2, Ai_OpSetTargetAMonsterDist4, Ai_OpSetTargetAMonsterDist8
.export Ai_OpSetTargetAMonsterDistLe2, Ai_OpSetTargetAMonsterDistLe4, Ai_OpSetTargetAMonsterDistLe8
.export Ai_OpSetTargetASpecialDist1, Ai_OpSetTargetASpecialDist2, Ai_OpSetTargetASpecialDist4
.export Ai_OpSetTargetASpecialDist8, Ai_OpSetTargetASpecialDistLe2, Ai_OpSetTargetASpecialDistLe4
.export Ai_OpSetTargetASpecialDistLe8, Ai_OpSetTargetASelf, Ai_OpSetTargetAFromB, Ai_OpClearTargetA
.export Ai_OpSetTargetBPartyDist1, Ai_OpSetTargetBPartyDist2, Ai_OpSetTargetBPartyDist4
.export Ai_OpSetTargetBPartyDist8, Ai_OpSetTargetBPartyDistGe10, Ai_OpSetTargetBPartyDistLe2
.export Ai_OpSetTargetBPartyDistLe4, Ai_OpSetTargetBPartyDistLe8, Ai_OpSetTargetBMonsterDist1
.export Ai_OpSetTargetBMonsterDist2, Ai_OpSetTargetBMonsterDist4, Ai_OpSetTargetBMonsterDist8
.export Ai_OpSetTargetBMonsterDistLe2, Ai_OpSetTargetBMonsterDistLe4, Ai_OpSetTargetBMonsterDistLe8
.export Ai_OpSetTargetBSpecialDist1, Ai_OpSetTargetBSpecialDist2, Ai_OpSetTargetBSpecialDist4
.export Ai_OpSetTargetBSpecialDist8, Ai_OpSetTargetBSpecialDistLe2, Ai_OpSetTargetBSelf
.export Ai_OpSetTargetBFromA, Ai_OpClearTargetB, Ai_OpSetAttackLevelC0, Ai_OpToggleWeapon
.export Ai_OpSetC0, Ai_OpSetC1, Ai_OpSetC2, Ai_OpSetC3, Ai_OpRandC0, Ai_OpRandC1, Ai_OpRandC2
.export Ai_OpRandC3, Ai_OpJneC0, Ai_OpJneC1, Ai_OpJneC2, Ai_OpJneC3, Ai_OpJeqC0, Ai_OpJeqC1
.export Ai_OpJeqC2, Ai_OpJeqC3, Ai_OpJgtC0, Ai_OpJgtC1, Ai_OpJgtC2, Ai_OpJgtC3, Ai_OpJltC0
.export Ai_OpJltC1, Ai_OpJltC2, Ai_OpJltC3, Ai_OpJnotSlotDist1, Ai_OpJnotSlotDist2
.export Ai_OpJnotSlotDist4, Ai_OpJnotSlotDist8, Ai_OpSetAttackLevel, Ai_OpMoveToTargetA
.export Ai_OpMoveToTargetB, Ai_OpMoveFromTargetA, Ai_OpMoveFromTargetB, Ai_OpMoveToTargetAMainAxis
.export Ai_OpMoveFromTargetAMainAxis, Ai_OpMoveToTargetASigns, Ai_OpMoveFromTargetASigns
.export Ai_OpMoveAlongVelocity, Ai_OpMove, Ai_OpJmonsterAndPartyNear, Ai_OpJnoMonsterOrPartyFar
.export Ai_OpStop, Ai_OpAttack, Ai_OpAttackClearFlag, Ai_OpAttackAtLevel, Ai_OpAct03, Ai_OpAct07
.export Ai_OpAct06, Ai_OpDeactivate, Ai_OpAct40, Ai_OpCastSpell, Ai_OpCastSpellOnGroup, Ai_OpAct43
.export Ai_OpChangeType, Ai_OpPlaySound, Ai_OpAct82, Ai_OpTriggerTrapOnTargetA, Ai_OpSetTargetASlot
.export Ai_OpSetTargetBSlot, Ai_OpJvset, Ai_OpJvclr, Ai_OpJvlt, Ai_OpJvgt, Ai_OpJvset16
.export Ai_OpJvclr16, Ai_OpJvlt16, Ai_OpJvgt16, Ai_OpVor, Ai_OpVand, Ai_OpVset, Ai_OpJstill
.export Ai_OpJmoved, Ai_OpMark, Ai_OpJoffscreen, Ai_OpJonscreen, Ai_OpJchargeLevel

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; Ai_GetDirection main axis horizontal with an offset under 16 pixels and distance class AI_DIST_FAR (any) or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetAInRowDistLe30:
    jsr Ai_GetTargetA
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #$F0 | AI_DIR_UP | AI_DIR_DOWN
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_FAR
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; Ai_GetDirection main axis vertical with an offset under 16 pixels and distance class AI_DIST_WITHIN_64 or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBInColumnDistLe8:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #$F0 | AI_DIR_LEFT | AI_DIR_RIGHT
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_64
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; Ai_GetDirection main axis vertical with an offset under 16 pixels and distance class AI_DIST_WITHIN_48 or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBInColumnDistLe4:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #$F0 | AI_DIR_LEFT | AI_DIR_RIGHT
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_48
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; Ai_GetDirection main axis vertical with an offset under 16 pixels and distance class AI_DIST_FAR (any) or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBInColumnDistLe30:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #$F0 | AI_DIR_LEFT | AI_DIR_RIGHT
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_FAR
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; Ai_GetDirection main axis horizontal with an offset under 16 pixels and distance class AI_DIST_WITHIN_64 or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBInRowDistLe8:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #$F0 | AI_DIR_UP | AI_DIR_DOWN
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_64
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; Ai_GetDirection main axis horizontal with an offset under 16 pixels and distance class AI_DIST_WITHIN_48 or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBInRowDistLe4:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #$F0 | AI_DIR_UP | AI_DIR_DOWN
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_48
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; Ai_GetDirection main axis horizontal with an offset under 16 pixels and distance class AI_DIST_FAR (any) or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBInRowDistLe30:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #$F0 | AI_DIR_UP | AI_DIR_DOWN
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_FAR
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; Ai_GetDirection main axis direction AI_DIR_UP.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetAUp:
    jsr Ai_GetTargetA
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #AI_DIR_UP
    bne @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; Ai_GetDirection main axis direction AI_DIR_DOWN.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetADown:
    jsr Ai_GetTargetA
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #AI_DIR_DOWN
    bne @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; Ai_GetDirection main axis direction AI_DIR_LEFT.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetALeft:
    jsr Ai_GetTargetA
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #AI_DIR_LEFT
    bne @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; Ai_GetDirection main axis direction AI_DIR_RIGHT.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetARight:
    jsr Ai_GetTargetA
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #AI_DIR_RIGHT
    bne @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; Ai_GetDirection main axis horizontal.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBHorizontal:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #AI_DIR_LEFT | AI_DIR_RIGHT
    bne @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; Ai_GetDirection main axis horizontal (identical copy of Ai_OpJnotTargetBHorizontal; the opcode table pairs it with an up/down/left/right test of target A).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBHorizontalB:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #AI_DIR_LEFT | AI_DIR_RIGHT
    bne @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; Ai_GetDirection main axis horizontal (identical copy of Ai_OpJnotTargetBHorizontal; the opcode table pairs it with an up/down/left/right test of target A).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBHorizontalC:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #AI_DIR_LEFT | AI_DIR_RIGHT
    bne @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; Ai_GetDirection main axis horizontal (identical copy of Ai_OpJnotTargetBHorizontal; the opcode table pairs it with an up/down/left/right test of target A).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBHorizontalD:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDirection
    xba
    .a8
    bit #AI_DIR_LEFT | AI_DIR_RIGHT
    bne @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; distance class AI_DIST_WITHIN_16.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetADist1:
    jsr Ai_GetTargetA
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_WITHIN_16
    beq @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; distance class AI_DIST_WITHIN_32.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetADist2:
    jsr Ai_GetTargetA
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_WITHIN_32
    beq @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; distance class AI_DIST_WITHIN_48.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetADist4:
    jsr Ai_GetTargetA
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_WITHIN_48
    beq @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; distance class AI_DIST_WITHIN_64.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetADist8:
    jsr Ai_GetTargetA
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_WITHIN_64
    beq @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; distance class AI_DIST_WITHIN_32 or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetADistLe2:
    jsr Ai_GetTargetA
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_WITHIN_32
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; distance class AI_DIST_WITHIN_48 or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetADistLe4:
    jsr Ai_GetTargetA
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_WITHIN_48
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; distance class AI_DIST_WITHIN_64 or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetADistLe8:
    jsr Ai_GetTargetA
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_WITHIN_64
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; distance class AI_DIST_FAR (any) or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetADistLe30:
    jsr Ai_GetTargetA
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_FAR
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; distance class AI_DIST_WITHIN_96 or AI_DIST_FAR.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetADistGe10:
    jsr Ai_GetTargetA
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    bit #AI_DIST_WITHIN_96
    bne @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; distance class AI_DIST_FAR (any) or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBDistLe30:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_FAR
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; distance class AI_DIST_WITHIN_96 or AI_DIST_FAR.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBDistGe10:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    bit #AI_DIST_WITHIN_96
    bne @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; distance class AI_DIST_WITHIN_16.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBDist1:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_WITHIN_16
    beq @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; distance class AI_DIST_WITHIN_32.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBDist2:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_WITHIN_32
    beq @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; distance class AI_DIST_WITHIN_48.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBDist4:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_WITHIN_48
    beq @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; distance class AI_DIST_WITHIN_64.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBDist8:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_WITHIN_64
    beq @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; distance class AI_DIST_WITHIN_32 or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBDistLe2:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_WITHIN_32
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; distance class AI_DIST_WITHIN_48 or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBDistLe4:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_WITHIN_48
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; jnot tb, L: branches when target B is invalid (Ai_GetTargetB) or the condition fails:
; distance class AI_DIST_WITHIN_64 or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetBDistLe8:
    jsr Ai_GetTargetB
    bne @takeBranch
    jsr Ai_GetDistanceClass
    .a8
    cmp #AI_DIST_WITHIN_64
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; seta party: aiTargetA = slot of the first party with distance class AI_DIST_WITHIN_16 (Ai_FindPartyDist1), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAPartyDist1:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindPartyDist1
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta party: aiTargetA = slot of the first party with distance class AI_DIST_WITHIN_32 (Ai_FindPartyDist2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAPartyDist2:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindPartyDist2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta party: aiTargetA = slot of the first party with distance class AI_DIST_WITHIN_48 (Ai_FindPartyDist4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAPartyDist4:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindPartyDist4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta party: aiTargetA = slot of the first party with distance class AI_DIST_WITHIN_64 (Ai_FindPartyDist8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAPartyDist8:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindPartyDist8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta party: aiTargetA = slot of the first party with distance class AI_DIST_WITHIN_96 or AI_DIST_FAR (Ai_FindPartyDistGe10), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAPartyDistGe10:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindPartyDistGe10
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta party: aiTargetA = slot of the first party with distance class AI_DIST_WITHIN_32 or nearer (Ai_FindPartyDistLe2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAPartyDistLe2:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindPartyDistLe2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta party: aiTargetA = slot of the first party with distance class AI_DIST_WITHIN_48 or nearer (Ai_FindPartyDistLe4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAPartyDistLe4:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindPartyDistLe4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta party: aiTargetA = slot of the first party with distance class AI_DIST_WITHIN_64 or nearer (Ai_FindPartyDistLe8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAPartyDistLe8:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindPartyDistLe8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta monster: aiTargetA = slot of the first monster with distance class AI_DIST_WITHIN_16 (Ai_FindMonsterDist1), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAMonsterDist1:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindMonsterDist1
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta monster: aiTargetA = slot of the first monster with distance class AI_DIST_WITHIN_32 (Ai_FindMonsterDist2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAMonsterDist2:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindMonsterDist2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta monster: aiTargetA = slot of the first monster with distance class AI_DIST_WITHIN_48 (Ai_FindMonsterDist4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAMonsterDist4:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindMonsterDist4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta monster: aiTargetA = slot of the first monster with distance class AI_DIST_WITHIN_64 (Ai_FindMonsterDist8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAMonsterDist8:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindMonsterDist8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta monster: aiTargetA = slot of the first monster with distance class AI_DIST_WITHIN_32 or nearer (Ai_FindMonsterDistLe2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAMonsterDistLe2:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindMonsterDistLe2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta monster: aiTargetA = slot of the first monster with distance class AI_DIST_WITHIN_48 or nearer (Ai_FindMonsterDistLe4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAMonsterDistLe4:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindMonsterDistLe4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta monster: aiTargetA = slot of the first monster with distance class AI_DIST_WITHIN_64 or nearer (Ai_FindMonsterDistLe8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAMonsterDistLe8:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindMonsterDistLe8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta special: aiTargetA = slot of the first special with distance class AI_DIST_WITHIN_16 (Ai_FindSpecialDist1), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetASpecialDist1:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindSpecialDist1
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta special: aiTargetA = slot of the first special with distance class AI_DIST_WITHIN_32 (Ai_FindSpecialDist2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetASpecialDist2:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindSpecialDist2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta special: aiTargetA = slot of the first special with distance class AI_DIST_WITHIN_48 (Ai_FindSpecialDist4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetASpecialDist4:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindSpecialDist4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta special: aiTargetA = slot of the first special with distance class AI_DIST_WITHIN_64 (Ai_FindSpecialDist8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetASpecialDist8:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindSpecialDist8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta special: aiTargetA = slot of the first special with distance class AI_DIST_WITHIN_32 or nearer (Ai_FindSpecialDistLe2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetASpecialDistLe2:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindSpecialDistLe2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta special: aiTargetA = slot of the first special with distance class AI_DIST_WITHIN_48 or nearer (Ai_FindSpecialDistLe4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetASpecialDistLe4:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindSpecialDistLe4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta special: aiTargetA = slot of the first special with distance class AI_DIST_WITHIN_64 or nearer (Ai_FindSpecialDistLe8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetASpecialDistLe8:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jsr Ai_FindSpecialDistLe8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; Opcode A4 seta self: aiTargetA = the actor's own slot. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetASelf:
    rep #$20
    .a16
    tya
    sec
    sbc #.loword(actors)
    sep #$20
    .a8
    xba
    lsr a
    sta a:Actor::aiTargetA,y
    jmp Ai_Advance1

; Opcode A1 seta tb: aiTargetA = aiTargetB. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAFromB:
    lda a:Actor::aiTargetB,y
    sta a:Actor::aiTargetA,y
    jmp Ai_Advance1

; Opcode A0 seta none: aiTargetA = $FF. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpClearTargetA:
    .a8
    lda #$FF
    sta a:Actor::aiTargetA,y
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_16 (Ai_FindPartyDist1), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBPartyDist1:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDist1
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_32 (Ai_FindPartyDist2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBPartyDist2:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDist2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_48 (Ai_FindPartyDist4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBPartyDist4:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDist4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_64 (Ai_FindPartyDist8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBPartyDist8:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDist8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_96 or AI_DIST_FAR (Ai_FindPartyDistGe10), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBPartyDistGe10:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDistGe10
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_32 or nearer (Ai_FindPartyDistLe2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBPartyDistLe2:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDistLe2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_48 or nearer (Ai_FindPartyDistLe4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBPartyDistLe4:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDistLe4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_64 or nearer (Ai_FindPartyDistLe8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBPartyDistLe8:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDistLe8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb monster: aiTargetB = slot of the first monster with distance class AI_DIST_WITHIN_16 (Ai_FindMonsterDist1), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBMonsterDist1:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindMonsterDist1
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb monster: aiTargetB = slot of the first monster with distance class AI_DIST_WITHIN_32 (Ai_FindMonsterDist2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBMonsterDist2:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindMonsterDist2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb monster: aiTargetB = slot of the first monster with distance class AI_DIST_WITHIN_48 (Ai_FindMonsterDist4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBMonsterDist4:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindMonsterDist4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb monster: aiTargetB = slot of the first monster with distance class AI_DIST_WITHIN_64 (Ai_FindMonsterDist8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBMonsterDist8:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindMonsterDist8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb monster: aiTargetB = slot of the first monster with distance class AI_DIST_WITHIN_32 or nearer (Ai_FindMonsterDistLe2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBMonsterDistLe2:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindMonsterDistLe2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb monster: aiTargetB = slot of the first monster with distance class AI_DIST_WITHIN_48 or nearer (Ai_FindMonsterDistLe4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBMonsterDistLe4:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindMonsterDistLe4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb monster: aiTargetB = slot of the first monster with distance class AI_DIST_WITHIN_64 or nearer (Ai_FindMonsterDistLe8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBMonsterDistLe8:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindMonsterDistLe8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb special: aiTargetB = slot of the first special with distance class AI_DIST_WITHIN_16 (Ai_FindSpecialDist1), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBSpecialDist1:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindSpecialDist1
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb special: aiTargetB = slot of the first special with distance class AI_DIST_WITHIN_32 (Ai_FindSpecialDist2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBSpecialDist2:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindSpecialDist2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb special: aiTargetB = slot of the first special with distance class AI_DIST_WITHIN_48 (Ai_FindSpecialDist4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBSpecialDist4:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindSpecialDist4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb special: aiTargetB = slot of the first special with distance class AI_DIST_WITHIN_64 (Ai_FindSpecialDist8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBSpecialDist8:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindSpecialDist8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb special: aiTargetB = slot of the first special with distance class AI_DIST_WITHIN_32 or nearer (Ai_FindSpecialDistLe2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBSpecialDistLe2:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jsr Ai_FindSpecialDistLe2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; Opcode C4 setb self: aiTargetB = the actor's own slot. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBSelf:
    rep #$20
    .a16
    tya
    sec
    sbc #.loword(actors)
    sep #$20
    .a8
    xba
    lsr a
    sta a:Actor::aiTargetB,y
    jmp Ai_Advance1

; Opcode C1 setb ta: aiTargetB = aiTargetA. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetBFromA:
    lda a:Actor::aiTargetA,y
    sta a:Actor::aiTargetB,y
    jmp Ai_Advance1

; Opcode C0 setb none: aiTargetB = $FF. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpClearTargetB:
    .a8
    lda #$FF
    sta a:Actor::aiTargetB,y
    jmp Ai_Advance1

; Opcode FB set_19b c0: attackLevel = counter c0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetAttackLevelC0:
    jsr Ai_GetCounter0
    sta a:Actor::attackLevel,y
    jmp Ai_Advance1

; jsl Stub_Stats_RecalculateMonster (-> Stats_RecalculateMonster) with DB = $7E for the record in X.
; Saves P, D and DB.
Ai_RecalculateMonsterStats:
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
    jsl Stub_Stats_RecalculateMonster
    plb
    plp
    pld
    rts

; Opcode FC: unless status has any bit other than poisoned in its high byte, toggles weaponType bit 7, sets
; attackRecord to weaponAlt (bit now set) or weapon, and sets weaponType = bit 7 | byte 0 of that 12-byte
; Stats_Weapons record (the old low 7 bits are dropped); then recalculates the stats
; (Ai_RecalculateMonsterStats). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpToggleWeapon:
    lda a:Actor::status+1,y
    .a8
    and #.hibyte(~STATUS_POISONED)
    bne @done
    lda a:Actor::weaponAlt,y
    sta a:Actor::attackRecord,y
    xba
    lda a:Actor::weaponType,y
    and #$80
    eor #$80
    sta a:Actor::weaponType,y
    bne @lookupWeapon
    lda a:Actor::weapon,y
    sta a:Actor::attackRecord,y
    xba
@lookupWeapon:
    lda #$0C
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    tax
    lda f:Stats_Weapons,x
    ora a:Actor::weaponType,y
    sta a:Actor::weaponType,y
    tyx
    phy
    jsr Ai_RecalculateMonsterStats
    ply
@done:
    jmp Ai_Advance1

; Opcode 25 set c0, $v: counter c0 = v & 15. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetC0:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    .a8
    and #$0F
    jsr Ai_SetCounter0
    jmp Ai_Advance2

; Opcode 26 set c1, $v: counter c1 = v & 15. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetC1:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    .a8
    and #$0F
    jsr Ai_SetCounter1
    jmp Ai_Advance2

; Opcode 27 set c2, $v: counter c2 = v & 15. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetC2:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    .a8
    and #$0F
    jsr Ai_SetCounter2
    jmp Ai_Advance2

; Opcode 28 set c3, $v: counter c3 = v & 15. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetC3:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    .a8
    and #$0F
    jsr Ai_SetCounter3
    jmp Ai_Advance2

; Returns A = random number 0..n, n = low nibble of the byte after the opcode
; (draws Ai_Random & 15 until it is <= n; 0 when n = 0). Y is preserved.
Ai_RandomUpToOperand:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    phy
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    and #$0F
    beq @return
    sta z:$01
@retry:
    jsr Ai_Random
    and #$0F
    cmp z:$01
    beq @return
    bcs @retry
@return:
    ply
    sta $01,s
    pla
    plp
    pld
    rts

; Opcode 29 rand c0, $v: counter c0 = random 0..v (Ai_RandomUpToOperand). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpRandC0:
    jsr Ai_RandomUpToOperand
    jsr Ai_SetCounter0
    jmp Ai_Advance2

; Opcode 2A rand c1, $v: counter c1 = random 0..v (Ai_RandomUpToOperand). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpRandC1:
    jsr Ai_RandomUpToOperand
    jsr Ai_SetCounter1
    jmp Ai_Advance2

; Opcode 2B rand c2, $v: counter c2 = random 0..v (Ai_RandomUpToOperand). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpRandC2:
    jsr Ai_RandomUpToOperand
    jsr Ai_SetCounter2
    jmp Ai_Advance2

; Opcode 2C rand c3, $v: counter c3 = random 0..v (Ai_RandomUpToOperand). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpRandC3:
    jsr Ai_RandomUpToOperand
    jsr Ai_SetCounter3
    jmp Ai_Advance2

; Opcode 0A jne c0, $v, L: branches when c0 != v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJneC0:
    jsr Ai_GetCounter0
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    bne @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 0B jne c1, $v, L: branches when c1 != v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJneC1:
    jsr Ai_GetCounter1
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    bne @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 0C jne c2, $v, L: branches when c2 != v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJneC2:
    jsr Ai_GetCounter2
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    bne @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 0D jne c3, $v, L: branches when c3 != v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJneC3:
    jsr Ai_GetCounter3
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    bne @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 0E jeq c0, $v, L: branches when c0 == v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJeqC0:
    jsr Ai_GetCounter0
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    beq @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 0F jeq c1, $v, L: branches when c1 == v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJeqC1:
    jsr Ai_GetCounter1
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    beq @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 10 jeq c2, $v, L: branches when c2 == v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJeqC2:
    jsr Ai_GetCounter2
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    beq @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 11 jeq c3, $v, L: branches when c3 == v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJeqC3:
    jsr Ai_GetCounter3
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    beq @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 12 jgt c0, $v, L: branches when c0 > v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJgtC0:
    jsr Ai_GetCounter0
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    beq @skipBranch
    bcs @takeBranch
@skipBranch:
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 13 jgt c1, $v, L: branches when c1 > v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJgtC1:
    jsr Ai_GetCounter1
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    beq @skipBranch
    bcs @takeBranch
@skipBranch:
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 14 jgt c2, $v, L: branches when c2 > v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJgtC2:
    jsr Ai_GetCounter2
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    beq @skipBranch
    bcs @takeBranch
@skipBranch:
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 15 jgt c3, $v, L: branches when c3 > v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJgtC3:
    jsr Ai_GetCounter3
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    beq @skipBranch
    bcs @takeBranch
@skipBranch:
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 16 jlt c0, $v, L: branches when c0 < v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJltC0:
    jsr Ai_GetCounter0
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    bcc @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 17 jlt c1, $v, L: branches when c1 < v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJltC1:
    jsr Ai_GetCounter1
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    bcc @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 18 jlt c2, $v, L: branches when c2 < v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJltC2:
    jsr Ai_GetCounter2
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    bcc @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 19 jlt c3, $v, L: branches when c3 < v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJltC3:
    jsr Ai_GetCounter3
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    bcc @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 36 jnotslot $s, d==1, L: branches when slot s is not active (byte 0 != 1) or its
; distance class from the actor is not AI_DIST_WITHIN_16. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotSlotDist1:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #.loword(actors)
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_16
    bne @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 3C jnotslot $s, d==2, L: branches when slot s is not active (byte 0 != 1) or its
; distance class from the actor is not AI_DIST_WITHIN_32. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotSlotDist2:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #.loword(actors)
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_32
    bne @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 42 jnotslot $s, d==4, L: branches when slot s is not active (byte 0 != 1) or its
; distance class from the actor is not AI_DIST_WITHIN_48. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotSlotDist4:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #.loword(actors)
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_48
    bne @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 48 jnotslot $s, d==8, L: branches when slot s is not active (byte 0 != 1) or its
; distance class from the actor is not AI_DIST_WITHIN_64. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotSlotDist8:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #.loword(actors)
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_64
    bne @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Unreferenced handler of the shape of Ai_OpJnotSlotDist1 with the distance test inverted: branches
; when the slot is not active or its distance class IS AI_DIST_WITHIN_16. No opcode table entry uses it.
Unused_Ai_OpJnotSlotOrDist1:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #.loword(actors)
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_16
    beq @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Unreferenced handler of the shape of Ai_OpJnotSlotDist2 with the distance test inverted: branches
; when the slot is not active or its distance class IS AI_DIST_WITHIN_32. No opcode table entry uses it.
Unused_Ai_OpJnotSlotOrDist2:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #.loword(actors)
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_32
    beq @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Unreferenced handler of the shape of Ai_OpJnotSlotDist4 with the distance test inverted: branches
; when the slot is not active or its distance class IS AI_DIST_WITHIN_48. No opcode table entry uses it.
Unused_Ai_OpJnotSlotOrDist4:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #.loword(actors)
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_48
    beq @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Unreferenced handler of the shape of Ai_OpJnotSlotDist8 with the distance test inverted: branches
; when the slot is not active or its distance class IS AI_DIST_WITHIN_64. No opcode table entry uses it.
Unused_Ai_OpJnotSlotOrDist8:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #.loword(actors)
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @takeBranch
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_64
    beq @takeBranch
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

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
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    stz z:$01
    lda a:Actor::xSpeed,y
    beq @testY
    bit z:$80                           ; bit z:$80 tests a stack-frame byte, not the sign of the speed (original slip)
    beq @right
    lda #$02
    sta z:$01
    bra @testY
@right:
    lda #$01
    sta z:$01
@testY:
    lda a:Actor::ySpeed,y
    beq @testNone
    bit z:$80                           ; same slip for ySpeed
    beq @down
    lda z:$01
    ora #$08
    sta z:$01
    bra @testNone
@down:
    lda z:$01
    ora #$04
    sta z:$01
@testNone:
    lda z:$01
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
    sta $01,s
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
    sta z:$01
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
    dec z:$01
    bne @loop
    bra @skipBranch
@checkParty:
    lda #$03
    sta z:$01
@partyLoop:
    lda #$03
    sec
    sbc z:$01
    jsr Ai_GetControllerCharacter
    cpx #$0000
    beq @nextCharacter
    jsr Ai_GetDistanceClass
    bit #AI_DIST_FAR ^ AI_DIST_WITHIN_96
    bne @skipBranch
@nextCharacter:
    dec z:$01
    bne @partyLoop
    jsr Ai_TakeBranchAt1
    bra @exit
@skipBranch:
    jsr Ai_SkipBranchAt1
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; Opcode F6 op_F6 L: branches when no monster (slots 3-5) is valid, or
; no controller-driven character is nearer than AI_DIST_FAR. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnoMonsterOrPartyFar:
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
    sta z:$01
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
    dec z:$01
    bne @loop
    bra @takeBranch
@checkParty:
    sep #$20
    lda #$03
    sta z:$01
@partyLoop:
    lda #$03
    sec
    sbc z:$01
    jsr Ai_GetControllerCharacter
    cpx #$0000
    beq @nextCharacter
    jsr Ai_GetDistanceClass
    bit #AI_DIST_FAR ^ AI_DIST_WITHIN_96
    beq @skipBranch
@nextCharacter:
    dec z:$01
    bne @partyLoop
@takeBranch:
    jsr Ai_TakeBranchAt1
    bra @exit
@skipBranch:
    jsr Ai_SkipBranchAt1
@exit:
    sta $01,s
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

; Opcode E8 act_02: unless field $01ED is set, attackLevel = weaponLevels byte 0
; and aiAction = AI_ACTION_ATTACK (yields); with $01ED set it only continues.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpAttack:
    lda a:$01ED,y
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

; Opcode DF act_02_clear: unless field $01ED is set, clears aiFlags bit 0
; and sets aiAction = AI_ACTION_ATTACK (yields); otherwise continues.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpAttackClearFlag:
    lda a:$01ED,y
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

; Opcode FA act_02 $v: unless field $01ED is set, attackLevel = v and
; aiAction = AI_ACTION_ATTACK (yields); otherwise skips the operand and continues.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
Ai_OpAttackAtLevel:
    lda a:$01ED,y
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
; not confused and field $0060 is not $E0: aiAction = AI_ACTION_CAST, aiActionArgs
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
    lda a:$0060,y
    cmp #$E0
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
; enough MP the confusion / $0060 tests are skipped, without enough MP the cast
; still goes ahead unless one of them fails; and the target loop never advances
; X, so it tests the group's first record three times (all three targets or
; none). Needs no valid target B. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = 0 (the script yields until the next frame).
Ai_OpCastSpellOnGroup:
    jsr Ai_CheckSpellMp
    bcs @pickTargets
    lda a:$0060,y
    .a8
    cmp #$E0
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
    sbc $01,s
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
    sbc $01,s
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
; pan clamp((screenX / 2 + 4) / 8, 1, 15) (Ai_RunAndApplyAction sends them as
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

; Returns X = object + offset for the object selector (byte 1) and offset (byte 2) after the opcode:
; $80 = self, $81 / $82 = record of target A / B (not validated), $00-$7F = slot, $83-$FF = 7E:CA80 + c,
; c = bits 9-10 of the running record's address (0-3; the code adds c, not $100 * c). The byte is then
; read as typeId,x. In: Y = running record; called with A 8- or 16-bit (saves P and D). Frame: $01 = offset.
Ai_GetObjectOperand:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+2,x
    and #$00FF
    sta z:$01
    sep #$20
    .a8
    lda f:Ai_Scripts+1,x
    cmp #$80
    bcc @slot
    beq @self
    cmp #$82
    bcc @targetA
    beq @targetB
    rep #$20
    .a16
    tya
    and #$0600
    lsr a
    xba
    clc
    adc #$CA80
    bra @addOffset
@targetB:
    lda a:Actor::aiTargetB,y
    bra @slot
@targetA:
    lda a:Actor::aiTargetA,y
@slot:
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #.loword(actors)
    bra @addOffset
@self:
    rep #$20
    tya
@addOffset:
    clc
    adc z:$01
    tax
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Opcode 2D jvset obj, $off, $mask, L: branches when the byte & mask is not 0.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJvset:
    jsr Ai_GetObjectOperand
    lda a:Actor::statBlock,x
    ldx a:Actor::aiScriptPos,y
    and f:Ai_Scripts+3,x
    bne @takeBranch
    jsr Ai_SkipBranchAt4
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt4
@return:
    rts

; Opcode 2E jvclr obj, $off, $mask, L: branches when the byte & mask is 0.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJvclr:
    jsr Ai_GetObjectOperand
    lda a:Actor::statBlock,x
    ldx a:Actor::aiScriptPos,y
    and f:Ai_Scripts+3,x
    beq @takeBranch
    jsr Ai_SkipBranchAt4
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt4
@return:
    rts

; Opcode 2F jvlt obj, $off, $v, L: branches when the byte < v.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJvlt:
    jsr Ai_GetObjectOperand
    lda a:Actor::statBlock,x
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+3,x
    bcc @takeBranch
    jsr Ai_SkipBranchAt4
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt4
@return:
    rts

; Opcode 30 jvgt obj, $off, $v, L: branches when the byte > v.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJvgt:
    jsr Ai_GetObjectOperand
    lda a:Actor::statBlock,x
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+3,x
    beq @skipBranch
    bcs @takeBranch
@skipBranch:
    jsr Ai_SkipBranchAt4
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt4
@return:
    rts

; Opcode BA jvset16 obj, $off, $mask, L: branches when the word & mask is not 0.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJvset16:
    rep #$20
    .a16
    jsr Ai_GetObjectOperand
    lda a:Actor::statBlock,x
    ldx a:Actor::aiScriptPos,y
    and f:Ai_Scripts+3,x
    bne @takeBranch
    jsr Ai_SkipBranchAt5
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt5
@return:
    rts

; Opcode BB jvclr16 obj, $off, $mask, L: branches when the word & mask is 0.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJvclr16:
    rep #$20
    .a16
    jsr Ai_GetObjectOperand
    lda a:Actor::statBlock,x
    ldx a:Actor::aiScriptPos,y
    and f:Ai_Scripts+3,x
    beq @takeBranch
    jsr Ai_SkipBranchAt5
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt5
@return:
    rts

; Opcode BC jvlt16 obj, $off, $v, L: branches when the word < v.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJvlt16:
    rep #$20
    .a16
    jsr Ai_GetObjectOperand
    lda a:Actor::statBlock,x
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+3,x
    bcc @takeBranch
    jsr Ai_SkipBranchAt5
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt5
@return:
    rts

; Opcode BD jvgt16 obj, $off, $v, L: branches when the word > v.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJvgt16:
    rep #$20
    .a16
    jsr Ai_GetObjectOperand
    lda a:Actor::statBlock,x
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+3,x
    beq @skipBranch
    bcs @takeBranch
@skipBranch:
    jsr Ai_SkipBranchAt5
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt5
@return:
    rts

; Opcode DA vor obj, $off, $v: byte |= v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpVor:
    jsr Ai_GetObjectOperand
    phx
    lda a:Actor::statBlock,x
    ldx a:Actor::aiScriptPos,y
    ora f:Ai_Scripts+3,x
    plx
    sta a:Actor::statBlock,x
    jmp Ai_Advance4
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Opcode DB vand obj, $off, $v: byte &= v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpVand:
    jsr Ai_GetObjectOperand
    phx
    lda a:Actor::statBlock,x
    ldx a:Actor::aiScriptPos,y
    and f:Ai_Scripts+3,x
    plx
    sta a:Actor::statBlock,x
    jmp Ai_Advance4
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Opcode DC vset obj, $off, $v: byte = v. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpVset:
    jsr Ai_GetObjectOperand
    phx
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+3,x
    plx
    sta a:Actor::statBlock,x
    jmp Ai_Advance4
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Opcode 9D jstill L: branches when screenX and Ai_GetSelfY equal the position
; remembered by Ai_OpMark. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJstill:
    rep #$20
    .a16
    lda a:Actor::screenX,y
    cmp a:Actor::aiMarkX,y
    bne @skipBranch
    jsr Ai_GetSelfY
    cmp a:Actor::aiMarkY,y
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Opcode 9E jmoved L: branches when the position differs from the one remembered
; by Ai_OpMark. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJmoved:
    rep #$20
    .a16
    lda a:Actor::screenX,y
    cmp a:Actor::aiMarkX,y
    bne @takeBranch
    jsr Ai_GetSelfY
    cmp a:Actor::aiMarkY,y
    bne @takeBranch
    jsr Ai_SkipBranchAt1
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt1
@return:
    rts

; Opcode 9F mark: aiMarkX = screenX, aiMarkY = Ai_GetSelfY. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpMark:
    rep #$20
    .a16
    lda a:Actor::screenX,y
    sta a:Actor::aiMarkX,y
    jsr Ai_GetSelfY
    sta a:Actor::aiMarkY,y
    jmp Ai_Advance1

; Opcode 5F joffscreen obj, L: branches when the object's record is outside
; x 8..248 or y - height 8..216 (signed tests). The selector comes from
; Ai_GetObjectOperand (whose offset, the branch byte, is discarded by & $FE00).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJoffscreen:
    rep #$20
    .a16
    jsr Ai_GetObjectOperand
    txa
    and #$FE00
    tax
    lda a:Actor::screenX,x
    cmp #$0008
    bmi @testOverflowLeft
    bvs @takeBranch
    bra @testRight
@testOverflowLeft:
    bvc @takeBranch
@testRight:
    cmp #$00F8
    beq @testTop
    bmi @testOverflowRight
    bvc @takeBranch
    bra @testTop
@testOverflowRight:
    bvs @takeBranch
@testTop:
    jsr Ai_GetOtherY
    cmp #$0008
    bmi @testOverflowTop
    bvs @takeBranch
    bra @testBottom
@testOverflowTop:
    bvc @takeBranch
@testBottom:
    cmp #$00D8
    beq @skipBranch
    bmi @testOverflowBottom
    bvc @takeBranch
    bra @skipBranch
@testOverflowBottom:
    bvs @takeBranch
@skipBranch:
    jsr Ai_SkipBranchAt2
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts

; Opcode 60 jonscreen obj, L: branches when the object's record is inside x 8..248 and y - height 8..216
; (signed tests; the selector as in Ai_OpJoffscreen). In: Y = running actor record, DB = $7E, A 8-bit,
; index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJonscreen:
    rep #$20
    .a16
    jsr Ai_GetObjectOperand
    txa
    and #$FE00
    tax
    lda a:Actor::screenX,x
    cmp #$0008
    bmi @testOverflowLeft
    bvs @skipBranch
    bra @testRight
@testOverflowLeft:
    bvc @skipBranch
@testRight:
    cmp #$00F8
    beq @testTop
    bmi @testOverflowRight
    bvc @skipBranch
    bra @testTop
@testOverflowRight:
    bvs @skipBranch
@testTop:
    jsr Ai_GetOtherY
    cmp #$0008
    bmi @testOverflowTop
    bvs @skipBranch
    bra @testBottom
@testOverflowTop:
    bvc @skipBranch
@testBottom:
    cmp #$00D8
    beq @takeBranch
    bmi @testOverflowBottom
    bvc @skipBranch
    bra @takeBranch
@testOverflowBottom:
    bvs @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt2
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt2
@return:
    rts

; Opcode F2 op_F2 $v, L: compares aiChargeLevel of the actor's slot with
; attackLevel: v = 0 branches when it is > attackLevel, v != 0 branches when it
; is <= attackLevel. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJchargeLevel:
    rep #$20
    .a16
    tya
    and #$0600
    lsr a
    xba
    tax
    sep #$20
    .a8
    lda a:.loword(aiChargeLevel),x
    xba
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    beq @branchIfAbove
    xba
    cmp a:Actor::attackLevel,y
    beq @takeBranch
    bcc @takeBranch
@skipBranch:
    jsr Ai_SkipBranchAt2
    bra @return
@branchIfAbove:
    xba
    cmp a:Actor::attackLevel,y
    beq @skipBranch
    bcc @skipBranch
@takeBranch:
    jsr Ai_TakeBranchAt2
@return:
    rts
