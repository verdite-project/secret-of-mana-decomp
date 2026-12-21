; combat/item_use.s
; C2:B49C-C2:B517  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Item_BeginUseEffect

; Starts the effect of an item used on a character (Field_StartItemEffect). In: X = item record offset in
; Stats_Items, Y = actor. effectColorSet = record byte 7, effectScriptPtr = word 12, weaponPieceTable =
; word 10; effectState = EFFECT_ON_TARGET; actionKind = $40 after saving it, animCallActive, colorCycle2 (4 bytes),
; animReturnPos, xSpeed and zSpeed in the saved* fields; clears pieceAnimFlags, animCallActive, animDelay,
; frameChanged, weaponOffset, effectPieceCount, colorCycle2 (its low word only), speeds, effectY, effectSpeedX,
; effectMoveDelay; effectX = 1. Needs DB = $7E. Leaves 16-bit A. RTL.
Item_BeginUseEffect:
    sep #$20
    .a8
    lda f:Stats_Items+7,x
    sta a:.loword(actors+Actor::effectColorSet),y
    lda #EFFECT_ON_TARGET
    sta a:.loword(actors+Actor::effectState),y
    lda a:.loword(actors+Actor::actionKind),y
    sta a:.loword(actors+Actor::savedActionKind),y
    lda a:.loword(actors+Actor::animCallActive),y
    sta a:.loword(actors+Actor::savedAnimCallActive),y
    lda #$40
    sta a:.loword(actors+Actor::actionKind),y
    lda #$00
    sta a:.loword(actors+Actor::pieceAnimFlags),y
    sta a:.loword(actors+Actor::animCallActive),y
    sta a:.loword(actors+Actor::animDelay),y
    sta a:.loword(actors+Actor::frameChanged),y
    sta a:.loword(actors+Actor::weaponOffset),y
    sta a:.loword(actors+Actor::effectPieceCount),y
    rep #$20
    .a16
    lda a:.loword(actors+Actor::colorCycle2),y
    sta a:.loword(actors+Actor::savedColorCycle2),y
    lda a:.loword(actors+Actor::colorCycle2+2),y
    sta a:.loword(actors+Actor::savedColorCycle2Hi),y
    lda a:.loword(actors+Actor::animReturnPos),y
    sta a:.loword(actors+Actor::savedAnimReturnPos),y
    lda a:.loword(actors+Actor::xSpeed),y
    sta a:.loword(actors+Actor::savedSpeeds),y
    lda a:.loword(actors+Actor::zSpeed),y
    sta a:.loword(actors+Actor::savedZSpeed),y
    lda f:Stats_Items+12,x
    sta a:.loword(actors+Actor::effectScriptPtr),y
    lda f:Stats_Items+10,x
    sta a:.loword(actors+Actor::weaponPieceTable),y
    lda #$0000
    sta a:.loword(actors+Actor::colorCycle2),y
    sta a:.loword(actors+Actor::xSpeed),y
    sta a:.loword(actors+Actor::zSpeed),y
    sta a:.loword(actors+Actor::effectY),y
    sta a:.loword(actors+Actor::effectSpeedX),y
    sta a:.loword(actors+Actor::effectMoveDelay),y
    inc a
    sta a:.loword(actors+Actor::effectX),y
    rtl
