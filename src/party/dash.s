; party/dash.s
; C2:B59D-C2:B75E  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Controller_CanTakeCharacter, Controller_CanKeepCharacter, Ppu_ResetRegisters
.export Party_HandleDashInput

; Tests whether a controller can take character A (actor offset high byte: 0, 2, 4): present and not
; switched off (slotState), no status of status+1 & $C1 or status & $60, no controllerMask or
; heldControllerMask. Out: carry clear = yes. X (8-bit) preserved. RTL.
Controller_CanTakeCharacter:
    phx
    xba
    .a8
    lda #$00
    rep #$10
    .i16
    tax
    lda a:.loword(actors+Actor::slotState),x
    beq Controller_RefuseCharacter
    bmi Controller_RefuseCharacter
    lda a:.loword(actors+Actor::status+1),x
    and #.hibyte(STATUS_SPACED_OUT|STATUS_ENGULFED|STATUS_DEAD)
    bne Controller_RefuseCharacter
    lda a:.loword(actors+Actor::status),x
    and #STATUS_FROZEN|STATUS_PETRIFIED
    bne Controller_RefuseCharacter
    lda a:.loword(actors+Actor::controllerMask),x
    ora a:.loword(actors+Actor::heldControllerMask),x
    bne Controller_RefuseCharacter
    clc
    bra Controller_ReturnCharacterTest

; Shared ends of the controller tests: carry set (refused), then restores X and returns (RTL).
Controller_RefuseCharacter:
    sec

Controller_ReturnCharacterTest:
    sep #$10
    .i8
    plx
    rtl

; Tests whether a controller may keep character A (actor offset high byte): present and not switched off,
; no controllerMask or heldControllerMask, status+1 bit 7 clear. Out: carry clear = yes. X preserved. RTL.
Controller_CanKeepCharacter:
    phx
    xba
    .a8
    lda #$00
    rep #$10
    .i16
    tax
    lda a:.loword(actors+Actor::slotState),x
    beq Controller_RefuseCharacter
    bmi Controller_RefuseCharacter
    lda a:.loword(actors+Actor::controllerMask),x
    ora a:.loword(actors+Actor::heldControllerMask),x
    bne Controller_RefuseCharacter
    lda a:.loword(actors+Actor::status+1),x
    bmi Controller_RefuseCharacter
    clc
    bra Controller_ReturnCharacterTest

; Resets the PPU / CPU I/O at start-up: forced blank, NMITIMEN = 0, OBSEL / OAM address 0, BGMODE ..
; BG34NBA and all scroll registers 0, VMAIN $80 with VRAM address $8080, CGADD 0, window registers and
; $4202-$420D (multiply / divide, DMA / HDMA enable, timers, MEMSEL) 0, CGADSUB / SETINI / M7B / M7C / M7X 0,
; M7A / M7D = $0001, CGWSEL = $30, COLDATA = $E0, WRIO = $FF. Leaves 8-bit A/X/Y. RTL.
Ppu_ResetRegisters:
    sep #$30
    .a8
    .i8
    lda #INIDISP_BRIGHTNESS_MAX|INIDISP_FORCE_BLANK
    sta a:INIDISP
    stz a:NMITIMEN
    stz a:OBSEL
    stz a:OAMADDL
    stz a:OAMADDH
    ldx #$00
    txa
@clearBgRegs:
    sta a:BGMODE,x
    inx
    cpx #$08
    bne @clearBgRegs
    ldx #$00
@clearScroll:
    sta a:BG1HOFS,x
    sta a:BG1HOFS,x
    inx
    cpx #$08
    bcc @clearScroll
    ldx #VMAIN_INCREMENT_HIGH
    stx a:VMAIN
    stx a:VMADDL
    stx a:VMADDH
    sta a:CGADD
    ldx #$00
@clearWindowRegs:
    sta a:W12SEL,x
    sta a:WRMPYA,x
    inx
    cpx #$0C
    bcc @clearWindowRegs
    ldx #$00
    sta a:CGADSUB
    sta a:SETINI
    sta a:M7B
    sta a:M7B
    sta a:M7C
    sta a:M7C
    sta a:M7X
    sta a:M7X
    lda #$01
    sta a:M7A
    stx a:M7A
    sta a:M7D
    stx a:M7D
    lda #CGWSEL_MATH_NEVER
    sta a:CGWSEL
    lda #COLDATA_RED|COLDATA_GREEN|COLDATA_BLUE
    sta a:COLDATA
    lda #$FF
    sta a:WRIO
    rtl

; Dash button: for each controller (0-2) driving a character (controllerCharMask non-zero, bit 7 clear),
; Party_TryStartDash with X = that actor, dashNewButtons = its controllerNewButtons and dashHeldButtons =
; its joypadHeld word, both written back afterwards (the dash may use them up). DB = $7E while it runs.
; Leaves 8-bit A, 16-bit X/Y. RTL.
Party_HandleDashInput:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda z:controllerCharMask
    beq @controller1
    bmi @controller1
    and #$06
    xba
    lda #$00
    tax
    ldy z:joypadHeld
    sty z:dashHeldButtons
    lda z:controllerNewButtons
    sta z:dashNewButtons
    jsr Party_TryStartDash
    lda z:dashNewButtons
    sta z:controllerNewButtons
    ldy z:dashHeldButtons
    sty z:joypadHeld
@controller1:
    lda z:controllerCharMask+1
    beq @controller2
    bmi @controller2
    and #$06
    xba
    lda #$00
    tax
    ldy z:joypadHeld+2
    sty z:dashHeldButtons
    lda z:controllerNewButtons+1
    sta z:dashNewButtons
    jsr Party_TryStartDash
    lda z:dashNewButtons
    sta z:controllerNewButtons+1
    ldy z:dashHeldButtons
    sty z:joypadHeld+2
@controller2:
    lda z:controllerCharMask+2
    beq @done
    bmi @done
    and #$06
    xba
    lda #$00
    tax
    ldy z:joypadHeld+4
    sty z:dashHeldButtons
    lda z:controllerNewButtons+2
    sta z:dashNewButtons
    jsr Party_TryStartDash
    lda z:dashNewButtons
    sta z:controllerNewButtons+2
    ldy z:dashHeldButtons
    sty z:joypadHeld+4
@done:
    plb
    rtl

; Dash for one controller's character (Party_HandleDashInput). In: X = actor (16-bit), dashNewButtons,
; dashHeldButtons. Status & $C160 or effectState: all new buttons but bits 1 and 6 and all held buttons
; cleared. attackRecoveryTimer, actionKind or moveTimer non-zero: dashGaugeFlags low nibble cleared and bit 7
; of the new and held buttons cleared. Otherwise, when new-button bit 7 was set (taken) and chargeGauge
; = 0: dashGaugeFlags bit 0, animId = 2, and each non-zero speed byte becomes 3 with its sign; standing
; still, the speed from facing, sign-magnitude (up: ySpeed $83, down: ySpeed 3, right: xSpeed 3, left: xSpeed $83). 8-bit A. RTS.
Party_TryStartDash:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_ENGULFED|STATUS_DEAD
    sep #$20
    .a8
    bne @blocked
    lda a:.loword(actors+Actor::effectState),x
    bne @blocked
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    ora a:.loword(actors+Actor::actionKind),x
    ora a:.loword(actors+Actor::moveTimer),x
    bne @busy
    lda #$80
    trb z:dashNewButtons
    beq @done
    lda a:.loword(actors+Actor::chargeGauge),x
    ora a:.loword(actors+Actor::chargeGauge+1),x
    bne @done
    lda a:.loword(actors+Actor::dashGaugeFlags),x
    ora #$01
    sta a:.loword(actors+Actor::dashGaugeFlags),x
    lda #$02
    sta a:.loword(actors+Actor::animId),x
    lda a:.loword(actors+Actor::xSpeed),x
    beq @testYSpeed
    and #$80
    ora #$03
    sta a:.loword(actors+Actor::xSpeed),x
@testYSpeed:
    lda a:.loword(actors+Actor::ySpeed),x
    beq @testMoving
    and #$80
    ora #$03
    sta a:.loword(actors+Actor::ySpeed),x
@testMoving:
    ora a:.loword(actors+Actor::xSpeed),x
    bne @return
    .i16
    ldy #$8300
    lda a:.loword(actors+Actor::facing),x
    beq @setDashSpeed
    ldy #$0300
    dec a
    beq @setDashSpeed
    ldy #$0003
    dec a
    beq @setDashSpeed
    ldy #$0083
@setDashSpeed:
    phy
    pla
    sta a:.loword(actors+Actor::xSpeed),x
    pla
    sta a:.loword(actors+Actor::ySpeed),x
@done:
    rts
@busy:
    lda a:.loword(actors+Actor::dashGaugeFlags),x
    and #$F0
    sta a:.loword(actors+Actor::dashGaugeFlags),x
    lda #$80
    trb z:dashNewButtons
    lda #$80
    trb z:dashHeldButtons
    rts
@blocked:
    lda #$42
    eor #$FF
    trb z:dashNewButtons
    stz z:dashHeldButtons
    stz z:dashHeldButtons+1
@return:
    rts
