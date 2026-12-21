; system/joypad.s
; C0:939F-C0:9550  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Joypad_PollSaveRegs, Joypad_Poll

; Joypad_Poll with D = 0 and DB = 0, saving P, D and DB.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts (Joypad_SoftReset after it does not return).
Joypad_PollSaveRegs:
    php
    phd
    phb
    rep #$20
    .a16
    lda #$0000
    tcd
    sep #$20
    .a8
    pha
    plb
    jsr Joypad_Poll
    plb
    pld
    plp
    rts

; Soft reset (L + R + Select + Start on any controller): jsl to the boot code.
Joypad_SoftReset:
    clc
    jsl Boot_ResetFar
    .byte $60

; Reads the pads (Joypad_ReadHardware) into joypadHeld; a pad word with any of bits
; 0-3 set (not a standard pad) is zeroed; L+R+Select+Start resets. Applies the
; button configs, then packs each pad as A X L R B Y Select Start and ORs the
; newly pressed bits into controllerNewButtons (kept until consumed).
; In: D = 0, 8-bit A. Uses joypadPrevious.
Joypad_Poll:
    sep #$20
    .a8
    jsr Joypad_ReadHardware
    rep #$20
    .a16
    lda z:joypadHeld
    bit #$000F
    beq @checkReset1
    stz z:joypadHeld
@checkReset1:
    cmp #JOY_SELECT|JOY_START|JOY_L|JOY_R
    beq Joypad_SoftReset
    lda z:joypadHeld+2
    bit #$000F
    beq @checkReset2
    stz z:joypadHeld+2
@checkReset2:
    cmp #JOY_SELECT|JOY_START|JOY_L|JOY_R
    beq Joypad_SoftReset
    lda z:joypadHeld+4
    bit #$000F
    beq @checkReset3
    stz z:joypadHeld+4
@checkReset3:
    cmp #JOY_SELECT|JOY_START|JOY_L|JOY_R
    beq Joypad_SoftReset
    jsr Joypad_ApplyButtonConfigs
    lda z:joypadHeld+5
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:joypadHeld+4
    sta z:packedPads+2
    lda z:joypadHeld+3
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:joypadHeld+2
    sta z:packedPads+1
    lda z:joypadHeld+1
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:joypadHeld
    sta z:packedPads
    eor z:joypadPrevious
    and z:packedPads
    ora z:controllerNewButtons
    sta z:controllerNewButtons
    lda z:packedPads+1
    eor z:joypadPrevious+1
    and z:packedPads+1
    ora z:controllerNewButtons+1
    sta z:controllerNewButtons+1
    lda z:packedPads+2
    eor z:joypadPrevious+2
    and z:packedPads+2
    ora z:controllerNewButtons+2
    sta z:controllerNewButtons+2
    lda z:packedPads
    sta z:joypadPrevious
    lda z:packedPads+1
    sta z:joypadPrevious+1
    lda z:packedPads+2
    sta z:joypadPrevious+2
    rts

; Applies controllerConfig to each of the three pads whose config byte is nonzero and which has a
; button down (Joypad_RemapButtons on its joypadHeld word).
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts, 8-bit A/X/Y.
Joypad_ApplyButtonConfigs:
    sep #$30
    .a8
    .i8
    ldx z:controllerConfig
    beq @pad2
    lda z:joypadHeld+1
    ora z:joypadHeld
    beq @pad2
    lda z:joypadHeld+1
    ldy z:joypadHeld
    jsr Joypad_RemapButtons
    sta z:joypadHeld+1
    sty z:joypadHeld
@pad2:
    ldx z:controllerConfig+1
    beq @pad3
    lda z:joypadHeld+3
    ora z:joypadHeld+2
    beq @pad3
    lda z:joypadHeld+3
    ldy z:joypadHeld+2
    jsr Joypad_RemapButtons
    sta z:joypadHeld+3
    sty z:joypadHeld+2
@pad3:
    ldx z:controllerConfig+2
    beq @done
    lda z:joypadHeld+5
    ora z:joypadHeld+4
    beq @done
    lda z:joypadHeld+5
    ldy z:joypadHeld+4
    jsr Joypad_RemapButtons
    sta z:joypadHeld+5
    sty z:joypadHeld+4
@done:
    rts

; Rearranges one pad word by its config byte. In: A = high byte (B Y Sel Start Up Down Left Right),
; Y = low byte (A X L R), X = config: bits 6-7 exchange A/B and X/Y between the bytes, bit 5 B<->Y,
; bit 4 A<->X, bit 3 X<->B, bit 2 Y<->A, bit 0 flips Left/Right, bit 1 Up/Down (when either is
; down). Out: A = high, Y = low. Uses remapPadHigh and remapSwapMask (z:$02-$03).
Joypad_RemapButtons:
    sta z:remapPadHigh
    txa
    .a8
    and #$C0
    beq @bits4and5
    sta z:remapSwapMask
    tya
    eor z:remapPadHigh
    and z:remapSwapMask
    sta z:remapSwapMask
    eor z:remapPadHigh
    sta z:remapPadHigh
    tya
    eor z:remapSwapMask
    tay
@bits4and5:
    txa
    and #$30
    beq @bits2and3
    bit #$20
    beq @exchangeLow67
    lda z:remapPadHigh
    and #.hibyte(JOY_Y|JOY_B)
    beq @testBit4
    cmp #.hibyte(JOY_Y|JOY_B)
    beq @testBit4
    lda z:remapPadHigh
    eor #.hibyte(JOY_Y|JOY_B)
    sta z:remapPadHigh
@testBit4:
    txa
    bit #$10
    beq @bits2and3
@exchangeLow67:
    tya
    and #JOY_A|JOY_X
    beq @bits2and3
    cmp #JOY_A|JOY_X
    beq @bits2and3
    tya
    eor #JOY_A|JOY_X
    tay
@bits2and3:
    txa
    and #$0C
    beq @bits0and1
    bit #$08
    beq @compareHigh6Low7
    tya
    bit #JOY_X
    beq @lowBit6Clear
    bit z:remapPadHigh
    bmi @testBit2
    bpl @swapLow6High7
@lowBit6Clear:
    bit z:remapPadHigh
    bpl @testBit2
@swapLow6High7:
    lda z:remapPadHigh
    eor #.hibyte(JOY_B)
    sta z:remapPadHigh
    tya
    eor #JOY_X
    tay
@testBit2:
    txa
    bit #$04
    beq @bits0and1
@compareHigh6Low7:
    lda z:remapPadHigh
    bit #.hibyte(JOY_Y)
    beq @highBit6Clear
    tya
    bmi @bits0and1
    bpl @swapHigh6Low7
@highBit6Clear:
    tya
    bpl @bits0and1
@swapHigh6Low7:
    lda z:remapPadHigh
    eor #.hibyte(JOY_Y)
    sta z:remapPadHigh
    tya
    eor #JOY_A
    tay
@bits0and1:
    txa
    and #$03
    beq @done
    lsr a
    bcc @testBit1
    lda z:remapPadHigh
    bit #.hibyte(JOY_RIGHT|JOY_LEFT)
    beq @testBit1
    eor #.hibyte(JOY_RIGHT|JOY_LEFT)
    sta z:remapPadHigh
@testBit1:
    txa
    bit #$02
    beq @done
    lda z:remapPadHigh
    bit #.hibyte(JOY_DOWN|JOY_UP)
    beq @done
    eor #.hibyte(JOY_DOWN|JOY_UP)
    sta z:remapPadHigh
@done:
    lda z:remapPadHigh
    rts

; Reads the pads through Joypad_ReadMultitap (multitap aware; A = 0 back means none). Without a
; multitap, a third controller that had characters is dropped: controllerCharMask+2 = 0, and
; controllerMask / heldControllerMask are cleared on the actor at X = (old mask & 6) << 8 (bit 1
; -> actor 1, bit 2 -> actor 2); if controllers 1 and 2 then drive nobody,
; Controller_ToggleCharacterFar with X = 0.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Joypad_ReadHardware:
    php
    jsl Joypad_ReadMultitap
    plp
    .a8
    and #$FF
    beq @noMultitap
@return:
    rts
@noMultitap:
    lda z:controllerCharMask+2
    beq @return
    stz z:controllerCharMask+2
    and #$06
    xba
    phb
    lda #$7E
    pha
    plb
    rep #$10
    .i16
    lda #$00
    tax
    stz a:.loword(actors+Actor::controllerMask),x
    stz a:.loword(actors+Actor::heldControllerMask),x
    plb
    lda z:controllerCharMask+1
    ora z:controllerCharMask
    bne @return
    sep #$30
    .i8
    ldx #$00
    jsl Controller_ToggleCharacterFar
    rts
