; combat/battle_messages.s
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

; Per-frame update of the battle message queue: first runs Jump_Dialogue_UpdateSingleLine
; (dialogueUpdating = 1) and ticks Random_Next; nothing more while combatEvents bit 7 or a
; dialogue request (bit 0) is pending. When battleMsgDelay runs out: an empty head record
; closes the window (if open); otherwise the window is opened first, then the head record is
; shown (30 bytes copied to battleMessageText, textStreamPtr set to it) and
; battleMsgDelay = duration * ~(battleMsgCount * 8) / 256. A record with duration bit 7 gets
; duration $60 and, unless it is the first of the window, its text is blanked when its status
; (+$12) is no longer on its actor (+$10). RTL (jump-table slot; caller Field_RunDialogueFrame).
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
    bmi @exit
    lda a:dialogueRequests
    bit #DIALOGUE_REQ_STREAM
    beq @checkDelay
    jmp @waitWindow
@checkDelay:
    lda z:<battleMsgDelay
    beq @showNext
    dec z:<battleMsgDelay
@exit:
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
    bne @checkWindow
    jmp @queueEmpty
@checkWindow:
    lda a:dialogueRequestLog
    bit #DIALOGUE_REQ_WINDOW
    bne @advance
    jsr BattleMsg_OpenWindow
@waitWindow:
    plp
    plb
    pld
    rtl
@advance:
    inc z:<battleMsgHead
    lda z:<battleMsgHead
    cmp #$0C
    bne @checkStatusMessage
    stz z:<battleMsgHead
@checkStatusMessage:
    lda a:.loword(battleMessages),y
    bpl @copyText
    lda #$60
    sta a:.loword(battleMessages),y
    lda z:<battleMsgShown
    beq @copyText
    rep #$20
    .a16
    lda a:.loword(battleMessages+16),y
    tax
    lda a:.loword(battleMessages+18),y
    bit a:.loword(actors+Actor::status),x
    sep #$20
    .a8
    bne @copyText
    lda #$00
    sta a:.loword(battleMessages+1),y
@copyText:
    inc z:<battleMsgShown
    sep #$20
    lda #$7E
    sta a:textStreamPtr+2
    ldx #.loword(battleMessageText)
    stx a:textStreamPtr
    phy
    lda #$1E
    sta z:<buBytesLeft
@copyByte:
    lda a:.loword(battleMessages+1),y
    sta a:$0000,x
    iny
    inx
    dec z:<buBytesLeft
    bne @copyByte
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
    bit #DIALOGUE_REQ_WINDOW
    beq @closed
    jsr BattleMsg_CloseWindow
@closed:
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

; Queues "<A> GP inside" at the head of the queue; A is 8-bit (0-255), shown through
; BattleMsg_PutNumber16 with a zero high byte.
BattleMsg_QueueGoldInside:
    pha
    jsr BattleMsg_NewAtHead
    pla
    sta z:<numberWork
    stz z:<(numberWork+1)
    jsr BattleMsg_PutNumber16
    .i16
    ldx #.loword(Text_BattleMessages+$429)
    jsr BattleMsg_PutString
    rtl

; Queues "<item imItem>!" (control byte $55 + item).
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

; Queues "<item imItem> won't fit" (control byte $55 + item).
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

; Queues "<name>'s <buff> up/down" for each bit of Y (BUFF_* bits), bit 7 first, each with its
; duration halved; the name is subjectActor's. X = actor, used only to skip non-combat objects
; (baseType >= $83).
BattleMsg_QueueBuffChanges:
    lda a:.loword(actors+Actor::baseType),x
    .a8
    cmp #AI_TYPE_FIRST_NONCOMBAT
    bcc @queueBuffs
    rtl
@queueBuffs:
    sty z:<bcChangedBuffs
    lda #$07
    sta z:<bcBuffIndex
    stz z:<(bcBuffIndex+1)
@nextBit:
    clc
    rol z:<bcChangedBuffs
    bcs @queueBuff
@next:
    dec z:<bcBuffIndex
    bpl @nextBit
    rtl
@queueBuff:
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
    bra @next

; Queues "Repelled the magic" at the head (marker byte 1 at record +$1D) unless a record with that
; marker and a nonzero duration is already waiting among records 0-10 (record 11 is not checked).
BattleMsg_QueueMagicRepelled:
    .i16
    ldx #$FFE2
    .a8
    lda #$0B
    sta z:<mrRecordsLeft
@nextRecord:
    rep #$20
    .a16
    txa
    clc
    adc #$001E
    tax
    sep #$20
    .a8
    lda a:.loword(battleMessages),x
    beq @skipRecord
    lda a:.loword(battleMessages+29),x
    cmp #$01
    bne @skipRecord
    rtl
@skipRecord:
    dec z:<mrRecordsLeft
    bne @nextRecord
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
    cmp #AI_TYPE_FIRST_NONCOMBAT
    bcc @queueAnalysis
    rtl
@queueAnalysis:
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
    bmi @weaknesses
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
@weaknesses:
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
@nextBit:
    lda z:<anBitMask
    bit z:<anWeakBits
    bne @queueWeakness
@next:
    dec z:<anNumber
    lsr z:<anBitMask
    bne @nextBit
    ply
    plx
    rtl
@queueWeakness:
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
    bra @next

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
    cmp #AI_TYPE_FIRST_NONCOMBAT
    bcc @queueStatus
    rtl
@queueStatus:
    phx
    phy
    .i16
    ldy #.loword(BattleMsg_StatusTexts)
    sty z:<scTextPtr
    ldy z:<newStatus
    sty z:<scChangedBits
    sep #$20
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @scanBits
    lda z:<(scChangedBits+1)
    and #$7F
    sta z:<(scChangedBits+1)
@scanBits:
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
@nextBit:
    lda z:<scBitMask
    bit z:<scChangedBits
    bne @queueStatusMessage
@next:
    dec z:<scBitIndex
    lsr z:<scBitMask
    bne @nextBit
    ply
    plx
    sep #$20
    .a8
    rtl
@queueStatusMessage:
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
    bra @next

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

; Queues "<name> reaches Lv<level + 1>." for actor X; falls through into BattleMsg_PutLevelNumber.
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

; Appends the number A and the full stop to the record being written (Y). Out: X = luActor.
BattleMsg_PutLevelNumber:
    jsr BattleMsg_PutNumber8
    .i16
    ldx #.loword(Text_BattleMessages+$3F8)
    jsr BattleMsg_PutString
    ldx z:<luActor
    rts

; Queues "<name>'s Weapon Skill up!" and "<weapon type> Lv<weaponLevel>" for character X; ends by
; jumping to BattleMsg_PutLevelNumber.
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

; Queues Lunar Magic outcome message A (BattleMsg_EffectTexts) at the head of the queue. A's high
; byte must be 0 (the index is taken with a 16-bit TAX). Far.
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

; Queues monster attack name A (BattleMsg_AttackNameTexts) at the head of the queue. A is taken
; as 16 bits (REP #$30 before the ASL): the caller's high byte of A must be 0.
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

; Starts the window: textStreamPtr = BattleMsg_OpenWindowCode (bank C0); battleMsgShown = 0.
BattleMsg_OpenWindow:
    .i16
    ldy #.loword(BattleMsg_OpenWindowCode)
    sty a:textStreamPtr
    .a8
    lda #$C0
    sta a:textStreamPtr+2
    stz z:<battleMsgShown
    rts

; Closes the window: textStreamPtr = BattleMsg_CloseWindowCode (bank C0); battleMsgCount = 0.
BattleMsg_CloseWindow:
    .i16
    ldy #.loword(BattleMsg_CloseWindowCode)
    sty a:textStreamPtr
    .a8
    lda #$C0
    sta a:textStreamPtr+2
    stz z:<battleMsgCount
    rts

; Appends the name code of actor X at battleMessages + Y: $57 followed by baseType - $80 for a
; character, $54 followed by baseType otherwise. Out: Y += 2.
BattleMsg_PutActorName:
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @character
    .a8
    lda #$54
    sta a:.loword(battleMessages),y
    iny
    lda a:.loword(actors+Actor::baseType),x
    sta a:.loword(battleMessages),y
    iny
    rts
@character:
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
    lda f:^Text_BattleMessages << 16,x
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
@countTens:
    sec
    .a8
    sbc #$0A
    bmi @restoreRemainder
    inc z:<pn8Tens
    bra @countTens
@restoreRemainder:
    clc
    adc #$0A
@countOnes:
    dec a
    bmi @putTens
    inc z:<pn8Ones
    bra @countOnes
@putTens:
    lda z:<pn8Tens
    clc
    adc #$B5
    cmp #$B5
    beq @putOnes
    sta z:<pn8Tens
    lda z:<pn8Tens
    sta a:.loword(battleMessages),y
    iny
@putOnes:
    lda z:<pn8Ones
    clc
    adc #$B5
    sta a:.loword(battleMessages),y
    iny
    rts

; Appends pnValue (16-bit) in decimal (up to 5 digits from BattleMsg_PowersOfTen, $B5 = '0'),
; without leading zeros, at battleMessages + Y. X preserved; Y advanced.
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
@nextPower:
    lda [<pnPowersPtr],y
    sta z:<pnPowerOfTen
    lda #$00B5
    sta z:<pnDigits,x
    lda z:<pnValue
@countDigit:
    sec
    sbc z:<pnPowerOfTen
    bmi @storeRemainder
    inc z:<pnDigits,x
    bra @countDigit
@storeRemainder:
    clc
    adc z:<pnPowerOfTen
    sta z:<pnValue
    iny
    iny
    inx
    dec z:<pnDigitsLeft
    bne @nextPower
    sep #$20
    .a8
    lda #$04
    sta z:<pnTilesLeft
    ldx #$0000
@skipZero:
    lda z:<pnDigits,x
    cmp #$B5
    bne @putDigits
    inx
    dec z:<pnTilesLeft
    bne @skipZero
@putDigits:
    inc z:<pnTilesLeft
    ply
@putDigit:
    lda z:<pnDigits,x
    sta a:.loword(battleMessages),y
    iny
    inx
    dec z:<pnTilesLeft
    bne @putDigit
    plx
    rts

BattleMsg_PowersOfTen:
    .word $2710, $03E8, $0064, $000A, $0001

; Starts a new record at battleMsgTail: clears it, duration $60, Out: Y = record offset + 1 (its
; text); battleMsgCount + 1, tail advanced (mod 12). A full queue is not handled: the Y = $0186
; load for count 12 is overwritten at once.
BattleMsg_NewAtTail:
    lda z:<battleMsgCount
    .a8
    cmp #$0C
    bne @newRecord
    .i16
    ldy #$0186
@newRecord:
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
    bne @done
    lda #$00
    sta z:<battleMsgTail
@done:
    rts

; Starts a new record in front of battleMsgHead (head - 1 mod 12, shown next): clears it,
; duration $60, Out: Y = record offset + 1; battleMsgCount + 1. No full-queue check.
BattleMsg_NewAtHead:
    lda z:<battleMsgHead
    dec a
    bpl @storeHead
    .a8
    lda #$0B
@storeHead:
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

; Zeroes the 30-byte record at battleMessages + Y. A 16-bit on entry; A = 0 on return, X and Y kept.
BattleMsg_ClearRecord:
    phx
    phy
    .i16
    ldx #$000F
    .a16
    lda #$0000
@clearWord:
    sta a:.loword(battleMessages),y
    iny
    iny
    dex
    bne @clearWord
    ply
    plx
    rts

; Clears 7E:FE00-FFFF (battleMessages, battleMessageText, triggerPositions ...), resets the
; battle message counters itself, then calls Jump_Dialogue_Reset; for the three characters it clears the
; pending changes and hits and the flinch, unconscious and transformed statuses ($F7EC mask);
; characters no controller drives, or under a $4160 status, get AI reaction 1. RTL; also the
; jump-table slot reached from Map_Load.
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
    ldx #.loword(battleMessages)
    lda #$0000
    ldy #$0100
@clearMessages:
    sta a:$0000,x
    inx
    inx
    dey
    bne @clearMessages
    lda #$0400
    sta z:<ctActor
@nextCharacter:
    ldx z:<ctActor
    rep #$20
    stz a:.loword(actors+Actor::pendingDamage),x
    stz a:.loword(actors+Actor::pendingHeal),x
    stz a:.loword(actors+Actor::pendingMpLoss),x
    lda a:.loword(actors+Actor::status),x
    and #$FFFF ^ (STATUS_FLINCH|STATUS_UNCONSCIOUS|STATUS_TRANSFORMED)
    sta a:.loword(actors+Actor::status),x
    sep #$20
    .a8
    stz a:.loword(actors+Actor::pendingHits),x
    lda a:.loword(actors+Actor::controllerMask),x
    beq @callReaction
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_ENGULFED
    sep #$20
    .a8
    bne @callReaction
    bra @next
@callReaction:
    lda #$01
    jsl Ai_CallReactionFar
@next:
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
    .incbin "assets/misc/battle_window_codes.bin", $2, $2

Unused_OldBattleStrings:
    .incbin "assets/misc/battle_window_codes.bin", $4, $7F
