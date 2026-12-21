; field/bg_registers.s
; C1:FD37-C1:FDB8  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Party_WrapX, Map_SetBgRegistersFar, Map_SetBgRegisters

; Moves the party $400 pixels left: character 0's xPos - $400 is stored in all three characters' xPos
; (Field_ShiftPartyAndPanCamera). RTL.
Party_WrapX:
    rep #$20
    .a16
    lda f:actors+Actor::xPos
    sec
    sbc #$0400
    sta f:actors+Actor::xPos
    sta f:actors+1*.sizeof(Actor)+Actor::xPos
    sta f:actors+2*.sizeof(Actor)+Actor::xPos
    rtl

; Far entry of Map_SetBgRegisters.
Map_SetBgRegistersFar:
    jsr Map_SetBgRegisters
    rtl

; Sets the BG registers for a map: BGMODE 9 (mode 1, BG3 priority; bgModeShadow too), BG1SC $51, BG2SC
; $39, BG3SC $58 ($5C with mapChangeFlags bit 0), BG4SC 0, BG12NBA 0, BG34NBA 4. When mapHeaderFlags bits
; 3-7 are all set it switches to mode 7 with the identity matrix and enables interrupts (cli). RTS.
Map_SetBgRegisters:
    sep #$30
    .a8
    .i8
    lda #$09
    sta z:bgModeShadow
    sta a:BGMODE
    lda #$51
    sta a:BG1SC
    lda #$39
    sta a:BG2SC
    lda z:mapChangeFlags
    lsr a
    lda #$58
    bcc @storeBg3Sc
    lda #$5C
@storeBg3Sc:
    sta a:BG3SC
    stz a:BG4SC
    lda #$00
    and #$F0
    sta z:bgTileBaseNibble
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:bgTileBaseNibble
    sta a:BG12NBA
    lda #$40
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:BG34NBA
    lda z:mapHeaderFlags
    and #$F8
    cmp #$F8
    beq @mode7
    rts
@mode7:
    lda #$07
    sta z:bgModeShadow
    sta a:BGMODE
    lda #$01
    stz a:M7A
    sta a:M7A
    stz a:M7B
    stz a:M7B
    stz a:M7C
    stz a:M7C
    stz a:M7D
    sta a:M7D
    cli
    rts
