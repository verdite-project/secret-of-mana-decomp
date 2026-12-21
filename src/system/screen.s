; system/screen.s
; C0:8B05-C0:8C78  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Fade_OutFast, Fade_Out, Fade_Start, Screen_UpdateEffects

; Far wrapper of Fade_OutFast (no static caller).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rtl.
Fade_OutFastFar:
    jsr Fade_OutFast
    rtl

; Fades to black, one step every 2 frames (Screen_UpdateEffects).
; Entered with A 8-bit, X/Y 16-bit (traced); ends with bra Fade_StartWithDelay.
Fade_OutFast:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$00
    sta z:fadeTarget
    ldy #$0201
    bra Fade_StartWithDelay

; Fades to black, one step every 4 frames.
; Entered with A 8-bit, X/Y 16-bit (traced); ends with bra Fade_StartWithDelay.
Fade_Out:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$00
    sta z:fadeTarget
    ldy #$0401
    bra Fade_StartWithDelay

; Fades in to full brightness, one step every 4 frames (no static caller).
; Entered with A 8-bit, X/Y 16-bit (traced); ends with bra Fade_StartWithDelay.
Fade_In:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$0F
    sta z:fadeTarget
    ldy #$0401
    bra Fade_StartWithDelay

; Starts a brightness fade. In: X = start brightness | target << 8, Y = step
; delay | reload << 8, 8-bit A. Sets screenEffects bit 0.
Fade_Start:
    sep #$20
    .a8
    rep #$10
    .i16
    stx z:brightness

; Entry of Fade_Start without setting brightness: fadeDelay/fadeDelayReload = Y,
; screenEffects |= SCREEN_FX_FADE. In: Y = delay | reload << 8 (16-bit index).
Fade_StartWithDelay:
    sty z:fadeDelay
    .a8
    lda #SCREEN_FX_FADE
    tsb z:screenEffects
    rts

; Starts a mosaic sweep (screenEffects bit 1, counter in effectCounter): carry set = grow from size
; 0 to 15 (the mosaic stays on), carry clear = shrink from 15 to 0, after which MOSAIC is
; restored from mosaicShadow. (No static caller.)
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts, 8-bit A/X/Y.
Screen_StartMosaic:
    sep #$30
    .a8
    .i8
    lda #$00
    ror a
    eor #$80
    sta a:effectCounter
    lda #SCREEN_FX_MOSAIC
    tsb z:screenEffects
    rts

; Starts a flashing colour-math effect for $40 frames (screenEffects bit 2, effectCounter) and
; saves brightness in flashSavedBrightness. (No static caller.)
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Screen_StartFlash:
    sep #$30
    .a8
    .i8
    lda #$40
    sta a:effectCounter
    lda z:brightness
    sta a:flashSavedBrightness
    lda #SCREEN_FX_FLASH
    tsb z:screenEffects
    rts

Screen_UnusedRts:
    .byte $60

; Runs the requested screen effects once per frame: bit 0 brightness fade toward fadeTarget, one
; step per fadeDelayReload frames (a fade that ends at 0 leaves brightness = $8F, forced blank);
; bit 1 mosaic sweep (effectCounter); bit 2 flash (white colour math on odd frames; on even
; frames and when effectCounter runs out normal colour math, and the routine returns there);
; bit 3 moves the camera 2 px per axis (Camera_Move) until eventTriggerActor's screen x/y are
; in $7F-$81, returning with carry set after a move; bit 4 decrements colourMathTimer every 4
; frames and at 0 restores TS / CGADSUB from tsShadow / cgadsubShadow (not reached while bit 3 is set).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Screen_UpdateEffects:
    sep #$30
    .a8
    .i8
    lda z:screenEffects
    bne @run
    rts
@run:
    sep #$30
    lda #SCREEN_FX_FADE
    bit z:screenEffects
    beq @mosaic
    dec z:fadeDelay
    bne @mosaic
    lda z:fadeDelayReload
    sta z:fadeDelay
    lda z:brightness
    bpl @compareTarget
    lda #$00
@compareTarget:
    cmp z:fadeTarget
    beq @storeBrightness
    bcc @brighten
    dec a
    bra @storeBrightness
@brighten:
    inc a
@storeBrightness:
    sta z:brightness
    cmp z:fadeTarget
    bne @mosaic
    cmp #$00
    bne @endFade
    lda #$8F
    sta z:brightness
@endFade:
    lda #SCREEN_FX_FADE
    trb z:screenEffects
@mosaic:
    lda #SCREEN_FX_MOSAIC
    bit z:screenEffects
    beq @flash
    lda a:effectCounter
    bpl @positiveCounter
    clc
    adc #$02
    bcc @storeCounter
    lda z:mosaicShadow
    sta a:MOSAIC
    bra @endMosaic
@positiveCounter:
    clc
    adc #$02
    bpl @storeCounter
@endMosaic:
    lda #SCREEN_FX_MOSAIC
    trb z:screenEffects
    bra @recentre
@storeCounter:
    sta a:effectCounter
    bpl @setMosaic
    eor #$FF
@setMosaic:
    asl a
    and #$F0
    ora #$07
    sta a:MOSAIC
@flash:
    lda #SCREEN_FX_FLASH
    bit z:screenEffects
    beq @recentre
    lda a:effectCounter
    beq @flashFrame
    dec a:effectCounter
    bne @flashFrame
    lda #SCREEN_FX_FLASH
    trb z:screenEffects
@normalColourMath:
    lda #CGWSEL_SUBSCREEN
    sta a:CGWSEL
    lda z:cgadsubShadow
    sta a:CGADSUB
    lda #COLDATA_RED|COLDATA_GREEN|COLDATA_BLUE
    sta a:COLDATA
    rts
@flashFrame:
    lda z:frameCounter
    lsr a
    bcc @normalColourMath
    stz a:CGWSEL
    lda #LAYER_BG1|LAYER_BG2|LAYER_BG3|LAYER_BG4
    sta a:CGADSUB
    lda #$FF
    sta a:COLDATA
@recentre:
    lda #SCREEN_FX_RECENTRE
    bit z:screenEffects
    beq @colourMathTimer
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda f:actors+Actor::screenX,x
    stz z:cameraStepX
    cmp #$7F
    bcc @stepX
    cmp #$82
    bcs @stepX
    stz z:cameraStepY
    lda f:actors+Actor::screenY,x
    cmp #$7F
    bcc @stepY
    cmp #$82
    bcs @stepY
    lda #SCREEN_FX_RECENTRE
    trb z:screenEffects
    rts
@stepX:
    bcs @stepRight
    lda #$82
    bra @storeStepX
@stepRight:
    lda #$02
@storeStepX:
    sta z:cameraStepX
    lda f:actors+Actor::screenY,x
    stz z:cameraStepY
    cmp #$7F
    bcc @stepY
    cmp #$82
    bcs @stepY
    bra @move
@stepY:
    bcs @stepDown
    lda #$82
    bra @storeStepY
@stepDown:
    lda #$02
@storeStepY:
    sta z:cameraStepY
@move:
    jsr Camera_Move
    sec
    rts
@colourMathTimer:
    lda #SCREEN_FX_COLOUR_MATH_TIMER
    bit z:screenEffects
    beq @done
    lda z:frameCounter
    and #$03
    bne @return
    dec a:colourMathTimer
    bne @return
    lda #SCREEN_FX_COLOUR_MATH_TIMER
    trb z:screenEffects
    lda z:tsShadow
    sta a:TS
    lda z:cgadsubShadow
    sta a:CGADSUB
    lda #COLDATA_RED|COLDATA_GREEN|COLDATA_BLUE
    sta a:COLDATA
@return:
    rts
@done:
    rts
