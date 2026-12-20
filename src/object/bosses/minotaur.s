; object/bosses/minotaur.s
; C2:42E1-C2:44A8
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Minotaur_Init, Minotaur_ChooseIdleList, Minotaur_ChooseAttack, Minotaur_OnDeath
.export SetupObj_EndWhenNearOrTimeout, SetupObj_FadeToGlowPalettes, SetupObj_EndAfterGlow
.export SetupObj_FadeToNormalPalettes, SetupObj_StepWithSlideZero

; Minotaur / Gorgon Bull initRoutine: frame bank $C7, mode = 0. In: X = self.
Minotaur_Init:
    jsr SetupObj_SelectFrameBankC7
    stz a:BossObject::mode,x
    rts

; Minotaur idleRoutine: aims (dir 4); distance class < 2: word Minotaur_NearIdleLists1 (2/3) or Minotaur_NearIdleLists2
; (1/3) [targetDir]; farther: Minotaur_FarIdleLists [targetDir]. Out: A = list.
Minotaur_ChooseIdleList:
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:BossObject::targetDir,x
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0002
    bcs @farTarget
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    and #$00FF
    beq @nearOtherList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Minotaur_NearIdleLists1,x
    rts
@farTarget:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Minotaur_FarIdleLists,x
    rts
@nearOtherList:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Minotaur_NearIdleLists2,x
    rts

; When hp <= hpMax / 2: mode = 8, carry set. Carry clear otherwise. In: X = self.
Minotaur_CheckHalfHp:
    lda a:Actor::hpMax,x
    lsr a
    cmp a:Actor::hp,x
    bcc @done
    .a16
    lda #$0008
    sta a:BossObject::mode,x
    sec
@done:
    rts

; Minotaur decideRoutine. On first reaching half HP: list Minotaur_HalfHpAttackLists[spawnParam]. Else aims
; (dir 4), attackListRow = spawnParam * 16 + mode, and by distance class: 0, on a coin flip: Minotaur_CloseAttackLists
; [spawnParam * 2 + random 0-1]; 0 or 1: Minotaur_NearAttackLists1 or Minotaur_NearAttackLists2 (coin flip) [targetDir + attackListRow / 2];
; 2 and up: Minotaur_AlignedAttackLists [same index] when lined up (SetupObj_TestAlignedWith) and that entry is non-zero,
; else on a 1-in-17 chance Minotaur_AttackList11 (1/3) or Minotaur_AttackList12 / Minotaur_AttackList27 (by spawnParam), else
; carry set (no attack). Out: carry clear, A = list. (Word tables; indices above are word indices.)
Minotaur_ChooseAttack:
    lda a:BossObject::mode,x
    bne @notNewlyHalfHp
    jsr Minotaur_CheckHalfHp
    bcc @notNewlyHalfHp
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    lda f:Minotaur_HalfHpAttackLists,x
    clc
    rts
@notNewlyHalfHp:
    lda a:SetupObject::spawnParam,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:BossObject::mode,x
    sta a:attackListRow
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:BossObject::targetDir,x
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0001
    bcs @notClosest
    lda #$0001
    jsr SetupRng_Range
    bne @notClosest
    lda #$0001
    jsr SetupRng_Range
    asl a
    sta z:<closeListPick
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    asl a
    asl a
    clc
    adc z:<closeListPick
    tax
    lda f:Minotaur_CloseAttackLists,x
    clc
    rts
@notClosest:
    cmp #$0002
    bcs @farTarget
    lda #$0001
    jsr SetupRng_Range
    beq @otherMiddleList
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    clc
    adc a:attackListRow
    tax
    lda f:Minotaur_NearAttackLists1,x
    clc
    rts
@otherMiddleList:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    clc
    adc a:attackListRow
    tax
    lda f:Minotaur_NearAttackLists2,x
    clc
    rts
@farTarget:
    lda a:BossObject::targetSlot,x
    jsr SetupObj_TestAlignedWith
    bcs @tryRareList
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    clc
    adc a:attackListRow
    tax
    lda f:Minotaur_AlignedAttackLists,x
    beq @tryRareList
    clc
    rts
@tryRareList:
    lda #$0010
    jsr SetupRng_Range
    bne @noAttack
    lda #$0002
    jsr SetupRng_Range
    bne @notRareA
    lda #.loword(Minotaur_AttackList11)
    clc
    rts
@notRareA:
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    bne @spawnParamSet
    lda #.loword(Minotaur_AttackList12)
    clc
    rts
@spawnParamSet:
    lda #.loword(Minotaur_AttackList27)
    clc
    rts
@noAttack:
    sec
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Minotaur deathRoutine: nothing.
Minotaur_OnDeath:
    rts

; Action end test (op $04, Minotaur_Action34): done at once for spawnParam 0; else after 60 frames, or from
; frame 24 on when the target is closer than 5 (SetupObj_GetTargetDistance16); re-aims each test from
; frame 24 (SetupObj_TargetNearestDir4 rewrites targetSlot / targetDir). In: X = self.
SetupObj_EndWhenNearOrTimeout:
    lda a:SetupObject::spawnParam,x
    beq @done
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @notDone
    cmp #$003C
    bcs @done
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0005
    bcs @notDone
@done:
    sec
    rts
@notDone:
    clc
    rts

; Op $10 routine (Minotaur_Action35): for spawnParam non-zero, paletteRowIds 13/14 = $1C/$1D and palette tasks
; fading rows 13 and 14 to them (16 steps). In: X = self.
SetupObj_FadeToGlowPalettes:
    lda a:SetupObject::spawnParam,x
    beq @done
    sep #$20
    .a8
    .i16
    ldx #$000D
    lda #$1C
    sta a:paletteRowIds,x
    inx
    lda #$1D
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$001C
    ldy #$000D
    lda #$0010
    jsr SetupObj_SpawnPaletteTask
    ldx #$001D
    ldy #$000E
    lda #$0010
    jsr SetupObj_SpawnPaletteTask
@done:
    rts

; Action end test (op $04, Minotaur_Action35): done at once for spawnParam 0, else after 16 frames. In: X = self.
SetupObj_EndAfterGlow:
    lda a:SetupObject::spawnParam,x
    beq @done
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0010
    bcs @done
    rts
@done:
    sec
    rts

; Op $10 routine (Minotaur_Action33): paletteRowIds 13/14 = $1E/$1F and palette tasks fading rows 13 and 14,
; both to palette $1E (22 steps).
SetupObj_FadeToNormalPalettes:
    sep #$20
    .a8
    .i16
    ldx #$000D
    lda #$1E
    sta a:paletteRowIds,x
    inx
    lda #$1F
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$001E
    ldy #$000D
    lda #$0016
    jsr SetupObj_SpawnPaletteTask
    ldx #$001E
    ldy #$000E
    lda #$0016
    jsr SetupObj_SpawnPaletteTask
    rts

; SetupObj_StepWithSlide with A = 0 (action move routine, op $02 of Minotaur_ActionTail21).
SetupObj_StepWithSlideZero:
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    rts
