; ai/op_flow.s
; C1:0100-C1:032E
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_OpEnd, Ai_AdvanceAndYield, Ai_Advance1, Ai_Advance2, Ai_Advance4, Ai_GetCounter0
.export Ai_GetCounter1, Ai_GetCounter2, Ai_GetCounter3, Ai_SetCounter0, Ai_SetCounter1
.export Ai_SetCounter2, Ai_SetCounter3, Ai_SkipBranchAt1, Ai_SkipBranchAt2, Ai_SkipBranchAt4
.export Ai_SkipBranchAt5, Ai_TakeBranchAt1, Ai_TakeBranchAt2, Ai_TakeBranchAt4, Ai_TakeBranchAt5
.export Ai_OpCall, Ai_OpReturn

; Restarts the script of the actor's type (Ai_Restart with typeId) and clears
; aiAction. Opcode end (7D-9C, A2, A3, C2, C3, D9, DD, DE, F8); also used on call
; stack overflow/underflow and by Ai_Run after 256 steps. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = 0 (the script yields until the next frame).
Ai_OpEnd:
    phy
    tyx
    lda a:Actor::typeId,y
    jsr Ai_Restart
    ply
    .a8
    lda #$00
    sta a:Actor::aiAction,y
    lda #$00
    rts

; Adds A (8-bit, instruction length) to aiScriptPos. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = 0 (the script yields until the next frame).
Ai_AdvanceAndYield:
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:Actor::aiScriptPos,y
    sta a:Actor::aiScriptPos,y
    lda #$0000
    rts

; aiScriptPos += 1. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_Advance1:
    rep #$20
    .a16
    tyx
    inc a:Actor::aiScriptPos,x
    lda #$FFFF
    rts

; aiScriptPos += 2. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_Advance2:
    rep #$20
    .a16
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0002
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
    rts

; aiScriptPos += 3. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame). Not referenced.
Ai_Advance3:
    rep #$20
    .a16
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
    rts

; aiScriptPos += 4. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_Advance4:
    rep #$20
    .a16
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0004
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
    rts

; Returns A = counter c0 (aiCounters bits 0-3). In: Y = actor. Saves P and D.
Ai_GetCounter0:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:Actor::aiCounters,y
    and #$0F
    plp
    pld
    rts

; Returns A = counter c1 (aiCounters bits 4-7). In: Y = actor. Saves P and D.
Ai_GetCounter1:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:Actor::aiCounters,y
    lsr a
    lsr a
    lsr a
    lsr a
    plp
    pld
    rts

; Returns A = counter c2 (aiCounters+1 bits 0-3). In: Y = actor. Saves P and D.
Ai_GetCounter2:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:Actor::aiCounters+1,y
    and #$0F
    plp
    pld
    rts

; Returns A = counter c3 (aiCounters+1 bits 4-7). In: Y = actor. Saves P and D.
Ai_GetCounter3:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:Actor::aiCounters+1,y
    lsr a
    lsr a
    lsr a
    lsr a
    plp
    pld
    rts

; Sets counter c0 to A & 15. In: Y = actor. Out: A = A & 15 (the low byte is masked). Saves P and D.
Ai_SetCounter0:
@counterValue = $01                     ; stack: operand & $0F: the new low nibble
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    and #$0F
    pha
    lda a:Actor::aiCounters,y
    and #$F0
    ora @counterValue,s
    sta a:Actor::aiCounters,y
    pla
    plp
    pld
    rts

; Sets counter c1 to A & 15 (shifted into bits 4-7). In: Y = actor. Out: A = the value << 4 (not
; preserved). Saves P and D.
Ai_SetCounter1:
@counterValue = $01                     ; stack: operand << 4: the new high nibble
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    asl a
    asl a
    asl a
    asl a
    pha
    lda a:Actor::aiCounters,y
    and #$0F
    ora @counterValue,s
    sta a:Actor::aiCounters,y
    pla
    plp
    pld
    rts

; Sets counter c2 to A & 15. In: Y = actor. Out: A = A & 15 (the low byte is masked). Saves P and D.
Ai_SetCounter2:
@counterValue = $01                     ; stack: operand & $0F: the new low nibble
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    and #$0F
    pha
    lda a:Actor::aiCounters+1,y
    and #$F0
    ora @counterValue,s
    sta a:Actor::aiCounters+1,y
    pla
    plp
    pld
    rts

; Sets counter c3 to A & 15 (shifted into bits 4-7). In: Y = actor. Out: A = the value << 4 (not
; preserved). Saves P and D.
Ai_SetCounter3:
@counterValue = $01                     ; stack: operand << 4: the new high nibble
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    asl a
    asl a
    asl a
    asl a
    pha
    lda a:Actor::aiCounters+1,y
    and #$0F
    ora @counterValue,s
    sta a:Actor::aiCounters+1,y
    pla
    plp
    pld
    rts

; Sets aiScriptPos past the branch operand at Ai_Scripts + X (1 byte when
; bit 7 of its first byte is set, else 2). In: X = script address of the
; operand, Y = actor. Returns A = $FFFF (continue with the next instruction this frame).
Ai_SkipBranchOperand:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda f:Ai_Scripts,x
    bit #$80
    bne @oneByte
    inx
@oneByte:
    inx
    rep #$20
    .a16
    txa
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
    plp
    pld
    rts

; Ai_SkipBranchOperand for the branch operand at aiScriptPos + 1 (the instruction has 1 byte(s)
; before it). In: Y = actor. Returns A = $FFFF (continue with the next instruction this frame).
Ai_SkipBranchAt1:
    ldx a:Actor::aiScriptPos,y
    inx
    jsr Ai_SkipBranchOperand
    rts

; Ai_SkipBranchOperand for the branch operand at aiScriptPos + 2 (the instruction has 2 byte(s)
; before it). In: Y = actor. Returns A = $FFFF (continue with the next instruction this frame).
Ai_SkipBranchAt2:
    ldx a:Actor::aiScriptPos,y
    inx
    inx
    jsr Ai_SkipBranchOperand
    rts

; Ai_SkipBranchOperand for the branch operand at aiScriptPos + 3 (the instruction has 3 byte(s)
; before it). In: Y = actor. Returns A = $FFFF (continue with the next instruction this frame). Not referenced.
Ai_SkipBranchAt3:
    ldx a:Actor::aiScriptPos,y
    inx
    inx
    inx
    jsr Ai_SkipBranchOperand
    rts

; Ai_SkipBranchOperand for the branch operand at aiScriptPos + 4 (the instruction has 4 byte(s)
; before it). In: Y = actor. Returns A = $FFFF (continue with the next instruction this frame).
Ai_SkipBranchAt4:
    ldx a:Actor::aiScriptPos,y
    inx
    inx
    inx
    inx
    jsr Ai_SkipBranchOperand
    rts

; Ai_SkipBranchOperand for the branch operand at aiScriptPos + 5 (the instruction has 5 byte(s)
; before it). In: Y = actor. Returns A = $FFFF (continue with the next instruction this frame).
Ai_SkipBranchAt5:
    ldx a:Actor::aiScriptPos,y
    inx
    inx
    inx
    inx
    inx
    jsr Ai_SkipBranchOperand
    rts

; Decodes the branch operand at Ai_Scripts + X and sets aiScriptPos to the byte
; after the operand plus the displacement: 10xxxxxx = +0..63, 11xxxxxx = -64..-1,
; 0sxxxxxx yyyyyyyy = 15-bit signed. Frame: stack local $01 = operand end.
; In: X = script address of the operand, Y = actor. Returns A = $FFFF (continue with the next instruction this frame).
Ai_TakeBranch:
@operandEnd = $01                       ; script address after the operand (X at entry is the operand)
@returnA = $02                          ; stack: high byte of the pushed X; the second PLA of the epilogue pulls it into A
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    lda f:Ai_Scripts,x
    sep #$20
    .a8
    bit #$80
    beq @longForm
    bit #$40
    bne @shortBackward
    and #$7F
    xba
    lda #$00
    bra @addDisplacement
@shortBackward:
    xba
    lda #$FF
    bra @addDisplacement
@longForm:
    inx
    bit #$40
    beq @addDisplacement
    ora #$80
@addDisplacement:
    xba
    rep #$20
    .a16
    inc a
    stx z:@operandEnd
    clc
    adc z:@operandEnd
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
    sep #$20
    .a8
    sta @returnA,s
    pla
    pla
    plp
    pld
    rts

; Ai_TakeBranch for the branch operand at aiScriptPos + 1. In: Y = actor. Returns A = $FFFF (continue with the next instruction this frame).
; Also the handler of opcode 01 goto L.
Ai_TakeBranchAt1:
    ldx a:Actor::aiScriptPos,y
    inx
    jsr Ai_TakeBranch
    rts

; Ai_TakeBranch for the branch operand at aiScriptPos + 2. In: Y = actor. Returns A = $FFFF (continue with the next instruction this frame).
Ai_TakeBranchAt2:
    ldx a:Actor::aiScriptPos,y
    inx
    inx
    jsr Ai_TakeBranch
    rts

; Ai_TakeBranch for the branch operand at aiScriptPos + 3. In: Y = actor. Returns A = $FFFF (continue with the next instruction this frame).
; Not referenced.
Ai_TakeBranchAt3:
    ldx a:Actor::aiScriptPos,y
    inx
    inx
    inx
    jsr Ai_TakeBranch
    rts

; Ai_TakeBranch for the branch operand at aiScriptPos + 4. In: Y = actor. Returns A = $FFFF (continue with the next instruction this frame).
Ai_TakeBranchAt4:
    ldx a:Actor::aiScriptPos,y
    inx
    inx
    inx
    inx
    jsr Ai_TakeBranch
    rts

; Ai_TakeBranch for the branch operand at aiScriptPos + 5. In: Y = actor. Returns A = $FFFF (continue with the next instruction this frame).
Ai_TakeBranchAt5:
    ldx a:Actor::aiScriptPos,y
    inx
    inx
    inx
    inx
    inx
    jsr Ai_TakeBranch
    rts

; Opcode FF call L: pushes aiScriptPos + 3 on aiCallStack and continues at the big-endian script
; address in the operand. When aiCallDepth would reach 16 (a call made at depth 15) the script is
; restarted instead (Ai_OpEnd). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FF (continue) or 0 after a restart.
Ai_OpCall:
@stackSlot = $01                        ; Actor::aiCallStack + 2 * aiCallDepth (with Y = the actor)
@returnA = $02                          ; stack: high byte of the pushed X; the second PLA of the epilogue pulls it into A
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    lda a:Actor::aiCallDepth,y
    asl a
    and #$00FF
    clc
    adc #Actor::aiCallStack
    sta z:@stackSlot
    lda a:Actor::aiScriptPos,y
    tax
    clc
    adc #$0003
    sta (@stackSlot),y
    lda f:Ai_Scripts+1,x
    xba
    sta a:Actor::aiScriptPos,y
    sep #$20
    .a8
    lda a:Actor::aiCallDepth,y
    inc a
    cmp #$10
    bcs @overflow
    sta a:Actor::aiCallDepth,y
    lda #$FF
    bra @exit
@overflow:
    jsr Ai_OpEnd
@exit:
    sta @returnA,s
    pla
    pla
    plp
    pld
    rts

; Opcode 00 return: pops aiScriptPos from aiCallStack. On underflow the script is
; restarted (Ai_OpEnd). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FF (continue) or 0 after a restart.
Ai_OpReturn:
@stackSlot = $01                        ; Actor::aiCallStack + 2 * the new aiCallDepth (with Y = the actor)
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
    lda a:Actor::aiCallDepth,y
    dec a
    cmp #$10
    bcs @underflow
    sta a:Actor::aiCallDepth,y
    asl a
    rep #$20
    .a16
    and #$00FF
    clc
    adc #Actor::aiCallStack
    sta z:@stackSlot
    lda (@stackSlot),y
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
    bra @return
@underflow:
    jsr Ai_OpEnd
@return:
    sep #$20
    .a8
    sta @returnA,s
    pla
    pla
    plp
    pld
    rts
