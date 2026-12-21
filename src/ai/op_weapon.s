; ai/op_weapon.s
; C1:1657-C1:16B8
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_OpSetAttackLevelC0, Ai_OpToggleWeapon

; Opcode FB set_19b c0: attackLevel = counter c0. In: Y = running actor record, DB = $7E, A 8-bit, index 16-bit (Ai_Step).
; Returns A = $FFFF (continue with the next instruction this frame).
; Never runs: no AI script uses opcode $FB.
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
