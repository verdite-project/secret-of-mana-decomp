; field/display.s
; C2:A943-C2:AB54  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Field_SelectNextCharacter, Field_ResetState, Map_ApplyDisplaySettingsFar, Map_SetHeaderByte4
.export Palette_RestoreSprites, Palette_SaveSprites

; Picks the character controller X switches to (Field_HandleMenuButtons): of the two other characters
; (current = controllerCharMask,X bits 1-2), the one Party_IsCharacterAvailable accepts, or when both
; are, alternately the lower / higher one by characterSwitchToggle (flipped). In: X = controller (0-2).
; Out: carry clear = found, X = actor (16-bit); carry set = none. 8-bit A, 16-bit X/Y. RTL.
Field_SelectNextCharacter:
    lda z:controllerCharMask,x
    .a8
    and #$06
    xba
    lda #$00
    rep #$10
    .i16
    tay
    cpy #$0000
    beq @fromChar0
    cpy #$0200
    beq @fromChar1
    stz z:otherCharactersFree
    ldx #$0000
    jsr Party_IsCharacterAvailable
    bcs @char2TestChar1
    inc z:otherCharactersFree
@char2TestChar1:
    ldx #$0200
    jsr Party_IsCharacterAvailable
    bcs @pickFromChar2
    inc z:otherCharactersFree
    inc z:otherCharactersFree
@pickFromChar2:
    lda z:otherCharactersFree
    beq @noneFree
    cmp #$01
    beq @selectChar0
    cmp #$02
    beq @selectChar1
    lda z:characterSwitchToggle
    eor #$01
    sta z:characterSwitchToggle
    lsr a
    bcs @selectChar0
    bcc @selectChar1
@fromChar1:
    stz z:otherCharactersFree
    ldx #$0000
    jsr Party_IsCharacterAvailable
    bcs @char1TestChar2
    inc z:otherCharactersFree
@char1TestChar2:
    ldx #$0400
    jsr Party_IsCharacterAvailable
    bcs @pickFromChar1
    inc z:otherCharactersFree
    inc z:otherCharactersFree
@pickFromChar1:
    lda z:otherCharactersFree
    beq @noneFree
    cmp #$01
    beq @selectChar0
    cmp #$02
    beq @selectChar2
    lda z:characterSwitchToggle
    eor #$01
    sta z:characterSwitchToggle
    lsr a
    bcs @selectChar0
    bcc @selectChar2
@noneFree:
    sec
    rtl
@fromChar0:
    stz z:otherCharactersFree
    ldx #$0200
    jsr Party_IsCharacterAvailable
    bcs @char0TestChar2
    inc z:otherCharactersFree
@char0TestChar2:
    ldx #$0400
    jsr Party_IsCharacterAvailable
    bcs @pickFromChar0
    inc z:otherCharactersFree
    inc z:otherCharactersFree
@pickFromChar0:
    lda z:otherCharactersFree
    beq @noneFree
    cmp #$01
    beq @selectChar1
    cmp #$02
    beq @selectChar2
    lda z:characterSwitchToggle
    eor #$01
    sta z:characterSwitchToggle
    lsr a
    bcs @selectChar1
@selectChar2:
    lda #$04
    bra @returnActor
@selectChar1:
    lda #$02
    bra @returnActor
@selectChar0:
    lda #$00
@returnActor:
    xba
    lda #$00
    tax
    clc
    rtl

; Tests whether character X can be switched to: slotState non-zero and bit 7 clear, no controller on it
; (controllerMask | heldControllerMask = 0) and no status bit of $C160 (frozen, petrified, spaced out, engulfed, dead). In: X = actor (16-bit), 8-bit A.
; Out: carry clear = available. RTS.
Party_IsCharacterAvailable:
    lda f:actors+Actor::slotState,x
    beq @unavailable
    bmi @unavailable
    lda f:actors+Actor::controllerMask,x
    ora f:actors+Actor::heldControllerMask,x
    bne @unavailable
    rep #$20
    .a16
    lda f:actors+Actor::status,x
    bit #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_ENGULFED|STATUS_DEAD
    sep #$20
    .a8
    bne @unavailable
    clc
    rts
@unavailable:
    sec
    rts

; Resets the field state when a game starts from the file select (Field_StartFromFileSelect): clears
; the event VM words (eventState ... eventReturnPtr), doorMode, screenEffects, fadeDelay, brightness,
; mapChangeFlags, joypadPrevious+1, partyScriptControl, flightSpin (all 16-bit stores: $D0-$D8, $E0-$EB, $F1-$F2 and $FE-$FF end up zero, so also doorWalkMode, fadeDelayReload, fadeTarget, all of joypadPrevious and mapChangeState); flight position flightX/Y =
; $200/$208, flightHeading 0, flightAltitude $44, flightView $80; flightMode bits 7/6 = eventFlags+2
; bits 1/0. Leaves 8-bit A/X. RTL.
Field_ResetState:
    sep #$10
    .i8
    rep #$20
    .a16
    stz z:eventState
    stz z:eventScriptPtr+1
    stz z:eventTriggerActor
    stz z:eventReturnPtr
    stz z:eventReturnPtr+1
    stz z:doorMode
    stz z:screenEffects
    stz z:fadeDelay
    stz z:brightness
    stz z:mapChangeFlags
    stz z:joypadPrevious+1
    stz z:partyScriptControl
    stz z:flightSpin
    lda #$0000
    sta z:flightHeading
    lda #$0044
    sta z:flightAltitude
    lda #$0080
    sta z:flightView
    lda #$0200
    sta z:flightX
    lda #$0208
    sta z:flightY
    sep #$20
    .a8
    lda f:eventFlags+2
    lsr a
    ror a
    ror a
    and #$C0
    sta z:flightMode
    rtl

; Far entry of Map_ApplyDisplaySettings for Map_Load. RTL.
Map_ApplyDisplaySettingsFar:
    jsr Map_ApplyDisplaySettings
    rtl

; Applies the map's display settings: the 9-byte Map_DisplaySettings record of displaySettingByte & $3F
; goes to mosaicShadow, tmShadow, tsShadow, cgadsubShadow, displaySettingByte4, displaySettingBytes56 and
; backdropColour (also colour 0 of bgPaletteShadow and bgPaletteCopy); clears hdmaenShadow, rowDrawRequest (16-bit stores: the byte after each, $2D and columnDrawRequest, too)
; and DASH0-7; writes MOSAIC, TM, TS, CGADSUB from the shadows, clears the window registers (windows
; 0-255), CGWSEL = 2, COLDATA = 0, OBSEL and obselShadow = $63. Leaves 8-bit A/X/Y. RTS.
Map_ApplyDisplaySettings:
    rep #$30
    .a16
    .i16
    lda z:displaySettingByte
    and #$003F
    sta z:displaySettingIndex
    asl a
    asl a
    asl a
    clc
    adc z:displaySettingIndex
    tax
    lda f:Map_DisplaySettings,x
    sta z:mosaicShadow
    lda f:Map_DisplaySettings+2,x
    sta z:tsShadow
    lda f:Map_DisplaySettings+4,x
    sta z:displaySettingByte4
    lda f:Map_DisplaySettings+5,x
    sta z:displaySettingBytes56
    lda f:Map_DisplaySettings+7,x
    sta z:backdropColour
    sta a:bgPaletteShadow
    sta f:bgPaletteCopy
    stz z:hdmaenShadow
    stz z:rowDrawRequest
    stz a:DASH0
    stz a:DASH1
    stz a:DASH2
    stz a:DASH3
    stz a:DASH4
    stz a:DASH5
    stz a:DASH6
    stz a:DASH7
    sep #$30
    .a8
    .i8
    lda z:mosaicShadow
    sta a:MOSAIC
    stz a:W12SEL
    stz a:W34SEL
    stz a:WOBJSEL
    stz a:WBGLOG
    stz a:WOBJLOG
    lda z:tmShadow
    sta a:TM
    lda z:tsShadow
    sta a:TS
    stz a:TMW
    stz a:TSW
    lda #CGWSEL_SUBSCREEN
    sta a:CGWSEL
    lda z:cgadsubShadow
    sta a:CGADSUB
    stz a:COLDATA
    lda #$00
    sta a:WH0
    sta a:WH2
    lda #$FF
    sta a:WH1
    sta a:WH3
    lda #$60
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora #$60
    sta z:obselShadow
    sta a:OBSEL
    rts

; Header byte 4 handler (A = the byte): bits 0-4 -> scrollPreset. Unless mapChangeFlags = $83, moves
; mapHeaderByte4 to prevMapHeaderByte4 and stores the new byte; when bit 5 is set in exactly one of
; the two, returnDoor = lastDoor (set only in the new map) or 0 (set only in the old one). JSL, A 8-bit.
Map_SetHeaderByte4:
    pha
    .a8
    and #$1F
    sta z:scrollPreset
    pla
    xba
    lda z:mapChangeFlags
    cmp #MAP_CHANGE_BG3_SCENE|MAP_CHANGE_KEEP_CAMERA
    beq @done
    lda a:mapHeaderByte4
    rep #$20
    .a16
    sta a:prevMapHeaderByte4
    and #$2020
    beq @done
    cmp #$2020
    beq @done
    eor #$0020
    beq @storeReturnDoor
    lda a:lastDoor
@storeReturnDoor:
    sta a:returnDoor
@done:
    sep #$20
    .a8
    rtl

; Copies spritePaletteSave back to spritePaletteShadow ($100 bytes) after a menu (Field_RunRingMenu,
; Event_EndShopMenu). Needs DB = $7E. Y preserved. Leaves 16-bit A/X/Y. RTL.
Palette_RestoreSprites:
    rep #$30
    .a16
    .i16
    phy
    ldy #$00FE
@copyLoop:
    lda a:.loword(spritePaletteSave),y
    sta a:spritePaletteShadow,y
    dey
    dey
    bpl @copyLoop
    ply
    rtl

; Saves spritePaletteShadow to spritePaletteSave ($100 bytes) for Oam_RemapSpritePalettes.
; Needs DB = $7E. Y preserved. Leaves 16-bit A/X/Y. RTL.
Palette_SaveSprites:
    rep #$30
    .a16
    .i16
    phy
    ldy #$00FE
@copyLoop:
    lda a:spritePaletteShadow,y
    sta a:.loword(spritePaletteSave),y
    dey
    dey
    bpl @copyLoop
    ply
    rtl
