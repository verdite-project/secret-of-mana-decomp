; object/bosses/dark_lich.s
; C2:6DE7-C2:70B3
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export DarkLich_Init, DarkLich_ChooseIdleList, DarkLich_ChooseAttack, DarkLich_ChooseHitList
.export DarkLich_OnDeath, DarkLich_BlendLayer2, DarkLich_RestoreLayers, DarkLich_FadeRowsToZero
.export DarkLich_FadeRowsToGlow, DarkLich_FadeRowsToNormal

; DarkLich_Record Init hook: spawns the DarkLichPart record (flags $2909, its params = self; allocation
; failure is not checked). X is then left on the new part, so the following mode clear hits the part.
DarkLich_Init:
    stx z:<selfObject
    .i16
    ldx #.loword(DarkLichPart_Update)
    ldy #SETUPOBJ_BG_FRAME|SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|$101
    jsr SetupObj_Allocate
    lda z:<selfObject
    sta a:SetupObject::params,x
    stz a:BossObject::mode,x
    rts

; DarkLich_Record ChooseIdleList hook. Mode bit 0 clear: one time in five DarkLich_IdleList08, else targets the
; nearest character and takes the list for its 4-way direction at DarkLich_NearIdleLists (closer
; than 8 tiles) or DarkLich_FarIdleLists. Bit 0 set: targets the nearest character; bit 15 clear: one time in five
; DarkLich_IdleList09, else the entry for targetDir at DarkLich_IdleListsMode1 (an entry of 0 means one of two at DarkLich_IdlePairMode1); bit 15
; set: the entry at DarkLich_IdleListsMode1Bit15 (0 means one of two at DarkLich_IdlePairMode1Bit15).
DarkLich_ChooseIdleList:
    lda a:BossObject::mode,x
    .a16
    bit #$0001
    bne @modeBit0
    lda #$0004
    jsr SetupRng_Range
    beq @rareList
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0008
    bcs @farList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:DarkLich_NearIdleLists,x
    rts
@farList:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:DarkLich_FarIdleLists,x
    rts
@rareList:
    lda #.loword(DarkLich_IdleList08)
    rts
@modeBit0:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::mode,x
    bit #$8000
    bne @modeBit15
    lda #$0004
    jsr SetupRng_Range
    beq @rareListBit0
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:DarkLich_IdleListsMode1,x
    beq @randomPair
    rts
@randomPair:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:DarkLich_IdlePairMode1,x
    rts
@rareListBit0:
    lda #.loword(DarkLich_IdleList09)
    rts
@modeBit15:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:DarkLich_IdleListsMode1Bit15,x
    beq @randomPairBit15
    rts
@randomPairBit15:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:DarkLich_IdlePairMode1Bit15,x
    rts

; DarkLich_Record ChooseAttack hook. Mode bit 0 clear: toggles bit 15 and takes one of seven lists at
; DarkLich_AttackLists1 (bit 15 now clear) or one of nine at DarkLich_AttackLists2 (now set). Bit 0 set:
; DarkLich_AttackList17 while bit 15 is clear, else carry set (no attack).
DarkLich_ChooseAttack:
    lda a:BossObject::mode,x
    .a16
    bit #$0001
    bne @modeBit0
    eor #$8000
    sta a:BossObject::mode,x
    bmi @bit15Set
    lda #$0006
    jsr SetupRng_Range
    asl a
    tax
    lda f:DarkLich_AttackLists1,x
    clc
    rts
@bit15Set:
    lda #$0008
    jsr SetupRng_Range
    asl a
    tax
    lda f:DarkLich_AttackLists2,x
    clc
    rts
@modeBit0:
    bit #$8000
    bne @noAttack
    lda #.loword(DarkLich_AttackList17)
    clc
    rts
@noAttack:
    sec
    rts

; DarkLich_Record ChooseHitList hook: DarkLich_HitList (mode bit 0 clear) or DarkLich_HitListMode1 (set).
DarkLich_ChooseHitList:
    lda a:BossObject::mode,x
    .a16
    bit #$0001
    bne @modeBit0
    lda #.loword(DarkLich_HitList)
    rts
@modeBit0:
    lda #.loword(DarkLich_HitListMode1)
    rts

; Dark Lich OnDeath hook: nothing.
DarkLich_OnDeath:
    rts

; Action step (op $03): BG2 off the main screen and on the sub screen, colour math on BG1 (TM / TS / CGADSUB
; from their shadows with bit 1 cleared / set, bit 0 set): the Dark Lich's see-through phase.
DarkLich_BlendLayer2:
    sep #$20
    .a8
    lda a:tmShadow
    and #$FF ^ LAYER_BG2
    sta f:TM
    lda a:tsShadow
    ora #LAYER_BG2
    sta f:TS
    lda a:cgadsubShadow
    ora #LAYER_BG1
    sta f:CGADSUB
    rep #$20
    .a16
    rts

; Action call: writes the TM / TS / CGADSUB shadows back to the registers.
DarkLich_RestoreLayers:
    sep #$20
    .a8
    lda a:tmShadow
    sta f:TM
    lda a:tsShadow
    sta f:TS
    lda a:cgadsubShadow
    sta f:CGADSUB
    rep #$20
    .a16
    rts

; Action call (op $10): palette rows 6 and 7 to palette 0 (paletteRowIds 0, two palette tasks of $36 steps,
; SetupObj_SpawnPaletteTask).
DarkLich_FadeRowsToZero:
    sep #$20
    .a8
    lda #$00
    .i16
    ldx #$0006
    sta a:paletteRowIds,x
    inx
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$0000
    ldy #$0006
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    ldx #$0000
    ldy #$0007
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    rts

; Action call (op $10): palette row 13 = $44; rows 6 and 7 to palettes $44 / $3F by palette tasks of $36 steps
; (paletteRowIds 6 and 7 are both set to $44); unpacks entry $25 to RAM (Setup_UnpackEntryToRam).
DarkLich_FadeRowsToGlow:
    .a16
    lda #$0044
    .i16
    ldx #$000D
    jsr Setup_SetPaletteRow
    sep #$20
    .a8
    lda #$44
    ldx #$0006
    sta a:paletteRowIds,x
    lda #$44
    inx
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$0044
    ldy #$0006
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    ldx #$003F
    ldy #$0007
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    lda #$0025
    jsr Setup_UnpackEntryToRam
    rts

; Action call (op $10): palette row 13 = $3C; rows 6 and 7 to palettes $42 / $3F by palette tasks of $36 steps.
DarkLich_FadeRowsToNormal:
    .a16
    lda #$003C
    .i16
    ldx #$000D
    jsr Setup_SetPaletteRow
    sep #$20
    .a8
    lda #$42
    ldx #$0006
    sta a:paletteRowIds,x
    lda #$3F
    inx
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$0042
    ldy #$0006
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    ldx #$003F
    ldy #$0007
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    rts

; Handler of the Dark Lich part: dispatches state (DarkLichPart_States).
DarkLichPart_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(DarkLichPart_States),x)

; States of DarkLichPart_Update: Start, FollowParent, WaitParentDeath, End.
DarkLichPart_States:
    .addr .loword(DarkLichPart_Start)
    .addr .loword(DarkLichPart_FollowParent)
    .addr .loword(DarkLichPart_WaitParentDeath)
    .addr .loword(DarkLichPart_End)

; DarkLichPart state 0: animation $FA, slotState 1, palette step and animation memory 0; falls into
; FollowParent.
DarkLichPart_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$00FA
    jsr SetupObj_SetAnimation
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    stz a:SetupObject::params+2,x
    stz a:SetupObject::params+4,x

; DarkLichPart state 1: at the parent's map position, matches its action and cycles the palettes (Y = parent
; for both); when the parent's state is 4 or more (death states) state + 1.
DarkLichPart_FollowParent:
    ldx z:<setupCurObject
    ldy a:SetupObject::params,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0004
    bcs @parentDying
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    sta a:SetupObject::mapY,x
    jsr DarkLichPart_MatchParentAction
    jsr DarkLichPart_CyclePalettes
    clc
    rts
@parentDying:
    inc a:SetupObject::state,x
    clc
    rts

; DarkLichPart state 2: when the parent reaches state 6, animation $133 and state + 1.
DarkLichPart_WaitParentDeath:
    ldx z:<setupCurObject
    ldy a:SetupObject::params,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0006
    bcc @done
    lda #$0133
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
@done:
    clc
    rts

; DarkLichPart state 3: frees the record (carry set).
DarkLichPart_End:
    sec
    rts

; Sets the part's animation from the parent's currentAction (word table DarkLichPart_AnimByAction) when it
; differs from the last one (params+4). In: Y = parent.
DarkLichPart_MatchParentAction:
    lda a:BossObject::currentAction,y
    asl a
    tax
    lda f:DarkLichPart_AnimByAction,x
    ldx z:<setupCurObject
    cmp a:SetupObject::params+4,x
    beq @done
    sta a:SetupObject::params+4,x
    jsr SetupObj_SetAnimation
@done:
    rts

; On odd frames (stateTimer bit 0), while the parent (Y) has an animation: when the part's own animation is
; $133 cycles row 13 only (DarkLichPart_CycleRow13); else by own animation - $FA
; (DarkLichPart_CycleRoutines; below $FA nothing). In: X = part, Y = parent.
DarkLichPart_CyclePalettes:
    lda a:SetupObject::stateTimer,x
    .a16
    bit #$0001
    beq @done
    lda a:SetupObject::animScript,y
    beq @done
    lda a:SetupObject::animScript,x
    cmp #$0133
    beq DarkLichPart_CycleRow13
    sec
    sbc #$00FA
    bmi @done
    asl a
    tax
    jmp (.loword(DarkLichPart_CycleRoutines),x)
@done:
    rts

; Word table indexed by animation - $FA: $FA and $FB cycle all three rows, $FC row 13 only.
DarkLichPart_CycleRoutines:
    .addr .loword(DarkLichPart_CycleThreeRows)
    .addr .loword(DarkLichPart_CycleThreeRows)
    .addr .loword(DarkLichPart_CycleRow13)

; Sets palette rows 6, 7 and 13 from the step (params+2, 0-3) of DarkLichPart_Row6Ids / Row7Ids / Row13Ids;
; step + 1.
DarkLichPart_CycleThreeRows:
    ldx z:<setupCurObject
    lda a:SetupObject::params+2,x
    tax
    phx
    lda f:DarkLichPart_Row6Ids,x
    .a16
    and #$00FF
    .i16
    ldx #$0006
    jsr Setup_SetPaletteRow
    plx
    phx
    lda f:DarkLichPart_Row7Ids,x
    and #$00FF
    ldx #$0007
    jsr Setup_SetPaletteRow
    plx
    lda f:DarkLichPart_Row13Ids,x
    and #$00FF
    ldx #$000D
    jsr Setup_SetPaletteRow
    ldx z:<setupCurObject
    inc a:SetupObject::params+2,x
    lda a:SetupObject::params+2,x
    and #$0003
    sta a:SetupObject::params+2,x
    rts

; Sets palette row 13 from DarkLichPart_Row13AltIds[step]; step + 1.
DarkLichPart_CycleRow13:
    ldx z:<setupCurObject
    lda a:SetupObject::params+2,x
    tax
    lda f:DarkLichPart_Row13AltIds,x
    .a16
    and #$00FF
    .i16
    ldx #$000D
    jsr Setup_SetPaletteRow
    ldx z:<setupCurObject
    inc a:SetupObject::params+2,x
    lda a:SetupObject::params+2,x
    and #$0003
    sta a:SetupObject::params+2,x
    rts

; 4 palette ids for row 6, one per cycle step.
DarkLichPart_Row6Ids:
    .byte $42, $43, $42, $43

; 4 palette ids for row 7.
DarkLichPart_Row7Ids:
    .byte $3F, $40, $41, $40

; 4 palette ids for row 13.
DarkLichPart_Row13Ids:
    .byte $3C, $3D, $3E, $3D

; 4 palette ids for row 13 during the death animation.
DarkLichPart_Row13AltIds:
    .byte $44, $45, $46, $45
