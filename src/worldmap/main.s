; worldmap/main.s
; C0:8038-C0:882B  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export WorldMap_Run, WorldMap_LandAndEnterField, WorldMap_EnterFieldAtDestination, WorldMap_Turn
.export WorldMap_ScrollSky, WorldMap_AddVelocity, WorldMap_CalcVelocity, Screen_ForceBlank
.export WorldMap_PollLeaderPads

; World map (Mode 7 flight) main loop; entered with jmp from Field_UpdateMapChange. Calls
; WorldMap_PlaceRoamingSprite, then WorldMap_Restart: blanks the screen, runs WorldMap_Init,
; BGMODE 7, waits two vblanks, NMITIMEN = NMITIMEN_GAME, then once per frame: screen effects,
; flight input, line uploads, Mode 7 matrix, shadow window, Flammie sprite, party OAM
; (World_BuildOam), pads, view fade, spin/sound; sets nmiRequest = $81 and waits for the NMI to
; clear bit 0. Never returns: the field is entered by WorldMap_UpdateSpinAndSound (jmp
; Field_RestartMainLoop), WorldMap_LandAndEnterField or WorldMap_EnterFieldAtDestination.
; Entered with A 8-bit, X/Y 16-bit (traced); ends with bra @frameLoop.
WorldMap_Run:
    jsl WorldMap_PlaceRoamingSprite

; Restart of the world map after the Start overview (jmp from WorldMap_HandleButtons; WorldMap_Run
; falls in here too): S = $01FF, Screen_ForceBlank, WorldMap_Init, BGMODE 7, then the frame
; loop of WorldMap_Run. Sets 16-bit index itself; never returns.
WorldMap_Restart:
    rep #$10
    .i16
    ldx #$01FF
    txs
    jsr Screen_ForceBlank
    jsr WorldMap_Init
    sep #$30
    .a8
    .i8
    lda #$07
    sta a:BGMODE
    ldx #$02
@waitVblank:
    bit a:RDNMI
    bpl @waitVblank
@waitVblankEnd:
    bit a:RDNMI
    bmi @waitVblankEnd
    dex
    bne @waitVblank
    ldx #NMITIMEN_GAME
    stx a:NMITIMEN
    cli
@frameLoop:
    sep #$20
    jsr Screen_UpdateEffects
    jsr WorldMap_UpdateFlight
    jsr WorldMap_PrepareLineUploads
    jsr WorldMap_UpdateMode7
    jsr WorldMap_UpdateShadowWindow
    jsr WorldMap_DrawFlammie
    jsl World_BuildOam
    jsr WorldMap_PollLeaderPads
    jsr WorldMap_UpdateViewFade
    jsr WorldMap_UpdateSpinAndSound
    sep #$20
    lda #NMI_REQUEST_MODE7_LINES|NMI_REQUEST_FRAME
    sta z:nmiRequest
    lda #NMI_REQUEST_FRAME
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    bra @frameLoop

; Per-frame world map housekeeping: advances the animated-tile stream (animTileSource += $80
; bytes) and, when flightMode bit 1 or 2, the reveal stream (revealTileSource += $40), and
; steps the landing or take-off spin (flightSpin: bit 7 = landing, flightHeading += $10 per
; frame; after 64 frames sets flightAltitude = $44, clears shadowWindowState and screenEffects
; and enters the field by jmp Field_RestartMainLoop; bit 6 = take-off, flightHeading -= $10,
; from $7F: after 63 frames (64 steps, the last frame steps twice) sets controllerNewButtons
; bit 5 to switch the view). With neither and
; flightMode bit 6, sends sound command 2 (effect $16) once every 512 frames.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts (except the jmp above).
WorldMap_UpdateSpinAndSound:
    rep #$20
    .a16
    lda z:animTileSource
    clc
    adc #$0080
    ora #$F000
    sta z:animTileSource
    and #$03FF
    clc
    adc #$2C00
    sta z:animTileVram
    sep #$20
    .a8
    lda z:flightMode
    and #$06
    beq @spin
    rep #$20
    .a16
    lda z:revealTileSource
    clc
    adc #$0040
    and #$03FF
    ora #$EC00
    sta z:revealTileSource
    and #$03FF
    clc
    adc #$2800
    sta z:revealTileVram
@spin:
    sep #$30
    .a8
    .i8
    bit z:flightSpin
    bmi @landingSpin
    bvs @takeoffSpin
    bit z:flightMode
    bvc @return
    lda z:frameCounter+1
    bit #$01
    bne @return
    lda z:frameCounter
    bne @return
    lda #$16
    bra @playSound
@return:
    rts
@landingSpin:
    rep #$20
    .a16
    lda z:flightHeading
    clc
    adc #$0010
    and #$03FF
    sta z:flightHeading
    sep #$20
    .a8
    lda z:flightSpin
    inc a
    sta z:flightSpin
    and #$3F
    beq @enterField
    rts
@enterField:
    lda #$00
    sta z:flightSpin
    lda #$00
    sta z:shadowWindowState
    lda #$44
    sta z:flightAltitude
    rep #$10
    .i16
    lda #$00
    sta z:screenEffects
    jmp Field_RestartMainLoop
@takeoffSpin:
    rep #$20
    .a16
    lda z:flightHeading
    sec
    sbc #$0010
    and #$03FF
    sta z:flightHeading
    sep #$20
    .a8
    lda z:flightSpin
    dec a
    sta z:flightSpin
    and #$3F
    beq @switchView
    rts
@switchView:
    lda #$00
    sta z:flightSpin
    lda #$20
    tsb z:controllerNewButtons
    rep #$20
    .a16
    lda z:flightHeading
    sec
    sbc #$0010
    and #$03FF
    sta z:flightHeading
    rts
@playSound:
    sep #$20
    .a8
    sta a:soundOperands
    lda #SOUND_CMD_PLAY_SFX
    sta a:soundCommand
    stz a:soundOperands+1
    lda z:frameCounter+1
    sta a:soundOperands+2
    jsl Sound_Command
    rts

; Landing test: looks up the world map tile under flightX/flightY in worldTileRing and its bit in
; WorldMap_LandingBits (bit clear = can land; tiles $A0-$AE also need flightMode bit 7, $AF
; bit 6). If allowed: with a view fade running (flightView & 3) re-queues the press
; (controllerNewButtons bit 4) and returns; else starts a fade-out when flightView bit 7 is
; clear, sets flightSpin = $80 and falls through into WorldMap_FindLandingDestination.
; Entered with A 8-bit, X/Y 8-bit (traced). Returns with rts when landing is refused.
WorldMap_TryLand:
    sep #$30
    .a8
    .i8
    lda z:flightY+1
    and #$0C
    sta z:landingBitsOffset
    lda z:flightX+1
    lsr a
    lsr a
    and #$03
    ora z:landingBitsOffset
    asl a
    asl a
    asl a
    sta z:landingBitsOffset
    asl a
    clc
    adc z:landingBitsOffset
    xba
    rol a
    and #$01
    xba
    rep #$30
    .a16
    .i16
    sta z:landingBitsOffset
    lda z:flightX
    lsr a
    lsr a
    lsr a
    and #$01FF
    sta z:landingColumn
    lda z:flightY
    lsr a
    lsr a
    and #$00FE
    xba
    ora z:landingColumn
    tax
    lda f:worldTileRing,x
    and #$00FF
    cmp #$00A0
    bcc @lookUpBit
    cmp #$00AF
    bne @notTileAF
    bit z:flightMode-1                  ; 16-bit bit: V = flightMode bit 6
    bvc @cannotLand
    bvs @lookUpBit
@notTileAF:
    bcs @lookUpBit
    bit z:flightMode-1                  ; 16-bit bit: N = flightMode bit 7
    bpl @cannotLand
@lookUpBit:
    sta z:landingTile
    lsr a
    lsr a
    lsr a
    clc
    adc z:landingBitsOffset
    tax
    sep #$20
    .a8
    lda f:WorldMap_LandingBits,x
    sep #$10
    .i8
    sta z:landingBitsByte
    lda z:landingTile
    and #$07
    tax
    lda z:landingBitsByte
    cpx #$00
    beq @testBit
@shiftLoop:
    lsr a
    dex
    bne @shiftLoop
@testBit:
    and #$01
    beq @canLand
@cannotLand:
    rts
@canLand:
    sep #$30
    lda #$03
    bit z:flightView
    beq @startSpin
    lda #$10
    tsb z:controllerNewButtons
    rts
@startSpin:
    lda z:flightView
    bmi @setSpin
    ora #$01
    sta z:flightView
@setSpin:
    lda #$80
    sta z:flightSpin

; Sets mapChangeFlags = 1 and picks the landing destination from bits 8-11 of flightX and
; flightY: index = 16 * the 1024-pixel region (4 x 4, bits 10-11) + the 256-pixel cell in it
; (4 x 4, bits 8-9); falls through into WorldMap_SetDestination with A (16-bit) = that index.
; Entered with A 8-bit, X/Y 8-bit (traced).
WorldMap_FindLandingDestination:
    sep #$30
    .a8
    .i8
    lda #$01
    sta z:mapChangeFlags
    lda z:flightY+1
    and #$0C
    sta z:landingRegionOffset
    lda z:flightX+1
    and #$0C
    lsr a
    lsr a
    ora z:landingRegionOffset
    asl a
    asl a
    asl a
    asl a
    sta z:landingRegionOffset
    stz z:landingRegionOffset+1
    rep #$20
    .a16
    sep #$30
    .a8
    lda z:flightY+1
    and #$03
    asl a
    asl a
    sta z:landingSubRegion
    lda z:flightX+1
    and #$03
    ora z:landingSubRegion
    rep #$30
    .a16
    .i16
    and #$00FF
    clc
    adc z:landingRegionOffset

; Loads destination record A (3 bytes at WorldMap_Destinations + 3 * A): mapId = the first word
; & $1FF, lastDoor = mapId | $8000, doorTargetX = byte 1 >> 1, doorTargetY = byte 2,
; doorMode = $E0. In: A (16-bit) = record index, X 16-bit. Uses destinationIndex (z:$00). Returns with rts.
WorldMap_SetDestination:
    sta z:destinationIndex
    lda z:destinationIndex
    asl a
    adc z:destinationIndex
    tax
    lda f:WorldMap_Destinations,x
    .a16
    and #$01FF
    sta z:mapId
    ora #$8000
    sta a:lastDoor
    sep #$20
    .a8
    lda f:WorldMap_Destinations+1,x
    lsr a
    sta z:doorTargetX
    lda f:WorldMap_Destinations+2,x
    sta z:doorTargetY
    lda #$E0
    sta z:doorMode
    rts

; Lands: destination from the region under Flammie, mapChangeFlags = 0, then
; resets the stack and enters the field main loop. Does not return.
; Entered with A 16-bit, X/Y 8-bit (traced); ends with jmp Field_RunMainLoop.
WorldMap_LandAndEnterField:
    jsr WorldMap_FindLandingDestination
    sep #$20
    .a8
    stz z:mapChangeFlags

; Resets the stack to $01FF and jumps to Field_RunMainLoop.
Field_RestartMainLoop:
    rep #$10
    .i16
    ldx #$01FF
    txs
    sep #$20
    .a8
    jmp Field_RunMainLoop

; Far target (jml from WorldMap_DrawRoamingSprite): In: A (16-bit) = destination record. Sets it
; (WorldMap_SetDestination) and enters Field_RunMainLoop. Does not return.
; Entered with A 16-bit, X/Y 16-bit (traced); ends with jmp Field_RunMainLoop.
WorldMap_EnterFieldAtDestination:
    jsr WorldMap_SetDestination
    jmp Field_RunMainLoop

; If a landing spin is pending at start-up (flightSpin bit 7), clears it and
; starts the scripted flight (WorldMap_StartAutoFlight).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_StartAutoFlightIfPending:
    sep #$20
    .a8
    lda z:flightSpin
    bpl @return
    stz z:flightSpin
    jmp WorldMap_StartAutoFlight
@return:
    rts

; View-switch fade. With no fade running, stores e + e / 2 + 8, e = ~(flightAltitude + $1F) / 8, in byte 4
; of horizonFadeHdma, the low byte of the address its fade rows start from (where in
; horizonFadeLevels they begin). Fading in (flightView bit 1): viewFadeBrightness += 1; at 16 the
; fade-in ends and MOSAIC = 0. Fading out (bit 0): viewFadeBrightness -= 2; when it would go
; below 0, flightView ^= $83 (view bit 7 toggles, fade-out ends, fade-in starts), clears
; flightNoViewSwitch bit 7 when the new view has bit 7 and reloads the Flammie pose.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts, A and X/Y 8-bit (sep #$30).
WorldMap_UpdateViewFade:
    sep #$30
    .a8
    .i8
    lda #$03
    and z:flightView
    bne @fading
    lda #$1F
    clc
    adc z:flightAltitude
    eor #$FF
    lsr a
    lsr a
    lsr a
    sta z:altitudeEighth
    lsr a
    clc
    adc z:altitudeEighth
    adc #$08
    sta a:horizonFadeHdma+4
    rts
@fading:
    lsr a
    bcs @fadingOut
    lda z:viewFadeBrightness
    clc
    adc #$01
    cmp #$10
    bcc @storeBrightness
    lda #$02
    eor z:flightView
    sta z:flightView
    lda #$00
    sta a:MOSAIC
    rts
@storeBrightness:
    sta z:viewFadeBrightness
    rts
@fadingOut:
    lda z:viewFadeBrightness
    sec
    sbc #$02
    bcs @storeBrightness
    lda #$83
    eor z:flightView
    sta z:flightView
    and z:flightNoViewSwitch
    bpl @reloadPose
    lda #$80
    trb z:flightNoViewSwitch
@reloadPose:
    jsr WorldMap_SetFlammiePoseNow
    rts

; Sets up the world map: WorldMap_UploadCompassTiles, clears direct page $02-$CF, BG12NBA /
; BG1SC / BG2SC, speed limits, tile stream pointers, H/V IRQ position ($84, $60), a pending
; auto-flight (WorldMap_StartAutoFlightIfPending), sky columns, WorldMap_InitDisplay,
; WorldMap_BuildHorizonHdma, World_LoadGraphics, the initial view, Flammie sprites, the NMI/IRQ
; trampolines, the shadow window, Fade_Start (X = $0F00, Y = $0401) and WorldMap_PlayMusic.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_Init:
    jsl WorldMap_UploadCompassTiles
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$CE
    lda #$0000
@clearDirectPage:
    sta z:lowDirectPage,x
    dex
    dex
    bne @clearDirectPage
    lda #$2000
    sta z:layer1PixelHeight
    ldx #$44
    stx a:BG12NBA
    ldx #$51
    stx a:BG1SC
    ldx #$59
    stx a:BG2SC
    lda #$8024
    sta z:speedLimitForward
    ldx #$FF
    stx z:speedDivisor
    lda z:frameCounter+1
    ora #$0001
    sta z:frameCounter+1
    lda #$2C00
    sta z:animTileVram
    lda #$F000
    sta z:animTileSource
    lda #$EC00
    sta z:revealTileSource
    lda #$2800
    sta z:revealTileVram
    ldx #$84
    stx a:HTIMEL
    ldx #$00
    stx a:HTIMEH
    ldx #$60
    stx a:VTIMEL
    ldx #$00
    stx a:VTIMEH
    jsr WorldMap_StartAutoFlightIfPending
    jsr WorldMap_InitSkyColumns
    jsr WorldMap_InitDisplay
    jsl WorldMap_BuildHorizonHdma
    jsl World_LoadGraphics
    jsr WorldMap_DrawInitialView
    jsr WorldMap_InitFlammieSprite
    jsr WorldMap_InstallInterruptVectors
    jsr WorldMap_InitShadowWindow
    rep #$10
    .i16
    ldx #$0F00
    ldy #$0401
    jsr Fade_Start
    jsl WorldMap_PlayMusic
    rts

; Copies the two jml instructions at WorldMap_NmiTrampoline to nmiVector ($0100)
; and $0104, so the native NMI and IRQ vectors reach WorldMap_Nmi / WorldMap_Irq.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_InstallInterruptVectors:
    sep #$30
    .a8
    .i8
    ldx #$07
@copyLoop:
    lda a:.loword(WorldMap_NmiTrampoline),x
    sta a:nmiVector,x
    dex
    bpl @copyLoop
    rts

; Not called: copied to $0100 by WorldMap_InstallInterruptVectors (NMI).
WorldMap_NmiTrampoline:
    .byte $5C
    .faraddr WorldMap_Nmi

; Not called: copied to $0104 by WorldMap_InstallInterruptVectors (IRQ).
WorldMap_IrqTrampoline:
    .byte $5C
    .faraddr WorldMap_Irq

; Display set-up for the world map: lastCellX/Y = flight position & ~7, BG1 scroll, colour math
; (CGWSEL 2, CGADSUB $21 with a copy in z:$2A, COLDATA $E0, TS 2), WorldMap_InitHdma, and
; the first words of the perspective tables (perspM7ALines0/1 = $7F00, perspM7BLines0 and
; perspM7CLines0 = 0).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_InitDisplay:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:flightX
    and #$FFF8
    sta z:lastCellX
    lda z:flightY
    and #$FFF8
    sta z:lastCellY
    jsr WorldMap_CalcBg1Scroll
    ldx #CGWSEL_SUBSCREEN
    stx a:CGWSEL
    ldx #LAYER_BG1|CGADSUB_BACKDROP
    stx a:CGADSUB
    stx z:$2A
    ldx #COLDATA_RED|COLDATA_GREEN|COLDATA_BLUE
    stx a:COLDATA
    ldx #LAYER_BG2
    stx a:TS
    jsl WorldMap_InitHdma
    lda #$0000
    sta a:perspM7BLines0
    sta a:perspM7CLines0
    lda #$7F00
    sta a:perspM7ALines0
    sta a:perspM7ALines1
    rts

; Per-frame flight control. Scripted flight (autoFlightActive) runs WorldMap_RunAutoFlight; during
; a landing/take-off spin or with flightFrozen it returns at once; otherwise altitude (A/B),
; turning (Left/Right), speed and movement (Up/Down) and the buttons. Both paths end in
; WorldMap_CalcBg1Scroll (bra, or by falling through into it).
; Entered with A 16-bit, X/Y 8-bit (traced).
WorldMap_UpdateFlight:
    sep #$30
    .a8
    .i8
    lda z:autoFlightActive
    beq @manual
    jsr WorldMap_RunAutoFlight
    bra WorldMap_CalcBg1Scroll
@manual:
    lda #$C0
    and z:flightSpin
    ora z:flightFrozen
    beq @control
    rts
@control:
    jsr WorldMap_UpdateAltitude
    jsr WorldMap_Turn
    jsr WorldMap_MoveForward
    jsr WorldMap_HandleButtons

; BG1 (Mode 7) scroll from the position: bg1HScroll = (flightX & $3FF) - $80,
; bg1VScroll = (flightY & $3FF) - $70; the old H value goes to bg1HScrollPrev
; for the horizon IRQ.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_CalcBg1Scroll:
    rep #$20
    .a16
    sep #$10
    .i8
    lda z:bg1HScroll
    sta z:bg1HScrollPrev
    lda z:flightX
    and #$03FF
    sec
    sbc #$0080
    sta z:bg1HScroll
    lda z:flightY
    and #$03FF
    sec
    sbc #$0070
    sta z:bg1VScroll
    rts

; Turning with Left/Right (pad high byte bits 1/0): Left adds 4 to flightHeading (2 while
; moveDirection is Down), scrolls the sky with X = 0 and sets turnDirection = $80; Right
; subtracts, scrolls with X = $20, turnDirection = 1. After release, turns on for a few frames by
; 2 (turnHold / turnRamp), not in a view with flightView bit 7; turnDirection = 0 once no turn is applied.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts, 8-bit index.
WorldMap_Turn:
    sep #$30
    .a8
    .i8
    lda z:joypadHeld+1
    and #.hibyte(JOY_RIGHT|JOY_LEFT)
    beq @notTurning
    sta z:turnHold
    ldy #$04
    ldx z:moveDirection
    cpx #.hibyte(JOY_DOWN)
    bne @checkRamp
    ldy #$02
@checkRamp:
    ldx z:turnRamp
    bne @applyTurn
    ldx #$08
    stx z:turnRamp
@applyTurn:
    and #$01
    rep #$20
    .a16
    bne @decreaseHeading
    tya
    clc
    adc z:flightHeading
    and #$03FF
    sta z:flightHeading
    ldx #$00
    jsr WorldMap_ScrollSky
    ldx #$80
    stx z:turnDirection
    bra @return
@decreaseHeading:
    tya
    eor #$FFFF
    sec
    adc z:flightHeading
    and #$03FF
    sta z:flightHeading
    sty z:turnStepCopy
    ldx #$20
    jsr WorldMap_ScrollSky
    ldx #$01
    stx z:turnDirection
@return:
    rts
@notTurning:
    .a8
    lda #$00
    sta z:turnDirection
    lda z:turnRamp
    beq @stopped
    lda z:turnHold
    clc
    adc #$08
    sta z:turnHold
    and z:turnRamp
    beq @stopped
    asl z:turnRamp
    bit z:flightView
    bmi @stopped
    lda z:turnHold
    ldy #$02
    bra @applyTurn
@stopped:
    rts

; Scrolls the two sky layers one step and queues the BG column that came into view. In: X (8-bit)
; = 0 to scroll left (skyScrollX decreases), else right; X is also added to the column index
; (callers pass $20, the column at the right edge). Y = 4 for full speed ($700 / $500 per frame
; in 1/256 pixel), anything else half. Updates skyScrollX and skyScroll2X and sets
; skyColumnSource/Vram and sky2ColumnSource/Vram (source 0 = no new column). Uses z:$00-$05 (skyScrollDir,
; skyScrollStep, sky2ScrollStep).
WorldMap_ScrollSky:
    rep #$20
    .a16
    stx z:skyScrollDir
    lda #$0700
    sta z:skyScrollStep
    lda #$0500
    sta z:sky2ScrollStep
    .i8
    cpy #$04
    beq @scroll
    lsr z:skyScrollStep
    lsr z:sky2ScrollStep
@scroll:
    ldx z:skyScrollDir
    bne @scrollRight
    lda z:skyScrollX
    sec
    sbc z:skyScrollStep
    sta z:skyScrollX
    bcs @checkColumn
    dec z:skyScrollX+2
    bra @checkColumn
@scrollRight:
    lda z:skyScrollX
    clc
    adc z:skyScrollStep
    sta z:skyScrollX
    bcc @checkColumn
    inc z:skyScrollX+2
@checkColumn:
    lda z:skyScrollX+1
    and #$01F8
    cmp z:skyDrawnColumn
    bne @newColumn
    stz z:skyColumnSource
    bra @layer2
@newColumn:
    sta z:skyDrawnColumn
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    adc z:skyScrollDir
    and #$3F
    cmp #$20
    rep #$20
    .a16
    ora #$5000
    bcc @storeVram
    and #$001F
    ora #$5400
@storeVram:
    sta z:skyColumnVram
    sep #$20
    .a8
    lda z:skyScrollDir
    bne @columnRight
    lda z:skyColumnIndex
    sec
    sbc #$01
    bcs @storeLeftIndex
    adc #$E0
@storeLeftIndex:
    sta z:skyColumnIndex
    bra @setSource
@columnRight:
    lda z:skyColumnIndex
    inc a
    cmp #$E0
    bcc @storeRightIndex
    sbc #$E0
@storeRightIndex:
    sta z:skyColumnIndex
    clc
    adc z:skyScrollDir
    cmp #$E0
    bcc @setSource
    sbc #$E0
@setSource:
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    adc #.loword(WorldMap_SkyColumns)
    sta z:skyColumnSource
@layer2:
    ldx #$A0
    stx a:WRMPYB
    ldx z:skyScrollDir
    bne @scroll2Right
    lda z:skyScroll2X
    sec
    sbc z:sky2ScrollStep
    sta z:skyScroll2X
    bcs @checkColumn2
    dec z:skyScroll2X+2
    bra @checkColumn2
@scroll2Right:
    lda z:skyScroll2X
    clc
    adc z:sky2ScrollStep
    sta z:skyScroll2X
    bcc @checkColumn2
    inc z:skyScroll2X+2
@checkColumn2:
    lda z:skyScroll2X+1
    and #$01F8
    cmp z:sky2DrawnColumn
    bne @newColumn2
    stz z:sky2ColumnSource
    rts
@newColumn2:
    sta z:sky2DrawnColumn
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    adc z:skyScrollDir
    and #$3F
    cmp #$20
    rep #$20
    .a16
    ora #$5800
    bcc @storeVram2
    and #$001F
    ora #$5C00
@storeVram2:
    sta z:sky2ColumnVram
    sep #$20
    .a8
    lda z:skyScrollDir
    bne @column2Right
    lda z:sky2ColumnIndex
    sec
    sbc #$01
    bcs @storeLeftIndex2
    adc #$A0
@storeLeftIndex2:
    sta z:sky2ColumnIndex
    bra @setSource2
@column2Right:
    lda z:sky2ColumnIndex
    inc a
    cmp #$A0
    bcc @storeRightIndex2
    sbc #$A0
@storeRightIndex2:
    sta z:sky2ColumnIndex
    clc
    adc z:skyScrollDir
    cmp #$A0
    bcc @setSource2
    sbc #$A0
@setSource2:
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    adc #.loword(WorldMap_Sky2Columns)
    sta z:sky2ColumnSource
    rts

; Rounds flightHeading down to a multiple of 4 and sets the sky column indices from it
; (skyColumnIndex = (~heading >> 2) * $E0 >> 8, sky2ColumnIndex the same with $A0).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_InitSkyColumns:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:flightHeading
    and #$03FC
    sta z:flightHeading
    eor #$03FF
    lsr a
    lsr a
    sep #$20
    .a8
    sta a:WRMPYA
    lda #$E0
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
    sta z:skyColumnIndex
    lda #$A0
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
    sta z:sky2ColumnIndex
    rts

; Altitude: A held climbs, B held descends (flightAltitude), 2 per frame (1 below $30, and
; below $20, unless A is held, only on some frames), with a short coast after release (altitudeCoast /
; altitudeCoastMask). Climbing to $E0 or more turns into a descent. Going below $2B in the
; perspective view (flightView bit 7 clear, no fade running) sets lowFlightViewSwitch bit 4 and
; jumps to WorldMap_StartViewFade; below $10 in the overhead view it jumps to WorldMap_TryLand
; (altitude not stored). Climbing back to $32+ clears lowFlightViewSwitch bit 4 and, if it was
; set, re-queues controllerNewButtons bit 4.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UpdateAltitude:
    sep #$30
    .a8
    .i8
    ldy #$02
    bit z:joypadHeld
    bpl @notClimbing
    lda z:flightAltitude
    cmp #$30
    bcs @readButtons
    dey
    bra @readButtons
@notClimbing:
    lda z:flightAltitude
    cmp #$30
    bcs @readButtons
    dey
    cmp #$20
    bcs @readButtons
    lsr a
    lsr a
    and #$03
    eor #$03
    ora #$01
    and z:frameCounter
    beq @readButtons
    rts
@readButtons:
    bit z:joypadHeld
    bmi @climb
    bit z:joypadHeld+1
    bmi @descend
    lda z:altitudeCoastMask
    beq @return
    lda z:altitudeCoast
    clc
    adc #$04
    sta z:altitudeCoast
    and z:altitudeCoastMask
    beq @return
    asl z:altitudeCoastMask
    dey
    bpl @coastDirection
    ldy #$00
@coastDirection:
    lda #$01
    bit z:altitudeCoast
    bne @raise
    beq @lower
@return:
    rts
@climb:
    lda #$04
    sta z:altitudeCoastMask
    lda #$01
    sta z:altitudeCoast
@raise:
    tya
    clc
    adc z:flightAltitude
    sta z:flightAltitude
    cmp #$32
    bcc @done
    cmp #$E0
    bcc @highEnough
@descend:
    lda #$04
    sta z:altitudeCoastMask
    lda #$02
    sta z:altitudeCoast
@lower:
    tya
    eor #$FF
    inc a
    clc
    adc z:flightAltitude
    cmp #$2B
    bcs @storeAltitude
    bit z:flightView
    bpl @perspectiveLow
    cmp #$10
    bcc @tryLand
@storeAltitude:
    sta z:flightAltitude
@done:
    rts
@tryLand:
    jmp WorldMap_TryLand
@perspectiveLow:
    lda #$03
    bit z:flightView
    beq @startViewFade
    rts
@startViewFade:
    lda #$10
    tsb z:lowFlightViewSwitch
    jmp WorldMap_StartViewFade
@highEnough:
    lda #$10
    trb z:lowFlightViewSwitch
    beq @noRequeue
    ora z:controllerNewButtons
    sta z:controllerNewButtons
@noRequeue:
    rts

; Updates the speed (WorldMap_UpdateSpeed), then moves Flammie: with moveDirection bit 2 (Down)
; flightX/Y += velocityX/Y, otherwise -= (WorldMap_SubtractVelocity); then requests a row /
; column upload when the 8-pixel cell changes (WorldMap_RequestLineUploads).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_MoveForward:
    jsr WorldMap_UpdateSpeed
    sep #$30
    .a8
    .i8
    ldx #$00
    txy
    lda z:moveDirection
    and #.hibyte(JOY_DOWN)
    rep #$20
    .a16
    beq WorldMap_SubtractVelocity

; Entry: flightX/Y += velocityX/Y, then WorldMap_RequestLineUploads (also used by the scripted
; flight). 16-bit A, 8-bit index; expects X = Y = 0 (the "no change" request values).
WorldMap_AddVelocity:
    lda z:flightY
    clc
    adc z:velocityY
    sta z:flightY
    lda z:flightX
    clc
    adc z:velocityX
    sta z:flightX
    bra WorldMap_RequestLineUploads

; Entry: flightX/Y -= velocityX/Y (moveDirection without Down, i.e. forward), then falls into
; WorldMap_RequestLineUploads. 16-bit A, 8-bit index, X = Y = 0.
WorldMap_SubtractVelocity:
    lda z:flightY
    sec
    sbc z:velocityY
    sta z:flightY
    lda z:flightX
    sec
    sbc z:velocityX
    sta z:flightX

; Sets columnDrawRequest / rowDrawRequest when flightX / flightY & ~7 differ from lastCellX /
; lastCellY (and updates those): 1 = the coordinate grew, 2 = it shrank, decided from the cmp: 2 when
; new - last is negative as a signed 16-bit value; else 1 when new >= last unsigned or the new cell is 0;
; else 2. In: X = Y = 0 (stored unchanged when the cell is the same). Out: X = column request,
; Y = row request.
WorldMap_RequestLineUploads:
    lda z:flightX
    .a16
    and #$FFF8
    cmp z:lastCellX
    beq @checkY
    sta z:lastCellX
    bmi @columnBack
    .i8
    ldx #$01
    bcs @checkY
    cmp #$0000
    beq @checkY
@columnBack:
    ldx #$02
@checkY:
    lda z:flightY
    and #$FFF8
    cmp z:lastCellY
    beq @store
    sta z:lastCellY
    bmi @rowBack
    ldy #$01
    bcs @store
    cmp #$0000
    beq @store
@rowBack:
    ldy #$02
@store:
    stx z:columnDrawRequest
    sty z:rowDrawRequest
    rts

; Speed from Up/Down (pad high byte bits 2-3): speedDivisor goes down by 3 to the
; limit for the direction (faster) while held, up by 4 to $FF (stopped) when
; released; a reversal first brakes by 8, then sets moveDirection and the pose.
; Entered with A 16-bit, X/Y 8-bit (traced); falls through into the next routine.
WorldMap_UpdateSpeed:
    sep #$30
    .a8
    .i8
    lda z:joypadHeld+1
    and #.hibyte(JOY_DOWN|JOY_UP)
    bne @held
    lda z:speedDivisor
    cmp #$FF
    bne @slowDown
@stop:
    lda #$00
    sta z:velocityX
    sta z:velocityX+1
    sta z:velocityY
    sta z:velocityY+1
    rts
@slowDown:
    clc
    adc #$04
    bcc @storeSlower
    lda #$FF
    sta z:speedDivisor
    bra @stop
@storeSlower:
    sta z:speedDivisor
    bra WorldMap_CalcVelocity
@held:
    cmp z:moveDirection
    beq @accelerate
    ldx z:speedDivisor
    cpx #$FF
    beq @reverse
    lda z:speedDivisor
    clc
    adc #$08
    bcc @storeBrake
    lda #$FF
@storeBrake:
    sta z:speedDivisor
    bra WorldMap_CalcVelocity
@reverse:
    sta z:moveDirection
    pha
    jsr WorldMap_SelectFlammiePose
    pla
@accelerate:
    sep #$30
    ldx z:speedLimitBack
    and #.hibyte(JOY_DOWN)
    bne @haveLimit
    ldx z:speedLimitForward
@haveLimit:
    stx z:speedLimit
    lda z:speedDivisor
    cmp z:speedLimit
    beq WorldMap_CalcVelocity
    lda z:speedDivisor
    sec
    sbc #$03
    cmp z:speedLimit
    bcs @storeSpeed
    lda z:speedLimit
@storeSpeed:
    sta z:speedDivisor

; Velocity on the hardware divider: velocityY = (cosValue + velRemainderY) / speedDivisor,
; velocityX = (sinValue + velRemainderX) / speedDivisor, the remainders kept for the next frame;
; signs from the heading quadrant (flightHeading bits 8-9). In: 8-bit X (speedDivisor is
; written with stx). Out: velocityX, velocityY; returns with 16-bit index. The Y quotient is read
; with the 8-bit Y (its low byte only), the X quotient as 16 bits.
WorldMap_CalcVelocity:
    rep #$20
    .a16
    lda z:velRemainderY
    clc
    adc z:cosValue
    sta a:WRDIVL
    ldx z:speedDivisor
    stx a:WRDIVB
    nop
    nop
    lda z:velRemainderX
    clc
    adc z:sinValue
    pha
    ldy a:RDDIVL
    lda a:RDMPYL
    sta z:velRemainderY
    pla
    sta a:WRDIVL
    ldx z:speedDivisor
    stx a:WRDIVB
    rep #$10
    .i16
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldx a:RDDIVL
    lda a:RDMPYL
    sta z:velRemainderX
    lda #$0200
    bit z:flightHeading
    beq @firstHalf
    lda #$0100
    bit z:flightHeading
    beq @quadrant2
    bne @quadrant3
@firstHalf:
    lda #$0100
    bit z:flightHeading
    bne @quadrant1
    sty z:velocityY
    stx z:velocityX
    rts
@quadrant1:
    tya
    eor #$FFFF
    inc a
    sta z:velocityY
    stx z:velocityX
    rts
@quadrant2:
    tya
    eor #$FFFF
    inc a
    sta z:velocityY
    txa
    eor #$FFFF
    inc a
    sta z:velocityX
    rts
@quadrant3:
    sty z:velocityY
    txa
    eor #$FFFF
    inc a
    sta z:velocityX
    rts

; Buttons in flight (controllerNewButtons): L or R toggles the view (unless flightNoViewSwitch);
; Select is cleared and ignored; Start opens the world overview (Globe_Show, which returns when the
; player leaves it), pushes the roaming sprite (WorldMap_PushRoamingSprite) and restarts the world
; map (WorldMap_Restart). Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_HandleButtons:
    sep #$30
    .a8
    .i8
    lda #$10
    ora #$20
    trb z:controllerNewButtons
    beq @testSelect
    bit z:flightNoViewSwitch
    bmi @testSelect
    jsr WorldMap_RequestViewToggle
@testSelect:
    lda #$02
    trb z:controllerNewButtons
    beq @testStart
@testStart:
    lda #$01
    trb z:controllerNewButtons
    beq WorldMap_HandleButtonsReturn
    jsr Globe_Show
    jsl WorldMap_PushRoamingSprite
    jmp WorldMap_Restart

WorldMap_UnusedRts1:
    .byte $60

; The rts of WorldMap_HandleButtons, reached when Start was not pressed.
WorldMap_HandleButtonsReturn:
    rts

; L/R: in the overhead view only at altitude $20 or more; if a view fade is already
; running re-queues the press (controllerNewButtons bit 4), else branches into
; WorldMap_StartViewFade (the next routine), which starts the switch.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_RequestViewToggle:
    bit z:flightView
    bpl @startFade
    lda z:flightAltitude
    .a8
    cmp #$20
    bcc @return
@startFade:
    lda #$03
    bit z:flightView
    beq WorldMap_StartViewFade
    lda #$10
    tsb z:controllerNewButtons
@return:
    rts

; Starts the view-switch fade out: flightView bit 0, viewFadeBrightness = 14.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_StartViewFade:
    sep #$30
    .a8
    .i8
    lda z:flightView
    ora #$01
    sta z:flightView
    lda #$0E
    sta z:viewFadeBrightness
    rts

; Forced blank: INIDISP = $8F, NMITIMEN = 1 (only auto-joypad), HDMA off, windows
; off. 8-bit A and X on exit.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Screen_ForceBlank:
    sep #$30
    .a8
    .i8
    lda #INIDISP_BRIGHTNESS_MAX|INIDISP_FORCE_BLANK
    sta a:INIDISP
    lda #NMITIMEN_JOYPAD
    sta a:NMITIMEN
    stz a:HDMAEN
    stz a:W12SEL
    stz a:W34SEL
    stz a:WOBJSEL
    stz a:WOBJSEL
    rts

; Reads the pads for the actor eventTriggerActor drives. If its controllerMask has bit 1 (bit 2),
; first moves pending controllerNewButtons into controller 2's (3's) byte, runs Joypad_Poll, then
; copies that controller's new presses and held word over controller 1's (controllerNewButtons,
; joypadHeld).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts, 16-bit index.
WorldMap_PollLeaderPads:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda f:actors+Actor::controllerMask,x
    bit #$02
    bne @saveController2
    bit #$04
    beq @poll
    lda z:controllerNewButtons
    sta z:controllerNewButtons+2
    bra @poll
@saveController2:
    lda z:controllerNewButtons
    sta z:controllerNewButtons+1
@poll:
    jsr Joypad_Poll
    sep #$20
    rep #$10
    ldx z:eventTriggerActor
    lda f:actors+Actor::controllerMask,x
    bit #$02
    bne @useController2
    bit #$04
    beq @done
    lda z:controllerNewButtons+2
    sta z:controllerNewButtons
    lda z:joypadHeld+4
    sta z:joypadHeld
    lda z:joypadHeld+5
    sta z:joypadHeld+1
@done:
    rts
@useController2:
    lda z:controllerNewButtons+1
    sta z:controllerNewButtons
    lda z:joypadHeld+2
    sta z:joypadHeld
    lda z:joypadHeld+3
    sta z:joypadHeld+1
    rts
