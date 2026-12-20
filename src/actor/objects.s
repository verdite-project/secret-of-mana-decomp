; actor/objects.s
; C0:FB8F-C0:FFB0  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Object_UpdateAll, Field_AnimateObjectsGroup1, Field_AnimateObjectsGroup2
.export Field_AnimateObjectsGroup3, SineQuarterTable

; Per-frame update of the object slots (Object_UpdateOne), slot 11 down to 3 (5 down to 3 in
; mapEntityMode bit 7).
Object_UpdateAll:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$0A00
    bit z:mapEntityMode
    bmi @slotLoop
    ldx #$1600
@slotLoop:
    phx
    jsr Object_UpdateOne
    rep #$30
    .a16
    plx
    txa
    sec
    sbc #.sizeof(Actor)
    tax
    cpx #3*.sizeof(Actor)
    bcs @slotLoop

; Shared rts (Object_UpdateOne's early exits).
Object_UpdateAllDone:
    rts

; Per-frame update of object X (skipped unless slotState is positive). In mapEntityMode bit 7 it
; first runs weapon trails, the attackRecoveryTimer count-down and colour cycle 1 (not while
; objectSetupMode bit 7), colour cycle 2, and Effect_UpdateMotion when effectState (then returns).
; Otherwise, unless partyScriptControl bit 6 or objectSetupMode bit 7: Object_DespawnIfOffscreen,
; then the moveTimer / +$62 count-downs as in Party_UpdateCharacter.
Object_UpdateOne:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    bmi Object_UpdateAllDone
    beq Object_UpdateAllDone
    bit z:mapEntityMode
    bpl @despawnAndTimers
    bit z:objectSetupMode
    bmi @paletteCycle2
    lda a:.loword(actors+Actor::weaponTrailActive),x
    beq @recoveryTimer
    jsl WeaponTrail_UpdateAll
@recoveryTimer:
    sep #$20
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    beq @paletteCycle
    dec a
    sta a:.loword(actors+Actor::attackRecoveryTimer),x
@paletteCycle:
    lda a:.loword(actors+Actor::colorCycle),x
    bpl @paletteCycle2
    jsr Actor_StepPaletteCycle
@paletteCycle2:
    lda a:.loword(actors+Actor::colorCycle2),x
    bpl @motion
    jsr Actor_StepPaletteCycle2
@motion:
    lda a:.loword(actors+Actor::effectState),x
    beq @despawnAndTimers
    jsl Effect_UpdateMotion
    rts
@despawnAndTimers:
    sep #$20
    bit z:partyScriptControl
    bvs @return
    bit z:objectSetupMode
    bmi @return
    jsr Object_DespawnIfOffscreen
    sep #$20
    lda a:.loword(actors+Actor::moveTimer),x
    beq @noMoveTimer
    dec a
    sta a:.loword(actors+Actor::moveTimer),x
    bne @return
    sta a:.loword(actors+Actor::animId),x
    sta a:.loword(actors+Actor::scriptedActionPending),x
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::ySpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
    sta a:.loword(actors+Actor::aiWaitAnimEnd),x
    sta a:.loword(actors+Actor::aiMoveFrames),x
@return:
    rts
@noMoveTimer:
    lda a:.loword(actors+Actor::aiWaitAnimEnd),x
    bmi @done
    lda a:.loword(actors+Actor::aiMoveFrames),x
    beq @done
    dec a
    sta a:.loword(actors+Actor::aiMoveFrames),x
@done:
    rts

; Off-screen handling of object X on a map with many entities (10+, or 4+ in mapEntityMode bit 7),
; unless entityFlags bit 6, an event runs or it is eventOtherActor: clears offscreen, then when it
; is more than 64 px outside the screen frees the slot if removeWhenOffscreen (and clears it),
; else sets offscreen = 1.
Object_DespawnIfOffscreen:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::entityFlags),x
    and #$40
    bne @keep
    lda z:eventState
    bne @keep
    cpx z:eventOtherActor
    beq @keep
    lda z:entityCount
    bit z:mapEntityMode
    bpl @normalMode
    cmp #$04
    bcs @test
    rts
@normalMode:
    cmp #$0A
    bcs @test
@keep:
    rts
@test:
    stz a:.loword(actors+Actor::offscreen),x
    rep #$20
    .a16
    lda a:.loword(actors+Actor::screenX),x
    bmi @leftOfScreen
    cmp #$0140
    bcc @testY
@toOffScreen:
    brl @offScreen
@leftOfScreen:
    cmp #$FFC0
    bcc @toOffScreen
@testY:
    lda a:.loword(actors+Actor::screenY),x
    bmi @aboveScreen
    cmp #$0120
    bcc @onScreen
    bcs @toOffScreen
@aboveScreen:
    cmp #$FFC0
    bcc @toOffScreen
@onScreen:
    rts
@offScreen:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::removeWhenOffscreen),x
    beq @markOffscreen
    stz a:.loword(actors+Actor::slotState),x
    stz a:.loword(actors+Actor::removeWhenOffscreen),x
    rts
@markOffscreen:
    lda #$01
    sta a:.loword(actors+Actor::offscreen),x
    rts

; Field phase task (DB = $7E): object slots 3-5 through Object_UpdateAnimation; in mapEntityMode
; bit 7 only slot 3, through Object_AnimateOne.
Field_AnimateObjectsGroup1:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    bit z:mapEntityMode
    bpl @allSlots
    ldx #$0600
    jsr Object_AnimateOne
    plb
    rts
@allSlots:
    ldx #$0600
    jsr Object_UpdateAnimation
    ldx #$0800
    jsr Object_UpdateAnimation
    ldx #$0A00
    jsr Object_UpdateAnimation
    plb
    rts

; Field phase task (jmp from Field_RunPhaseTask, DB = $7E): slots 6-8 through
; Object_UpdateAnimation; in mapEntityMode bit 7 only slot 4, through Object_AnimateOne.
Field_AnimateObjectsGroup2:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    bit z:mapEntityMode
    bpl @allSlots
    ldx #$0800
    jsr Object_AnimateOne
    plb
    rts
@allSlots:
    ldx #$0C00
    jsr Object_UpdateAnimation
    ldx #$0E00
    jsr Object_UpdateAnimation
    ldx #$1000
    jsr Object_UpdateAnimation
    plb
    rts

; Field phase task (DB = $7E): slots 9-11 through Object_UpdateAnimation; in mapEntityMode bit 7
; only slot 5, through Object_AnimateOne.
Field_AnimateObjectsGroup3:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    bit z:mapEntityMode
    bpl @allSlots
    ldx #$0A00
    jsr Object_AnimateOne
    plb
    rts
@allSlots:
    ldx #$1200
    jsr Object_UpdateAnimation
    ldx #$1400
    jsr Object_UpdateAnimation
    ldx #$1600
    jsr Object_UpdateAnimation
    plb
    rts

; Animates object X in mapEntityMode bit 7: while objectSetupMode bit 7 it runs
; Setup_UpdateObjectsFar (A 16-bit) unless effectState bit 7; otherwise Actor_UpdateAnimation. Both
; the effectState path and the normal one end in Actor_BuildWeaponPieces (jmp).
Object_AnimateOne:
    bit z:objectSetupMode
    bpl @normal
    lda a:.loword(actors+Actor::effectState),x
    bmi @buildPieces
    rep #$20
    .a16
    jsl Setup_UpdateObjectsFar
    rts
@normal:
    jsr Actor_UpdateAnimation
    ldx z:spriteActor
@buildPieces:
    jmp Actor_BuildWeaponPieces

; Tail-jumps to Actor_UpdateAnimation (the Field_AnimateObjectsGroup* tasks).
Object_UpdateAnimation:
    jmp Actor_UpdateAnimation
    ; words, 514 bytes: not listed (see docs/database.md, "Data")

; Quarter sine wave: word n = sin(n * 90 / 256 degrees) * 256, n = 0-256. Callers mirror
; the index (eor #$01FE) for the cosine and the other quadrants.
SineQuarterTable:
    .incbin "rom/C0FD22.bin"
    .incbin "rom/C0FF24.bin"
