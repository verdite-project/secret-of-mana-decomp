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

; Entered with jml from the file-select screen once a game is chosen. Resets the
; stack (S = $01FF), D = 0, DB = 0, runs C2:B5E7 and C2:AA17, triggers event
; A | $0800 (a door: the map the save was made on), sets mapChangeState = 0,
; door mode $A0, and enters the field main loop. Does not return.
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

; World map (Mode 7 flight) main loop; entered with jmp from the field frame
; (C0:B5E3). Calls C2:B0D7, then WorldMap_Restart: blanks the screen, runs
; WorldMap_Init, BGMODE 7, waits two vblanks, NMITIMEN = $B1 (NMI, H+V IRQ,
; auto-joypad), then once per frame: screen effects, flight input, line uploads,
; Mode 7 matrix, shadow window, Flammie sprite, party OAM (World_BuildOam),
; pads, view fade, spin/sound; sets nmiRequest = $81 and waits for the NMI to
; clear bit 0. Does not return: leaves by jmp to the field (Field_RestartMainLoop).
; Entered with A 8-bit, X/Y 16-bit (traced); ends with bra @frameLoop.
WorldMap_Run:
    jsl WorldMap_OrbitRoamingSprite

; Restart of the world map after the ring menu or an overview screen: S = $01FF,
; Screen_ForceBlank, WorldMap_Init, BGMODE 7, then the frame loop of WorldMap_Run.
; Entered with jmp, 16-bit A and index; never returns.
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
@loc_C08056:
    bit a:RDNMI
    bmi @loc_C08056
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

; Per-frame world map housekeeping: advances the two 128-byte tile streams
; (animTileSource / revealTileSource) and the landing or take-off spin
; (flightSpin: bit 7 = landing, heading += $10 per frame, after 64 frames enters
; the field; bit 6 = take-off, heading -= $10, then fakes an L press to switch
; the view). Otherwise plays sound effect $16 every 256 frames while flying.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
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
    beq @loc_C080CA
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
@loc_C080CA:
    sep #$30
    .a8
    .i8
    bit z:flightSpin
    bmi @landingSpin
    bvs @takeoffSpin
    bit z:flightMode
    bvc @loc_C080E4
    lda z:frameCounter+1
    bit #$01
    bne @loc_C080E4
    lda z:frameCounter
    bne @loc_C080E4
    lda #$16
    bra @playSound
@loc_C080E4:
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
    beq @loc_C080FE
    rts
@loc_C080FE:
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
    beq @loc_C0812C
    rts
@loc_C0812C:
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

; Landing test (descending below $10 in the overhead view): looks up the world
; map tile under flightX/flightY in the unpacked ring at 7F:0000 and the landing
; bit table at C6:7600 (tiles $A0-$AE need screenEffects bit 7, $AF bit 6).
; If allowed: with a view fade running re-queues the press (controllerNewButtons
; bit 4), else starts the landing spin (flightSpin = $80; perspective view: also
; the view fade).
; Entered with A 8-bit, X/Y 8-bit (traced); falls through into the next routine.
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
    lda f:ram_7F0000,x
    and #$00FF
    cmp #$00A0
    bcc @loc_C081AD
    cmp #$00AF
    bne @loc_C081A7
    bit z:screenEffects
    bvc @loc_C081D3
    bvs @loc_C081AD
@loc_C081A7:
    bcs @loc_C081AD
    bit z:screenEffects
    bpl @loc_C081D3
@loc_C081AD:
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
    beq @loc_C081CF
@loc_C081CB:
    lsr a
    dex
    bne @loc_C081CB
@loc_C081CF:
    and #$01
    beq @canLand
@loc_C081D3:
    rts
@canLand:
    sep #$30
    lda #$03
    bit z:flightView
    beq @loc_C081E1
    lda #$10
    tsb z:controllerNewButtons
    rts
@loc_C081E1:
    lda z:flightView
    bmi @loc_C081E9
    ora #$01
    sta z:flightView
@loc_C081E9:
    lda #$80
    sta z:flightSpin

; Picks the field destination for a landing from the 4x4 world region under
; flightX/flightY (high bits of both) and falls into WorldMap_SetDestination.
; Sets mapChangeFlags = 1.
; Entered with A 8-bit, X/Y 8-bit (traced); falls through into the next routine.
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

; Loads destination record A (3 bytes at C6:7780 + 3 * A): mapId (9 bits),
; lastDoor = map | $8000, doorTargetX = byte 1 >> 1, doorTargetY = byte 2,
; doorMode = $E0. In: A = record index, 16-bit A and X.
WorldMap_SetDestination:
    sta z:destinationIndex
    lda z:destinationIndex
    asl a
    adc z:destinationIndex
    tax
    lda f:WorldMap_LandingBits+384,x
    .a16
    and #$01FF
    sta z:mapId
    ora #$8000
    sta a:lastDoor
    sep #$20
    .a8
    lda f:WorldMap_LandingBits+385,x
    lsr a
    sta z:doorTargetX
    lda f:WorldMap_LandingBits+386,x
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

; Resets the stack to $01FF and jumps to the field main loop (C0:B03F).
Field_RestartMainLoop:
    rep #$10
    .i16
    ldx #$01FF
    txs
    sep #$20
    .a8
    jmp Field_RunMainLoop

; Far target (jml from C2:B1DB): sets destination record A and enters the field
; main loop. Does not return.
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
    bpl @loc_C08271
    stz z:flightSpin
    jmp WorldMap_StartAutoFlight
@loc_C08271:
    rts

; View-switch fade: with no fade running sets the horizon IRQ line helper
; $0F04 from the altitude. Fading in (flightView bit 1): viewFadeBrightness += 1
; up to 15. Fading out (bit 0): -= 2; at 0 flips flightView ($83: view bit 7
; toggles, fade-out ends, fade-in starts) and reloads the Flammie pose.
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
    sta z:ram_7E0000
    lsr a
    clc
    adc z:ram_7E0000
    adc #$08
    sta a:tileStreamList+772
    rts
@fading:
    lsr a
    bcs @fadingOut
    lda z:viewFadeBrightness
    clc
    adc #$01
    cmp #$10
    bcc @loc_C082A8
    lda #$02
    eor z:flightView
    sta z:flightView
    lda #$00
    sta a:MOSAIC
    rts
@loc_C082A8:
    sta z:viewFadeBrightness
    rts
@fadingOut:
    lda z:viewFadeBrightness
    sec
    sbc #$02
    bcs @loc_C082A8
    lda #$83
    eor z:flightView
    sta z:flightView
    and z:flightNoViewSwitch
    bpl @loc_C082C0
    lda #$80
    trb z:flightNoViewSwitch
@loc_C082C0:
    jsr WorldMap_SetFlammiePoseNow
    rts

; Sets up the world map: C1:FDB8, clears direct page $02-$CF, BG12NBA/BG1SC/BG2SC,
; speed limits, tile stream pointers, H/V IRQ timer ($84, $60), then display,
; C2:AF7D, World_LoadGraphics, the initial view, Flammie sprites, the NMI/IRQ
; trampolines, the shadow window, a fade in (0 -> 15, 4 frames a step), C2:A914.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_Init:
    jsl sub_C1FDB8
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$CE
    lda #$0000
@clearDirectPage:
    sta z:ram_7E0000,x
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
@loc_C08354:
    lda a:.loword(WorldMap_NmiTrampoline),x
    sta a:nmiVector,x
    dex
    bpl @loc_C08354
    rts

; Not called: copied to $0100 by WorldMap_InstallInterruptVectors (NMI).
WorldMap_NmiTrampoline:
    .byte $5C
    .faraddr WorldMap_Nmi

; Not called: copied to $0104 by WorldMap_InstallInterruptVectors (IRQ).
WorldMap_IrqTrampoline:
    .byte $5C
    .faraddr WorldMap_Irq

; Display set-up for the world map: last cell = position & ~7, BG1 scroll,
; colour math (CGWSEL 2, CGADSUB $21, COLDATA, TS 2), C2:ADAA, clears the
; HDMA table pointers at $1000/$1100/$1200/$1400.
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
    sta a:ram_7E1100
    sta a:ram_7E1200
    lda #$7F00
    sta a:ram_7E1000
    sta a:ram_7E1400
    rts

; Per-frame flight control. Scripted flight (autoFlightActive) runs
; WorldMap_RunAutoFlight; during a landing/take-off spin or with flightFrozen
; nothing happens; otherwise altitude (A/B), turning (Left/Right), speed and
; movement (Up/Down) and the buttons, then the BG1 scroll.
; Entered with A 16-bit, X/Y 8-bit (traced); falls through into the next routine.
WorldMap_UpdateFlight:
    sep #$30
    .a8
    .i8
    lda z:autoFlightActive
    beq @loc_C083B3
    jsr WorldMap_RunAutoFlight
    bra WorldMap_CalcBg1Scroll
@loc_C083B3:
    lda #$C0
    and z:flightSpin
    ora z:flightFrozen
    beq @loc_C083BC
    rts
@loc_C083BC:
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

; Turning with Left/Right (pad high byte bits 0-1): heading += / -= 4 (2 while
; moving backward), the sky scrolls with it, turnDirection = $80 right / 1 left.
; After release keeps turning for a few frames (turnHold / turnRamp).
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts.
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
    bne @loc_C083FB
    ldy #$02
@loc_C083FB:
    ldx z:turnRamp
    bne @loc_C08403
    ldx #$08
    stx z:turnRamp
@loc_C08403:
    and #$01
    rep #$20
    .a16
    bne @loc_C0841D
    tya
    clc
    adc z:flightHeading
    and #$03FF
    sta z:flightHeading
    ldx #$00
    jsr WorldMap_ScrollSky
    ldx #$80
    stx z:turnDirection
    bra @loc_C08434
@loc_C0841D:
    tya
    eor #$FFFF
    sec
    adc z:flightHeading
    and #$03FF
    sta z:flightHeading
    sty z:ram_7E0001
    ldx #$20
    jsr WorldMap_ScrollSky
    ldx #$01
    stx z:turnDirection
@loc_C08434:
    rts
@notTurning:
    .a8
    lda #$00
    sta z:turnDirection
    lda z:turnRamp
    beq @loc_C08454
    lda z:turnHold
    clc
    adc #$08
    sta z:turnHold
    and z:turnRamp
    beq @loc_C08454
    asl z:turnRamp
    bit z:flightView
    bmi @loc_C08454
    lda z:turnHold
    ldy #$02
    bra @loc_C08403
@loc_C08454:
    rts

; Scrolls the two sky layers one step and queues the BG column that came into
; view. In: X = 0 left / nonzero right, Y = 4 (else half speed). Updates skyScrollX
; and skyScroll2X, and skyColumnSource/Vram, sky2ColumnSource/Vram (0 = none).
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
    beq @loc_C0846B
    lsr z:skyScrollStep
    lsr z:sky2ScrollStep
@loc_C0846B:
    ldx z:skyScrollDir
    bne @loc_C0847C
    lda z:skyScrollX
    sec
    sbc z:skyScrollStep
    sta z:skyScrollX
    bcs @loc_C08487
    dec z:skyScrollX+2
    bra @loc_C08487
@loc_C0847C:
    lda z:skyScrollX
    clc
    adc z:skyScrollStep
    sta z:skyScrollX
    bcc @loc_C08487
    inc z:skyScrollX+2
@loc_C08487:
    lda z:skyScrollX+1
    and #$01F8
    cmp z:skyDrawnColumn
    bne @loc_C08494
    stz z:skyColumnSource
    bra @loc_C084E6
@loc_C08494:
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
    bcc @loc_C084AF
    and #$001F
    ora #$5400
@loc_C084AF:
    sta z:skyColumnVram
    sep #$20
    .a8
    lda z:skyScrollDir
    bne @loc_C084C4
    lda z:skyColumnIndex
    sec
    sbc #$01
    bcs @loc_C084C0
    adc #$E0
@loc_C084C0:
    sta z:skyColumnIndex
    bra @loc_C084D8
@loc_C084C4:
    lda z:skyColumnIndex
    inc a
    cmp #$E0
    bcc @loc_C084CD
    sbc #$E0
@loc_C084CD:
    sta z:skyColumnIndex
    clc
    adc z:skyScrollDir
    cmp #$E0
    bcc @loc_C084D8
    sbc #$E0
@loc_C084D8:
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    adc #.loword(data_C65700)
    sta z:skyColumnSource
@loc_C084E6:
    ldx #$A0
    stx a:WRMPYB
    ldx z:skyScrollDir
    bne @loc_C084FC
    lda z:skyScroll2X
    sec
    sbc z:sky2ScrollStep
    sta z:skyScroll2X
    bcs @loc_C08507
    dec z:skyScroll2X+2
    bra @loc_C08507
@loc_C084FC:
    lda z:skyScroll2X
    clc
    adc z:sky2ScrollStep
    sta z:skyScroll2X
    bcc @loc_C08507
    inc z:skyScroll2X+2
@loc_C08507:
    lda z:skyScroll2X+1
    and #$01F8
    cmp z:sky2DrawnColumn
    bne @loc_C08513
    stz z:sky2ColumnSource
    rts
@loc_C08513:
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
    bcc @loc_C0852E
    and #$001F
    ora #$5C00
@loc_C0852E:
    sta z:sky2ColumnVram
    sep #$20
    .a8
    lda z:skyScrollDir
    bne @loc_C08543
    lda z:sky2ColumnIndex
    sec
    sbc #$01
    bcs @loc_C0853F
    adc #$A0
@loc_C0853F:
    sta z:sky2ColumnIndex
    bra @loc_C08557
@loc_C08543:
    lda z:sky2ColumnIndex
    inc a
    cmp #$A0
    bcc @loc_C0854C
    sbc #$A0
@loc_C0854C:
    sta z:sky2ColumnIndex
    clc
    adc z:skyScrollDir
    cmp #$A0
    bcc @loc_C08557
    sbc #$A0
@loc_C08557:
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    adc #.loword(Unused_C6Map0)
    sta z:sky2ColumnSource
    rts

; Sets the sky column indices from the heading (multiplies by $E0 and $A0).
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

; Altitude: A held climbs, B held descends (flightAltitude, $10-$E0), with a
; 4-frame ramp. Descending low in the perspective view starts the switch to the
; overhead view; below $10 in the overhead view tries to land (WorldMap_TryLand).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UpdateAltitude:
    sep #$30
    .a8
    .i8
    ldy #$02
    bit z:joypadHeld
    bpl @loc_C085A9
    lda z:flightAltitude
    cmp #$30
    bcs @loc_C085C1
    dey
    bra @loc_C085C1
@loc_C085A9:
    lda z:flightAltitude
    cmp #$30
    bcs @loc_C085C1
    dey
    cmp #$20
    bcs @loc_C085C1
    lsr a
    lsr a
    and #$03
    eor #$03
    ora #$01
    and z:frameCounter
    beq @loc_C085C1
    rts
@loc_C085C1:
    bit z:joypadHeld
    bmi @climb
    bit z:joypadHeld+1
    bmi @descend
    lda z:altitudeCoastMask
    beq @loc_C085E7
    lda z:altitudeCoast
    clc
    adc #$04
    sta z:altitudeCoast
    and z:altitudeCoastMask
    beq @loc_C085E7
    asl z:altitudeCoastMask
    dey
    bpl @loc_C085DF
    ldy #$00
@loc_C085DF:
    lda #$01
    bit z:altitudeCoast
    bne @loc_C085F0
    beq @loc_C08606
@loc_C085E7:
    rts
@climb:
    lda #$04
    sta z:altitudeCoastMask
    lda #$01
    sta z:altitudeCoast
@loc_C085F0:
    tya
    clc
    adc z:flightAltitude
    sta z:flightAltitude
    cmp #$32
    bcc @loc_C0861B
    cmp #$E0
    bcc @loc_C0862D
@descend:
    lda #$04
    sta z:altitudeCoastMask
    lda #$02
    sta z:altitudeCoast
@loc_C08606:
    tya
    eor #$FF
    inc a
    clc
    adc z:flightAltitude
    cmp #$2B
    bcs @loc_C08619
    bit z:flightView
    bpl @loc_C0861F
    cmp #$10
    bcc @loc_C0861C
@loc_C08619:
    sta z:flightAltitude
@loc_C0861B:
    rts
@loc_C0861C:
    jmp WorldMap_TryLand
@loc_C0861F:
    lda #$03
    bit z:flightView
    beq @loc_C08626
    rts
@loc_C08626:
    lda #$10
    tsb z:ram_7E009E
    jmp WorldMap_StartViewFade
@loc_C0862D:
    lda #$10
    trb z:ram_7E009E
    beq @loc_C08637
    ora z:controllerNewButtons
    sta z:controllerNewButtons
@loc_C08637:
    rts

; Moves Flammie by the velocity (backward while Down is the move direction),
; then requests a row / column upload when the 8-pixel cell changes.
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

; Entry: flightX/Y += velocityX/Y, then the line requests. Used by the scripted
; flight.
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

; Entry: flightX/Y -= velocityX/Y (moving backward), then falls into
; WorldMap_RequestLineUploads. 16-bit A, 8-bit index.
WorldMap_SubtractVelocity:
    lda z:flightY
    sec
    sbc z:velocityY
    sta z:flightY
    lda z:flightX
    sec
    sbc z:velocityX
    sta z:flightX

; Sets columnDrawRequest / rowDrawRequest (1 = forward, 2 = back) when flightX /
; flightY & ~7 differ from lastCellX / lastCellY.
WorldMap_RequestLineUploads:
    lda z:flightX
    .a16
    and #$FFF8
    cmp z:lastCellX
    beq @loc_C0867E
    sta z:lastCellX
    bmi @loc_C0867C
    .i8
    ldx #$01
    bcs @loc_C0867E
    cmp #$0000
    beq @loc_C0867E
@loc_C0867C:
    ldx #$02
@loc_C0867E:
    lda z:flightY
    and #$FFF8
    cmp z:lastCellY
    beq @loc_C08696
    sta z:lastCellY
    bmi @loc_C08694
    ldy #$01
    bcs @loc_C08696
    cmp #$0000
    beq @loc_C08696
@loc_C08694:
    ldy #$02
@loc_C08696:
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
    bne @loc_C086C3
    lda z:speedDivisor
    cmp #$FF
    bne @loc_C086B4
@stop:
    lda #$00
    sta z:velocityX
    sta z:velocityX+1
    sta z:velocityY
    sta z:velocityY+1
    rts
@loc_C086B4:
    clc
    adc #$04
    bcc @loc_C086BF
    lda #$FF
    sta z:speedDivisor
    bra @stop
@loc_C086BF:
    sta z:speedDivisor
    bra WorldMap_CalcVelocity
@loc_C086C3:
    cmp z:moveDirection
    beq @loc_C086E1
    ldx z:speedDivisor
    cpx #$FF
    beq @loc_C086DA
    lda z:speedDivisor
    clc
    adc #$08
    bcc @loc_C086D6
    lda #$FF
@loc_C086D6:
    sta z:speedDivisor
    bra WorldMap_CalcVelocity
@loc_C086DA:
    sta z:moveDirection
    pha
    jsr WorldMap_SelectFlammiePose
    pla
@loc_C086E1:
    sep #$30
    ldx z:speedLimitBack
    and #$04
    bne @loc_C086EB
    ldx z:speedLimitForward
@loc_C086EB:
    stx z:ram_7E0000
    lda z:speedDivisor
    cmp z:ram_7E0000
    beq WorldMap_CalcVelocity
    lda z:speedDivisor
    sec
    sbc #$03
    cmp z:ram_7E0000
    bcs @loc_C086FE
    lda z:ram_7E0000
@loc_C086FE:
    sta z:speedDivisor

; Velocity: (cos + remainder) / speedDivisor and (sin + remainder) / speedDivisor
; on the hardware divider, the remainders kept for next frame, signs from the
; heading quadrant. Out: velocityX, velocityY.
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
    beq @loc_C0874A
    lda #$0100
    bit z:flightHeading
    beq @loc_C08760
    bne @loc_C0876F
@loc_C0874A:
    lda #$0100
    bit z:flightHeading
    bne @loc_C08756
    sty z:velocityY
    stx z:velocityX
    rts
@loc_C08756:
    tya
    eor #$FFFF
    inc a
    sta z:velocityY
    stx z:velocityX
    rts
@loc_C08760:
    tya
    eor #$FFFF
    inc a
    sta z:velocityY
    txa
    eor #$FFFF
    inc a
    sta z:velocityX
    rts
@loc_C0876F:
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
    beq @loc_C0878A
    bit z:flightNoViewSwitch
    bmi @loc_C0878A
    jsr WorldMap_RequestViewToggle
@loc_C0878A:
    lda #$02
    trb z:controllerNewButtons
    beq @loc_C08790
@loc_C08790:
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
    bpl @loc_C087AC
    lda z:flightAltitude
    .a8
    cmp #$20
    bcc @loc_C087B6
@loc_C087AC:
    lda #$03
    bit z:flightView
    beq WorldMap_StartViewFade
    lda #$10
    tsb z:controllerNewButtons
@loc_C087B6:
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

; Reads the pads for the actor eventTriggerActor drives: if its controllerMask
; selects controller 2 or 3, that controller's held word and new presses are
; copied over controller 1's after Joy_Poll.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Joy_PollForLeader:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda f:actors+Actor::controllerMask,x
    bit #$02
    bne @loc_C087F8
    bit #$04
    beq @loc_C087FC
    lda z:controllerNewButtons
    sta z:controllerNewButtons+2
    bra @loc_C087FC
@loc_C087F8:
    lda z:controllerNewButtons
    sta z:controllerNewButtons+1
@loc_C087FC:
    jsr Joy_Poll
    sep #$20
    rep #$10
    ldx z:eventTriggerActor
    lda f:actors+Actor::controllerMask,x
    bit #$02
    bne @loc_C0881E
    bit #$04
    beq @loc_C0881D
    lda z:controllerNewButtons+2
    sta z:controllerNewButtons
    lda z:joypadHeld+4
    sta z:joypadHeld
    lda z:joypadHeld+5
    sta z:joypadHeld+1
@loc_C0881D:
    rts
@loc_C0881E:
    lda z:controllerNewButtons+1
    sta z:controllerNewButtons
    lda z:joypadHeld+2
    sta z:joypadHeld
    lda z:joypadHeld+3
    sta z:joypadHeld+1
    rts

; NMI part: OAM DMA ($0800, 544 bytes), 128 bytes from 7E:animTileSource to
; VRAM animTileVram, while arriving 64 bytes from revealTileSource to
; revealTileVram, then the sky columns.
; Entered with A 16-bit, X/Y 8-bit (traced); falls through into the next routine.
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
    beq @loc_C088B7
    sta a:A1TL7
    lda z:skyColumnVram
    sta a:VMADDL
    lda #$0010
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
@loc_C088B7:
    lda z:sky2ColumnSource
    beq @loc_C088CE
    sta a:A1TL7
    lda z:sky2ColumnVram
    sta a:VMADDL
    lda #$0010
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
@loc_C088CE:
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

; NMI part, once per finished frame: TM = $13. With new matrix data (hdmaState
; bit 7): brightness for the view fade or spin, then in the overhead view the
; Mode 7 matrix from m7Cos/m7Sin and the BG1 scroll; in the perspective view
; BGMODE 1 above the horizon, the HDMA table pointers ($0FD8-$0FFF), the horizon
; IRQ line (VTIMEL) and the sky layer scroll. Finally M7X/M7Y = position.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_NmiSetPpu:
    sep #$20
    .a8
    lda #$13
    sta a:TM
    lda #$80
    trb z:hdmaState
    bne @loc_C08919
    rts
@loc_C08919:
    sep #$20
    lda #$03
    bit z:flightView
    beq @loc_C08928
    lda z:viewFadeBrightness
    sta a:INIDISP
    bra @loc_C08935
@loc_C08928:
    lda z:flightSpin
    beq @loc_C08935
    lsr a
    lsr a
    and #$0F
    eor #$0F
    sta a:INIDISP
@loc_C08935:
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
    sta a:ram_7E0FE0
    sta a:ram_7E0FEA
    sta a:ram_7E0FEA
    sta a:ram_7E0FFE
    and #$C0
    lda z:hdmaState
    ora #$10
    sta a:ram_7E0FDA
    sta a:ram_7E0FDD
    inc a
    sta a:ram_7E0FE4
    sta a:ram_7E0FE7
    inc a
    sta a:ram_7E0FEE
    sta a:ram_7E0FF1
    inc a
    sta a:ram_7E0FF8
    sta a:ram_7E0FFB
    lda z:flightAltitude
    lsr a
    lsr a
    lsr a
    sta z:horizonLine
    eor #$1F
    clc
    adc #$4C
    sta a:ram_7E0FD8
    sta a:ram_7E0FE2
    sta a:ram_7E0FEC
    sta a:ram_7E0FF6
    inc a
    sta a:VTIMEL
    lda a:ram_7E0FD8
    and #$7F
    sta a:tileStreamList+768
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
    sta a:ram_7E1300
    sta a:ram_7E1700
    lda #$00
    sta a:ram_7E1301
    sta a:ram_7E1701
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
    bmi @loc_C08A76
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
@loc_C08A76:
    plb
    pla
    rti

; NMI part: while arriving (flightMode bit 6) uploads the full palette from
; bgPaletteCopy or bgPaletteShadow; runs the shadow window state: 1 -> turns
; on window 1 on BG1 with the HDMA from WorldMap_WindowHdmaParams, even -> off.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_NmiPaletteAndWindow:
    sep #$30
    .a8
    .i8
    bit z:flightMode
    bvc @loc_C08AC1
    lda z:frameCounter+1
    bit #$01
    bne @loc_C08AC1
    lda z:frameCounter
    bmi @loc_C08AC1
    bit #$22
    bne @loc_C08A9C
    rep #$20
    .a16
    ldx #$7E
    stx a:A1B7
    lda #$DE00
    sta a:A1TL7
    bra @loc_C08AA9
@loc_C08A9C:
    rep #$20
    ldx #$00
    stx a:A1B7
    lda #$0600
    sta a:A1TL7
@loc_C08AA9:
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
@loc_C08AC1:
    lda z:shadowWindowState
    beq @loc_C08AF1
    lsr a
    bcs @loc_C08AD1
    lda #$00
    sta z:shadowWindowState
    sta a:W12SEL
    bra @loc_C08AF1
@loc_C08AD1:
    lda #$02
    sta a:W12SEL
    lda #$01
    sta a:TMW
    inc z:shadowWindowState
    lda z:hdmaenShadow
    ora #$80
    sta z:hdmaenShadow
    ldx #$00
@loc_C08AE5:
    lda a:.loword(WorldMap_WindowHdmaParams),x
    sta a:DMAP7,x
    inx
    cpx #$08
    bcc @loc_C08AE5
    rts
@loc_C08AF1:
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

; Starts a mosaic sweep (screenEffects bit 1): carry clear = grow from 0,
; carry set = shrink. Counter in $1057. (No static caller.)
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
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

; Starts a flashing colour-math effect for $40 frames (screenEffects bit 2).
; (No static caller.)
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Screen_StartFlash:
    sep #$30
    .a8
    .i8
    lda #$40
    sta a:effectCounter
    lda z:brightness
    sta a:ram_7E1058
    lda #SCREEN_FX_FLASH
    tsb z:screenEffects
    rts

Screen_UnusedRts:
    .byte $60

; Runs the requested screen effects once per frame: bit 0 brightness fade
; toward fadeTarget; bit 1 mosaic sweep; bit 2 flash (alternate colour math);
; bit 3 scroll the camera 2 px toward the leader (C0:D1F9, returns carry set);
; bit 4 restore TS / CGADSUB when the $105A timer runs out (every 4 frames).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Screen_UpdateEffects:
    sep #$30
    .a8
    .i8
    lda z:screenEffects
    bne @loc_C08B65
    rts
@loc_C08B65:
    sep #$30
    lda #SCREEN_FX_FADE
    bit z:screenEffects
    beq @mosaic
    dec z:fadeDelay
    bne @mosaic
    lda z:fadeDelayReload
    sta z:fadeDelay
    lda z:brightness
    bpl @loc_C08B7B
    lda #$00
@loc_C08B7B:
    cmp z:fadeTarget
    beq @loc_C08B85
    bcc @loc_C08B84
    dec a
    bra @loc_C08B85
@loc_C08B84:
    inc a
@loc_C08B85:
    sta z:brightness
    cmp z:fadeTarget
    bne @mosaic
    cmp #$00
    bne @loc_C08B93
    lda #$8F
    sta z:brightness
@loc_C08B93:
    lda #SCREEN_FX_FADE
    trb z:screenEffects
@mosaic:
    lda #SCREEN_FX_MOSAIC
    bit z:screenEffects
    beq @flash
    lda a:effectCounter
    bpl @loc_C08BAE
    clc
    adc #$02
    bcc @loc_C08BB9
    lda z:ram_7E0020
    sta a:MOSAIC
    bra @loc_C08BB3
@loc_C08BAE:
    clc
    adc #$02
    bpl @loc_C08BB9
@loc_C08BB3:
    lda #SCREEN_FX_MOSAIC
    trb z:screenEffects
    bra @recentre
@loc_C08BB9:
    sta a:effectCounter
    bpl @loc_C08BC0
    eor #$FF
@loc_C08BC0:
    asl a
    and #$F0
    ora #$07
    sta a:MOSAIC
@flash:
    lda #SCREEN_FX_FLASH
    bit z:screenEffects
    beq @recentre
    lda a:effectCounter
    beq @loc_C08BEC
    dec a:effectCounter
    bne @loc_C08BEC
    lda #SCREEN_FX_FLASH
    trb z:screenEffects
@loc_C08BDC:
    lda #$02
    sta a:CGWSEL
    lda z:cgadsubShadow
    sta a:CGADSUB
    lda #$E0
    sta a:COLDATA
    rts
@loc_C08BEC:
    lda z:frameCounter
    lsr a
    bcc @loc_C08BDC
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
    bcc @loc_C08C29
    cmp #$82
    bcs @loc_C08C29
    stz z:cameraStepY
    lda f:actors+Actor::screenY,x
    cmp #$7F
    bcc @loc_C08C43
    cmp #$82
    bcs @loc_C08C43
    lda #SCREEN_FX_RECENTRE
    trb z:screenEffects
    rts
@loc_C08C29:
    bcs @loc_C08C2F
    lda #$82
    bra @loc_C08C31
@loc_C08C2F:
    lda #$02
@loc_C08C31:
    sta z:cameraStepX
    lda f:actors+Actor::screenY,x
    stz z:cameraStepY
    cmp #$7F
    bcc @loc_C08C43
    cmp #$82
    bcs @loc_C08C43
    bra @loc_C08C4D
@loc_C08C43:
    bcs @loc_C08C49
    lda #$82
    bra @loc_C08C4B
@loc_C08C49:
    lda #$02
@loc_C08C4B:
    sta z:cameraStepY
@loc_C08C4D:
    jsr Camera_Move
    sec
    rts
@colourMathTimer:
    lda #SCREEN_FX_COLOUR_MATH_TIMER
    bit z:screenEffects
    beq @loc_C08C77
    lda z:frameCounter
    and #$03
    bne @loc_C08C76
    dec a:colourMathTimer
    bne @loc_C08C76
    lda #SCREEN_FX_COLOUR_MATH_TIMER
    trb z:screenEffects
    lda z:tsShadow
    sta a:TS
    lda z:cgadsubShadow
    sta a:CGADSUB
    lda #$E0
    sta a:COLDATA
@loc_C08C76:
    rts
@loc_C08C77:
    rts

; Scripted flight, once per frame (autoFlightActive). Arriving from the field
; (flightMode bits 1-2): orbit inward while descending, then ends: sound, event
; flag 2 = flightMode bits 6-7, palette reload. Flying to a target (bit 0):
; steps toward it, fading out at the end and landing there (view = overhead).
; Otherwise spins down and lands.
; Entered with A 8-bit, X/Y 8-bit (traced); falls through into the next routine.
WorldMap_RunAutoFlight:
    sep #$20
    .a8
    lda z:autoFlightActive
    bne @loc_C08C7F
    rts
@loc_C08C7F:
    lda z:flightMode
    bit #$06
    beq @notArriving
    bit #$04
    beq @loc_C08C8D
    lda #$0C
    sta z:fadeTarget
@loc_C08C8D:
    rep #$20
    .a16
    lda z:flightHeading
    inc a
    and #$03FF
    sta z:flightHeading
    lda z:frameCounter
    lsr a
    bcs @loc_C08CA5
    sep #$10
    .i8
    ldx #$00
    ldy #$02
    jsr WorldMap_ScrollSky
@loc_C08CA5:
    sep #$10
    lda z:autoFlightTimer
    dec a
    sta z:autoFlightTimer
    sep #$20
    .a8
    bne @loc_C08CFF
    lda #$0D
    stz a:soundOperands+1
    lda z:flightMode
    stz z:flightMode
    and #$02
    cmp #$02
    bcs @loc_C08CC1
    lda #$03
@loc_C08CC1:
    sta a:soundOperands
    ror z:flightMode
    bmi @loc_C08CD1
    lda #$0B
    sta a:soundOperands+1
    lda #$40
    tsb z:flightMode
@loc_C08CD1:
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
    bvc @loc_C08CF3
    jsl World_LoadPaletteFar
@loc_C08CF3:
    jsl Sound_Command
    sep #$20
    lda #$B1
    sta a:NMITIMEN
    rts
@loc_C08CFF:
    jmp WorldMap_OrbitStep
@notArriving:
    lsr a
    bcs @loc_C08D08
    brl @spinDown
@loc_C08D08:
    rep #$20
    .a16
    lda z:autoFlightTimer
    dec a
    sta z:autoFlightTimer
    sep #$20
    .a8
    bne @loc_C08D1A
    lda #$80
    sta z:flightView
    jmp WorldMap_LandAndEnterField
@loc_C08D1A:
    lda z:autoFlightTimer+1
    lsr a
    lda z:autoFlightTimer
    bcs @loc_C08D2A
    cmp #$40
    bcs @loc_C08D2A
    lsr a
    lsr a
    sta a:INIDISP
@loc_C08D2A:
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
    stz z:ram_7E0000
    bit #$0100
    beq @loc_C08D4F
    dec z:ram_7E0000
@loc_C08D4F:
    bit #$0080
    beq @loc_C08D57
    eor #$007F
@loc_C08D57:
    and #$007F
    asl a
    asl a
    tax
    lda a:.loword(SineQuarterTable),x
    lsr a
    bit z:ram_7E0000
    bpl @loc_C08D68
    eor #$FFFF
@loc_C08D68:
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
    beq @loc_C08D8B
    rts
@loc_C08D8B:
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
    bcs @loc_C08DAC
    ldx #$00
    stx z:autoFlightActive
    jmp WorldMap_LandAndEnterField
@loc_C08DAB:
    rts
@loc_C08DAC:
    sta z:autoFlightTimer
    cmp #$0100
    sep #$20
    .a8
    bcc @loc_C08DB9
    eor #$FF
    bra @loc_C08DC4
@loc_C08DB9:
    cmp #$40
    bcs @loc_C08DC4
    pha
    lsr a
    lsr a
    sta a:INIDISP
    pla
@loc_C08DC4:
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
    bne @loc_C08DD7
    lda #$FF
@loc_C08DD7:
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
    beq @loc_C08DAB

; One step of the straight scripted flight: adds the fixed-point step in $84-$8A,
; signs from autoFlightSigns, to the position (WorldMap_AddVelocity).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp WorldMap_AddVelocity.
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
    sta z:ram_7E0000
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
    bpl @loc_C08E18
    eor #$FFFF
    inc a
@loc_C08E18:
    sta z:velocityX
    lda #$0000
    sep #$20
    .a8
    lda z:ram_7E0000
    and #$0F
    bit z:autoFlightSigns
    rep #$20
    .a16
    bvc @loc_C08E2D
    eor #$FFFF
    inc a
@loc_C08E2D:
    sta z:velocityY
    sep #$10
    rep #$20
    lda #$0000
    tax
    tay
    jmp WorldMap_AddVelocity

; Starts a scripted flight: arriving (flightMode bits 1-2) sets an orbit at
; altitude $E0 around the current position; flying to a target sets the step from
; the distance and aims the heading (WorldMap_AimAtTarget).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp WorldMap_AimAtTarget.
WorldMap_StartAutoFlight:
    sep #$20
    .a8
    lda #$01
    sta z:autoFlightActive
    stz z:autoFlightSigns
    lda z:flightMode
    bit #$06
    beq @loc_C08E68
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
@loc_C08E68:
    lsr a
    bcc WorldMap_StartDirectFlight
    jsr WorldMap_CalcTargetDistance
    sep #$20
    .a8
    stz z:flightView
    bit z:autoFlightSigns
    bmi @loc_C08E7A
    bvc @loc_C08E82
    bvs @loc_C08E7E
@loc_C08E7A:
    bvc @loc_C08E86
    bvs @loc_C08E8A
@loc_C08E7E:
    lda #$03
    bra @loc_C08E8C
@loc_C08E82:
    lda #$02
    bra @loc_C08E8C
@loc_C08E86:
    lda #$01
    bra @loc_C08E8C
@loc_C08E8A:
    lda #$00
@loc_C08E8C:
    sta z:flightHeading+1
    jmp WorldMap_AimAtTarget

WorldMap_UnusedRts3:
    .byte $60

; Entry: distance to the target, used whole as the step.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_StartDirectFlight:
    jsr WorldMap_CalcTargetDistance
    lda z:ram_7E0000
    sta z:autoFlightX
    lda z:ram_7E0002
    sta z:autoFlightY
    rts

; Distance from the position to the target cell in $0110/$0111 (x16), on the
; wrapping 4096-pixel world (shortest way). Out: $00/$02 = |dx| / |dy|, half of
; each in $84/$88, autoFlightSigns bit 7 / 6 = direction, timer $1FF.
WorldMap_CalcTargetDistance:
    rep #$20
    .a16
    lda a:ram_7E0110
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:targetPixelX
    lda a:ram_7E0111
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:targetPixelY
    lda z:flightX
    sec
    sbc z:targetPixelX
    bcs @loc_C08ECE
    eor #$FFFF
    inc a
    cmp #$0800
    bcc @loc_C08ED7
    eor #$0FFF
    inc a
    bra @loc_C08EDB
@loc_C08ECE:
    cmp #$0800
    bcc @loc_C08EDB
    eor #$0FFF
    inc a
@loc_C08ED7:
    sta z:targetDistX
    bra @loc_C08EE4
@loc_C08EDB:
    sta z:targetDistX
    lda z:autoFlightSigns
    eor #$0080
    sta z:autoFlightSigns
@loc_C08EE4:
    lda z:flightY
    sec
    sbc z:targetPixelY
    bcs @loc_C08EFA
    eor #$FFFF
    inc a
    cmp #$0800
    bcc @loc_C08F03
    eor #$0FFF
    inc a
    bra @loc_C08F07
@loc_C08EFA:
    cmp #$0800
    bcc @loc_C08F07
    eor #$0FFF
    inc a
@loc_C08F03:
    sta z:targetDistY
    bra @loc_C08F10
@loc_C08F07:
    sta z:targetDistY
    lda z:autoFlightSigns
    eor #$0040
    sta z:autoFlightSigns
@loc_C08F10:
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

; One orbit step: position = centre + radius * (sin, cos) of the heading; the
; radius shrinks and the altitude drops every 8 frames; at radius $10 starts the
; view fade. Then reveals one more byte of the arrival tile buffer (C0:8FF3).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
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
    beq @loc_C08F3E
    phy
    phx
    ply
    plx
@loc_C08F3E:
    lda a:.loword(SineQuarterTable),x
    sta z:orbitOffsetX
    lda a:.loword(SineQuarterTable),y
    sta z:orbitOffsetY
    sep #$20
    .a8
    lda z:autoFlightTimer
    and #$07
    bne @loc_C08F52
    dec z:flightAltitude
@loc_C08F52:
    lda z:autoFlightTimer
    and #$07
    bne @loc_C08F6B
    lda z:autoFlightRadius
    beq @loc_C08F6B
    dec a
    sta z:autoFlightRadius
    cmp #$10
    bne @loc_C08F6B
    lda #$01
    sta z:flightView
    lda #$0E
    sta z:viewFadeBrightness
@loc_C08F6B:
    lda z:autoFlightRadius
    sta a:WRMPYA
    lda z:orbitOffsetX+1
    beq @loc_C08F78
    lda z:autoFlightRadius
    bra @loc_C08F84
@loc_C08F78:
    lda z:orbitOffsetX
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
@loc_C08F84:
    sta z:orbitOffsetX
    lda z:orbitOffsetY+1
    beq @loc_C08F8E
    lda z:autoFlightRadius
    bra @loc_C08F9A
@loc_C08F8E:
    lda z:orbitOffsetY
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
@loc_C08F9A:
    sta z:orbitOffsetY
    stz z:orbitOffsetX+1
    stz z:orbitOffsetY+1
    rep #$20
    .a16
    lda z:flightHeading
    and #$0300
    beq @loc_C08FD7
    cmp #$0100
    bne @loc_C08FB8
    lda z:orbitOffsetY
    eor #$FFFF
    inc a
    sta z:orbitOffsetY
    bra @loc_C08FD7
@loc_C08FB8:
    cmp #$0300
    bne @loc_C08FC7
    lda z:orbitOffsetX
    eor #$FFFF
    inc a
    sta z:orbitOffsetX
    bra @loc_C08FD7
@loc_C08FC7:
    lda z:orbitOffsetY
    eor #$FFFF
    inc a
    sta z:orbitOffsetY
    lda z:orbitOffsetX
    eor #$FFFF
    inc a
    sta z:orbitOffsetX
@loc_C08FD7:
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

; Arrival reveal: steps autoFlightAngle by $2D (mod $400, so every offset comes up
; once in 1024 calls) and copies that byte of the tile buffer at 7E:E800 to 7E:EC00,
; which the NMI uploads while arriving. Called once per orbit step.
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
