; data/bank_d1_0000.s
; D1:0000-D2:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D1"

.export data_D10000, data_D10240, data_D10480, data_D105C0, data_D1F5B0, data_D1F600, data_D1F602
.export data_D1F604, data_D1F606, data_D1F608

data_D10000:
    .incbin "rom/D10000.bin", $0, $240

data_D10240:
    .incbin "rom/D10000.bin", $240, $240

data_D10480:
    .incbin "rom/D10000.bin", $480, $140

data_D105C0:
    .incbin "rom/D10000.bin", $5C0, $AE4
    .res 104, $00
    .incbin "rom/D1110C.bin"
    .res 44, $00
    .incbin "rom/D111D9.bin"
    .res 38, $00
    .incbin "rom/D112D2.bin"
    .res 32, $00
    .incbin "rom/D112F4.bin"
    .res 40, $00
    .incbin "rom/D113D2.bin"
    .res 33, $00
    .incbin "rom/D113F4.bin"
    .res 33, $00
    .incbin "rom/D11416.bin"
    .res 115, $00
    .incbin "rom/D1150E.bin"
    .res 132, $00
    .incbin "rom/D11610.bin"
    .res 36, $00
    .incbin "rom/D116D2.bin"
    .res 61, $00
    .incbin "rom/D11716.bin"
    .res 60, $00
    .incbin "rom/D117E1.bin"
    .res 50, $00
    .incbin "rom/D11816.bin"
    .res 101, $00
    .incbin "rom/D1190C.bin"
    .res 44, $00
    .incbin "rom/D119D9.bin"
    .res 43, $00
    .incbin "rom/D11AD2.bin"
    .res 32, $00
    .incbin "rom/D11AF5.bin"
    .res 40, $00
    .incbin "rom/D11BD2.bin"
    .res 113, $00
    .incbin "rom/D11D0C.bin"
    .res 122, $00
    .incbin "rom/D11E0C.bin"
    .res 36, $00
    .incbin "rom/D11ED2.bin"
    .res 45, $00
    .incbin "rom/D11F0C.bin"
    .res 51, $00
    .incbin "rom/D11FD6.bin"
    .res 44, $00
    .incbin "rom/D12010.bin"
    .res 55, $00
    .incbin "rom/D125A3.bin"
    .res 69, $00
    .incbin "rom/D129A9.bin"
    .res 43, $00
    .incbin "rom/D129D9.bin"
    .res 57, $00
    .incbin "rom/D12B1D.bin"
    .res 69, $00
    .incbin "rom/D12BA9.bin"
    .res 43, $00
    .incbin "rom/D12BD9.bin"
    .res 39, $00
    .incbin "rom/D12DA9.bin"
    .res 43, $00
    .incbin "rom/D12DD9.bin"
    .res 33, $00
    .incbin "rom/D12FA9.bin"
    .res 43, $00
    .incbin "rom/D12FD9.bin"
    .res 74, $FF
    .incbin "rom/D13F00.bin"
    .res 194, $FF
    .incbin "rom/D15C00.bin"
    .res 57, $FF
    .incbin "rom/D19800.bin"
    .res 162, $FF
    .incbin "rom/D1F101.bin", $0, $4AF

data_D1F5B0:
    .incbin "rom/D1F101.bin", $4AF, $50

data_D1F600:
    .incbin "rom/D1F101.bin", $4FF, $2

data_D1F602:
    .incbin "rom/D1F101.bin", $501, $2

data_D1F604:
    .incbin "rom/D1F101.bin", $503, $2

data_D1F606:
    .incbin "rom/D1F101.bin", $505, $2

data_D1F608:
    .incbin "rom/D1F101.bin", $507, $4A8
    .res 40, $00
    .incbin "rom/D1FAD8.bin"
