; ai/op_record.s
; C1:1FEB-C1:2257
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_OpJvset, Ai_OpJvclr, Ai_OpJvlt, Ai_OpJvgt, Ai_OpJvset16, Ai_OpJvclr16, Ai_OpJvlt16
.export Ai_OpJvgt16, Ai_OpVor, Ai_OpVand, Ai_OpVset, Ai_OpJstill, Ai_OpJmoved, Ai_OpMark
.export Ai_OpJoffscreen, Ai_OpJonscreen, Ai_OpJchargeLevel

; Returns X = object + offset for the object selector (byte 1) and offset (byte 2) after the opcode:
; $80 = self, $81 / $82 = record of target A / B (not validated), $00-$7F = slot, $83-$FF = 7E:CA80 + c,
; c = bits 9-10 of the running record's address (0-3; the code adds c, not $100 * c). The byte is then
; read as statBlock,x (for $83-$FF that is 7E:CC00 + c + offset, the saved game-state block).
; In: Y = running record; called with A 8- or 16-bit (saves P and D). Frame: $01 = offset.
Ai_GetObjectOperand:
@offset = $01                           ; operand byte 2
@returnA = $02                          ; stack: high byte of the pushed X; the second PLA of the epilogue pulls it into A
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
    sta z:@offset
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
    adc z:@offset
    tax
    sep #$20
    .a8
    sta @returnA,s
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
; Never runs: no AI script uses opcode $DA.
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
; Never runs: no AI script uses opcode $DB.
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
; Each signed test is cmp with bmi and bvs / bvc, and CMP leaves V alone: V is still the opcode's
; entry value, and with V set every object reads as outside.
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
; (signed tests, V and selector as in Ai_OpJoffscreen). In: Y = running actor record, DB = $7E, A 8-bit,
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

; Opcode F2 op_F2 $v, L: compares aiChargeLevel + c, c = bits 9-10 of the actor's record address
; (the slot for the characters, slots 0-2, whose three bytes the array holds; slot 3 would read the
; byte after it, 7E:CC80, and slots 4 and 5 entries 0 and 1) with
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
