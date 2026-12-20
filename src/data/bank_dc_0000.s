; data/bank_dc_0000.s
; DC:0000-DC:F927
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DC"

.export data_DC0000, data_DCE000, data_DCE010, data_DCE020, data_DCE024, data_DCE028, data_DCE02A
.export data_DCE068, data_DCE078, data_DCE080, data_DCE088, data_DCE090, data_DCE098, data_DCE0A0
.export data_DCE0A8, data_DCE0D0, data_DCE103, data_DCE136, data_DCE146, data_DCE14E, data_DCE156
.export data_DCE15E, data_DCE166, data_DCE16E, data_DCE176, data_DCE17E, data_DCE182, data_DCE18A
.export data_DCE1AA, data_DCE1CA, data_DCE1EA, data_DCE21C, data_DCE24E, data_DCE256, data_DCE25E
.export data_DCE262, data_DCE266, data_DCE26C, data_DCE270, data_DCE274, data_DCE27A, data_DCE282
.export data_DCE28A, data_DCE292, data_DCE29A, data_DCE2A2, data_DCE2A9, data_DCE2AD, data_DCE2B1
.export data_DCE2B7, data_DCE2BD, data_DCE2C3, data_DCE2C5, data_DCE2DB, data_DCE2E7, data_DCE314
.export data_DCE31C, data_DCE324, data_DCE32E, data_DCE332, data_DCE338, data_DCE33E, data_DCE344
.export data_DCE34A, data_DCE34E, data_DCE356, data_DCE366, data_DCE372, data_DCE37E, data_DCE386
.export data_DCE38A, data_DCE398, data_DCE39A, data_DCE39C, data_DCE39E, data_DCE3A0, data_DCE3A2
.export data_DCE3B8, data_DCE3BA, data_DCE3D0, data_DCE3D2, data_DCE3D8, data_DCE3DA, data_DCE3E0
.export data_DCE3E8, data_DCE3EE, data_DCE3F4, data_DCE400, data_DCE402, data_DCE404, data_DCE406
.export data_DCE420, data_DCE422, data_DCE440, data_DCE442, data_DCE461, data_DCE469, data_DCE471
.export data_DCE475, data_DCE479, data_DCE481, data_DCE489, data_DCE497, data_DCE4A9, data_DCE4F9
.export data_DCE4FB, data_DCE4FD, data_DCE4FF, data_DCE501, data_DCE507, data_DCE50D, data_DCE511
.export data_DCE515, data_DCE519, data_DCE51D, data_DCE51F, data_DCE521, data_DCE523, data_DCE525
.export data_DCE535, data_DCE567, data_DCE56F, data_DCE577, data_DCE57F, data_DCE585, data_DCE58D
.export data_DCE595, data_DCE59D, data_DCE5A5, data_DCE5AD, data_DCE5B5, data_DCE5C5, data_DCE5CB
.export data_DCE5D1, data_DCE5D7, data_DCE5FB, data_DCE62B, data_DCE633, data_DCE637, data_DCE63B
.export data_DCE643, data_DCE645, data_DCE653, data_DCE655, data_DCE683, data_DCE6C1, data_DCE6FF
.export data_DCE73D, data_DCE77B, data_DCE7B9, data_DCE800, data_DCF240, data_DCF800, data_DCF801
.export data_DCF802, data_DCF803, data_DCF804, data_DCF806, data_DCF807, data_DCF808, data_DCF80A
.export data_DCF80B, data_DCF80C, data_DCF80E, data_DCF838, data_DCF83D, data_DCF842, data_DCF88F
.export data_DCF899

data_DC0000:
    .incbin "assets/gfx/sprites/DC0000.bin"
    .res 128, $FF

data_DC01C0:
    .incbin "assets/gfx/sprites/DC01C0.bin"

data_DC04C0:
    .incbin "assets/gfx/sprites/DC04C0.bin"
    .res 960, $FF

data_DC0900:
    .incbin "assets/gfx/sprites/DC0900.bin"

data_DC1280:
    .incbin "assets/gfx/sprites/DC1280.bin"

data_DC1880:
    .incbin "assets/gfx/sprites/DC1880.bin"

data_DC2200:
    .incbin "assets/gfx/sprites/DC2200.bin"

data_DC2C80:
    .incbin "assets/gfx/sprites/DC2C80.bin"
    .res 1120, $00

data_DC3580:
    .incbin "assets/gfx/sprites/DC3580.bin"

data_DC4700:
    .incbin "assets/gfx/sprites/DC4700.bin"

data_DC4BC0:
    .incbin "assets/gfx/sprites/DC4BC0.bin"

data_DC5240:
    .incbin "assets/gfx/sprites/DC5240.bin"

data_DC5900:
    .incbin "assets/gfx/sprites/DC5900.bin"

data_DC6100:
    .incbin "assets/gfx/sprites/DC6100.bin"

data_DC6280:
    .incbin "assets/gfx/sprites/DC6280.bin"

data_DC6640:
    .incbin "assets/gfx/sprites/DC6640.bin"

data_DC69C0:
    .incbin "assets/gfx/sprites/DC69C0.bin"

data_DC6BC0:
    .incbin "assets/gfx/sprites/DC6BC0.bin"

data_DC7880:
    .incbin "assets/gfx/sprites/DC7880.bin"
    .res 416, $FF

data_DC7E60:
    .incbin "assets/gfx/bg/DC7E60.bin"

data_DCE000:
    .incbin "rom/DCE000.bin", $0, $10

data_DCE010:
    .incbin "rom/DCE000.bin", $10, $10

data_DCE020:
    .incbin "rom/DCE000.bin", $20, $4

data_DCE024:
    .incbin "rom/DCE000.bin", $24, $4

data_DCE028:
    .incbin "rom/DCE000.bin", $28, $2

data_DCE02A:
    .incbin "rom/DCE000.bin", $2A, $3E

data_DCE068:
    .incbin "rom/DCE000.bin", $68, $10

data_DCE078:
    .incbin "rom/DCE000.bin", $78, $8

data_DCE080:
    .incbin "rom/DCE000.bin", $80, $8

data_DCE088:
    .incbin "rom/DCE000.bin", $88, $8

data_DCE090:
    .incbin "rom/DCE000.bin", $90, $8

data_DCE098:
    .incbin "rom/DCE000.bin", $98, $8

data_DCE0A0:
    .incbin "rom/DCE000.bin", $A0, $8

data_DCE0A8:
    .incbin "rom/DCE000.bin", $A8, $28

data_DCE0D0:
    .incbin "rom/DCE000.bin", $D0, $33

data_DCE103:
    .incbin "rom/DCE000.bin", $103, $33

data_DCE136:
    .incbin "rom/DCE000.bin", $136, $10

data_DCE146:
    .incbin "rom/DCE000.bin", $146, $8

data_DCE14E:
    .incbin "rom/DCE000.bin", $14E, $8

data_DCE156:
    .incbin "rom/DCE000.bin", $156, $8

data_DCE15E:
    .incbin "rom/DCE000.bin", $15E, $8

data_DCE166:
    .incbin "rom/DCE000.bin", $166, $8

data_DCE16E:
    .incbin "rom/DCE000.bin", $16E, $8

data_DCE176:
    .incbin "rom/DCE000.bin", $176, $8

data_DCE17E:
    .incbin "rom/DCE000.bin", $17E, $4

data_DCE182:
    .incbin "rom/DCE000.bin", $182, $8

data_DCE18A:
    .incbin "rom/DCE000.bin", $18A, $20

data_DCE1AA:
    .incbin "rom/DCE000.bin", $1AA, $20

data_DCE1CA:
    .incbin "rom/DCE000.bin", $1CA, $20

data_DCE1EA:
    .incbin "rom/DCE000.bin", $1EA, $32

data_DCE21C:
    .incbin "rom/DCE000.bin", $21C, $32

data_DCE24E:
    .incbin "rom/DCE000.bin", $24E, $8

data_DCE256:
    .incbin "rom/DCE000.bin", $256, $8

data_DCE25E:
    .incbin "rom/DCE000.bin", $25E, $4

data_DCE262:
    .incbin "rom/DCE000.bin", $262, $4

data_DCE266:
    .incbin "rom/DCE000.bin", $266, $6

data_DCE26C:
    .incbin "rom/DCE000.bin", $26C, $4

data_DCE270:
    .incbin "rom/DCE000.bin", $270, $4

data_DCE274:
    .incbin "rom/DCE000.bin", $274, $6

data_DCE27A:
    .incbin "rom/DCE000.bin", $27A, $8

data_DCE282:
    .incbin "rom/DCE000.bin", $282, $8

data_DCE28A:
    .incbin "rom/DCE000.bin", $28A, $8

data_DCE292:
    .incbin "rom/DCE000.bin", $292, $8

data_DCE29A:
    .incbin "rom/DCE000.bin", $29A, $8

data_DCE2A2:
    .incbin "rom/DCE000.bin", $2A2, $7

data_DCE2A9:
    .incbin "rom/DCE000.bin", $2A9, $4

data_DCE2AD:
    .incbin "rom/DCE000.bin", $2AD, $4

data_DCE2B1:
    .incbin "rom/DCE000.bin", $2B1, $6

data_DCE2B7:
    .incbin "rom/DCE000.bin", $2B7, $6

data_DCE2BD:
    .incbin "rom/DCE000.bin", $2BD, $6

data_DCE2C3:
    .incbin "rom/DCE000.bin", $2C3, $2

data_DCE2C5:
    .incbin "rom/DCE000.bin", $2C5, $16

data_DCE2DB:
    .incbin "rom/DCE000.bin", $2DB, $C

data_DCE2E7:
    .incbin "rom/DCE000.bin", $2E7, $2D

data_DCE314:
    .incbin "rom/DCE000.bin", $314, $8

data_DCE31C:
    .incbin "rom/DCE000.bin", $31C, $8

data_DCE324:
    .incbin "rom/DCE000.bin", $324, $A

data_DCE32E:
    .incbin "rom/DCE000.bin", $32E, $4

data_DCE332:
    .incbin "rom/DCE000.bin", $332, $6

data_DCE338:
    .incbin "rom/DCE000.bin", $338, $6

data_DCE33E:
    .incbin "rom/DCE000.bin", $33E, $6

data_DCE344:
    .incbin "rom/DCE000.bin", $344, $6

data_DCE34A:
    .incbin "rom/DCE000.bin", $34A, $4

data_DCE34E:
    .incbin "rom/DCE000.bin", $34E, $8

data_DCE356:
    .incbin "rom/DCE000.bin", $356, $10

data_DCE366:
    .incbin "rom/DCE000.bin", $366, $C

data_DCE372:
    .incbin "rom/DCE000.bin", $372, $C

data_DCE37E:
    .incbin "rom/DCE000.bin", $37E, $8

data_DCE386:
    .incbin "rom/DCE000.bin", $386, $4

data_DCE38A:
    .incbin "rom/DCE000.bin", $38A, $E

data_DCE398:
    .incbin "rom/DCE000.bin", $398, $2

data_DCE39A:
    .incbin "rom/DCE000.bin", $39A, $2

data_DCE39C:
    .incbin "rom/DCE000.bin", $39C, $2

data_DCE39E:
    .incbin "rom/DCE000.bin", $39E, $2

data_DCE3A0:
    .incbin "rom/DCE000.bin", $3A0, $2

data_DCE3A2:
    .incbin "rom/DCE000.bin", $3A2, $16

data_DCE3B8:
    .incbin "rom/DCE000.bin", $3B8, $2

data_DCE3BA:
    .incbin "rom/DCE000.bin", $3BA, $16

data_DCE3D0:
    .incbin "rom/DCE000.bin", $3D0, $2

data_DCE3D2:
    .incbin "rom/DCE000.bin", $3D2, $6

data_DCE3D8:
    .incbin "rom/DCE000.bin", $3D8, $2

data_DCE3DA:
    .incbin "rom/DCE000.bin", $3DA, $6

data_DCE3E0:
    .incbin "rom/DCE000.bin", $3E0, $8

data_DCE3E8:
    .incbin "rom/DCE000.bin", $3E8, $6

data_DCE3EE:
    .incbin "rom/DCE000.bin", $3EE, $6

data_DCE3F4:
    .incbin "rom/DCE000.bin", $3F4, $C

data_DCE400:
    .incbin "rom/DCE000.bin", $400, $2

data_DCE402:
    .incbin "rom/DCE000.bin", $402, $2

data_DCE404:
    .incbin "rom/DCE000.bin", $404, $2

data_DCE406:
    .incbin "rom/DCE000.bin", $406, $1A

data_DCE420:
    .incbin "rom/DCE000.bin", $420, $2

data_DCE422:
    .incbin "rom/DCE000.bin", $422, $1E

data_DCE440:
    .incbin "rom/DCE000.bin", $440, $2

data_DCE442:
    .incbin "rom/DCE000.bin", $442, $1F

data_DCE461:
    .incbin "rom/DCE000.bin", $461, $8

data_DCE469:
    .incbin "rom/DCE000.bin", $469, $8

data_DCE471:
    .incbin "rom/DCE000.bin", $471, $4

data_DCE475:
    .incbin "rom/DCE000.bin", $475, $4

data_DCE479:
    .incbin "rom/DCE000.bin", $479, $8

data_DCE481:
    .incbin "rom/DCE000.bin", $481, $8

data_DCE489:
    .incbin "rom/DCE000.bin", $489, $E

data_DCE497:
    .incbin "rom/DCE000.bin", $497, $12

data_DCE4A9:
    .incbin "rom/DCE000.bin", $4A9, $50

data_DCE4F9:
    .incbin "rom/DCE000.bin", $4F9, $2

data_DCE4FB:
    .incbin "rom/DCE000.bin", $4FB, $2

data_DCE4FD:
    .incbin "rom/DCE000.bin", $4FD, $2

data_DCE4FF:
    .incbin "rom/DCE000.bin", $4FF, $2

data_DCE501:
    .incbin "rom/DCE000.bin", $501, $6

data_DCE507:
    .incbin "rom/DCE000.bin", $507, $6

data_DCE50D:
    .incbin "rom/DCE000.bin", $50D, $4

data_DCE511:
    .incbin "rom/DCE000.bin", $511, $4

data_DCE515:
    .incbin "rom/DCE000.bin", $515, $4

data_DCE519:
    .incbin "rom/DCE000.bin", $519, $4

data_DCE51D:
    .incbin "rom/DCE000.bin", $51D, $2

data_DCE51F:
    .incbin "rom/DCE000.bin", $51F, $2

data_DCE521:
    .incbin "rom/DCE000.bin", $521, $2

data_DCE523:
    .incbin "rom/DCE000.bin", $523, $2

data_DCE525:
    .incbin "rom/DCE000.bin", $525, $10

data_DCE535:
    .incbin "rom/DCE000.bin", $535, $32

data_DCE567:
    .incbin "rom/DCE000.bin", $567, $8

data_DCE56F:
    .incbin "rom/DCE000.bin", $56F, $8

data_DCE577:
    .incbin "rom/DCE000.bin", $577, $8

data_DCE57F:
    .incbin "rom/DCE000.bin", $57F, $6

data_DCE585:
    .incbin "rom/DCE000.bin", $585, $8

data_DCE58D:
    .incbin "rom/DCE000.bin", $58D, $8

data_DCE595:
    .incbin "rom/DCE000.bin", $595, $8

data_DCE59D:
    .incbin "rom/DCE000.bin", $59D, $8

data_DCE5A5:
    .incbin "rom/DCE000.bin", $5A5, $8

data_DCE5AD:
    .incbin "rom/DCE000.bin", $5AD, $8

data_DCE5B5:
    .incbin "rom/DCE000.bin", $5B5, $10

data_DCE5C5:
    .incbin "rom/DCE000.bin", $5C5, $6

data_DCE5CB:
    .incbin "rom/DCE000.bin", $5CB, $6

data_DCE5D1:
    .incbin "rom/DCE000.bin", $5D1, $6

data_DCE5D7:
    .incbin "rom/DCE000.bin", $5D7, $24

data_DCE5FB:
    .incbin "rom/DCE000.bin", $5FB, $30

data_DCE62B:
    .incbin "rom/DCE000.bin", $62B, $8

data_DCE633:
    .incbin "rom/DCE000.bin", $633, $4

data_DCE637:
    .incbin "rom/DCE000.bin", $637, $4

data_DCE63B:
    .incbin "rom/DCE000.bin", $63B, $8

data_DCE643:
    .incbin "rom/DCE000.bin", $643, $2

data_DCE645:
    .incbin "rom/DCE000.bin", $645, $E

data_DCE653:
    .incbin "rom/DCE000.bin", $653, $2

data_DCE655:
    .incbin "rom/DCE000.bin", $655, $2E

data_DCE683:
    .incbin "rom/DCE000.bin", $683, $3E

data_DCE6C1:
    .incbin "rom/DCE000.bin", $6C1, $3E

data_DCE6FF:
    .incbin "rom/DCE000.bin", $6FF, $3E

data_DCE73D:
    .incbin "rom/DCE000.bin", $73D, $3E

data_DCE77B:
    .incbin "rom/DCE000.bin", $77B, $3E

data_DCE7B9:
    .incbin "rom/DCE000.bin", $7B9, $47

data_DCE800:
    .incbin "assets/lz/lz_DCE800.lz"
    .incbin "rom/DCF02F.bin"

data_DCF240:
    .incbin "assets/lz/lz_DCF240.lz"
    .incbin "rom/DCF7FA.bin", $0, $6

data_DCF800:
    .incbin "rom/DCF7FA.bin", $6, $1

data_DCF801:
    .incbin "rom/DCF7FA.bin", $7, $1

data_DCF802:
    .incbin "rom/DCF7FA.bin", $8, $1

data_DCF803:
    .incbin "rom/DCF7FA.bin", $9, $1

data_DCF804:
    .incbin "rom/DCF7FA.bin", $A, $2

data_DCF806:
    .incbin "rom/DCF7FA.bin", $C, $1

data_DCF807:
    .incbin "rom/DCF7FA.bin", $D, $1

data_DCF808:
    .incbin "rom/DCF7FA.bin", $E, $2

data_DCF80A:
    .incbin "rom/DCF7FA.bin", $10, $1

data_DCF80B:
    .incbin "rom/DCF7FA.bin", $11, $1

data_DCF80C:
    .incbin "rom/DCF7FA.bin", $12, $2

data_DCF80E:
    .incbin "rom/DCF7FA.bin", $14, $2A

data_DCF838:
    .incbin "rom/DCF7FA.bin", $3E, $5

data_DCF83D:
    .incbin "rom/DCF7FA.bin", $43, $5

data_DCF842:
    .incbin "rom/DCF7FA.bin", $48, $4D

data_DCF88F:
    .incbin "rom/DCF7FA.bin", $95, $A

data_DCF899:
    .incbin "rom/DCF7FA.bin", $9F, $6E
    .res 32, $FF
