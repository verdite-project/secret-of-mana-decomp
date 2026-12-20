; engine/engine_c08000.s
; C0:8000-C0:900A  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Joy_PollFar, Reset_Entry, Field_StartFromFileSelect, WorldMap_Run
.export WorldMap_EnterFieldAtDestination, WorldMap_Turn, WorldMap_ScrollSky, WorldMap_CalcVelocity
.export Screen_ForceBlank, Joy_PollForLeader, WorldMap_UploadSkyColumns, Fade_OutFast, Fade_Out
.export Fade_Start, Screen_UpdateEffects

; Far wrapper of Joy_PollSaveRegs: reads the pads and updates joypadHeld and
; controllerNewButtons. Called with jsl from the menu code.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rtl.
Joy_PollFar:
    jsr Joy_PollSaveRegs
    rtl

; Emulation-mode RESET vector target (and the target of the event op that
; resets the game): native mode, 8-bit A/X/Y, jml to the boot code in bank $C1.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jml Boot_ResetFar.
Reset_Entry:
    clc
    xce
    sep #$30
    .a8
    .i8
    jml Boot_ResetFar

; Entered with jml from the file-select screen once a game is chosen. In: A (16-bit) = door
; number of the save. Resets the stack (S = $01FF), D = 0, DB = 0, runs Ppu_ResetRegisters and
; Field_ResetState, triggers event A | $0800 (the door the save was made at), sets
; mapChangeState = 0, doorMode = $A0, and enters Field_RunMainLoop. Does not return.
Field_StartFromFileSelect:
    rep #$30
    .a16
    .i16
    ldx #$01FF
    txs
    pha
    lda #$0000
    tcd
    sep #$20
    .a8
    pha
    plb
    jsl Ppu_ResetRegisters
    jsl Field_ResetState
    rep #$30
    .a16
    pla
    ora #$0800
    jsl Event_TriggerFar
    sep #$20
    .a8
    stz z:mapChangeState
    lda #$A0
    sta z:doorMode
    jmp Field_RunMainLoop

; World map (Mode 7 flight) main loop; entered with jmp from Field_UpdateMapChange. Calls
; WorldMap_OrbitRoamingSprite, then WorldMap_Restart: blanks the screen, runs WorldMap_Init,
; BGMODE 7, waits two vblanks, NMITIMEN = NMITIMEN_GAME, then once per frame: screen effects,
; flight input, line uploads, Mode 7 matrix, shadow window, Flammie sprite, party OAM
; (World_BuildOam), pads, view fade, spin/sound; sets nmiRequest = $81 and waits for the NMI to
; clear bit 0. Never returns: the field is entered by WorldMap_UpdateSpinAndSound (jmp
; Field_RestartMainLoop) or WorldMap_LandAndEnterField.
; Entered with A 8-bit, X/Y 16-bit (traced); ends with bra @frameLoop.
WorldMap_Run:
    jsl WorldMap_OrbitRoamingSprite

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
    jsr Joy_PollForLeader
    jsr WorldMap_UpdateViewFade
    jsr WorldMap_UpdateSpinAndSound
    sep #$20
    lda #$81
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
; after 64 frames sets controllerNewButtons bit 5 to switch the view). With neither and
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
    lda #$02
    sta a:soundCommand
    stz a:soundOperands+1
    lda z:frameCounter+1
    sta a:soundOperands+2
    jsl Sound_Command
    rts

; Landing test: looks up the world map tile under flightX/flightY in worldTileRing and its bit in
; WorldMap_LandingBits (bit clear = can land; tiles $A0-$AE also need screenEffects bit 7, $AF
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
    bit z:screenEffects
    bvc @cannotLand
    bvs @lookUpBit
@notTileAF:
    bcs @lookUpBit
    bit z:screenEffects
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
; doorMode = $E0. In: A (16-bit) = record index, X 16-bit. Uses z:$00. Returns with rts.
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

; View-switch fade. With no fade running, stores a line count derived from flightAltitude in
; byte 4 of horizonFadeHdma. Fading in (flightView bit 1): viewFadeBrightness += 1; at 16 the
; fade-in ends and MOSAIC = 0. Fading out (bit 0): viewFadeBrightness -= 2; when it would go
; below 0, flightView ^= $83 (view bit 7 toggles, fade-out ends, fade-in starts), clears
; flightNoViewSwitch bit 7 when the new view has bit 7 and reloads the Flammie pose.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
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
    ldx #$02
    stx a:CGWSEL
    ldx #$21
    stx a:CGADSUB
    stx z:$2A
    ldx #$E0
    stx a:COLDATA
    ldx #$02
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
; 2 (turnHold / turnRamp), not in a view with flightView bit 7; turnDirection = 0 then.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts, 8-bit index.
WorldMap_Turn:
    sep #$30
    .a8
    .i8
    lda z:joypadHeld+1
    and #$03
    beq @notTurning
    sta z:turnHold
    ldy #$04
    ldx z:moveDirection
    cpx #$04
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
; skyColumnSource/Vram and sky2ColumnSource/Vram (source 0 = no new column). Uses z:$00-$05.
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
; below $20 only on some frames), with a short coast after release (altitudeCoast /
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
    and #$04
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
; lastCellY (and updates those): 1 = the coordinate grew, 2 = it shrank (or the new cell is
; negative). In: X = Y = 0 (stored unchanged when the cell is the same). Out: X = column request,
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
    and #$0C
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
    and #$04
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
; written with stx). Out: velocityX, velocityY; returns with 16-bit index.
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

; L/R: in the overhead view only above altitude $20; if a view fade is already
; running re-queues the press (controllerNewButtons bit 4).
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
    lda #$8F
    sta a:INIDISP
    lda #$01
    sta a:NMITIMEN
    stz a:HDMAEN
    stz a:W12SEL
    stz a:W34SEL
    stz a:WOBJSEL
    stz a:WOBJSEL
    rts

; Reads the pads for the actor eventTriggerActor drives. If its controllerMask has bit 1 (bit 2),
; first moves pending controllerNewButtons into controller 2's (3's) byte, runs Joy_Poll, then
; copies that controller's new presses and held word over controller 1's (controllerNewButtons,
; joypadHeld).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts, 16-bit index.
Joy_PollForLeader:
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
    jsr Joy_Poll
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

; NMI part: OAM DMA ($0800, 544 bytes), 128 bytes from 7E:animTileSource to VRAM animTileVram,
; and when flightMode bit 1 or 2 (arriving from the field) 64 bytes from revealTileSource to
; revealTileVram; falls through into WorldMap_UploadSkyColumns.
; Entered with A 16-bit, X/Y 8-bit (traced).
WorldMap_NmiUploadOamAndTiles:
    sep #$10
    .i8
    rep #$20
    .a16
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #$0400
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0220
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    stx a:VMAIN
    lda #$1900
    sta a:DMAP7
    lda z:animTileSource
    sta a:A1TL7
    ldx #$7E
    stx a:A1B7
    lda z:animTileVram
    sta a:VMADDL
    lda #$0080
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    lda z:flightMode
    and #$0006
    beq WorldMap_UploadSkyColumns
    lda z:revealTileSource
    sta a:A1TL7
    lda z:revealTileVram
    sta a:VMADDL
    lda #$0040
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN

; DMA of the queued sky columns (16 bytes each, VRAM increment 32) from bank $C6.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UploadSkyColumns:
    .i8
    ldx #$01
    stx a:VMAIN
    ldx #$C6
    stx a:A1B7
    .a16
    lda #$1800
    sta a:DMAP7
    lda z:skyColumnSource
    beq @column2
    sta a:A1TL7
    lda z:skyColumnVram
    sta a:VMADDL
    lda #$0010
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
@column2:
    lda z:sky2ColumnSource
    beq @done
    sta a:A1TL7
    lda z:sky2ColumnVram
    sta a:VMADDL
    lda #$0010
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
@done:
    rts

; World map NMI handler (installed at $0100 by WorldMap_InstallInterruptVectors).
; Saves A/X/Y/D/DB, D = 0, DB = 0, TMW = 0, INIDISP = brightness, counts
; frameCounter, uploads OAM/tiles, Mode 7 lines, palette and shadow window,
; and when the main loop finished a frame (nmiRequest bit 0) the PPU registers.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rti.
WorldMap_Nmi:
    rep #$30
    .a16
    .i16
    pha
    phx
    phy
    phd
    phb
    sep #$10
    .i8
    ldx #$00
    phx
    plb
    ldx a:RDNMI
    lda #$0000
    tcd
    lda #$0000
    sta a:TMW
    ldx z:brightness
    stx a:INIDISP
    inc z:frameCounter
    jsr WorldMap_NmiUploadOamAndTiles
    jsr WorldMap_NmiUploadLines
    jsr WorldMap_NmiPaletteAndWindow
    sep #$20
    .a8
    lda z:nmiRequest
    lsr a
    bcc @noPpu
    jsr WorldMap_NmiSetPpu
@noPpu:
    rep #$30
    .a16
    .i16
    plb
    pld
    ply
    plx
    pla
    rti

; NMI part: TM = $13; with new matrix data (hdmaState bit 7, cleared here) sets INIDISP from
; viewFadeBrightness during a view fade, else 15 - (flightSpin >> 2 & 15) during a spin;
; M7SEL = 0; overhead view (flightView bit 7): HDMAEN = hdmaenShadow & $C0, the Mode 7 matrix
; from m7Cos/m7Sin, the BG1 scroll, BGMODE 7; perspective view: the HDMA table pointers
; (perspM7AdHdma .. perspRowHdma), the horizon line count (also into horizonFadeHdma),
; VTIMEL = line + 1 for the horizon IRQ, HDMAEN = hdmaenShadow | $3F, BGMODE 1, the sky layer
; scrolls and perspRowLines0/1. Then M7X/M7Y = flight position & $3FF and clears nmiRequest
; bit 0. Without new matrix data it returns at once and leaves nmiRequest alone.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_NmiSetPpu:
    sep #$20
    .a8
    lda #$13
    sta a:TM
    lda #$80
    trb z:hdmaState
    bne @newMatrix
    rts
@newMatrix:
    sep #$20
    lda #$03
    bit z:flightView
    beq @spinBrightness
    lda z:viewFadeBrightness
    sta a:INIDISP
    bra @setMatrix
@spinBrightness:
    lda z:flightSpin
    beq @setMatrix
    lsr a
    lsr a
    and #$0F
    eor #$0F
    sta a:INIDISP
@setMatrix:
    stz a:M7SEL
    bit z:flightView
    bpl @perspectiveView
    lda z:hdmaenShadow
    and #$C0
    sta a:HDMAEN
    lda z:m7Cos
    sta a:M7A
    lda z:m7Cos+1
    sta a:M7A
    lda z:m7Cos
    sta a:M7D
    lda z:m7Cos+1
    sta a:M7D
    lda z:m7Sin
    sta a:M7B
    lda z:m7Sin+1
    sta a:M7B
    lda z:m7Sin
    eor #$FF
    clc
    adc #$01
    sta a:M7C
    lda z:m7Sin+1
    eor #$FF
    adc #$00
    sta a:M7C
    lda z:bg1HScroll
    sta a:BG1HOFS
    lda z:bg1HScroll+1
    sta a:BG1HOFS
    lda z:bg1VScroll
    sta a:BG1VOFS
    lda z:bg1VScroll+1
    sta a:BG1VOFS
    lda #$07
    sta a:BGMODE
    jmp @setCentre
@perspectiveView:
    lda z:hdmaState
    lsr a
    lsr a
    ora #$0C
    sta a:perspM7AdHdma+8
    sta a:perspM7BHdma+8
    sta a:perspM7BHdma+8
    sta a:perspRowHdma+8
    and #$C0
    lda z:hdmaState
    ora #$10
    sta a:perspM7AdHdma+2
    sta a:perspM7AdHdma+5
    inc a
    sta a:perspM7BHdma+2
    sta a:perspM7BHdma+5
    inc a
    sta a:perspM7CHdma+2
    sta a:perspM7CHdma+5
    inc a
    sta a:perspRowHdma+2
    sta a:perspRowHdma+5
    lda z:flightAltitude
    lsr a
    lsr a
    lsr a
    sta z:horizonLine
    eor #$1F
    clc
    adc #$4C
    sta a:perspM7AdHdma
    sta a:perspM7BHdma
    sta a:perspM7CHdma
    sta a:perspRowHdma
    inc a
    sta a:VTIMEL
    lda a:perspM7AdHdma
    and #$7F
    sta a:horizonFadeHdma
    lda z:hdmaenShadow
    ora #$3F
    sta a:HDMAEN
    lda #$01
    sta a:BGMODE
    rep #$20
    .a16
    lda z:skyScrollX+1
    tax
    stx a:BG1HOFS
    xba
    tax
    stx a:BG1HOFS
    lda z:skyScroll2X+1
    sep #$20
    .a8
    sta a:BG2HOFS
    xba
    sta a:BG2HOFS
    lda z:horizonLine
    eor #$1F
    sta a:perspRowLines0
    sta a:perspRowLines1
    lda #$00
    sta a:perspRowLines0+1
    sta a:perspRowLines1+1
    lda z:horizonLine
    lsr a
    clc
    adc z:horizonLine
    dec a
    sta z:horizonLine
    sta a:BG2VOFS
    lda #$00
    sta a:BG2VOFS
@setCentre:
    lda z:flightX
    sta a:M7X
    lda z:flightX+1
    and #$03
    sta a:M7X
    lda z:flightY
    sta a:M7Y
    lda z:flightY+1
    and #$03
    sta a:M7Y
    lda #$01
    trb z:nmiRequest
    rts

; World map IRQ handler (at $0104): at the horizon line in the perspective view
; switches to BGMODE 7 with the Mode 7 BG1 scroll (bg1HScrollPrev).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rti.
WorldMap_Irq:
    sep #$20
    .a8
    pha
    phb
    lda #$00
    pha
    plb
    lda a:TIMEUP
    lda a:flightView
    bmi @done
    rep #$10
    .i16
    phx
    phy
    sep #$10
    .i8
    lda #$07
    ldx a:bg1HScrollPrev
    ldy a:bg1HScrollPrev+1
    sta a:BGMODE
    stx a:BG1HOFS
    sty a:BG1HOFS
    rep #$10
    .i16
    ply
    plx
@done:
    plb
    pla
    rti

; NMI part: with flightMode bit 6, during frames 0-127 of every 512 uploads 512 bytes of CGRAM,
; from 7E:DE00 (bgPaletteCopy onward) when frameCounter & $22 = 0, else from bgPaletteShadow
; onward (a flashing palette). Then the shadow window: state odd -> window 1 on BG1 (W12SEL 2,
; TMW 1), hdmaenShadow bit 7, channel 7 from WorldMap_WindowHdmaParams, state + 1; state even and
; nonzero -> W12SEL = 0, state = 0; even -> hdmaenShadow bit 7 cleared.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_NmiPaletteAndWindow:
    sep #$30
    .a8
    .i8
    bit z:flightMode
    bvc @window
    lda z:frameCounter+1
    bit #$01
    bne @window
    lda z:frameCounter
    bmi @window
    bit #$22
    bne @fromShadow
    rep #$20
    .a16
    ldx #$7E
    stx a:A1B7
    lda #$DE00
    sta a:A1TL7
    bra @uploadPalette
@fromShadow:
    rep #$20
    ldx #$00
    stx a:A1B7
    lda #$0600
    sta a:A1TL7
@uploadPalette:
    ldx #$00
    stx a:CGADD
    lda #$2200
    sta a:DMAP7
    lda #$0200
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    sep #$20
    .a8
@window:
    lda z:shadowWindowState
    beq @windowOff
    lsr a
    bcs @windowOn
    lda #$00
    sta z:shadowWindowState
    sta a:W12SEL
    bra @windowOff
@windowOn:
    lda #$02
    sta a:W12SEL
    lda #$01
    sta a:TMW
    inc z:shadowWindowState
    lda z:hdmaenShadow
    ora #$80
    sta z:hdmaenShadow
    ldx #$00
@paramLoop:
    lda a:.loword(WorldMap_WindowHdmaParams),x
    sta a:DMAP7,x
    inx
    cpx #$08
    bcc @paramLoop
    rts
@windowOff:
    lda z:hdmaenShadow
    and #$7F
    sta z:hdmaenShadow
    rts

; DMA channel 7 register values (8 bytes) for the shadow window HDMA.
WorldMap_WindowHdmaParams:
    .byte $41, $26, $20, $18, $00, $00, $00, $00

WorldMap_UnusedBytes1:
    .byte $00, $00, $00, $00, $60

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
; frames and at 0 restores TS / CGADSUB from tsShadow / cgadsubShadow.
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
    lda #$02
    sta a:CGWSEL
    lda z:cgadsubShadow
    sta a:CGADSUB
    lda #$E0
    sta a:COLDATA
    rts
@flashFrame:
    lda z:frameCounter
    lsr a
    bcc @normalColourMath
    stz a:CGWSEL
    lda #$0F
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
    lda #$E0
    sta a:COLDATA
@return:
    rts
@done:
    rts

; Scripted flight, once per frame (autoFlightActive). Arriving from the field (flightMode bits
; 1-2): heading + 1 per frame, the sky every other frame, WorldMap_OrbitStep until the 16-bit
; autoFlightTimer runs out; then flightMode = $80 (bit 1 was set) or $40, eventFlags+2 =
; flightMode >> 6, autoFlightActive = 0, sound command 1 and (for $40) World_LoadPaletteFar.
; Flying to a target (bit 0): heading = autoFlightHeading plus a sine sway, altitude from the
; timer, WorldMap_AutoFlightStep, fades in on the last $40 frames; at 0 flightView = $80 and
; jmp WorldMap_LandAndEnterField. Neither: spins (heading - 4), sets autoFlightScale and lands
; when the timer underflows; while the timer is $100 or more it falls through into
; WorldMap_AutoFlightStep.
; Entered with A 8-bit, X/Y 8-bit (traced).
WorldMap_RunAutoFlight:
    sep #$20
    .a8
    lda z:autoFlightActive
    bne @active
    rts
@active:
    lda z:flightMode
    bit #$06
    beq @notArriving
    bit #$04
    beq @orbit
    lda #$0C
    sta z:fadeTarget
@orbit:
    rep #$20
    .a16
    lda z:flightHeading
    inc a
    and #$03FF
    sta z:flightHeading
    lda z:frameCounter
    lsr a
    bcs @timer
    sep #$10
    .i8
    ldx #$00
    ldy #$02
    jsr WorldMap_ScrollSky
@timer:
    sep #$10
    lda z:autoFlightTimer
    dec a
    sta z:autoFlightTimer
    sep #$20
    .a8
    bne @orbitStep
    lda #$0D
    stz a:soundOperands+1
    lda z:flightMode
    stz z:flightMode
    and #$02
    cmp #$02
    bcs @setSound
    lda #$03
@setSound:
    sta a:soundOperands
    ror z:flightMode
    bmi @endArrival
    lda #$0B
    sta a:soundOperands+1
    lda #$40
    tsb z:flightMode
@endArrival:
    stz z:autoFlightActive
    lda z:flightMode
    asl a
    rol a
    rol a
    and #$03
    sta f:eventFlags+2
    lda #$01
    sta a:soundCommand
    lda #$0F
    sta a:soundOperands+2
    stz a:NMITIMEN
    bit z:flightMode
    bvc @playSound
    jsl World_LoadPaletteFar
@playSound:
    jsl Sound_Command
    sep #$20
    lda #$B1
    sta a:NMITIMEN
    rts
@orbitStep:
    jmp WorldMap_OrbitStep
@notArriving:
    lsr a
    bcs @flyingToTarget
    brl @spinDown
@flyingToTarget:
    rep #$20
    .a16
    lda z:autoFlightTimer
    dec a
    sta z:autoFlightTimer
    sep #$20
    .a8
    bne @stepToTarget
    lda #$80
    sta z:flightView
    jmp WorldMap_LandAndEnterField
@stepToTarget:
    lda z:autoFlightTimer+1
    lsr a
    lda z:autoFlightTimer
    bcs @altitude
    cmp #$40
    bcs @altitude
    lsr a
    lsr a
    sta a:INIDISP
@altitude:
    lda z:autoFlightTimer+1
    lsr a
    lda z:autoFlightTimer
    ror a
    sta a:WRMPYA
    lda #$D0
    sta a:WRMPYB
    lda #$10
    clc
    nop
    nop
    adc a:RDMPYH
    sta z:flightAltitude
    rep #$30
    .a16
    .i16
    lda z:autoFlightTimer
    stz z:headingSwaySign
    bit #$0100
    beq @sineIndex
    dec z:headingSwaySign
@sineIndex:
    bit #$0080
    beq @sine
    eor #$007F
@sine:
    and #$007F
    asl a
    asl a
    tax
    lda a:.loword(SineQuarterTable),x
    lsr a
    bit z:headingSwaySign
    bpl @addHeading
    eor #$FFFF
@addHeading:
    clc
    adc z:autoFlightHeading
    and #$03FF
    sta z:flightHeading
    jsr WorldMap_AutoFlightStep
    sep #$30
    .a8
    .i8
    lda z:autoFlightTimer+1
    lsr a
    ror a
    eor z:autoFlightTimer
    eor #$80
    lsr a
    lsr a
    and #$20
    tax
    ldy #$02
    lda z:frameCounter
    bit #$01
    beq @scrollSky
    rts
@scrollSky:
    jmp WorldMap_ScrollSky
@spinDown:
    rep #$20
    .a16
    sep #$10
    lda z:flightHeading
    sec
    sbc #$0004
    sta z:flightHeading
    lda z:autoFlightTimer
    sec
    sbc #$0001
    sta z:autoFlightTimer
    bcs @spinning
    ldx #$00
    stx z:autoFlightActive
    jmp WorldMap_LandAndEnterField
@return:
    rts
@spinning:
    sta z:autoFlightTimer
    cmp #$0100
    sep #$20
    .a8
    bcc @lowTimer
    eor #$FF
    bra @scale
@lowTimer:
    cmp #$40
    bcs @scale
    pha
    lsr a
    lsr a
    sta a:INIDISP
    pla
@scale:
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    tax
    lda a:.loword(SineQuarterTable),x
    cmp #$0100
    sep #$30
    .a8
    .i8
    bne @setScale
    lda #$FF
@setScale:
    sta a:WRMPYA
    lda #$F8
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
    ora #$01
    sta z:autoFlightScale
    lda z:autoFlightTimer+1
    beq @return

; One step of the straight scripted flight: adds the 8.8 steps autoFlightX / autoFlightY to the
; fraction bytes autoFlightRadius / autoFlightAngle; the whole parts (& 15) become velocityX /
; velocityY, negated by autoFlightSigns bit 7 / bit 6; then X = Y = 0 and jmp
; WorldMap_AddVelocity.
; Entered with A 8-bit, X/Y 8-bit (traced).
WorldMap_AutoFlightStep:
    rep #$30
    .a16
    .i16
    lda z:autoFlightX
    clc
    adc z:autoFlightRadius
    tax
    lda z:autoFlightY
    clc
    adc z:autoFlightAngle
    sep #$20
    .a8
    sta z:autoFlightAngle
    xba
    sta z:autoStepWholeY
    rep #$20
    .a16
    txa
    sep #$30
    .a8
    .i8
    sta z:autoFlightRadius
    lda #$00
    xba
    and #$0F
    bit z:autoFlightSigns
    rep #$20
    .a16
    bpl @storeVelocityX
    eor #$FFFF
    inc a
@storeVelocityX:
    sta z:velocityX
    lda #$0000
    sep #$20
    .a8
    lda z:autoStepWholeY
    and #$0F
    bit z:autoFlightSigns
    rep #$20
    .a16
    bvc @storeVelocityY
    eor #$FFFF
    inc a
@storeVelocityY:
    sta z:velocityY
    sep #$10
    rep #$20
    lda #$0000
    tax
    tay
    jmp WorldMap_AddVelocity

; Starts a scripted flight (autoFlightActive = 1, autoFlightSigns = 0). Arriving (flightMode bits
; 1-2): orbit of radius $80 around the current position, altitude $E0, flightView = 0, timer
; $3FF. Flying to a target (bit 0): WorldMap_CalcTargetDistance, flightView = 0, heading quadrant
; from the signs, jmp WorldMap_AimAtTarget. Otherwise WorldMap_StartDirectFlight (branch).
; Entered with A 8-bit, X/Y 8-bit (traced).
WorldMap_StartAutoFlight:
    sep #$20
    .a8
    lda #$01
    sta z:autoFlightActive
    stz z:autoFlightSigns
    lda z:flightMode
    bit #$06
    beq @notArriving
    lda #$03
    sta z:autoFlightTimer+1
    lda #$FF
    sta z:autoFlightTimer
    lda #$E0
    sta z:flightAltitude
    stz z:flightView
    lda #$80
    sta z:autoFlightRadius
    rep #$20
    .a16
    lda z:flightX
    sta z:autoFlightX
    lda z:flightY
    sta z:autoFlightY
    stz z:autoFlightAngle
    rts
@notArriving:
    lsr a
    bcc WorldMap_StartDirectFlight
    jsr WorldMap_CalcTargetDistance
    sep #$20
    .a8
    stz z:flightView
    bit z:autoFlightSigns
    bmi @signXSet
    bvc @quadrant2
    bvs @quadrant3
@signXSet:
    bvc @quadrant1
    bvs @quadrant0
@quadrant3:
    lda #$03
    bra @storeQuadrant
@quadrant2:
    lda #$02
    bra @storeQuadrant
@quadrant1:
    lda #$01
    bra @storeQuadrant
@quadrant0:
    lda #$00
@storeQuadrant:
    sta z:flightHeading+1
    jmp WorldMap_AimAtTarget

WorldMap_UnusedRts3:
    .byte $60

; Entry: distance to the target, used whole as the step.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_StartDirectFlight:
    jsr WorldMap_CalcTargetDistance
    lda z:targetDistX
    sta z:autoFlightX
    lda z:targetDistY
    sta z:autoFlightY
    rts

; Distance from the position to the target cell flightTargetCellX/Y (x16 pixels) on the wrapping
; 4096-pixel world, the shortest way. Out: targetDistX/Y = |dx| / |dy|, autoFlightX/Y = half of
; each, autoFlightSigns bit 7 / 6 toggled when the target lies toward smaller x / y (the caller
; clears the signs first), autoFlightRadius = autoFlightAngle = 0, autoFlightTimer = $1FF.
; Entered with 8-bit index; A is set 16-bit.
WorldMap_CalcTargetDistance:
    rep #$20
    .a16
    lda a:flightTargetCellX
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:targetPixelX
    lda a:flightTargetCellY
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:targetPixelY
    lda z:flightX
    sec
    sbc z:targetPixelX
    bcs @dxPositive
    eor #$FFFF
    inc a
    cmp #$0800
    bcc @storeDx
    eor #$0FFF
    inc a
    bra @storeDxFlipSign
@dxPositive:
    cmp #$0800
    bcc @storeDxFlipSign
    eor #$0FFF
    inc a
@storeDx:
    sta z:targetDistX
    bra @dy
@storeDxFlipSign:
    sta z:targetDistX
    lda z:autoFlightSigns
    eor #$0080
    sta z:autoFlightSigns
@dy:
    lda z:flightY
    sec
    sbc z:targetPixelY
    bcs @dyPositive
    eor #$FFFF
    inc a
    cmp #$0800
    bcc @storeDy
    eor #$0FFF
    inc a
    bra @storeDyFlipSign
@dyPositive:
    cmp #$0800
    bcc @storeDyFlipSign
    eor #$0FFF
    inc a
@storeDy:
    sta z:targetDistY
    bra @halve
@storeDyFlipSign:
    sta z:targetDistY
    lda z:autoFlightSigns
    eor #$0040
    sta z:autoFlightSigns
@halve:
    lda z:targetDistX
    lsr a
    sta z:autoFlightX
    lda z:targetDistY
    lsr a
    sta z:autoFlightY
    stz z:autoFlightRadius
    stz z:autoFlightAngle
    lda #$01FF
    sta z:autoFlightTimer
    rts

; One orbit step: position = autoFlightX/Y + autoFlightRadius * (sin, cos) of flightHeading, signs
; from the quadrant; every 8 timer frames the altitude drops by 1 and the radius by 1, and when it
; reaches $10 the view fade starts (flightView = 1, viewFadeBrightness = 14). Then reveals one
; more byte of the arrival tiles (WorldMap_RevealArrivalByte, DB = $7E).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts, 16-bit index.
WorldMap_OrbitStep:
    rep #$30
    .a16
    .i16
    lda z:flightHeading
    and #$00FF
    asl a
    tax
    eor #$01FE
    inc a
    inc a
    tay
    lda z:flightHeading
    bit #$0100
    beq @readSine
    phy
    phx
    ply
    plx
@readSine:
    lda a:.loword(SineQuarterTable),x
    sta z:orbitOffsetX
    lda a:.loword(SineQuarterTable),y
    sta z:orbitOffsetY
    sep #$20
    .a8
    lda z:autoFlightTimer
    and #$07
    bne @shrinkRadius
    dec z:flightAltitude
@shrinkRadius:
    lda z:autoFlightTimer
    and #$07
    bne @scale
    lda z:autoFlightRadius
    beq @scale
    dec a
    sta z:autoFlightRadius
    cmp #$10
    bne @scale
    lda #$01
    sta z:flightView
    lda #$0E
    sta z:viewFadeBrightness
@scale:
    lda z:autoFlightRadius
    sta a:WRMPYA
    lda z:orbitOffsetX+1
    beq @multiplyX
    lda z:autoFlightRadius
    bra @storeX
@multiplyX:
    lda z:orbitOffsetX
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
@storeX:
    sta z:orbitOffsetX
    lda z:orbitOffsetY+1
    beq @multiplyY
    lda z:autoFlightRadius
    bra @storeY
@multiplyY:
    lda z:orbitOffsetY
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
@storeY:
    sta z:orbitOffsetY
    stz z:orbitOffsetX+1
    stz z:orbitOffsetY+1
    rep #$20
    .a16
    lda z:flightHeading
    and #$0300
    beq @addCentre
    cmp #$0100
    bne @notQuadrant1
    lda z:orbitOffsetY
    eor #$FFFF
    inc a
    sta z:orbitOffsetY
    bra @addCentre
@notQuadrant1:
    cmp #$0300
    bne @quadrant2
    lda z:orbitOffsetX
    eor #$FFFF
    inc a
    sta z:orbitOffsetX
    bra @addCentre
@quadrant2:
    lda z:orbitOffsetY
    eor #$FFFF
    inc a
    sta z:orbitOffsetY
    lda z:orbitOffsetX
    eor #$FFFF
    inc a
    sta z:orbitOffsetX
@addCentre:
    lda z:autoFlightX
    clc
    adc z:orbitOffsetX
    sta z:flightX
    lda z:autoFlightY
    clc
    adc z:orbitOffsetY
    sta z:flightY
    sep #$20
    .a8
    rep #$10
    phb
    lda #$7E
    pha
    plb
    jsr WorldMap_RevealArrivalByte
    plb
    rts

; Arrival reveal: steps autoFlightAngle by $2D (mod $400, so every offset comes up once in 1024
; calls) and copies that byte of arrivalTiles to arrivalTilesShown, which the NMI uploads while
; arriving (revealTileSource). Called once per orbit step.
; In: DB = $7E (the absolute operands are bank $7E). Out: A 8-bit, X = offset.
WorldMap_RevealArrivalByte:
    rep #$20
    .a16
    lda z:autoFlightAngle
    clc
    adc #$002D
    and #$03FF
    sta z:autoFlightAngle
    tax
    sep #$20
    .a8
    lda a:.loword(arrivalTiles),x
    sta a:.loword(arrivalTilesShown),x
    rts
