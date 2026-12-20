; module_e/module_e_c10000.s
; C1:0000-C1:100C
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Boot_ResetFar, Lz_DecompressFar, Boot_ResetToAlternateFar, Ai_StartFar, Ai_CallReactionFar
.export Ai_RunFar, Fx_InitFieldEffectFar, Fx_UpdateFieldEffectFar, Fx_RunSpellEffectFar, Ai_OpEnd
.export Ai_AdvanceAndYield, Ai_Advance1, Ai_Advance2, Ai_Advance4, Ai_GetCounter0, Ai_GetCounter1
.export Ai_GetCounter2, Ai_GetCounter3, Ai_SetCounter0, Ai_SetCounter1, Ai_SetCounter2
.export Ai_SetCounter3, Ai_SkipBranchAt1, Ai_SkipBranchAt2, Ai_SkipBranchAt4, Ai_SkipBranchAt5
.export Ai_TakeBranchAt1, Ai_TakeBranchAt2, Ai_TakeBranchAt4, Ai_TakeBranchAt5, Ai_OpCall
.export Ai_OpReturn, Ai_GetSelfY, Ai_GetOtherY, Ai_GetDistanceClass, Ai_GetDirection
.export Ai_GetControllerCharacter, Ai_FacingToDirection, Ai_IsValidOther, Ai_IsValidMonster
.export Ai_GetTargetA, Ai_GetTargetB, Ai_OpIncC0, Ai_OpIncC1, Ai_OpIncC2, Ai_OpIncC3, Ai_OpDecC0
.export Ai_OpDecC1, Ai_OpDecC2, Ai_OpDecC3, Ai_OpMovC1C0, Ai_OpMovC2C0, Ai_OpMovC3C0, Ai_OpJnzC0
.export Ai_OpJnzC1, Ai_OpJnzC2, Ai_OpJnzC3, Ai_OpJzC0, Ai_OpJzC1, Ai_OpJzC2, Ai_OpJzC3
.export Ai_OpJnfindPartyInColumn, Ai_OpJnfindPartyInRow, Ai_OpJnfindMonsterInColumn
.export Ai_OpJnfindMonsterInRow, Ai_OpJnfindSpecialInColumn, Ai_OpJnfindSpecialInRow
.export Ai_FindPartyDist1, Ai_OpJnfindPartyDist1, Ai_FindPartyDist2, Ai_OpJnfindPartyDist2
.export Ai_FindPartyDist4, Ai_OpJnfindPartyDist4, Ai_FindPartyDist8, Ai_OpJnfindPartyDist8
.export Ai_FindPartyDistGe10, Ai_FindPartyDistLe2, Ai_OpJnfindPartyDistLe2, Ai_FindPartyDistLe4
.export Ai_OpJnfindPartyDistLe4, Ai_FindPartyDistLe8, Ai_OpJnfindPartyDistLe8
.export Ai_OpJnfindPartyDistLe30, Ai_FindMonsterDist1, Ai_OpJnfindMonsterDist1, Ai_FindMonsterDist2
.export Ai_OpJnfindMonsterDist2, Ai_FindMonsterDist4, Ai_OpJnfindMonsterDist4, Ai_FindMonsterDist8
.export Ai_OpJnfindMonsterDist8, Ai_FindMonsterDistLe2, Ai_OpJnfindMonsterDistLe2
.export Ai_FindMonsterDistLe4, Ai_OpJnfindMonsterDistLe4, Ai_FindMonsterDistLe8
.export Ai_OpJnfindMonsterDistLe8, Ai_OpJnfindSetTargetAMonsterDistLt20, Ai_OpJmonstersGt
.export Ai_FindSpecialDist1, Ai_OpJnfindSpecialDist1, Ai_FindSpecialDist2, Ai_OpJnfindSpecialDist2
.export Ai_FindSpecialDist4, Ai_OpJnfindSpecialDist4, Ai_FindSpecialDist8, Ai_OpJnfindSpecialDist8
.export Ai_FindSpecialDistLe2, Ai_OpJnfindSpecialDistLe2, Ai_FindSpecialDistLe4
.export Ai_OpJnfindSpecialDistLe4, Ai_FindSpecialDistLe8, Ai_OpJnfindSpecialDistLe8
.export Ai_OpJnotTargetAInColumnDistLe8, Ai_OpJnotTargetAInColumnDistLe4
.export Ai_OpJnotTargetAInColumnDistLe30, Ai_OpJnotTargetAInRowDistLe8, Ai_OpJnotTargetAInRowDistLe4

    .res 12, $FF
; Stale far stub (jsr $0040 / rtl), not reached: nothing jumps to C1:000C.
    .byte $20, $40, $00, $6B

; Far entry of the reset path: jml Boot_Reset (decompresses the boot program to
; 7E:8000 and runs it). Reached from the reset vector code (C0:8008), the soft
; reset in the joypad reader and the return to the title (C0:010F). Does not return.
Boot_ResetFar:
    jml Boot_Reset

; Far entry: jsr Lz_Decompress, rtl. Registers as Lz_Decompress expects.
Lz_DecompressFar:
    jsr Lz_Decompress
    rtl

; Far entry: jml Boot_ResetToAlternate (decompresses the boot program and runs its
; second entry). Reached from C0:009B. Does not return.
Boot_ResetToAlternateFar:
    jml Boot_ResetToAlternate
    .res 4, $00

; Far entry: jsr Ai_Start, rtl. In: A = AI type id, X = actor record.
; Combat_OnRevive calls it with A = $80 + slot.
Ai_StartFar:
    jsr Ai_Start
    rtl

; Far entry: jsr Ai_CallReaction, rtl. In: A = reaction index 0-2, X = actor.
Ai_CallReactionFar:
    jsr Ai_CallReaction
    rtl

; Far entry: jsr Ai_Run, rtl. In: X = actor. Called once per frame per actor by
; Ai_RunAndApplyAction.
Ai_RunFar:
    jsr Ai_Run
    rtl
    .res 4, $FF

; Far entry: jsr Fx_InitFieldEffect, rtl.
Fx_InitFieldEffectFar:
    jsr Fx_InitFieldEffect
    rtl

; Far entry: jsr Fx_UpdateFieldEffect, rtl.
Fx_UpdateFieldEffectFar:
    jsr Fx_UpdateFieldEffect
    rtl

; Far entry: jsr Fx_RunSpellEffect, rtl.
Fx_RunSpellEffectFar:
    jsr Fx_RunSpellEffect
    rtl
; C1:003C-00FF: stale copies of the handler helpers at C1:0100-01F0 (for example C1:0091-00DA
; repeats C1:0111-015A), reached by nothing. The tier 2/3 routines the tracer found in it keep
; their automatic names.
    .incbin "rom/C1003C.bin"

; Unreferenced stale copy of an AI flow helper (same code shape as Ai_OpEnd / Ai_AdvanceAndYield / Ai_Advance1-4 /
; the counter getters at C1:0100-0197; tier 2/3, partly overlapping). Left automatic (review-c).
sub_C10085:
    jsr Ai_CommitCallDepth
    ply
    .a8
    lda #$00
    sta a:Actor::aiAction,y
    lda #$00
    rts

; Unreferenced stale copy of an AI flow helper (same code shape as Ai_OpEnd / Ai_AdvanceAndYield / Ai_Advance1-4 /
; the counter getters at C1:0100-0197; tier 2/3, partly overlapping). Left automatic (review-c).
sub_C10091:
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:Actor::aiScriptPos,y
    sta a:Actor::aiScriptPos,y
    lda #$0000
    rts

; Unreferenced stale copy of an AI flow helper (same code shape as Ai_OpEnd / Ai_AdvanceAndYield / Ai_Advance1-4 /
; the counter getters at C1:0100-0197; tier 2/3, partly overlapping). Left automatic (review-c).
sub_C100A1:
    rep #$20
    .a16
    tyx
    inc a:Actor::aiScriptPos,x
    lda #$FFFF
    rts

; Unreferenced stale copy of an AI flow helper (same code shape as Ai_OpEnd / Ai_AdvanceAndYield / Ai_Advance1-4 /
; the counter getters at C1:0100-0197; tier 2/3, partly overlapping). Left automatic (review-c).
sub_C100AB:
    rep #$20
    .a16
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0002
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
    rts

; Unreferenced stale copy of an AI flow helper (same code shape as Ai_OpEnd / Ai_AdvanceAndYield / Ai_Advance1-4 /
; the counter getters at C1:0100-0197; tier 2/3, partly overlapping). Left automatic (review-c).
sub_C100BB:
    rep #$20
    .a16
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
    rts

; Unreferenced stale copy of an AI flow helper (same code shape as Ai_OpEnd / Ai_AdvanceAndYield / Ai_Advance1-4 /
; the counter getters at C1:0100-0197; tier 2/3, partly overlapping). Left automatic (review-c).
sub_C100CB:
    rep #$20
    .a16
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0004
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
    rts

; Unreferenced stale copy of an AI flow helper (same code shape as Ai_OpEnd / Ai_AdvanceAndYield / Ai_Advance1-4 /
; the counter getters at C1:0100-0197; tier 2/3, partly overlapping). Left automatic (review-c).
sub_C100DB:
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
    .byte $0B, $08, $C2, $20, $E2, $20, $B9

; Unreferenced stale copy of an AI flow helper (same code shape as Ai_OpEnd / Ai_AdvanceAndYield / Ai_Advance1-4 /
; the counter getters at C1:0100-0197; tier 2/3, partly overlapping). Left automatic (review-c).
sub_C100F0:
    lsr z:$01
    lsr a
    lsr a
    lsr a
    lsr a
    plp
    pld
    rts
    .byte $0B, $08, $C2, $20, $E2, $20, $B9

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

; Sets counter c0 to A & 15; A is preserved. In: Y = actor. Saves P and D.
Ai_SetCounter0:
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
    ora $01,s
    sta a:Actor::aiCounters,y
    pla
    plp
    pld
    rts

; Sets counter c1 to A & 15 (the value is shifted into bits 4-7). In: Y = actor.
Ai_SetCounter1:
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
    ora $01,s
    sta a:Actor::aiCounters,y
    pla
    plp
    pld
    rts

; Sets counter c2 to A & 15; A is preserved. In: Y = actor. Saves P and D.
Ai_SetCounter2:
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
    ora $01,s
    sta a:Actor::aiCounters+1,y
    pla
    plp
    pld
    rts

; Sets counter c3 to A & 15 (the value is shifted into bits 4-7). In: Y = actor.
Ai_SetCounter3:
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
    ora $01,s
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
    bne @loc_C10206
    inx
@loc_C10206:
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
; after the operand plus the displacement: 1xxxxxxx = +0..127, 11xxxxxx = -64..-1,
; 0sxxxxxx yyyyyyyy = 15-bit signed. Frame: stack local $01 = operand end.
; In: X = script address of the operand, Y = actor. Returns A = $FFFF (continue with the next instruction this frame).
Ai_TakeBranch:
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
    stx z:$01
    clc
    adc z:$01
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
    sep #$20
    .a8
    sta $02,s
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

; Opcode FF call L: pushes aiScriptPos + 3 on aiCallStack and continues at the
; big-endian script address in the operand. On the 17th level (aiCallDepth would
; reach 16) the script is restarted instead (Ai_OpEnd). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FF (continue) or 0 after a restart.
Ai_OpCall:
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
    sta z:$01
    lda a:Actor::aiScriptPos,y
    tax
    clc
    adc #$0003
    sta ($01),y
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
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Opcode 00 return: pops aiScriptPos from aiCallStack. On underflow the script is
; restarted (Ai_OpEnd). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FF (continue) or 0 after a restart.
Ai_OpReturn:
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
    sta z:$01
    lda ($01),y
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
    bra @loc_C10325
@underflow:
    jsr Ai_OpEnd
@loc_C10325:
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Returns A (16-bit) = screenY - height of the record in Y: the y the AI measures
; distances and directions with. Saves P and D.
Ai_GetSelfY:
    phd
    php
    rep #$20
    .a16
    lda a:Actor::height,y
    and #$00FF
    eor #$FFFF
    inc a
    clc
    adc a:Actor::screenY,y
    plp
    pld
    rts

; Returns A (16-bit) = screenY - height of the record in X. Saves P and D.
Ai_GetOtherY:
    phd
    php
    rep #$20
    .a16
    lda a:Actor::height,x
    and #$00FF
    eor #$FFFF
    inc a
    clc
    adc a:Actor::screenY,x
    plp
    pld
    rts

; Returns A = distance class between the records in X and Y from the squared
; distance (x = screenX, y = Ai_GetSelfY), computed with the multiplier:
; AI_DIST_WITHIN_16 / 32 / 48 / 64 / 96 or AI_DIST_FAR. An axis difference of
; 256 or more gives AI_DIST_WITHIN_64 (original quirk). Stack frame of 4 bytes:
; $01 = |d| then square, $03 = dx squared. Saves P and D; returns A 8-bit.
Ai_GetDistanceClass:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda a:Actor::screenX,x
    sec
    sbc a:Actor::screenX,y
    beq @loc_C1036E
    bcs @loc_C10372
@loc_C1036E:
    eor #$FFFF
    inc a
@loc_C10372:
    bit #$FF00
    bne @within64
    sta z:$01
    sep #$20
    .a8
    xba
    lda z:$01
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sta z:$03
    jsr Ai_GetSelfY
    sta z:$01
    jsr Ai_GetOtherY
    sec
    sbc z:$01
    beq @loc_C1039B
    bcs @loc_C1039F
@loc_C1039B:
    eor #$FFFF
    inc a
@loc_C1039F:
    bit #$FF00
    bne @within64
    sta z:$01
    sep #$20
    .a8
    xba
    lda z:$01
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    clc
    adc z:$03
    cmp #96*96
    beq @loc_C103C1
    bcs @far
@loc_C103C1:
    cmp #64*64
    beq @loc_C103C8
    bcs @within96
@loc_C103C8:
    cmp #48*48
    beq @loc_C103CF
    bcs @within64
@loc_C103CF:
    cmp #32*32
    beq @loc_C103D6
    bcs @within48
@loc_C103D6:
    cmp #16*16
    beq @within16
    bcs @within32
@within16:
    lda #AI_DIST_WITHIN_16
    bra @store
@within32:
    lda #AI_DIST_WITHIN_32
    bra @store
@within48:
    lda #AI_DIST_WITHIN_48
    bra @store
@within64:
    lda #AI_DIST_WITHIN_64
    bra @store
@within96:
    lda #AI_DIST_WITHIN_96
    bra @store
@far:
    lda #AI_DIST_FAR
@store:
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

; Classifies the position of the record in X relative to the record in Y.
; Direction bits AI_DIR_RIGHT/LEFT/DOWN/UP. Returns A (16-bit): high byte bits 0-3
; = main-axis direction (larger of |dx|, |dy|), bits 4-7 = offset along the other
; axis / 16; low byte bits 0-3 = direction including the minor axis when
; 0.75 * (major - minor) < minor, bits 4-7 = both sign bits. Differences of 256
; or more are clamped. Stack frame of 14 bytes ($0B = sign bits). Saves P and D.
Ai_GetDirection:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000E
    tcd
    tcs
    stz z:$0B
    lda a:Actor::screenX,x
    sec
    sbc a:Actor::screenX,y
    bcs @loc_C10425
    eor #$FFFF
    inc a
    pha
    lda #$0003
    sta z:$0B
    pla
@loc_C10425:
    bit #$FF00
    beq @loc_C1043A
    ora #$FF00
    eor #$FFFF
    inc a
    pha
    lda z:$0B
    eor #$0003
    sta z:$0B
    pla
@loc_C1043A:
    sta z:$01
    jsr Ai_GetSelfY
    sta z:$0D
    jsr Ai_GetOtherY
    sec
    sbc z:$0D
    bcs @loc_C10456
    eor #$FFFF
    inc a
    pha
    lda z:$0B
    ora #$000C
    sta z:$0B
    pla
@loc_C10456:
    bit #$FF00
    beq @loc_C1046B
    ora #$FF00
    eor #$FFFF
    inc a
    pha
    lda z:$0B
    eor #$000C
    sta z:$0B
    pla
@loc_C1046B:
    cmp z:$01
    beq @loc_C10471
    bcs @horizontalMajor
@loc_C10471:
    sta z:$05
    lda z:$01
    sta z:$03
    lda #$0003
    sta z:$09
    sta z:$07
    bra @classify
@horizontalMajor:
    sta z:$03
    lda z:$01
    sta z:$05
    lda #$000C
    sta z:$09
    sta z:$07
@classify:
    lda z:$03
    sec
    sbc z:$05
    lsr a
    sta z:$01
    lsr a
    clc
    adc z:$01
    cmp z:$05
    bcs @buildResult
    lda #$000F
    sta z:$09
@buildResult:
    sep #$20
    .a8
    lda #$05
    eor z:$0B
    and z:$07
    sta z:$01
    lda z:$05
    and #$F0
    ora z:$01
    xba
    lda #$05
    eor z:$0B
    and z:$09
    sta z:$01
    lda #$05
    eor z:$0B
    asl a
    asl a
    asl a
    asl a
    ora z:$01
    rep #$20
    .a16
    sta $0D,s
    tsc
    clc
    adc #$000C
    tcs
    pla
    plp
    pld
    rts

; Returns X = record of the character driven by controller A (0-2): the
; highest set bit of controllerCharMask[A] & 7 (Ai_HighestSetBit) selects
; actor 0-2; X = 0 when the controller drives none. Y is preserved.
Ai_GetControllerCharacter:
    phd
    php
    rep #$30
    .a16
    .i16
    and #$0003
    tax
    lda f:controllerCharMask,x
    and #$0007
    tax
    phy
    jsr Ai_HighestSetBit
    ply
    ldx #$0000
    sep #$20
    .a8
    cmp #$FF
    beq @return
    rep #$20
    .a16
    and #$0003
    xba
    asl a
    clc
    adc #.loword(actors)
    tax
    sep #$20
    .a8
@return:
    plp
    pld
    rts

; Returns A = direction bit for the facing of the record in Y: facing 0 ->
; AI_DIR_UP, 1 -> AI_DIR_DOWN, 2 -> AI_DIR_RIGHT, anything else -> AI_DIR_LEFT.
Ai_FacingToDirection:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:Actor::facing,y
    beq @loc_C10519
    cmp #$01
    beq @loc_C1051D
    cmp #$02
    beq @loc_C10521
    lda #AI_DIR_LEFT
    bra @loc_C10523
@loc_C10519:
    lda #AI_DIR_UP
    bra @loc_C10523
@loc_C1051D:
    lda #AI_DIR_DOWN
    bra @loc_C10523
@loc_C10521:
    lda #AI_DIR_RIGHT
@loc_C10523:
    plp
    pld
    rts

; Tests the record in X: byte 0 = 1 (active), screenX < 256 and
; screenY - height < 224. Returns A = 0 / Z set when all hold, A = $FF otherwise.
; Enter with A 8-bit; returns A 8-bit.
Ai_IsActiveOnScreen:
    lda a:$0000,x
    .a8
    cmp #$01
    bne @return
    rep #$20
    .a16
    lda a:Actor::screenX,x
    cmp #$0100
    bcs @invalid
    jsr Ai_GetOtherY
    cmp #$00E0
    bcs @invalid
    sep #$20
    .a8
    and #$00
    bra @return
@invalid:
    sep #$20
    ora #$FF
@return:
    rts

; Like Ai_IsActiveOnScreen for the record in X, and also X is not the running
; record (Y) and status has none of dead, barrel, petrified, frozen.
; Returns A = 0 / Z set when valid, A = $FF otherwise.
Ai_IsValidOther:
    lda a:$0000,x
    .a8
    cmp #$01
    bne @return
    rep #$20
    .a16
    phx
    tya
    cmp $01,s
    beq @self
    plx
    lda a:Actor::screenX,x
    cmp #$0100
    bcs @invalid
    jsr Ai_GetOtherY
    cmp #$00E0
    bcs @invalid
    lda a:Actor::status,x
    and #STATUS_DEAD | STATUS_BARREL | STATUS_PETRIFIED | STATUS_FROZEN
    bne @invalid
    sep #$20
    .a8
    and #$00
    bra @return
@self:
    plx
@invalid:
    sep #$20
    ora #$FF
@return:
    rts

; Unreferenced. Carry clear if record X is active on screen (Ai_IsActiveOnScreen) and its typeId is below
; AI_TYPE_FIRST_CHARACTER (a monster); carry set otherwise. Unlike Ai_IsValidMonster it skips the Ai_IsValidOther tests.
Ai_IsActiveMonster:
    jsr Ai_IsActiveOnScreen
    bne @loc_C10589
    lda a:Actor::typeId,x
    .a8
    cmp #AI_TYPE_FIRST_CHARACTER
    rts
@loc_C10589:
    sec
    rts

; Ai_IsValidOther and typeId < AI_TYPE_FIRST_CHARACTER for the record in X.
; Returns carry clear when it is a valid monster, set otherwise.
Ai_IsValidMonster:
    jsr Ai_IsValidOther
    bne @loc_C10596
    lda a:Actor::typeId,x
    .a8
    cmp #AI_TYPE_FIRST_CHARACTER
    rts
@loc_C10596:
    sec
    rts

; Ai_IsValidOther and typeId >= $83 (types above the three characters) for
; the record in X. Returns carry set when valid, clear otherwise.
Ai_IsValidSpecial:
    jsr Ai_IsValidOther
    bne @loc_C105A3
    lda a:Actor::typeId,x
    .a8
    cmp #$83
    rts
@loc_C105A3:
    clc
    rts

; X = record of the slot in aiTargetA, then Ai_IsActiveOnScreen on it.
; Returns Z set (A = 0) when the target is valid; A = $FF when aiTargetA is $FF
; (X unchanged then) or the target is inactive/off screen.
Ai_GetTargetA:
    lda a:Actor::aiTargetA,y
    .a8
    cmp #$FF
    beq @none
    asl a
    clc
    adc #.hibyte(.loword(actors))
    xba
    lda #$00
    tax
    jmp Ai_IsActiveOnScreen
@none:
    ora #$FF
    rts

; X = record of the slot in aiTargetB; otherwise as Ai_GetTargetA.
Ai_GetTargetB:
    lda a:Actor::aiTargetB,y
    .a8
    cmp #$FF
    beq @none
    asl a
    clc
    adc #.hibyte(.loword(actors))
    xba
    lda #$00
    tax
    jmp Ai_IsActiveOnScreen
@none:
    ora #$FF
    rts

; Returns A = slot number ((X - actors) / $200) of the record in X. Leaves A 8-bit.
Ai_RecordToSlot:
    rep #$20
    .a16
    txa
    sep #$20
    .a8
    xba
    sec
    sbc #.hibyte(.loword(actors))
    lsr a
    rts

; Opcode 1A inc c0: counter c0 + 1 (wraps in 4 bits). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpIncC0:
    jsr Ai_GetCounter0
    inc a
    jsr Ai_SetCounter0
    jmp Ai_Advance1

; Opcode 1B inc c1: counter c1 + 1 (wraps in 4 bits). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpIncC1:
    jsr Ai_GetCounter1
    inc a
    jsr Ai_SetCounter1
    jmp Ai_Advance1

; Opcode 1C inc c2: counter c2 + 1 (wraps in 4 bits). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpIncC2:
    jsr Ai_GetCounter2
    inc a
    jsr Ai_SetCounter2
    jmp Ai_Advance1

; Opcode 1D inc c3: counter c3 + 1 (wraps in 4 bits). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpIncC3:
    jsr Ai_GetCounter3
    inc a
    jsr Ai_SetCounter3
    jmp Ai_Advance1

; Opcode 1E dec c0: counter c0 - 1 (wraps in 4 bits). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpDecC0:
    jsr Ai_GetCounter0
    dec a
    jsr Ai_SetCounter0
    jmp Ai_Advance1

; Opcode 1F dec c1: counter c1 - 1 (wraps in 4 bits). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpDecC1:
    jsr Ai_GetCounter1
    dec a
    jsr Ai_SetCounter1
    jmp Ai_Advance1

; Opcode 20 dec c2: counter c2 - 1 (wraps in 4 bits). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpDecC2:
    jsr Ai_GetCounter2
    dec a
    jsr Ai_SetCounter2
    jmp Ai_Advance1

; Opcode 21 dec c3: counter c3 - 1 (wraps in 4 bits). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpDecC3:
    jsr Ai_GetCounter3
    dec a
    jsr Ai_SetCounter3
    jmp Ai_Advance1

; Opcode 22 mov c1, c0: counter c1 = c0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpMovC1C0:
    jsr Ai_GetCounter0
    jsr Ai_SetCounter1
    jmp Ai_Advance1

; Opcode 23 mov c2, c0: counter c2 = c0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpMovC2C0:
    jsr Ai_GetCounter0
    jsr Ai_SetCounter2
    jmp Ai_Advance1

; Opcode 24 mov c3, c0: counter c3 = c0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpMovC3C0:
    jsr Ai_GetCounter0
    jsr Ai_SetCounter3
    jmp Ai_Advance1

; Opcode 02 jnz c0, L: branches when counter c0 is not 0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnzC0:
    jsr Ai_GetCounter0
    .a8
    cmp #$00
    bne @takeBranch
    jsr Ai_SkipBranchAt1
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt1
@return:
    rts

; Opcode 03 jnz c1, L: branches when counter c1 is not 0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnzC1:
    jsr Ai_GetCounter1
    .a8
    cmp #$00
    bne @takeBranch
    jsr Ai_SkipBranchAt1
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt1
@return:
    rts

; Opcode 04 jnz c2, L: branches when counter c2 is not 0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnzC2:
    jsr Ai_GetCounter2
    .a8
    cmp #$00
    bne @takeBranch
    jsr Ai_SkipBranchAt1
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt1
@return:
    rts

; Opcode 05 jnz c3, L: branches when counter c3 is not 0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnzC3:
    jsr Ai_GetCounter3
    .a8
    cmp #$00
    bne @takeBranch
    jsr Ai_SkipBranchAt1
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt1
@return:
    rts

; Opcode 06 jz c0, L: branches when counter c0 is 0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJzC0:
    jsr Ai_GetCounter0
    .a8
    cmp #$00
    beq @takeBranch
    jsr Ai_SkipBranchAt1
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt1
@return:
    rts

; Opcode 07 jz c1, L: branches when counter c1 is 0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJzC1:
    jsr Ai_GetCounter1
    .a8
    cmp #$00
    beq @takeBranch
    jsr Ai_SkipBranchAt1
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt1
@return:
    rts

; Opcode 08 jz c2, L: branches when counter c2 is 0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJzC2:
    jsr Ai_GetCounter2
    .a8
    cmp #$00
    beq @takeBranch
    jsr Ai_SkipBranchAt1
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt1
@return:
    rts

; Opcode 09 jz c3, L: branches when counter c3 is 0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJzC3:
    jsr Ai_GetCounter3
    .a8
    cmp #$00
    beq @takeBranch
    jsr Ai_SkipBranchAt1
    bra @return
@takeBranch:
    jsr Ai_TakeBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-2 that pass Ai_IsValidOther whose Ai_GetDirection main axis vertical with an offset under 16 pixels
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindPartyInColumn:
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
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidOther
    bne @nextRecord
    jsr Ai_GetDirection
    xba
    bit #$F0 | AI_DIR_LEFT | AI_DIR_RIGHT
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind party, L: branches when no party has Ai_GetDirection main axis vertical with an offset under 16 pixels (Ai_FindPartyInColumn).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindPartyInColumn:
    jsr Ai_FindPartyInColumn
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-2 that pass Ai_IsValidOther whose Ai_GetDirection main axis horizontal with an offset under 16 pixels
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindPartyInRow:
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
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidOther
    bne @nextRecord
    jsr Ai_GetDirection
    xba
    bit #$F0 | AI_DIR_UP | AI_DIR_DOWN
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind party, L: branches when no party has Ai_GetDirection main axis horizontal with an offset under 16 pixels (Ai_FindPartyInRow).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindPartyInRow:
    jsr Ai_FindPartyInRow
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 3-5 that pass Ai_IsValidMonster whose Ai_GetDirection main axis vertical with an offset under 16 pixels
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
; Original slip: the loop starts at actors + 6 instead of slot 3, so it tests records 0-2
; (their byte 6 as the active byte) with the monster test; nothing in it can match a monster.
Ai_FindMonsterInColumn:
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
    ldx #.loword(actors)+6
@loop:
    jsr Ai_IsValidMonster
    bcs @nextRecord
    jsr Ai_GetDirection
    xba
    bit #$F0 | AI_DIR_LEFT | AI_DIR_RIGHT
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind monster, L: branches when no monster has Ai_GetDirection main axis vertical with an offset under 16 pixels (Ai_FindMonsterInColumn).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindMonsterInColumn:
    jsr Ai_FindMonsterInColumn
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 3-5 that pass Ai_IsValidMonster whose Ai_GetDirection main axis horizontal with an offset under 16 pixels
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
; Original slip: the loop starts at actors + 6 instead of slot 3, so it tests records 0-2
; (their byte 6 as the active byte) with the monster test; nothing in it can match a monster.
Ai_FindMonsterInRow:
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
    ldx #.loword(actors)+6
@loop:
    jsr Ai_IsValidMonster
    bcs @nextRecord
    jsr Ai_GetDirection
    xba
    bit #$F0 | AI_DIR_UP | AI_DIR_DOWN
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind monster, L: branches when no monster has Ai_GetDirection main axis horizontal with an offset under 16 pixels (Ai_FindMonsterInRow).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindMonsterInRow:
    jsr Ai_FindMonsterInRow
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-11 that pass Ai_IsValidSpecial whose Ai_GetDirection main axis vertical with an offset under 16 pixels
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindSpecialInColumn:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidSpecial
    bcc @nextRecord
    jsr Ai_GetDirection
    xba
    bit #$F0 | AI_DIR_LEFT | AI_DIR_RIGHT
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has Ai_GetDirection main axis vertical with an offset under 16 pixels (Ai_FindSpecialInColumn).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindSpecialInColumn:
    jsr Ai_FindSpecialInColumn
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-11 that pass Ai_IsValidSpecial whose Ai_GetDirection main axis horizontal with an offset under 16 pixels
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindSpecialInRow:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidSpecial
    bcc @nextRecord
    jsr Ai_GetDirection
    xba
    bit #$F0 | AI_DIR_UP | AI_DIR_DOWN
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has Ai_GetDirection main axis horizontal with an offset under 16 pixels (Ai_FindSpecialInRow).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindSpecialInRow:
    jsr Ai_FindSpecialInRow
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-2 that pass Ai_IsValidOther whose distance class AI_DIST_WITHIN_16
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindPartyDist1:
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
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidOther
    bne @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_16
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind party, L: branches when no party has distance class AI_DIST_WITHIN_16 (Ai_FindPartyDist1).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindPartyDist1:
    jsr Ai_FindPartyDist1
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-2 that pass Ai_IsValidOther whose distance class AI_DIST_WITHIN_32
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindPartyDist2:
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
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidOther
    bne @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_32
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind party, L: branches when no party has distance class AI_DIST_WITHIN_32 (Ai_FindPartyDist2).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindPartyDist2:
    jsr Ai_FindPartyDist2
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-2 that pass Ai_IsValidOther whose distance class AI_DIST_WITHIN_48
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindPartyDist4:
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
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidOther
    bne @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_48
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind party, L: branches when no party has distance class AI_DIST_WITHIN_48 (Ai_FindPartyDist4).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindPartyDist4:
    jsr Ai_FindPartyDist4
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-2 that pass Ai_IsValidOther whose distance class AI_DIST_WITHIN_64
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindPartyDist8:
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
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidOther
    bne @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_64
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind party, L: branches when no party has distance class AI_DIST_WITHIN_64 (Ai_FindPartyDist8).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindPartyDist8:
    jsr Ai_FindPartyDist8
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-2 that pass Ai_IsValidOther whose distance class AI_DIST_WITHIN_96 or AI_DIST_FAR
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindPartyDistGe10:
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
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidOther
    bne @nextRecord
    jsr Ai_GetDistanceClass
    bit #AI_DIST_WITHIN_96
    bne @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; Returns A = slot of the first of the slots 0-2 that pass Ai_IsValidOther whose distance class AI_DIST_WITHIN_32 or nearer
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindPartyDistLe2:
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
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidOther
    bne @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_32
    beq @found
    bcc @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind party, L: branches when no party has distance class AI_DIST_WITHIN_32 or nearer (Ai_FindPartyDistLe2).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindPartyDistLe2:
    jsr Ai_FindPartyDistLe2
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-2 that pass Ai_IsValidOther whose distance class AI_DIST_WITHIN_48 or nearer
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindPartyDistLe4:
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
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidOther
    bne @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_48
    beq @found
    bcc @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind party, L: branches when no party has distance class AI_DIST_WITHIN_48 or nearer (Ai_FindPartyDistLe4).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindPartyDistLe4:
    jsr Ai_FindPartyDistLe4
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-2 that pass Ai_IsValidOther whose distance class AI_DIST_WITHIN_64 or nearer
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindPartyDistLe8:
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
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidOther
    bne @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_64
    beq @found
    bcc @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind party, L: branches when no party has distance class AI_DIST_WITHIN_64 or nearer (Ai_FindPartyDistLe8).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindPartyDistLe8:
    jsr Ai_FindPartyDistLe8
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-2 that pass Ai_IsValidOther whose distance class AI_DIST_FAR (any) or nearer
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindPartyDistLe30:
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
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidOther
    bne @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_FAR
    beq @found
    bcc @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind party, L: branches when no party has distance class AI_DIST_FAR (any) or nearer (Ai_FindPartyDistLe30).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindPartyDistLe30:
    jsr Ai_FindPartyDistLe30
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 3-5 that pass Ai_IsValidMonster whose distance class AI_DIST_WITHIN_16
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindMonsterDist1:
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
    bcs @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_16
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind monster, L: branches when no monster has distance class AI_DIST_WITHIN_16 (Ai_FindMonsterDist1).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindMonsterDist1:
    jsr Ai_FindMonsterDist1
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 3-5 that pass Ai_IsValidMonster whose distance class AI_DIST_WITHIN_32
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindMonsterDist2:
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
    bcs @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_32
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind monster, L: branches when no monster has distance class AI_DIST_WITHIN_32 (Ai_FindMonsterDist2).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindMonsterDist2:
    jsr Ai_FindMonsterDist2
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 3-5 that pass Ai_IsValidMonster whose distance class AI_DIST_WITHIN_48
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindMonsterDist4:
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
    bcs @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_48
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind monster, L: branches when no monster has distance class AI_DIST_WITHIN_48 (Ai_FindMonsterDist4).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindMonsterDist4:
    jsr Ai_FindMonsterDist4
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 3-5 that pass Ai_IsValidMonster whose distance class AI_DIST_WITHIN_64
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindMonsterDist8:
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
    bcs @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_64
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind monster, L: branches when no monster has distance class AI_DIST_WITHIN_64 (Ai_FindMonsterDist8).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindMonsterDist8:
    jsr Ai_FindMonsterDist8
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 3-5 that pass Ai_IsValidMonster whose distance class AI_DIST_WITHIN_32 or nearer
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindMonsterDistLe2:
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
    bcs @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_32
    beq @found
    bcc @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind monster, L: branches when no monster has distance class AI_DIST_WITHIN_32 or nearer (Ai_FindMonsterDistLe2).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindMonsterDistLe2:
    jsr Ai_FindMonsterDistLe2
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 3-5 that pass Ai_IsValidMonster whose distance class AI_DIST_WITHIN_48 or nearer
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindMonsterDistLe4:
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
    bcs @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_48
    beq @found
    bcc @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind monster, L: branches when no monster has distance class AI_DIST_WITHIN_48 or nearer (Ai_FindMonsterDistLe4).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindMonsterDistLe4:
    jsr Ai_FindMonsterDistLe4
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 3-5 that pass Ai_IsValidMonster whose distance class AI_DIST_WITHIN_64 or nearer
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindMonsterDistLe8:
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
    bcs @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_64
    beq @found
    bcc @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind monster, L: branches when no monster has distance class AI_DIST_WITHIN_64 or nearer (Ai_FindMonsterDistLe8).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindMonsterDistLe8:
    jsr Ai_FindMonsterDistLe8
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 3-5 that pass Ai_IsValidMonster whose distance class nearer than AI_DIST_FAR
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindMonsterDistLt20:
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
    bcs @nextRecord
    jsr Ai_GetDistanceClass
    cmp #$20
    bmi @loc_C10D03
    bvs @found
    bra @nextRecord
@loc_C10D03:
    bvc @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; Opcode D6 jnfind_seta monster, d<20, L: branches when no monster has distance class nearer than AI_DIST_FAR;
; otherwise aiTargetA = the slot found (Ai_FindMonsterDistLt20). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindSetTargetAMonsterDistLt20:
    jsr Ai_FindMonsterDistLt20
    .a8
    cmp #$FF
    bne @loc_C10D2C
    jsr Ai_TakeBranchAt1
    bra @return
@loc_C10D2C:
    sta a:Actor::aiTargetA,y
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = number of records in slots 3-5 that pass Ai_IsActiveOnScreen.
; Stack frame: $01 = loop count, $02 = result.
Ai_CountActiveMonsters:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    stz z:$02
    .i16
    ldx #.loword(actors)+3*.sizeof(Actor)
@loop:
    jsr Ai_IsActiveOnScreen
    bne @nextRecord
    inc z:$02
@nextRecord:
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
    lda z:$02
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Opcode F5 jmonsters_gt $n, L: branches when more than n monsters (slots 3-5)
; are active and on screen (Ai_CountActiveMonsters). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJmonstersGt:
    jsr Ai_CountActiveMonsters
    ldx a:Actor::aiScriptPos,y
    cmp f:Ai_Scripts+1,x
    beq @skipBranch
    bcc @skipBranch
    jsr Ai_TakeBranchAt2
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt2
@return:
    rts

; Returns A = slot of the first of the slots 0-11 that pass Ai_IsValidSpecial whose distance class AI_DIST_WITHIN_16
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindSpecialDist1:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidSpecial
    bcc @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_16
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has distance class AI_DIST_WITHIN_16 (Ai_FindSpecialDist1).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindSpecialDist1:
    jsr Ai_FindSpecialDist1
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-11 that pass Ai_IsValidSpecial whose distance class AI_DIST_WITHIN_32
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindSpecialDist2:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidSpecial
    bcc @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_32
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has distance class AI_DIST_WITHIN_32 (Ai_FindSpecialDist2).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindSpecialDist2:
    jsr Ai_FindSpecialDist2
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-11 that pass Ai_IsValidSpecial whose distance class AI_DIST_WITHIN_48
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindSpecialDist4:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidSpecial
    bcc @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_48
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has distance class AI_DIST_WITHIN_48 (Ai_FindSpecialDist4).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindSpecialDist4:
    jsr Ai_FindSpecialDist4
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-11 that pass Ai_IsValidSpecial whose distance class AI_DIST_WITHIN_64
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindSpecialDist8:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidSpecial
    bcc @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_64
    beq @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has distance class AI_DIST_WITHIN_64 (Ai_FindSpecialDist8).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindSpecialDist8:
    jsr Ai_FindSpecialDist8
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-11 that pass Ai_IsValidSpecial whose distance class AI_DIST_WITHIN_32 or nearer
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindSpecialDistLe2:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidSpecial
    bcc @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_32
    beq @found
    bcc @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has distance class AI_DIST_WITHIN_32 or nearer (Ai_FindSpecialDistLe2).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindSpecialDistLe2:
    jsr Ai_FindSpecialDistLe2
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-11 that pass Ai_IsValidSpecial whose distance class AI_DIST_WITHIN_48 or nearer
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindSpecialDistLe4:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidSpecial
    bcc @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_48
    beq @found
    bcc @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has distance class AI_DIST_WITHIN_48 or nearer (Ai_FindSpecialDistLe4).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindSpecialDistLe4:
    jsr Ai_FindSpecialDistLe4
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = slot of the first of the slots 0-11 that pass Ai_IsValidSpecial whose distance class AI_DIST_WITHIN_64 or nearer
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindSpecialDistLe8:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #.loword(actors)
@loop:
    jsr Ai_IsValidSpecial
    bcc @nextRecord
    jsr Ai_GetDistanceClass
    cmp #AI_DIST_WITHIN_64
    beq @found
    bcc @found
@nextRecord:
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
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta $01,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has distance class AI_DIST_WITHIN_64 or nearer (Ai_FindSpecialDistLe8).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
Ai_OpJnfindSpecialDistLe8:
    jsr Ai_FindSpecialDistLe8
    .a8
    cmp #$FF
    bne @skipBranch
    jsr Ai_TakeBranchAt1
    bra @return
@skipBranch:
    jsr Ai_SkipBranchAt1
@return:
    rts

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
