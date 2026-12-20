; module_e/module_e_c1100c.s
; C1:100C-C1:2257
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export sub_C1100C, sub_C1102B, sub_C1104A, sub_C11069, sub_C11088, sub_C110A7, sub_C110C6
.export sub_C110E5, sub_C110FB, sub_C11111, sub_C11127, sub_C1113D, sub_C11153, sub_C11169
.export sub_C1117F, sub_C11195, sub_C111AA, sub_C111BF, sub_C111D4, sub_C111E9, sub_C11200
.export sub_C11217, sub_C1122E, sub_C11245, sub_C1125A, sub_C11271, sub_C11286, sub_C1129B
.export sub_C112B0, sub_C112C5, sub_C112DA, sub_C112F1, sub_C11308, sub_C1131F, sub_C11331
.export sub_C11343, sub_C11355, sub_C11367, sub_C11379, sub_C1138B, sub_C1139D, sub_C113AF
.export sub_C113C1, sub_C113D3, sub_C113E5, sub_C113F7, sub_C11409, sub_C1141B, sub_C1142D
.export sub_C1143F, sub_C11451, sub_C11463, sub_C11475, sub_C11487, sub_C11499, sub_C114AB
.export sub_C114BC, sub_C114C5, sub_C114CD, sub_C114DF, sub_C114F1, sub_C11503, sub_C11515
.export sub_C11527, sub_C11539, sub_C1154B, sub_C1155D, sub_C1156F, sub_C11581, sub_C11593
.export sub_C115A5, sub_C115B7, sub_C115C9, sub_C115DB, sub_C115ED, sub_C115FF, sub_C11611
.export sub_C11623, sub_C11635, sub_C11646, sub_C1164F, sub_C11657, sub_C11673, sub_C116B8
.export sub_C116C7, sub_C116D6, sub_C116E5, sub_C1171D, sub_C11726, sub_C1172F, sub_C11738
.export sub_C11741, sub_C11756, sub_C1176B, sub_C11780, sub_C11795, sub_C117AA, sub_C117BF
.export sub_C117D4, sub_C117E9, sub_C11800, sub_C11817, sub_C1182E, sub_C11845, sub_C1185A
.export sub_C1186F, sub_C11884, sub_C11899, sub_C118C4, sub_C118EF, sub_C1191A, sub_C119F1
.export sub_C119FE, sub_C11A40, sub_C11A82, sub_C11AC8, sub_C11B0E, sub_C11B51, sub_C11B98
.export sub_C11BDC, sub_C11C24, sub_C11C8E, sub_C11CB0, sub_C11CFF, sub_C11D52, sub_C11D5C
.export sub_C11D74, sub_C11D8E, sub_C11DAA, sub_C11DB4, sub_C11DCD, sub_C11DF8, sub_C11E02
.export sub_C11E47, sub_C11E98, sub_C11F37, sub_C11F4B, sub_C11F66, sub_C11F98, sub_C11FC8
.export sub_C11FD1, sub_C11FDE, sub_C12042, sub_C1205A, sub_C12072, sub_C1208A, sub_C120A4
.export sub_C120BE, sub_C120D8, sub_C120F2, sub_C1210E, sub_C12124, sub_C1213A, sub_C1214D
.export sub_C12168, sub_C12183, sub_C12194, sub_C121DD, sub_C12226

sub_C1100C:
    jsr sub_C105A5
    bne @loc_C11022
    jsr sub_C10404
    xba
    .a8
    bit #$FC
    bne @loc_C11022
    jsr sub_C10358
    cmp #$30
    beq @loc_C11027
    bcc @loc_C11027
@loc_C11022:
    jsr sub_C10285
    bra @loc_C1102A
@loc_C11027:
    jsr sub_C10213
@loc_C1102A:
    rts

sub_C1102B:
    jsr sub_C105BA
    bne @loc_C11041
    jsr sub_C10404
    xba
    .a8
    bit #$F3
    bne @loc_C11041
    jsr sub_C10358
    cmp #$08
    beq @loc_C11046
    bcc @loc_C11046
@loc_C11041:
    jsr sub_C10285
    bra @loc_C11049
@loc_C11046:
    jsr sub_C10213
@loc_C11049:
    rts

sub_C1104A:
    jsr sub_C105BA
    bne @loc_C11060
    jsr sub_C10404
    xba
    .a8
    bit #$F3
    bne @loc_C11060
    jsr sub_C10358
    cmp #$04
    beq @loc_C11065
    bcc @loc_C11065
@loc_C11060:
    jsr sub_C10285
    bra @loc_C11068
@loc_C11065:
    jsr sub_C10213
@loc_C11068:
    rts

sub_C11069:
    jsr sub_C105BA
    bne @loc_C1107F
    jsr sub_C10404
    xba
    .a8
    bit #$F3
    bne @loc_C1107F
    jsr sub_C10358
    cmp #$30
    beq @loc_C11084
    bcc @loc_C11084
@loc_C1107F:
    jsr sub_C10285
    bra @loc_C11087
@loc_C11084:
    jsr sub_C10213
@loc_C11087:
    rts

sub_C11088:
    jsr sub_C105BA
    bne @loc_C1109E
    jsr sub_C10404
    xba
    .a8
    bit #$FC
    bne @loc_C1109E
    jsr sub_C10358
    cmp #$08
    beq @loc_C110A3
    bcc @loc_C110A3
@loc_C1109E:
    jsr sub_C10285
    bra @loc_C110A6
@loc_C110A3:
    jsr sub_C10213
@loc_C110A6:
    rts

sub_C110A7:
    jsr sub_C105BA
    bne @loc_C110BD
    jsr sub_C10404
    xba
    .a8
    bit #$FC
    bne @loc_C110BD
    jsr sub_C10358
    cmp #$04
    beq @loc_C110C2
    bcc @loc_C110C2
@loc_C110BD:
    jsr sub_C10285
    bra @loc_C110C5
@loc_C110C2:
    jsr sub_C10213
@loc_C110C5:
    rts

sub_C110C6:
    jsr sub_C105BA
    bne @loc_C110DC
    jsr sub_C10404
    xba
    .a8
    bit #$FC
    bne @loc_C110DC
    jsr sub_C10358
    cmp #$30
    beq @loc_C110E1
    bcc @loc_C110E1
@loc_C110DC:
    jsr sub_C10285
    bra @loc_C110E4
@loc_C110E1:
    jsr sub_C10213
@loc_C110E4:
    rts

sub_C110E5:
    jsr sub_C105A5
    bne @loc_C110F2
    jsr sub_C10404
    xba
    .a8
    bit #$08
    bne @loc_C110F7
@loc_C110F2:
    jsr sub_C10285
    bra @loc_C110FA
@loc_C110F7:
    jsr sub_C10213
@loc_C110FA:
    rts

sub_C110FB:
    jsr sub_C105A5
    bne @loc_C11108
    jsr sub_C10404
    xba
    .a8
    bit #$04
    bne @loc_C1110D
@loc_C11108:
    jsr sub_C10285
    bra @loc_C11110
@loc_C1110D:
    jsr sub_C10213
@loc_C11110:
    rts

sub_C11111:
    jsr sub_C105A5
    bne @loc_C1111E
    jsr sub_C10404
    xba
    .a8
    bit #$02
    bne @loc_C11123
@loc_C1111E:
    jsr sub_C10285
    bra @loc_C11126
@loc_C11123:
    jsr sub_C10213
@loc_C11126:
    rts

sub_C11127:
    jsr sub_C105A5
    bne @loc_C11134
    jsr sub_C10404
    xba
    .a8
    bit #$01
    bne @loc_C11139
@loc_C11134:
    jsr sub_C10285
    bra @loc_C1113C
@loc_C11139:
    jsr sub_C10213
@loc_C1113C:
    rts

sub_C1113D:
    jsr sub_C105BA
    bne @loc_C1114A
    jsr sub_C10404
    xba
    .a8
    bit #$03
    bne @loc_C1114F
@loc_C1114A:
    jsr sub_C10285
    bra @loc_C11152
@loc_C1114F:
    jsr sub_C10213
@loc_C11152:
    rts

sub_C11153:
    jsr sub_C105BA
    bne @loc_C11160
    jsr sub_C10404
    xba
    .a8
    bit #$03
    bne @loc_C11165
@loc_C11160:
    jsr sub_C10285
    bra @loc_C11168
@loc_C11165:
    jsr sub_C10213
@loc_C11168:
    rts

sub_C11169:
    jsr sub_C105BA
    bne @loc_C11176
    jsr sub_C10404
    xba
    .a8
    bit #$03
    bne @loc_C1117B
@loc_C11176:
    jsr sub_C10285
    bra @loc_C1117E
@loc_C1117B:
    jsr sub_C10213
@loc_C1117E:
    rts

sub_C1117F:
    jsr sub_C105BA
    bne @loc_C1118C
    jsr sub_C10404
    xba
    .a8
    bit #$03
    bne @loc_C11191
@loc_C1118C:
    jsr sub_C10285
    bra @loc_C11194
@loc_C11191:
    jsr sub_C10213
@loc_C11194:
    rts

sub_C11195:
    jsr sub_C105A5
    bne @loc_C111A1
    jsr sub_C10358
    .a8
    cmp #$01
    beq @loc_C111A6
@loc_C111A1:
    jsr sub_C10285
    bra @loc_C111A9
@loc_C111A6:
    jsr sub_C10213
@loc_C111A9:
    rts

sub_C111AA:
    jsr sub_C105A5
    bne @loc_C111B6
    jsr sub_C10358
    .a8
    cmp #$02
    beq @loc_C111BB
@loc_C111B6:
    jsr sub_C10285
    bra @loc_C111BE
@loc_C111BB:
    jsr sub_C10213
@loc_C111BE:
    rts

sub_C111BF:
    jsr sub_C105A5
    bne @loc_C111CB
    jsr sub_C10358
    .a8
    cmp #$04
    beq @loc_C111D0
@loc_C111CB:
    jsr sub_C10285
    bra @loc_C111D3
@loc_C111D0:
    jsr sub_C10213
@loc_C111D3:
    rts

sub_C111D4:
    jsr sub_C105A5
    bne @loc_C111E0
    jsr sub_C10358
    .a8
    cmp #$08
    beq @loc_C111E5
@loc_C111E0:
    jsr sub_C10285
    bra @loc_C111E8
@loc_C111E5:
    jsr sub_C10213
@loc_C111E8:
    rts

sub_C111E9:
    jsr sub_C105A5
    bne @loc_C111F7
    jsr sub_C10358
    .a8
    cmp #$02
    beq @loc_C111FC
    bcc @loc_C111FC
@loc_C111F7:
    jsr sub_C10285
    bra @loc_C111FF
@loc_C111FC:
    jsr sub_C10213
@loc_C111FF:
    rts

sub_C11200:
    jsr sub_C105A5
    bne @loc_C1120E
    jsr sub_C10358
    .a8
    cmp #$04
    beq @loc_C11213
    bcc @loc_C11213
@loc_C1120E:
    jsr sub_C10285
    bra @loc_C11216
@loc_C11213:
    jsr sub_C10213
@loc_C11216:
    rts

sub_C11217:
    jsr sub_C105A5
    bne @loc_C11225
    jsr sub_C10358
    .a8
    cmp #$08
    beq @loc_C1122A
    bcc @loc_C1122A
@loc_C11225:
    jsr sub_C10285
    bra @loc_C1122D
@loc_C1122A:
    jsr sub_C10213
@loc_C1122D:
    rts

sub_C1122E:
    jsr sub_C105A5
    bne @loc_C1123C
    jsr sub_C10358
    .a8
    cmp #$30
    beq @loc_C11241
    bcc @loc_C11241
@loc_C1123C:
    jsr sub_C10285
    bra @loc_C11244
@loc_C11241:
    jsr sub_C10213
@loc_C11244:
    rts

sub_C11245:
    jsr sub_C105A5
    bne @loc_C11251
    jsr sub_C10358
    .a8
    bit #$10
    bne @loc_C11256
@loc_C11251:
    jsr sub_C10285
    bra @loc_C11259
@loc_C11256:
    jsr sub_C10213
@loc_C11259:
    rts

sub_C1125A:
    jsr sub_C105BA
    bne @loc_C11268
    jsr sub_C10358
    .a8
    cmp #$30
    beq @loc_C1126D
    bcc @loc_C1126D
@loc_C11268:
    jsr sub_C10285
    bra @loc_C11270
@loc_C1126D:
    jsr sub_C10213
@loc_C11270:
    rts

sub_C11271:
    jsr sub_C105BA
    bne @loc_C1127D
    jsr sub_C10358
    .a8
    bit #$10
    bne @loc_C11282
@loc_C1127D:
    jsr sub_C10285
    bra @loc_C11285
@loc_C11282:
    jsr sub_C10213
@loc_C11285:
    rts

sub_C11286:
    jsr sub_C105BA
    bne @loc_C11292
    jsr sub_C10358
    .a8
    cmp #$01
    beq @loc_C11297
@loc_C11292:
    jsr sub_C10285
    bra @loc_C1129A
@loc_C11297:
    jsr sub_C10213
@loc_C1129A:
    rts

sub_C1129B:
    jsr sub_C105BA
    bne @loc_C112A7
    jsr sub_C10358
    .a8
    cmp #$02
    beq @loc_C112AC
@loc_C112A7:
    jsr sub_C10285
    bra @loc_C112AF
@loc_C112AC:
    jsr sub_C10213
@loc_C112AF:
    rts

sub_C112B0:
    jsr sub_C105BA
    bne @loc_C112BC
    jsr sub_C10358
    .a8
    cmp #$04
    beq @loc_C112C1
@loc_C112BC:
    jsr sub_C10285
    bra @loc_C112C4
@loc_C112C1:
    jsr sub_C10213
@loc_C112C4:
    rts

sub_C112C5:
    jsr sub_C105BA
    bne @loc_C112D1
    jsr sub_C10358
    .a8
    cmp #$08
    beq @loc_C112D6
@loc_C112D1:
    jsr sub_C10285
    bra @loc_C112D9
@loc_C112D6:
    jsr sub_C10213
@loc_C112D9:
    rts

sub_C112DA:
    jsr sub_C105BA
    bne @loc_C112E8
    jsr sub_C10358
    .a8
    cmp #$02
    beq @loc_C112ED
    bcc @loc_C112ED
@loc_C112E8:
    jsr sub_C10285
    bra @loc_C112F0
@loc_C112ED:
    jsr sub_C10213
@loc_C112F0:
    rts

sub_C112F1:
    jsr sub_C105BA
    bne @loc_C112FF
    jsr sub_C10358
    .a8
    cmp #$04
    beq @loc_C11304
    bcc @loc_C11304
@loc_C112FF:
    jsr sub_C10285
    bra @loc_C11307
@loc_C11304:
    jsr sub_C10213
@loc_C11307:
    rts

sub_C11308:
    jsr sub_C105BA
    bne @loc_C11316
    jsr sub_C10358
    .a8
    cmp #$08
    beq @loc_C1131B
    bcc @loc_C1131B
@loc_C11316:
    jsr sub_C10285
    bra @loc_C1131E
@loc_C1131B:
    jsr sub_C10213
@loc_C1131E:
    rts

sub_C1131F:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10875
    cmp #$FF
    beq @loc_C1132E
    sta a:$01AC,y
@loc_C1132E:
    jmp sub_C10121

sub_C11331:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C108BC
    cmp #$FF
    beq @loc_C11340
    sta a:$01AC,y
@loc_C11340:
    jmp sub_C10121

sub_C11343:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10903
    cmp #$FF
    beq @loc_C11352
    sta a:$01AC,y
@loc_C11352:
    jmp sub_C10121

sub_C11355:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C1094A
    cmp #$FF
    beq @loc_C11364
    sta a:$01AC,y
@loc_C11364:
    jmp sub_C10121

sub_C11367:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10991
    cmp #$FF
    beq @loc_C11376
    sta a:$01AC,y
@loc_C11376:
    jmp sub_C10121

sub_C11379:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C109C8
    cmp #$FF
    beq @loc_C11388
    sta a:$01AC,y
@loc_C11388:
    jmp sub_C10121

sub_C1138B:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10A11
    cmp #$FF
    beq @loc_C1139A
    sta a:$01AC,y
@loc_C1139A:
    jmp sub_C10121

sub_C1139D:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10A5A
    cmp #$FF
    beq @loc_C113AC
    sta a:$01AC,y
@loc_C113AC:
    jmp sub_C10121

sub_C113AF:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10AEC
    cmp #$FF
    beq @loc_C113BE
    sta a:$01AC,y
@loc_C113BE:
    jmp sub_C10121

sub_C113C1:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10B33
    cmp #$FF
    beq @loc_C113D0
    sta a:$01AC,y
@loc_C113D0:
    jmp sub_C10121

sub_C113D3:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10B7A
    cmp #$FF
    beq @loc_C113E2
    sta a:$01AC,y
@loc_C113E2:
    jmp sub_C10121

sub_C113E5:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10BC1
    cmp #$FF
    beq @loc_C113F4
    sta a:$01AC,y
@loc_C113F4:
    jmp sub_C10121

sub_C113F7:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10C08
    cmp #$FF
    beq @loc_C11406
    sta a:$01AC,y
@loc_C11406:
    jmp sub_C10121

sub_C11409:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10C51
    cmp #$FF
    beq @loc_C11418
    sta a:$01AC,y
@loc_C11418:
    jmp sub_C10121

sub_C1141B:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10C9A
    cmp #$FF
    beq @loc_C1142A
    sta a:$01AC,y
@loc_C1142A:
    jmp sub_C10121

sub_C1142D:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10D7A
    cmp #$FF
    beq @loc_C1143C
    sta a:$01AC,y
@loc_C1143C:
    jmp sub_C10121

sub_C1143F:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10DC1
    cmp #$FF
    beq @loc_C1144E
    sta a:$01AC,y
@loc_C1144E:
    jmp sub_C10121

sub_C11451:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10E08
    cmp #$FF
    beq @loc_C11460
    sta a:$01AC,y
@loc_C11460:
    jmp sub_C10121

sub_C11463:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10E4F
    cmp #$FF
    beq @loc_C11472
    sta a:$01AC,y
@loc_C11472:
    jmp sub_C10121

sub_C11475:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10E96
    cmp #$FF
    beq @loc_C11484
    sta a:$01AC,y
@loc_C11484:
    jmp sub_C10121

sub_C11487:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10EDF
    cmp #$FF
    beq @loc_C11496
    sta a:$01AC,y
@loc_C11496:
    jmp sub_C10121

sub_C11499:
    .a8
    lda #$FF
    sta a:$01AC,y
    jsr sub_C10F28
    cmp #$FF
    beq @loc_C114A8
    sta a:$01AC,y
@loc_C114A8:
    jmp sub_C10121

sub_C114AB:
    rep #$20
    .a16
    tya
    sec
    sbc #$E000
    sep #$20
    .a8
    xba
    lsr a
    sta a:$01AC,y
    jmp sub_C10121

sub_C114BC:
    lda a:$01AD,y
    sta a:$01AC,y
    jmp sub_C10121

sub_C114C5:
    .a8
    lda #$FF
    sta a:$01AC,y
    jmp sub_C10121

sub_C114CD:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10875
    cmp #$FF
    beq @loc_C114DC
    sta a:$01AD,y
@loc_C114DC:
    jmp sub_C10121

sub_C114DF:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C108BC
    cmp #$FF
    beq @loc_C114EE
    sta a:$01AD,y
@loc_C114EE:
    jmp sub_C10121

sub_C114F1:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10903
    cmp #$FF
    beq @loc_C11500
    sta a:$01AD,y
@loc_C11500:
    jmp sub_C10121

sub_C11503:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C1094A
    cmp #$FF
    beq @loc_C11512
    sta a:$01AD,y
@loc_C11512:
    jmp sub_C10121

sub_C11515:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10991
    cmp #$FF
    beq @loc_C11524
    sta a:$01AD,y
@loc_C11524:
    jmp sub_C10121

sub_C11527:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C109C8
    cmp #$FF
    beq @loc_C11536
    sta a:$01AD,y
@loc_C11536:
    jmp sub_C10121

sub_C11539:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10A11
    cmp #$FF
    beq @loc_C11548
    sta a:$01AD,y
@loc_C11548:
    jmp sub_C10121

sub_C1154B:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10A5A
    cmp #$FF
    beq @loc_C1155A
    sta a:$01AD,y
@loc_C1155A:
    jmp sub_C10121

sub_C1155D:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10AEC
    cmp #$FF
    beq @loc_C1156C
    sta a:$01AD,y
@loc_C1156C:
    jmp sub_C10121

sub_C1156F:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10B33
    cmp #$FF
    beq @loc_C1157E
    sta a:$01AD,y
@loc_C1157E:
    jmp sub_C10121

sub_C11581:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10B7A
    cmp #$FF
    beq @loc_C11590
    sta a:$01AD,y
@loc_C11590:
    jmp sub_C10121

sub_C11593:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10BC1
    cmp #$FF
    beq @loc_C115A2
    sta a:$01AD,y
@loc_C115A2:
    jmp sub_C10121

sub_C115A5:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10C08
    cmp #$FF
    beq @loc_C115B4
    sta a:$01AD,y
@loc_C115B4:
    jmp sub_C10121

sub_C115B7:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10C51
    cmp #$FF
    beq @loc_C115C6
    sta a:$01AD,y
@loc_C115C6:
    jmp sub_C10121

sub_C115C9:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10C9A
    cmp #$FF
    beq @loc_C115D8
    sta a:$01AD,y
@loc_C115D8:
    jmp sub_C10121

sub_C115DB:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10D7A
    cmp #$FF
    beq @loc_C115EA
    sta a:$01AD,y
@loc_C115EA:
    jmp sub_C10121

sub_C115ED:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10DC1
    cmp #$FF
    beq @loc_C115FC
    sta a:$01AD,y
@loc_C115FC:
    jmp sub_C10121

sub_C115FF:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10E08
    cmp #$FF
    beq @loc_C1160E
    sta a:$01AD,y
@loc_C1160E:
    jmp sub_C10121

sub_C11611:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10E4F
    cmp #$FF
    beq @loc_C11620
    sta a:$01AD,y
@loc_C11620:
    jmp sub_C10121

sub_C11623:
    .a8
    lda #$FF
    sta a:$01AD,y
    jsr sub_C10E96
    cmp #$FF
    beq @loc_C11632
    sta a:$01AD,y
@loc_C11632:
    jmp sub_C10121

sub_C11635:
    rep #$20
    .a16
    tya
    sec
    sbc #$E000
    sep #$20
    .a8
    xba
    lsr a
    sta a:$01AD,y
    jmp sub_C10121

sub_C11646:
    lda a:$01AC,y
    sta a:$01AD,y
    jmp sub_C10121

sub_C1164F:
    .a8
    lda #$FF
    sta a:$01AD,y
    jmp sub_C10121

sub_C11657:
    jsr sub_C1015B
    sta a:$019B,y
    jmp sub_C10121

sub_C11660:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    jsl sub_C0003C
    plb
    plp
    pld
    rts

sub_C11673:
    lda a:$0191,y
    .a8
    and #$DF
    bne @loc_C116B5
    lda a:$01E9,y
    sta a:$01E3,y
    xba
    lda a:$01E4,y
    and #$80
    eor #$80
    sta a:$01E4,y
    bne @loc_C11694
    lda a:$01E8,y
    sta a:$01E3,y
    xba
@loc_C11694:
    lda #$0C
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    tax
    lda f:Stats_Weapons,x
    ora a:$01E4,y
    sta a:$01E4,y
    tyx
    phy
    jsr sub_C11660
    ply
@loc_C116B5:
    jmp sub_C10121

sub_C116B8:
    ldx a:$0144,y
    lda f:data_D04F16,x
    .a8
    and #$0F
    jsr sub_C10197
    jmp sub_C1012B

sub_C116C7:
    ldx a:$0144,y
    lda f:data_D04F16,x
    .a8
    and #$0F
    jsr sub_C101AE
    jmp sub_C1012B

sub_C116D6:
    ldx a:$0144,y
    lda f:data_D04F16,x
    .a8
    and #$0F
    jsr sub_C101C7
    jmp sub_C1012B

sub_C116E5:
    ldx a:$0144,y
    lda f:data_D04F16,x
    .a8
    and #$0F
    jsr sub_C101DE
    jmp sub_C1012B

sub_C116F4:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    phy
    ldx a:$0144,y
    lda f:data_D04F16,x
    and #$0F
    beq @loc_C11716
    sta z:$01
@loc_C1170B:
    jsr Ai_Random
    and #$0F
    cmp z:$01
    beq @loc_C11716
    bcs @loc_C1170B
@loc_C11716:
    ply
    sta $01,s
    pla
    plp
    pld
    rts

sub_C1171D:
    jsr sub_C116F4
    jsr sub_C10197
    jmp sub_C1012B

sub_C11726:
    jsr sub_C116F4
    jsr sub_C101AE
    jmp sub_C1012B

sub_C1172F:
    jsr sub_C116F4
    jsr sub_C101C7
    jmp sub_C1012B

sub_C11738:
    jsr sub_C116F4
    jsr sub_C101DE
    jmp sub_C1012B

sub_C11741:
    jsr sub_C1015B
    ldx a:$0144,y
    cmp f:data_D04F16,x
    bne @loc_C11752
    jsr sub_C1021B
    bra @loc_C11755
@loc_C11752:
    jsr sub_C1028D
@loc_C11755:
    rts

sub_C11756:
    jsr sub_C10169
    ldx a:$0144,y
    cmp f:data_D04F16,x
    bne @loc_C11767
    jsr sub_C1021B
    bra @loc_C1176A
@loc_C11767:
    jsr sub_C1028D
@loc_C1176A:
    rts

sub_C1176B:
    jsr sub_C10179
    ldx a:$0144,y
    cmp f:data_D04F16,x
    bne @loc_C1177C
    jsr sub_C1021B
    bra @loc_C1177F
@loc_C1177C:
    jsr sub_C1028D
@loc_C1177F:
    rts

sub_C11780:
    jsr sub_C10187
    ldx a:$0144,y
    cmp f:data_D04F16,x
    bne @loc_C11791
    jsr sub_C1021B
    bra @loc_C11794
@loc_C11791:
    jsr sub_C1028D
@loc_C11794:
    rts

sub_C11795:
    jsr sub_C1015B
    ldx a:$0144,y
    cmp f:data_D04F16,x
    beq @loc_C117A6
    jsr sub_C1021B
    bra @loc_C117A9
@loc_C117A6:
    jsr sub_C1028D
@loc_C117A9:
    rts

sub_C117AA:
    jsr sub_C10169
    ldx a:$0144,y
    cmp f:data_D04F16,x
    beq @loc_C117BB
    jsr sub_C1021B
    bra @loc_C117BE
@loc_C117BB:
    jsr sub_C1028D
@loc_C117BE:
    rts

sub_C117BF:
    jsr sub_C10179
    ldx a:$0144,y
    cmp f:data_D04F16,x
    beq @loc_C117D0
    jsr sub_C1021B
    bra @loc_C117D3
@loc_C117D0:
    jsr sub_C1028D
@loc_C117D3:
    rts

sub_C117D4:
    jsr sub_C10187
    ldx a:$0144,y
    cmp f:data_D04F16,x
    beq @loc_C117E5
    jsr sub_C1021B
    bra @loc_C117E8
@loc_C117E5:
    jsr sub_C1028D
@loc_C117E8:
    rts

sub_C117E9:
    jsr sub_C1015B
    ldx a:$0144,y
    cmp f:data_D04F16,x
    beq @loc_C117F7
    bcs @loc_C117FC
@loc_C117F7:
    jsr sub_C1021B
    bra @loc_C117FF
@loc_C117FC:
    jsr sub_C1028D
@loc_C117FF:
    rts

sub_C11800:
    jsr sub_C10169
    ldx a:$0144,y
    cmp f:data_D04F16,x
    beq @loc_C1180E
    bcs @loc_C11813
@loc_C1180E:
    jsr sub_C1021B
    bra @loc_C11816
@loc_C11813:
    jsr sub_C1028D
@loc_C11816:
    rts

sub_C11817:
    jsr sub_C10179
    ldx a:$0144,y
    cmp f:data_D04F16,x
    beq @loc_C11825
    bcs @loc_C1182A
@loc_C11825:
    jsr sub_C1021B
    bra @loc_C1182D
@loc_C1182A:
    jsr sub_C1028D
@loc_C1182D:
    rts

sub_C1182E:
    jsr sub_C10187
    ldx a:$0144,y
    cmp f:data_D04F16,x
    beq @loc_C1183C
    bcs @loc_C11841
@loc_C1183C:
    jsr sub_C1021B
    bra @loc_C11844
@loc_C11841:
    jsr sub_C1028D
@loc_C11844:
    rts

sub_C11845:
    jsr sub_C1015B
    ldx a:$0144,y
    cmp f:data_D04F16,x
    bcc @loc_C11856
    jsr sub_C1021B
    bra @loc_C11859
@loc_C11856:
    jsr sub_C1028D
@loc_C11859:
    rts

sub_C1185A:
    jsr sub_C10169
    ldx a:$0144,y
    cmp f:data_D04F16,x
    bcc @loc_C1186B
    jsr sub_C1021B
    bra @loc_C1186E
@loc_C1186B:
    jsr sub_C1028D
@loc_C1186E:
    rts

sub_C1186F:
    jsr sub_C10179
    ldx a:$0144,y
    cmp f:data_D04F16,x
    bcc @loc_C11880
    jsr sub_C1021B
    bra @loc_C11883
@loc_C11880:
    jsr sub_C1028D
@loc_C11883:
    rts

sub_C11884:
    jsr sub_C10187
    ldx a:$0144,y
    cmp f:data_D04F16,x
    bcc @loc_C11895
    jsr sub_C1021B
    bra @loc_C11898
@loc_C11895:
    jsr sub_C1028D
@loc_C11898:
    rts

sub_C11899:
    ldx a:$0144,y
    lda f:data_D04F16,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @loc_C118C0
    jsr sub_C10358
    cmp #$01
    bne @loc_C118C0
    jsr sub_C1021B
    bra @loc_C118C3
@loc_C118C0:
    jsr sub_C1028D
@loc_C118C3:
    rts

sub_C118C4:
    ldx a:$0144,y
    lda f:data_D04F16,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @loc_C118EB
    jsr sub_C10358
    cmp #$02
    bne @loc_C118EB
    jsr sub_C1021B
    bra @loc_C118EE
@loc_C118EB:
    jsr sub_C1028D
@loc_C118EE:
    rts

sub_C118EF:
    ldx a:$0144,y
    lda f:data_D04F16,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @loc_C11916
    jsr sub_C10358
    cmp #$04
    bne @loc_C11916
    jsr sub_C1021B
    bra @loc_C11919
@loc_C11916:
    jsr sub_C1028D
@loc_C11919:
    rts

sub_C1191A:
    ldx a:$0144,y
    lda f:data_D04F16,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @loc_C11941
    jsr sub_C10358
    cmp #$08
    bne @loc_C11941
    jsr sub_C1021B
    bra @loc_C11944
@loc_C11941:
    jsr sub_C1028D
@loc_C11944:
    rts

sub_C11945:
    ldx a:$0144,y
    lda f:data_D04F16,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @loc_C1196C
    jsr sub_C10358
    cmp #$01
    beq @loc_C1196C
    jsr sub_C1021B
    bra @loc_C1196F
@loc_C1196C:
    jsr sub_C1028D
@loc_C1196F:
    rts

sub_C11970:
    ldx a:$0144,y
    lda f:data_D04F16,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @loc_C11997
    jsr sub_C10358
    cmp #$02
    beq @loc_C11997
    jsr sub_C1021B
    bra @loc_C1199A
@loc_C11997:
    jsr sub_C1028D
@loc_C1199A:
    rts

sub_C1199B:
    ldx a:$0144,y
    lda f:data_D04F16,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @loc_C119C2
    jsr sub_C10358
    cmp #$04
    beq @loc_C119C2
    jsr sub_C1021B
    bra @loc_C119C5
@loc_C119C2:
    jsr sub_C1028D
@loc_C119C5:
    rts

sub_C119C6:
    ldx a:$0144,y
    lda f:data_D04F16,x
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda a:$0000,x
    cmp #$01
    bne @loc_C119ED
    jsr sub_C10358
    cmp #$08
    beq @loc_C119ED
    jsr sub_C1021B
    bra @loc_C119F0
@loc_C119ED:
    jsr sub_C1028D
@loc_C119F0:
    rts

sub_C119F1:
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$019B,y
    jmp sub_C1012B

sub_C119FE:
    jsr sub_C105A5
    bne @loc_C11A30
    jsr sub_C10404
    .a8
    and #$0F
    sta a:$0141,y
    lda #$C1
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0142,y
    lda f:data_D04F17,x
    sta a:$0143,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:$0144,y
    lda #$0000
    bra @loc_C11A3F
@loc_C11A30:
    rep #$20
    lda a:$0144,y
    clc
    adc #$0003
    sta a:$0144,y
    lda #$FFFF
@loc_C11A3F:
    rts

sub_C11A40:
    jsr sub_C105BA
    bne @loc_C11A72
    jsr sub_C10404
    .a8
    and #$0F
    sta a:$0141,y
    lda #$C1
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0142,y
    lda f:data_D04F17,x
    sta a:$0143,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:$0144,y
    lda #$0000
    bra @loc_C11A81
@loc_C11A72:
    rep #$20
    lda a:$0144,y
    clc
    adc #$0003
    sta a:$0144,y
    lda #$FFFF
@loc_C11A81:
    rts

sub_C11A82:
    jsr sub_C105A5
    bne @loc_C11AB8
    phx
    tyx
    ply
    jsr sub_C10404
    .a8
    and #$0F
    txy
    sta a:$0141,y
    lda #$C1
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0142,y
    lda f:data_D04F17,x
    sta a:$0143,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:$0144,y
    lda #$0000
    bra @loc_C11AC7
@loc_C11AB8:
    rep #$20
    lda a:$0144,y
    clc
    adc #$0003
    sta a:$0144,y
    lda #$FFFF
@loc_C11AC7:
    rts

sub_C11AC8:
    jsr sub_C105BA
    bne @loc_C11AFE
    phx
    tyx
    ply
    jsr sub_C10404
    .a8
    and #$0F
    txy
    sta a:$0141,y
    lda #$C1
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0142,y
    lda f:data_D04F17,x
    sta a:$0143,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:$0144,y
    lda #$0000
    bra @loc_C11B0D
@loc_C11AFE:
    rep #$20
    lda a:$0144,y
    clc
    adc #$0003
    sta a:$0144,y
    lda #$FFFF
@loc_C11B0D:
    rts

sub_C11B0E:
    jsr sub_C105A5
    bne @loc_C11B41
    jsr sub_C10404
    xba
    .a8
    and #$0F
    sta a:$0141,y
    lda #$C1
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0142,y
    lda f:data_D04F17,x
    sta a:$0143,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:$0144,y
    lda #$0000
    bra @loc_C11B50
@loc_C11B41:
    rep #$20
    lda a:$0144,y
    clc
    adc #$0003
    sta a:$0144,y
    lda #$FFFF
@loc_C11B50:
    rts

sub_C11B51:
    jsr sub_C105A5
    bne @loc_C11B88
    phx
    tyx
    ply
    jsr sub_C10404
    txy
    xba
    .a8
    and #$0F
    sta a:$0141,y
    lda #$C1
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0142,y
    lda f:data_D04F17,x
    sta a:$0143,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:$0144,y
    lda #$0000
    bra @loc_C11B97
@loc_C11B88:
    rep #$20
    lda a:$0144,y
    clc
    adc #$0003
    sta a:$0144,y
    lda #$FFFF
@loc_C11B97:
    rts

sub_C11B98:
    jsr sub_C105A5
    bne @loc_C11BCC
    jsr sub_C10404
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:$0141,y
    .a8
    lda #$C1
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0142,y
    lda f:data_D04F17,x
    sta a:$0143,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:$0144,y
    lda #$0000
    bra @loc_C11BDB
@loc_C11BCC:
    rep #$20
    lda a:$0144,y
    clc
    adc #$0003
    sta a:$0144,y
    lda #$FFFF
@loc_C11BDB:
    rts

sub_C11BDC:
    jsr sub_C105A5
    bne @loc_C11C14
    phx
    tyx
    ply
    jsr sub_C10404
    lsr a
    lsr a
    lsr a
    lsr a
    txy
    sta a:$0141,y
    .a8
    lda #$C1
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0142,y
    lda f:data_D04F17,x
    sta a:$0143,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:$0144,y
    lda #$0000
    bra @loc_C11C23
@loc_C11C14:
    rep #$20
    lda a:$0144,y
    clc
    adc #$0003
    sta a:$0144,y
    lda #$FFFF
@loc_C11C23:
    rts

sub_C11C24:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    stz z:$01
    lda a:$0006,y
    beq @loc_C11C42
    bit z:$80
    beq @loc_C11C3E
    lda #$02
    sta z:$01
    bra @loc_C11C42
@loc_C11C3E:
    lda #$01
    sta z:$01
@loc_C11C42:
    lda a:$0007,y
    beq @loc_C11C59
    bit z:$80
    beq @loc_C11C53
    lda z:$01
    ora #$08
    sta z:$01
    bra @loc_C11C59
@loc_C11C53:
    lda z:$01
    ora #$04
    sta z:$01
@loc_C11C59:
    lda z:$01
    bne @loc_C11C60
    jsr sub_C10502
@loc_C11C60:
    sta a:$0141,y
    lda #$C1
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0142,y
    lda f:data_D04F17,x
    sta a:$0143,y
    rep #$20
    .a16
    txa
    clc
    adc #$0003
    sta a:$0144,y
    lda #$0000
    sep #$20
    .a8
    sta $01,s
    pla
    plp
    pld
    rts

sub_C11C8E:
    .a8
    lda #$C1
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0141,y
    lda f:data_D04F17,x
    sta a:$0142,y
    lda f:data_D04F18,x
    sta a:$0143,y
    lda #$04
    jmp sub_C10111

sub_C11CB0:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E600
@loc_C11CC0:
    jsr sub_C1058B
    bcc @loc_C11CD5
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C11CC0
    bra @loc_C11CF6
@loc_C11CD5:
    lda #$03
    sta z:$01
@loc_C11CD9:
    lda #$03
    sec
    sbc z:$01
    jsr sub_C104D3
    cpx #$0000
    beq @loc_C11CED
    jsr sub_C10358
    bit #$20
    bne @loc_C11CF6
@loc_C11CED:
    dec z:$01
    bne @loc_C11CD9
    jsr sub_C10285
    bra @loc_C11CF9
@loc_C11CF6:
    jsr sub_C10213
@loc_C11CF9:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C11CFF:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E600
@loc_C11D0F:
    jsr sub_C1058B
    bcc @loc_C11D26
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    sep #$20
    dec z:$01
    bne @loc_C11D0F
    bra @loc_C11D44
@loc_C11D26:
    sep #$20
    lda #$03
    sta z:$01
@loc_C11D2C:
    lda #$03
    sec
    sbc z:$01
    jsr sub_C104D3
    cpx #$0000
    beq @loc_C11D40
    jsr sub_C10358
    bit #$20
    beq @loc_C11D49
@loc_C11D40:
    dec z:$01
    bne @loc_C11D2C
@loc_C11D44:
    jsr sub_C10285
    bra @loc_C11D4C
@loc_C11D49:
    jsr sub_C10213
@loc_C11D4C:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C11D52:
    .a8
    lda #$01
    sta a:$0140,y
    lda #$01
    jmp sub_C10111

sub_C11D5C:
    lda a:$01ED,y
    beq @loc_C11D64
    jmp sub_C10121
@loc_C11D64:
    lda a:$01C0,y
    sta a:$019B,y
    .a8
    lda #$02
    sta a:$0140,y
    lda #$01
    jmp sub_C10111

sub_C11D74:
    lda a:$01ED,y
    beq @loc_C11D7C
    jmp sub_C10121
@loc_C11D7C:
    lda a:$014C,y
    .a8
    and #$FE
    sta a:$014C,y
    lda #$02
    sta a:$0140,y
    lda #$01
    jmp sub_C10111

sub_C11D8E:
    lda a:$01ED,y
    beq @loc_C11D96
    jmp sub_C1012B
@loc_C11D96:
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$019B,y
    .a8
    lda #$02
    sta a:$0140,y
    lda #$02
    jmp sub_C10111

sub_C11DAA:
    .a8
    lda #$03
    sta a:$0140,y
    lda #$01
    jmp sub_C10111

sub_C11DB4:
    lda a:$014C,y
    .a8
    bit #$01
    beq @loc_C11DCA
    and #$FE
    sta a:$014C,y
    lda #$07
    sta a:$0140,y
    lda #$01
    jmp sub_C10111
@loc_C11DCA:
    jmp sub_C10121

sub_C11DCD:
    rep #$20
    .a16
    tya
    sec
    sbc #$E000
    lsr a
    xba
    tax
    sep #$20
    .a8
    lda f:$7ECC7D,x
    beq @loc_C11DF5
    lda a:$014C,y
    bit #$01
    bne @loc_C11DF5
    ora #$01
    sta a:$014C,y
    lda #$06
    sta a:$0140,y
    lda #$01
    jmp sub_C10111
@loc_C11DF5:
    jmp sub_C10121

sub_C11DF8:
    .a8
    lda #$04
    sta a:$0140,y
    lda #$01
    jmp sub_C10111

sub_C11E02:
    .a8
    lda #$40
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0141,y
    lda #$02
    jmp sub_C10111

sub_C11E16:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    phy
    tyx
    jsl sub_C0001B
    ply
    plb
    plp
    pld
    rts

sub_C11E2C:
    ldx a:$0144,y
    lda f:data_D04F17,x
    rep #$20
    .a16
    and #$00FF
    xba
    lsr a
    lsr a
    tax
    sep #$20
    .a8
    lda a:$0186,y
    sec
    sbc f:data_D02ADF,x
    rts

sub_C11E47:
    jsr sub_C105BA
    bne @loc_C11E90
    jsr sub_C11E2C
    bcc @loc_C11E90
    lda a:$0190,y
    .a8
    and #$80
    bne @loc_C11E90
    lda a:$0060,y
    cmp #$E0
    beq @loc_C11E90
    lda #$44
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0141,y
    lda f:data_D04F17,x
    sta a:$0170,y
    tyx
    stz a:$0177,x
    lda a:$01AD,x
    inc a
    sta a:$0178,x
    stz a:$0179,x
    stz a:$017A,x
    lda #$01
    sta a:$0176,x
    jsr sub_C11E16
    bra @loc_C11E93
@loc_C11E90:
    jsr Ai_SetFacingMoveAction
@loc_C11E93:
    lda #$03
    jmp sub_C10111

sub_C11E98:
    jsr sub_C11E2C
    bcs @loc_C11EAE
    lda a:$0060,y
    .a8
    cmp #$E0
    beq @loc_C11EAB
    lda a:$0190,y
    and #$80
    beq @loc_C11EAE
@loc_C11EAB:
    jmp @loc_C11F2F
@loc_C11EAE:
    tyx
    stz a:$0176,x
    stz a:$0177,x
    stz a:$0178,x
    stz a:$0179,x
    stz a:$017A,x
    .i16
    ldx #$E000
    phy
    lda #$03
    pha
    cmp a:$01AD,y
    beq @loc_C11ECC
    bcs @loc_C11EE6
@loc_C11ECC:
    ldx #$E600
@loc_C11ECF:
    jsr sub_C1058B
    bcs @loc_C11EDD
    lda #$07
    sec
    sbc $01,s
    sta a:$0178,y
    iny
@loc_C11EDD:
    pla
    dec a
    pha
    bne @loc_C11ECF
    pla
    ply
    bra @loc_C11EFB
@loc_C11EE6:
    jsr sub_C1054A
    bne @loc_C11EF4
    lda #$04
    sec
    sbc $01,s
    sta a:$0178,y
    iny
@loc_C11EF4:
    pla
    dec a
    pha
    bne @loc_C11EE6
    pla
    ply
@loc_C11EFB:
    lda a:$0178,y
    beq @loc_C11F2F
    tyx
    inc a:$0176,x
    lda a:$0179,y
    beq @loc_C11F14
    inc a:$0176,x
    lda a:$017A,y
    beq @loc_C11F14
    inc a:$0176,x
@loc_C11F14:
    lda #$44
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0141,y
    lda f:data_D04F17,x
    sta a:$0170,y
    jsr sub_C11E16
    bra @loc_C11F32
@loc_C11F2F:
    jsr Ai_SetFacingMoveAction
@loc_C11F32:
    lda #$03
    jmp sub_C10111

sub_C11F37:
    .a8
    lda #$43
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0141,y
    lda #$02
    jmp sub_C10111

sub_C11F4B:
    .a8
    lda #$81
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0141,y
    lda f:data_D04F17,x
    sta a:$0142,y
    lda #$03
    jmp sub_C10111

sub_C11F66:
    .a8
    lda #$C0
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0141,y
    lda f:data_D04F17,x
    sta a:$0142,y
    lda a:$0020,y
    lsr a
    clc
    adc #$04
    lsr a
    lsr a
    lsr a
    bne @loc_C11F8A
    lda #$01
@loc_C11F8A:
    cmp #$10
    bcc @loc_C11F90
    lda #$0F
@loc_C11F90:
    sta a:$0143,y
    lda #$03
    jmp sub_C10111

sub_C11F98:
    .a8
    lda #$82
    sta a:$0140,y
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$0141,y
    lda f:data_D04F17,x
    sta a:$0142,y
    lda #$03
    jmp sub_C10111

sub_C11FB3:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    phy
    jsl sub_C00024
    ply
    plb
    plp
    pld
    rts

sub_C11FC8:
    jsr sub_C105A5
    jsr sub_C11FB3
    jmp sub_C10121

sub_C11FD1:
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$01AC,y
    jmp sub_C1012B

sub_C11FDE:
    ldx a:$0144,y
    lda f:data_D04F16,x
    sta a:$01AD,y
    jmp sub_C1012B

sub_C11FEB:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    ldx a:$0144,y
    lda f:data_D04F17,x
    and #$00FF
    sta z:$01
    sep #$20
    .a8
    lda f:data_D04F16,x
    cmp #$80
    bcc @loc_C12026
    beq @loc_C12032
    cmp #$82
    bcc @loc_C12023
    beq @loc_C1201E
    rep #$20
    .a16
    tya
    and #$0600
    lsr a
    xba
    clc
    adc #$CA80
    bra @loc_C12035
@loc_C1201E:
    lda a:$01AD,y
    bra @loc_C12026
@loc_C12023:
    lda a:$01AC,y
@loc_C12026:
    asl a
    xba
    .a8
    lda #$00
    rep #$20
    .a16
    clc
    adc #$E000
    bra @loc_C12035
@loc_C12032:
    rep #$20
    tya
@loc_C12035:
    clc
    adc z:$01
    tax
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

sub_C12042:
    jsr sub_C11FEB
    lda a:$0180,x
    ldx a:$0144,y
    and f:data_D04F18,x
    bne @loc_C12056
    jsr sub_C1022E
    bra @loc_C12059
@loc_C12056:
    jsr sub_C102A0
@loc_C12059:
    rts

sub_C1205A:
    jsr sub_C11FEB
    lda a:$0180,x
    ldx a:$0144,y
    and f:data_D04F18,x
    beq @loc_C1206E
    jsr sub_C1022E
    bra @loc_C12071
@loc_C1206E:
    jsr sub_C102A0
@loc_C12071:
    rts

sub_C12072:
    jsr sub_C11FEB
    lda a:$0180,x
    ldx a:$0144,y
    cmp f:data_D04F18,x
    bcc @loc_C12086
    jsr sub_C1022E
    bra @loc_C12089
@loc_C12086:
    jsr sub_C102A0
@loc_C12089:
    rts

sub_C1208A:
    jsr sub_C11FEB
    lda a:$0180,x
    ldx a:$0144,y
    cmp f:data_D04F18,x
    beq @loc_C1209B
    bcs @loc_C120A0
@loc_C1209B:
    jsr sub_C1022E
    bra @loc_C120A3
@loc_C120A0:
    jsr sub_C102A0
@loc_C120A3:
    rts

sub_C120A4:
    rep #$20
    .a16
    jsr sub_C11FEB
    lda a:$0180,x
    ldx a:$0144,y
    and f:data_D04F18,x
    bne @loc_C120BA
    jsr sub_C10239
    bra @loc_C120BD
@loc_C120BA:
    jsr sub_C102AB
@loc_C120BD:
    rts

sub_C120BE:
    rep #$20
    .a16
    jsr sub_C11FEB
    lda a:$0180,x
    ldx a:$0144,y
    and f:data_D04F18,x
    beq @loc_C120D4
    jsr sub_C10239
    bra @loc_C120D7
@loc_C120D4:
    jsr sub_C102AB
@loc_C120D7:
    rts

sub_C120D8:
    rep #$20
    .a16
    jsr sub_C11FEB
    lda a:$0180,x
    ldx a:$0144,y
    cmp f:data_D04F18,x
    bcc @loc_C120EE
    jsr sub_C10239
    bra @loc_C120F1
@loc_C120EE:
    jsr sub_C102AB
@loc_C120F1:
    rts

sub_C120F2:
    rep #$20
    .a16
    jsr sub_C11FEB
    lda a:$0180,x
    ldx a:$0144,y
    cmp f:data_D04F18,x
    beq @loc_C12105
    bcs @loc_C1210A
@loc_C12105:
    jsr sub_C10239
    bra @loc_C1210D
@loc_C1210A:
    jsr sub_C102AB
@loc_C1210D:
    rts

sub_C1210E:
    jsr sub_C11FEB
    phx
    lda a:$0180,x
    ldx a:$0144,y
    ora f:data_D04F18,x
    plx
    sta a:$0180,x
    jmp sub_C1014B

sub_C12123:
    rts

sub_C12124:
    jsr sub_C11FEB
    phx
    lda a:$0180,x
    ldx a:$0144,y
    and f:data_D04F18,x
    plx
    sta a:$0180,x
    jmp sub_C1014B

sub_C12139:
    rts

sub_C1213A:
    jsr sub_C11FEB
    phx
    ldx a:$0144,y
    lda f:data_D04F18,x
    plx
    sta a:$0180,x
    jmp sub_C1014B

sub_C1214C:
    rts

sub_C1214D:
    rep #$20
    .a16
    lda a:$0020,y
    cmp a:$0148,y
    bne @loc_C12164
    jsr sub_C1032E
    cmp a:$014A,y
    bne @loc_C12164
    jsr sub_C10285
    bra @loc_C12167
@loc_C12164:
    jsr sub_C10213
@loc_C12167:
    rts

sub_C12168:
    rep #$20
    .a16
    lda a:$0020,y
    cmp a:$0148,y
    bne @loc_C1217F
    jsr sub_C1032E
    cmp a:$014A,y
    bne @loc_C1217F
    jsr sub_C10213
    bra @loc_C12182
@loc_C1217F:
    jsr sub_C10285
@loc_C12182:
    rts

sub_C12183:
    rep #$20
    .a16
    lda a:$0020,y
    sta a:$0148,y
    jsr sub_C1032E
    sta a:$014A,y
    jmp sub_C10121

sub_C12194:
    rep #$20
    .a16
    jsr sub_C11FEB
    txa
    and #$FE00
    tax
    lda a:$0020,x
    cmp #$0008
    bmi @loc_C121AA
    bvs @loc_C121D9
    bra @loc_C121AC
@loc_C121AA:
    bvc @loc_C121D9
@loc_C121AC:
    cmp #$00F8
    beq @loc_C121B9
    bmi @loc_C121B7
    bvc @loc_C121D9
    bra @loc_C121B9
@loc_C121B7:
    bvs @loc_C121D9
@loc_C121B9:
    jsr sub_C10343
    cmp #$0008
    bmi @loc_C121C5
    bvs @loc_C121D9
    bra @loc_C121C7
@loc_C121C5:
    bvc @loc_C121D9
@loc_C121C7:
    cmp #$00D8
    beq @loc_C121D4
    bmi @loc_C121D2
    bvc @loc_C121D9
    bra @loc_C121D4
@loc_C121D2:
    bvs @loc_C121D9
@loc_C121D4:
    jsr sub_C1021B
    bra @loc_C121DC
@loc_C121D9:
    jsr sub_C1028D
@loc_C121DC:
    rts

sub_C121DD:
    rep #$20
    .a16
    jsr sub_C11FEB
    txa
    and #$FE00
    tax
    lda a:$0020,x
    cmp #$0008
    bmi @loc_C121F3
    bvs @loc_C12222
    bra @loc_C121F5
@loc_C121F3:
    bvc @loc_C12222
@loc_C121F5:
    cmp #$00F8
    beq @loc_C12202
    bmi @loc_C12200
    bvc @loc_C12222
    bra @loc_C12202
@loc_C12200:
    bvs @loc_C12222
@loc_C12202:
    jsr sub_C10343
    cmp #$0008
    bmi @loc_C1220E
    bvs @loc_C12222
    bra @loc_C12210
@loc_C1220E:
    bvc @loc_C12222
@loc_C12210:
    cmp #$00D8
    beq @loc_C1221D
    bmi @loc_C1221B
    bvc @loc_C12222
    bra @loc_C1221D
@loc_C1221B:
    bvs @loc_C12222
@loc_C1221D:
    jsr sub_C1028D
    bra @loc_C12225
@loc_C12222:
    jsr sub_C1021B
@loc_C12225:
    rts

sub_C12226:
    rep #$20
    .a16
    tya
    and #$0600
    lsr a
    xba
    tax
    sep #$20
    .a8
    lda a:$CC7D,x
    xba
    ldx a:$0144,y
    lda f:data_D04F16,x
    beq @loc_C1224B
    xba
    cmp a:$019B,y
    beq @loc_C12253
    bcc @loc_C12253
@loc_C12246:
    jsr sub_C1021B
    bra @loc_C12256
@loc_C1224B:
    xba
    cmp a:$019B,y
    beq @loc_C12246
    bcc @loc_C12246
@loc_C12253:
    jsr sub_C1028D
@loc_C12256:
    rts
