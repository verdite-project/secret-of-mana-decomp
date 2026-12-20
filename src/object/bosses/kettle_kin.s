; object/bosses/kettle_kin.s
; C2:41F8-C2:42E1
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export KettleKin_Init, KettleKin_ChooseIdleList, KettleKin_ChooseAttack, KettleKin_ChooseHitList
.export KettleKin_OnDeath

; Kettle Kin initRoutine (same code as Kilroy_Init): also spawns a KilroyTop_Update upper part.
KettleKin_Init:
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0010
    sta a:SetupObject::z,x
    stz a:BossObject::mode,x
    .i16
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$1
    ldx #.loword(KilroyTop_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:BossObject::actionList,x
    rts

; Kettle Kin idleRoutine: as Kilroy's with the word table KettleKin_IdleListsByDirection. Out: A = list.
KettleKin_ChooseIdleList:
    jsr SetupObj_FindNearestCharacter
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:BossObject::targetDir,x
    lda a:BossObject::mode,x
    bne @pickList
    jsr Kilroy_CheckHalfHp
@pickList:
    lda a:BossObject::targetDir,x
    asl a
    clc
    adc a:BossObject::mode,x
    tax
    lda f:KettleKin_IdleListsByDirection,x
    rts

; Kettle Kin decideRoutine: as Kilroy's: far: KettleKin_AttackList06 (KettleKin_AttackList13 at half HP) on a 1-in-256 chance,
; else carry set; near, at random: KettleKin_AttackLists1 / KettleKin_AttackLists2 [targetDir] or KettleKin_AttackList07
; (KettleKin_HalfHpAttackLists1 / KettleKin_HalfHpAttackLists2 or KettleKin_AttackList14 at half HP). Out: carry clear, A = list.
KettleKin_ChooseAttack:
    lda a:BossObject::mode,x
    bne @halfHp
    jsr Kilroy_CheckHalfHp
    bcs @halfHp
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcc @nearTarget
    lda #$0000
    jsr SetupRng_Range
    bne @noAttack
    lda #.loword(KettleKin_AttackList06)
    clc
    rts
@noAttack:
    sec
    rts
@nearTarget:
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    and #$00FF
    bne @notFirstList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:KettleKin_AttackLists1,x
    clc
    rts
@notFirstList:
    cmp #$0001
    bne @thirdList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:KettleKin_AttackLists2,x
    clc
    rts
@thirdList:
    lda #.loword(KettleKin_AttackList07)
    clc
    rts
@halfHp:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0004
    bcc @nearTargetHalfHp
    lda #$0000
    jsr SetupRng_Range
    bne @noAttackHalfHp
    lda #.loword(KettleKin_AttackList13)
    clc
    rts
@noAttackHalfHp:
    sec
    rts
@nearTargetHalfHp:
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    and #$00FF
    bne @notFirstListHalfHp
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:KettleKin_HalfHpAttackLists1,x
    clc
    rts
@notFirstListHalfHp:
    cmp #$0001
    bne @thirdListHalfHp
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:KettleKin_HalfHpAttackLists2,x
    clc
    rts
@thirdListHalfHp:
    lda #.loword(KettleKin_AttackList14)
    clc
    rts

; Kettle Kin hitRoutine: KettleKin_HitList, or KettleKin_HitListHalfHp at half HP (mode set). Out: A = list.
KettleKin_ChooseHitList:
    lda a:BossObject::mode,x
    bne @halfHp
    .a16
    lda #.loword(KettleKin_HitList)
    rts
@halfHp:
    lda #.loword(KettleKin_HitListHalfHp)
    rts

; Kettle Kin deathRoutine: nothing.
KettleKin_OnDeath:
    rts
