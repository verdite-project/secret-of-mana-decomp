; ai/op_find_dist.s
; C1:0AEC-C1:0F71
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_FindMonsterDist1, Ai_OpJnfindMonsterDist1, Ai_FindMonsterDist2, Ai_OpJnfindMonsterDist2
.export Ai_FindMonsterDist4, Ai_OpJnfindMonsterDist4, Ai_FindMonsterDist8, Ai_OpJnfindMonsterDist8
.export Ai_FindMonsterDistLe2, Ai_OpJnfindMonsterDistLe2, Ai_FindMonsterDistLe4
.export Ai_OpJnfindMonsterDistLe4, Ai_FindMonsterDistLe8, Ai_OpJnfindMonsterDistLe8
.export Ai_OpJnfindSetTargetAMonsterDistLt20, Ai_OpJmonstersGt, Ai_FindSpecialDist1
.export Ai_OpJnfindSpecialDist1, Ai_FindSpecialDist2, Ai_OpJnfindSpecialDist2, Ai_FindSpecialDist4
.export Ai_OpJnfindSpecialDist4, Ai_FindSpecialDist8, Ai_OpJnfindSpecialDist8, Ai_FindSpecialDistLe2
.export Ai_OpJnfindSpecialDistLe2, Ai_FindSpecialDistLe4, Ai_OpJnfindSpecialDistLe4
.export Ai_FindSpecialDistLe8, Ai_OpJnfindSpecialDistLe8

; Returns A = slot of the first of the slots 3-5 that pass Ai_IsValidMonster whose distance class AI_DIST_WITHIN_16
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindMonsterDist1:
@recordsLeft = $01                      ; records left to test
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
    sta z:@recordsLeft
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindMonsterDist2:
@recordsLeft = $01                      ; records left to test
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
    sta z:@recordsLeft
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
    pla
    plp
    pld
    rts

; jnfind monster, L: branches when no monster has distance class AI_DIST_WITHIN_32 (Ai_FindMonsterDist2).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $38.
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindMonsterDist4:
@recordsLeft = $01                      ; records left to test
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
    sta z:@recordsLeft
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
    pla
    plp
    pld
    rts

; jnfind monster, L: branches when no monster has distance class AI_DIST_WITHIN_48 (Ai_FindMonsterDist4).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $3E.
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindMonsterDist8:
@recordsLeft = $01                      ; records left to test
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
    sta z:@recordsLeft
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
    pla
    plp
    pld
    rts

; jnfind monster, L: branches when no monster has distance class AI_DIST_WITHIN_64 (Ai_FindMonsterDist8).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $44.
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
@recordsLeft = $01                      ; records left to test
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
    sta z:@recordsLeft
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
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
@recordsLeft = $01                      ; records left to test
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
    sta z:@recordsLeft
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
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
@recordsLeft = $01                      ; records left to test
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
    sta z:@recordsLeft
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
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
; The test is cmp #$20 with bmi and bvs / bvc, and CMP leaves V alone: for slot 3 V is still the
; opcode's entry value (V set inverts that test); for slots 4 and 5 the loop's 16-bit ADC has cleared it.
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindMonsterDistLt20:
@recordsLeft = $01                      ; records left to test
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
    sta z:@recordsLeft
    .i16
    ldx #.loword(actors)+3*.sizeof(Actor)
@loop:
    jsr Ai_IsValidMonster
    bcs @nextRecord
    jsr Ai_GetDistanceClass
    cmp #$20
    bmi @testOverflow
    bvs @found
    bra @nextRecord
@testOverflow:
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
    pla
    plp
    pld
    rts

; Opcode D6 jnfind_seta monster, d<20, L: branches when no monster has distance class nearer than AI_DIST_FAR;
; otherwise aiTargetA = the slot found (Ai_FindMonsterDistLt20). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $D6.
Ai_OpJnfindSetTargetAMonsterDistLt20:
    jsr Ai_FindMonsterDistLt20
    .a8
    cmp #$FF
    bne @found
    jsr Ai_TakeBranchAt1
    bra @return
@found:
    sta a:Actor::aiTargetA,y
    jsr Ai_SkipBranchAt1
@return:
    rts

; Returns A = number of records in slots 3-5 that pass Ai_IsActiveOnScreen.
; Stack frame: $01 = loop count, $02 = result.
Ai_CountActiveMonsters:
@recordsLeft = $01                      ; records left to test
@activeCount = $02                      ; returned in A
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
    lda #$03
    sta z:@recordsLeft
    stz z:@activeCount
    .i16
    ldx #.loword(actors)+3*.sizeof(Actor)
@loop:
    jsr Ai_IsActiveOnScreen
    bne @nextRecord
    inc z:@activeCount
@nextRecord:
    clc
    rep #$20
    .a16
    txa
    adc #.sizeof(Actor)
    tax
    sep #$20
    .a8
    dec z:@recordsLeft
    bne @loop
    lda z:@activeCount
    sta @returnA,s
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindSpecialDist1:
@recordsLeft = $01                      ; records left to test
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
    lda #$0C
    sta z:@recordsLeft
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has distance class AI_DIST_WITHIN_16 (Ai_FindSpecialDist1).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $33.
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindSpecialDist2:
@recordsLeft = $01                      ; records left to test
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
    lda #$0C
    sta z:@recordsLeft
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has distance class AI_DIST_WITHIN_32 (Ai_FindSpecialDist2).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $39.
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindSpecialDist4:
@recordsLeft = $01                      ; records left to test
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
    lda #$0C
    sta z:@recordsLeft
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has distance class AI_DIST_WITHIN_48 (Ai_FindSpecialDist4).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $3F.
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindSpecialDist8:
@recordsLeft = $01                      ; records left to test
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
    lda #$0C
    sta z:@recordsLeft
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has distance class AI_DIST_WITHIN_64 (Ai_FindSpecialDist8).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $45.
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindSpecialDistLe2:
@recordsLeft = $01                      ; records left to test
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
    lda #$0C
    sta z:@recordsLeft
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has distance class AI_DIST_WITHIN_32 or nearer (Ai_FindSpecialDistLe2).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $4B.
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindSpecialDistLe4:
@recordsLeft = $01                      ; records left to test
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
    lda #$0C
    sta z:@recordsLeft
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has distance class AI_DIST_WITHIN_48 or nearer (Ai_FindSpecialDistLe4).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $50.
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindSpecialDistLe8:
@recordsLeft = $01                      ; records left to test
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
    lda #$0C
    sta z:@recordsLeft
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
    dec z:@recordsLeft
    bne @loop
    lda #$FF
    bra @exit
@found:
    jsr Ai_RecordToSlot
@exit:
    sta @returnA,s
    pla
    plp
    pld
    rts

; jnfind special, L: branches when no special has distance class AI_DIST_WITHIN_64 or nearer (Ai_FindSpecialDistLe8).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $55.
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
