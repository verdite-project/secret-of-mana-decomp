; party/character_init.s
; C1:E06F-C1:E0D7  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Party_InitCharacter

; Sets up one character for the new map: palette (Actor_LoadPalette), type record, Actor_ClearMotionState,
; clears forcedAnimId and attackLevel, facing from doorMode bits 5-6 (when doorMode bit 7; 3 = $82),
; framePieceCount = 1, frameBank = $D2, layerFlags bit 7 from doorOnLayer2 (cameraSaveState layerFlags when
; mapChangeFlags bit 7), and places it at the view's left + $80, top + $72 (wrapped). In: X = actor. RTS.
Party_InitCharacter:
    jsr Actor_LoadPalette
    jsr Object_LoadTypeRecord
    jsl Actor_ClearMotionState
    sep #$20
    .a8
    stz a:.loword(actors+Actor::forcedAnimId),x
    stz a:.loword(actors+Actor::attackLevel),x
    lda z:doorMode
    bpl @setFrameBank
    asl a
    asl a
    rol a
    rol a
    and #$03
    cmp #$03
    bne @storeFacing
    lda #FACING_LEFT
@storeFacing:
    sta a:.loword(actors+Actor::facing),x
@setFrameBank:
    sep #$20
    lda #$01
    sta a:.loword(actors+Actor::framePieceCount),x
    lda #$D2
    sta a:.loword(actors+Actor::frameBank),x
    lda z:doorOnLayer2
    bit z:mapChangeFlags
    bpl @storeLayer
    lda a:.loword(cameraSaveState+CameraSaveState::layerFlags)
@storeLayer:
    and #$80
    sta a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraX1
    ldy z:cameraY1
    bcc @addCentreX
    lda z:cameraX2
    ldy z:cameraY2
@addCentreX:
    clc
    adc #$0080
    cmp z:layer1PixelWidth
    bcc @storeX
    sbc z:layer1PixelWidth
@storeX:
    sta a:.loword(actors+Actor::xPos),x
    tya
    clc
    adc #$0072
    cmp z:layer1PixelHeight
    bcc @storeY
    sbc z:layer1PixelHeight
@storeY:
    sta a:.loword(actors+Actor::yPos),x
    rts
