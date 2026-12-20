; module_e/module_e_c14d0f.s
; C1:4D0F-C1:8000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Boot_LoadProgram, SetupBg_Blocks, Setup_Scripts, SetupAnim_Scripts

; Disables NMI, forces blank, points the NMI/IRQ vector bytes at RTI ($40),
; clears $4200-$420D, sets WRIO and decompresses the boot program C7:7C00 to
; 7E:8000.
Boot_LoadProgram:
    .a8
    lda #$00
    sta a:NMITIMEN
    lda #$80
    sta a:INIDISP
    lda #$40
    sta a:irqVector
    sta a:nmiVector
    .i16
    ldx #$4200
    ldy #$000E
    lda #$00
@clearRegisters:
    sta a:$0000,x
    inx
    dey
    bne @clearRegisters
    lda #$FF
    sta a:WRIO
    lda #$7E
    ldy #$8000
    xba
    lda #^BootProgram_Lz
    ldx #.loword(BootProgram_Lz)
    jsr Lz_Decompress
    rts
    .res 60, $FF

SetupBg_Blocks:
    .incbin "assets/setup/bg_blocks.bin"

Setup_Scripts:
    .incbin "assets/vm/setup_scripts.bin", $0, $3D
    .addr .loword(Jabberwocky_Start)
    .incbin "assets/vm/setup_scripts.bin", $3F, $F
    .addr .loword(Jabberwocky_Start)
    .incbin "assets/vm/setup_scripts.bin", $50, $12
    .addr .loword(BlinkTask_Update)
    .incbin "assets/vm/setup_scripts.bin", $64, $3
    .addr .loword(ColorRotateTask_Update)
    .incbin "assets/vm/setup_scripts.bin", $69, $17
    .addr .loword(ColorPulseTask_Update)
    .incbin "assets/vm/setup_scripts.bin", $82, $3
    .addr .loword(ColorRotateTask_Update)
    .incbin "assets/vm/setup_scripts.bin", $87, $3B
    .addr .loword(Tropicallo_Update)
    .incbin "assets/vm/setup_scripts.bin", $C4, $21
    .addr .loword(Tropicallo_Update)
    .incbin "assets/vm/setup_scripts.bin", $E7, $B3
    .addr .loword(WallFace_Update)
    .incbin "assets/vm/setup_scripts.bin", $19C, $1C
    .addr .loword(WallFace_Update)
    .incbin "assets/vm/setup_scripts.bin", $1BA, $CA
    .addr .loword(LimeSlime_Update)
    .incbin "assets/vm/setup_scripts.bin", $286, $22
    .addr .loword(LimeSlime_Update)
    .incbin "assets/vm/setup_scripts.bin", $2AA, $99
    .addr .loword(ManaBeast_Update)
    .incbin "assets/vm/setup_scripts.bin", $345, $2
    .addr .loword(ManaBeast_UnpackPhase2Graphics)
    .incbin "assets/vm/setup_scripts.bin", $349, $17

Setup_CellTables:
    .incbin "assets/setup/cell_tables.bin"

SetupAnim_Scripts:
    .addr .loword(SetupFrames_CA)
    .incbin "assets/setup/sprite_scripts.bin", $2, $1
    .addr .loword(SetupFrames_CA+13838)
    .incbin "assets/setup/sprite_scripts.bin", $5, $1
    .addr .loword(SetupFrames_CA+8)
    .incbin "assets/setup/sprite_scripts.bin", $8, $1
    .addr .loword(SetupFrames_CA+14)
    .incbin "assets/setup/sprite_scripts.bin", $B, $1
    .addr .loword(SetupFrames_CA+24)
    .incbin "assets/setup/sprite_scripts.bin", $E, $1
    .addr .loword(SetupFrames_CA+34)
    .incbin "assets/setup/sprite_scripts.bin", $11, $1
    .addr .loword(SetupFrames_CA+8)
    .incbin "assets/setup/sprite_scripts.bin", $14, $1
    .addr .loword(SetupFrames_CA+8)
    .incbin "assets/setup/sprite_scripts.bin", $17, $1
    .addr .loword(SetupFrames_CA+8)
    .incbin "assets/setup/sprite_scripts.bin", $1A, $3
    .addr .loword(SetupFrames_C7+11)
    .incbin "assets/setup/sprite_scripts.bin", $1F, $1
    .addr .loword(SetupFrames_C7+69)
    .incbin "assets/setup/sprite_scripts.bin", $22, $4
    .addr .loword(SetupFrames_C7+127)
    .incbin "assets/setup/sprite_scripts.bin", $28, $3
    .addr .loword(SetupFrames_C7+189)
    .incbin "assets/setup/sprite_scripts.bin", $2D, $6
    .addr .loword(SetupFrames_C7+243)
    .incbin "assets/setup/sprite_scripts.bin", $35, $4
    .addr .loword(SetupFrames_C7+11)
    .incbin "assets/setup/sprite_scripts.bin", $3B, $7
    .addr .loword(SetupFrames_C7+301)
    .incbin "assets/setup/sprite_scripts.bin", $44, $4
    .addr .loword(SetupFrames_C7+11)
    .incbin "assets/setup/sprite_scripts.bin", $4A, $5
    .addr .loword(SetupFrames_C7+301)
    .incbin "assets/setup/sprite_scripts.bin", $51, $5
    .addr .loword(SetupFrames_C7+11)
    .incbin "assets/setup/sprite_scripts.bin", $58, $4
    .addr .loword(SetupFrames_C7+359)
    .incbin "assets/setup/sprite_scripts.bin", $5E, $1
    .addr .loword(SetupFrames_C7+431)
    .incbin "assets/setup/sprite_scripts.bin", $61, $4
    .addr .loword(SetupFrames_C7+503)
    .incbin "assets/setup/sprite_scripts.bin", $67, $1
    .addr .loword(SetupFrames_C7+577)
    .incbin "assets/setup/sprite_scripts.bin", $6A, $5
    .addr .loword(SetupFrames_C7+503)
    .incbin "assets/setup/sprite_scripts.bin", $71, $1
    .addr .loword(SetupFrames_C7+577)
    .incbin "assets/setup/sprite_scripts.bin", $74, $3
    .addr .loword(SetupFrames_C7+663)
    .incbin "assets/setup/sprite_scripts.bin", $79, $1
    .addr .loword(SetupFrames_C7+11)
    .incbin "assets/setup/sprite_scripts.bin", $7C, $2
    .addr .loword(SetupFrames_C7+663)
    .incbin "assets/setup/sprite_scripts.bin", $80, $2
    .addr .loword(SetupFrames_C7+11)
    .incbin "assets/setup/sprite_scripts.bin", $84, $7
    .addr .loword(SetupFrames_C7+301)
    .incbin "assets/setup/sprite_scripts.bin", $8D, $4
    .addr .loword(SetupFrames_C7+11)
    .incbin "assets/setup/sprite_scripts.bin", $93, $5
    .addr .loword(SetupFrames_C7+301)
    .incbin "assets/setup/sprite_scripts.bin", $9A, $5
    .addr .loword(SetupFrames_C7+11)
    .incbin "assets/setup/sprite_scripts.bin", $A1, $4
    .addr .loword(SetupFrames_C7+359)
    .incbin "assets/setup/sprite_scripts.bin", $A7, $1
    .addr .loword(SetupFrames_C7+431)
    .incbin "assets/setup/sprite_scripts.bin", $AA, $4
    .addr .loword(SetupFrames_C7+503)
    .incbin "assets/setup/sprite_scripts.bin", $B0, $1
    .addr .loword(SetupFrames_C7+577)
    .incbin "assets/setup/sprite_scripts.bin", $B3, $1
    .addr .loword(SetupFrames_C7+577)
    .incbin "assets/setup/sprite_scripts.bin", $B6, $3
    .addr .loword(SetupFrames_C7+11)
    .incbin "assets/setup/sprite_scripts.bin", $BB, $1
    .addr .loword(SetupFrames_C7+731)
    .incbin "assets/setup/sprite_scripts.bin", $BE, $3
    .addr .loword(SetupFrames_C7+813)
    .incbin "assets/setup/sprite_scripts.bin", $C3, $1
    .addr .loword(SetupFrames_C7+813)
    .incbin "assets/setup/sprite_scripts.bin", $C6, $3
    .addr .loword(SetupFrames_C7+11)
    .incbin "assets/setup/sprite_scripts.bin", $CB, $1
    .addr .loword(SetupFrames_C7+243)
    .incbin "assets/setup/sprite_scripts.bin", $CE, $4
    .addr .loword(SetupFrames_C7+243)
    .incbin "assets/setup/sprite_scripts.bin", $D4, $9
    .addr .loword(SetupFrames_C7+243)
    .incbin "assets/setup/sprite_scripts.bin", $DF, $1
    .addr .loword(SetupFrames_C7+11)
    .incbin "assets/setup/sprite_scripts.bin", $E2, $1
    .addr .loword(SetupFrames_C7+11)
    .incbin "assets/setup/sprite_scripts.bin", $E5, $3
    .addr .loword(SetupFrames_C7+895)
    .incbin "assets/setup/sprite_scripts.bin", $EA, $1
    .addr .loword(SetupFrames_C7+913)
    .incbin "assets/setup/sprite_scripts.bin", $ED, $1
    .addr .loword(SetupFrames_C7+931)
    .incbin "assets/setup/sprite_scripts.bin", $F0, $2
    .addr .loword(SetupFrames_C7+913)
    .incbin "assets/setup/sprite_scripts.bin", $F4, $5
    .addr .loword(SetupFrames_C7+997)
    .incbin "assets/setup/sprite_scripts.bin", $FB, $6
    .addr .loword(SetupFrames_C7+1047)
    .incbin "assets/setup/sprite_scripts.bin", $103, $4
    .addr .loword(SetupFrames_C7+997)
    .incbin "assets/setup/sprite_scripts.bin", $109, $5
    .addr .loword(SetupFrames_C7+1047)
    .incbin "assets/setup/sprite_scripts.bin", $110, $5
    .addr .loword(SetupFrames_C7+997)
    .incbin "assets/setup/sprite_scripts.bin", $117, $7
    .addr .loword(SetupFrames_C7+1047)
    .incbin "assets/setup/sprite_scripts.bin", $120, $4
    .addr .loword(SetupFrames_C7+997)
    .incbin "assets/setup/sprite_scripts.bin", $126, $5
    .addr .loword(SetupFrames_C7+1047)
    .incbin "assets/setup/sprite_scripts.bin", $12D, $5
    .addr .loword(SetupFrames_C7+997)
    .incbin "assets/setup/sprite_scripts.bin", $134, $7
    .addr .loword(SetupFrames_C7+1097)
    .incbin "assets/setup/sprite_scripts.bin", $13D, $4
    .addr .loword(SetupFrames_C7+997)
    .incbin "assets/setup/sprite_scripts.bin", $143, $7
    .addr .loword(SetupFrames_C7+1147)
    .incbin "assets/setup/sprite_scripts.bin", $14C, $4
    .addr .loword(SetupFrames_C7+997)
    .incbin "assets/setup/sprite_scripts.bin", $152, $4
    .addr .loword(SetupFrames_C7+1239)
    .incbin "assets/setup/sprite_scripts.bin", $158, $1
    .addr .loword(SetupFrames_C7+1291)
    .incbin "assets/setup/sprite_scripts.bin", $15B, $4
    .addr .loword(SetupFrames_C7+1317)
    .incbin "assets/setup/sprite_scripts.bin", $161, $1
    .addr .loword(SetupFrames_C7+1265)
    .incbin "assets/setup/sprite_scripts.bin", $164, $4
    .addr .loword(SetupFrames_C7+1343)
    .incbin "assets/setup/sprite_scripts.bin", $16A, $3
    .addr .loword(SetupFrames_C7+1409)
    .incbin "assets/setup/sprite_scripts.bin", $16F, $1
    .addr .loword(SetupFrames_C7+1475)
    .incbin "assets/setup/sprite_scripts.bin", $172, $4
    .addr .loword(SetupFrames_C7+1543)
    .incbin "assets/setup/sprite_scripts.bin", $178, $1
    .addr .loword(SetupFrames_C7+1543)
    .incbin "assets/setup/sprite_scripts.bin", $17B, $3
    .addr .loword(SetupFrames_C7+1409)
    .incbin "assets/setup/sprite_scripts.bin", $180, $1
    .addr .loword(SetupFrames_C7+1611)
    .incbin "assets/setup/sprite_scripts.bin", $183, $1
    .addr .loword(SetupFrames_C7+1679)
    .incbin "assets/setup/sprite_scripts.bin", $186, $1
    .addr .loword(SetupFrames_C7+1679)
    .incbin "assets/setup/sprite_scripts.bin", $189, $3
    .addr .loword(SetupFrames_C7+1747)
    .incbin "assets/setup/sprite_scripts.bin", $18E, $1
    .addr .loword(SetupFrames_C7+1811)
    .incbin "assets/setup/sprite_scripts.bin", $191, $1
    .addr .loword(SetupFrames_C7+1747)
    .incbin "assets/setup/sprite_scripts.bin", $194, $2
    .addr .loword(SetupFrames_C7+1811)
    .incbin "assets/setup/sprite_scripts.bin", $198, $8
    .addr .loword(SetupFrames_C7+1343)
    .incbin "assets/setup/sprite_scripts.bin", $1A2, $4
    .addr .loword(SetupFrames_C7+1929)
    .incbin "assets/setup/sprite_scripts.bin", $1A8, $1
    .addr .loword(SetupFrames_C7+1863)
    .incbin "assets/setup/sprite_scripts.bin", $1AB, $4
    .addr .loword(SetupFrames_C7+1343)
    .incbin "assets/setup/sprite_scripts.bin", $1B1, $5
    .addr .loword(SetupFrames_C7+1929)
    .incbin "assets/setup/sprite_scripts.bin", $1B8, $1
    .addr .loword(SetupFrames_C7+1863)
    .incbin "assets/setup/sprite_scripts.bin", $1BB, $5
    .addr .loword(SetupFrames_C7+1995)
    .incbin "assets/setup/sprite_scripts.bin", $1C2, $1
    .addr .loword(SetupFrames_C7+2063)
    .incbin "assets/setup/sprite_scripts.bin", $1C5, $1
    .addr .loword(SetupFrames_C7+2131)
    .incbin "assets/setup/sprite_scripts.bin", $1C8, $1
    .addr .loword(SetupFrames_C7+2195)
    .incbin "assets/setup/sprite_scripts.bin", $1CB, $1
    .addr .loword(SetupFrames_C7+2267)
    .incbin "assets/setup/sprite_scripts.bin", $1CE, $2
    .addr .loword(SetupFrames_C7+2195)
    .incbin "assets/setup/sprite_scripts.bin", $1D2, $1
    .addr .loword(SetupFrames_C7+2131)
    .incbin "assets/setup/sprite_scripts.bin", $1D5, $1
    .addr .loword(SetupFrames_C7+2063)
    .incbin "assets/setup/sprite_scripts.bin", $1D8, $8
    .addr .loword(SetupFrames_C7+1343)
    .incbin "assets/setup/sprite_scripts.bin", $1E2, $4
    .addr .loword(SetupFrames_C7+1343)
    .incbin "assets/setup/sprite_scripts.bin", $1E8, $4
    .addr .loword(SetupFrames_C7+1343)
    .incbin "assets/setup/sprite_scripts.bin", $1EE, $4
    .addr .loword(SetupFrames_C7+1343)
    .incbin "assets/setup/sprite_scripts.bin", $1F4, $7
    .addr .loword(SetupFrames_C7+1343)
    .incbin "assets/setup/sprite_scripts.bin", $1FD, $4
    .addr .loword(SetupFrames_C7+2339)
    .incbin "assets/setup/sprite_scripts.bin", $203, $3
    .addr .loword(SetupFrames_C7+2405)
    .incbin "assets/setup/sprite_scripts.bin", $208, $1
    .addr .loword(SetupFrames_C7+2471)
    .incbin "assets/setup/sprite_scripts.bin", $20B, $1
    .addr .loword(SetupFrames_C7+2539)
    .incbin "assets/setup/sprite_scripts.bin", $20E, $4
    .addr .loword(SetupFrames_C7+2607)
    .incbin "assets/setup/sprite_scripts.bin", $214, $1
    .addr .loword(SetupFrames_C7+2607)
    .incbin "assets/setup/sprite_scripts.bin", $217, $3
    .addr .loword(SetupFrames_C7+2675)
    .incbin "assets/setup/sprite_scripts.bin", $21C, $1
    .addr .loword(SetupFrames_C7+2675)
    .incbin "assets/setup/sprite_scripts.bin", $21F, $1
    .addr .loword(SetupFrames_C7+2675)
    .incbin "assets/setup/sprite_scripts.bin", $222, $1
    .addr .loword(SetupFrames_C7+2675)
    .incbin "assets/setup/sprite_scripts.bin", $225, $7
    .addr .loword(SetupFrames_C7+2339)
    .incbin "assets/setup/sprite_scripts.bin", $22E, $4
    .addr .loword(SetupFrames_C7+2741)
    .incbin "assets/setup/sprite_scripts.bin", $234, $1
    .addr .loword(SetupFrames_C7+2675)
    .incbin "assets/setup/sprite_scripts.bin", $237, $4
    .addr .loword(SetupFrames_C7+2339)
    .incbin "assets/setup/sprite_scripts.bin", $23D, $4
    .addr .loword(SetupFrames_C7+2741)
    .incbin "assets/setup/sprite_scripts.bin", $243, $1
    .addr .loword(SetupFrames_C7+2675)
    .incbin "assets/setup/sprite_scripts.bin", $246, $7
    .addr .loword(SetupFrames_C7+2339)
    .incbin "assets/setup/sprite_scripts.bin", $24F, $4
    .addr .loword(SetupFrames_C7+2339)
    .incbin "assets/setup/sprite_scripts.bin", $255, $4
    .addr .loword(SetupFrames_C7+2339)
    .incbin "assets/setup/sprite_scripts.bin", $25B, $4
    .addr .loword(SetupFrames_C7+2339)
    .incbin "assets/setup/sprite_scripts.bin", $261, $7
    .addr .loword(SetupFrames_C7+2339)
    .incbin "assets/setup/sprite_scripts.bin", $26A, $4
    .addr .loword(SetupFrames_C7+2807)
    .incbin "assets/setup/sprite_scripts.bin", $270, $3
    .addr .loword(SetupFrames_C7+2877)
    .incbin "assets/setup/sprite_scripts.bin", $275, $1
    .addr .loword(SetupFrames_C7+2947)
    .incbin "assets/setup/sprite_scripts.bin", $278, $4
    .addr .loword(SetupFrames_C7+3019)
    .incbin "assets/setup/sprite_scripts.bin", $27E, $1
    .addr .loword(SetupFrames_C7+3019)
    .incbin "assets/setup/sprite_scripts.bin", $281, $3
    .addr .loword(SetupFrames_C7+2877)
    .incbin "assets/setup/sprite_scripts.bin", $286, $1
    .addr .loword(SetupFrames_C7+3091)
    .incbin "assets/setup/sprite_scripts.bin", $289, $1
    .addr .loword(SetupFrames_C7+3163)
    .incbin "assets/setup/sprite_scripts.bin", $28C, $1
    .addr .loword(SetupFrames_C7+3163)
    .incbin "assets/setup/sprite_scripts.bin", $28F, $3
    .addr .loword(SetupFrames_C7+3235)
    .incbin "assets/setup/sprite_scripts.bin", $294, $1
    .addr .loword(SetupFrames_C7+3235)
    .incbin "assets/setup/sprite_scripts.bin", $297, $1
    .addr .loword(SetupFrames_C7+3235)
    .incbin "assets/setup/sprite_scripts.bin", $29A, $2
    .addr .loword(SetupFrames_C7+3235)
    .incbin "assets/setup/sprite_scripts.bin", $29E, $8
    .addr .loword(SetupFrames_C7+2807)
    .incbin "assets/setup/sprite_scripts.bin", $2A8, $4
    .addr .loword(SetupFrames_C7+3305)
    .incbin "assets/setup/sprite_scripts.bin", $2AE, $1
    .addr .loword(SetupFrames_C7+3235)
    .incbin "assets/setup/sprite_scripts.bin", $2B1, $4
    .addr .loword(SetupFrames_C7+2807)
    .incbin "assets/setup/sprite_scripts.bin", $2B7, $5
    .addr .loword(SetupFrames_C7+3305)
    .incbin "assets/setup/sprite_scripts.bin", $2BE, $1
    .addr .loword(SetupFrames_C7+3235)
    .incbin "assets/setup/sprite_scripts.bin", $2C1, $8
    .addr .loword(SetupFrames_C7+2807)
    .incbin "assets/setup/sprite_scripts.bin", $2CB, $4
    .addr .loword(SetupFrames_C7+2807)
    .incbin "assets/setup/sprite_scripts.bin", $2D1, $4
    .addr .loword(SetupFrames_C7+2807)
    .incbin "assets/setup/sprite_scripts.bin", $2D7, $4
    .addr .loword(SetupFrames_C7+2807)
    .incbin "assets/setup/sprite_scripts.bin", $2DD, $7
    .addr .loword(SetupFrames_C7+2807)
    .incbin "assets/setup/sprite_scripts.bin", $2E6, $4
    .addr .loword(SetupFrames_C7+3375)
    .incbin "assets/setup/sprite_scripts.bin", $2EC, $3
    .addr .loword(SetupFrames_C7+3375)
    .incbin "assets/setup/sprite_scripts.bin", $2F1, $1
    .addr .loword(SetupFrames_C7+3385)
    .incbin "assets/setup/sprite_scripts.bin", $2F4, $1
    .addr .loword(SetupFrames_C7+3385)
    .incbin "assets/setup/sprite_scripts.bin", $2F7, $1
    .addr .loword(SetupFrames_C7+3375)
    .incbin "assets/setup/sprite_scripts.bin", $2FA, $2
    .addr .loword(SetupFrames_C7+3385)
    .incbin "assets/setup/sprite_scripts.bin", $2FE, $1
    .addr .loword(SetupFrames_C7+3385)
    .incbin "assets/setup/sprite_scripts.bin", $301, $5
    .addr .loword(SetupFrames_C7+3395)
    .incbin "assets/setup/sprite_scripts.bin", $308, $3
    .addr .loword(SetupFrames_C7+3395)
    .incbin "assets/setup/sprite_scripts.bin", $30D, $1
    .addr .loword(SetupFrames_C7+3405)
    .incbin "assets/setup/sprite_scripts.bin", $310, $1
    .addr .loword(SetupFrames_C7+3405)
    .incbin "assets/setup/sprite_scripts.bin", $313, $1
    .addr .loword(SetupFrames_C7+3395)
    .incbin "assets/setup/sprite_scripts.bin", $316, $1
    .addr .loword(SetupFrames_C7+3415)
    .incbin "assets/setup/sprite_scripts.bin", $319, $1
    .addr .loword(SetupFrames_C7+3415)
    .incbin "assets/setup/sprite_scripts.bin", $31C, $4
    .addr .loword(SetupFrames_C7+3425)
    .incbin "assets/setup/sprite_scripts.bin", $322, $3
    .addr .loword(SetupFrames_C7+3425)
    .incbin "assets/setup/sprite_scripts.bin", $327, $1
    .addr .loword(SetupFrames_C7+3435)
    .incbin "assets/setup/sprite_scripts.bin", $32A, $1
    .addr .loword(SetupFrames_C7+3435)
    .incbin "assets/setup/sprite_scripts.bin", $32D, $1
    .addr .loword(SetupFrames_C7+3425)
    .incbin "assets/setup/sprite_scripts.bin", $330, $2
    .addr .loword(SetupFrames_C7+3435)
    .incbin "assets/setup/sprite_scripts.bin", $334, $1
    .addr .loword(SetupFrames_C7+3435)
    .incbin "assets/setup/sprite_scripts.bin", $337, $8
    .addr .loword(SetupFrames_C7+3457)
    .incbin "assets/setup/sprite_scripts.bin", $341, $4
    .addr .loword(SetupFrames_C7+3469)
    .incbin "assets/setup/sprite_scripts.bin", $347, $4
    .addr .loword(SetupFrames_C7+3457)
    .incbin "assets/setup/sprite_scripts.bin", $34D, $4
    .addr .loword(SetupFrames_C7+3445)
    .incbin "assets/setup/sprite_scripts.bin", $353, $4
    .addr .loword(SetupFrames_C7+3445)
    .incbin "assets/setup/sprite_scripts.bin", $359, $1
    .addr .loword(SetupFrames_C7+3451)
    .incbin "assets/setup/sprite_scripts.bin", $35C, $4
    .addr .loword(SetupFrames_C7+3469)
    .incbin "assets/setup/sprite_scripts.bin", $362, $1
    .addr .loword(SetupFrames_C7+3475)
    .incbin "assets/setup/sprite_scripts.bin", $365, $4
    .addr .loword(SetupFrames_C7+3457)
    .incbin "assets/setup/sprite_scripts.bin", $36B, $1
    .addr .loword(SetupFrames_C7+3463)
    .incbin "assets/setup/sprite_scripts.bin", $36E, $4
    .addr .loword(SetupFrames_C7+3481)
    .incbin "assets/setup/sprite_scripts.bin", $374, $3
    .addr .loword(SetupFrames_C7+3481)
    .incbin "assets/setup/sprite_scripts.bin", $379, $8
    .addr .loword(SetupFrames_C7+3495)
    .incbin "assets/setup/sprite_scripts.bin", $383, $2
    .addr .loword(SetupFrames_C7+3495)
    .incbin "assets/setup/sprite_scripts.bin", $387, $5
    .addr .loword(SetupFrames_C7+3513)
    .incbin "assets/setup/sprite_scripts.bin", $38E, $2
    .addr .loword(SetupFrames_C7+3513)
    .incbin "assets/setup/sprite_scripts.bin", $392, $8
    .addr .loword(SetupFrames_C7+3523)
    .incbin "assets/setup/sprite_scripts.bin", $39C, $4
    .addr .loword(SetupFrames_C7+3577)
    .incbin "assets/setup/sprite_scripts.bin", $3A2, $4
    .addr .loword(SetupFrames_C7+3523)
    .incbin "assets/setup/sprite_scripts.bin", $3A8, $5
    .addr .loword(SetupFrames_C7+3577)
    .incbin "assets/setup/sprite_scripts.bin", $3AF, $5
    .addr .loword(SetupFrames_C7+3631)
    .incbin "assets/setup/sprite_scripts.bin", $3B6, $1
    .addr .loword(SetupFrames_C7+3685)
    .incbin "assets/setup/sprite_scripts.bin", $3B9, $1
    .addr .loword(SetupFrames_C7+3803)
    .incbin "assets/setup/sprite_scripts.bin", $3BC, $1
    .addr .loword(SetupFrames_C7+3739)
    .incbin "assets/setup/sprite_scripts.bin", $3BF, $1
    .addr .loword(SetupFrames_C7+3685)
    .incbin "assets/setup/sprite_scripts.bin", $3C2, $1
    .addr .loword(SetupFrames_C7+3685)
    .incbin "assets/setup/sprite_scripts.bin", $3C5, $3
    .addr .loword(SetupFrames_C7+3871)
    .incbin "assets/setup/sprite_scripts.bin", $3CA, $1
    .addr .loword(SetupFrames_C7+3925)
    .incbin "assets/setup/sprite_scripts.bin", $3CD, $1
    .addr .loword(SetupFrames_C7+3925)
    .incbin "assets/setup/sprite_scripts.bin", $3D0, $3
    .addr .loword(SetupFrames_C7+3871)
    .incbin "assets/setup/sprite_scripts.bin", $3D5, $1
    .addr .loword(SetupFrames_C7+4053)
    .incbin "assets/setup/sprite_scripts.bin", $3D8, $4
    .addr .loword(SetupFrames_C7+3985)
    .incbin "assets/setup/sprite_scripts.bin", $3DE, $1
    .addr .loword(SetupFrames_C7+3985)
    .incbin "assets/setup/sprite_scripts.bin", $3E1, $3
    .addr .loword(SetupFrames_C7+4123)
    .incbin "assets/setup/sprite_scripts.bin", $3E6, $1
    .addr .loword(SetupFrames_C7+4123)
    .incbin "assets/setup/sprite_scripts.bin", $3E9, $6
    .addr .loword(SetupFrames_C7+3631)
    .incbin "assets/setup/sprite_scripts.bin", $3F1, $1
    .addr .loword(SetupFrames_C7+3685)
    .incbin "assets/setup/sprite_scripts.bin", $3F4, $1
    .addr .loword(SetupFrames_C7+4255)
    .incbin "assets/setup/sprite_scripts.bin", $3F7, $1
    .addr .loword(SetupFrames_C7+4255)
    .incbin "assets/setup/sprite_scripts.bin", $3FA, $3
    .addr .loword(SetupFrames_C7+4309)
    .incbin "assets/setup/sprite_scripts.bin", $3FF, $3
    .addr .loword(SetupFrames_C7+3523)
    .incbin "assets/setup/sprite_scripts.bin", $404, $6
    .addr .loword(SetupFrames_C7+4373)
    .incbin "assets/setup/sprite_scripts.bin", $40C, $4
    .addr .loword(SetupFrames_C7+4427)
    .incbin "assets/setup/sprite_scripts.bin", $412, $4
    .addr .loword(SetupFrames_C7+4373)
    .incbin "assets/setup/sprite_scripts.bin", $418, $5
    .addr .loword(SetupFrames_C7+4427)
    .incbin "assets/setup/sprite_scripts.bin", $41F, $5
    .addr .loword(SetupFrames_C7+4481)
    .incbin "assets/setup/sprite_scripts.bin", $426, $1
    .addr .loword(SetupFrames_C7+4535)
    .incbin "assets/setup/sprite_scripts.bin", $429, $1
    .addr .loword(SetupFrames_C7+4653)
    .incbin "assets/setup/sprite_scripts.bin", $42C, $1
    .addr .loword(SetupFrames_C7+4591)
    .incbin "assets/setup/sprite_scripts.bin", $42F, $1
    .addr .loword(SetupFrames_C7+4535)
    .incbin "assets/setup/sprite_scripts.bin", $432, $1
    .addr .loword(SetupFrames_C7+4535)
    .incbin "assets/setup/sprite_scripts.bin", $435, $3
    .addr .loword(SetupFrames_C7+4719)
    .incbin "assets/setup/sprite_scripts.bin", $43A, $1
    .addr .loword(SetupFrames_C7+4719)
    .incbin "assets/setup/sprite_scripts.bin", $43D, $1
    .addr .loword(SetupFrames_C7+4719)
    .incbin "assets/setup/sprite_scripts.bin", $440, $3
    .addr .loword(SetupFrames_C7+4719)
    .incbin "assets/setup/sprite_scripts.bin", $445, $1
    .addr .loword(SetupFrames_C7+4851)
    .incbin "assets/setup/sprite_scripts.bin", $448, $4
    .addr .loword(SetupFrames_C7+4781)
    .incbin "assets/setup/sprite_scripts.bin", $44E, $1
    .addr .loword(SetupFrames_C7+4781)
    .incbin "assets/setup/sprite_scripts.bin", $451, $3
    .addr .loword(SetupFrames_C7+4921)
    .incbin "assets/setup/sprite_scripts.bin", $456, $1
    .addr .loword(SetupFrames_C7+4921)
    .incbin "assets/setup/sprite_scripts.bin", $459, $6
    .addr .loword(SetupFrames_C7+5055)
    .incbin "assets/setup/sprite_scripts.bin", $461, $3
    .addr .loword(SetupFrames_C7+4373)
    .incbin "assets/setup/sprite_scripts.bin", $466, $6
    .addr .loword(SetupFrames_C7+5115)
    .incbin "assets/setup/sprite_scripts.bin", $46E, $4
    .addr .loword(SetupFrames_C7+5165)
    .incbin "assets/setup/sprite_scripts.bin", $474, $4
    .addr .loword(SetupFrames_C7+5115)
    .incbin "assets/setup/sprite_scripts.bin", $47A, $4
    .addr .loword(SetupFrames_C7+5215)
    .incbin "assets/setup/sprite_scripts.bin", $480, $4
    .addr .loword(SetupFrames_C7+5265)
    .incbin "assets/setup/sprite_scripts.bin", $486, $1
    .addr .loword(SetupFrames_C7+5315)
    .incbin "assets/setup/sprite_scripts.bin", $489, $1
    .addr .loword(SetupFrames_C7+5427)
    .incbin "assets/setup/sprite_scripts.bin", $48C, $1
    .addr .loword(SetupFrames_C7+5369)
    .incbin "assets/setup/sprite_scripts.bin", $48F, $1
    .addr .loword(SetupFrames_C7+5315)
    .incbin "assets/setup/sprite_scripts.bin", $492, $1
    .addr .loword(SetupFrames_C7+5315)
    .incbin "assets/setup/sprite_scripts.bin", $495, $3
    .addr .loword(SetupFrames_C7+5427)
    .incbin "assets/setup/sprite_scripts.bin", $49A, $1
    .addr .loword(SetupFrames_C7+5483)
    .incbin "assets/setup/sprite_scripts.bin", $49D, $1
    .addr .loword(SetupFrames_C7+5537)
    .incbin "assets/setup/sprite_scripts.bin", $4A0, $1
    .addr .loword(SetupFrames_C7+5537)
    .incbin "assets/setup/sprite_scripts.bin", $4A3, $3
    .addr .loword(SetupFrames_C7+5427)
    .incbin "assets/setup/sprite_scripts.bin", $4A8, $1
    .addr .loword(SetupFrames_C7+5537)
    .incbin "assets/setup/sprite_scripts.bin", $4AB, $1
    .addr .loword(SetupFrames_C7+5595)
    .incbin "assets/setup/sprite_scripts.bin", $4AE, $4
    .addr .loword(SetupFrames_C7+5661)
    .incbin "assets/setup/sprite_scripts.bin", $4B4, $1
    .addr .loword(SetupFrames_C7+5661)
    .incbin "assets/setup/sprite_scripts.bin", $4B7, $3
    .addr .loword(SetupFrames_C7+5427)
    .incbin "assets/setup/sprite_scripts.bin", $4BC, $4
    .addr .loword(SetupFrames_C7+5427)
    .incbin "assets/setup/sprite_scripts.bin", $4C2, $1
    .addr .loword(SetupFrames_C7+5427)
    .incbin "assets/setup/sprite_scripts.bin", $4C5, $6
    .addr .loword(SetupFrames_C7+5789)
    .incbin "assets/setup/sprite_scripts.bin", $4CD, $3
    .addr .loword(SetupFrames_C7+5115)
    .incbin "assets/setup/sprite_scripts.bin", $4D2, $6
    .addr .loword(SetupFrames_C7+5847)
    .incbin "assets/setup/sprite_scripts.bin", $4DA, $4
    .addr .loword(SetupFrames_C7+5913)
    .incbin "assets/setup/sprite_scripts.bin", $4E0, $4
    .addr .loword(SetupFrames_C7+5847)
    .incbin "assets/setup/sprite_scripts.bin", $4E6, $5
    .addr .loword(SetupFrames_C7+5913)
    .incbin "assets/setup/sprite_scripts.bin", $4ED, $8
    .addr .loword(SetupFrames_C7+5979)
    .incbin "assets/setup/sprite_scripts.bin", $4F7, $4
    .addr .loword(SetupFrames_C7+6041)
    .incbin "assets/setup/sprite_scripts.bin", $4FD, $4
    .addr .loword(SetupFrames_C7+5979)
    .incbin "assets/setup/sprite_scripts.bin", $503, $5
    .addr .loword(SetupFrames_C7+6041)
    .incbin "assets/setup/sprite_scripts.bin", $50A, $8
    .addr .loword(SetupFrames_C7+6103)
    .incbin "assets/setup/sprite_scripts.bin", $514, $4
    .addr .loword(SetupFrames_C7+6161)
    .incbin "assets/setup/sprite_scripts.bin", $51A, $4
    .addr .loword(SetupFrames_C7+6103)
    .incbin "assets/setup/sprite_scripts.bin", $520, $4
    .addr .loword(SetupFrames_C7+6219)
    .incbin "assets/setup/sprite_scripts.bin", $526, $4
    .addr .loword(SetupFrames_C7+3523)
    .incbin "assets/setup/sprite_scripts.bin", $52C, $1
    .addr .loword(SetupFrames_C7+4309)
    .incbin "assets/setup/sprite_scripts.bin", $52F, $1
    .addr .loword(SetupFrames_C7+6277)
    .incbin "assets/setup/sprite_scripts.bin", $532, $1
    .addr .loword(SetupFrames_C7+6277)
    .incbin "assets/setup/sprite_scripts.bin", $535, $3
    .addr .loword(SetupFrames_C7+3523)
    .incbin "assets/setup/sprite_scripts.bin", $53A, $1
    .addr .loword(SetupFrames_C7+3685)
    .incbin "assets/setup/sprite_scripts.bin", $53D, $1
    .addr .loword(SetupFrames_C7+6399)
    .incbin "assets/setup/sprite_scripts.bin", $540, $1
    .addr .loword(SetupFrames_C7+6343)
    .incbin "assets/setup/sprite_scripts.bin", $543, $1
    .addr .loword(SetupFrames_C7+6343)
    .incbin "assets/setup/sprite_scripts.bin", $546, $3
    .addr .loword(SetupFrames_C7+3523)
    .incbin "assets/setup/sprite_scripts.bin", $54B, $1
    .addr .loword(SetupFrames_C7+4309)
    .incbin "assets/setup/sprite_scripts.bin", $54E, $1
    .addr .loword(SetupFrames_C7+6277)
    .incbin "assets/setup/sprite_scripts.bin", $551, $1
    .addr .loword(SetupFrames_C7+6557)
    .incbin "assets/setup/sprite_scripts.bin", $554, $1
    .addr .loword(SetupFrames_C7+6465)
    .incbin "assets/setup/sprite_scripts.bin", $557, $1
    .addr .loword(SetupFrames_C7+6649)
    .incbin "assets/setup/sprite_scripts.bin", $55A, $1
    .addr .loword(SetupFrames_C7+6649)
    .incbin "assets/setup/sprite_scripts.bin", $55D, $3
    .addr .loword(SetupFrames_C7+6733)
    .incbin "assets/setup/sprite_scripts.bin", $562, $8
    .addr .loword(SetupFrames_C7+6781)
    .incbin "assets/setup/sprite_scripts.bin", $56C, $4
    .addr .loword(SetupFrames_C7+6831)
    .incbin "assets/setup/sprite_scripts.bin", $572, $A
    .addr .loword(SetupFrames_C7+6881)
    .incbin "assets/setup/sprite_scripts.bin", $57E, $1
    .addr .loword(SetupFrames_C7+6881)
    .incbin "assets/setup/sprite_scripts.bin", $581, $3
    .addr .loword(SetupFrames_C7+6957)
    .incbin "assets/setup/sprite_scripts.bin", $586, $1
    .addr .loword(SetupFrames_C7+6985)
    .incbin "assets/setup/sprite_scripts.bin", $589, $5
    .addr .loword(SetupFrames_C7+6985)
    .incbin "assets/setup/sprite_scripts.bin", $590, $5
    .addr .loword(SetupFrames_C7+6985)
    .incbin "assets/setup/sprite_scripts.bin", $597, $5
    .addr .loword(SetupFrames_C7+6985)
    .incbin "assets/setup/sprite_scripts.bin", $59E, $5
    .addr .loword(SetupFrames_C7+6985)
    .incbin "assets/setup/sprite_scripts.bin", $5A5, $5
    .addr .loword(SetupFrames_C7+6985)
    .incbin "assets/setup/sprite_scripts.bin", $5AC, $5
    .addr .loword(SetupFrames_C7+6985)
    .incbin "assets/setup/sprite_scripts.bin", $5B3, $1
    .addr .loword(SetupFrames_C7+7109)
    .incbin "assets/setup/sprite_scripts.bin", $5B6, $6
    .addr .loword(SetupFrames_C7+6933)
    .incbin "assets/setup/sprite_scripts.bin", $5BE, $4
    .addr .loword(SetupFrames_C7+7013)
    .incbin "assets/setup/sprite_scripts.bin", $5C4, $5
    .addr .loword(SetupFrames_C7+7013)
    .incbin "assets/setup/sprite_scripts.bin", $5CB, $5
    .addr .loword(SetupFrames_C7+7013)
    .incbin "assets/setup/sprite_scripts.bin", $5D2, $5
    .addr .loword(SetupFrames_C7+7013)
    .incbin "assets/setup/sprite_scripts.bin", $5D9, $5
    .addr .loword(SetupFrames_C7+7037)
    .incbin "assets/setup/sprite_scripts.bin", $5E0, $5
    .addr .loword(SetupFrames_C7+7037)
    .incbin "assets/setup/sprite_scripts.bin", $5E7, $5
    .addr .loword(SetupFrames_C7+7037)
    .incbin "assets/setup/sprite_scripts.bin", $5EE, $5
    .addr .loword(SetupFrames_C7+7037)
    .incbin "assets/setup/sprite_scripts.bin", $5F5, $2
    .addr .loword(SetupFrames_C7+7065)
    .incbin "assets/setup/sprite_scripts.bin", $5F9, $2
    .addr .loword(SetupFrames_C7+7065)
    .incbin "assets/setup/sprite_scripts.bin", $5FD, $4
    .addr .loword(SetupFrames_CA)
    .incbin "assets/setup/sprite_scripts.bin", $603, $6
    .addr .loword(SetupFrames_C7+7065)
    .incbin "assets/setup/sprite_scripts.bin", $60B, $2
    .addr .loword(SetupFrames_C7+7065)
    .incbin "assets/setup/sprite_scripts.bin", $60F, $5
    .addr .loword(SetupFrames_C7+7037)
    .incbin "assets/setup/sprite_scripts.bin", $616, $5
    .addr .loword(SetupFrames_C7+7037)
    .incbin "assets/setup/sprite_scripts.bin", $61D, $5
    .addr .loword(SetupFrames_C7+7037)
    .incbin "assets/setup/sprite_scripts.bin", $624, $5
    .addr .loword(SetupFrames_C7+7037)
    .incbin "assets/setup/sprite_scripts.bin", $62B, $5
    .addr .loword(SetupFrames_C7+7013)
    .incbin "assets/setup/sprite_scripts.bin", $632, $5
    .addr .loword(SetupFrames_C7+7013)
    .incbin "assets/setup/sprite_scripts.bin", $639, $5
    .addr .loword(SetupFrames_C7+7013)
    .incbin "assets/setup/sprite_scripts.bin", $640, $5
    .addr .loword(SetupFrames_C7+7013)
    .incbin "assets/setup/sprite_scripts.bin", $647, $2
    .addr .loword(SetupFrames_C7+6933)
    .incbin "assets/setup/sprite_scripts.bin", $64B, $3
    .addr .loword(SetupFrames_C7+7139)
    .incbin "assets/setup/sprite_scripts.bin", $650, $1
    .addr .loword(SetupFrames_C7+7153)
    .incbin "assets/setup/sprite_scripts.bin", $653, $1
    .addr .loword(SetupFrames_C7+7167)
    .incbin "assets/setup/sprite_scripts.bin", $656, $2
    .addr .loword(SetupFrames_C7+7153)
    .incbin "assets/setup/sprite_scripts.bin", $65A, $5
    .addr .loword(SetupFrames_C7+7181)
    .incbin "assets/setup/sprite_scripts.bin", $661, $1
    .addr .loword(SetupFrames_C7+7211)
    .incbin "assets/setup/sprite_scripts.bin", $664, $1
    .addr .loword(SetupFrames_C7+7241)
    .incbin "assets/setup/sprite_scripts.bin", $667, $1
    .addr .loword(SetupFrames_C7+7241)
    .incbin "assets/setup/sprite_scripts.bin", $66A, $3
    .addr .loword(SetupFrames_C7+7271)
    .incbin "assets/setup/sprite_scripts.bin", $66F, $1
    .addr .loword(SetupFrames_C7+7285)
    .incbin "assets/setup/sprite_scripts.bin", $672, $1
    .addr .loword(SetupFrames_C7+7285)
    .incbin "assets/setup/sprite_scripts.bin", $675, $3
    .addr .loword(SetupFrames_C7+7285)
    .incbin "assets/setup/sprite_scripts.bin", $67A, $1
    .addr .loword(SetupFrames_C7+7271)
    .incbin "assets/setup/sprite_scripts.bin", $67D, $3
    .addr .loword(SetupFrames_CA)
    .incbin "assets/setup/sprite_scripts.bin", $682, $3
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $687, $1
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $68A, $1
    .addr .loword(SetupFrames_C7+7319)
    .incbin "assets/setup/sprite_scripts.bin", $68D, $1
    .addr .loword(SetupFrames_C7+7319)
    .incbin "assets/setup/sprite_scripts.bin", $690, $4
    .addr .loword(SetupFrames_C7+7521)
    .incbin "assets/setup/sprite_scripts.bin", $696, $4
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $69C, $1
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $69F, $1
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $6A2, $7
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $6AB, $1
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $6AE, $4
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $6B4, $1
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $6B7, $1
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $6BA, $1
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $6BD, $4
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $6C3, $4
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $6C9, $7
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $6D2, $4
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $6D8, $4
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $6DE, $4
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $6E4, $4
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $6EA, $4
    .addr .loword(SetupFrames_C7+7461)
    .incbin "assets/setup/sprite_scripts.bin", $6F0, $1
    .addr .loword(SetupFrames_C7+7461)
    .incbin "assets/setup/sprite_scripts.bin", $6F3, $1
    .addr .loword(SetupFrames_C7+7481)
    .incbin "assets/setup/sprite_scripts.bin", $6F6, $1
    .addr .loword(SetupFrames_C7+7481)
    .incbin "assets/setup/sprite_scripts.bin", $6F9, $4
    .addr .loword(SetupFrames_C7+7341)
    .incbin "assets/setup/sprite_scripts.bin", $6FF, $4
    .addr .loword(SetupFrames_C7+7501)
    .incbin "assets/setup/sprite_scripts.bin", $705, $4
    .addr .loword(SetupFrames_C7+7299)
    .incbin "assets/setup/sprite_scripts.bin", $70B, $4
    .addr .loword(SetupFrames_C7+7361)
    .incbin "assets/setup/sprite_scripts.bin", $711, $4
    .addr .loword(SetupFrames_C7+7381)
    .incbin "assets/setup/sprite_scripts.bin", $717, $4
    .addr .loword(SetupFrames_C7+7401)
    .incbin "assets/setup/sprite_scripts.bin", $71D, $4
    .addr .loword(SetupFrames_C7+7421)
    .incbin "assets/setup/sprite_scripts.bin", $723, $4
    .addr .loword(SetupFrames_C7+7441)
    .incbin "assets/setup/sprite_scripts.bin", $729, $4
    .addr .loword(SetupFrames_C7+7763)
    .incbin "assets/setup/sprite_scripts.bin", $72F, $1
    .addr .loword(SetupFrames_C7+7789)
    .incbin "assets/setup/sprite_scripts.bin", $732, $1
    .addr .loword(SetupFrames_C7+7815)
    .incbin "assets/setup/sprite_scripts.bin", $735, $1
    .addr .loword(SetupFrames_C7+7789)
    .incbin "assets/setup/sprite_scripts.bin", $738, $4
    .addr .loword(SetupFrames_C7+7763)
    .incbin "assets/setup/sprite_scripts.bin", $73E, $1
    .addr .loword(SetupFrames_C7+7789)
    .incbin "assets/setup/sprite_scripts.bin", $741, $1
    .addr .loword(SetupFrames_C7+7815)
    .incbin "assets/setup/sprite_scripts.bin", $744, $1
    .addr .loword(SetupFrames_C7+7789)
    .incbin "assets/setup/sprite_scripts.bin", $747, $4
    .addr .loword(SetupFrames_C7+7763)
    .incbin "assets/setup/sprite_scripts.bin", $74D, $1
    .addr .loword(SetupFrames_C7+7841)
    .incbin "assets/setup/sprite_scripts.bin", $750, $1
    .addr .loword(SetupFrames_C7+7867)
    .incbin "assets/setup/sprite_scripts.bin", $753, $1
    .addr .loword(SetupFrames_C7+7893)
    .incbin "assets/setup/sprite_scripts.bin", $756, $1
    .addr .loword(SetupFrames_C7+7919)
    .incbin "assets/setup/sprite_scripts.bin", $759, $1
    .addr .loword(SetupFrames_C7+7945)
    .incbin "assets/setup/sprite_scripts.bin", $75C, $4
    .addr .loword(SetupFrames_C7+7763)
    .incbin "assets/setup/sprite_scripts.bin", $762, $1
    .addr .loword(SetupFrames_C7+7945)
    .incbin "assets/setup/sprite_scripts.bin", $765, $1
    .addr .loword(SetupFrames_C7+7919)
    .incbin "assets/setup/sprite_scripts.bin", $768, $1
    .addr .loword(SetupFrames_C7+7893)
    .incbin "assets/setup/sprite_scripts.bin", $76B, $1
    .addr .loword(SetupFrames_C7+7867)
    .incbin "assets/setup/sprite_scripts.bin", $76E, $1
    .addr .loword(SetupFrames_C7+7841)
    .incbin "assets/setup/sprite_scripts.bin", $771, $4
    .addr .loword(SetupFrames_C7+7763)
    .incbin "assets/setup/sprite_scripts.bin", $777, $1
    .addr .loword(SetupFrames_C7+8023)
    .incbin "assets/setup/sprite_scripts.bin", $77A, $1
    .addr .loword(SetupFrames_C7+7997)
    .incbin "assets/setup/sprite_scripts.bin", $77D, $1
    .addr .loword(SetupFrames_C7+7971)
    .incbin "assets/setup/sprite_scripts.bin", $780, $1
    .addr .loword(SetupFrames_C7+7997)
    .incbin "assets/setup/sprite_scripts.bin", $783, $1
    .addr .loword(SetupFrames_C7+7971)
    .incbin "assets/setup/sprite_scripts.bin", $786, $1
    .addr .loword(SetupFrames_C7+7997)
    .incbin "assets/setup/sprite_scripts.bin", $789, $1
    .addr .loword(SetupFrames_C7+8023)
    .incbin "assets/setup/sprite_scripts.bin", $78C, $1
    .addr .loword(SetupFrames_C7+7763)
    .incbin "assets/setup/sprite_scripts.bin", $78F, $1
    .addr .loword(SetupFrames_C7+8049)
    .incbin "assets/setup/sprite_scripts.bin", $792, $1
    .addr .loword(SetupFrames_C7+8075)
    .incbin "assets/setup/sprite_scripts.bin", $795, $1
    .addr .loword(SetupFrames_C7+8101)
    .incbin "assets/setup/sprite_scripts.bin", $798, $1
    .addr .loword(SetupFrames_C7+8075)
    .incbin "assets/setup/sprite_scripts.bin", $79B, $1
    .addr .loword(SetupFrames_C7+8101)
    .incbin "assets/setup/sprite_scripts.bin", $79E, $1
    .addr .loword(SetupFrames_C7+8075)
    .incbin "assets/setup/sprite_scripts.bin", $7A1, $1
    .addr .loword(SetupFrames_C7+8049)
    .incbin "assets/setup/sprite_scripts.bin", $7A4, $4
    .addr .loword(SetupFrames_C7+7763)
    .incbin "assets/setup/sprite_scripts.bin", $7AA, $1
    .addr .loword(SetupFrames_C7+8049)
    .incbin "assets/setup/sprite_scripts.bin", $7AD, $1
    .addr .loword(SetupFrames_C7+8075)
    .incbin "assets/setup/sprite_scripts.bin", $7B0, $1
    .addr .loword(SetupFrames_C7+8101)
    .incbin "assets/setup/sprite_scripts.bin", $7B3, $1
    .addr .loword(SetupFrames_C7+8075)
    .incbin "assets/setup/sprite_scripts.bin", $7B6, $1
    .addr .loword(SetupFrames_C7+8101)
    .incbin "assets/setup/sprite_scripts.bin", $7B9, $1
    .addr .loword(SetupFrames_C7+8075)
    .incbin "assets/setup/sprite_scripts.bin", $7BC, $1
    .addr .loword(SetupFrames_C7+8049)
    .incbin "assets/setup/sprite_scripts.bin", $7BF, $1
    .addr .loword(SetupFrames_C7+7763)
    .incbin "assets/setup/sprite_scripts.bin", $7C2, $1
    .addr .loword(SetupFrames_C7+8023)
    .incbin "assets/setup/sprite_scripts.bin", $7C5, $1
    .addr .loword(SetupFrames_C7+7997)
    .incbin "assets/setup/sprite_scripts.bin", $7C8, $1
    .addr .loword(SetupFrames_C7+7971)
    .incbin "assets/setup/sprite_scripts.bin", $7CB, $1
    .addr .loword(SetupFrames_C7+7997)
    .incbin "assets/setup/sprite_scripts.bin", $7CE, $1
    .addr .loword(SetupFrames_C7+7971)
    .incbin "assets/setup/sprite_scripts.bin", $7D1, $1
    .addr .loword(SetupFrames_C7+7997)
    .incbin "assets/setup/sprite_scripts.bin", $7D4, $1
    .addr .loword(SetupFrames_C7+8023)
    .incbin "assets/setup/sprite_scripts.bin", $7D7, $4
    .addr .loword(SetupFrames_C7+7763)
    .incbin "assets/setup/sprite_scripts.bin", $7DD, $1
    .addr .loword(SetupFrames_C7+8179)
    .incbin "assets/setup/sprite_scripts.bin", $7E0, $1
    .addr .loword(SetupFrames_C7+8205)
    .incbin "assets/setup/sprite_scripts.bin", $7E3, $1
    .addr .loword(SetupFrames_C7+8231)
    .incbin "assets/setup/sprite_scripts.bin", $7E6, $1
    .addr .loword(SetupFrames_C7+8257)
    .incbin "assets/setup/sprite_scripts.bin", $7E9, $3
    .addr .loword(SetupFrames_C7+8257)
    .incbin "assets/setup/sprite_scripts.bin", $7EE, $1
    .addr .loword(SetupFrames_C7+8231)
    .incbin "assets/setup/sprite_scripts.bin", $7F1, $1
    .addr .loword(SetupFrames_C7+8205)
    .incbin "assets/setup/sprite_scripts.bin", $7F4, $1
    .addr .loword(SetupFrames_C7+8179)
    .incbin "assets/setup/sprite_scripts.bin", $7F7, $1
    .addr .loword(SetupFrames_C7+8205)
    .incbin "assets/setup/sprite_scripts.bin", $7FA, $1
    .addr .loword(SetupFrames_C7+8179)
    .incbin "assets/setup/sprite_scripts.bin", $7FD, $1
    .addr .loword(SetupFrames_C7+8179)
    .incbin "assets/setup/sprite_scripts.bin", $800, $3
    .addr .loword(SetupFrames_C7+8179)
    .incbin "assets/setup/sprite_scripts.bin", $805, $1
    .addr .loword(SetupFrames_C7+8205)
    .incbin "assets/setup/sprite_scripts.bin", $808, $1
    .addr .loword(SetupFrames_C7+8179)
    .incbin "assets/setup/sprite_scripts.bin", $80B, $3
    .addr .loword(SetupFrames_C7+8283)
    .incbin "assets/setup/sprite_scripts.bin", $810, $1
    .addr .loword(SetupFrames_C7+8361)
    .incbin "assets/setup/sprite_scripts.bin", $813, $1
    .addr .loword(SetupFrames_C7+8439)
    .incbin "assets/setup/sprite_scripts.bin", $816, $1
    .addr .loword(SetupFrames_C7+8361)
    .incbin "assets/setup/sprite_scripts.bin", $819, $4
    .addr .loword(SetupFrames_C7+8517)
    .incbin "assets/setup/sprite_scripts.bin", $81F, $3
    .addr .loword(SetupFrames_C7+8361)
    .incbin "assets/setup/sprite_scripts.bin", $824, $1
    .addr .loword(SetupFrames_C7+8593)
    .incbin "assets/setup/sprite_scripts.bin", $827, $1
    .addr .loword(SetupFrames_C7+8679)
    .incbin "assets/setup/sprite_scripts.bin", $82A, $1
    .addr .loword(SetupFrames_C7+8765)
    .incbin "assets/setup/sprite_scripts.bin", $82D, $3
    .addr .loword(SetupFrames_C7+8843)
    .incbin "assets/setup/sprite_scripts.bin", $832, $1
    .addr .loword(SetupFrames_C7+8361)
    .incbin "assets/setup/sprite_scripts.bin", $835, $1
    .addr .loword(SetupFrames_C7+8921)
    .incbin "assets/setup/sprite_scripts.bin", $838, $1
    .addr .loword(SetupFrames_C7+8921)
    .incbin "assets/setup/sprite_scripts.bin", $83B, $3
    .addr .loword(SetupFrames_C7+9007)
    .incbin "assets/setup/sprite_scripts.bin", $840, $1
    .addr .loword(SetupFrames_C7+9063)
    .incbin "assets/setup/sprite_scripts.bin", $843, $1
    .addr .loword(SetupFrames_C7+9119)
    .incbin "assets/setup/sprite_scripts.bin", $846, $1
    .addr .loword(SetupFrames_C7+9063)
    .incbin "assets/setup/sprite_scripts.bin", $849, $4
    .addr .loword(SetupFrames_C7+9175)
    .incbin "assets/setup/sprite_scripts.bin", $84F, $4
    .addr .loword(SetupFrames_C7+9239)
    .incbin "assets/setup/sprite_scripts.bin", $855, $1
    .addr .loword(SetupFrames_C7+8921)
    .incbin "assets/setup/sprite_scripts.bin", $858, $1
    .addr .loword(SetupFrames_C7+8439)
    .incbin "assets/setup/sprite_scripts.bin", $85B, $1
    .addr .loword(SetupFrames_C7+8361)
    .incbin "assets/setup/sprite_scripts.bin", $85E, $1
    .addr .loword(SetupFrames_C7+8283)
    .incbin "assets/setup/sprite_scripts.bin", $861, $1
    .addr .loword(SetupFrames_C7+8283)
    .incbin "assets/setup/sprite_scripts.bin", $864, $6
    .addr .loword(SetupFrames_C7+9311)
    .incbin "assets/setup/sprite_scripts.bin", $86C, $1
    .addr .loword(SetupFrames_C7+9347)
    .incbin "assets/setup/sprite_scripts.bin", $86F, $1
    .addr .loword(SetupFrames_C7+9311)
    .incbin "assets/setup/sprite_scripts.bin", $872, $1
    .addr .loword(SetupFrames_C7+9347)
    .incbin "assets/setup/sprite_scripts.bin", $875, $1
    .addr .loword(SetupFrames_C7+9311)
    .incbin "assets/setup/sprite_scripts.bin", $878, $1
    .addr .loword(SetupFrames_C7+9347)
    .incbin "assets/setup/sprite_scripts.bin", $87B, $4
    .addr .loword(SetupFrames_C7+9383)
    .incbin "assets/setup/sprite_scripts.bin", $881, $1
    .addr .loword(SetupFrames_C7+9461)
    .incbin "assets/setup/sprite_scripts.bin", $884, $1
    .addr .loword(SetupFrames_C7+9539)
    .incbin "assets/setup/sprite_scripts.bin", $887, $1
    .addr .loword(SetupFrames_C7+9461)
    .incbin "assets/setup/sprite_scripts.bin", $88A, $4
    .addr .loword(SetupFrames_C7+9383)
    .incbin "assets/setup/sprite_scripts.bin", $890, $1
    .addr .loword(SetupFrames_C7+9617)
    .incbin "assets/setup/sprite_scripts.bin", $893, $1
    .addr .loword(SetupFrames_C7+9695)
    .incbin "assets/setup/sprite_scripts.bin", $896, $2
    .addr .loword(SetupFrames_C7+10007)
    .incbin "assets/setup/sprite_scripts.bin", $89A, $1
    .addr .loword(SetupFrames_C7+9929)
    .incbin "assets/setup/sprite_scripts.bin", $89D, $1
    .addr .loword(SetupFrames_C7+8283)
    .incbin "assets/setup/sprite_scripts.bin", $8A0, $1
    .addr .loword(SetupFrames_C7+8283)
    .incbin "assets/setup/sprite_scripts.bin", $8A3, $3
    .addr .loword(SetupFrames_C7+8283)
    .incbin "assets/setup/sprite_scripts.bin", $8A8, $1
    .addr .loword(SetupFrames_C7+10163)
    .incbin "assets/setup/sprite_scripts.bin", $8AB, $1
    .addr .loword(SetupFrames_C7+10085)
    .incbin "assets/setup/sprite_scripts.bin", $8AE, $4
    .addr .loword(SetupFrames_C7+9929)
    .incbin "assets/setup/sprite_scripts.bin", $8B4, $4
    .addr .loword(SetupFrames_C7+9383)
    .incbin "assets/setup/sprite_scripts.bin", $8BA, $1
    .addr .loword(SetupFrames_C7+9695)
    .incbin "assets/setup/sprite_scripts.bin", $8BD, $4
    .addr .loword(SetupFrames_C7+9773)
    .incbin "assets/setup/sprite_scripts.bin", $8C3, $1
    .addr .loword(SetupFrames_C7+9851)
    .incbin "assets/setup/sprite_scripts.bin", $8C6, $7
    .addr .loword(SetupFrames_C7+10397)
    .incbin "assets/setup/sprite_scripts.bin", $8CF, $1
    .addr .loword(SetupFrames_C7+10479)
    .incbin "assets/setup/sprite_scripts.bin", $8D2, $1
    .addr .loword(SetupFrames_C7+10241)
    .incbin "assets/setup/sprite_scripts.bin", $8D5, $1
    .addr .loword(SetupFrames_C7+10323)
    .incbin "assets/setup/sprite_scripts.bin", $8D8, $4
    .addr .loword(SetupFrames_C7+10397)
    .incbin "assets/setup/sprite_scripts.bin", $8DE, $1
    .addr .loword(SetupFrames_C7+10479)
    .incbin "assets/setup/sprite_scripts.bin", $8E1, $1
    .addr .loword(SetupFrames_C7+10241)
    .incbin "assets/setup/sprite_scripts.bin", $8E4, $1
    .addr .loword(SetupFrames_C7+10323)
    .incbin "assets/setup/sprite_scripts.bin", $8E7, $3
    .addr .loword(SetupFrames_C7+11517)
    .incbin "assets/setup/sprite_scripts.bin", $8EC, $6
    .addr .loword(SetupFrames_C7+11517)
    .incbin "assets/setup/sprite_scripts.bin", $8F4, $1
    .addr .loword(SetupFrames_C7+11531)
    .incbin "assets/setup/sprite_scripts.bin", $8F7, $1
    .addr .loword(SetupFrames_C7+11543)
    .incbin "assets/setup/sprite_scripts.bin", $8FA, $1
    .addr .loword(SetupFrames_C7+11555)
    .incbin "assets/setup/sprite_scripts.bin", $8FD, $1
    .addr .loword(SetupFrames_C7+11579)
    .incbin "assets/setup/sprite_scripts.bin", $900, $1
    .addr .loword(SetupFrames_C7+11603)
    .incbin "assets/setup/sprite_scripts.bin", $903, $1
    .addr .loword(SetupFrames_C7+11619)
    .incbin "assets/setup/sprite_scripts.bin", $906, $1
    .addr .loword(SetupFrames_C7+11619)
    .incbin "assets/setup/sprite_scripts.bin", $909, $3
    .addr .loword(SetupFrames_C7+11619)
    .incbin "assets/setup/sprite_scripts.bin", $90E, $1
    .addr .loword(SetupFrames_C7+11637)
    .incbin "assets/setup/sprite_scripts.bin", $911, $1
    .addr .loword(SetupFrames_C7+11619)
    .incbin "assets/setup/sprite_scripts.bin", $914, $1
    .addr .loword(SetupFrames_C7+11637)
    .incbin "assets/setup/sprite_scripts.bin", $917, $4
    .addr .loword(SetupFrames_C7+11693)
    .incbin "assets/setup/sprite_scripts.bin", $91D, $3
    .addr .loword(SetupFrames_C7+11713)
    .incbin "assets/setup/sprite_scripts.bin", $922, $1
    .addr .loword(SetupFrames_C7+11637)
    .incbin "assets/setup/sprite_scripts.bin", $925, $1
    .addr .loword(SetupFrames_C7+11713)
    .incbin "assets/setup/sprite_scripts.bin", $928, $1
    .addr .loword(SetupFrames_C7+11637)
    .incbin "assets/setup/sprite_scripts.bin", $92B, $1
    .addr .loword(SetupFrames_C7+11713)
    .incbin "assets/setup/sprite_scripts.bin", $92E, $1
    .addr .loword(SetupFrames_C7+11637)
    .incbin "assets/setup/sprite_scripts.bin", $931, $1
    .addr .loword(SetupFrames_C7+11713)
    .incbin "assets/setup/sprite_scripts.bin", $934, $3
    .addr .loword(SetupFrames_C7+11877)
    .incbin "assets/setup/sprite_scripts.bin", $939, $1
    .addr .loword(SetupFrames_C7+11903)
    .incbin "assets/setup/sprite_scripts.bin", $93C, $7
    .addr .loword(SetupFrames_C7+11877)
    .incbin "assets/setup/sprite_scripts.bin", $945, $4
    .addr .loword(SetupFrames_C7+11877)
    .incbin "assets/setup/sprite_scripts.bin", $94B, $4
    .addr .loword(SetupFrames_C7+11929)
    .incbin "assets/setup/sprite_scripts.bin", $951, $4
    .addr .loword(SetupFrames_C7+11929)
    .incbin "assets/setup/sprite_scripts.bin", $957, $4
    .addr .loword(SetupFrames_C7+11929)
    .incbin "assets/setup/sprite_scripts.bin", $95D, $4
    .addr .loword(SetupFrames_C7+11877)
    .incbin "assets/setup/sprite_scripts.bin", $963, $4
    .addr .loword(SetupFrames_C7+11955)
    .incbin "assets/setup/sprite_scripts.bin", $969, $1
    .addr .loword(SetupFrames_C7+11985)
    .incbin "assets/setup/sprite_scripts.bin", $96C, $1
    .addr .loword(SetupFrames_C7+12015)
    .incbin "assets/setup/sprite_scripts.bin", $96F, $1
    .addr .loword(SetupFrames_C7+12049)
    .incbin "assets/setup/sprite_scripts.bin", $972, $1
    .addr .loword(SetupFrames_C7+12087)
    .incbin "assets/setup/sprite_scripts.bin", $975, $6
    .addr .loword(SetupFrames_C7+12049)
    .incbin "assets/setup/sprite_scripts.bin", $97D, $6
    .addr .loword(SetupFrames_C7+12015)
    .incbin "assets/setup/sprite_scripts.bin", $985, $6
    .addr .loword(SetupFrames_C7+11985)
    .incbin "assets/setup/sprite_scripts.bin", $98D, $6
    .addr .loword(SetupFrames_C7+11955)
    .incbin "assets/setup/sprite_scripts.bin", $995, $6
    .addr .loword(SetupFrames_C7+12125)
    .incbin "assets/setup/sprite_scripts.bin", $99D, $1
    .addr .loword(SetupFrames_C7+12151)
    .incbin "assets/setup/sprite_scripts.bin", $9A0, $1
    .addr .loword(SetupFrames_C7+12151)
    .incbin "assets/setup/sprite_scripts.bin", $9A3, $3
    .addr .loword(SetupFrames_C7+12203)
    .incbin "assets/setup/sprite_scripts.bin", $9A8, $1
    .addr .loword(SetupFrames_C7+12151)
    .incbin "assets/setup/sprite_scripts.bin", $9AB, $7
    .addr .loword(SetupFrames_C7+12229)
    .incbin "assets/setup/sprite_scripts.bin", $9B4, $3
    .addr .loword(SetupFrames_C7+12275)
    .incbin "assets/setup/sprite_scripts.bin", $9B9, $2
    .addr .loword(SetupFrames_C7+12275)
    .incbin "assets/setup/sprite_scripts.bin", $9BD, $9
    .addr .loword(SetupFrames_C7+12275)
    .incbin "assets/setup/sprite_scripts.bin", $9C8, $5
    .addr .loword(SetupFrames_C7+12275)
    .incbin "assets/setup/sprite_scripts.bin", $9CF, $4
    .addr .loword(SetupFrames_C7+12253)
    .incbin "assets/setup/sprite_scripts.bin", $9D5, $4
    .addr .loword(SetupFrames_C7+12253)
    .incbin "assets/setup/sprite_scripts.bin", $9DB, $4
    .addr .loword(SetupFrames_C7+12253)
    .incbin "assets/setup/sprite_scripts.bin", $9E1, $4
    .addr .loword(SetupFrames_C7+12275)
    .incbin "assets/setup/sprite_scripts.bin", $9E7, $5
    .addr .loword(SetupFrames_C7+12275)
    .incbin "assets/setup/sprite_scripts.bin", $9EE, $4
    .addr .loword(SetupFrames_C7+12253)
    .incbin "assets/setup/sprite_scripts.bin", $9F4, $4
    .addr .loword(SetupFrames_C7+12253)
    .incbin "assets/setup/sprite_scripts.bin", $9FA, $4
    .addr .loword(SetupFrames_C7+12253)
    .incbin "assets/setup/sprite_scripts.bin", $A00, $5
    .addr .loword(SetupFrames_C7+12275)
    .incbin "assets/setup/sprite_scripts.bin", $A07, $4
    .addr .loword(SetupFrames_C7+12297)
    .incbin "assets/setup/sprite_scripts.bin", $A0D, $1
    .addr .loword(SetupFrames_C7+12323)
    .incbin "assets/setup/sprite_scripts.bin", $A10, $1
    .addr .loword(SetupFrames_C7+12353)
    .incbin "assets/setup/sprite_scripts.bin", $A13, $1
    .addr .loword(SetupFrames_C7+12387)
    .incbin "assets/setup/sprite_scripts.bin", $A16, $1
    .addr .loword(SetupFrames_C7+12425)
    .incbin "assets/setup/sprite_scripts.bin", $A19, $6
    .addr .loword(SetupFrames_C7+12387)
    .incbin "assets/setup/sprite_scripts.bin", $A21, $6
    .addr .loword(SetupFrames_C7+12353)
    .incbin "assets/setup/sprite_scripts.bin", $A29, $6
    .addr .loword(SetupFrames_C7+12323)
    .incbin "assets/setup/sprite_scripts.bin", $A31, $6
    .addr .loword(SetupFrames_C7+12297)
    .incbin "assets/setup/sprite_scripts.bin", $A39, $6
    .addr .loword(SetupFrames_C7+12463)
    .incbin "assets/setup/sprite_scripts.bin", $A41, $1
    .addr .loword(SetupFrames_C7+12489)
    .incbin "assets/setup/sprite_scripts.bin", $A44, $1
    .addr .loword(SetupFrames_C7+12489)
    .incbin "assets/setup/sprite_scripts.bin", $A47, $3
    .addr .loword(SetupFrames_C7+12515)
    .incbin "assets/setup/sprite_scripts.bin", $A4C, $3
    .addr .loword(SetupFrames_C7+12535)
    .incbin "assets/setup/sprite_scripts.bin", $A51, $3
    .addr .loword(SetupFrames_C7+12573)
    .incbin "assets/setup/sprite_scripts.bin", $A56, $2
    .addr .loword(SetupFrames_C7+12573)
    .incbin "assets/setup/sprite_scripts.bin", $A5A, $9
    .addr .loword(SetupFrames_C7+12573)
    .incbin "assets/setup/sprite_scripts.bin", $A65, $5
    .addr .loword(SetupFrames_C7+12573)
    .incbin "assets/setup/sprite_scripts.bin", $A6C, $4
    .addr .loword(SetupFrames_C7+12551)
    .incbin "assets/setup/sprite_scripts.bin", $A72, $4
    .addr .loword(SetupFrames_C7+12551)
    .incbin "assets/setup/sprite_scripts.bin", $A78, $4
    .addr .loword(SetupFrames_C7+12551)
    .incbin "assets/setup/sprite_scripts.bin", $A7E, $4
    .addr .loword(SetupFrames_C7+12573)
    .incbin "assets/setup/sprite_scripts.bin", $A84, $5
    .addr .loword(SetupFrames_C7+12573)
    .incbin "assets/setup/sprite_scripts.bin", $A8B, $4
    .addr .loword(SetupFrames_C7+12551)
    .incbin "assets/setup/sprite_scripts.bin", $A91, $4
    .addr .loword(SetupFrames_C7+12551)
    .incbin "assets/setup/sprite_scripts.bin", $A97, $4
    .addr .loword(SetupFrames_C7+12551)
    .incbin "assets/setup/sprite_scripts.bin", $A9D, $5
    .addr .loword(SetupFrames_C7+12573)
    .incbin "assets/setup/sprite_scripts.bin", $AA4, $4
    .addr .loword(SetupFrames_C7+12595)
    .incbin "assets/setup/sprite_scripts.bin", $AAA, $1
    .addr .loword(SetupFrames_C7+12613)
    .incbin "assets/setup/sprite_scripts.bin", $AAD, $1
    .addr .loword(SetupFrames_C7+12635)
    .incbin "assets/setup/sprite_scripts.bin", $AB0, $1
    .addr .loword(SetupFrames_C7+12661)
    .incbin "assets/setup/sprite_scripts.bin", $AB3, $1
    .addr .loword(SetupFrames_C7+12691)
    .incbin "assets/setup/sprite_scripts.bin", $AB6, $6
    .addr .loword(SetupFrames_C7+12661)
    .incbin "assets/setup/sprite_scripts.bin", $ABE, $6
    .addr .loword(SetupFrames_C7+12635)
    .incbin "assets/setup/sprite_scripts.bin", $AC6, $6
    .addr .loword(SetupFrames_C7+12613)
    .incbin "assets/setup/sprite_scripts.bin", $ACE, $6
    .addr .loword(SetupFrames_C7+12595)
    .incbin "assets/setup/sprite_scripts.bin", $AD6, $6
    .addr .loword(SetupFrames_C7+12721)
    .incbin "assets/setup/sprite_scripts.bin", $ADE, $1
    .addr .loword(SetupFrames_C7+12747)
    .incbin "assets/setup/sprite_scripts.bin", $AE1, $1
    .addr .loword(SetupFrames_C7+12747)
    .incbin "assets/setup/sprite_scripts.bin", $AE4, $3
    .addr .loword(SetupFrames_C7+11729)
    .incbin "assets/setup/sprite_scripts.bin", $AE9, $1
    .addr .loword(SetupFrames_C7+11757)
    .incbin "assets/setup/sprite_scripts.bin", $AEC, $1
    .addr .loword(SetupFrames_C7+11793)
    .incbin "assets/setup/sprite_scripts.bin", $AEF, $1
    .addr .loword(SetupFrames_C7+11829)
    .incbin "assets/setup/sprite_scripts.bin", $AF2, $1
    .addr .loword(SetupFrames_C7+11853)
    .incbin "assets/setup/sprite_scripts.bin", $AF5, $1
    .addr .loword(SetupFrames_C7+11829)
    .incbin "assets/setup/sprite_scripts.bin", $AF8, $1
    .addr .loword(SetupFrames_C7+11829)
    .incbin "assets/setup/sprite_scripts.bin", $AFB, $3
    .addr .loword(SetupFrames_C7+11653)
    .incbin "assets/setup/sprite_scripts.bin", $B00, $1
    .addr .loword(SetupFrames_C7+11673)
    .incbin "assets/setup/sprite_scripts.bin", $B03, $1
    .addr .loword(SetupFrames_C7+11653)
    .incbin "assets/setup/sprite_scripts.bin", $B06, $1
    .addr .loword(SetupFrames_C7+11673)
    .incbin "assets/setup/sprite_scripts.bin", $B09, $2
    .addr .loword(SetupFrames_CA+52)
    .incbin "assets/setup/sprite_scripts.bin", $B0D, $1
    .addr .loword(SetupFrames_CA+118)
    .incbin "assets/setup/sprite_scripts.bin", $B10, $2
    .addr .loword(SetupFrames_CA+52)
    .incbin "assets/setup/sprite_scripts.bin", $B14, $1
    .addr .loword(SetupFrames_CA+118)
    .incbin "assets/setup/sprite_scripts.bin", $B17, $4
    .addr .loword(SetupFrames_CA+184)
    .incbin "assets/setup/sprite_scripts.bin", $B1D, $4
    .addr .loword(SetupFrames_CA+118)
    .incbin "assets/setup/sprite_scripts.bin", $B23, $1
    .addr .loword(SetupFrames_CA+52)
    .incbin "assets/setup/sprite_scripts.bin", $B26, $2
    .addr .loword(SetupFrames_CA+250)
    .incbin "assets/setup/sprite_scripts.bin", $B2A, $1
    .addr .loword(SetupFrames_CA+250)
    .incbin "assets/setup/sprite_scripts.bin", $B2D, $1
    .addr .loword(SetupFrames_CA+316)
    .incbin "assets/setup/sprite_scripts.bin", $B30, $4
    .addr .loword(SetupFrames_CA+464)
    .incbin "assets/setup/sprite_scripts.bin", $B36, $1
    .addr .loword(SetupFrames_CA+528)
    .incbin "assets/setup/sprite_scripts.bin", $B39, $1
    .addr .loword(SetupFrames_CA+592)
    .incbin "assets/setup/sprite_scripts.bin", $B3C, $1
    .addr .loword(SetupFrames_CA+672)
    .incbin "assets/setup/sprite_scripts.bin", $B3F, $1
    .addr .loword(SetupFrames_CA+592)
    .incbin "assets/setup/sprite_scripts.bin", $B42, $1
    .addr .loword(SetupFrames_CA+528)
    .incbin "assets/setup/sprite_scripts.bin", $B45, $1
    .addr .loword(SetupFrames_CA+464)
    .incbin "assets/setup/sprite_scripts.bin", $B48, $1
    .addr .loword(SetupFrames_CA+464)
    .incbin "assets/setup/sprite_scripts.bin", $B4B, $1
    .addr .loword(SetupFrames_CA+250)
    .incbin "assets/setup/sprite_scripts.bin", $B4E, $1
    .addr .loword(SetupFrames_CA+316)
    .incbin "assets/setup/sprite_scripts.bin", $B51, $1
    .addr .loword(SetupFrames_CA+382)
    .incbin "assets/setup/sprite_scripts.bin", $B54, $1
    .addr .loword(SetupFrames_CA+752)
    .incbin "assets/setup/sprite_scripts.bin", $B57, $1
    .addr .loword(SetupFrames_CA+826)
    .incbin "assets/setup/sprite_scripts.bin", $B5A, $1
    .addr .loword(SetupFrames_CA+874)
    .incbin "assets/setup/sprite_scripts.bin", $B5D, $1
    .addr .loword(SetupFrames_CA+874)
    .incbin "assets/setup/sprite_scripts.bin", $B60, $1
    .addr .loword(SetupFrames_CA+906)
    .incbin "assets/setup/sprite_scripts.bin", $B63, $1
    .addr .loword(SetupFrames_CA+874)
    .incbin "assets/setup/sprite_scripts.bin", $B66, $1
    .addr .loword(SetupFrames_CA+826)
    .incbin "assets/setup/sprite_scripts.bin", $B69, $1
    .addr .loword(SetupFrames_CA+752)
    .incbin "assets/setup/sprite_scripts.bin", $B6C, $1
    .addr .loword(SetupFrames_CA+382)
    .incbin "assets/setup/sprite_scripts.bin", $B6F, $1
    .addr .loword(SetupFrames_CA+316)
    .incbin "assets/setup/sprite_scripts.bin", $B72, $1
    .addr .loword(SetupFrames_CA+250)
    .incbin "assets/setup/sprite_scripts.bin", $B75, $1
    .addr .loword(SetupFrames_CA+938)
    .incbin "assets/setup/sprite_scripts.bin", $B78, $1
    .addr .loword(SetupFrames_CA+250)
    .incbin "assets/setup/sprite_scripts.bin", $B7B, $1
    .addr .loword(SetupFrames_CA+382)
    .incbin "assets/setup/sprite_scripts.bin", $B7E, $1
    .addr .loword(SetupFrames_CA+1010)
    .incbin "assets/setup/sprite_scripts.bin", $B81, $1
    .addr .loword(SetupFrames_CA+1100)
    .incbin "assets/setup/sprite_scripts.bin", $B84, $1
    .addr .loword(SetupFrames_CA+316)
    .incbin "assets/setup/sprite_scripts.bin", $B87, $1
    .addr .loword(SetupFrames_CA+1190)
    .incbin "assets/setup/sprite_scripts.bin", $B8A, $1
    .addr .loword(SetupFrames_CA+316)
    .incbin "assets/setup/sprite_scripts.bin", $B8D, $5
    .addr .loword(SetupFrames_CA+1190)
    .incbin "assets/setup/sprite_scripts.bin", $B94, $5
    .addr .loword(SetupFrames_CA+316)
    .incbin "assets/setup/sprite_scripts.bin", $B9B, $1
    .addr .loword(SetupFrames_CA+250)
    .incbin "assets/setup/sprite_scripts.bin", $B9E, $1
    .addr .loword(SetupFrames_CA+752)
    .incbin "assets/setup/sprite_scripts.bin", $BA1, $1
    .addr .loword(SetupFrames_CA+1264)
    .incbin "assets/setup/sprite_scripts.bin", $BA4, $1
    .addr .loword(SetupFrames_CA+1338)
    .incbin "assets/setup/sprite_scripts.bin", $BA7, $1
    .addr .loword(SetupFrames_CA+1600)
    .incbin "assets/setup/sprite_scripts.bin", $BAA, $1
    .addr .loword(SetupFrames_CA+1666)
    .incbin "assets/setup/sprite_scripts.bin", $BAD, $1
    .addr .loword(SetupFrames_CA+1672)
    .incbin "assets/setup/sprite_scripts.bin", $BB0, $1
    .addr .loword(SetupFrames_CA+1678)
    .incbin "assets/setup/sprite_scripts.bin", $BB3, $5
    .addr .loword(SetupFrames_CA+1980)
    .incbin "assets/setup/sprite_scripts.bin", $BBA, $4
    .addr .loword(SetupFrames_CA+1980)
    .incbin "assets/setup/sprite_scripts.bin", $BC0, $4
    .addr .loword(SetupFrames_CA+1980)
    .incbin "assets/setup/sprite_scripts.bin", $BC6, $4
    .addr .loword(SetupFrames_CA+1980)
    .incbin "assets/setup/sprite_scripts.bin", $BCC, $5
    .addr .loword(SetupFrames_CA+1684)
    .incbin "assets/setup/sprite_scripts.bin", $BD3, $4
    .addr .loword(SetupFrames_CA+1762)
    .incbin "assets/setup/sprite_scripts.bin", $BD9, $4
    .addr .loword(SetupFrames_CA+1836)
    .incbin "assets/setup/sprite_scripts.bin", $BDF, $4
    .addr .loword(SetupFrames_CA+1906)
    .incbin "assets/setup/sprite_scripts.bin", $BE5, $5
    .addr .loword(SetupFrames_CA+2038)
    .incbin "assets/setup/sprite_scripts.bin", $BEC, $B
    .addr .loword(SetupFrames_CA+2106)
    .incbin "assets/setup/sprite_scripts.bin", $BF9, $4
    .addr .loword(SetupFrames_CA+2106)
    .incbin "assets/setup/sprite_scripts.bin", $BFF, $4
    .addr .loword(SetupFrames_CA+2106)
    .incbin "assets/setup/sprite_scripts.bin", $C05, $4
    .addr .loword(SetupFrames_CA+2106)
    .incbin "assets/setup/sprite_scripts.bin", $C0B, $4
    .addr .loword(SetupFrames_CA+2106)
    .incbin "assets/setup/sprite_scripts.bin", $C11, $4
    .addr .loword(SetupFrames_CA+2106)
    .incbin "assets/setup/sprite_scripts.bin", $C17, $4
    .addr .loword(SetupFrames_CA+2106)
    .incbin "assets/setup/sprite_scripts.bin", $C1D, $4
    .addr .loword(SetupFrames_CA+2106)
    .incbin "assets/setup/sprite_scripts.bin", $C23, $1
    .addr .loword(SetupFrames_CA+2106)
    .incbin "assets/setup/sprite_scripts.bin", $C26, $B
    .addr .loword(SetupFrames_CA+2172)
    .incbin "assets/setup/sprite_scripts.bin", $C33, $4
    .addr .loword(SetupFrames_CA+2172)
    .incbin "assets/setup/sprite_scripts.bin", $C39, $4
    .addr .loword(SetupFrames_CA+2172)
    .incbin "assets/setup/sprite_scripts.bin", $C3F, $4
    .addr .loword(SetupFrames_CA+2172)
    .incbin "assets/setup/sprite_scripts.bin", $C45, $4
    .addr .loword(SetupFrames_CA+2172)
    .incbin "assets/setup/sprite_scripts.bin", $C4B, $4
    .addr .loword(SetupFrames_CA+2172)
    .incbin "assets/setup/sprite_scripts.bin", $C51, $4
    .addr .loword(SetupFrames_CA+2172)
    .incbin "assets/setup/sprite_scripts.bin", $C57, $4
    .addr .loword(SetupFrames_CA+2172)
    .incbin "assets/setup/sprite_scripts.bin", $C5D, $1
    .addr .loword(SetupFrames_CA+2172)
    .incbin "assets/setup/sprite_scripts.bin", $C60, $4
    .addr .loword(SetupFrames_CA+2106)
    .incbin "assets/setup/sprite_scripts.bin", $C66, $4
    .addr .loword(SetupFrames_CA+2106)
    .incbin "assets/setup/sprite_scripts.bin", $C6C, $4
    .addr .loword(SetupFrames_CA+2246)
    .incbin "assets/setup/sprite_scripts.bin", $C72, $4
    .addr .loword(SetupFrames_CA+2328)
    .incbin "assets/setup/sprite_scripts.bin", $C78, $B
    .addr .loword(SetupFrames_CA+2410)
    .incbin "assets/setup/sprite_scripts.bin", $C85, $4
    .addr .loword(SetupFrames_CA+2410)
    .incbin "assets/setup/sprite_scripts.bin", $C8B, $4
    .addr .loword(SetupFrames_CA+2410)
    .incbin "assets/setup/sprite_scripts.bin", $C91, $4
    .addr .loword(SetupFrames_CA+2410)
    .incbin "assets/setup/sprite_scripts.bin", $C97, $4
    .addr .loword(SetupFrames_CA+2172)
    .incbin "assets/setup/sprite_scripts.bin", $C9D, $4
    .addr .loword(SetupFrames_CA+2172)
    .incbin "assets/setup/sprite_scripts.bin", $CA3, $4
    .addr .loword(SetupFrames_CA+2172)
    .incbin "assets/setup/sprite_scripts.bin", $CA9, $4
    .addr .loword(SetupFrames_CA+2172)
    .incbin "assets/setup/sprite_scripts.bin", $CAF, $1
    .addr .loword(SetupFrames_CA+2172)
    .incbin "assets/setup/sprite_scripts.bin", $CB2, $1
    .addr .loword(SetupFrames_CA+2492)
    .incbin "assets/setup/sprite_scripts.bin", $CB5, $1
    .addr .loword(SetupFrames_CA+2524)
    .incbin "assets/setup/sprite_scripts.bin", $CB8, $1
    .addr .loword(SetupFrames_CA+2556)
    .incbin "assets/setup/sprite_scripts.bin", $CBB, $1
    .addr .loword(SetupFrames_CA+2592)
    .incbin "assets/setup/sprite_scripts.bin", $CBE, $1
    .addr .loword(SetupFrames_CA+2630)
    .incbin "assets/setup/sprite_scripts.bin", $CC1, $2
    .addr .loword(SetupFrames_CA+2630)
    .incbin "assets/setup/sprite_scripts.bin", $CC5, $2
    .addr .loword(SetupFrames_CA+2636)
    .incbin "assets/setup/sprite_scripts.bin", $CC9, $2
    .addr .loword(SetupFrames_CA+2636)
    .incbin "assets/setup/sprite_scripts.bin", $CCD, $2
    .addr .loword(SetupFrames_CA+2642)
    .incbin "assets/setup/sprite_scripts.bin", $CD1, $1
    .addr .loword(SetupFrames_CA+2648)
    .incbin "assets/setup/sprite_scripts.bin", $CD4, $2
    .addr .loword(SetupFrames_CA+2648)
    .incbin "assets/setup/sprite_scripts.bin", $CD8, $2
    .addr .loword(SetupFrames_CA+2666)
    .incbin "assets/setup/sprite_scripts.bin", $CDC, $1
    .addr .loword(SetupFrames_CA+2684)
    .incbin "assets/setup/sprite_scripts.bin", $CDF, $1
    .addr .loword(SetupFrames_CA+2642)
    .incbin "assets/setup/sprite_scripts.bin", $CE2, $1
    .addr .loword(SetupFrames_CA+2648)
    .incbin "assets/setup/sprite_scripts.bin", $CE5, $1
    .addr .loword(SetupFrames_CA+2684)
    .incbin "assets/setup/sprite_scripts.bin", $CE8, $1
    .addr .loword(SetupFrames_CA+2702)
    .incbin "assets/setup/sprite_scripts.bin", $CEB, $1
    .addr .loword(SetupFrames_CA+2720)
    .incbin "assets/setup/sprite_scripts.bin", $CEE, $1
    .addr .loword(SetupFrames_CA+2754)
    .incbin "assets/setup/sprite_scripts.bin", $CF1, $1
    .addr .loword(SetupFrames_CA+2772)
    .incbin "assets/setup/sprite_scripts.bin", $CF4, $1
    .addr .loword(SetupFrames_CA+2838)
    .incbin "assets/setup/sprite_scripts.bin", $CF7, $1
    .addr .loword(SetupFrames_CA+2904)
    .incbin "assets/setup/sprite_scripts.bin", $CFA, $1
    .addr .loword(SetupFrames_CA+2970)
    .incbin "assets/setup/sprite_scripts.bin", $CFD, $1
    .addr .loword(SetupFrames_CA+2970)
    .incbin "assets/setup/sprite_scripts.bin", $D00, $1
    .addr .loword(SetupFrames_CA+3036)
    .incbin "assets/setup/sprite_scripts.bin", $D03, $1
    .addr .loword(SetupFrames_CA+3098)
    .incbin "assets/setup/sprite_scripts.bin", $D06, $1
    .addr .loword(SetupFrames_CA+3168)
    .incbin "assets/setup/sprite_scripts.bin", $D09, $1
    .addr .loword(SetupFrames_CA+3236)
    .incbin "assets/setup/sprite_scripts.bin", $D0C, $1
    .addr .loword(SetupFrames_CA+3236)
    .incbin "assets/setup/sprite_scripts.bin", $D0F, $1
    .addr .loword(SetupFrames_CA+3168)
    .incbin "assets/setup/sprite_scripts.bin", $D12, $1
    .addr .loword(SetupFrames_CA+3098)
    .incbin "assets/setup/sprite_scripts.bin", $D15, $1
    .addr .loword(SetupFrames_CA+3036)
    .incbin "assets/setup/sprite_scripts.bin", $D18, $1
    .addr .loword(SetupFrames_CA+3036)
    .incbin "assets/setup/sprite_scripts.bin", $D1B, $1
    .addr .loword(SetupFrames_CA+3310)
    .incbin "assets/setup/sprite_scripts.bin", $D1E, $4
    .addr .loword(SetupFrames_CA+3374)
    .incbin "assets/setup/sprite_scripts.bin", $D24, $4
    .addr .loword(SetupFrames_CA+3446)
    .incbin "assets/setup/sprite_scripts.bin", $D2A, $1
    .addr .loword(SetupFrames_CA+3514)
    .incbin "assets/setup/sprite_scripts.bin", $D2D, $4
    .addr .loword(SetupFrames_CA+3514)
    .incbin "assets/setup/sprite_scripts.bin", $D33, $4
    .addr .loword(SetupFrames_CA+2772)
    .incbin "assets/setup/sprite_scripts.bin", $D39, $4
    .addr .loword(SetupFrames_CA+3514)
    .incbin "assets/setup/sprite_scripts.bin", $D3F, $1
    .addr .loword(SetupFrames_CA+3514)
    .incbin "assets/setup/sprite_scripts.bin", $D42, $4
    .addr .loword(SetupFrames_CA+3514)
    .incbin "assets/setup/sprite_scripts.bin", $D48, $7
    .addr .loword(SetupFrames_CA+3568)
    .incbin "assets/setup/sprite_scripts.bin", $D51, $4
    .addr .loword(SetupFrames_CA+3626)
    .incbin "assets/setup/sprite_scripts.bin", $D57, $4
    .addr .loword(SetupFrames_CA+3682)
    .incbin "assets/setup/sprite_scripts.bin", $D5D, $5
    .addr .loword(SetupFrames_CA+3740)
    .incbin "assets/setup/sprite_scripts.bin", $D64, $4
    .addr .loword(SetupFrames_CA+3756)
    .incbin "assets/setup/sprite_scripts.bin", $D6A, $4
    .addr .loword(SetupFrames_CA+3756)
    .incbin "assets/setup/sprite_scripts.bin", $D70, $2
    .addr .loword(SetupFrames_CA+3780)
    .incbin "assets/setup/sprite_scripts.bin", $D74, $1
    .addr .loword(SetupFrames_CA+3848)
    .incbin "assets/setup/sprite_scripts.bin", $D77, $1
    .addr .loword(SetupFrames_CA+3780)
    .incbin "assets/setup/sprite_scripts.bin", $D7A, $1
    .addr .loword(SetupFrames_CA+3848)
    .incbin "assets/setup/sprite_scripts.bin", $D7D, $1
    .addr .loword(SetupFrames_CA+3168)
    .incbin "assets/setup/sprite_scripts.bin", $D80, $1
    .addr .loword(SetupFrames_CA+3098)
    .incbin "assets/setup/sprite_scripts.bin", $D83, $1
    .addr .loword(SetupFrames_CA+3916)
    .incbin "assets/setup/sprite_scripts.bin", $D86, $6
    .addr .loword(SetupFrames_CA+3988)
    .incbin "assets/setup/sprite_scripts.bin", $D8E, $1
    .addr .loword(SetupFrames_CA+3988)
    .incbin "assets/setup/sprite_scripts.bin", $D91, $5
    .addr .loword(SetupFrames_CA+2772)
    .incbin "assets/setup/sprite_scripts.bin", $D98, $1
    .addr .loword(SetupFrames_CA+4168)
    .incbin "assets/setup/sprite_scripts.bin", $D9B, $B
    .addr .loword(SetupFrames_CA+4234)
    .incbin "assets/setup/sprite_scripts.bin", $DA8, $1
    .addr .loword(SetupFrames_CA+4234)
    .incbin "assets/setup/sprite_scripts.bin", $DAB, $1
    .addr .loword(SetupFrames_CA+4300)
    .incbin "assets/setup/sprite_scripts.bin", $DAE, $1
    .addr .loword(SetupFrames_CA+3236)
    .incbin "assets/setup/sprite_scripts.bin", $DB1, $1
    .addr .loword(SetupFrames_CA+3236)
    .incbin "assets/setup/sprite_scripts.bin", $DB4, $1
    .addr .loword(SetupFrames_CA+4060)
    .incbin "assets/setup/sprite_scripts.bin", $DB7, $1
    .addr .loword(SetupFrames_CA+4072)
    .incbin "assets/setup/sprite_scripts.bin", $DBA, $1
    .addr .loword(SetupFrames_CA+4096)
    .incbin "assets/setup/sprite_scripts.bin", $DBD, $1
    .addr .loword(SetupFrames_CA+4120)
    .incbin "assets/setup/sprite_scripts.bin", $DC0, $1
    .addr .loword(SetupFrames_CA+4144)
    .incbin "assets/setup/sprite_scripts.bin", $DC3, $1
    .addr .loword(SetupFrames_CA+4144)
    .incbin "assets/setup/sprite_scripts.bin", $DC6, $1
    .addr .loword(SetupFrames_CA+4482)
    .incbin "assets/setup/sprite_scripts.bin", $DC9, $1
    .addr .loword(SetupFrames_CA+4502)
    .incbin "assets/setup/sprite_scripts.bin", $DCC, $5
    .addr .loword(SetupFrames_C7+949)
    .incbin "assets/setup/sprite_scripts.bin", $DD3, $1
    .addr .loword(SetupFrames_C7+959)
    .incbin "assets/setup/sprite_scripts.bin", $DD6, $5
    .addr .loword(SetupFrames_C7+969)
    .incbin "assets/setup/sprite_scripts.bin", $DDD, $1
    .addr .loword(SetupFrames_C7+983)
    .incbin "assets/setup/sprite_scripts.bin", $DE0, $5
    .addr .loword(SetupFrames_CA+4608)
    .incbin "assets/setup/sprite_scripts.bin", $DE7, $4
    .addr .loword(SetupFrames_CA+4522)
    .incbin "assets/setup/sprite_scripts.bin", $DED, $4
    .addr .loword(SetupFrames_CA+4694)
    .incbin "assets/setup/sprite_scripts.bin", $DF3, $4
    .addr .loword(SetupFrames_CA+4522)
    .incbin "assets/setup/sprite_scripts.bin", $DF9, $5
    .addr .loword(SetupFrames_CA+4874)
    .incbin "assets/setup/sprite_scripts.bin", $E00, $4
    .addr .loword(SetupFrames_CA+4780)
    .incbin "assets/setup/sprite_scripts.bin", $E06, $4
    .addr .loword(SetupFrames_CA+4968)
    .incbin "assets/setup/sprite_scripts.bin", $E0C, $4
    .addr .loword(SetupFrames_CA+4780)
    .incbin "assets/setup/sprite_scripts.bin", $E12, $5
    .addr .loword(SetupFrames_CA+5062)
    .incbin "assets/setup/sprite_scripts.bin", $E19, $4
    .addr .loword(SetupFrames_CA+5146)
    .incbin "assets/setup/sprite_scripts.bin", $E1F, $4
    .addr .loword(SetupFrames_CA+5062)
    .incbin "assets/setup/sprite_scripts.bin", $E25, $4
    .addr .loword(SetupFrames_CA+5146)
    .incbin "assets/setup/sprite_scripts.bin", $E2B, $4
    .addr .loword(SetupFrames_CA+5146)
    .incbin "assets/setup/sprite_scripts.bin", $E31, $1
    .addr .loword(SetupFrames_CA+5230)
    .incbin "assets/setup/sprite_scripts.bin", $E34, $1
    .addr .loword(SetupFrames_CA+5324)
    .incbin "assets/setup/sprite_scripts.bin", $E37, $1
    .addr .loword(SetupFrames_CA+5418)
    .incbin "assets/setup/sprite_scripts.bin", $E3A, $1
    .addr .loword(SetupFrames_CA+5512)
    .incbin "assets/setup/sprite_scripts.bin", $E3D, $1
    .addr .loword(SetupFrames_CA+5606)
    .incbin "assets/setup/sprite_scripts.bin", $E40, $1
    .addr .loword(SetupFrames_CA+5606)
    .incbin "assets/setup/sprite_scripts.bin", $E43, $1
    .addr .loword(SetupFrames_CA+5958)
    .incbin "assets/setup/sprite_scripts.bin", $E46, $1
    .addr .loword(SetupFrames_CA+6576)
    .incbin "assets/setup/sprite_scripts.bin", $E49, $1
    .addr .loword(SetupFrames_CA+6490)
    .incbin "assets/setup/sprite_scripts.bin", $E4C, $1
    .addr .loword(SetupFrames_CA+6396)
    .incbin "assets/setup/sprite_scripts.bin", $E4F, $1
    .addr .loword(SetupFrames_CA+6310)
    .incbin "assets/setup/sprite_scripts.bin", $E52, $1
    .addr .loword(SetupFrames_CA+6310)
    .incbin "assets/setup/sprite_scripts.bin", $E55, $1
    .addr .loword(SetupFrames_CA+6842)
    .incbin "assets/setup/sprite_scripts.bin", $E58, $1
    .addr .loword(SetupFrames_CA+6928)
    .incbin "assets/setup/sprite_scripts.bin", $E5B, $2
    .addr .loword(SetupFrames_CA+6842)
    .incbin "assets/setup/sprite_scripts.bin", $E5F, $1
    .addr .loword(SetupFrames_CA+6928)
    .incbin "assets/setup/sprite_scripts.bin", $E62, $2
    .addr .loword(SetupFrames_CA+6662)
    .incbin "assets/setup/sprite_scripts.bin", $E66, $1
    .addr .loword(SetupFrames_CA+6752)
    .incbin "assets/setup/sprite_scripts.bin", $E69, $1
    .addr .loword(SetupFrames_CA+6752)
    .incbin "assets/setup/sprite_scripts.bin", $E6C, $1
    .addr .loword(SetupFrames_CA+5700)
    .incbin "assets/setup/sprite_scripts.bin", $E6F, $1
    .addr .loword(SetupFrames_CA+5786)
    .incbin "assets/setup/sprite_scripts.bin", $E72, $1
    .addr .loword(SetupFrames_CA+5872)
    .incbin "assets/setup/sprite_scripts.bin", $E75, $1
    .addr .loword(SetupFrames_CA+5958)
    .incbin "assets/setup/sprite_scripts.bin", $E78, $1
    .addr .loword(SetupFrames_CA+6490)
    .incbin "assets/setup/sprite_scripts.bin", $E7B, $1
    .addr .loword(SetupFrames_CA+6396)
    .incbin "assets/setup/sprite_scripts.bin", $E7E, $1
    .addr .loword(SetupFrames_CA+6310)
    .incbin "assets/setup/sprite_scripts.bin", $E81, $1
    .addr .loword(SetupFrames_CA+6310)
    .incbin "assets/setup/sprite_scripts.bin", $E84, $1
    .addr .loword(SetupFrames_CA+5786)
    .incbin "assets/setup/sprite_scripts.bin", $E87, $1
    .addr .loword(SetupFrames_CA+7014)
    .incbin "assets/setup/sprite_scripts.bin", $E8A, $1
    .addr .loword(SetupFrames_CA+5958)
    .incbin "assets/setup/sprite_scripts.bin", $E8D, $1
    .addr .loword(SetupFrames_CA+6044)
    .incbin "assets/setup/sprite_scripts.bin", $E90, $1
    .addr .loword(SetupFrames_CA+6134)
    .incbin "assets/setup/sprite_scripts.bin", $E93, $1
    .addr .loword(SetupFrames_CA+6224)
    .incbin "assets/setup/sprite_scripts.bin", $E96, $1
    .addr .loword(SetupFrames_CA+6224)
    .incbin "assets/setup/sprite_scripts.bin", $E99, $1
    .addr .loword(SetupFrames_CA+5700)
    .incbin "assets/setup/sprite_scripts.bin", $E9C, $1
    .addr .loword(SetupFrames_CA+5786)
    .incbin "assets/setup/sprite_scripts.bin", $E9F, $1
    .addr .loword(SetupFrames_CA+5872)
    .incbin "assets/setup/sprite_scripts.bin", $EA2, $1
    .addr .loword(SetupFrames_CA+5958)
    .incbin "assets/setup/sprite_scripts.bin", $EA5, $1
    .addr .loword(SetupFrames_CA+6044)
    .incbin "assets/setup/sprite_scripts.bin", $EA8, $1
    .addr .loword(SetupFrames_CA+6134)
    .incbin "assets/setup/sprite_scripts.bin", $EAB, $1
    .addr .loword(SetupFrames_CA+6224)
    .incbin "assets/setup/sprite_scripts.bin", $EAE, $2
    .addr .loword(SetupFrames_CA+6044)
    .incbin "assets/setup/sprite_scripts.bin", $EB2, $1
    .addr .loword(SetupFrames_CA+6134)
    .incbin "assets/setup/sprite_scripts.bin", $EB5, $1
    .addr .loword(SetupFrames_CA+6224)
    .incbin "assets/setup/sprite_scripts.bin", $EB8, $1
    .addr .loword(SetupFrames_CA+6224)
    .incbin "assets/setup/sprite_scripts.bin", $EBB, $1
    .addr .loword(SetupFrames_CA+6310)
    .incbin "assets/setup/sprite_scripts.bin", $EBE, $1
    .addr .loword(SetupFrames_CA+6396)
    .incbin "assets/setup/sprite_scripts.bin", $EC1, $1
    .addr .loword(SetupFrames_CA+6490)
    .incbin "assets/setup/sprite_scripts.bin", $EC4, $1
    .addr .loword(SetupFrames_CA+6576)
    .incbin "assets/setup/sprite_scripts.bin", $EC7, $1
    .addr .loword(SetupFrames_CA+6662)
    .incbin "assets/setup/sprite_scripts.bin", $ECA, $1
    .addr .loword(SetupFrames_CA+6752)
    .incbin "assets/setup/sprite_scripts.bin", $ECD, $1
    .addr .loword(SetupFrames_CA+6752)
    .incbin "assets/setup/sprite_scripts.bin", $ED0, $1
    .addr .loword(SetupFrames_CA+6490)
    .incbin "assets/setup/sprite_scripts.bin", $ED3, $1
    .addr .loword(SetupFrames_CA+6576)
    .incbin "assets/setup/sprite_scripts.bin", $ED6, $1
    .addr .loword(SetupFrames_CA+6310)
    .incbin "assets/setup/sprite_scripts.bin", $ED9, $1
    .addr .loword(SetupFrames_CA+6310)
    .incbin "assets/setup/sprite_scripts.bin", $EDC, $1
    .addr .loword(SetupFrames_CA+6310)
    .incbin "assets/setup/sprite_scripts.bin", $EDF, $1
    .addr .loword(SetupFrames_CA+6396)
    .incbin "assets/setup/sprite_scripts.bin", $EE2, $1
    .addr .loword(SetupFrames_CA+5958)
    .incbin "assets/setup/sprite_scripts.bin", $EE5, $1
    .addr .loword(SetupFrames_CA+5958)
    .incbin "assets/setup/sprite_scripts.bin", $EE8, $1
    .addr .loword(SetupFrames_CA+7100)
    .incbin "assets/setup/sprite_scripts.bin", $EEB, $1
    .addr .loword(SetupFrames_CA+7156)
    .incbin "assets/setup/sprite_scripts.bin", $EEE, $2
    .addr .loword(SetupFrames_CA+7212)
    .incbin "assets/setup/sprite_scripts.bin", $EF2, $1
    .addr .loword(SetupFrames_CA+7276)
    .incbin "assets/setup/sprite_scripts.bin", $EF5, $1
    .addr .loword(SetupFrames_CA+7276)
    .incbin "assets/setup/sprite_scripts.bin", $EF8, $1
    .addr .loword(SetupFrames_CA+7340)
    .incbin "assets/setup/sprite_scripts.bin", $EFB, $1
    .addr .loword(SetupFrames_CA+7414)
    .incbin "assets/setup/sprite_scripts.bin", $EFE, $2
    .addr .loword(SetupFrames_CA+7488)
    .incbin "assets/setup/sprite_scripts.bin", $F02, $1
    .addr .loword(SetupFrames_CA+7544)
    .incbin "assets/setup/sprite_scripts.bin", $F05, $2
    .addr .loword(SetupFrames_CA+7276)
    .incbin "assets/setup/sprite_scripts.bin", $F09, $1
    .addr .loword(SetupFrames_CA+7212)
    .incbin "assets/setup/sprite_scripts.bin", $F0C, $1
    .addr .loword(SetupFrames_CA+7212)
    .incbin "assets/setup/sprite_scripts.bin", $F0F, $1
    .addr .loword(SetupFrames_CA+7600)
    .incbin "assets/setup/sprite_scripts.bin", $F12, $1
    .addr .loword(SetupFrames_CA+7648)
    .incbin "assets/setup/sprite_scripts.bin", $F15, $1
    .addr .loword(SetupFrames_CA+7688)
    .incbin "assets/setup/sprite_scripts.bin", $F18, $1
    .addr .loword(SetupFrames_CA+7736)
    .incbin "assets/setup/sprite_scripts.bin", $F1B, $1
    .addr .loword(SetupFrames_CA+7784)
    .incbin "assets/setup/sprite_scripts.bin", $F1E, $1
    .addr .loword(SetupFrames_CA+7834)
    .incbin "assets/setup/sprite_scripts.bin", $F21, $1
    .addr .loword(SetupFrames_CA+7908)
    .incbin "assets/setup/sprite_scripts.bin", $F24, $1
    .addr .loword(SetupFrames_CA+7982)
    .incbin "assets/setup/sprite_scripts.bin", $F27, $1
    .addr .loword(SetupFrames_CA+8088)
    .incbin "assets/setup/sprite_scripts.bin", $F2A, $1
    .addr .loword(SetupFrames_CA+8194)
    .incbin "assets/setup/sprite_scripts.bin", $F2D, $1
    .addr .loword(SetupFrames_CA+8300)
    .incbin "assets/setup/sprite_scripts.bin", $F30, $1
    .addr .loword(SetupFrames_CA+8406)
    .incbin "assets/setup/sprite_scripts.bin", $F33, $1
    .addr .loword(SetupFrames_CA+8406)
    .incbin "assets/setup/sprite_scripts.bin", $F36, $1
    .addr .loword(SetupFrames_CA+8506)
    .incbin "assets/setup/sprite_scripts.bin", $F39, $1
    .addr .loword(SetupFrames_CA+8446)
    .incbin "assets/setup/sprite_scripts.bin", $F3C, $1
    .addr .loword(SetupFrames_CA+8446)
    .incbin "assets/setup/sprite_scripts.bin", $F3F, $1
    .addr .loword(SetupFrames_CA+8446)
    .incbin "assets/setup/sprite_scripts.bin", $F42, $1
    .addr .loword(SetupFrames_CA+8446)
    .incbin "assets/setup/sprite_scripts.bin", $F45, $1
    .addr .loword(SetupFrames_CA+8458)
    .incbin "assets/setup/sprite_scripts.bin", $F48, $1
    .addr .loword(SetupFrames_CA+8458)
    .incbin "assets/setup/sprite_scripts.bin", $F4B, $1
    .addr .loword(SetupFrames_CA+8458)
    .incbin "assets/setup/sprite_scripts.bin", $F4E, $1
    .addr .loword(SetupFrames_CA+8470)
    .incbin "assets/setup/sprite_scripts.bin", $F51, $1
    .addr .loword(SetupFrames_CA+8470)
    .incbin "assets/setup/sprite_scripts.bin", $F54, $1
    .addr .loword(SetupFrames_CA+8470)
    .incbin "assets/setup/sprite_scripts.bin", $F57, $1
    .addr .loword(SetupFrames_CA+8470)
    .incbin "assets/setup/sprite_scripts.bin", $F5A, $1
    .addr .loword(SetupFrames_CA+8458)
    .incbin "assets/setup/sprite_scripts.bin", $F5D, $1
    .addr .loword(SetupFrames_CA+8458)
    .incbin "assets/setup/sprite_scripts.bin", $F60, $1
    .addr .loword(SetupFrames_CA+8458)
    .incbin "assets/setup/sprite_scripts.bin", $F63, $4
    .addr .loword(SetupFrames_CA+8524)
    .incbin "assets/setup/sprite_scripts.bin", $F69, $1
    .addr .loword(SetupFrames_CA+8482)
    .incbin "assets/setup/sprite_scripts.bin", $F6C, $4
    .addr .loword(SetupFrames_CA+8542)
    .incbin "assets/setup/sprite_scripts.bin", $F72, $1
    .addr .loword(SetupFrames_CA+8494)
    .incbin "assets/setup/sprite_scripts.bin", $F75, $C
    .addr .loword(SetupFrames_CA+8560)
    .incbin "assets/setup/sprite_scripts.bin", $F83, $1
    .addr .loword(SetupFrames_CA+8638)
    .incbin "assets/setup/sprite_scripts.bin", $F86, $1
    .addr .loword(SetupFrames_CA+8560)
    .incbin "assets/setup/sprite_scripts.bin", $F89, $1
    .addr .loword(SetupFrames_CA+8638)
    .incbin "assets/setup/sprite_scripts.bin", $F8C, $1
    .addr .loword(SetupFrames_CA+8560)
    .incbin "assets/setup/sprite_scripts.bin", $F8F, $1
    .addr .loword(SetupFrames_CA+8638)
    .incbin "assets/setup/sprite_scripts.bin", $F92, $1
    .addr .loword(SetupFrames_CA+8560)
    .incbin "assets/setup/sprite_scripts.bin", $F95, $1
    .addr .loword(SetupFrames_CA+8638)
    .incbin "assets/setup/sprite_scripts.bin", $F98, $F
    .addr .loword(SetupFrames_CA+8724)
    .incbin "assets/setup/sprite_scripts.bin", $FA9, $4
    .addr .loword(SetupFrames_CA+8804)
    .incbin "assets/setup/sprite_scripts.bin", $FAF, $4
    .addr .loword(SetupFrames_CA+8724)
    .incbin "assets/setup/sprite_scripts.bin", $FB5, $4
    .addr .loword(SetupFrames_CA+8804)
    .incbin "assets/setup/sprite_scripts.bin", $FBB, $4
    .addr .loword(SetupFrames_CA+8724)
    .incbin "assets/setup/sprite_scripts.bin", $FC1, $4
    .addr .loword(SetupFrames_CA+8804)
    .incbin "assets/setup/sprite_scripts.bin", $FC7, $4
    .addr .loword(SetupFrames_CA+8724)
    .incbin "assets/setup/sprite_scripts.bin", $FCD, $4
    .addr .loword(SetupFrames_CA+8804)
    .incbin "assets/setup/sprite_scripts.bin", $FD3, $4
    .addr .loword(SetupFrames_CA+8884)
    .incbin "assets/setup/sprite_scripts.bin", $FD9, $6
    .addr .loword(SetupFrames_CA+8966)
    .incbin "assets/setup/sprite_scripts.bin", $FE1, $1
    .addr .loword(SetupFrames_CA+9048)
    .incbin "assets/setup/sprite_scripts.bin", $FE4, $1
    .addr .loword(SetupFrames_CA+9130)
    .incbin "assets/setup/sprite_scripts.bin", $FE7, $1
    .addr .loword(SetupFrames_CA+9212)
    .incbin "assets/setup/sprite_scripts.bin", $FEA, $1
    .addr .loword(SetupFrames_CA+9294)
    .incbin "assets/setup/sprite_scripts.bin", $FED, $1
    .addr .loword(SetupFrames_CA+9376)
    .incbin "assets/setup/sprite_scripts.bin", $FF0, $1
    .addr .loword(SetupFrames_CA+9458)
    .incbin "assets/setup/sprite_scripts.bin", $FF3, $1
    .addr .loword(SetupFrames_CA+9540)
    .incbin "assets/setup/sprite_scripts.bin", $FF6, $4
    .addr .loword(SetupFrames_CA+9622)
    .incbin "assets/setup/sprite_scripts.bin", $FFC, $2
    .addr .loword(SetupFrames_CA+9704)
    .incbin "assets/setup/sprite_scripts.bin", $1000, $1
    .addr .loword(SetupFrames_CA+9782)
    .incbin "assets/setup/sprite_scripts.bin", $1003, $1
    .addr .loword(SetupFrames_CA+9864)
    .incbin "assets/setup/sprite_scripts.bin", $1006, $6
    .addr .loword(SetupFrames_CA+9946)
    .incbin "assets/setup/sprite_scripts.bin", $100E, $1
    .addr .loword(SetupFrames_CA+10028)
    .incbin "assets/setup/sprite_scripts.bin", $1011, $1
    .addr .loword(SetupFrames_CA+10110)
    .incbin "assets/setup/sprite_scripts.bin", $1014, $1
    .addr .loword(SetupFrames_CA+10192)
    .incbin "assets/setup/sprite_scripts.bin", $1017, $1
    .addr .loword(SetupFrames_CA+10274)
    .incbin "assets/setup/sprite_scripts.bin", $101A, $1
    .addr .loword(SetupFrames_CA+10356)
    .incbin "assets/setup/sprite_scripts.bin", $101D, $1
    .addr .loword(SetupFrames_CA+10438)
    .incbin "assets/setup/sprite_scripts.bin", $1020, $1
    .addr .loword(SetupFrames_CA+10520)
    .incbin "assets/setup/sprite_scripts.bin", $1023, $9
    .addr .loword(SetupFrames_CA+10602)
    .incbin "assets/setup/sprite_scripts.bin", $102E, $1
    .addr .loword(SetupFrames_CA+10680)
    .incbin "assets/setup/sprite_scripts.bin", $1031, $1
    .addr .loword(SetupFrames_CA+10758)
    .incbin "assets/setup/sprite_scripts.bin", $1034, $1
    .addr .loword(SetupFrames_CA+10836)
    .incbin "assets/setup/sprite_scripts.bin", $1037, $1
    .addr .loword(SetupFrames_CA+10914)
    .incbin "assets/setup/sprite_scripts.bin", $103A, $1
    .addr .loword(SetupFrames_CA+10992)
    .incbin "assets/setup/sprite_scripts.bin", $103D, $1
    .addr .loword(SetupFrames_CA+11070)
    .incbin "assets/setup/sprite_scripts.bin", $1040, $1
    .addr .loword(SetupFrames_CA+11148)
    .incbin "assets/setup/sprite_scripts.bin", $1043, $1
    .addr .loword(SetupFrames_CA+11226)
    .incbin "assets/setup/sprite_scripts.bin", $1046, $1
    .addr .loword(SetupFrames_CA+11240)
    .incbin "assets/setup/sprite_scripts.bin", $1049, $1
    .addr .loword(SetupFrames_CA+11254)
    .incbin "assets/setup/sprite_scripts.bin", $104C, $6
    .addr .loword(SetupFrames_CA+11268)
    .incbin "assets/setup/sprite_scripts.bin", $1054, $1
    .addr .loword(SetupFrames_CA+11344)
    .incbin "assets/setup/sprite_scripts.bin", $1057, $1
    .addr .loword(SetupFrames_CA+11354)
    .incbin "assets/setup/sprite_scripts.bin", $105A, $1
    .addr .loword(SetupFrames_CA+11364)
    .incbin "assets/setup/sprite_scripts.bin", $105D, $1
    .addr .loword(SetupFrames_CA+11378)
    .incbin "assets/setup/sprite_scripts.bin", $1060, $1
    .addr .loword(SetupFrames_CA+11392)
    .incbin "assets/setup/sprite_scripts.bin", $1063, $1
    .addr .loword(SetupFrames_CA+11402)
    .incbin "assets/setup/sprite_scripts.bin", $1066, $1
    .addr .loword(SetupFrames_CA+11412)
    .incbin "assets/setup/sprite_scripts.bin", $1069, $1
    .addr .loword(SetupFrames_CA+11418)
    .incbin "assets/setup/sprite_scripts.bin", $106C, $1
    .addr .loword(SetupFrames_CA+11424)
    .incbin "assets/setup/sprite_scripts.bin", $106F, $1
    .addr .loword(SetupFrames_CA+11430)
    .incbin "assets/setup/sprite_scripts.bin", $1072, $1
    .addr .loword(SetupFrames_CA+11436)
    .incbin "assets/setup/sprite_scripts.bin", $1075, $1
    .addr .loword(SetupFrames_CA+11446)
    .incbin "assets/setup/sprite_scripts.bin", $1078, $1
    .addr .loword(SetupFrames_CA+11456)
    .incbin "assets/setup/sprite_scripts.bin", $107B, $1
    .addr .loword(SetupFrames_CA+11466)
    .incbin "assets/setup/sprite_scripts.bin", $107E, $1
    .addr .loword(SetupFrames_CA+11476)
    .incbin "assets/setup/sprite_scripts.bin", $1081, $1
    .addr .loword(SetupFrames_CA+11482)
    .incbin "assets/setup/sprite_scripts.bin", $1084, $13
    .addr .loword(SetupFrames_CA+8724)
    .incbin "assets/setup/sprite_scripts.bin", $1099, $4
    .addr .loword(SetupFrames_CA+8804)
    .incbin "assets/setup/sprite_scripts.bin", $109F, $4
    .addr .loword(SetupFrames_CA+8724)
    .incbin "assets/setup/sprite_scripts.bin", $10A5, $4
    .addr .loword(SetupFrames_CA+8804)
    .incbin "assets/setup/sprite_scripts.bin", $10AB, $4
    .addr .loword(SetupFrames_CA+8724)
    .incbin "assets/setup/sprite_scripts.bin", $10B1, $4
    .addr .loword(SetupFrames_CA+8804)
    .incbin "assets/setup/sprite_scripts.bin", $10B7, $4
    .addr .loword(SetupFrames_CA+8724)
    .incbin "assets/setup/sprite_scripts.bin", $10BD, $4
    .addr .loword(SetupFrames_CA+8804)
    .incbin "assets/setup/sprite_scripts.bin", $10C3, $2
    .addr .loword(SetupFrames_CA+11488)
    .incbin "assets/setup/sprite_scripts.bin", $10C7, $1
    .addr .loword(SetupFrames_CA+11522)
    .incbin "assets/setup/sprite_scripts.bin", $10CA, $1
    .addr .loword(SetupFrames_CA+11556)
    .incbin "assets/setup/sprite_scripts.bin", $10CD, $1
    .addr .loword(SetupFrames_CA+11590)
    .incbin "assets/setup/sprite_scripts.bin", $10D0, $1
    .addr .loword(SetupFrames_CA+11624)
    .incbin "assets/setup/sprite_scripts.bin", $10D3, $1
    .addr .loword(SetupFrames_CA+11658)
    .incbin "assets/setup/sprite_scripts.bin", $10D6, $1
    .addr .loword(SetupFrames_CA+11692)
    .incbin "assets/setup/sprite_scripts.bin", $10D9, $1
    .addr .loword(SetupFrames_CA+11726)
    .incbin "assets/setup/sprite_scripts.bin", $10DC, $1
    .addr .loword(SetupFrames_CA+11760)
    .incbin "assets/setup/sprite_scripts.bin", $10DF, $1
    .addr .loword(SetupFrames_CA+11794)
    .incbin "assets/setup/sprite_scripts.bin", $10E2, $1
    .addr .loword(SetupFrames_CA+11828)
    .incbin "assets/setup/sprite_scripts.bin", $10E5, $1
    .addr .loword(SetupFrames_CA+11862)
    .incbin "assets/setup/sprite_scripts.bin", $10E8, $1
    .addr .loword(SetupFrames_CA+11896)
    .incbin "assets/setup/sprite_scripts.bin", $10EB, $1
    .addr .loword(SetupFrames_CA+11930)
    .incbin "assets/setup/sprite_scripts.bin", $10EE, $1
    .addr .loword(SetupFrames_CA+11964)
    .incbin "assets/setup/sprite_scripts.bin", $10F1, $1
    .addr .loword(SetupFrames_CA+11998)
    .incbin "assets/setup/sprite_scripts.bin", $10F4, $2
    .addr .loword(SetupFrames_CA+12032)
    .incbin "assets/setup/sprite_scripts.bin", $10F8, $1
    .addr .loword(SetupFrames_CA+12044)
    .incbin "assets/setup/sprite_scripts.bin", $10FB, $1
    .addr .loword(SetupFrames_CA+12060)
    .incbin "assets/setup/sprite_scripts.bin", $10FE, $1
    .addr .loword(SetupFrames_CA+12080)
    .incbin "assets/setup/sprite_scripts.bin", $1101, $1
    .addr .loword(SetupFrames_CA+12104)
    .incbin "assets/setup/sprite_scripts.bin", $1104, $1
    .addr .loword(SetupFrames_CA+12132)
    .incbin "assets/setup/sprite_scripts.bin", $1107, $1
    .addr .loword(SetupFrames_CA+12160)
    .incbin "assets/setup/sprite_scripts.bin", $110A, $1
    .addr .loword(SetupFrames_CA+12184)
    .incbin "assets/setup/sprite_scripts.bin", $110D, $1
    .addr .loword(SetupFrames_CA+12206)
    .incbin "assets/setup/sprite_scripts.bin", $1110, $1
    .addr .loword(SetupFrames_CA+12228)
    .incbin "assets/setup/sprite_scripts.bin", $1113, $5
    .addr .loword(SetupFrames_CA+12250)
    .incbin "assets/setup/sprite_scripts.bin", $111A, $1
    .addr .loword(SetupFrames_CA+12280)
    .incbin "assets/setup/sprite_scripts.bin", $111D, $1
    .addr .loword(SetupFrames_CA+12318)
    .incbin "assets/setup/sprite_scripts.bin", $1120, $1
    .addr .loword(SetupFrames_CA+12364)
    .incbin "assets/setup/sprite_scripts.bin", $1123, $1
    .addr .loword(SetupFrames_CA+12398)
    .incbin "assets/setup/sprite_scripts.bin", $1126, $1
    .addr .loword(SetupFrames_CA+12420)
    .incbin "assets/setup/sprite_scripts.bin", $1129, $1
    .addr .loword(SetupFrames_CA+12442)
    .incbin "assets/setup/sprite_scripts.bin", $112C, $1
    .addr .loword(SetupFrames_CA+12454)
    .incbin "assets/setup/sprite_scripts.bin", $112F, $1
    .addr .loword(SetupFrames_CA+12466)
    .incbin "assets/setup/sprite_scripts.bin", $1132, $1
    .addr .loword(SetupFrames_CA+12478)
    .incbin "assets/setup/sprite_scripts.bin", $1135, $4
    .addr .loword(SetupFrames_C7+10561)
    .incbin "assets/setup/sprite_scripts.bin", $113B, $1
    .addr .loword(SetupFrames_C7+10581)
    .incbin "assets/setup/sprite_scripts.bin", $113E, $1
    .addr .loword(SetupFrames_C7+10601)
    .incbin "assets/setup/sprite_scripts.bin", $1141, $1
    .addr .loword(SetupFrames_C7+10581)
    .incbin "assets/setup/sprite_scripts.bin", $1144, $7
    .addr .loword(SetupFrames_C7+10645)
    .incbin "assets/setup/sprite_scripts.bin", $114D, $4
    .addr .loword(SetupFrames_C7+10669)
    .incbin "assets/setup/sprite_scripts.bin", $1153, $4
    .addr .loword(SetupFrames_C7+10669)
    .incbin "assets/setup/sprite_scripts.bin", $1159, $4
    .addr .loword(SetupFrames_C7+10693)
    .incbin "assets/setup/sprite_scripts.bin", $115F, $4
    .addr .loword(SetupFrames_C7+10693)
    .incbin "assets/setup/sprite_scripts.bin", $1165, $4
    .addr .loword(SetupFrames_C7+10717)
    .incbin "assets/setup/sprite_scripts.bin", $116B, $4
    .addr .loword(SetupFrames_C7+10717)
    .incbin "assets/setup/sprite_scripts.bin", $1171, $4
    .addr .loword(SetupFrames_C7+10741)
    .incbin "assets/setup/sprite_scripts.bin", $1177, $4
    .addr .loword(SetupFrames_C7+10741)
    .incbin "assets/setup/sprite_scripts.bin", $117D, $3
    .addr .loword(SetupFrames_C7+10765)
    .incbin "assets/setup/sprite_scripts.bin", $1182, $1
    .addr .loword(SetupFrames_C7+10789)
    .incbin "assets/setup/sprite_scripts.bin", $1185, $4
    .addr .loword(SetupFrames_C7+10813)
    .incbin "assets/setup/sprite_scripts.bin", $118B, $4
    .addr .loword(SetupFrames_C7+10837)
    .incbin "assets/setup/sprite_scripts.bin", $1191, $4
    .addr .loword(SetupFrames_C7+10861)
    .incbin "assets/setup/sprite_scripts.bin", $1197, $4
    .addr .loword(SetupFrames_C7+10621)
    .incbin "assets/setup/sprite_scripts.bin", $119D, $4
    .addr .loword(SetupFrames_C7+10885)
    .incbin "assets/setup/sprite_scripts.bin", $11A3, $4
    .addr .loword(SetupFrames_C7+10903)
    .incbin "assets/setup/sprite_scripts.bin", $11A9, $3
    .addr .loword(SetupFrames_C7+10903)
    .incbin "assets/setup/sprite_scripts.bin", $11AE, $1
    .addr .loword(SetupFrames_C7+10929)
    .incbin "assets/setup/sprite_scripts.bin", $11B1, $6
    .addr .loword(SetupFrames_C7+10929)
    .incbin "assets/setup/sprite_scripts.bin", $11B9, $1
    .addr .loword(SetupFrames_C7+10903)
    .incbin "assets/setup/sprite_scripts.bin", $11BC, $3
    .addr .loword(SetupFrames_C7+10947)
    .incbin "assets/setup/sprite_scripts.bin", $11C1, $3
    .addr .loword(SetupFrames_C7+10947)
    .incbin "assets/setup/sprite_scripts.bin", $11C6, $1
    .addr .loword(SetupFrames_C7+10953)
    .incbin "assets/setup/sprite_scripts.bin", $11C9, $1
    .addr .loword(SetupFrames_C7+10959)
    .incbin "assets/setup/sprite_scripts.bin", $11CC, $1
    .addr .loword(SetupFrames_C7+10965)
    .incbin "assets/setup/sprite_scripts.bin", $11CF, $3
    .addr .loword(SetupFrames_C7+10965)
    .incbin "assets/setup/sprite_scripts.bin", $11D4, $1
    .addr .loword(SetupFrames_C7+10959)
    .incbin "assets/setup/sprite_scripts.bin", $11D7, $1
    .addr .loword(SetupFrames_C7+10953)
    .incbin "assets/setup/sprite_scripts.bin", $11DA, $1
    .addr .loword(SetupFrames_C7+10947)
    .incbin "assets/setup/sprite_scripts.bin", $11DD, $3
    .addr .loword(SetupFrames_C7+10971)
    .incbin "assets/setup/sprite_scripts.bin", $11E2, $3
    .addr .loword(SetupFrames_C7+10993)
    .incbin "assets/setup/sprite_scripts.bin", $11E7, $1
    .addr .loword(SetupFrames_C7+11011)
    .incbin "assets/setup/sprite_scripts.bin", $11EA, $3
    .addr .loword(SetupFrames_C7+10993)
    .incbin "assets/setup/sprite_scripts.bin", $11EF, $1
    .addr .loword(SetupFrames_C7+10971)
    .incbin "assets/setup/sprite_scripts.bin", $11F2, $3
    .addr .loword(SetupFrames_C7+11011)
    .incbin "assets/setup/sprite_scripts.bin", $11F7, $3
    .addr .loword(SetupFrames_C7+10971)
    .incbin "assets/setup/sprite_scripts.bin", $11FC, $1
    .addr .loword(SetupFrames_C7+11027)
    .incbin "assets/setup/sprite_scripts.bin", $11FF, $1
    .addr .loword(SetupFrames_C7+11047)
    .incbin "assets/setup/sprite_scripts.bin", $1202, $3
    .addr .loword(SetupFrames_C7+11047)
    .incbin "assets/setup/sprite_scripts.bin", $1207, $1
    .addr .loword(SetupFrames_C7+11027)
    .incbin "assets/setup/sprite_scripts.bin", $120A, $1
    .addr .loword(SetupFrames_C7+10971)
    .incbin "assets/setup/sprite_scripts.bin", $120D, $6
    .addr .loword(SetupFrames_C7+11067)
    .incbin "assets/setup/sprite_scripts.bin", $1215, $4
    .addr .loword(SetupFrames_C7+11073)
    .incbin "assets/setup/sprite_scripts.bin", $121B, $4
    .addr .loword(SetupFrames_C7+11083)
    .incbin "assets/setup/sprite_scripts.bin", $1221, $4
    .addr .loword(SetupFrames_C7+11097)
    .incbin "assets/setup/sprite_scripts.bin", $1227, $4
    .addr .loword(SetupFrames_C7+11115)
    .incbin "assets/setup/sprite_scripts.bin", $122D, $1
    .addr .loword(SetupFrames_C7+11115)
    .incbin "assets/setup/sprite_scripts.bin", $1230, $3
    .addr .loword(SetupFrames_C7+11137)
    .incbin "assets/setup/sprite_scripts.bin", $1235, $2
    .addr .loword(SetupFrames_C7+11137)
    .incbin "assets/setup/sprite_scripts.bin", $1239, $2
    .addr .loword(SetupFrames_C7+11151)
    .incbin "assets/setup/sprite_scripts.bin", $123D, $2
    .addr .loword(SetupFrames_C7+11151)
    .incbin "assets/setup/sprite_scripts.bin", $1241, $2
    .addr .loword(SetupFrames_C7+11165)
    .incbin "assets/setup/sprite_scripts.bin", $1245, $2
    .addr .loword(SetupFrames_C7+11165)
    .incbin "assets/setup/sprite_scripts.bin", $1249, $1
    .addr .loword(SetupFrames_C7+11151)
    .incbin "assets/setup/sprite_scripts.bin", $124C, $2
    .addr .loword(SetupFrames_C7+11151)
    .incbin "assets/setup/sprite_scripts.bin", $1250, $2
    .addr .loword(SetupFrames_C7+11137)
    .incbin "assets/setup/sprite_scripts.bin", $1254, $2
    .addr .loword(SetupFrames_C7+11137)
    .incbin "assets/setup/sprite_scripts.bin", $1258, $1
    .addr .loword(SetupFrames_C7+11179)
    .incbin "assets/setup/sprite_scripts.bin", $125B, $2
    .addr .loword(SetupFrames_C7+11179)
    .incbin "assets/setup/sprite_scripts.bin", $125F, $2
    .addr .loword(SetupFrames_C7+11193)
    .incbin "assets/setup/sprite_scripts.bin", $1263, $2
    .addr .loword(SetupFrames_C7+11193)
    .incbin "assets/setup/sprite_scripts.bin", $1267, $1
    .addr .loword(SetupFrames_C7+11179)
    .incbin "assets/setup/sprite_scripts.bin", $126A, $2
    .addr .loword(SetupFrames_C7+11179)
    .incbin "assets/setup/sprite_scripts.bin", $126E, $4
    .addr .loword(SetupFrames_C7+11207)
    .incbin "assets/setup/sprite_scripts.bin", $1274, $6
    .addr .loword(SetupFrames_C7+11225)
    .incbin "assets/setup/sprite_scripts.bin", $127C, $1
    .addr .loword(SetupFrames_C7+11251)
    .incbin "assets/setup/sprite_scripts.bin", $127F, $1
    .addr .loword(SetupFrames_C7+11277)
    .incbin "assets/setup/sprite_scripts.bin", $1282, $1
    .addr .loword(SetupFrames_C7+11307)
    .incbin "assets/setup/sprite_scripts.bin", $1285, $1
    .addr .loword(SetupFrames_C7+11345)
    .incbin "assets/setup/sprite_scripts.bin", $1288, $1
    .addr .loword(SetupFrames_C7+11375)
    .incbin "assets/setup/sprite_scripts.bin", $128B, $1
    .addr .loword(SetupFrames_C7+11397)
    .incbin "assets/setup/sprite_scripts.bin", $128E, $3
    .addr .loword(SetupFrames_C7+11415)
    .incbin "assets/setup/sprite_scripts.bin", $1293, $4
    .addr .loword(SetupFrames_C7+11415)
    .incbin "assets/setup/sprite_scripts.bin", $1299, $4
    .addr .loword(SetupFrames_C7+11433)
    .incbin "assets/setup/sprite_scripts.bin", $129F, $4
    .addr .loword(SetupFrames_C7+11451)
    .incbin "assets/setup/sprite_scripts.bin", $12A5, $4
    .addr .loword(SetupFrames_C7+10993)
    .incbin "assets/setup/sprite_scripts.bin", $12AB, $3
    .addr .loword(SetupFrames_C7+10929)
    .incbin "assets/setup/sprite_scripts.bin", $12B0, $3
    .addr .loword(SetupFrames_C7+10993)
    .incbin "assets/setup/sprite_scripts.bin", $12B5, $1
    .addr .loword(SetupFrames_C7+10971)
    .incbin "assets/setup/sprite_scripts.bin", $12B8, $1
    .addr .loword(SetupFrames_C7+10993)
    .incbin "assets/setup/sprite_scripts.bin", $12BB, $1
    .addr .loword(SetupFrames_C7+11011)
    .incbin "assets/setup/sprite_scripts.bin", $12BE, $3
    .addr .loword(SetupFrames_C7+11469)
    .incbin "assets/setup/sprite_scripts.bin", $12C3, $4
    .addr .loword(SetupFrames_C7+11481)
    .incbin "assets/setup/sprite_scripts.bin", $12C9, $4
    .addr .loword(SetupFrames_C7+11493)
    .incbin "assets/setup/sprite_scripts.bin", $12CF, $4
    .addr .loword(SetupFrames_C7+11505)
    .incbin "assets/setup/sprite_scripts.bin", $12D5, $3
    .addr .loword(SetupFrames_C7+12773)
    .incbin "assets/setup/sprite_scripts.bin", $12DA, $1
    .addr .loword(SetupFrames_C7+12789)
    .incbin "assets/setup/sprite_scripts.bin", $12DD, $1
    .addr .loword(SetupFrames_C7+12773)
    .incbin "assets/setup/sprite_scripts.bin", $12E0, $3
    .addr .loword(SetupFrames_C7+12805)
    .incbin "assets/setup/sprite_scripts.bin", $12E5, $1
    .addr .loword(SetupFrames_C7+12825)
    .incbin "assets/setup/sprite_scripts.bin", $12E8, $1
    .addr .loword(SetupFrames_C7+12845)
    .incbin "assets/setup/sprite_scripts.bin", $12EB, $1
    .addr .loword(SetupFrames_C7+12825)
    .incbin "assets/setup/sprite_scripts.bin", $12EE, $1
    .addr .loword(SetupFrames_C7+12845)
    .incbin "assets/setup/sprite_scripts.bin", $12F1, $1
    .addr .loword(SetupFrames_C7+12805)
    .incbin "assets/setup/sprite_scripts.bin", $12F4, $4
    .addr .loword(SetupFrames_C7+12865)
    .incbin "assets/setup/sprite_scripts.bin", $12FA, $1
    .addr .loword(SetupFrames_C7+12881)
    .incbin "assets/setup/sprite_scripts.bin", $12FD, $1
    .addr .loword(SetupFrames_C7+12865)
    .incbin "assets/setup/sprite_scripts.bin", $1300, $3
    .addr .loword(SetupFrames_C7+12897)
    .incbin "assets/setup/sprite_scripts.bin", $1305, $1
    .addr .loword(SetupFrames_C7+12917)
    .incbin "assets/setup/sprite_scripts.bin", $1308, $1
    .addr .loword(SetupFrames_C7+12937)
    .incbin "assets/setup/sprite_scripts.bin", $130B, $1
    .addr .loword(SetupFrames_C7+12917)
    .incbin "assets/setup/sprite_scripts.bin", $130E, $1
    .addr .loword(SetupFrames_C7+12937)
    .incbin "assets/setup/sprite_scripts.bin", $1311, $1
    .addr .loword(SetupFrames_C7+12897)
    .incbin "assets/setup/sprite_scripts.bin", $1314, $4
    .addr .loword(SetupFrames_C7+12993)
    .incbin "assets/setup/sprite_scripts.bin", $131A, $3
    .addr .loword(SetupFrames_C7+13007)
    .incbin "assets/setup/sprite_scripts.bin", $131F, $3
    .addr .loword(SetupFrames_C7+12987)
    .incbin "assets/setup/sprite_scripts.bin", $1324, $1
    .addr .loword(SetupFrames_C7+12957)
    .incbin "assets/setup/sprite_scripts.bin", $1327, $6
    .addr .loword(SetupFrames_C7+12957)
    .incbin "assets/setup/sprite_scripts.bin", $132F, $4
    .addr .loword(SetupFrames_C7+12963)
    .incbin "assets/setup/sprite_scripts.bin", $1335, $4
    .addr .loword(SetupFrames_C7+12969)
    .incbin "assets/setup/sprite_scripts.bin", $133B, $4
    .addr .loword(SetupFrames_C7+12975)
    .incbin "assets/setup/sprite_scripts.bin", $1341, $4
    .addr .loword(SetupFrames_C7+12981)
    .incbin "assets/setup/sprite_scripts.bin", $1347, $7
    .addr .loword(SetupFrames_C7+13021)
    .incbin "assets/setup/sprite_scripts.bin", $1350, $6
    .addr .loword(SetupFrames_C7+13055)
    .incbin "assets/setup/sprite_scripts.bin", $1358, $6
    .addr .loword(SetupFrames_C7+13085)
    .incbin "assets/setup/sprite_scripts.bin", $1360, $6
    .addr .loword(SetupFrames_C7+13119)
    .incbin "assets/setup/sprite_scripts.bin", $1368, $6
    .addr .loword(SetupFrames_C7+13021)
    .incbin "assets/setup/sprite_scripts.bin", $1370, $1
    .addr .loword(SetupFrames_C7+13149)
    .incbin "assets/setup/sprite_scripts.bin", $1373, $4
    .addr .loword(SetupFrames_C7+13481)
    .incbin "assets/setup/sprite_scripts.bin", $1379, $1
    .addr .loword(SetupFrames_C7+13511)
    .incbin "assets/setup/sprite_scripts.bin", $137C, $1
    .addr .loword(SetupFrames_C7+13541)
    .incbin "assets/setup/sprite_scripts.bin", $137F, $1
    .addr .loword(SetupFrames_C7+13571)
    .incbin "assets/setup/sprite_scripts.bin", $1382, $3
    .addr .loword(SetupFrames_C7+13481)
    .incbin "assets/setup/sprite_scripts.bin", $1387, $1
    .addr .loword(SetupFrames_C7+13511)
    .incbin "assets/setup/sprite_scripts.bin", $138A, $1
    .addr .loword(SetupFrames_C7+13541)
    .incbin "assets/setup/sprite_scripts.bin", $138D, $1
    .addr .loword(SetupFrames_C7+13571)
    .incbin "assets/setup/sprite_scripts.bin", $1390, $1
    .addr .loword(SetupFrames_C7+13541)
    .incbin "assets/setup/sprite_scripts.bin", $1393, $1
    .addr .loword(SetupFrames_C7+13511)
    .incbin "assets/setup/sprite_scripts.bin", $1396, $4
    .addr .loword(SetupFrames_C7+13481)
    .incbin "assets/setup/sprite_scripts.bin", $139C, $7
    .addr .loword(SetupFrames_C7+13021)
    .incbin "assets/setup/sprite_scripts.bin", $13A5, $4
    .addr .loword(SetupFrames_C7+13021)
    .incbin "assets/setup/sprite_scripts.bin", $13AB, $4
    .addr .loword(SetupFrames_C7+13021)
    .incbin "assets/setup/sprite_scripts.bin", $13B1, $4
    .addr .loword(SetupFrames_C7+13021)
    .incbin "assets/setup/sprite_scripts.bin", $13B7, $6
    .addr .loword(SetupFrames_C7+13021)
    .incbin "assets/setup/sprite_scripts.bin", $13BF, $4
    .addr .loword(SetupFrames_C7+13021)
    .incbin "assets/setup/sprite_scripts.bin", $13C5, $4
    .addr .loword(SetupFrames_C7+13021)
    .incbin "assets/setup/sprite_scripts.bin", $13CB, $4
    .addr .loword(SetupFrames_C7+13021)
    .incbin "assets/setup/sprite_scripts.bin", $13D1, $4
    .addr .loword(SetupFrames_C7+13021)
    .incbin "assets/setup/sprite_scripts.bin", $13D7, $4
    .addr .loword(SetupFrames_C7+13021)
    .incbin "assets/setup/sprite_scripts.bin", $13DD, $4
    .addr .loword(SetupFrames_C7+13481)
    .incbin "assets/setup/sprite_scripts.bin", $13E3, $3
    .addr .loword(SetupFrames_C7+13511)
    .incbin "assets/setup/sprite_scripts.bin", $13E8, $3
    .addr .loword(SetupFrames_C7+13541)
    .incbin "assets/setup/sprite_scripts.bin", $13ED, $3
    .addr .loword(SetupFrames_C7+13571)
    .incbin "assets/setup/sprite_scripts.bin", $13F2, $3
    .addr .loword(SetupFrames_C7+13395)
    .incbin "assets/setup/sprite_scripts.bin", $13F7, $1
    .addr .loword(SetupFrames_C7+13309)
    .incbin "assets/setup/sprite_scripts.bin", $13FA, $1
    .addr .loword(SetupFrames_C7+13227)
    .incbin "assets/setup/sprite_scripts.bin", $13FD, $1
    .addr .loword(SetupFrames_C7+13309)
    .incbin "assets/setup/sprite_scripts.bin", $1400, $2
    .addr .loword(SetupFrames_CA+12502)
    .incbin "assets/setup/sprite_scripts.bin", $1404, $1
    .addr .loword(SetupFrames_CA+12532)
    .incbin "assets/setup/sprite_scripts.bin", $1407, $1
    .addr .loword(SetupFrames_CA+12562)
    .incbin "assets/setup/sprite_scripts.bin", $140A, $1
    .addr .loword(SetupFrames_CA+12592)
    .incbin "assets/setup/sprite_scripts.bin", $140D, $1
    .addr .loword(SetupFrames_CA+12622)
    .incbin "assets/setup/sprite_scripts.bin", $1410, $1
    .addr .loword(SetupFrames_CA+12592)
    .incbin "assets/setup/sprite_scripts.bin", $1413, $1
    .addr .loword(SetupFrames_CA+12562)
    .incbin "assets/setup/sprite_scripts.bin", $1416, $1
    .addr .loword(SetupFrames_CA+12532)
    .incbin "assets/setup/sprite_scripts.bin", $1419, $2
    .addr .loword(SetupFrames_CA+12652)
    .incbin "assets/setup/sprite_scripts.bin", $141D, $1
    .addr .loword(SetupFrames_CA+12680)
    .incbin "assets/setup/sprite_scripts.bin", $1420, $1
    .addr .loword(SetupFrames_CA+12708)
    .incbin "assets/setup/sprite_scripts.bin", $1423, $2
    .addr .loword(SetupFrames_CA+12680)
    .incbin "assets/setup/sprite_scripts.bin", $1427, $1
    .addr .loword(SetupFrames_CA+12652)
    .incbin "assets/setup/sprite_scripts.bin", $142A, $1
    .addr .loword(SetupFrames_CA+12740)
    .incbin "assets/setup/sprite_scripts.bin", $142D, $1
    .addr .loword(SetupFrames_CA+12768)
    .incbin "assets/setup/sprite_scripts.bin", $1430, $1
    .addr .loword(SetupFrames_CA+12740)
    .incbin "assets/setup/sprite_scripts.bin", $1433, $1
    .addr .loword(SetupFrames_CA+12768)
    .incbin "assets/setup/sprite_scripts.bin", $1436, $1
    .addr .loword(SetupFrames_CA+12740)
    .incbin "assets/setup/sprite_scripts.bin", $1439, $1
    .addr .loword(SetupFrames_CA+12768)
    .incbin "assets/setup/sprite_scripts.bin", $143C, $1
    .addr .loword(SetupFrames_CA+12796)
    .incbin "assets/setup/sprite_scripts.bin", $143F, $1
    .addr .loword(SetupFrames_CA+12824)
    .incbin "assets/setup/sprite_scripts.bin", $1442, $1
    .addr .loword(SetupFrames_CA+12852)
    .incbin "assets/setup/sprite_scripts.bin", $1445, $1
    .addr .loword(SetupFrames_CA+12880)
    .incbin "assets/setup/sprite_scripts.bin", $1448, $1
    .addr .loword(SetupFrames_CA+12908)
    .incbin "assets/setup/sprite_scripts.bin", $144B, $1
    .addr .loword(SetupFrames_CA+12936)
    .incbin "assets/setup/sprite_scripts.bin", $144E, $1
    .addr .loword(SetupFrames_CA+12964)
    .incbin "assets/setup/sprite_scripts.bin", $1451, $1
    .addr .loword(SetupFrames_CA+12992)
    .incbin "assets/setup/sprite_scripts.bin", $1454, $1
    .addr .loword(SetupFrames_CA+13020)
    .incbin "assets/setup/sprite_scripts.bin", $1457, $1
    .addr .loword(SetupFrames_CA+13048)
    .incbin "assets/setup/sprite_scripts.bin", $145A, $1
    .addr .loword(SetupFrames_CA+13080)
    .incbin "assets/setup/sprite_scripts.bin", $145D, $1
    .addr .loword(SetupFrames_CA+13112)
    .incbin "assets/setup/sprite_scripts.bin", $1460, $1
    .addr .loword(SetupFrames_CA+13144)
    .incbin "assets/setup/sprite_scripts.bin", $1463, $1
    .addr .loword(SetupFrames_CA+13176)
    .incbin "assets/setup/sprite_scripts.bin", $1466, $1
    .addr .loword(SetupFrames_CA+13208)
    .incbin "assets/setup/sprite_scripts.bin", $1469, $1
    .addr .loword(SetupFrames_CA+13240)
    .incbin "assets/setup/sprite_scripts.bin", $146C, $1
    .addr .loword(SetupFrames_CA+13272)
    .incbin "assets/setup/sprite_scripts.bin", $146F, $1
    .addr .loword(SetupFrames_CA+13304)
    .incbin "assets/setup/sprite_scripts.bin", $1472, $1
    .addr .loword(SetupFrames_CA+13336)
    .incbin "assets/setup/sprite_scripts.bin", $1475, $1
    .addr .loword(SetupFrames_CA+13368)
    .incbin "assets/setup/sprite_scripts.bin", $1478, $1
    .addr .loword(SetupFrames_CA+13400)
    .incbin "assets/setup/sprite_scripts.bin", $147B, $1
    .addr .loword(SetupFrames_CA+13432)
    .incbin "assets/setup/sprite_scripts.bin", $147E, $1
    .addr .loword(SetupFrames_CA+13464)
    .incbin "assets/setup/sprite_scripts.bin", $1481, $1
    .addr .loword(SetupFrames_CA+13496)
    .incbin "assets/setup/sprite_scripts.bin", $1484, $2
    .addr .loword(SetupFrames_CA+13528)
    .incbin "assets/setup/sprite_scripts.bin", $1488, $1
    .addr .loword(SetupFrames_CA+13562)
    .incbin "assets/setup/sprite_scripts.bin", $148B, $1
    .addr .loword(SetupFrames_CA+13596)
    .incbin "assets/setup/sprite_scripts.bin", $148E, $1
    .addr .loword(SetupFrames_CA+13630)
    .incbin "assets/setup/sprite_scripts.bin", $1491, $1
    .addr .loword(SetupFrames_CA+13664)
    .incbin "assets/setup/sprite_scripts.bin", $1494, $1
    .addr .loword(SetupFrames_CA+13698)
    .incbin "assets/setup/sprite_scripts.bin", $1497, $1
    .addr .loword(SetupFrames_CA+13664)
    .incbin "assets/setup/sprite_scripts.bin", $149A, $1
    .addr .loword(SetupFrames_CA+13630)
    .incbin "assets/setup/sprite_scripts.bin", $149D, $1
    .addr .loword(SetupFrames_CA+13596)
    .incbin "assets/setup/sprite_scripts.bin", $14A0, $1
    .addr .loword(SetupFrames_CA+13562)
    .incbin "assets/setup/sprite_scripts.bin", $14A3, $1
    .addr .loword(SetupFrames_CA+13528)
    .incbin "assets/setup/sprite_scripts.bin", $14A6, $1
    .addr .loword(SetupFrames_CA+13732)
    .incbin "assets/setup/sprite_scripts.bin", $14A9, $1
    .addr .loword(SetupFrames_CA+13750)
    .incbin "assets/setup/sprite_scripts.bin", $14AC, $1
    .addr .loword(SetupFrames_CA+13768)
    .incbin "assets/setup/sprite_scripts.bin", $14AF, $1
    .addr .loword(SetupFrames_CA+13786)
    .incbin "assets/setup/sprite_scripts.bin", $14B2, $2
    .addr .loword(SetupFrames_CA+13732)
    .incbin "assets/setup/sprite_scripts.bin", $14B6, $1
    .addr .loword(SetupFrames_CA+13768)
    .incbin "assets/setup/sprite_scripts.bin", $14B9, $7
    .addr .loword(SetupFrames_DB+178)
    .incbin "assets/setup/sprite_scripts.bin", $14C2, $1
    .addr .loword(SetupFrames_DB+192)
    .incbin "assets/setup/sprite_scripts.bin", $14C5, $1
    .addr .loword(SetupFrames_DB+206)
    .incbin "assets/setup/sprite_scripts.bin", $14C8, $1
    .addr .loword(SetupFrames_DB+232)
    .incbin "assets/setup/sprite_scripts.bin", $14CB, $1
    .addr .loword(SetupFrames_DB+258)
    .incbin "assets/setup/sprite_scripts.bin", $14CE, $1
    .addr .loword(SetupFrames_DB+284)
    .incbin "assets/setup/sprite_scripts.bin", $14D1, $1
    .addr .loword(SetupFrames_DB+310)
    .incbin "assets/setup/sprite_scripts.bin", $14D4, $1
    .addr .loword(SetupFrames_DB+336)
    .incbin "assets/setup/sprite_scripts.bin", $14D7, $2
    .addr .loword(SetupFrames_CA+13896)
    .incbin "assets/setup/sprite_scripts.bin", $14DB, $1
    .addr .loword(SetupFrames_CA+13902)
    .incbin "assets/setup/sprite_scripts.bin", $14DE, $1
    .addr .loword(SetupFrames_CA+13908)
    .incbin "assets/setup/sprite_scripts.bin", $14E1, $1
    .addr .loword(SetupFrames_CA+13914)
    .incbin "assets/setup/sprite_scripts.bin", $14E4, $2
    .addr .loword(SetupFrames_CA+13920)
    .incbin "assets/setup/sprite_scripts.bin", $14E8, $1
    .addr .loword(SetupFrames_CA+13926)
    .incbin "assets/setup/sprite_scripts.bin", $14EB, $1
    .addr .loword(SetupFrames_CA+13944)
    .incbin "assets/setup/sprite_scripts.bin", $14EE, $1
    .addr .loword(SetupFrames_CA+13962)
    .incbin "assets/setup/sprite_scripts.bin", $14F1, $1
    .addr .loword(SetupFrames_CA+13968)
    .incbin "assets/setup/sprite_scripts.bin", $14F4, $1
    .addr .loword(SetupFrames_CA+13986)
    .incbin "assets/setup/sprite_scripts.bin", $14F7, $1
    .addr .loword(SetupFrames_CA+14004)
    .incbin "assets/setup/sprite_scripts.bin", $14FA, $1
    .addr .loword(SetupFrames_CA+14022)
    .incbin "assets/setup/sprite_scripts.bin", $14FD, $2
    .addr .loword(SetupFrames_CA+14032)
    .incbin "assets/setup/sprite_scripts.bin", $1501, $1
    .addr .loword(SetupFrames_CA+14038)
    .incbin "assets/setup/sprite_scripts.bin", $1504, $1
    .addr .loword(SetupFrames_CA+14044)
    .incbin "assets/setup/sprite_scripts.bin", $1507, $1
    .addr .loword(SetupFrames_CA+14050)
    .incbin "assets/setup/sprite_scripts.bin", $150A, $2
    .addr .loword(SetupFrames_CA+14056)
    .incbin "assets/setup/sprite_scripts.bin", $150E, $1
    .addr .loword(SetupFrames_CA+14062)
    .incbin "assets/setup/sprite_scripts.bin", $1511, $1
    .addr .loword(SetupFrames_CA+14084)
    .incbin "assets/setup/sprite_scripts.bin", $1514, $1
    .addr .loword(SetupFrames_CA+14102)
    .incbin "assets/setup/sprite_scripts.bin", $1517, $1
    .addr .loword(SetupFrames_CA+14136)
    .incbin "assets/setup/sprite_scripts.bin", $151A, $1
    .addr .loword(SetupFrames_CA+14154)
    .incbin "assets/setup/sprite_scripts.bin", $151D, $1
    .addr .loword(SetupFrames_CA+14160)
    .incbin "assets/setup/sprite_scripts.bin", $1520, $1
    .addr .loword(SetupFrames_CA+14170)
    .incbin "assets/setup/sprite_scripts.bin", $1523, $1
    .addr .loword(SetupFrames_CA+14184)
    .incbin "assets/setup/sprite_scripts.bin", $1526, $1
    .addr .loword(SetupFrames_CA+14202)
    .incbin "assets/setup/sprite_scripts.bin", $1529, $1
    .addr .loword(SetupFrames_CA+14224)
    .incbin "assets/setup/sprite_scripts.bin", $152C, $1
    .addr .loword(SetupFrames_CA+14224)
    .incbin "assets/setup/sprite_scripts.bin", $152F, $1
    .addr .loword(SetupFrames_CA+14250)
    .incbin "assets/setup/sprite_scripts.bin", $1532, $1
    .addr .loword(SetupFrames_CA+14256)
    .incbin "assets/setup/sprite_scripts.bin", $1535, $1
    .addr .loword(SetupFrames_CA+14262)
    .incbin "assets/setup/sprite_scripts.bin", $1538, $1
    .addr .loword(SetupFrames_CA+14268)
    .incbin "assets/setup/sprite_scripts.bin", $153B, $1
    .addr .loword(SetupFrames_CA+14290)
    .incbin "assets/setup/sprite_scripts.bin", $153E, $1
    .addr .loword(SetupFrames_CA+14312)
    .incbin "assets/setup/sprite_scripts.bin", $1541, $1
    .addr .loword(SetupFrames_CA+14330)
    .incbin "assets/setup/sprite_scripts.bin", $1544, $1
    .addr .loword(SetupFrames_CA+14348)
    .incbin "assets/setup/sprite_scripts.bin", $1547, $1
    .addr .loword(SetupFrames_CA+14382)
    .incbin "assets/setup/sprite_scripts.bin", $154A, $1
    .addr .loword(SetupFrames_CA+14400)
    .incbin "assets/setup/sprite_scripts.bin", $154D, $1
    .addr .loword(SetupFrames_CA+14418)
    .incbin "assets/setup/sprite_scripts.bin", $1550, $1
    .addr .loword(SetupFrames_CA+14436)
    .incbin "assets/setup/sprite_scripts.bin", $1553, $4
    .addr .loword(SetupFrames_CA+14454)
    .incbin "assets/setup/sprite_scripts.bin", $1559, $1
    .addr .loword(SetupFrames_CA+14460)
    .incbin "assets/setup/sprite_scripts.bin", $155C, $1
    .addr .loword(SetupFrames_CA+14478)
    .incbin "assets/setup/sprite_scripts.bin", $155F, $4
    .addr .loword(SetupFrames_CA+14500)
    .incbin "assets/setup/sprite_scripts.bin", $1565, $1
    .addr .loword(SetupFrames_CA+14534)
    .incbin "assets/setup/sprite_scripts.bin", $1568, $1
    .addr .loword(SetupFrames_CA+14568)
    .incbin "assets/setup/sprite_scripts.bin", $156B, $4
    .addr .loword(SetupFrames_CA+14590)
    .incbin "assets/setup/sprite_scripts.bin", $1571, $1
    .addr .loword(SetupFrames_CA+14624)
    .incbin "assets/setup/sprite_scripts.bin", $1574, $1
    .addr .loword(SetupFrames_CA+14642)
    .incbin "assets/setup/sprite_scripts.bin", $1577, $1
    .addr .loword(SetupFrames_CA+14660)
    .incbin "assets/setup/sprite_scripts.bin", $157A, $1
    .addr .loword(SetupFrames_CA+14678)
    .incbin "assets/setup/sprite_scripts.bin", $157D, $1
    .addr .loword(SetupFrames_CA+14684)
    .incbin "assets/setup/sprite_scripts.bin", $1580, $1
    .addr .loword(SetupFrames_CA+14702)
    .incbin "assets/setup/sprite_scripts.bin", $1583, $1
    .addr .loword(SetupFrames_CA+14724)
    .incbin "assets/setup/sprite_scripts.bin", $1586, $1
    .addr .loword(SetupFrames_CA+14742)
    .incbin "assets/setup/sprite_scripts.bin", $1589, $1
    .addr .loword(SetupFrames_CA+14764)
    .incbin "assets/setup/sprite_scripts.bin", $158C, $1
    .addr .loword(SetupFrames_CA+14802)
    .incbin "assets/setup/sprite_scripts.bin", $158F, $1
    .addr .loword(SetupFrames_CA+14824)
    .incbin "assets/setup/sprite_scripts.bin", $1592, $1
    .addr .loword(SetupFrames_CA+14842)
    .incbin "assets/setup/sprite_scripts.bin", $1595, $1
    .addr .loword(SetupFrames_CA+14860)
    .incbin "assets/setup/sprite_scripts.bin", $1598, $1
    .addr .loword(SetupFrames_CA+14882)
    .incbin "assets/setup/sprite_scripts.bin", $159B, $1
    .addr .loword(SetupFrames_CA+14892)
    .incbin "assets/setup/sprite_scripts.bin", $159E, $4
    .addr .loword(SetupFrames_CA+14898)
    .incbin "assets/setup/sprite_scripts.bin", $15A4, $5
    .addr .loword(SetupFrames_CA+14892)
    .incbin "assets/setup/sprite_scripts.bin", $15AB, $2
    .addr .loword(SetupFrames_CA+14908)
    .incbin "assets/setup/sprite_scripts.bin", $15AF, $1
    .addr .loword(SetupFrames_CA+14918)
    .incbin "assets/setup/sprite_scripts.bin", $15B2, $4
    .addr .loword(SetupFrames_CA+14924)
    .incbin "assets/setup/sprite_scripts.bin", $15B8, $5
    .addr .loword(SetupFrames_CA+14918)
    .incbin "assets/setup/sprite_scripts.bin", $15BF, $2
    .addr .loword(SetupFrames_CA+14934)
    .incbin "assets/setup/sprite_scripts.bin", $15C3, $1
    .addr .loword(SetupFrames_CA+14944)
    .incbin "assets/setup/sprite_scripts.bin", $15C6, $4
    .addr .loword(SetupFrames_CA+14950)
    .incbin "assets/setup/sprite_scripts.bin", $15CC, $5
    .addr .loword(SetupFrames_CA+14944)
    .incbin "assets/setup/sprite_scripts.bin", $15D3, $2
    .addr .loword(SetupFrames_CA+14960)
    .incbin "assets/setup/sprite_scripts.bin", $15D7, $1
    .addr .loword(SetupFrames_CA+14986)
    .incbin "assets/setup/sprite_scripts.bin", $15DA, $1
    .addr .loword(SetupFrames_CA+14992)
    .incbin "assets/setup/sprite_scripts.bin", $15DD, $1
    .addr .loword(SetupFrames_CA+14998)
    .incbin "assets/setup/sprite_scripts.bin", $15E0, $1
    .addr .loword(SetupFrames_CA+15004)
    .incbin "assets/setup/sprite_scripts.bin", $15E3, $1
    .addr .loword(SetupFrames_CA+15010)
    .incbin "assets/setup/sprite_scripts.bin", $15E6, $1
    .addr .loword(SetupFrames_CA+15028)
    .incbin "assets/setup/sprite_scripts.bin", $15E9, $1
    .addr .loword(SetupFrames_CA+15046)
    .incbin "assets/setup/sprite_scripts.bin", $15EC, $1
    .addr .loword(SetupFrames_CA+15064)
    .incbin "assets/setup/sprite_scripts.bin", $15EF, $1
    .addr .loword(SetupFrames_CA+15082)
    .incbin "assets/setup/sprite_scripts.bin", $15F2, $1
    .addr .loword(SetupFrames_CA+15100)
    .incbin "assets/setup/sprite_scripts.bin", $15F5, $1
    .addr .loword(SetupFrames_CA+15106)
    .incbin "assets/setup/sprite_scripts.bin", $15F8, $1
    .addr .loword(SetupFrames_CA+15112)
    .incbin "assets/setup/sprite_scripts.bin", $15FB, $1
    .addr .loword(SetupFrames_CA+15134)
    .incbin "assets/setup/sprite_scripts.bin", $15FE, $1
    .addr .loword(SetupFrames_CA+15156)
    .incbin "assets/setup/sprite_scripts.bin", $1601, $1
    .addr .loword(SetupFrames_CA+15194)
    .incbin "assets/setup/sprite_scripts.bin", $1604, $1
    .addr .loword(SetupFrames_CA+15228)
    .incbin "assets/setup/sprite_scripts.bin", $1607, $1
    .addr .loword(SetupFrames_CA+15262)
    .incbin "assets/setup/sprite_scripts.bin", $160A, $1
    .addr .loword(SetupFrames_CA+15296)
    .incbin "assets/setup/sprite_scripts.bin", $160D, $1
    .addr .loword(SetupFrames_CA+15330)
    .incbin "assets/setup/sprite_scripts.bin", $1610, $1
    .addr .loword(SetupFrames_CA+15348)
    .incbin "assets/setup/sprite_scripts.bin", $1613, $1
    .addr .loword(SetupFrames_CA+15366)
    .incbin "assets/setup/sprite_scripts.bin", $1616, $1
    .addr .loword(SetupFrames_CA+15372)
    .incbin "assets/setup/sprite_scripts.bin", $1619, $1
    .addr .loword(SetupFrames_CA+15382)
    .incbin "assets/setup/sprite_scripts.bin", $161C, $1
    .addr .loword(SetupFrames_CA+15396)
    .incbin "assets/setup/sprite_scripts.bin", $161F, $1
    .addr .loword(SetupFrames_CA+15414)
    .incbin "assets/setup/sprite_scripts.bin", $1622, $1
    .addr .loword(SetupFrames_CA+15436)
    .incbin "assets/setup/sprite_scripts.bin", $1625, $1
    .addr .loword(SetupFrames_CA+15458)
    .incbin "assets/setup/sprite_scripts.bin", $1628, $1
    .addr .loword(SetupFrames_CA+15480)
    .incbin "assets/setup/sprite_scripts.bin", $162B, $1
    .addr .loword(SetupFrames_CA+15502)
    .incbin "assets/setup/sprite_scripts.bin", $162E, $1
    .addr .loword(SetupFrames_CA+15520)
    .incbin "assets/setup/sprite_scripts.bin", $1631, $1
    .addr .loword(SetupFrames_CA+15534)
    .incbin "assets/setup/sprite_scripts.bin", $1634, $1
    .addr .loword(SetupFrames_CA+15544)
    .incbin "assets/setup/sprite_scripts.bin", $1637, $1
    .addr .loword(SetupFrames_CA+15366)
    .incbin "assets/setup/sprite_scripts.bin", $163A, $1
    .addr .loword(SetupFrames_CA+15372)
    .incbin "assets/setup/sprite_scripts.bin", $163D, $1
    .addr .loword(SetupFrames_CA+15382)
    .incbin "assets/setup/sprite_scripts.bin", $1640, $1
    .addr .loword(SetupFrames_CA+15396)
    .incbin "assets/setup/sprite_scripts.bin", $1643, $1
    .addr .loword(SetupFrames_CA+15414)
    .incbin "assets/setup/sprite_scripts.bin", $1646, $1
    .addr .loword(SetupFrames_CA+15436)
    .incbin "assets/setup/sprite_scripts.bin", $1649, $1
    .addr .loword(SetupFrames_CA+15458)
    .incbin "assets/setup/sprite_scripts.bin", $164C, $1
    .addr .loword(SetupFrames_CA+15480)
    .incbin "assets/setup/sprite_scripts.bin", $164F, $1
    .addr .loword(SetupFrames_CA+15502)
    .incbin "assets/setup/sprite_scripts.bin", $1652, $1
    .addr .loword(SetupFrames_CA+15520)
    .incbin "assets/setup/sprite_scripts.bin", $1655, $1
    .addr .loword(SetupFrames_CA+15534)
    .incbin "assets/setup/sprite_scripts.bin", $1658, $1
    .addr .loword(SetupFrames_CA+15544)
    .incbin "assets/setup/sprite_scripts.bin", $165B, $1
    .addr .loword(SetupFrames_CA+15550)
    .incbin "assets/setup/sprite_scripts.bin", $165E, $1
    .addr .loword(SetupFrames_CA+15556)
    .incbin "assets/setup/sprite_scripts.bin", $1661, $1
    .addr .loword(SetupFrames_CA+15574)
    .incbin "assets/setup/sprite_scripts.bin", $1664, $1
    .addr .loword(SetupFrames_CA+15592)
    .incbin "assets/setup/sprite_scripts.bin", $1667, $1
    .addr .loword(SetupFrames_CA+15610)
    .incbin "assets/setup/sprite_scripts.bin", $166A, $1
    .addr .loword(SetupFrames_CA+15628)
    .incbin "assets/setup/sprite_scripts.bin", $166D, $1
    .addr .loword(SetupFrames_CA+15550)
    .incbin "assets/setup/sprite_scripts.bin", $1670, $1
    .addr .loword(SetupFrames_CA+15556)
    .incbin "assets/setup/sprite_scripts.bin", $1673, $1
    .addr .loword(SetupFrames_CA+15574)
    .incbin "assets/setup/sprite_scripts.bin", $1676, $1
    .addr .loword(SetupFrames_CA+15592)
    .incbin "assets/setup/sprite_scripts.bin", $1679, $1
    .addr .loword(SetupFrames_CA+15610)
    .incbin "assets/setup/sprite_scripts.bin", $167C, $1
    .addr .loword(SetupFrames_CA+15628)
    .incbin "assets/setup/sprite_scripts.bin", $167F, $1
    .addr .loword(SetupFrames_CA+15646)
    .incbin "assets/setup/sprite_scripts.bin", $1682, $1
    .addr .loword(SetupFrames_CA+15652)
    .incbin "assets/setup/sprite_scripts.bin", $1685, $1
    .addr .loword(SetupFrames_CA+15658)
    .incbin "assets/setup/sprite_scripts.bin", $1688, $1
    .addr .loword(SetupFrames_CA+15664)
    .incbin "assets/setup/sprite_scripts.bin", $168B, $1
    .addr .loword(SetupFrames_CA+15664)
    .incbin "assets/setup/sprite_scripts.bin", $168E, $1
    .addr .loword(SetupFrames_CA+15670)
    .incbin "assets/setup/sprite_scripts.bin", $1691, $1
    .addr .loword(SetupFrames_CA+15676)
    .incbin "assets/setup/sprite_scripts.bin", $1694, $1
    .addr .loword(SetupFrames_CA+15686)
    .incbin "assets/setup/sprite_scripts.bin", $1697, $1
    .addr .loword(SetupFrames_CA+15700)
    .incbin "assets/setup/sprite_scripts.bin", $169A, $1
    .addr .loword(SetupFrames_CA+15718)
    .incbin "assets/setup/sprite_scripts.bin", $169D, $1
    .addr .loword(SetupFrames_CA+15740)
    .incbin "assets/setup/sprite_scripts.bin", $16A0, $1
    .addr .loword(SetupFrames_CA+15774)
    .incbin "assets/setup/sprite_scripts.bin", $16A3, $1
    .addr .loword(SetupFrames_CA+15808)
    .incbin "assets/setup/sprite_scripts.bin", $16A6, $1
    .addr .loword(SetupFrames_CA+15842)
    .incbin "assets/setup/sprite_scripts.bin", $16A9, $1
    .addr .loword(SetupFrames_CA+15876)
    .incbin "assets/setup/sprite_scripts.bin", $16AC, $1
    .addr .loword(SetupFrames_CA+15910)
    .incbin "assets/setup/sprite_scripts.bin", $16AF, $1
    .addr .loword(SetupFrames_CA+15944)
    .incbin "assets/setup/sprite_scripts.bin", $16B2, $1
    .addr .loword(SetupFrames_CA+15978)
    .incbin "assets/setup/sprite_scripts.bin", $16B5, $5
    .addr .loword(SetupFrames_CA+16012)
    .incbin "assets/setup/sprite_scripts.bin", $16BC, $1
    .addr .loword(SetupFrames_CA+16026)
    .incbin "assets/setup/sprite_scripts.bin", $16BF, $1
    .addr .loword(SetupFrames_CA+16040)
    .incbin "assets/setup/sprite_scripts.bin", $16C2, $1
    .addr .loword(SetupFrames_CA+16062)
    .incbin "assets/setup/sprite_scripts.bin", $16C5, $1
    .addr .loword(SetupFrames_CA+16084)
    .incbin "assets/setup/sprite_scripts.bin", $16C8, $1
    .addr .loword(SetupFrames_CA+16114)
    .incbin "assets/setup/sprite_scripts.bin", $16CB, $1
    .addr .loword(SetupFrames_CA+16144)
    .incbin "assets/setup/sprite_scripts.bin", $16CE, $1
    .addr .loword(SetupFrames_CA+16174)
    .incbin "assets/setup/sprite_scripts.bin", $16D1, $1
    .addr .loword(SetupFrames_CA+16204)
    .incbin "assets/setup/sprite_scripts.bin", $16D4, $1
    .addr .loword(SetupFrames_CA+16226)
    .incbin "assets/setup/sprite_scripts.bin", $16D7, $1
    .addr .loword(SetupFrames_CA+16248)
    .incbin "assets/setup/sprite_scripts.bin", $16DA, $1
    .addr .loword(SetupFrames_CA+16262)
    .incbin "assets/setup/sprite_scripts.bin", $16DD, $2
    .addr .loword(SetupFrames_CA+16276)
    .incbin "assets/setup/sprite_scripts.bin", $16E1, $1
    .addr .loword(SetupFrames_CA+16282)
    .incbin "assets/setup/sprite_scripts.bin", $16E4, $1
    .addr .loword(SetupFrames_CA+16304)
    .incbin "assets/setup/sprite_scripts.bin", $16E7, $1
    .addr .loword(SetupFrames_CA+16322)
    .incbin "assets/setup/sprite_scripts.bin", $16EA, $1
    .addr .loword(SetupFrames_CA+16340)
    .incbin "assets/setup/sprite_scripts.bin", $16ED, $1
    .addr .loword(SetupFrames_CA+16346)
    .incbin "assets/setup/sprite_scripts.bin", $16F0, $1
    .addr .loword(SetupFrames_CA+16352)
    .incbin "assets/setup/sprite_scripts.bin", $16F3, $1
    .addr .loword(SetupFrames_CA+16370)
    .incbin "assets/setup/sprite_scripts.bin", $16F6, $1
    .addr .loword(SetupFrames_CA+16392)
    .incbin "assets/setup/sprite_scripts.bin", $16F9, $1
    .addr .loword(SetupFrames_CA+16402)
    .incbin "assets/setup/sprite_scripts.bin", $16FC, $1
    .addr .loword(SetupFrames_CA+16428)
    .incbin "assets/setup/sprite_scripts.bin", $16FF, $1
    .addr .loword(SetupFrames_CA+16470)
    .incbin "assets/setup/sprite_scripts.bin", $1702, $1
    .addr .loword(SetupFrames_CA+16508)
    .incbin "assets/setup/sprite_scripts.bin", $1705, $1
    .addr .loword(SetupFrames_CA+16542)
    .incbin "assets/setup/sprite_scripts.bin", $1708, $2
    .addr .loword(SetupFrames_CA+16560)
    .incbin "assets/setup/sprite_scripts.bin", $170C, $1
    .addr .loword(SetupFrames_CA+16566)
    .incbin "assets/setup/sprite_scripts.bin", $170F, $1
    .addr .loword(SetupFrames_CA+16572)
    .incbin "assets/setup/sprite_scripts.bin", $1712, $1
    .addr .loword(SetupFrames_CA+16578)
    .incbin "assets/setup/sprite_scripts.bin", $1715, $2
    .addr .loword(SetupFrames_CA+16584)
    .incbin "assets/setup/sprite_scripts.bin", $1719, $1
    .addr .loword(SetupFrames_CA+16590)
    .incbin "assets/setup/sprite_scripts.bin", $171C, $1
    .addr .loword(SetupFrames_CA+16608)
    .incbin "assets/setup/sprite_scripts.bin", $171F, $1
    .addr .loword(SetupFrames_CA+16626)
    .incbin "assets/setup/sprite_scripts.bin", $1722, $3
    .addr .loword(SetupFrames_DB)
    .incbin "assets/setup/sprite_scripts.bin", $1727, $1
    .addr .loword(SetupFrames_DB+6)
    .incbin "assets/setup/sprite_scripts.bin", $172A, $1
    .addr .loword(SetupFrames_DB+12)
    .incbin "assets/setup/sprite_scripts.bin", $172D, $1
    .addr .loword(SetupFrames_DB+34)
    .incbin "assets/setup/sprite_scripts.bin", $1730, $1
    .addr .loword(SetupFrames_DB+60)
    .incbin "assets/setup/sprite_scripts.bin", $1733, $1
    .addr .loword(SetupFrames_DB+82)
    .incbin "assets/setup/sprite_scripts.bin", $1736, $1
    .addr .loword(SetupFrames_DB+120)
    .incbin "assets/setup/sprite_scripts.bin", $1739, $1
    .addr .loword(SetupFrames_DB+142)
    .incbin "assets/setup/sprite_scripts.bin", $173C, $1
    .addr .loword(SetupFrames_DB+160)
    .incbin "assets/setup/sprite_scripts.bin", $173F, $6
    .addr .loword(SetupFrames_DB+178)
    .incbin "assets/setup/sprite_scripts.bin", $1747, $1
    .addr .loword(SetupFrames_DB+192)
    .incbin "assets/setup/sprite_scripts.bin", $174A, $1
    .addr .loword(SetupFrames_DB+206)
    .incbin "assets/setup/sprite_scripts.bin", $174D, $1
    .addr .loword(SetupFrames_DB+232)
    .incbin "assets/setup/sprite_scripts.bin", $1750, $1
    .addr .loword(SetupFrames_DB+258)
    .incbin "assets/setup/sprite_scripts.bin", $1753, $1
    .addr .loword(SetupFrames_DB+284)
    .incbin "assets/setup/sprite_scripts.bin", $1756, $1
    .addr .loword(SetupFrames_DB+310)
    .incbin "assets/setup/sprite_scripts.bin", $1759, $1
    .addr .loword(SetupFrames_DB+336)
    .incbin "assets/setup/sprite_scripts.bin", $175C, $3
    .addr .loword(SetupFrames_DB+362)
    .incbin "assets/setup/sprite_scripts.bin", $1761, $3
    .addr .loword(SetupFrames_DB+362)
    .incbin "assets/setup/sprite_scripts.bin", $1766, $3
    .addr .loword(SetupFrames_DB+472)
    .incbin "assets/setup/sprite_scripts.bin", $176B, $3
    .addr .loword(SetupFrames_DB+546)
    .incbin "assets/setup/sprite_scripts.bin", $1770, $1
    .addr .loword(SetupFrames_DB+568)
    .incbin "assets/setup/sprite_scripts.bin", $1773, $1
    .addr .loword(SetupFrames_DB+594)
    .incbin "assets/setup/sprite_scripts.bin", $1776, $1
    .addr .loword(SetupFrames_DB+620)
    .incbin "assets/setup/sprite_scripts.bin", $1779, $1
    .addr .loword(SetupFrames_DB+646)
    .incbin "assets/setup/sprite_scripts.bin", $177C, $3
    .addr .loword(SetupFrames_DB+656)
    .incbin "assets/setup/sprite_scripts.bin", $1781, $3
    .addr .loword(SetupFrames_DB+674)
    .incbin "assets/setup/sprite_scripts.bin", $1786, $3
    .addr .loword(SetupFrames_DB+692)
    .incbin "assets/setup/sprite_scripts.bin", $178B, $3
    .addr .loword(SetupFrames_DB+710)
    .incbin "assets/setup/sprite_scripts.bin", $1790, $3
    .addr .loword(SetupFrames_DB+728)
    .incbin "assets/setup/sprite_scripts.bin", $1795, $1
    .addr .loword(SetupFrames_CA+13804)
    .incbin "assets/setup/sprite_scripts.bin", $1798, $2
    .addr .loword(SetupFrames_CA+12490)
    .incbin "assets/setup/sprite_scripts.bin", $179C, $216
