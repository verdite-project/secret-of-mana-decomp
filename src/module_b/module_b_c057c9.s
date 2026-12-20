; module_b/module_b_c057c9.s
; C0:57C9-C0:6400
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export BattleMsg_Update, BattleMsg_QueueRecoveryFailed, BattleMsg_QueueMagicFaded
.export BattleMsg_QueueGoldInside, BattleMsg_QueueItemObtained, BattleMsg_QueueItemWontFit
.export BattleMsg_QueueTrapName, BattleMsg_QueueBuffChanges, BattleMsg_QueueMagicRepelled
.export BattleMsg_QueueCritical, BattleMsg_QueueAnalysis, BattleMsg_QueueStatusChanges
.export BattleMsg_QueueSpellLevel, BattleMsg_QueueLevelUp, BattleMsg_QueueWeaponSkillUp
.export BattleMsg_QueueMagicSkillUp, BattleMsg_QueueEffectText, BattleMsg_QueueWallStays
.export BattleMsg_QueueStillAlive, BattleMsg_QueueAttackName, Combat_ClearTransientState

; Per-frame update of the battle message queue: when the delay runs out, opens the
; window or shows the head record (copied to battleMessageText, textStreamPtr set to
; it); a record with duration bit 7 is shown only if its status is still on the actor.
; Closes the window when the queue is empty. Far; also ticks Random_Next.
BattleMsg_Update:
    sep #$20
    .a8
    lda #$01
    sta a:dialogueUpdating
    jsl Jump_Dialogue_UpdateSingleLine
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    lda #$0300
    tcd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    jsr Random_Next
    lda z:<combatEvents
    bmi @loc_C057FA
    lda a:dialogueRequests
    bit #$01
    beq @loc_C057F4
    jmp @loc_C05828
@loc_C057F4:
    lda z:<battleMsgDelay
    beq @showNext
    dec z:<battleMsgDelay
@loc_C057FA:
    plp
    plb
    pld
    rtl
@showNext:
    lda z:<battleMsgHead
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tay
    sep #$20
    .a8
    lda a:.loword(battleMessages),y
    bne @loc_C0581E
    jmp @queueEmpty
@loc_C0581E:
    lda a:dialogueRequestLog
    bit #$20
    bne @advance
    jsr BattleMsg_OpenWindow
@loc_C05828:
    plp
    plb
    pld
    rtl
@advance:
    inc z:<battleMsgHead
    lda z:<battleMsgHead
    cmp #$0C
    bne @loc_C05836
    stz z:<battleMsgHead
@loc_C05836:
    lda a:.loword(battleMessages),y
    bpl @loc_C05859
    lda #$60
    sta a:.loword(battleMessages),y
    lda z:<battleMsgShown
    beq @loc_C05859
    rep #$20
    .a16
    lda a:.loword(battleMessages+16),y
    tax
    lda a:.loword(battleMessages+18),y
    bit a:.loword(actors+Actor::status),x
    sep #$20
    .a8
    bne @loc_C05859
    lda #$00
    sta a:.loword(battleMessages+1),y
@loc_C05859:
    inc z:<battleMsgShown
    sep #$20
    lda #$7E
    sta a:textStreamPtr+2
    ldx #$FF69
    stx a:textStreamPtr
    phy
    lda #$1E
    sta z:<buBytesLeft
@loc_C0586D:
    lda a:.loword(battleMessages+1),y
    sta a:$0000,x
    iny
    inx
    dec z:<buBytesLeft
    bne @loc_C0586D
    ply
    dec z:<battleMsgCount
    lda z:<battleMsgCount
    asl a
    asl a
    asl a
    eor #$FF
    sta f:WRMPYA
    lda a:.loword(battleMessages),y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta z:<battleMsgDelay
    lda #$00
    sta a:.loword(battleMessages),y
    plp
    plb
    pld
    rtl
@queueEmpty:
    lda a:dialogueRequestLog
    bit #$20
    beq @loc_C058AB
    jsr BattleMsg_CloseWindow
@loc_C058AB:
    plp
    plb
    pld
    rtl

; Queues "Recovery failed".
BattleMsg_QueueRecoveryFailed:
    jsr BattleMsg_NewAtTail
    .i16
    ldx #.loword(Text_BattleMessages+$477)
    jsr BattleMsg_PutString
    rtl

; Queues "<name>'s magic faded" for actor X.
BattleMsg_QueueMagicFaded:
    phx
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_PutActorName
    .i16
    ldx #.loword(Text_BattleMessages+$488)
    jsr BattleMsg_PutString
    plx
    rtl

; Queues "<A> GP inside".
BattleMsg_QueueGoldInside:
    pha
    jsr BattleMsg_NewAtHead
    pla
    sta z:<goldWork
    stz z:<(goldWork+1)
    jsr BattleMsg_PutNumber16
    .i16
    ldx #.loword(Text_BattleMessages+$429)
    jsr BattleMsg_PutString
    rtl

; Queues "<item dA6>!".
BattleMsg_QueueItemObtained:
    jsr BattleMsg_NewAtTail
    .a8
    lda #$55
    sta a:.loword(battleMessages),y
    iny
    lda z:<imItem
    sta a:.loword(battleMessages),y
    iny
    .i16
    ldx #.loword(Text_BattleMessages+$435)
    jsr BattleMsg_PutString
    rtl

; Queues "<item dA6> won't fit".
BattleMsg_QueueItemWontFit:
    jsr BattleMsg_NewAtTail
    .a8
    lda #$55
    sta a:.loword(battleMessages),y
    iny
    lda z:<imItem
    sta a:.loword(battleMessages),y
    iny
    .i16
    ldx #.loword(Text_BattleMessages+$45B)
    jsr BattleMsg_PutString
    rtl

; Queues the trap name of the chest subjectActor (reward byte 0).
BattleMsg_QueueTrapName:
    jsr BattleMsg_NewAtHead
    ldx z:<subjectActor
    .a8
    lda #$00
    xba
    lda a:.loword(actors+Actor::reward),x
    asl a
    tax
    rep #$20
    .a16
    lda f:BattleMsg_TrapTexts,x
    tax
    sep #$20
    .a8
    jsr BattleMsg_PutString
    rtl

; Queues "<name>'s <buff> up/down" for each bit of Y (BUFF_* bits), bit 7 first, with a
; short duration. X = actor (non-combat objects are skipped).
BattleMsg_QueueBuffChanges:
    lda a:.loword(actors+Actor::baseType),x
    .a8
    cmp #$83
    bcc @loc_C05929
    rtl
@loc_C05929:
    sty z:<bcChangedBuffs
    lda #$07
    sta z:<bcBuffIndex
    stz z:<(bcBuffIndex+1)
@loc_C05931:
    clc
    rol z:<bcChangedBuffs
    bcs @loc_C0593B
@loc_C05936:
    dec z:<bcBuffIndex
    bpl @loc_C05931
    rtl
@loc_C0593B:
    rep #$20
    .a16
    lda z:<bcBuffIndex
    asl a
    tax
    lda f:BattleMsg_BuffTexts,x
    pha
    sep #$20
    .a8
    jsr BattleMsg_NewAtTail
    dey
    lda a:.loword(battleMessages),y
    lsr a
    sta a:.loword(battleMessages),y
    iny
    ldx z:<subjectActor
    jsr BattleMsg_PutActorName
    plx
    jsr BattleMsg_PutString
    bra @loc_C05936

; Queues "Repelled the magic" unless such a message is already waiting.
BattleMsg_QueueMagicRepelled:
    .i16
    ldx #$FFE2
    .a8
    lda #$0B
    sta z:<mrRecordsLeft
@loc_C05966:
    rep #$20
    .a16
    txa
    clc
    adc #$001E
    tax
    sep #$20
    .a8
    lda a:.loword(battleMessages),x
    beq @loc_C0597D
    lda a:.loword(battleMessages+29),x
    cmp #$01
    bne @loc_C0597D
    rtl
@loc_C0597D:
    dec z:<mrRecordsLeft
    bne @loc_C05966
    jsr BattleMsg_NewAtHead
    lda #$01
    sta a:.loword(battleMessages+28),y
    ldx #.loword(Text_BattleMessages+$438)
    jsr BattleMsg_PutString
    rtl

; Queues "<name> gets whacked" (critical hit) for actor X.
BattleMsg_QueueCritical:
    jsr BattleMsg_NewAtHead
    jsr BattleMsg_PutActorName
    .i16
    ldx #.loword(Text_BattleMessages+$44C)
    jsr BattleMsg_PutString
    rtl

; Queues the Analyzer result for actor X: HP, MP, then (monsters) EXP and GP, then one
; "fears <spirit>" per bit of its weakMask high byte.
BattleMsg_QueueAnalysis:
    lda a:.loword(actors+Actor::baseType),x
    .a8
    cmp #$83
    bcc @loc_C059A5
    rtl
@loc_C059A5:
    phy
    phx
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_ShortenDuration
    .i16
    ldx #.loword(Text_BattleMessages+$421)
    jsr BattleMsg_PutString
    ldx z:<subjectActor
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hp),x
    sta z:<anNumber
    sep #$20
    .a8
    jsr BattleMsg_PutNumber16
    lda #$C1
    sta a:.loword(battleMessages),y
    iny
    ldx z:<subjectActor
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hpMax),x
    sta z:<anNumber
    sep #$20
    .a8
    jsr BattleMsg_PutNumber16
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_ShortenDuration
    ldx #.loword(Text_BattleMessages+$425)
    jsr BattleMsg_PutString
    ldx z:<subjectActor
    lda a:.loword(actors+Actor::mp),x
    sta z:<anNumber
    jsr BattleMsg_PutNumber8
    lda #$C1
    sta a:.loword(battleMessages),y
    iny
    ldx z:<subjectActor
    lda a:.loword(actors+Actor::kindFlags),x
    php
    lda a:.loword(actors+Actor::mpMax),x
    sta z:<anNumber
    jsr BattleMsg_PutNumber8
    plp
    bmi @loc_C05A36
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_ShortenDuration
    ldx #.loword(Text_BattleMessages+$467)
    jsr BattleMsg_PutString
    ldx z:<subjectActor
    rep #$20
    .a16
    lda a:.loword(actors+Actor::exp),x
    sta z:<anNumber
    sep #$20
    .a8
    jsr BattleMsg_PutNumber16
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_ShortenDuration
    ldx z:<subjectActor
    rep #$20
    .a16
    lda a:.loword(actors+Actor::reward),x
    sta z:<anNumber
    sep #$20
    .a8
    jsr BattleMsg_PutNumber16
    ldx #.loword(Text_BattleMessages+$46C)
    jsr BattleMsg_PutString
@loc_C05A36:
    ldx z:<subjectActor
    lda a:.loword(actors+Actor::weakMask+1),x
    sta z:<anWeakBits
    ldy #.loword(BattleMsg_ElementWeaknessTexts)
    sty z:<anTextPtr
    lda #$07
    sta z:<anNumber
    lda #$80
    sta z:<anBitMask
    lda #^BattleMsg_ElementWeaknessTexts
    sta z:<(anTextPtr+2)
@loc_C05A4E:
    lda z:<anBitMask
    bit z:<anWeakBits
    bne @loc_C05A5D
@loc_C05A54:
    dec z:<anNumber
    lsr z:<anBitMask
    bne @loc_C05A4E
    ply
    plx
    rtl
@loc_C05A5D:
    lda #$00
    xba
    lda z:<anNumber
    asl a
    phy
    tay
    rep #$20
    .a16
    lda [<anTextPtr],y
    sep #$20
    .a8
    ply
    tax
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_ShortenDuration
    phx
    ldx z:<subjectActor
    jsr BattleMsg_PutActorName
    plx
    jsr BattleMsg_PutString
    bra @loc_C05A54

; Gives the record being written the short duration $30.
BattleMsg_ShortenDuration:
    dey
    .a8
    lda #$30
    sta a:.loword(battleMessages),y
    iny
    rts

; Queues one message per bit of newStatus (STATUS_DEAD only for characters), each
; marked for re-checking against the actor's status when shown.
BattleMsg_QueueStatusChanges:
    lda a:.loword(actors+Actor::baseType),x
    .a8
    cmp #$83
    bcc @loc_C05A8F
    rtl
@loc_C05A8F:
    phx
    phy
    .i16
    ldy #.loword(BattleMsg_StatusTexts)
    sty z:<scTextPtr
    ldy z:<newStatus
    sty z:<scChangedBits
    sep #$20
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @loc_C05AA7
    lda z:<(scChangedBits+1)
    and #$7F
    sta z:<(scChangedBits+1)
@loc_C05AA7:
    rep #$20
    .a16
    lda #$000F
    sta z:<scBitIndex
    lda #$8000
    sta z:<scBitMask
    sep #$20
    .a8
    lda #^BattleMsg_StatusTexts
    sta z:<(scTextPtr+2)
    rep #$20
    .a16
@loc_C05ABB:
    lda z:<scBitMask
    bit z:<scChangedBits
    bne @loc_C05ACC
@loc_C05AC1:
    dec z:<scBitIndex
    lsr z:<scBitMask
    bne @loc_C05ABB
    ply
    plx
    sep #$20
    .a8
    rtl
@loc_C05ACC:
    lda z:<scBitIndex
    asl a
    phy
    tay
    lda [<scTextPtr],y
    ply
    tax
    sep #$20
    jsr BattleMsg_NewAtTail
    dey
    lda #$C0
    sta a:.loword(battleMessages),y
    iny
    phx
    ldx z:<subjectActor
    rep #$20
    .a16
    txa
    sta a:.loword(battleMessages+15),y
    lda a:.loword(actors+Actor::status),x
    sta a:.loword(battleMessages+17),y
    sep #$20
    .a8
    jsr BattleMsg_PutActorName
    plx
    jsr BattleMsg_PutString
    rep #$20
    .a16
    bra @loc_C05AC1

; Queues "<spell> Lv<skillLevel>" for the source actor's spellId.
BattleMsg_QueueSpellLevel:
    jsr BattleMsg_NewAtHead
    .a8
    lda #$56
    sta a:.loword(battleMessages),y
    iny
    ldx z:<sourceActor
    lda a:.loword(actors+Actor::spellId),x
    sta a:.loword(battleMessages),y
    iny
    .i16
    ldx #.loword(Text_BattleMessages+$3E6)
    jsr BattleMsg_PutString
    lda z:<skillLevel
    jsr BattleMsg_PutNumber8
    lda #$00
    sta a:.loword(battleMessages),y
    rtl

; Queues "<name> reaches Lv<level + 1>." for actor X.
BattleMsg_QueueLevelUp:
    stx z:<luActor
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_PutActorName
    .i16
    ldx #.loword(Text_BattleMessages+$3EB)
    jsr BattleMsg_PutString
    ldx z:<luActor
    lda a:.loword(actors+Actor::level),x
    inc a

; Appends the number A and the full stop to the record being written.
BattleMsg_PutLevelNumber:
    jsr BattleMsg_PutNumber8
    .i16
    ldx #.loword(Text_BattleMessages+$3F8)
    jsr BattleMsg_PutString
    ldx z:<luActor
    rts

; Queues "<name>'s Weapon Skill up!" and "<weapon type> Lv<n>" for character X.
BattleMsg_QueueWeaponSkillUp:
    stx z:<luActor
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_PutActorName
    .i16
    ldx #.loword(Text_BattleMessages+$3FA)
    jsr BattleMsg_PutString
    jsr BattleMsg_NewAtTail
    ldx z:<luActor
    lda a:.loword(actors+Actor::weaponLevel),x
    pha
    lda a:.loword(actors+Actor::weaponType),x
    rep #$20
    .a16
    and #$0007
    asl a
    tax
    lda f:BattleMsg_WeaponTypeTexts,x
    tax
    sep #$20
    .a8
    jsr BattleMsg_PutString
    ldx #.loword(Text_BattleMessages+$3EB)
    jsr BattleMsg_PutString
    pla
    jmp BattleMsg_PutLevelNumber

; Queues "<name>'s Magic Skill up!" and "<spirit> Lv<skillLevel>" for character X.
BattleMsg_QueueMagicSkillUp:
    stx z:<luActor
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_PutActorName
    .i16
    ldx #.loword(Text_BattleMessages+$40E)
    jsr BattleMsg_PutString
    jsr BattleMsg_NewAtTail
    .a8
    lda #$56
    sta a:.loword(battleMessages),y
    iny
    ldx z:<luActor
    lda a:.loword(actors+Actor::spellSpirit),x
    clc
    adc #$2A
    sta a:.loword(battleMessages),y
    iny
    ldx #.loword(Text_BattleMessages+$3EB)
    jsr BattleMsg_PutString
    lda z:<skillLevel
    jsr BattleMsg_PutLevelNumber
    rtl

; Queues Lunar Magic outcome message A (BattleMsg_EffectTexts).
BattleMsg_QueueEffectText:
    asl a
    tax
    rep #$20
    .a16
    lda f:BattleMsg_EffectTexts,x
    tax
    sep #$20
    .a8
    jsr BattleMsg_NewAtHead
    jsr BattleMsg_PutString
    rtl

; Queues "Can't undo Wall".
BattleMsg_QueueWallStays:
    jsr BattleMsg_NewAtTail
    .i16
    ldx #.loword(Text_BattleMessages+$4A5)
    jsr BattleMsg_PutString
    rtl

; Queues "Still alive".
BattleMsg_QueueStillAlive:
    jsr BattleMsg_NewAtTail
    .i16
    ldx #.loword(Text_BattleMessages+$498)
    jsr BattleMsg_PutString
    rtl

; Queues monster attack name A (BattleMsg_AttackNameTexts) at the head of the queue.
; Far, entry BattleMsg_QueueAttackNameEntry.
BattleMsg_QueueAttackName:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    asl a
    tax
    lda #$0300
    tcd
    lda f:BattleMsg_AttackNameTexts,x
    tax
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    jsr BattleMsg_NewAtHead
    jsr BattleMsg_PutString
    plp
    plb
    pld
    rtl

; Points textStreamPtr at the window-open code (C0:637D).
BattleMsg_OpenWindow:
    .i16
    ldy #.loword(BattleMsg_OpenWindowCode)
    sty a:textStreamPtr
    .a8
    lda #$C0
    sta a:textStreamPtr+2
    stz z:<battleMsgShown
    rts

; Points textStreamPtr at the window-close code (C0:637F); clears battleMsgCount.
BattleMsg_CloseWindow:
    .i16
    ldy #.loword(BattleMsg_CloseWindowCode)
    sty a:textStreamPtr
    .a8
    lda #$C0
    sta a:textStreamPtr+2
    stz z:<battleMsgCount
    rts

; Appends the name code of actor X: $57 + character slot, or $54 + monster type.
BattleMsg_PutActorName:
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @loc_C05C19
    .a8
    lda #$54
    sta a:.loword(battleMessages),y
    iny
    lda a:.loword(actors+Actor::baseType),x
    sta a:.loword(battleMessages),y
    iny
    rts
@loc_C05C19:
    lda #$57
    sta a:.loword(battleMessages),y
    iny
    lda a:.loword(actors+Actor::baseType),x
    sec
    sbc #$80
    sta a:.loword(battleMessages),y
    iny
    rts

; Appends the zero-terminated string at C0:X to the record at battleMessages + Y.
BattleMsg_PutString:
    lda f:$C00000,x
    beq @done
    sta a:.loword(battleMessages),y
    iny
    inx
    bra BattleMsg_PutString
@done:
    rts

; Appends A (0-99) as one or two digits ($B5 = '0').
BattleMsg_PutNumber8:
    sta z:<pn8Value
    stz z:<pn8Tens
    stz z:<pn8Ones
@loc_C05C3E:
    sec
    .a8
    sbc #$0A
    bmi @loc_C05C47
    inc z:<pn8Tens
    bra @loc_C05C3E
@loc_C05C47:
    clc
    adc #$0A
@loc_C05C4A:
    dec a
    bmi @loc_C05C51
    inc z:<pn8Ones
    bra @loc_C05C4A
@loc_C05C51:
    lda z:<pn8Tens
    clc
    adc #$B5
    cmp #$B5
    beq @loc_C05C62
    sta z:<pn8Tens
    lda z:<pn8Tens
    sta a:.loword(battleMessages),y
    iny
@loc_C05C62:
    lda z:<pn8Ones
    clc
    adc #$B5
    sta a:.loword(battleMessages),y
    iny
    rts

; Appends dD0 (16-bit) in decimal without leading zeros.
BattleMsg_PutNumber16:
    phx
    phy
    .a8
    lda #$C0
    sta z:<pnPowersBank
    .i16
    ldy #.loword(BattleMsg_PowersOfTen)
    rep #$20
    .a16
    stz z:<pnPowersPtr
    ldx #$0000
    lda #$0005
    sta z:<pnDigitsLeft
@loc_C05C81:
    lda [<pnPowersPtr],y
    sta z:<pnPowerOfTen
    lda #$00B5
    sta z:<pnDigits,x
    lda z:<pnValue
@loc_C05C8C:
    sec
    sbc z:<pnPowerOfTen
    bmi @loc_C05C95
    inc z:<pnDigits,x
    bra @loc_C05C8C
@loc_C05C95:
    clc
    adc z:<pnPowerOfTen
    sta z:<pnValue
    iny
    iny
    inx
    dec z:<pnDigitsLeft
    bne @loc_C05C81
    sep #$20
    .a8
    lda #$04
    sta z:<pnTilesLeft
    ldx #$0000
@loc_C05CAA:
    lda z:<pnDigits,x
    cmp #$B5
    bne @loc_C05CB5
    inx
    dec z:<pnTilesLeft
    bne @loc_C05CAA
@loc_C05CB5:
    inc z:<pnTilesLeft
    ply
@loc_C05CB8:
    lda z:<pnDigits,x
    sta a:.loword(battleMessages),y
    iny
    inx
    dec z:<pnTilesLeft
    bne @loc_C05CB8
    plx
    rts

BattleMsg_PowersOfTen:
    .word $2710, $03E8, $0064, $000A, $0001

; Starts a new record at battleMsgTail (Y = its offset; duration $60) and advances the
; tail; battleMsgCount + 1.
BattleMsg_NewAtTail:
    lda z:<battleMsgCount
    .a8
    cmp #$0C
    bne @loc_C05CD8
    .i16
    ldy #$0186
@loc_C05CD8:
    lda z:<battleMsgTail
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    rep #$20
    .a16
    nop
    nop
    nop
    lda f:RDMPYL
    tay
    jsr BattleMsg_ClearRecord
    sep #$20
    .a8
    lda #$60
    sta a:.loword(battleMessages),y
    iny
    inc z:<battleMsgCount
    inc z:<battleMsgTail
    lda z:<battleMsgTail
    cmp #$0C
    bne @loc_C05D07
    lda #$00
    sta z:<battleMsgTail
@loc_C05D07:
    rts

; Starts a new record in front of battleMsgHead (shown next); battleMsgCount + 1.
BattleMsg_NewAtHead:
    lda z:<battleMsgHead
    dec a
    bpl @loc_C05D0F
    .a8
    lda #$0B
@loc_C05D0F:
    sta z:<battleMsgHead
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    rep #$20
    .a16
    nop
    nop
    nop
    lda f:RDMPYL
    tay
    jsr BattleMsg_ClearRecord
    sep #$20
    .a8
    lda #$60
    sta a:.loword(battleMessages),y
    iny
    inc z:<battleMsgCount
    rts

; Zeroes the 30-byte record at battleMessages + Y.
BattleMsg_ClearRecord:
    phx
    phy
    .i16
    ldx #$000F
    .a16
    lda #$0000
@loc_C05D3B:
    sta a:.loword(battleMessages),y
    iny
    iny
    dex
    bne @loc_C05D3B
    ply
    plx
    rts

; Clears the battle message queue and, for the three characters, pending changes, hits
; and the flinch / unconscious / spaced-out / transformed statuses; characters no
; controller drives (or under $4160 statuses) get AI reaction 1. Far, also from C0:0060.
Combat_ClearTransientState:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    lda #$0300
    tcd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    ldx #$FE00
    lda #$0000
    ldy #$0100
@loc_C05D60:
    sta a:$0000,x
    inx
    inx
    dey
    bne @loc_C05D60
    lda #$0400
    sta z:<ctActor
@nextCharacter:
    ldx z:<ctActor
    rep #$20
    stz a:.loword(actors+Actor::pendingDamage),x
    stz a:.loword(actors+Actor::pendingHeal),x
    stz a:.loword(actors+Actor::pendingMpLoss),x
    lda a:.loword(actors+Actor::status),x
    and #$F7EC
    sta a:.loword(actors+Actor::status),x
    sep #$20
    .a8
    stz a:.loword(actors+Actor::pendingHits),x
    lda a:.loword(actors+Actor::controllerMask),x
    beq @loc_C05D9B
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #$4160
    sep #$20
    .a8
    bne @loc_C05D9B
    bra @loc_C05DA1
@loc_C05D9B:
    lda #$01
    jsl Ai_CallReactionFar
@loc_C05DA1:
    dec z:<(ctActor+1)
    dec z:<(ctActor+1)
    bpl @nextCharacter
    lda #$00
    sta z:<battleMsgDelay
    sta z:<battleMsgCount
    sta z:<battleMsgHead
    sta z:<battleMsgTail
    sta z:<battleMsgShown
    jsl Jump_Dialogue_Reset
    plp
    plb
    pld
    rtl

BattleMsg_StatusTexts:
    .addr .loword(Text_BattleMessages+683)
    .addr .loword(Text_BattleMessages+684)
    .addr .loword(Text_BattleMessages+685)
    .addr .loword(Text_BattleMessages+697)
    .addr .loword(Text_BattleMessages+710)
    .addr .loword(Text_BattleMessages+726)
    .addr .loword(Text_BattleMessages+739)
    .addr .loword(Text_BattleMessages+753)
    .addr .loword(Text_BattleMessages+766)
    .addr .loword(Text_BattleMessages+781)
    .addr .loword(Text_BattleMessages+794)
    .addr .loword(Text_BattleMessages+807)
    .addr .loword(Text_BattleMessages+823)
    .addr .loword(Text_BattleMessages+835)
    .addr .loword(Text_BattleMessages+848)
    .addr .loword(Text_BattleMessages+861)

BattleMsg_ElementWeaknessTexts:
    .addr .loword(Text_BattleMessages+879)
    .addr .loword(Text_BattleMessages+893)
    .addr .loword(Text_BattleMessages+909)
    .addr .loword(Text_BattleMessages+924)
    .addr .loword(Text_BattleMessages+942)
    .addr .loword(Text_BattleMessages+956)
    .addr .loword(Text_BattleMessages+971)
    .addr .loword(Text_BattleMessages+984)

BattleMsg_TrapTexts:
    .addr .loword(Text_BattleMessages+1206)
    .addr .loword(Text_BattleMessages+1219)
    .addr .loword(Text_BattleMessages+1229)
    .addr .loword(Text_BattleMessages+1242)
    .addr .loword(Text_BattleMessages+1258)
    .addr .loword(Text_BattleMessages+1264)
    .addr .loword(Text_BattleMessages+1276)
    .addr .loword(Text_BattleMessages+1287)

BattleMsg_WeaponTypeTexts:
    .addr .loword(Text_BattleMessages+631)
    .addr .loword(Text_BattleMessages+638)
    .addr .loword(Text_BattleMessages+644)
    .addr .loword(Text_BattleMessages+648)
    .addr .loword(Text_BattleMessages+654)
    .addr .loword(Text_BattleMessages+659)
    .addr .loword(Text_BattleMessages+665)
    .addr .loword(Text_BattleMessages+675)

BattleMsg_AttackNameTexts:
    .addr .loword(Text_BattleMessages+265)
    .addr .loword(Text_BattleMessages+277)
    .addr .loword(Text_BattleMessages+291)
    .addr .loword(Text_BattleMessages+304)
    .addr .loword(Text_BattleMessages+316)
    .addr .loword(Text_BattleMessages+331)
    .addr .loword(Text_BattleMessages+344)
    .addr .loword(Text_BattleMessages+359)
    .addr .loword(Text_BattleMessages+371)
    .addr .loword(Text_BattleMessages+381)
    .addr .loword(Text_BattleMessages+392)
    .addr .loword(Text_BattleMessages+403)
    .addr .loword(Text_BattleMessages+413)
    .addr .loword(Text_BattleMessages+426)
    .addr .loword(Text_BattleMessages+436)
    .addr .loword(Text_BattleMessages+448)
    .addr .loword(Text_BattleMessages+461)
    .addr .loword(Text_BattleMessages+475)
    .addr .loword(Text_BattleMessages+487)
    .addr .loword(Text_BattleMessages+500)
    .addr .loword(Text_BattleMessages+511)
    .addr .loword(Text_BattleMessages+522)
    .addr .loword(Text_BattleMessages+535)
    .addr .loword(Text_BattleMessages+548)
    .addr .loword(Text_BattleMessages+561)
    .addr .loword(Text_BattleMessages+574)
    .addr .loword(Text_BattleMessages+586)
    .addr .loword(Text_BattleMessages+602)
    .addr .loword(Text_BattleMessages+610)
    .addr .loword(Text_BattleMessages+611)
    .addr .loword(Text_BattleMessages+623)

BattleMsg_BuffTexts:
    .addr .loword(Text_BattleMessages+153)
    .addr .loword(Text_BattleMessages+168)
    .addr .loword(Text_BattleMessages+184)
    .addr .loword(Text_BattleMessages+197)
    .addr .loword(Text_BattleMessages+212)
    .addr .loword(Text_BattleMessages+223)
    .addr .loword(Text_BattleMessages+236)
    .addr .loword(Text_BattleMessages+250)

BattleMsg_EffectTexts:
    .addr .loword(Text_BattleMessages)
    .addr .loword(Text_BattleMessages+26)
    .addr .loword(Text_BattleMessages+40)
    .addr .loword(Text_BattleMessages+52)
    .addr .loword(Text_BattleMessages+70)
    .addr .loword(Text_BattleMessages+86)
    .addr .loword(Text_BattleMessages+103)
    .addr .loword(Text_BattleMessages+120)
    .addr .loword(Text_BattleMessages+139)

Text_BattleMessages:
    .incbin "assets/event/battle_messages.bin"

BattleMsg_OpenWindowCode:
    .incbin "assets/misc/battle_window_codes.bin", $0, $2

BattleMsg_CloseWindowCode:
    .incbin "assets/misc/battle_window_codes.bin", $2, $81
