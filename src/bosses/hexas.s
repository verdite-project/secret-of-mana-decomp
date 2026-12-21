; bosses/hexas.s
; C2:6501-C2:66A0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Hexas_Init, Hexas_ChooseIdleList, Hexas_ChooseAttack, Hexas_OnDeath, Hexas_SetPaletteRow15
.export Hexas_StepWithSlide, Hexas_StartRowFade

; Hexas_Record Init hook: z $3F; spawns the HexasPart record (flags $B901, its params = self; allocation
; failure is not checked). X is then left on the new part, so the following mode clear and the load of
; special attack $64 (Stub_Stats_LoadAttackRecord) are done with X = the part.
Hexas_Init:
    .a16
    lda #$003F
    sta a:SetupObject::z,x
    .i16
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|SETUPOBJ_CELL_TILES|$101
    ldx #.loword(HexasPart_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:SetupObject::params,x
    stz a:BossObject::mode,x
    lda #$0064
    jsl Stub_Stats_LoadAttackRecord
    rts

; Hexas_Record ChooseIdleList hook: targets the nearest character (8 directions); closer than 6 tiles the
; list for targetDir at Hexas_NearIdleLists, 8 or more at Hexas_FarIdleLists, else Hexas_IdleList05.
Hexas_ChooseIdleList:
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0006
    bcs @notNear
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Hexas_NearIdleLists,x
    rts
@notNear:
    cmp #$0008
    bcc @middleList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Hexas_FarIdleLists,x
    rts
@middleList:
    lda #.loword(Hexas_IdleList05)
    rts

; Hexas_Record ChooseAttack hook: targets the nearest character; one time in three, when mode bit 15 is
; set, a random one of five lists (Hexas_RandomAttackLists) unless its number equals the low byte of
; mode; otherwise by the low byte of mode (Hexas_AttackRoutines). Carry clear.
Hexas_ChooseAttack:
    jsr SetupObj_TargetNearestDir8
    .a16
    lda #$0002
    jsr SetupRng_Range
    bne @byMode
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bit #$8000
    beq @byMode
    lda a:BossObject::mode,x
    and #$00FF
    sta z:<modeListNumber
    lda #$0004
    jsr SetupRng_Range
    ldx z:<setupCurObject
    cmp z:<modeListNumber
    beq @byMode
    asl a
    tax
    lda f:Hexas_RandomAttackLists,x
    clc
    rts
@byMode:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    and #$00FF
    asl a
    tax
    jmp (.loword(Hexas_AttackRoutines),x)

; Word table: attack routines for mode 0-4.
Hexas_AttackRoutines:
    .addr .loword(Hexas_AttackMode0)
    .addr .loword(Hexas_AttackMode1)
    .addr .loword(Hexas_AttackMode2)
    .addr .loword(Hexas_AttackMode3)
    .addr .loword(Hexas_AttackMode4)

; Attack in mode 0: one of two lists at Hexas_AttackListsMode0.
Hexas_AttackMode0:
    .a16
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:Hexas_AttackListsMode0,x
    clc
    rts

; Attack in mode 1: one of three lists at Hexas_AttackListsMode1.
Hexas_AttackMode1:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:Hexas_AttackListsMode1,x
    clc
    rts

; Attack in mode 2: one of three lists at Hexas_AttackListsMode2.
Hexas_AttackMode2:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:Hexas_AttackListsMode2,x
    clc
    rts

; Attack in mode 3: one of three lists at Hexas_AttackListsMode3.
Hexas_AttackMode3:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:Hexas_AttackListsMode3,x
    clc
    rts

; Attack in mode 4: one of three lists at Hexas_AttackListsMode4.
Hexas_AttackMode4:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:Hexas_AttackListsMode4,x
    clc
    rts
    ; CLC / RTS after the routine's return; nothing refers to it (an end test that never ends).
@unreachedClearCarry:
    clc
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Hexas OnDeath hook: nothing.
Hexas_OnDeath:
    rts

; Action call (op $10): palette $38 into palette row 15 (Setup_SetPaletteRow).
Hexas_SetPaletteRow15:
    .a16
    lda #$0038
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow
    rts

; Action step (op $03): SetupObj_StepWithSlide with A = 0 (setupZero; slide allowed): steps by xSpeed / ySpeed.
Hexas_StepWithSlide:
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    rts

; Action call (op $10): palette row 14 to palette $78 + mode (paletteRowIds[14] set, then
; SetupObj_SpawnPaletteTask, $20 steps); sound $86 (X = $0F).
Hexas_StartRowFade:
    lda a:BossObject::mode,x
    clc
    .a16
    adc #$0078
    .i16
    ldx #$000E
    sep #$20
    .a8
    sta a:paletteRowIds,x
    rep #$20
    .a16
    txy
    tax
    lda #$0020
    jsr SetupObj_SpawnPaletteTask
    lda #$0086
    ldx #$000F
    jsr Setup_PlaySfx
    rts

; Handler of the Hexas part: dispatches state (HexasPart_States).
HexasPart_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(HexasPart_States),x)

; States of HexasPart_Update: Start, FollowParent.
HexasPart_States:
    .addr .loword(HexasPart_Start)
    .addr .loword(HexasPart_FollowParent)

; HexasPart state 0: slotState 1, animation $C7, z 0, state + 1; falls into FollowParent.
HexasPart_Start:
    ldx z:<setupCurObject
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$00C7
    jsr SetupObj_SetAnimation
    stz a:SetupObject::z,x
    inc a:SetupObject::state,x

; HexasPart state 1: registers hits for the parent; stays at the parent's map position with its
; mirroring (flags bits 6-7) and matches its frame; frees itself (carry set) once the parent reaches
; state 6.
HexasPart_FollowParent:
    ldx z:<setupCurObject
    jsr SetupObj_RegisterHitForParent
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    lda a:SetupObject::state,x
    .a16
    cmp #$0006
    bcs @free
    lda a:SetupObject::mapX,x
    sta z:<parentX
    lda a:SetupObject::mapY,x
    sta z:<parentY
    lda a:SetupObject::pieceXOffset,x
    sta z:<parentPieceXOffset
    lda a:SetupObject::flags,x
    and #SETUPOBJ_HFLIP|SETUPOBJ_VFLIP
    sta z:<parentFlipBits
    ldx z:<setupCurObject
    lda z:<parentX
    sta a:SetupObject::mapX,x
    lda z:<parentY
    sta a:SetupObject::mapY,x
    lda a:SetupObject::flags,x
    and #$FFFF ^ (SETUPOBJ_HFLIP|SETUPOBJ_VFLIP)
    ora z:<parentFlipBits
    sta a:SetupObject::flags,x
    jsr HexasPart_MatchParentFrame
    clc
    rts
@free:
    sec
    rts

; Looks the low byte of the parent's pieceXOffset (in parentPieceXOffset) up in the 4 bytes at
; HexasPart_ParentOffsets; when found sets the animation from the word table at HexasPart_AnimByParentOffset for that index
; (carry clear, X = self), else carry set. Runs with 8-bit A and index inside.
HexasPart_MatchParentFrame:
    sep #$30
    .a8
    .i8
    ldx #$00
@nextKey:
    lda f:HexasPart_ParentOffsets,x
    cmp z:<parentPieceXOffset
    beq @found
    inx
    cpx #$04
    bne @nextKey
    rep #$30
    .a16
    .i16
    sec
    rts
@found:
    txa
    rep #$30
    and #$00FF
    asl a
    tax
    lda f:HexasPart_AnimByParentOffset,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    clc
    rts
