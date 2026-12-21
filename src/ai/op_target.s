; ai/op_target.s
; C1:131F-C1:1657
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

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
.export Ai_OpSetTargetBFromA, Ai_OpClearTargetB

; seta party: aiTargetA = slot of the first party with distance class AI_DIST_WITHIN_16 (Ai_FindPartyDist1), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpSetTargetAPartyDist1:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jsr Ai_FindPartyDist1
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta party: aiTargetA = slot of the first party with distance class AI_DIST_WITHIN_32 (Ai_FindPartyDist2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $A8.
Ai_OpSetTargetAPartyDist2:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jsr Ai_FindPartyDist2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta party: aiTargetA = slot of the first party with distance class AI_DIST_WITHIN_48 (Ai_FindPartyDist4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $AB.
Ai_OpSetTargetAPartyDist4:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jsr Ai_FindPartyDist4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta party: aiTargetA = slot of the first party with distance class AI_DIST_WITHIN_64 (Ai_FindPartyDist8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $AE.
Ai_OpSetTargetAPartyDist8:
    .a8
    lda #AI_TARGET_NONE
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
    lda #AI_TARGET_NONE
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
    lda #AI_TARGET_NONE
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
    lda #AI_TARGET_NONE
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
    lda #AI_TARGET_NONE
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
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jsr Ai_FindMonsterDist1
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta monster: aiTargetA = slot of the first monster with distance class AI_DIST_WITHIN_32 (Ai_FindMonsterDist2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $A9.
Ai_OpSetTargetAMonsterDist2:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jsr Ai_FindMonsterDist2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta monster: aiTargetA = slot of the first monster with distance class AI_DIST_WITHIN_48 (Ai_FindMonsterDist4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $AC.
Ai_OpSetTargetAMonsterDist4:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jsr Ai_FindMonsterDist4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta monster: aiTargetA = slot of the first monster with distance class AI_DIST_WITHIN_64 (Ai_FindMonsterDist8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $AF.
Ai_OpSetTargetAMonsterDist8:
    .a8
    lda #AI_TARGET_NONE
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
    lda #AI_TARGET_NONE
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
    lda #AI_TARGET_NONE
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
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jsr Ai_FindMonsterDistLe8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta special: aiTargetA = slot of the first special with distance class AI_DIST_WITHIN_16 (Ai_FindSpecialDist1), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $A7.
Ai_OpSetTargetASpecialDist1:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jsr Ai_FindSpecialDist1
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta special: aiTargetA = slot of the first special with distance class AI_DIST_WITHIN_32 (Ai_FindSpecialDist2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $AA.
Ai_OpSetTargetASpecialDist2:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jsr Ai_FindSpecialDist2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta special: aiTargetA = slot of the first special with distance class AI_DIST_WITHIN_48 (Ai_FindSpecialDist4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $AD.
Ai_OpSetTargetASpecialDist4:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jsr Ai_FindSpecialDist4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta special: aiTargetA = slot of the first special with distance class AI_DIST_WITHIN_64 (Ai_FindSpecialDist8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $B0.
Ai_OpSetTargetASpecialDist8:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jsr Ai_FindSpecialDist8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta special: aiTargetA = slot of the first special with distance class AI_DIST_WITHIN_32 or nearer (Ai_FindSpecialDistLe2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $B3.
Ai_OpSetTargetASpecialDistLe2:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jsr Ai_FindSpecialDistLe2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta special: aiTargetA = slot of the first special with distance class AI_DIST_WITHIN_48 or nearer (Ai_FindSpecialDistLe4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $B6.
Ai_OpSetTargetASpecialDistLe4:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jsr Ai_FindSpecialDistLe4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; seta special: aiTargetA = slot of the first special with distance class AI_DIST_WITHIN_64 or nearer (Ai_FindSpecialDistLe8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $B9.
Ai_OpSetTargetASpecialDistLe8:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jsr Ai_FindSpecialDistLe8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetA,y
@notFound:
    jmp Ai_Advance1

; Opcode A4 seta self: aiTargetA = the actor's own slot. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $A4.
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
; Never runs: no AI script uses opcode $A1.
Ai_OpSetTargetAFromB:
    lda a:Actor::aiTargetB,y
    sta a:Actor::aiTargetA,y
    jmp Ai_Advance1

; Opcode A0 seta none: aiTargetA = $FF. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpClearTargetA:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetA,y
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_16 (Ai_FindPartyDist1), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $C5.
Ai_OpSetTargetBPartyDist1:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDist1
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_32 (Ai_FindPartyDist2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $C8.
Ai_OpSetTargetBPartyDist2:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDist2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_48 (Ai_FindPartyDist4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $CB.
Ai_OpSetTargetBPartyDist4:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDist4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_64 (Ai_FindPartyDist8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $CE.
Ai_OpSetTargetBPartyDist8:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDist8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_96 or AI_DIST_FAR (Ai_FindPartyDistGe10), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $5E.
Ai_OpSetTargetBPartyDistGe10:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDistGe10
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_32 or nearer (Ai_FindPartyDistLe2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $D1.
Ai_OpSetTargetBPartyDistLe2:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDistLe2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_48 or nearer (Ai_FindPartyDistLe4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $D4.
Ai_OpSetTargetBPartyDistLe4:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDistLe4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb party: aiTargetB = slot of the first party with distance class AI_DIST_WITHIN_64 or nearer (Ai_FindPartyDistLe8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $D7.
Ai_OpSetTargetBPartyDistLe8:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindPartyDistLe8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb monster: aiTargetB = slot of the first monster with distance class AI_DIST_WITHIN_16 (Ai_FindMonsterDist1), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $C6.
Ai_OpSetTargetBMonsterDist1:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindMonsterDist1
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb monster: aiTargetB = slot of the first monster with distance class AI_DIST_WITHIN_32 (Ai_FindMonsterDist2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $C9.
Ai_OpSetTargetBMonsterDist2:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindMonsterDist2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb monster: aiTargetB = slot of the first monster with distance class AI_DIST_WITHIN_48 (Ai_FindMonsterDist4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $CC.
Ai_OpSetTargetBMonsterDist4:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindMonsterDist4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb monster: aiTargetB = slot of the first monster with distance class AI_DIST_WITHIN_64 (Ai_FindMonsterDist8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $CF.
Ai_OpSetTargetBMonsterDist8:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindMonsterDist8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb monster: aiTargetB = slot of the first monster with distance class AI_DIST_WITHIN_32 or nearer (Ai_FindMonsterDistLe2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $D2.
Ai_OpSetTargetBMonsterDistLe2:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindMonsterDistLe2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb monster: aiTargetB = slot of the first monster with distance class AI_DIST_WITHIN_48 or nearer (Ai_FindMonsterDistLe4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $D5.
Ai_OpSetTargetBMonsterDistLe4:
    .a8
    lda #AI_TARGET_NONE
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
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindMonsterDistLe8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb special: aiTargetB = slot of the first special with distance class AI_DIST_WITHIN_16 (Ai_FindSpecialDist1), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $C7.
Ai_OpSetTargetBSpecialDist1:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindSpecialDist1
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb special: aiTargetB = slot of the first special with distance class AI_DIST_WITHIN_32 (Ai_FindSpecialDist2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $CA.
Ai_OpSetTargetBSpecialDist2:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindSpecialDist2
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb special: aiTargetB = slot of the first special with distance class AI_DIST_WITHIN_48 (Ai_FindSpecialDist4), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $CD.
Ai_OpSetTargetBSpecialDist4:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindSpecialDist4
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb special: aiTargetB = slot of the first special with distance class AI_DIST_WITHIN_64 (Ai_FindSpecialDist8), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $D0.
Ai_OpSetTargetBSpecialDist8:
    .a8
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jsr Ai_FindSpecialDist8
    cmp #$FF
    beq @notFound
    sta a:Actor::aiTargetB,y
@notFound:
    jmp Ai_Advance1

; setb special: aiTargetB = slot of the first special with distance class AI_DIST_WITHIN_32 or nearer (Ai_FindSpecialDistLe2), $FF when none.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $D3.
Ai_OpSetTargetBSpecialDistLe2:
    .a8
    lda #AI_TARGET_NONE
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
    lda #AI_TARGET_NONE
    sta a:Actor::aiTargetB,y
    jmp Ai_Advance1
