; ai/op_find.s
; C1:06C5-C1:0AEC
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_OpJnfindPartyInColumn, Ai_OpJnfindPartyInRow, Ai_OpJnfindMonsterInColumn
.export Ai_OpJnfindMonsterInRow, Ai_OpJnfindSpecialInColumn, Ai_OpJnfindSpecialInRow
.export Ai_FindPartyDist1, Ai_OpJnfindPartyDist1, Ai_FindPartyDist2, Ai_OpJnfindPartyDist2
.export Ai_FindPartyDist4, Ai_OpJnfindPartyDist4, Ai_FindPartyDist8, Ai_OpJnfindPartyDist8
.export Ai_FindPartyDistGe10, Ai_FindPartyDistLe2, Ai_OpJnfindPartyDistLe2, Ai_FindPartyDistLe4
.export Ai_OpJnfindPartyDistLe4, Ai_FindPartyDistLe8, Ai_OpJnfindPartyDistLe8
.export Ai_OpJnfindPartyDistLe30

; Returns A = slot of the first of the slots 0-2 that pass Ai_IsValidOther whose Ai_GetDirection main axis vertical with an offset under 16 pixels
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindPartyInColumn:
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

; jnfind party, L: branches when no party has Ai_GetDirection main axis vertical with an offset under 16 pixels (Ai_FindPartyInColumn).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $63.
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindPartyInRow:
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

; jnfind party, L: branches when no party has Ai_GetDirection main axis horizontal with an offset under 16 pixels (Ai_FindPartyInRow).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $6C.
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

; Meant to return the slot of the first monster (slots 3-5, Ai_IsValidMonster) whose Ai_GetDirection main
; axis is vertical with an offset under 16 pixels relative to the actor, A = $FF when none. Original slip:
; the loop starts at actors + 6 (not slot 3) and steps by $200, so it tests the addresses actors+6,
; +$206, +$406 as records (byte 6 of slots 0-2 as the active byte) and a match would give slot 0-2.
; In: Y = actor. Frame: $01 = loop count.
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindMonsterInColumn:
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

; Opcode 64 op_64 L (meant as jnfind monster, vline): branches when Ai_FindMonsterInColumn finds nothing (A = $FF). Meant: no monster has
; Ai_GetDirection main axis vertical with an offset under 16 pixels; by the finder's slip it tests actors+6, +$206,
; +$406 as records instead of slots 3-5.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $64.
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

; Meant to return the slot of the first monster (slots 3-5, Ai_IsValidMonster) whose Ai_GetDirection main
; axis is horizontal with an offset under 16 pixels relative to the actor, A = $FF when none. Original slip:
; the loop starts at actors + 6 (not slot 3) and steps by $200, so it tests the addresses actors+6,
; +$206, +$406 as records (byte 6 of slots 0-2 as the active byte) and a match would give slot 0-2.
; In: Y = actor. Frame: $01 = loop count.
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindMonsterInRow:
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

; Opcode 6D op_6D L (meant as jnfind monster, hline): branches when Ai_FindMonsterInRow finds nothing (A = $FF). Meant: no monster has
; Ai_GetDirection main axis horizontal with an offset under 16 pixels; by the finder's slip it tests actors+6, +$206,
; +$406 as records instead of slots 3-5.
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $6D.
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindSpecialInColumn:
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

; jnfind special, L: branches when no special has Ai_GetDirection main axis vertical with an offset under 16 pixels (Ai_FindSpecialInColumn).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $65.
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindSpecialInRow:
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

; jnfind special, L: branches when no special has Ai_GetDirection main axis horizontal with an offset under 16 pixels (Ai_FindSpecialInRow).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $6E.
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindPartyDist2:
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

; jnfind party, L: branches when no party has distance class AI_DIST_WITHIN_32 (Ai_FindPartyDist2).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $37.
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindPartyDist4:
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

; jnfind party, L: branches when no party has distance class AI_DIST_WITHIN_48 (Ai_FindPartyDist4).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $3D.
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
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_FindPartyDist8:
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

; jnfind party, L: branches when no party has distance class AI_DIST_WITHIN_64 (Ai_FindPartyDist8).
; In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $43.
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

; Returns A = slot of the first of the slots 0-2 that pass Ai_IsValidOther whose distance class AI_DIST_WITHIN_32 or nearer
; relative to the actor; A = $FF when none. In: Y = actor. Frame: $01 = loop count.
Ai_FindPartyDistLe2:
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
