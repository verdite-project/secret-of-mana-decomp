; ai/op_target_slot.s
; C1:1FD1-C1:1FEB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_OpSetTargetASlot, Ai_OpSetTargetBSlot

; Opcode F0 seta $s: aiTargetA = s. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $F0.
Ai_OpSetTargetASlot:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiTargetA,y
    jmp Ai_Advance2

; Opcode F1 setb $s: aiTargetB = s. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $F1.
Ai_OpSetTargetBSlot:
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    sta a:Actor::aiTargetB,y
    jmp Ai_Advance2
