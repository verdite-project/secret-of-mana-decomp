; ai/op_jnot_slot_dist.s
; C1:1899-C1:19F1
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_OpJnotSlotDist1, Ai_OpJnotSlotDist2, Ai_OpJnotSlotDist4, Ai_OpJnotSlotDist8

; Opcode 36 jnotslot $s, d==1, L: branches when slot s is not active (byte 0 != 1) or its
; distance class from the actor is not AI_DIST_WITHIN_16. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $36.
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
; Never runs: no AI script uses opcode $3C.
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
; Never runs: no AI script uses opcode $42.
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
; Never runs: no AI script uses opcode $48.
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
