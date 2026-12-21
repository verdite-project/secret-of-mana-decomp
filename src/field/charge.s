; field/charge.s
; C0:B31F-C0:B4FE  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Party_ClearBarrelStatus, Character_ChargeAttackA8, Character_ChargeAttack

; Party_ClearBarrelStatusFar with DB = $7E: Party_ClearCharacterBarrelStatus for actor slots 0-2 (a live
; character with STATUS_BARREL and none of the status+1 bits $C1 loses it; with effectState 0 also
; an action other than ACTION_SWING is cancelled and the weapon graphics reloaded). Called by
; Field_TryTalk. Preserves DB; X changed.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Party_ClearBarrelStatus:
    phb
    .a8
    lda #$7E
    pha
    plb
    jsl Party_ClearBarrelStatusFar
    plb
    rts

; Character_ChargeAttack, then 8-bit A. Used by Field_HandleActionButtons for a
; character without a controller whose aiHoldCharge is set (the AI asked for a charge).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Character_ChargeAttackA8:
    jsr Character_ChargeAttack
    sep #$20
    .a8
    rts

; Fills the charge gauge of the character with bit A (1, 2, 4) while the attack button is held (or the
; AI asked, aiHoldCharge). The highest level is weaponLevel for a controlled character (aiHoldCharge
; cleared), aiChargeLevel[slot] for an AI one (0: nothing, aiHoldCharge cleared). Nothing while STATUS_PYGMY,
; actionKind, weaponTrailActive or attackRecoveryTimer is set. Every other frame (actor byte $1F)
; the chargeGauge low byte steps 0-CHARGE_GAUGE_MAX; past it the level (high byte) goes up with
; SFX_CHARGE_LEVEL, and at the highest level the gauge stays full (chargeFull = 1); SFX_CHARGE_TICK
; every 4 steps (Field_QueueControlledActorSound plays them for controlled characters).
; attackLevel = level. Updates the HUD gauge bytes (hudCharacters + 16 * slot) and two gauge colours
; (BG colours 6-7 for slot 0, 10-11 slot 1, 14-15 slot 2, in bgPaletteShadow, or bgPaletteCopy
; while dialogueRequests bit 5 is set), alternating with frameCounter. In: A = character bit,
; 8-bit A. Out: 16-bit index; A 16-bit, or still 8-bit when nothing is charged (the early rts).
Character_ChargeAttack:
    rep #$10
    .i16
    ldx #$0000
    txy
    lsr a
    bcs @haveActor
    ldx #$0200
    ldy #$0010
    lsr a
    bcs @haveActor
    ldx #$0400
    ldy #$0020
@haveActor:
    lda f:actors+Actor::controllerMask,x
    beq @aiCharacter
    .a8
    lda #$00
    sta f:actors+Actor::aiHoldCharge,x
    lda f:actors+Actor::weaponLevel,x
    beq @done
    bne @canCharge
@aiCharacter:
    cpx #$0000
    bne @aiSecond
    lda f:aiChargeLevel
    beq @noCharge
    bne @canCharge
@aiSecond:
    cpx #$0200
    bne @aiThird
    lda f:aiChargeLevel+1
    beq @noCharge
    bne @canCharge
@aiThird:
    lda f:aiChargeLevel+2
    bne @canCharge
@noCharge:
    sta f:actors+Actor::aiHoldCharge,x
@done:
    rts
@canCharge:
    sta z:chargeMaxLevel
    lda f:actors+Actor::status+1,x
    and #.hibyte(STATUS_PYGMY)
    ora f:actors+Actor::actionKind,x
    ora f:actors+Actor::weaponTrailActive,x
    ora f:actors+Actor::attackRecoveryTimer,x
    bne @done
    lda f:actors+31,x
    dec a
    sta f:actors+31,x
    bmi @step
@paletteOnly:
    brl @setPalette
@step:
    stz z:chargeFull
    lda #$01
    sta f:actors+31,x
    lda z:chargeMaxLevel
    xba
    lda #CHARGE_GAUGE_MAX
    rep #$20
    .a16
    cmp f:actors+Actor::chargeGauge,x
    beq @paletteOnly
@stepLoop:
    lda f:actors+Actor::chargeGauge,x
    xba
    sta z:chargeLevel
    sta z:chargeLevelBefore
    xba
    sep #$20
    .a8
    inc a
    cmp #CHARGE_GAUGE_MAX+1
    bcc @storeGauge
    lda #SFX_CHARGE_LEVEL
    jsr Field_QueueControlledActorSound
    lda #$00
    xba
    inc a
    sta z:chargeLevel
    cmp z:chargeMaxLevel
    xba
    bcc @storeGauge
    lda #CHARGE_GAUGE_MAX
    inc z:chargeFull
@storeGauge:
    rep #$20
    .a16
    sta f:actors+Actor::chargeGauge,x
    sep #$20
    .a8
    and #$03
    cmp #$01
    bne @noTick
    lda #SFX_CHARGE_TICK
    jsr Field_QueueControlledActorSound
@noTick:
    lda z:chargeSteps
    sta a:WRDIVL
    stz a:WRDIVH
    lda #$09
    sta a:WRDIVB
    lda #$00
    xba
    sta f:actors+Actor::attackLevel,x
    lda z:chargeLevel
    clc
    adc #$18
    sta a:hudCharacters+6,y
    lda f:actors+Actor::weaponLevel,x
    clc
    adc #$28
    sta a:hudCharacters+7,y
    tya
    clc
    adc a:RDDIVL
    phy
    tay
    lda z:chargeLevelBefore
    asl a
    asl a
    asl a
    clc
    adc z:chargeLevelBefore
    adc #$38
    adc a:RDMPYL
    sta a:hudCharacters,y
    xba
    lda z:bgModeShadow
    bit #$04
    bne @hudDone
    bit #$02
    beq @hudDone
    cpx #$0000
    beq @hudDone
    lda #$48
    cpx #$0200
    beq @addRowOffset
    lda #$90
@addRowOffset:
    clc
    adc a:hudCharacters,y
    sta a:hudCharacters,y
@hudDone:
    ply
    xba
    cmp #$40
    bne @stepped
    lda z:chargeMaxLevel
    xba
    lda #CHARGE_GAUGE_MAX
    rep #$20
    .a16
    cmp f:actors+Actor::chargeGauge,x
    beq @stepped
    brl @stepLoop
@stepped:
    sep #$20
    .a8
    lda z:chargeFull
    beq @notFull
    rep #$20
    .a16
    lda f:Pal_HudColours+40
    sta a:hudCharacters+8,y
    sta a:hudCharacters+10,y
    lda f:Pal_HudColours+42
    sta a:hudCharacters+12,y
    sta a:hudCharacters+14,y
    bra @setPalette
@notFull:
    lda z:chargeLevel
    asl a
    asl a
    lsr z:chargeLevel
    rep #$20
    and #$003F
    tax
    bcc @evenLevel
    lda f:Pal_HudColours+4,x
    sta a:hudCharacters+8,y
    lda f:Pal_HudColours+6,x
    sta a:hudCharacters+12,y
    lda f:Pal_HudColours,x
    sta a:hudCharacters+10,y
    sta a:hudCharacters+14,y
    bra @setPalette
@evenLevel:
    lda f:Pal_HudColours+4,x
    sta a:hudCharacters+10,y
    lda f:Pal_HudColours+6,x
    sta a:hudCharacters+14,y
    lda #$0000
    cpx #$0000
    beq @storeColours
    lda f:Pal_HudColours,x
@storeColours:
    sta a:hudCharacters+8,y
    sta a:hudCharacters+12,y
@setPalette:
    rep #$20
    tya
    lsr a
    tax
    lda z:frameCounter
    lsr a
    bcc @evenFrame
    iny
    iny
    iny
    iny
@evenFrame:
    lda f:dialogueRequests
    and #DIALOGUE_REQ_WINDOW
    bne @dialoguePalette
    lda a:hudCharacters+8,y
    sta a:bgPaletteShadow+12,x
    lda a:hudCharacters+10,y
    sta a:bgPaletteShadow+14,x
    rts
@dialoguePalette:
    lda a:hudCharacters+8,y
    sta f:bgPaletteCopy+12,x
    lda a:hudCharacters+10,y
    sta f:bgPaletteCopy+14,x
    rts
