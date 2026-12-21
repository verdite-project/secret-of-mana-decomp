; field/hud.s
; C1:E0D7-C1:E753  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Hud_RebuildFar, Hud_RebuildSynced, Hud_RedrawNumbers, AttackAnim_Choose
.export Hud_DrawIconSpritesFar, Hud_LoadIconTilesSyncedFar

; Far entry of Hud_Rebuild.
Hud_RebuildFar:
    jsr Hud_Rebuild
    rtl

; Rebuilds the HUD like Hud_Rebuild, but with DB = $00 and waiting for an NMI (Nmi_RequestAndWait)
; before clearing the tilemap and again before drawing the numbers. RTS.
Hud_RebuildSynced:
    jsr Hud_ResetRecords
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    jsr Nmi_RequestAndWait
    jsr Hud_ClearTilemap
    jsr Hud_DrawFrames
    jsr Nmi_RequestAndWait
    jsr Hud_DrawNumbers
    jsr Hud_LoadIconTiles
    plb
    rts

; Sets nmiRequest = 2 and waits until the NMI handler clears it.
Nmi_RequestAndWait:
    sep #$20
    .a8
    lda #NMI_REQUEST_WAIT
    sta z:nmiRequest
@wait:
    bit z:nmiRequest
    bne @wait
    rts

; Redraws the HUD: resets the records, clears the tilemap, draws frames and numbers, then tail-jumps to
; Hud_LoadIconTiles.
Hud_Rebuild:
    jsr Hud_ResetRecords
    jsr Hud_ClearTilemap
    jsr Hud_DrawFrames
    jsr Hud_DrawNumbers
    jmp Hud_LoadIconTiles

; Draws the HUD frames for the characters present (slotState non-zero and positive), only when
; eventFlags byte 0 is non-zero: one character is centred (frame at $5B2B, hudCharacters x byte $4D),
; two at $5B26 / $5B30 ($48 / $52), three at $5B21 / $5B2B / $5B35 ($43 / $4D / $57); the x byte goes to
; hudCharacters + 16 * character + 5. Each frame is Hud_DrawFrame with A = controllerMask,
; Y = $24 + 4 * character; falls through into Hud_DrawFrame for the last one.
Hud_DrawFrames:
    sep #$20
    .a8
    lda f:eventFlags
    bne @enabled
    rts
@enabled:
    rep #$10
    .i16
    lda f:actors+Actor::slotState
    bmi @char0Absent
    bne @char0Present
@char0Absent:
    lda f:actors+$200+Actor::slotState
    bmi @chars01Absent
    bne @char1NoChar0
@chars01Absent:
    lda f:actors+$400+Actor::slotState
    bmi @noneShown
    bne @onlyChar2
@noneShown:
    rts
@char0Present:
    lda f:actors+$200+Actor::slotState
    bmi @char0NoChar1
    bne @chars01
@char0NoChar1:
    lda f:actors+$400+Actor::slotState
    bmi @onlyChar0
    bne @chars02Only
    beq @onlyChar0
@chars01:
    lda f:actors+$400+Actor::slotState
    bmi @chars01Only
    beq @chars01Only
    brl @allThree
@char1NoChar0:
    lda f:actors+$400+Actor::slotState
    bmi @onlyChar1
    bne @chars12Only
    beq @onlyChar1
@onlyChar0:
    lda #$4D
    sta a:hudCharacters+5
    lda f:actors+Actor::controllerMask
    ldy #$0024
    bra @drawCentred
@onlyChar1:
    lda #$4D
    sta a:hudCharacters+21
    lda f:actors+1*.sizeof(Actor)+Actor::controllerMask
    ldy #$0028
    bra @drawCentred
@onlyChar2:
    lda #$4D
    sta a:hudCharacters+37
    lda f:actors+2*.sizeof(Actor)+Actor::controllerMask
    ldy #$002C
@drawCentred:
    ldx #$5B2B
    brl Hud_DrawFrame
@chars01Only:
    lda #$48
    sta a:hudCharacters+5
    lda #$52
    sta a:hudCharacters+21
    lda f:actors+Actor::controllerMask
    ldx #$5B26
    ldy #$0024
    jsr Hud_DrawFrame
    lda f:actors+1*.sizeof(Actor)+Actor::controllerMask
    ldx #$5B30
    ldy #$0028
    bra Hud_DrawFrame
@chars02Only:
    lda #$48
    sta a:hudCharacters+5
    lda #$52
    sta a:hudCharacters+37
    lda f:actors+Actor::controllerMask
    ldx #$5B26
    ldy #$0024
    jsr Hud_DrawFrame
    lda f:actors+2*.sizeof(Actor)+Actor::controllerMask
    ldx #$5B30
    ldy #$002C
    bra Hud_DrawFrame
@chars12Only:
    lda #$48
    sta a:hudCharacters+21
    lda #$52
    sta a:hudCharacters+37
    lda f:actors+1*.sizeof(Actor)+Actor::controllerMask
    ldx #$5B26
    ldy #$0028
    jsr Hud_DrawFrame
    lda f:actors+2*.sizeof(Actor)+Actor::controllerMask
    ldx #$5B30
    ldy #$002C
    bra Hud_DrawFrame
@allThree:
    lda #$43
    sta a:hudCharacters+5
    lda #$4D
    sta a:hudCharacters+21
    lda #$57
    sta a:hudCharacters+37
    lda f:actors+Actor::controllerMask
    ldx #$5B21
    ldy #$0024
    jsr Hud_DrawFrame
    lda f:actors+1*.sizeof(Actor)+Actor::controllerMask
    ldx #$5B2B
    ldy #$0028
    jsr Hud_DrawFrame
    lda f:actors+2*.sizeof(Actor)+Actor::controllerMask
    ldx #$5B35
    ldy #$002C

; Draws one character's HUD frame: three rows of 10 tiles from Hud_FrameRows at VRAM X, X+$20, X+$40,
; then the controller tile at X+1 (A = controllerMask: 0 -> $16, bit 0 -> $21, bit 1 -> $22, else $23) and
; 5 attribute bytes at X+$24 (Y's low byte, or $24 when mapHeaderFlags bit 7 or 6).
; In: X = VRAM word address of the frame, A (8-bit) = controllerMask, Y = attribute byte. RTS.
Hud_DrawFrame:
    pha
    stx z:hudFrameVram
    stx a:VMADDL
    .a8
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    rep #$20
    .a16
    .i16
    ldx #$0000
@row0Loop:
    lda f:Hud_FrameRows,x
    sta a:VMDATAL
    inx
    inx
    cpx #$0014
    bcc @row0Loop
    lda z:hudFrameVram
    clc
    adc #$0020
    sta a:VMADDL
@row1Loop:
    lda f:Hud_FrameRows,x
    sta a:VMDATAL
    inx
    inx
    cpx #$0028
    bcc @row1Loop
    lda z:hudFrameVram
    clc
    adc #$0040
    sta a:VMADDL
@row2Loop:
    lda f:Hud_FrameRows,x
    sta a:VMDATAL
    inx
    inx
    cpx #$003C
    bcc @row2Loop
    sep #$20
    .a8
    ldx z:hudFrameVram
    inx
    stx a:VMADDL
    pla
    beq @noPadTile
    lsr a
    bcs @bit0Tile
    lsr a
    bcs @bit1Tile
    lda #$23
    bra @storePadTile
@bit0Tile:
    lda #$21
    bra @storePadTile
@bit1Tile:
    lda #$22
    bra @storePadTile
@noPadTile:
    lda #$16
@storePadTile:
    sta a:VMDATAL
    rep #$20
    .a16
    lda z:hudFrameVram
    clc
    adc #$0024
    sta a:VMADDL
    tya
    sep #$20
    .a8
    bit z:mapHeaderFlags
    bmi @fixedAttr
    bvc @storeAttr
@fixedAttr:
    lda #$24
@storeAttr:
    sta a:VMDATAH
    sta a:VMDATAH
    sta a:VMDATAH
    sta a:VMDATAH
    sta a:VMDATAH
    rts

; No caller found (tier 2): meant to run Hud_ClearTilemap once for each present character that no controller
; drives (X = actor, which Hud_ClearTilemap ignores); but the loop adds .sizeof(Actor) to A and never
; stores it in X (no tax), so it would test character 0 for ever.
Unused_Hud_ClearForAiAllies:
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$7E
    pha
    plb
    ldx #$0000
@nextCharacter:
    lda a:.loword(actors+Actor::slotState),x
    beq @skipCharacter
    bmi @skipCharacter
    lda a:.loword(actors+Actor::controllerMask),x
    bne @skipCharacter
    jsr Hud_ClearTilemap
@skipCharacter:
    rep #$20
    .a16
    txa
    clc
    adc #.sizeof(Actor)
    cmp #$0600
    bcc @nextCharacter
    plb
    rts

; Clears the HUD tilemap ($60 words at VRAM $5B20).
Hud_ClearTilemap:
    sep #$20
    .a8
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    rep #$30
    .a16
    .i16
    lda #$5B20
    sta a:VMADDL
    ldy #$0060
@clearLoop:
    stz a:VMDATAL
    dey
    bne @clearLoop
    rts

; Clears hudCharacters (3 records of 16 bytes), then sets bytes 6 and 7 of each record to $17 and $28.
; Returns with 8-bit A and index. RTS.
Hud_ResetRecords:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$2E
    lda #$0000
@clearLoop:
    sta a:hudCharacters,x
    dex
    bpl @clearLoop
    sep #$20
    .a8
    lda #$17
    sta a:hudCharacters+6
    sta a:hudCharacters+22
    sta a:hudCharacters+38
    lda #$28
    sta a:hudCharacters+7
    sta a:hudCharacters+23
    sta a:hudCharacters+39
    rts

; Redraws the HUD numbers (Hud_DrawNumbers after one Nmi_RequestAndWait) with DB = $00. Reached far
; through Actor_RunCombatUpdate (combat event code 3); also called by Effect_StartNumberPopup and Event_OpRedrawHud. RTS.
Hud_RedrawNumbers:
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    jsr Nmi_RequestAndWait
    jsr Hud_DrawNumbers
    plb
    rts

; Far entry of Hud_DrawNumbers (no caller found).
Hud_DrawNumbersFar:
    jsr Hud_DrawNumbers
    rtl

; Draws hp/hpMax (Hud_DrawHpPair) for each character whose HUD x byte (hudCharacters + 16 * n + 5) is
; non-zero; VMAIN = 0 (step on low byte). Does nothing while eventFlags byte 0 is zero. RTS.
Hud_DrawNumbers:
    sep #$20
    .a8
    lda f:eventFlags
    bne @enabled
    rts
@enabled:
    rep #$10
    .i16
    stz a:VMAIN
    lda a:hudCharacters+5
    beq @testChar1
    ldx #$0000
    jsr Hud_DrawHpPair
@testChar1:
    lda a:hudCharacters+21
    beq @testChar2
    ldx #$0200
    jsr Hud_DrawHpPair
@testChar2:
    lda a:hudCharacters+37
    beq @done
    ldx #$0400
    jsr Hud_DrawHpPair
@done:
    rts

; Draws "hp/hpMax" for one character: hp right-aligned, the "/" tile ($12), then hpMax left-aligned
; (falls through into Hud_DrawNumber). In: X = actor, A (low byte) = HUD x byte; the VRAM address is
; $5B00 + that byte - $20.
Hud_DrawHpPair:
    rep #$20
    .a16
    stz z:hudLeftAlign
    and #$00FF
    ora #$5B00
    sec
    sbc #$0020
    sta a:VMADDL
    lda f:actors+Actor::hp,x
    jsr Hud_DrawNumber
    .a8
    lda #$12
    sta a:VMDATAL
    dec z:hudLeftAlign
    stz z:hudBlanksSkipped
    rep #$20
    .a16
    lda f:actors+Actor::hpMax,x

; Draws a decimal number (3 digits; tiles digit + 8, blank $13) at the current VRAM address. Leading zeros
; are blanks; with hudLeftAlign bit 7 they are skipped and written after the number instead.
; In: A (16-bit) = value. RTS.
Hud_DrawNumber:
    tay
    sep #$20
    .a8
    jsr Math_DivideBy10
    sta z:hudDigitOnes
    stz z:hudDigitShown
    ldy a:RDDIVL
    jsr Math_DivideBy10
    sta z:hudDigitTens
    lda a:RDDIVL
    bne @drawHundreds
    bit z:hudLeftAlign
    bpl @padHundreds
    inc z:hudBlanksSkipped
    bra @tens
@padHundreds:
    lda #$13
    sta a:VMDATAL
    bra @tens
@drawHundreds:
    clc
    adc #$08
    sta a:VMDATAL
    dec z:hudDigitShown
@tens:
    lda z:hudDigitTens
    bne @drawTens
    bit z:hudDigitShown
    bmi @drawTens
    bit z:hudLeftAlign
    bpl @padTens
    inc z:hudBlanksSkipped
    bra @ones
@padTens:
    lda #$13
    sta a:VMDATAL
    bra @ones
@drawTens:
    clc
    adc #$08
    sta a:VMDATAL
    dec z:hudDigitShown
@ones:
    lda z:hudDigitOnes
    clc
    adc #$08
    sta a:VMDATAL
    bit z:hudLeftAlign
    bpl @done
    lda #$13
    dec z:hudBlanksSkipped
    bmi @done
    sta a:VMDATAL
    dec z:hudBlanksSkipped
    bmi @done
    sta a:VMDATAL
@done:
    rts

; Divides Y by 10 with the hardware divider. In: Y = dividend. Out: A = remainder (RDMPYL),
; RDDIVL = quotient. 8-bit A. RTS.
Math_DivideBy10:
    sty a:WRDIVL
    .a8
    lda #$0A
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDMPYL
    rts

; Chooses the animation of an attack: AttackAnim_GetTargetRange gives the target and a
; distance band (0-3); index = band * 144 + attackLevel * 16 + status kind (bit 0 / 1 / 4 of the
; target's status -> 1 / 2 / 3) * 4 + (target combatFlags & 2) + frameCounter bit 0 (status and combatFlags
; only for a live target). Characters: AttackAnim_CharChoice then AttackAnim_ByWeaponType (attackWeaponKind * 40);
; monsters: AttackAnim_MonsterChoice (+$10 while weaponType bit 7) then AttackAnim_ByMonsterType (typeId * 32).
; In: X = attacker, carry as for AttackAnim_GetTargetRange. Out: A = animId, X preserved; the target actor
; is stored in the attacker's animReturnPos. DB = $7E inside. RTL. (format: animation-scripts.md)
AttackAnim_Choose:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    jsr AttackAnim_GetTargetRange
    sta f:WRMPYA
    lda #$90
    sta f:WRMPYB
    lda a:.loword(actors+Actor::attackLevel),x
    asl a
    asl a
    asl a
    asl a
    sta z:attackAnimKey
    stz z:attackAnimKey+1
    lda a:.loword(actors+Actor::slotState),y
    beq @addFrameBit
    bmi @addFrameBit
    lda a:.loword(actors+Actor::status),y
    bit #$01
    beq @testStatus2
    lda #$01
    bra @addStatusKind
@testStatus2:
    bit #$02
    beq @testStatus10
    lda #$02
    bra @addStatusKind
@testStatus10:
    bit #$10
    beq @addCombatFlag
    lda #$03
@addStatusKind:
    asl a
    asl a
    ora z:attackAnimKey
    sta z:attackAnimKey
@addCombatFlag:
    lda a:.loword(actors+Actor::combatFlags),y
    and #$02
    ora z:attackAnimKey
    sta z:attackAnimKey
@addFrameBit:
    lda z:frameCounter
    and #$01
    ora z:attackAnimKey
    sta z:attackAnimKey
    rep #$20
    .a16
    tya
    sta a:.loword(actors+Actor::animReturnPos),x
    lda f:RDMPYL
    clc
    adc z:attackAnimKey
    txy
    tax
    sep #$20
    .a8
    .i16
    cpy #3*.sizeof(Actor)
    bcc @character
    lda a:.loword(actors+Actor::typeId),y
    sta f:WRMPYA
    lda #$20
    sta f:WRMPYB
    lda a:.loword(actors+Actor::weaponType),y
    asl a
    lda f:AttackAnim_MonsterChoice,x
    rep #$20
    .a16
    and #$00FF
    bcc @addTypeBase
    clc
    adc #$0010
@addTypeBase:
    adc f:RDMPYL
    tax
    sep #$20
    .a8
    lda f:AttackAnim_ByMonsterType,x
    bra @done
@character:
    lda a:.loword(actors+Actor::attackWeaponKind),y
    sta f:WRMPYA
    lda #$28
    sta f:WRMPYB
    lda f:AttackAnim_CharChoice,x
    rep #$20
    .a16
    and #$00FF
    clc
    adc f:RDMPYL
    tax
    sep #$20
    .a8
    lda f:AttackAnim_ByWeaponType,x
@done:
    tyx
    plb
    rtl

; Finds the target of an attack and its distance band. Carry set: the target is the slot in aiTargetA's
; low nibble (* $200). Carry clear: the nearest present slot of the opposing three (objects 3-5 for a
; character, characters 0-2 for a monster; the second and third are skipped in objectSetupMode).
; Distance = the larger of the two distance bytes the monster keeps per character (charOffsets +0/+3/+6 of
; the monster, by character). In the carry-clear monster branch the bytes for characters 1 and 2 are read
; at X + $200 / X + $400 (the records of the next two slots, not the monster's), and in both carry-clear
; branches A still holds the first or second candidate's distance when the third one wins.
; In: X = attacker, carry. Out: Y = target actor, A = distance / 16, capped at 3. RTS.
AttackAnim_GetTargetRange:
    bcc @nearest
    lda a:.loword(actors+Actor::aiTargetA),x
    rep #$20
    .a16
    xba
    and #$0F00
    asl a
    tay
    .i16
    cpx #3*.sizeof(Actor)
    bcs @attackerMonster
    cpx #$0000
    bne @attackerNotChar0
    lda a:.loword(actors+Actor::charOffsets),y
    bra @pickLarger
@attackerNotChar0:
    cpx #$0200
    bne @attackerChar2
    lda a:.loword(actors+Actor::charOffsets+3),y
    bra @pickLarger
@attackerChar2:
    lda a:.loword(actors+Actor::charOffsets+6),y
    bra @pickLarger
@attackerMonster:
    cpy #$0000
    bne @targetNotChar0
    lda a:.loword(actors+Actor::charOffsets),x
    bra @pickLarger
@targetNotChar0:
    cpy #$0200
    bne @targetIsChar2
    lda a:.loword(actors+Actor::charOffsets+3),x
    bra @pickLarger
@targetIsChar2:
    lda a:.loword(actors+Actor::charOffsets+6),x
@pickLarger:
    sep #$20
    .a8
    sta z:targetDistances
    xba
    cmp z:targetDistances
    bcs @haveDistance
    xba
@haveDistance:
    brl @toBand
@nearest:
    cpx #3*.sizeof(Actor)
    bcc @characterAttacker
    ; Never runs: carry is clear only for a character attacker (Actor_StartSwing from Character_StartSwing or behind cpx #$600 in Ai_RunAndApplyAction, Actor_StartAttack from Character_ReleaseCharge), so X < $600 here.
    brl @monsterNearest
@characterAttacker:
    ldy #$0050
    cpx #$0000
    beq @haveDistanceField
    ldy #$0053
    cpx #$0200
    beq @haveDistanceField
    ldy #$0056
@haveDistanceField:
    lda #$FD
    sta z:targetDistances
    lda a:.loword(actors+$600+Actor::slotState)
    beq @testObject4
    bmi @testObject4
    lda a:.loword(actors+$600),y
    cmp a:.loword(actors+$601),y
    bcs @storeObject3
    lda a:.loword(actors+$601),y
@storeObject3:
    sta z:targetDistances
@testObject4:
    lda #$FE
    sta z:targetDistances+1
    bit z:objectSetupMode
    bmi @testObject5
    lda a:.loword(actors+$800+Actor::slotState)
    beq @testObject5
    bmi @testObject5
    lda a:.loword(actors+$800),y
    cmp a:.loword(actors+$801),y
    bcs @storeObject4
    lda a:.loword(actors+$801),y
@storeObject4:
    sta z:targetDistances+1
@testObject5:
    lda #$FF
    sta z:targetDistances+2
    bit z:objectSetupMode
    bmi @pickNearestObject
    lda a:.loword(actors+$A00+Actor::slotState)
    beq @pickNearestObject
    bmi @pickNearestObject
    lda a:.loword(actors+$A00),y
    cmp a:.loword(actors+$A01),y
    bcs @storeObject5
    lda a:.loword(actors+$A01),y
@storeObject5:
    sta z:targetDistances+2
@pickNearestObject:
    lda z:targetDistances
    cmp z:targetDistances+1
    bcc @object3Nearer
    lda z:targetDistances+1
    cmp z:targetDistances+2
    bcs @nearestObject5
    ldy #$0800
    bra @toBand
@object3Nearer:
    cmp z:targetDistances+2
    bcc @nearestObject3
@nearestObject5:
    ldy #$0A00
    bra @toBand
@nearestObject3:
    ldy #$0600
    bra @toBand
@monsterNearest:
    ; Never runs: the nearest-target search for a monster attacker; carry is clear only for a character attacker (see C1:E520).
    lda #$FD
    sta z:targetDistances
    lda a:.loword(actors+Actor::slotState)
    beq @testChar1
    bmi @testChar1
    lda a:.loword(actors+Actor::charOffsets),x
    cmp a:.loword(actors+Actor::charOffsets+1),x
    bcs @storeChar0
    lda a:.loword(actors+Actor::charOffsets+1),x
@storeChar0:
    sta z:targetDistances
@testChar1:
    lda #$FE
    sta z:targetDistances+1
    bit z:objectSetupMode
    bmi @testChar2
    lda a:.loword(actors+$200+Actor::slotState)
    beq @testChar2
    bmi @testChar2
    lda a:.loword(actors+$200+Actor::charOffsets+3),x
    cmp a:.loword(actors+$200+Actor::charOffsets+4),x
    bcs @storeChar1
    lda a:.loword(actors+$200+Actor::charOffsets+4),x
@storeChar1:
    sta z:targetDistances+1
@testChar2:
    lda #$FF
    sta z:targetDistances+2
    bit z:objectSetupMode
    bmi @pickNearestChar
    lda a:.loword(actors+$400+Actor::slotState)
    beq @pickNearestChar
    bmi @pickNearestChar
    lda a:.loword(actors+$400+Actor::charOffsets+6),x
    cmp a:.loword(actors+$400+Actor::charOffsets+7),x
    bcs @storeChar2
    lda a:.loword(actors+$400+Actor::charOffsets+7),x
@storeChar2:
    sta z:targetDistances+2
@pickNearestChar:
    lda z:targetDistances
    cmp z:targetDistances+1
    bcc @char0Nearer
    lda z:targetDistances+1
    cmp z:targetDistances+2
    bcs @nearestChar2
    ldy #$0200
    bra @toBand
@char0Nearer:
    cmp z:targetDistances+2
    bcc @nearestChar0
@nearestChar2:
    ldy #$0400
    bra @toBand
@nearestChar0:
    ldy #$0000
@toBand:
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$04
    bcc @done
    lda #$03
@done:
    rts

; Far entry of Hud_DrawIconSprites.
Hud_DrawIconSpritesFar:
    jsr Hud_DrawIconSprites
    rtl

; Adds the HUD icon sprites of the characters shown (hudCharacters x byte non-zero) to oamBuffer:
; Hud_AddIconSprite with that x byte, the character's framePieces+3 byte and tile $1E8 / $1EA / $1EC.
; Skipped while eventFlags byte 0 is zero, bg3SceneState is non-zero or mapChangeFlags = 3. RTS.
Hud_DrawIconSprites:
    sep #$20
    .a8
    lda f:eventFlags
    bne @enabled
    rts
@enabled:
    rep #$10
    .i16
    lda z:bg3SceneState
    beq @noScene
@return:
    rts
@noScene:
    lda z:mapChangeFlags
    cmp #MAP_CHANGE_BG3_SCENE
    beq @return
    lda a:hudCharacters+5
    beq @testChar1
    xba
    ldy #$01E8
    lda f:actors+Actor::framePieces+3
    jsr Hud_AddIconSprite
@testChar1:
    lda a:hudCharacters+21
    beq @testChar2
    xba
    ldy #$01EA
    lda f:actors+$200+Actor::framePieces+3
    jsr Hud_AddIconSprite
@testChar2:
    lda a:hudCharacters+37
    beq @done
    xba
    ldy #$01EC
    lda f:actors+$400+Actor::framePieces+3
    jsr Hud_AddIconSprite
@done:
    rts

; Adds one HUD icon sprite at oamIndex: x = ((HUD x byte & $1F) - 2) * 8, y = $C7, tile Y, priority 3,
; palette from bits 1-3 of the framePieces+3 byte; oamIndex += 4 and oamHighBit / oamHighIndex step to the
; next sprite (the high table itself is not written here).
; In: A low = framePieces+3 byte, B (high) = HUD x byte, Y = tile number. RTS.
Hud_AddIconSprite:
    xba
    .a8
    and #$1F
    dec a
    dec a
    asl a
    asl a
    asl a
    sta z:iconScreenX
    lda #$C7
    sta z:iconScreenY
    rep #$20
    .a16
    and #$0E00
    ora #$3000
    sta z:iconAttrBits
    tya
    ldy z:oamIndex
    ora z:iconAttrBits
    sta a:oamBuffer+OamEntry::tile,y
    lda z:iconScreenX
    sta a:oamBuffer+OamEntry::posX,y
    tya
    clc
    adc #$0004
    tay
    sty z:oamIndex
    sep #$20
    .a8
    lda z:oamHighBit
    asl a
    asl a
    bcc @storeHighBit
    inc z:oamHighIndex
    lda #$01
@storeHighBit:
    sta z:oamHighBit
    rts

; Far entry of Hud_LoadIconTiles (no caller found).
Hud_LoadIconTilesFar:
    jsr Hud_LoadIconTiles
    rtl

; Far entry of Hud_LoadIconTilesSynced.
Hud_LoadIconTilesSyncedFar:
    jsr Hud_LoadIconTilesSynced
    rtl

; Waits for one NMI (nmiRequest = 2 until the handler clears it), then falls through into
; Hud_LoadIconTiles.
Hud_LoadIconTilesSynced:
    sep #$20
    .a8
    lda #NMI_REQUEST_WAIT
    sta z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi

; Loads the HUD icon tiles of the three characters (by typeId) to VRAM from $7E80, $20 words apart
; (Hud_LoadIconForType); VMAIN = $80. RTS.
Hud_LoadIconTiles:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    ldy #$7E80
    sty z:hudIconVram
    lda f:actors+Actor::typeId
    jsr Hud_LoadIconForType
    lda f:actors+1*.sizeof(Actor)+Actor::typeId
    jsr Hud_LoadIconForType
    lda f:actors+2*.sizeof(Actor)+Actor::typeId
    jsr Hud_LoadIconForType
    rts

; Loads the 2x2-tile HUD icon of one type: icon = type & 3 for types below $EC, else type - $E9; its 4 tile
; words (Hud_IconTiles + icon * 8) are DMAed at hudIconVram (top row) and +$100 (bottom row), then
; hudIconVram += $20. In: A (8-bit) = typeId. X clobbered. RTS.
Hud_LoadIconForType:
    .a8
    cmp #$EC
    bcs @highType
    and #$03
    bra @haveIcon
@highType:
    sec
    sbc #$E9
@haveIcon:
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    tax
    lda z:hudIconVram
    sta a:VMADDL
    lda f:Hud_IconTiles,x
    jsr Hud_DmaTile
    lda f:Hud_IconTiles+2,x
    jsr Hud_DmaTile
    lda z:hudIconVram
    clc
    adc #$0100
    sta a:VMADDL
    lda f:Hud_IconTiles+4,x
    jsr Hud_DmaTile
    lda f:Hud_IconTiles+6,x
    jsr Hud_DmaTile
    lda z:hudIconVram
    clc
    adc #$0020
    sta z:hudIconVram
    sep #$20
    .a8
    rts

; DMAs one 4bpp tile (32 bytes) to VMDATA at once on channel 7 (not queued): source = bank $D5 + bits 12-14
; of A, offset (A & $7FF) * 32. In: A (16-bit) = tile word, VMADD already set. Returns with 16-bit A. RTS.
Hud_DmaTile:
    pha
    .a16
    and #$07FF
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:A1TL7
    lda #DMAP_2REGS | (<VMDATAL << 8)
    sta a:DMAP7
    lda #$0020
    sta a:DASL7
    pla
    sep #$20
    .a8
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    clc
    adc #$D5
    sta a:A1B7
    lda #DMA_CH7
    sta a:MDMAEN
    rep #$20
    .a16
    rts
