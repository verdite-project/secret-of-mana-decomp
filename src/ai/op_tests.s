; ai/op_tests.s
; C1:032E-C1:06C5
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_GetSelfY, Ai_GetOtherY, Ai_GetDistanceClass, Ai_GetDirection, Ai_GetControllerCharacter
.export Ai_FacingToDirection, Ai_IsActiveOnScreen, Ai_IsValidOther, Ai_IsValidMonster
.export Ai_IsValidSpecial, Ai_GetTargetA, Ai_GetTargetB, Ai_RecordToSlot, Ai_OpIncC0, Ai_OpIncC1
.export Ai_OpIncC2, Ai_OpIncC3, Ai_OpDecC0, Ai_OpDecC1, Ai_OpDecC2, Ai_OpDecC3, Ai_OpMovC1C0
.export Ai_OpMovC2C0, Ai_OpMovC3C0, Ai_OpJnzC0, Ai_OpJnzC1, Ai_OpJnzC2, Ai_OpJnzC3, Ai_OpJzC0
.export Ai_OpJzC1, Ai_OpJzC2, Ai_OpJzC3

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

; Returns A = distance class between the records in X and Y from the squared distance (x = screenX,
; y = screenY - height), computed with the multiplier: AI_DIST_WITHIN_16 / 32 / 48 / 64 / 96 or
; AI_DIST_FAR. An axis difference of 256 or more gives AI_DIST_WITHIN_64, and dx^2 + dy^2 is summed in
; 16 bits, so a sum of 65536 or more wraps to a nearer class (original quirks). Stack frame of 4 bytes:
; $01 = |dx|, then |dy|; $03 = dx squared. Saves P and D; returns the class in the low byte (high byte 0).
Ai_GetDistanceClass:
@absDx = $01
@absDy = $01
@selfY = $01                            ; Ai_GetSelfY of the record in Y
@dxSquared = $03
@returnA = $04                          ; stack: the epilogue's last PLA pulls it into A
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
    beq @negateDx
    bcs @testDxRange
@negateDx:
    eor #$FFFF
    inc a
@testDxRange:
    bit #$FF00
    bne @within64
    sta z:@absDx
    sep #$20
    .a8
    xba
    lda z:@absDx
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sta z:@dxSquared
    jsr Ai_GetSelfY
    sta z:@selfY
    jsr Ai_GetOtherY
    sec
    sbc z:@selfY
    beq @negateDy
    bcs @testDyRange
@negateDy:
    eor #$FFFF
    inc a
@testDyRange:
    bit #$FF00
    bne @within64
    sta z:@absDy
    sep #$20
    .a8
    xba
    lda z:@absDy
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    clc
    adc z:@dxSquared
    cmp #96*96
    beq @test64
    bcs @far
@test64:
    cmp #64*64
    beq @test48
    bcs @within96
@test48:
    cmp #48*48
    beq @test32
    bcs @within64
@test32:
    cmp #32*32
    beq @test16
    bcs @within48
@test16:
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
    sta @returnA,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Classifies the position of the record in X relative to the record in Y. Direction bits
; AI_DIR_RIGHT/LEFT/DOWN/UP. Returns A (16-bit): high byte bits 0-3 = main-axis direction (the larger
; of |dx|, |dy|; horizontal on a tie), bits 4-7 = offset along the other axis rounded down to 16; low
; byte bits 0-3 = direction including the minor axis when 0.75 * (major - minor) < minor, bits 4-7 =
; the direction bits of both axes. An axis difference of 256 or more is replaced by 256 - its low byte
; with that axis's direction flipped. Stack frame of 14 bytes ($0B = sign bits). Saves P and D.
Ai_GetDirection:
@absDx = $01                            ; 256 - the low byte when |dx| is 256 or more
@halfDifference = $01                   ; (major - minor) / 2
@resultByte = $01                       ; the result byte being built
@major = $03                            ; the larger of absDx and |dy|
@minor = $05
@majorMask = $07                        ; direction bits of the main axis: 3 horizontal, $C vertical
@lowByteMask = $09                      ; majorMask, or $F when the minor axis counts too
@signBits = $0B                         ; AI_DIR_* bits of the record's side (eored with 5)
@returnA = $0D                          ; stack: the epilogue's PLA pulls it into A
@selfY = $0D                            ; Ai_GetSelfY of the record in Y
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000E
    tcd
    tcs
    stz z:@signBits
    lda a:Actor::screenX,x
    sec
    sbc a:Actor::screenX,y
    bcs @wrapDx
    eor #$FFFF
    inc a
    pha
    lda #$0003
    sta z:@signBits
    pla
@wrapDx:
    bit #$FF00
    beq @storeDx
    ora #$FF00
    eor #$FFFF
    inc a
    pha
    lda z:@signBits
    eor #$0003
    sta z:@signBits
    pla
@storeDx:
    sta z:@absDx
    jsr Ai_GetSelfY
    sta z:@selfY
    jsr Ai_GetOtherY
    sec
    sbc z:@selfY
    bcs @wrapDy
    eor #$FFFF
    inc a
    pha
    lda z:@signBits
    ora #$000C
    sta z:@signBits
    pla
@wrapDy:
    bit #$FF00
    beq @compareAxes
    ora #$FF00
    eor #$FFFF
    inc a
    pha
    lda z:@signBits
    eor #$000C
    sta z:@signBits
    pla
@compareAxes:
    cmp z:@absDx
    beq @horizontalMajor
    bcs @verticalMajor
@horizontalMajor:
    sta z:@minor
    lda z:@absDx
    sta z:@major
    lda #$0003
    sta z:@lowByteMask
    sta z:@majorMask
    bra @classify
@verticalMajor:
    sta z:@major
    lda z:@absDx
    sta z:@minor
    lda #$000C
    sta z:@lowByteMask
    sta z:@majorMask
@classify:
    lda z:@major
    sec
    sbc z:@minor
    lsr a
    sta z:@halfDifference
    lsr a
    clc
    adc z:@halfDifference
    cmp z:@minor
    bcs @buildResult
    lda #$000F
    sta z:@lowByteMask
@buildResult:
    sep #$20
    .a8
    lda #$05
    eor z:@signBits
    and z:@majorMask
    sta z:@resultByte
    lda z:@minor
    and #$F0
    ora z:@resultByte
    xba
    lda #$05
    eor z:@signBits
    and z:@lowByteMask
    sta z:@resultByte
    lda #$05
    eor z:@signBits
    asl a
    asl a
    asl a
    asl a
    ora z:@resultByte
    rep #$20
    .a16
    sta @returnA,s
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
    beq @facingUp
    cmp #FACING_DOWN
    beq @facingDown
    cmp #FACING_RIGHT
    beq @facingRight
    lda #AI_DIR_LEFT
    bra @return
@facingUp:
    lda #AI_DIR_UP
    bra @return
@facingDown:
    lda #AI_DIR_DOWN
    bra @return
@facingRight:
    lda #AI_DIR_RIGHT
@return:
    plp
    pld
    rts

; Tests the record in X: byte 0 = 1 (active), screenX < 256 and screenY - height < 224.
; Out: Z set (A = 0) when all hold; Z clear otherwise (A = $FF, or byte 0 itself when it is not 1).
; X and Y preserved. Enter with A 8-bit; returns A 8-bit.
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

; Like Ai_IsActiveOnScreen for the record in X, and also X is not the running record (Y) and status
; has none of dead, barrel, petrified, frozen. Out: Z set (A = 0) when valid; Z clear otherwise
; (A = $FF, or byte 0 itself when it is not 1). Enter with A 8-bit.
Ai_IsValidOther:
@testedRecord = $01                     ; stack: X: the record tested, compared with Y (the running actor)
    lda a:$0000,x
    .a8
    cmp #$01
    bne @return
    rep #$20
    .a16
    phx
    tya
    cmp @testedRecord,s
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
    bne @notActive
    lda a:Actor::typeId,x
    .a8
    cmp #AI_TYPE_FIRST_CHARACTER
    rts
@notActive:
    sec
    rts

; Ai_IsValidOther and typeId < AI_TYPE_FIRST_CHARACTER for the record in X.
; Returns carry clear when it is a valid monster, set otherwise.
Ai_IsValidMonster:
    jsr Ai_IsValidOther
    bne @invalid
    lda a:Actor::typeId,x
    .a8
    cmp #AI_TYPE_FIRST_CHARACTER
    rts
@invalid:
    sec
    rts

; Ai_IsValidOther and typeId >= $83 (types above the three characters) for
; the record in X. Returns carry set when valid, clear otherwise.
; Never runs: its only callers are handlers of AI opcodes that no script uses.
Ai_IsValidSpecial:
    jsr Ai_IsValidOther
    bne @invalid
    lda a:Actor::typeId,x
    .a8
    cmp #AI_TYPE_FIRST_NONCOMBAT
    rts
@invalid:
    clc
    rts

; X = record of the slot in aiTargetA, then Ai_IsActiveOnScreen on it. Out: Z set (A = 0) when the
; target is valid; Z clear when aiTargetA is $FF (A = $FF, X unchanged) or the target is inactive or
; off screen. In: Y = running record, A 8-bit.
Ai_GetTargetA:
    lda a:Actor::aiTargetA,y
    .a8
    cmp #AI_TARGET_NONE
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
    cmp #AI_TARGET_NONE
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
; Never runs: no AI script uses opcode $1B.
Ai_OpIncC1:
    jsr Ai_GetCounter1
    inc a
    jsr Ai_SetCounter1
    jmp Ai_Advance1

; Opcode 1C inc c2: counter c2 + 1 (wraps in 4 bits). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $1C.
Ai_OpIncC2:
    jsr Ai_GetCounter2
    inc a
    jsr Ai_SetCounter2
    jmp Ai_Advance1

; Opcode 1D inc c3: counter c3 + 1 (wraps in 4 bits). In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $1D.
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
; Never runs: no AI script uses opcode $22.
Ai_OpMovC1C0:
    jsr Ai_GetCounter0
    jsr Ai_SetCounter1
    jmp Ai_Advance1

; Opcode 23 mov c2, c0: counter c2 = c0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $23.
Ai_OpMovC2C0:
    jsr Ai_GetCounter0
    jsr Ai_SetCounter2
    jmp Ai_Advance1

; Opcode 24 mov c3, c0: counter c3 = c0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step). Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $24.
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
; Never runs: no AI script uses opcode $06.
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
; Never runs: no AI script uses opcode $07.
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
