; ai/op_jnot.s
; C1:0F71-C1:131F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_OpJnotTargetAInColumnDistLe8, Ai_OpJnotTargetAInColumnDistLe4
.export Ai_OpJnotTargetAInColumnDistLe30, Ai_OpJnotTargetAInRowDistLe8, Ai_OpJnotTargetAInRowDistLe4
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

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; Ai_GetDirection main axis vertical with an offset under 16 pixels and distance class AI_DIST_WITHIN_64 or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetAInColumnDistLe8:
    jsr Ai_GetTargetA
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

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; Ai_GetDirection main axis vertical with an offset under 16 pixels and distance class AI_DIST_WITHIN_48 or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetAInColumnDistLe4:
    jsr Ai_GetTargetA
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

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; Ai_GetDirection main axis vertical with an offset under 16 pixels and distance class AI_DIST_FAR (any) or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetAInColumnDistLe30:
    jsr Ai_GetTargetA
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

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; Ai_GetDirection main axis horizontal with an offset under 16 pixels and distance class AI_DIST_WITHIN_64 or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetAInRowDistLe8:
    jsr Ai_GetTargetA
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

; jnot ta, L: branches when target A is invalid (Ai_GetTargetA) or the condition fails:
; Ai_GetDirection main axis horizontal with an offset under 16 pixels and distance class AI_DIST_WITHIN_48 or nearer.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnotTargetAInRowDistLe4:
    jsr Ai_GetTargetA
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
; Never runs: no AI script uses opcode $67.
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
; Never runs: no AI script uses opcode $69.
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
; Never runs: no AI script uses opcode $6B.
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
; Never runs: no AI script uses opcode $70.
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
; Never runs: no AI script uses opcode $72.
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
; Never runs: no AI script uses opcode $74.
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
; Never runs: no AI script uses opcode $76.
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
; Never runs: no AI script uses opcode $78.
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
; Never runs: no AI script uses opcode $7A.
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
; Never runs: no AI script uses opcode $7C.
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
; Never runs: no AI script uses opcode $3A.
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
; Never runs: no AI script uses opcode $40.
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
; Never runs: no AI script uses opcode $59.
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
; Never runs: no AI script uses opcode $5B.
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
; Never runs: no AI script uses opcode $5C.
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
; Never runs: no AI script uses opcode $35.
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
; Never runs: no AI script uses opcode $3B.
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
; Never runs: no AI script uses opcode $41.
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
; Never runs: no AI script uses opcode $47.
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
; Never runs: no AI script uses opcode $4D.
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
; Never runs: no AI script uses opcode $52.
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
; Never runs: no AI script uses opcode $57.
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
