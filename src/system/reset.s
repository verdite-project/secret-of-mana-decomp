; system/reset.s
; C0:8000-C0:8038  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Joypad_PollFar, Reset_Entry, Field_StartFromFileSelect

; Far wrapper of Joypad_PollSaveRegs: reads the pads and updates joypadHeld and
; controllerNewButtons. Called with jsl from the menu code.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rtl.
Joypad_PollFar:
    jsr Joypad_PollSaveRegs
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
    ora #EVENT_ID_DOOR
    jsl Event_TriggerFar
    sep #$20
    .a8
    stz z:mapChangeState
    lda #$A0
    sta z:doorMode
    jmp Field_RunMainLoop
