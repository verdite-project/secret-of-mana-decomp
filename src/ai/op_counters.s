; ai/op_counters.s
; C1:1657-C1:19F1
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_OpSetAttackLevelC0, Ai_OpToggleWeapon, Ai_OpSetC0, Ai_OpSetC1, Ai_OpSetC2, Ai_OpSetC3
.export Ai_OpRandC0, Ai_OpRandC1, Ai_OpRandC2, Ai_OpRandC3, Ai_OpJneC0, Ai_OpJneC1, Ai_OpJneC2
.export Ai_OpJneC3, Ai_OpJeqC0, Ai_OpJeqC1, Ai_OpJeqC2, Ai_OpJeqC3, Ai_OpJgtC0, Ai_OpJgtC1
.export Ai_OpJgtC2, Ai_OpJgtC3, Ai_OpJltC0, Ai_OpJltC1, Ai_OpJltC2, Ai_OpJltC3, Ai_OpJnotSlotDist1
.export Ai_OpJnotSlotDist2, Ai_OpJnotSlotDist4, Ai_OpJnotSlotDist8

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
@maximum = $01                          ; n: the operand's low nibble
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
    phy
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts+1,x
    and #$0F
    beq @return
    sta z:@maximum
@retry:
    jsr Ai_Random
    and #$0F
    cmp z:@maximum
    beq @return
    bcs @retry
@return:
    ply
    sta @returnA,s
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
