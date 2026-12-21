; system/screen_restore.s
; C1:FF3A-C2:0000  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Screen_RestoreAfterMenu

; Restores the screen after a menu: with DB = $00, NMI off and forced blank, runs Screen_ReloadState, then
; starts a fade-in (brightness 0, fadeTarget 15, delay 1, screenEffects bit 0) and NMITIMEN = $B1. Keeps
; z:$1F (keptRingCameraShift) across the reload, which overwrites it. RTS.
Screen_RestoreAfterMenu:
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    stz a:NMITIMEN
    lda #INIDISP_BRIGHTNESS_MAX|INIDISP_FORCE_BLANK
    sta a:INIDISP
    lda z:keptRingCameraShift
    pha
    jsr Screen_ReloadState
    rep #$20
    .a16
    lda #$0F00
    sta z:brightness
    lda #$0101
    sta z:fadeDelay
    sep #$20
    .a8
    lda #SCREEN_FX_FADE
    tsb z:screenEffects
    lda #NMITIMEN_GAME
    sta a:NMITIMEN
    pla
    sta z:keptRingCameraShift
    plb
    rts

; Reloads the field screen after a menu: stops HDMA, rewrites the PPU registers from their shadows (MOSAIC, TM,
; TS, CGADSUB, OBSEL, BG1 scroll low bytes), clears the windows and COLDATA, CGWSEL = 2, HTIME $B8, VTIME $C4,
; clears flightMode's low nibble and mapChangeFlags, then Map_SetBgRegisters, Map_ReloadTileGraphics,
; Map_DrawFirstScreenFar, Hud_RebuildFar, Setup_RunPhase2Far (objectSetupMode bit 7), and puts backdropColour
; in colour 0 of bgPaletteShadow and bgPaletteCopy. RTS (the last byte of bank $C1).
Screen_ReloadState:
    stz a:HDMAEN
    stz z:hdmaenShadow
    lda z:mosaicShadow
    sta a:MOSAIC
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
    .a8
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
    lda z:obselShadow
    sta a:OBSEL
    lda #$0F
    trb z:flightMode
    lda z:bg1ScrollX
    sta a:BG1HOFS
    stz a:BG1HOFS
    lda z:bg1ScrollY
    sta a:BG1VOFS
    stz a:BG1VOFS
    lda #$B8
    sta a:HTIMEL
    stz a:HTIMEH
    lda #$C4
    sta a:VTIMEL
    stz a:VTIMEH
    stz z:mapChangeFlags
    jsr Map_SetBgRegisters
    jsl Map_ReloadTileGraphics
    jsl Map_DrawFirstScreenFar
    jsl Hud_RebuildFar
    sep #$20
    bit z:objectSetupMode
    bpl @restoreBackdrop
    rep #$20
    .a16
    jsl Setup_RunPhase2Far
@restoreBackdrop:
    rep #$20
    lda z:backdropColour
    sta a:bgPaletteShadow
    sta f:bgPaletteCopy
    rts
