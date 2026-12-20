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
    lda z:$80
    bmi @loc_C057FA
    lda a:dialogueRequests
    bit #$01
    beq @loc_C057F4
    jmp @loc_C05828
@loc_C057F4:
    lda z:$A0
    beq @showNext
    dec z:$A0
@loc_C057FA:
    plp
    plb
    pld
    rtl
@showNext:
    lda z:$A2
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
    lda a:$FE00,y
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
    inc z:$A2
    lda z:$A2
    cmp #$0C
    bne @loc_C05836
    stz z:$A2
@loc_C05836:
    lda a:$FE00,y
    bpl @loc_C05859
    lda #$60
    sta a:$FE00,y
    lda z:$A3
    beq @loc_C05859
    rep #$20
    .a16
    lda a:$FE10,y
    tax
    lda a:$FE12,y
    bit a:.loword(actors+Actor::status),x
    sep #$20
    .a8
    bne @loc_C05859
    lda #$00
    sta a:$FE01,y
@loc_C05859:
    inc z:$A3
    sep #$20
    lda #$7E
    sta a:textStreamPtr+2
    ldx #$FF69
    stx a:textStreamPtr
    phy
    lda #$1E
    sta z:$A4
@loc_C0586D:
    lda a:$FE01,y
    sta a:$0000,x
    iny
    inx
    dec z:$A4
    bne @loc_C0586D
    ply
    dec z:$9F
    lda z:$9F
    asl a
    asl a
    asl a
    eor #$FF
    sta f:WRMPYA
    lda a:$FE00,y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta z:$A0
    lda #$00
    sta a:$FE00,y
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
    sta z:$D0
    stz z:$D1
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
    sta a:$FE00,y
    iny
    lda z:$A6
    sta a:$FE00,y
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
    sta a:$FE00,y
    iny
    lda z:$A6
    sta a:$FE00,y
    iny
    .i16
    ldx #.loword(Text_BattleMessages+$45B)
    jsr BattleMsg_PutString
    rtl

; Queues the trap name of the chest subjectActor (reward byte 0).
BattleMsg_QueueTrapName:
    jsr BattleMsg_NewAtHead
    ldx z:$85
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
    sty z:$CC
    lda #$07
    sta z:$AA
    stz z:$AB
@loc_C05931:
    clc
    rol z:$CC
    bcs @loc_C0593B
@loc_C05936:
    dec z:$AA
    bpl @loc_C05931
    rtl
@loc_C0593B:
    rep #$20
    .a16
    lda z:$AA
    asl a
    tax
    lda f:BattleMsg_BuffTexts,x
    pha
    sep #$20
    .a8
    jsr BattleMsg_NewAtTail
    dey
    lda a:$FE00,y
    lsr a
    sta a:$FE00,y
    iny
    ldx z:$85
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
    sta z:$B2
@loc_C05966:
    rep #$20
    .a16
    txa
    clc
    adc #$001E
    tax
    sep #$20
    .a8
    lda a:$FE00,x
    beq @loc_C0597D
    lda a:$FE1D,x
    cmp #$01
    bne @loc_C0597D
    rtl
@loc_C0597D:
    dec z:$B2
    bne @loc_C05966
    jsr BattleMsg_NewAtHead
    lda #$01
    sta a:$FE1C,y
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
    ldx z:$85
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hp),x
    sta z:$D0
    sep #$20
    .a8
    jsr BattleMsg_PutNumber16
    lda #$C1
    sta a:$FE00,y
    iny
    ldx z:$85
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hpMax),x
    sta z:$D0
    sep #$20
    .a8
    jsr BattleMsg_PutNumber16
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_ShortenDuration
    ldx #.loword(Text_BattleMessages+$425)
    jsr BattleMsg_PutString
    ldx z:$85
    lda a:.loword(actors+Actor::mp),x
    sta z:$D0
    jsr BattleMsg_PutNumber8
    lda #$C1
    sta a:$FE00,y
    iny
    ldx z:$85
    lda a:.loword(actors+Actor::kindFlags),x
    php
    lda a:.loword(actors+Actor::mpMax),x
    sta z:$D0
    jsr BattleMsg_PutNumber8
    plp
    bmi @loc_C05A36
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_ShortenDuration
    ldx #.loword(Text_BattleMessages+$467)
    jsr BattleMsg_PutString
    ldx z:$85
    rep #$20
    .a16
    lda a:.loword(actors+Actor::exp),x
    sta z:$D0
    sep #$20
    .a8
    jsr BattleMsg_PutNumber16
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_ShortenDuration
    ldx z:$85
    rep #$20
    .a16
    lda a:.loword(actors+Actor::reward),x
    sta z:$D0
    sep #$20
    .a8
    jsr BattleMsg_PutNumber16
    ldx #.loword(Text_BattleMessages+$46C)
    jsr BattleMsg_PutString
@loc_C05A36:
    ldx z:$85
    lda a:.loword(actors+Actor::weakMask+1),x
    sta z:$D8
    ldy #.loword(BattleMsg_ElementWeaknessTexts)
    sty z:$B4
    lda #$07
    sta z:$D0
    lda #$80
    sta z:$CC
    lda #$C0
    sta z:$B6
@loc_C05A4E:
    lda z:$CC
    bit z:$D8
    bne @loc_C05A5D
@loc_C05A54:
    dec z:$D0
    lsr z:$CC
    bne @loc_C05A4E
    ply
    plx
    rtl
@loc_C05A5D:
    lda #$00
    xba
    lda z:$D0
    asl a
    phy
    tay
    rep #$20
    .a16
    lda [$B4],y
    sep #$20
    .a8
    ply
    tax
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_ShortenDuration
    phx
    ldx z:$85
    jsr BattleMsg_PutActorName
    plx
    jsr BattleMsg_PutString
    bra @loc_C05A54

; Gives the record being written the short duration $30.
BattleMsg_ShortenDuration:
    dey
    .a8
    lda #$30
    sta a:$FE00,y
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
    sty z:$B4
    ldy z:$98
    sty z:$D8
    sep #$20
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @loc_C05AA7
    lda z:$D9
    and #$7F
    sta z:$D9
@loc_C05AA7:
    rep #$20
    .a16
    lda #$000F
    sta z:$D0
    lda #$8000
    sta z:$CC
    sep #$20
    .a8
    lda #$C0
    sta z:$B6
    rep #$20
    .a16
@loc_C05ABB:
    lda z:$CC
    bit z:$D8
    bne @loc_C05ACC
@loc_C05AC1:
    dec z:$D0
    lsr z:$CC
    bne @loc_C05ABB
    ply
    plx
    sep #$20
    .a8
    rtl
@loc_C05ACC:
    lda z:$D0
    asl a
    phy
    tay
    lda [$B4],y
    ply
    tax
    sep #$20
    jsr BattleMsg_NewAtTail
    dey
    lda #$C0
    sta a:$FE00,y
    iny
    phx
    ldx z:$85
    rep #$20
    .a16
    txa
    sta a:$FE0F,y
    lda a:.loword(actors+Actor::status),x
    sta a:$FE11,y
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
    sta a:$FE00,y
    iny
    ldx z:$83
    lda a:.loword(actors+Actor::spellId),x
    sta a:$FE00,y
    iny
    .i16
    ldx #.loword(Text_BattleMessages+$3E6)
    jsr BattleMsg_PutString
    lda z:$9D
    jsr BattleMsg_PutNumber8
    lda #$00
    sta a:$FE00,y
    rtl

; Queues "<name> reaches Lv<level + 1>." for actor X.
BattleMsg_QueueLevelUp:
    stx z:$B4
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_PutActorName
    .i16
    ldx #.loword(Text_BattleMessages+$3EB)
    jsr BattleMsg_PutString
    ldx z:$B4
    lda a:.loword(actors+Actor::level),x
    inc a

; Appends the number A and the full stop to the record being written.
BattleMsg_PutLevelNumber:
    jsr BattleMsg_PutNumber8
    .i16
    ldx #.loword(Text_BattleMessages+$3F8)
    jsr BattleMsg_PutString
    ldx z:$B4
    rts

; Queues "<name>'s Weapon Skill up!" and "<weapon type> Lv<n>" for character X.
BattleMsg_QueueWeaponSkillUp:
    stx z:$B4
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_PutActorName
    .i16
    ldx #.loword(Text_BattleMessages+$3FA)
    jsr BattleMsg_PutString
    jsr BattleMsg_NewAtTail
    ldx z:$B4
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
    stx z:$B4
    jsr BattleMsg_NewAtTail
    jsr BattleMsg_PutActorName
    .i16
    ldx #.loword(Text_BattleMessages+$40E)
    jsr BattleMsg_PutString
    jsr BattleMsg_NewAtTail
    .a8
    lda #$56
    sta a:$FE00,y
    iny
    ldx z:$B4
    lda a:.loword(actors+Actor::spellSpirit),x
    clc
    adc #$2A
    sta a:$FE00,y
    iny
    ldx #.loword(Text_BattleMessages+$3EB)
    jsr BattleMsg_PutString
    lda z:$9D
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
    stz z:$A3
    rts

; Points textStreamPtr at the window-close code (C0:637F); clears battleMsgCount.
BattleMsg_CloseWindow:
    .i16
    ldy #.loword(BattleMsg_CloseWindowCode)
    sty a:textStreamPtr
    .a8
    lda #$C0
    sta a:textStreamPtr+2
    stz z:$9F
    rts

; Appends the name code of actor X: $57 + character slot, or $54 + monster type.
BattleMsg_PutActorName:
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @loc_C05C19
    .a8
    lda #$54
    sta a:$FE00,y
    iny
    lda a:.loword(actors+Actor::baseType),x
    sta a:$FE00,y
    iny
    rts
@loc_C05C19:
    lda #$57
    sta a:$FE00,y
    iny
    lda a:.loword(actors+Actor::baseType),x
    sec
    sbc #$80
    sta a:$FE00,y
    iny
    rts

; Appends the zero-terminated string at C0:X to the record at battleMessages + Y.
BattleMsg_PutString:
    lda f:Stub_Ui_Init,x
    beq @done
    sta a:$FE00,y
    iny
    inx
    bra BattleMsg_PutString
@done:
    rts

; Appends A (0-99) as one or two digits ($B5 = '0').
BattleMsg_PutNumber8:
    sta z:$AC
    stz z:$A4
    stz z:$A6
@loc_C05C3E:
    sec
    .a8
    sbc #$0A
    bmi @loc_C05C47
    inc z:$A4
    bra @loc_C05C3E
@loc_C05C47:
    clc
    adc #$0A
@loc_C05C4A:
    dec a
    bmi @loc_C05C51
    inc z:$A6
    bra @loc_C05C4A
@loc_C05C51:
    lda z:$A4
    clc
    adc #$B5
    cmp #$B5
    beq @loc_C05C62
    sta z:$A4
    lda z:$A4
    sta a:$FE00,y
    iny
@loc_C05C62:
    lda z:$A6
    clc
    adc #$B5
    sta a:$FE00,y
    iny
    rts

; Appends dD0 (16-bit) in decimal without leading zeros.
BattleMsg_PutNumber16:
    phx
    phy
    .a8
    lda #$C0
    sta z:$B6
    .i16
    ldy #.loword(BattleMsg_PowersOfTen)
    rep #$20
    .a16
    stz z:$B4
    ldx #$0000
    lda #$0005
    sta z:$B0
@loc_C05C81:
    lda [$B4],y
    sta z:$AC
    lda #$00B5
    sta z:$A4,x
    lda z:$D0
@loc_C05C8C:
    sec
    sbc z:$AC
    bmi @loc_C05C95
    inc z:$A4,x
    bra @loc_C05C8C
@loc_C05C95:
    clc
    adc z:$AC
    sta z:$D0
    iny
    iny
    inx
    dec z:$B0
    bne @loc_C05C81
    sep #$20
    .a8
    lda #$04
    sta z:$B2
    ldx #$0000
@loc_C05CAA:
    lda z:$A4,x
    cmp #$B5
    bne @loc_C05CB5
    inx
    dec z:$B2
    bne @loc_C05CAA
@loc_C05CB5:
    inc z:$B2
    ply
@loc_C05CB8:
    lda z:$A4,x
    sta a:$FE00,y
    iny
    inx
    dec z:$B2
    bne @loc_C05CB8
    plx
    rts

BattleMsg_PowersOfTen:
    .word $2710, $03E8, $0064, $000A, $0001

; Starts a new record at battleMsgTail (Y = its offset; duration $60) and advances the
; tail; battleMsgCount + 1.
BattleMsg_NewAtTail:
    lda z:$9F
    .a8
    cmp #$0C
    bne @loc_C05CD8
    .i16
    ldy #$0186
@loc_C05CD8:
    lda z:$A1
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
    sta a:$FE00,y
    iny
    inc z:$9F
    inc z:$A1
    lda z:$A1
    cmp #$0C
    bne @loc_C05D07
    lda #$00
    sta z:$A1
@loc_C05D07:
    rts

; Starts a new record in front of battleMsgHead (shown next); battleMsgCount + 1.
BattleMsg_NewAtHead:
    lda z:$A2
    dec a
    bpl @loc_C05D0F
    .a8
    lda #$0B
@loc_C05D0F:
    sta z:$A2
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
    sta a:$FE00,y
    iny
    inc z:$9F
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
    sta a:$FE00,y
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
    sta z:$B4
@nextCharacter:
    ldx z:$B4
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
    dec z:$B5
    dec z:$B5
    bpl @nextCharacter
    lda #$00
    sta z:$A0
    sta z:$9F
    sta z:$A2
    sta z:$A1
    sta z:$A3
    jsl Jump_Dialogue_Reset
    plp
    plb
    pld
    rtl

BattleMsg_StatusTexts:
    .addr .loword(data_C06116)
    .addr .loword(data_C06117)
    .addr .loword(data_C06118)
    .addr .loword(data_C06124)
    .addr .loword(data_C06131)
    .addr .loword(data_C06141)
    .addr .loword(data_C0614E)
    .addr .loword(data_C0615C)
    .addr .loword(data_C06169)
    .addr .loword(data_C06178)
    .addr .loword(data_C06185)
    .addr .loword(data_C06192)
    .addr .loword(data_C061A2)
    .addr .loword(data_C061AE)
    .addr .loword(data_C061BB)
    .addr .loword(data_C061C8)

BattleMsg_ElementWeaknessTexts:
    .addr .loword(data_C061DA)
    .addr .loword(data_C061E8)
    .addr .loword(data_C061F8)
    .addr .loword(data_C06207)
    .addr .loword(data_C06219)
    .addr .loword(data_C06227)
    .addr .loword(data_C06236)
    .addr .loword(data_C06243)

BattleMsg_TrapTexts:
    .addr .loword(data_C06321)
    .addr .loword(data_C0632E)
    .addr .loword(data_C06338)
    .addr .loword(data_C06345)
    .addr .loword(data_C06355)
    .addr .loword(data_C0635B)
    .addr .loword(data_C06367)
    .addr .loword(data_C06372)

BattleMsg_WeaponTypeTexts:
    .addr .loword(data_C060E2)
    .addr .loword(data_C060E9)
    .addr .loword(data_C060EF)
    .addr .loword(data_C060F3)
    .addr .loword(data_C060F9)
    .addr .loword(data_C060FE)
    .addr .loword(data_C06104)
    .addr .loword(data_C0610E)

BattleMsg_AttackNameTexts:
    .addr .loword(data_C05F74)
    .addr .loword(data_C05F80)
    .addr .loword(data_C05F8E)
    .addr .loword(data_C05F9B)
    .addr .loword(data_C05FA7)
    .addr .loword(data_C05FB6)
    .addr .loword(data_C05FC3)
    .addr .loword(data_C05FD2)
    .addr .loword(data_C05FDE)
    .addr .loword(data_C05FE8)
    .addr .loword(data_C05FF3)
    .addr .loword(data_C05FFE)
    .addr .loword(data_C06008)
    .addr .loword(data_C06015)
    .addr .loword(data_C0601F)
    .addr .loword(data_C0602B)
    .addr .loword(data_C06038)
    .addr .loword(data_C06046)
    .addr .loword(data_C06052)
    .addr .loword(data_C0605F)
    .addr .loword(data_C0606A)
    .addr .loword(data_C06075)
    .addr .loword(data_C06082)
    .addr .loword(data_C0608F)
    .addr .loword(data_C0609C)
    .addr .loword(data_C060A9)
    .addr .loword(data_C060B5)
    .addr .loword(data_C060C5)
    .addr .loword(data_C060CD)
    .addr .loword(data_C060CE)
    .addr .loword(data_C060DA)

BattleMsg_BuffTexts:
    .addr .loword(data_C05F04)
    .addr .loword(data_C05F13)
    .addr .loword(data_C05F23)
    .addr .loword(data_C05F30)
    .addr .loword(data_C05F3F)
    .addr .loword(data_C05F4A)
    .addr .loword(data_C05F57)
    .addr .loword(data_C05F65)

BattleMsg_EffectTexts:
    .addr .loword(Text_BattleMessages)
    .addr .loword(data_C05E85)
    .addr .loword(data_C05E93)
    .addr .loword(data_C05E9F)
    .addr .loword(data_C05EB1)
    .addr .loword(data_C05EC1)
    .addr .loword(data_C05ED2)
    .addr .loword(data_C05EE3)
    .addr .loword(data_C05EF6)

Text_BattleMessages:
    .incbin "assets/event/battle_messages.bin", $0, $1A

data_C05E85:
    .incbin "assets/event/battle_messages.bin", $1A, $E

data_C05E93:
    .incbin "assets/event/battle_messages.bin", $28, $C

data_C05E9F:
    .incbin "assets/event/battle_messages.bin", $34, $12

data_C05EB1:
    .incbin "assets/event/battle_messages.bin", $46, $10

data_C05EC1:
    .incbin "assets/event/battle_messages.bin", $56, $11

data_C05ED2:
    .incbin "assets/event/battle_messages.bin", $67, $11

data_C05EE3:
    .incbin "assets/event/battle_messages.bin", $78, $13

data_C05EF6:
    .incbin "assets/event/battle_messages.bin", $8B, $E

data_C05F04:
    .incbin "assets/event/battle_messages.bin", $99, $F

data_C05F13:
    .incbin "assets/event/battle_messages.bin", $A8, $10

data_C05F23:
    .incbin "assets/event/battle_messages.bin", $B8, $D

data_C05F30:
    .incbin "assets/event/battle_messages.bin", $C5, $F

data_C05F3F:
    .incbin "assets/event/battle_messages.bin", $D4, $B

data_C05F4A:
    .incbin "assets/event/battle_messages.bin", $DF, $D

data_C05F57:
    .incbin "assets/event/battle_messages.bin", $EC, $E

data_C05F65:
    .incbin "assets/event/battle_messages.bin", $FA, $F

data_C05F74:
    .incbin "assets/event/battle_messages.bin", $109, $C

data_C05F80:
    .incbin "assets/event/battle_messages.bin", $115, $E

data_C05F8E:
    .incbin "assets/event/battle_messages.bin", $123, $D

data_C05F9B:
    .incbin "assets/event/battle_messages.bin", $130, $C

data_C05FA7:
    .incbin "assets/event/battle_messages.bin", $13C, $F

data_C05FB6:
    .incbin "assets/event/battle_messages.bin", $14B, $D

data_C05FC3:
    .incbin "assets/event/battle_messages.bin", $158, $F

data_C05FD2:
    .incbin "assets/event/battle_messages.bin", $167, $C

data_C05FDE:
    .incbin "assets/event/battle_messages.bin", $173, $A

data_C05FE8:
    .incbin "assets/event/battle_messages.bin", $17D, $B

data_C05FF3:
    .incbin "assets/event/battle_messages.bin", $188, $B

data_C05FFE:
    .incbin "assets/event/battle_messages.bin", $193, $A

data_C06008:
    .incbin "assets/event/battle_messages.bin", $19D, $D

data_C06015:
    .incbin "assets/event/battle_messages.bin", $1AA, $A

data_C0601F:
    .incbin "assets/event/battle_messages.bin", $1B4, $C

data_C0602B:
    .incbin "assets/event/battle_messages.bin", $1C0, $D

data_C06038:
    .incbin "assets/event/battle_messages.bin", $1CD, $E

data_C06046:
    .incbin "assets/event/battle_messages.bin", $1DB, $C

data_C06052:
    .incbin "assets/event/battle_messages.bin", $1E7, $D

data_C0605F:
    .incbin "assets/event/battle_messages.bin", $1F4, $B

data_C0606A:
    .incbin "assets/event/battle_messages.bin", $1FF, $B

data_C06075:
    .incbin "assets/event/battle_messages.bin", $20A, $D

data_C06082:
    .incbin "assets/event/battle_messages.bin", $217, $D

data_C0608F:
    .incbin "assets/event/battle_messages.bin", $224, $D

data_C0609C:
    .incbin "assets/event/battle_messages.bin", $231, $D

data_C060A9:
    .incbin "assets/event/battle_messages.bin", $23E, $C

data_C060B5:
    .incbin "assets/event/battle_messages.bin", $24A, $10

data_C060C5:
    .incbin "assets/event/battle_messages.bin", $25A, $8

data_C060CD:
    .incbin "assets/event/battle_messages.bin", $262, $1

data_C060CE:
    .incbin "assets/event/battle_messages.bin", $263, $C

data_C060DA:
    .incbin "assets/event/battle_messages.bin", $26F, $8

data_C060E2:
    .incbin "assets/event/battle_messages.bin", $277, $7

data_C060E9:
    .incbin "assets/event/battle_messages.bin", $27E, $6

data_C060EF:
    .incbin "assets/event/battle_messages.bin", $284, $4

data_C060F3:
    .incbin "assets/event/battle_messages.bin", $288, $6

data_C060F9:
    .incbin "assets/event/battle_messages.bin", $28E, $5

data_C060FE:
    .incbin "assets/event/battle_messages.bin", $293, $6

data_C06104:
    .incbin "assets/event/battle_messages.bin", $299, $A

data_C0610E:
    .incbin "assets/event/battle_messages.bin", $2A3, $8

data_C06116:
    .incbin "assets/event/battle_messages.bin", $2AB, $1

data_C06117:
    .incbin "assets/event/battle_messages.bin", $2AC, $1

data_C06118:
    .incbin "assets/event/battle_messages.bin", $2AD, $C

data_C06124:
    .incbin "assets/event/battle_messages.bin", $2B9, $D

data_C06131:
    .incbin "assets/event/battle_messages.bin", $2C6, $10

data_C06141:
    .incbin "assets/event/battle_messages.bin", $2D6, $D

data_C0614E:
    .incbin "assets/event/battle_messages.bin", $2E3, $E

data_C0615C:
    .incbin "assets/event/battle_messages.bin", $2F1, $D

data_C06169:
    .incbin "assets/event/battle_messages.bin", $2FE, $F

data_C06178:
    .incbin "assets/event/battle_messages.bin", $30D, $D

data_C06185:
    .incbin "assets/event/battle_messages.bin", $31A, $D

data_C06192:
    .incbin "assets/event/battle_messages.bin", $327, $10

data_C061A2:
    .incbin "assets/event/battle_messages.bin", $337, $C

data_C061AE:
    .incbin "assets/event/battle_messages.bin", $343, $D

data_C061BB:
    .incbin "assets/event/battle_messages.bin", $350, $D

data_C061C8:
    .incbin "assets/event/battle_messages.bin", $35D, $12

data_C061DA:
    .incbin "assets/event/battle_messages.bin", $36F, $E

data_C061E8:
    .incbin "assets/event/battle_messages.bin", $37D, $10

data_C061F8:
    .incbin "assets/event/battle_messages.bin", $38D, $F

data_C06207:
    .incbin "assets/event/battle_messages.bin", $39C, $12

data_C06219:
    .incbin "assets/event/battle_messages.bin", $3AE, $E

data_C06227:
    .incbin "assets/event/battle_messages.bin", $3BC, $F

data_C06236:
    .incbin "assets/event/battle_messages.bin", $3CB, $D

data_C06243:
    .incbin "assets/event/battle_messages.bin", $3D8, $DE

data_C06321:
    .incbin "assets/event/battle_messages.bin", $4B6, $D

data_C0632E:
    .incbin "assets/event/battle_messages.bin", $4C3, $A

data_C06338:
    .incbin "assets/event/battle_messages.bin", $4CD, $D

data_C06345:
    .incbin "assets/event/battle_messages.bin", $4DA, $10

data_C06355:
    .incbin "assets/event/battle_messages.bin", $4EA, $6

data_C0635B:
    .incbin "assets/event/battle_messages.bin", $4F0, $C

data_C06367:
    .incbin "assets/event/battle_messages.bin", $4FC, $B

data_C06372:
    .incbin "assets/event/battle_messages.bin", $507, $B

BattleMsg_OpenWindowCode:
    .incbin "rom/C0637D.bin", $0, $2

BattleMsg_CloseWindowCode:
    .incbin "rom/C0637D.bin", $2, $81
