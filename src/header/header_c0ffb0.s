; header/header_c0ffb0.s
; C0:FFB0-C1:0000  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00_2"

.export data_C0FFFC

    .incbin "rom/C0FFB0.bin"
    ; native-mode vectors: unused, unused, COP, BRK, ABORT
    .res 10, $FF
    .word $0100                         ; NMI: jump instruction in RAM
    .addr .loword(Reset_Entry)          ; unused slot (holds the RESET address)
    .word $0104                         ; IRQ: jump instruction in RAM
    ; emulation-mode vectors: unused, unused, COP, unused, ABORT, NMI
    .res 12, $00

data_C0FFFC:
    .addr .loword(Reset_Entry)          ; RESET
    .res 2, $FF                         ; IRQ/BRK
