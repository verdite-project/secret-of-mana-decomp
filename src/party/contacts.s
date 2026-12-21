; party/contacts.s
; C1:CD4E-C1:D42A  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Party_UpdateObjectContacts, Field_QueueActorSoundIfIdleFar

; Per-frame contact pass between the characters and the objects/map. Sets contactHalfWidth/Height
; to half of layer1PixelWidth/Height and clears contactEvent; returns at once during a map change
; (mapChangeState bit 7 or 6) or a party script (partyScriptControl bit 7); objectSetupMode bit 7
; hands over to Setup_UpdateContactsFar; eventFlags+1 bit 0 set also returns. Otherwise runs
; Party_CheckCharacterContacts for X = 0, $200, $400 (contactCharacterBit starts at $11). If
; eventState is 0 and a contact was recorded: eventTriggerActor = contactActor, eventOtherActor =
; contactObject; for an object event (contactEvent < $8000) the object turns to face the character
; and its x/y and z speeds are cleared; then Event_TriggerFar(contactEvent & $0FFF).
; In: DB = $7E (sets its own widths). Called with jsl (Actor_MoveAll); RTL.
Party_UpdateObjectContacts:
    rep #$20
    .a16
    lda z:layer1PixelWidth
    lsr a
    sta z:contactHalfWidth
    lda z:layer1PixelHeight
    lsr a
    sta z:contactHalfHeight
    stz z:contactEvent
    rep #$10
    .i16
    sep #$20
    .a8
    bit z:mapChangeState
    bmi @return
    bvs @return
    bit z:partyScriptControl
    bmi @return
    bit z:objectSetupMode
    bpl @normalMode
    jsl Setup_UpdateContactsFar
@return:
    rtl
@normalMode:
    lda a:.loword(eventFlags+1)
    lsr a
    bcs @return
    lda #$11
    sta z:contactCharacterBit
    ldx #$0000
    jsr Party_CheckCharacterContacts
    ldx #$0200
    jsr Party_CheckCharacterContacts
    ldx #$0400
    jsr Party_CheckCharacterContacts
    sep #$20
    lda z:eventState
    bne @done
    ldy z:contactEvent
    beq @done
    cpy #$8000
    ldx z:contactActor
    ldy z:contactObject
    stx z:eventTriggerActor
    sty z:eventOtherActor
    bcs @triggerEvent
    lda a:.loword(actors+Actor::facing),x
    cmp #FACING_RIGHT
    bcc @oppositeVertical
    eor #FACING_LEFT_BIT
    bra @faceCharacter
@oppositeVertical:
    eor #$01
@faceCharacter:
    sta a:.loword(actors+Actor::facing),y
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(actors+Actor::xSpeed),y
    sta a:.loword(actors+Actor::zSpeed),y
@triggerEvent:
    rep #$20
    lda z:contactEvent
    and #$0FFF
    jsl Event_TriggerFar
@done:
    rtl

; Contact tests for character X. Skips a slot with slotState 0 or negative, displayFlags bit 7 or
; status+1 bit 7. Normal map (mapEntityMode bit 7 clear): only a controlled character, tested with
; Party_TestObjectContactNear against every active object in slots 3-11 on the same layer (layerFlags bit 7 equal, bits 0-1 not both different). Battle
; map (bit 7 set): Party_StrikeMapTile when pendingRowFlags is 0 and the weapon box is nonzero,
; then Party_TestObjectContact against objects 3-5 under the same layer test (contactObjectBit = $11 shifted
; per object); only this battle-map path ends by shifting contactCharacterBit left one (skipped
; slots and the normal-map path leave it). In: X = character slot offset; RTS.
Party_CheckCharacterContacts:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    bne @active
@return:
    rts
@active:
    bmi @return
    lda a:.loword(actors+Actor::displayFlags),x
    ora a:.loword(actors+Actor::status+1),x
    bmi @return
    bit z:mapEntityMode
    bmi @battleMap
    lda a:.loword(actors+Actor::controllerMask),x
    bne @controlled
    rts
@controlled:
    .i16
    ldy #$0600
@nextObjectNear:
    sep #$20
    lda a:.loword(actors+Actor::slotState),y
    beq @skipObjectNear
    bmi @skipObjectNear
    lda a:.loword(actors+Actor::layerFlags),x
    eor a:.loword(actors+Actor::layerFlags),y
    bmi @skipObjectNear
    and #$03
    cmp #$03
    beq @skipObjectNear
    jsr Party_TestObjectContactNear
@skipObjectNear:
    rep #$20
    .a16
    tya
    clc
    adc #.sizeof(Actor)
    tay
    cmp #$1800
    bcc @nextObjectNear
    rts
@battleMap:
    lda z:pendingRowFlags
    bne @testObjects
    lda a:.loword(actors+Actor::weaponBoxSize),x
    beq @testObjects
    jsr Party_StrikeMapTile
@testObjects:
    sep #$20
    .a8
    lda #$11
    sta z:contactObjectBit
    ldy #$0600
@nextObject:
    sep #$20
    lda a:.loword(actors+Actor::slotState),y
    beq @skipObject
    bmi @skipObject
    lda a:.loword(actors+Actor::layerFlags),x
    eor a:.loword(actors+Actor::layerFlags),y
    bmi @skipObject
    and #$03
    cmp #$03
    beq @skipObject
    jsr Party_TestObjectContact
@skipObject:
    sep #$20
    asl z:contactObjectBit
    rep #$20
    .a16
    tya
    clc
    adc #.sizeof(Actor)
    tay
    cmp #$0C00
    bcc @nextObject
    sep #$20
    .a8
    asl z:contactCharacterBit
    rts

; Sets contactRange = 10 and branches to Party_TestObjectContactInRange (fixed range, normal map).
; In: X = character, Y = object.
Party_TestObjectContactNear:
    rep #$20
    .a16
    lda #$000A
    sta z:contactRange
    bra Party_TestObjectContactInRange

; Contact test between character X and object Y: contactRange = (object shadowSize & 3) * 4 + 10,
; then continues in Party_TestObjectContactInRange.
Party_TestObjectContact:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::shadowSize),y
    and #$03
    asl a
    asl a
    clc
    adc #$0A
    sta z:contactRange
    stz z:contactRange+1

; Measures the wrapped x/y distance (contactDistX/Y, side bits contactObjectSideX/Y) and the gaps
; beyond the range (contactGapX = dx - contactRange, contactGapY = dy - 8, 0 when inside, capped at $80);
; stores the gap word (gapX, gapY) and the side bits (bit 7 from contactObjectSideY, bit 6 from contactObjectSideX) in the object's charOffsets +0/+2 (character 0), +3/+5 (1),
; +6/+8 (2). A gap of $80 (or $18+ after the tests) clears the character's two bits in the object's
; contactLatches.
; Battle map: Party_TestWeaponBoxes. Within $18: contact kind = object objectEvent bits 12-14 (byte +1 bits 4-6):
; $10 records the object event once when a controlled character comes near (Party_LatchContactBit,
; low bit); touching (gaps < 8, aligned on the facing axis within 3) $20 records it once (high bit),
; $30 when the two face each other and Party_TestFacingContact latches (not facing: movement blocked).
; A recorded event (contactEvent = objectEvent & $0FFF, contactObject = Y, contactActor = X) returns;
; when an event is already recorded the code branches to the blocking code with A still 16-bit (C1:CFD6; that code is 8-bit: it returns
; harmlessly only while the speed words it reads are 0, otherwise its immediates decode as other instructions). Otherwise a solid object
; (typeRecord+4 bit 7, both heights < $18) blocks the movement towards it in moveOverride when both
; gaps are 0; one that objectEvent bit 15 lets be pushed (not eventOtherActor, effectState bit 7
; clear) is pushed while a gap remains: both get the push direction in pushSpeedX/Y and the object
; stores X in pushedBy.
; In: X = character, Y = object, contactRange; exits with A 8- or 16-bit; RTS.
Party_TestObjectContactInRange:
    rep #$20
    .a16
    stz z:contactObjectSideX
    lda a:.loword(actors+Actor::xPos),x
    sec
    sbc a:.loword(actors+Actor::xPos),y
    bpl @testWrapX
    eor #$FFFF
    inc a
    inc z:contactObjectSideX
@testWrapX:
    cmp z:contactHalfWidth
    bcc @storeDistX
    eor #$FFFF
    sec
    adc z:layer1PixelWidth
    inc z:contactObjectSideX
@storeDistX:
    sta z:contactDistX
    cmp z:contactRange
    bcs @beyondRangeX
    lda #$0000
    bra @storeGapX
@beyondRangeX:
    sbc z:contactRange
    cmp #$0080
    bcc @storeGapX
    lda #$0080
@storeGapX:
    sta z:contactGapX
    lda a:.loword(actors+Actor::yPos),x
    sec
    sbc a:.loword(actors+Actor::yPos),y
    bpl @testWrapY
    eor #$FFFF
    inc a
    inc z:contactObjectSideY
@testWrapY:
    cmp z:contactHalfHeight
    bcc @storeDistY
    eor #$FFFF
    sec
    adc z:layer1PixelHeight
    inc z:contactObjectSideY
@storeDistY:
    sta z:contactDistY
    cmp #$0008
    bcs @beyondRangeY
    lda #$0000
    bra @storeGapY
@beyondRangeY:
    sbc #$0008
    cmp #$0080
    bcc @storeGapY
    lda #$0080
@storeGapY:
    sep #$20
    .a8
    sta z:contactGapY
    lsr z:contactObjectSideY
    ror z:contactObjectSideY
    lda z:contactObjectSideX
    lsr a
    ror a
    sta z:contactObjectSideX
    lsr a
    ora z:contactObjectSideY
    and #$C0
    .i16
    cpx #$0000
    bne @notCharacter0
    sta a:.loword(actors+Actor::charOffsets+2),y
    rep #$20
    .a16
    lda z:contactGapX
    sta a:.loword(actors+Actor::charOffsets),y
    bra @testGap
@notCharacter0:
    cpx #$0200
    bne @character2
    sta a:.loword(actors+Actor::charOffsets+5),y
    rep #$20
    lda z:contactGapX
    sta a:.loword(actors+Actor::charOffsets+3),y
    bra @testGap
@character2:
    sta a:.loword(actors+Actor::charOffsets+8),y
    rep #$20
    lda z:contactGapX
    sta a:.loword(actors+Actor::charOffsets+6),y
@testGap:
    sep #$20
    .a8
    lda z:contactGapX
    ora z:contactGapY
    bpl @inRange
@clearContactBits:
    phx
    pla
    pla
    bne @haveCharacterBit
    lda #$01
@haveCharacterBit:
    sta z:contactBitMask
    asl a
    asl a
    asl a
    ora z:contactBitMask
    eor #$FF
    and a:.loword(actors+Actor::contactLatches),y
    sta a:.loword(actors+Actor::contactLatches),y
    rts
@inRange:
    bit z:mapEntityMode
    bpl @testNear
    jsr Party_TestWeaponBoxes
@testNear:
    sep #$20
    lda z:contactGapX
    cmp #$18
    bcs @clearContactBits
    lda z:contactGapY
    cmp #$18
    bcs @clearContactBits
    lda a:.loword(actors+Actor::objectEvent+1),y
    sta z:contactObjectFlags
    and #$70
    cmp #$10
    bne @testTouching
    lda a:.loword(actors+Actor::controllerMask),x
    beq @testTouching
    clc
    jsr Party_LatchContactBit
    bne @testTouching
    bra @recordEvent
@testTouching:
    lda z:contactGapX
    cmp #$08
    bcs @clearUpperBit
    lda z:contactGapY
    cmp #$08
    bcc @touching
@clearUpperBit:
    phx
    pla
    pla
    bne @haveUpperBit
    lda #$01
@haveUpperBit:
    asl a
    asl a
    asl a
    eor #$FF
    and a:.loword(actors+Actor::contactLatches),y
    sta a:.loword(actors+Actor::contactLatches),y
    rts
@touching:
    lda a:.loword(actors+Actor::facing),x
    cmp #FACING_RIGHT
    bcs @facingSideways
    lda z:contactGapX
    bne @return
    lda z:contactGapY
    bra @testAlignment
@facingSideways:
    lda z:contactGapY
    bne @return
    lda z:contactGapX
@testAlignment:
    cmp #$03
    bcs @return
    lda z:contactObjectFlags
    and #$70
    cmp #$20
    beq @contactKind2
    cmp #$30
    bne @testSolid
    lda a:.loword(actors+Actor::facing),x
    cmp #FACING_RIGHT
    bcc @oppositeVertical
    eor #FACING_LEFT_BIT
    bra @testFacingEachOther
@oppositeVertical:
    eor #$01
@testFacingEachOther:
    cmp a:.loword(actors+Actor::facing),y
    bne @blockMovement
    lda a:.loword(actors+Actor::controllerMask),x
    beq @testSolid
    jsr Party_TestFacingContact
    bne @testSolid
    beq @recordEvent
@contactKind2:
    lda a:.loword(actors+Actor::controllerMask),x
    beq @testSolid
    sec
    jsr Party_LatchContactBit
    bne @testSolid
@recordEvent:
    rep #$20
    .a16
    lda z:contactEvent
    bne @blockMovement
    lda a:.loword(actors+Actor::objectEvent),y
    and #$0FFF
    sta z:contactEvent
    sty z:contactObject
    stx z:contactActor
@return:
    rts
@testSolid:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::typeRecord+4),y
    bpl @return
    lda a:.loword(actors+Actor::height),x
    cmp #$18
    bcs @return
    lda a:.loword(actors+Actor::height),y
    cmp #$18
    bcs @return
    bit z:contactObjectFlags
    bpl @testOverlap
    cpy z:eventOtherActor
    beq @cannotPush
    lda a:.loword(actors+Actor::effectState),y
    bpl @testOverlap
@cannotPush:
    lda #$80
    trb z:contactObjectFlags
@testOverlap:
    lda z:contactGapX
    ora z:contactGapY
    beq @blockMovement
    lda z:contactObjectFlags
    bpl @return
    bmi @pushObject
@blockMovement:
    lda a:.loword(actors+Actor::xSpeed),x
    beq @blockY
    eor z:contactObjectSideX
    bpl @blockY
    lda z:contactObjectFlags
    and #$80
    ora #$01
    ora a:.loword(actors+Actor::moveOverride),x
    sta a:.loword(actors+Actor::moveOverride),x
    bit z:contactObjectFlags
    bpl @blockY
    lda a:.loword(actors+Actor::xSpeed),x
    and #$80
    ora #$01
    sta a:.loword(actors+Actor::pushSpeedX),y
    lda #$04
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@blockY:
    lda a:.loword(actors+Actor::ySpeed),x
    beq @objectBlockX
    eor z:contactObjectSideY
    bpl @objectBlockX
    lda z:contactObjectFlags
    and #$80
    ora #$02
    ora a:.loword(actors+Actor::moveOverride),x
    sta a:.loword(actors+Actor::moveOverride),x
    bit z:contactObjectFlags
    bpl @objectBlockX
    lda a:.loword(actors+Actor::ySpeed),x
    and #$80
    ora #$01
    sta a:.loword(actors+Actor::pushSpeedY),y
    lda #$08
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@objectBlockX:
    lda a:.loword(actors+Actor::xSpeed),y
    beq @objectBlockY
    eor z:contactObjectSideX
    bmi @objectBlockY
    lda #$01
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@objectBlockY:
    lda a:.loword(actors+Actor::ySpeed),y
    beq @done
    eor z:contactObjectSideY
    bmi @done
    lda #$02
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@done:
    rts
@pushObject:
    lda a:.loword(actors+Actor::xSpeed),x
    beq @pushObjectBlockX
    eor z:contactObjectSideX
    bpl @pushObjectBlockX
    eor z:contactObjectSideX
    and #$80
    ora #$01
    sta a:.loword(actors+Actor::pushSpeedX),y
    sta a:.loword(actors+Actor::pushSpeedX),x
    lda #$84
    ora a:.loword(actors+Actor::moveOverride),x
    sta a:.loword(actors+Actor::moveOverride),x
    lda #$04
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
    bra @pushY
@pushObjectBlockX:
    lda a:.loword(actors+Actor::xSpeed),y
    beq @pushY
    eor z:contactObjectSideX
    bmi @pushY
    lda #$01
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@pushY:
    lda a:.loword(actors+Actor::ySpeed),x
    beq @pushObjectBlockY
    eor z:contactObjectSideY
    bpl @pushObjectBlockY
    eor z:contactObjectSideY
    and #$80
    ora #$01
    sta a:.loword(actors+Actor::pushSpeedY),y
    sta a:.loword(actors+Actor::pushSpeedY),x
    lda #$88
    ora a:.loword(actors+Actor::moveOverride),x
    sta a:.loword(actors+Actor::moveOverride),x
    lda #$08
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
    bra @recordPusher
@pushObjectBlockY:
    lda a:.loword(actors+Actor::ySpeed),y
    beq @recordPusher
    eor z:contactObjectSideY
    bmi @recordPusher
    lda #$02
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@recordPusher:
    rep #$20
    .a16
    txa
    sta a:.loword(actors+Actor::pushedBy),y
    rts

; Tests whether character X faces object Y (facing against the signs in contactObjectSideX/Y).
; Not facing: A = 1 (Z clear), RTS. Facing: sets carry and falls into Party_LatchContactBit
; (latches the high bit of the pair, bits 3-5).
Party_TestFacingContact:
    lda a:.loword(actors+Actor::facing),x
    bne @notFacing0
    bit z:contactObjectSideY
    bmi @notFacing
    bpl @facing
@notFacing0:
    .a8
    cmp #FACING_RIGHT
    bcs @facingSideways
    bit z:contactObjectSideY
    bpl @notFacing
    bmi @facing
@facingSideways:
    bne @facingLeft
    bit z:contactObjectSideX
    bpl @notFacing
    bmi @facing
@facingLeft:
    bit z:contactObjectSideX
    bpl @facing
@notFacing:
    lda #$01
    rts
@facing:
    sec

; Latches character X's contact bit in object Y's contactLatches: bit = X >> 8 (0, 2, 4; 0 becomes 1),
; shifted left 3 when carry is set; also left in contactBitMask. phx / pla / pla only reads X's high
; byte (stack balanced). Out: A = 0, Z set when the bit was newly set; A nonzero, Z clear when it was
; already set. A 8-bit; RTS.
Party_LatchContactBit:
    phx
    pla
    pla
    bne @haveCharacterBit
    .a8
    lda #$01
@haveCharacterBit:
    bcc @storeMask
    asl a
    asl a
    asl a
@storeMask:
    sta z:contactBitMask
    and a:.loword(actors+Actor::contactLatches),y
    bne @done
    lda z:contactBitMask
    ora a:.loword(actors+Actor::contactLatches),y
    sta a:.loword(actors+Actor::contactLatches),y
    lda #$00
@done:
    rts

; Battle-map weapon tests between character X and object Y (Collision_TestBoxOverlap, carry clear =
; overlap), each at most once per strike via struckMask. Character's weapon box against
; the object's weapon box: sound $80 (clash); against its hurt box: object pendingHits |= 1/2/4 for
; character 0/1/2; against its guard box: sound $81. Then the object's weapon box against the
; character's hurt box (character pendingHits |= 1/2/4 for object slot 3/4/5) and guard box (sound
; $81), with contactObjectSideX/Y inverted meanwhile. Masks: contactObjectBit / contactCharacterBit,
; low nibble for hits, high nibble for clash/guard. In: X = character, Y = object; RTS.
Party_TestWeaponBoxes:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::weaponBoxSize),x
    bne @hasWeaponBox
    brl @objectWeapon
@hasWeaponBox:
    sta z:boxBSize
    lda a:.loword(actors+Actor::weaponBoxOffset),x
    sta z:boxBOffset
    sep #$20
    .a8
    lda z:contactObjectBit
    and #$F0
    and a:.loword(actors+Actor::struckMask),x
    bne @testHurtBox
    rep #$20
    .a16
    lda a:.loword(actors+Actor::weaponBoxSize),y
    beq @testHurtBox
    sta z:boxASize
    lda a:.loword(actors+Actor::weaponBoxOffset),y
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @testHurtBox
    sep #$20
    .a8
    lda #$80
    jsr Field_QueueActorSoundIfIdle
    lda z:contactObjectBit
    and #$F0
    ora a:.loword(actors+Actor::struckMask),x
    sta a:.loword(actors+Actor::struckMask),x
@testHurtBox:
    sep #$20
    lda z:contactObjectBit
    and #$0F
    and a:.loword(actors+Actor::struckMask),x
    bne @testGuardBox
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hurtBoxSize),y
    beq @testGuardBox
    sta z:boxASize
    lda a:.loword(actors+Actor::hurtBoxOffset),y
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @testGuardBox
    sep #$20
    .a8
    lda #$01
    .i16
    cpx #$0000
    beq @recordHit
    inc a
    cpx #$0200
    beq @recordHit
    lda #$04
@recordHit:
    ora a:.loword(actors+Actor::pendingHits),y
    sta a:.loword(actors+Actor::pendingHits),y
    lda z:contactObjectBit
    and #$0F
    ora a:.loword(actors+Actor::struckMask),x
    sta a:.loword(actors+Actor::struckMask),x
@testGuardBox:
    sep #$20
    lda z:contactObjectBit
    and #$F0
    and a:.loword(actors+Actor::struckMask),x
    bne @objectWeapon
    rep #$20
    .a16
    lda a:.loword(actors+Actor::guardBoxSize),y
    beq @objectWeapon
    sta z:boxASize
    lda a:.loword(actors+Actor::guardBoxOffset),y
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @objectWeapon
    sep #$20
    .a8
    lda #$81
    jsr Field_QueueActorSoundIfIdle
    lda z:contactObjectBit
    and #$F0
    ora a:.loword(actors+Actor::struckMask),x
    sta a:.loword(actors+Actor::struckMask),x
@objectWeapon:
    rep #$20
    .a16
    lda z:contactObjectSideX
    eor #$8080
    sta z:contactObjectSideX
    lda a:.loword(actors+Actor::weaponBoxSize),y
    beq @done
    sta z:boxBSize
    lda a:.loword(actors+Actor::weaponBoxOffset),y
    sta z:boxBOffset
    sep #$20
    .a8
    lda z:contactCharacterBit
    and #$0F
    and a:.loword(actors+Actor::struckMask),y
    bne @testCharacterGuard
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hurtBoxSize),x
    beq @testCharacterGuard
    sta z:boxASize
    lda a:.loword(actors+Actor::hurtBoxOffset),x
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @testCharacterGuard
    sep #$20
    .a8
    lda #$01
    cpy #3*.sizeof(Actor)
    beq @recordObjectHit
    inc a
    cpy #$0800
    beq @recordObjectHit
    lda #$04
@recordObjectHit:
    ora a:.loword(actors+Actor::pendingHits),x
    sta a:.loword(actors+Actor::pendingHits),x
    lda z:contactCharacterBit
    and #$0F
    ora a:.loword(actors+Actor::struckMask),y
    sta a:.loword(actors+Actor::struckMask),y
@testCharacterGuard:
    sep #$20
    lda z:contactCharacterBit
    and #$F0
    and a:.loword(actors+Actor::struckMask),y
    bne @done
    rep #$20
    .a16
    lda a:.loword(actors+Actor::guardBoxSize),x
    beq @done
    sta z:boxASize
    lda a:.loword(actors+Actor::guardBoxOffset),x
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @done
    sep #$20
    .a8
    lda #$81
    jsr Field_QueueActorSoundIfIdle
    lda z:contactCharacterBit
    and #$F0
    ora a:.loword(actors+Actor::struckMask),y
    sta a:.loword(actors+Actor::struckMask),y
@done:
    rep #$20
    .a16
    lda z:contactObjectSideX
    eor #$8080
    sta z:contactObjectSideX
    rts

; Queues sound A unless one is already queued (queuedSound bit 7); when queued, tail-jumps (brl) to
; Actor_ScreenXToPan for actor X. In: A 8-bit = sound id, X = actor; RTS.
Field_QueueActorSoundIfIdle:
    bit z:queuedSound
    bmi @busy
    sta z:queuedSound
    brl Actor_ScreenXToPan
@busy:
    rts

; Far: Field_QueueActorSoundIfIdle. In: A = sound id, X = actor; RTL.
Field_QueueActorSoundIfIdleFar:
    jsr Field_QueueActorSoundIfIdle
    rtl

; Strikes the map cell at one corner of character X's weapon box (weaponBoxOffset x/y bytes, +-8):
; the corner follows fieldFramePhase & $0F (0: -8,-8; 1: +8,-8; 2: -8,+8; 3: no test, returns;
; 4+: +8,+8). Layer from layerFlags bit 7 (map 7F:0000 / 7F:4000, tile data layer1TileProps / layer2TileProps,
; pendingRowFlags = 1 / $80). Tile data byte 2 high nibble $C: breakable when its low nibble matches
; the character's attackWeaponKind (0-7 exact, 8: 1-2, 9: 3-4, A: 5+, B: 0-2); the cell becomes tile data
; byte 3, pendingRowOffset = row y minus the layer's camera y, and sound $D8 + low nibble unless the
; new tile is $C1. High nibble $F on a controlled character with no event yet: contactEvent = $8000 |
; byte 3 << 4 | low nibble, contactActor = X, contactObject = 0. No break: pendingRowFlags = 0.
; In: X = character; RTS.
Party_StrikeMapTile:
    rep #$30
    .a16
    .i16
    lda a:.loword(actors+Actor::weaponBoxOffset),x
    sta z:strikeOffsetX
    lda #$1010
    sta z:strikeBoxSize
    lda z:fieldFramePhase
    and #$000F
    beq @phase0
    dec a
    beq @phase1
    dec a
    beq @phase2
    dec a
    beq @phase3
    lda z:strikeBoxSize
    sep #$20
    .a8
    lsr a
    xba
    lsr a
    bra @addOffset
@phase3:
    rts
@phase0:
    lda z:strikeBoxSize
    sep #$20
    lsr a
    eor #$FF
    inc a
    xba
    lsr a
    eor #$FF
    inc a
    bra @addOffset
@phase1:
    lda z:strikeBoxSize
    sep #$20
    lsr a
    xba
    lsr a
    eor #$FF
    inc a
    bra @addOffset
@phase2:
    lda z:strikeBoxSize
    sep #$20
    lsr a
    eor #$FF
    inc a
    xba
    lsr a
@addOffset:
    clc
    adc z:strikeOffsetY
    sta z:strikeOffsetY
    xba
    clc
    adc z:strikeOffsetX
    sta z:strikeOffsetX
    lda #$7F
    sta z:strikeCellPtr+2
    sta z:strikeTileProps+2
    lda #$01
    sta z:pendingRowFlags
    lda a:.loword(actors+Actor::layerFlags),x
    ldy #$B800
    sty z:strikeTileProps
    ldy #$0000
    asl a
    bcc @storeCellPtr
    lda #$80
    sta z:pendingRowFlags
    ldy #$BC00
    sty z:strikeTileProps
    ldy #$4000
@storeCellPtr:
    sty z:strikeCellPtr
    lda z:strikeOffsetX
    bmi @negativeX
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(actors+Actor::xPos),x
    cmp z:layer1PixelWidth
    bcc @haveColumn
    sbc z:layer1PixelWidth
    bra @haveColumn
@negativeX:
    rep #$20
    ora #$FF00
    clc
    adc a:.loword(actors+Actor::xPos),x
    bpl @haveColumn
    clc
    adc z:layer1PixelWidth
@haveColumn:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:strikeColumn
    sep #$20
    .a8
    lda z:strikeOffsetY
    bmi @negativeY
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(actors+Actor::yPos),x
    cmp z:layer1PixelHeight
    bcc @haveRow
    sbc z:layer1PixelHeight
    bra @haveRow
@negativeY:
    rep #$20
    ora #$FF00
    clc
    adc a:.loword(actors+Actor::yPos),x
    bpl @haveRow
    clc
    adc z:layer1PixelHeight
@haveRow:
    sta z:strikeY
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:strikeColumn
    clc
    adc z:strikeCellPtr
    sta z:strikeCellPtr
    lda [strikeCellPtr]
    and #$00FF
    asl a
    asl a
    tay
    iny
    iny
    lda [strikeTileProps],y
    sep #$20
    .a8
    sta z:strikeTileAction
    and #$F0
    cmp #$C0
    beq @breakableTile
    cmp #$F0
    beq @eventTile
@jumpNoStrike:
    brl @noStrike
@eventTile:
    lda a:.loword(actors+Actor::controllerMask),x
    beq @jumpNoStrike
    lda z:contactEvent
    ora z:contactEvent+1
    bne @jumpNoStrike
    lda z:strikeTileAction
    asl a
    asl a
    asl a
    asl a
    rep #$20
    .a16
    lsr a
    lsr a
    lsr a
    lsr a
    ora #$8000
    sta z:contactEvent
    stx z:contactActor
    stz z:contactObject
    bra @noStrike
@breakableTile:
    lda z:strikeTileAction
    .a8
    and #$0F
    cmp #$08
    bcc @matchExact
    beq @action8
    cmp #$09
    beq @action9
    cmp #$0A
    beq @action10
    cmp #$0B
    beq @action11
    bra @noStrike
@action8:
    lda a:.loword(actors+Actor::attackWeaponKind),x
    cmp #$01
    beq @breakTile
    cmp #$02
    beq @breakTile
    bne @noStrike
@action9:
    lda a:.loword(actors+Actor::attackWeaponKind),x
    cmp #$03
    beq @breakTile
    cmp #$04
    beq @breakTile
    bne @noStrike
@action10:
    lda a:.loword(actors+Actor::attackWeaponKind),x
    cmp #$05
    bcs @breakTile
    bcc @noStrike
@action11:
    lda a:.loword(actors+Actor::attackWeaponKind),x
    cmp #$03
    bcc @breakTile
    bcs @noStrike
@matchExact:
    cmp a:.loword(actors+Actor::attackWeaponKind),x
    bne @noStrike
@breakTile:
    xba
    sta [strikeCellPtr]
    pha
    lda z:pendingRowFlags
    asl a
    rep #$20
    .a16
    lda z:strikeY
    bcc @layer1Row
    sec
    sbc z:cameraY2
    bcs @storeRowOffset
    adc z:layer2PixelHeight
    bra @storeRowOffset
@layer1Row:
    sec
    sbc z:cameraY1
    bcs @storeRowOffset
    adc z:layer2PixelHeight
@storeRowOffset:
    sep #$20
    .a8
    sta z:pendingRowOffset
    pla
    cmp #$C1
    beq @done
    lda z:strikeTileAction
    and #$0F
    clc
    adc #$D8
    jsr Field_QueueActorSoundIfIdle
@done:
    rts
@noStrike:
    sep #$20
    stz z:pendingRowFlags
    rts
