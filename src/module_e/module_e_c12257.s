; module_e/module_e_c12257.s
; C1:2257-C1:3297
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Ai_SetFacingMoveAction, Ai_Run, Ai_Start, Ai_Restart, Ai_CallReaction, Ai_CommitCallDepth
.export Ai_Random, Ai_HighestSetBit, sub_C12800, Fx_InitDmaQueue, Fx_AllocDmaDescriptor
.export Fx_SubmitDmaDescriptor, sub_C12BE8, sub_C12BF7, sub_C12C06, Fx_StartTargetBurstsFar
.export Fx_AllocFilledFar, Fx_FreeFar, Fx_AllocSpriteFar, Fx_DrawSpriteFar, Fx_FreeSpriteFar
.export Fx_HideSpriteFar, Fx_LoadEffectFar, Fx_SetSpriteFromFrameFar, Fx_GetActorPositionFar
.export Fx_AllocSpriteListFar, Fx_FreeSpriteListFar, Fx_PlaySoundFar, Fx_ScaleByteByCosineFar
.export Fx_ScaleByteBySineFar, Fx_ScaleBySineFar, Fx_ScaleByCosineFar, Fx_RandomBelowFar
.export Fx_NewRegisterWriteFar, Fx_SubmitRegisterWriteFar, sub_C12EDD, Fx_InstallNmiHandler
.export Fx_RestoreNmiHandler, Fx_WaitFrame, sub_C13007, Fx_QueueVramBlocks, Fx_FreePalettesByMask
.export sub_C13113, sub_C131E4

; Jump table of the 256 AI opcode handlers, indexed by opcode * 2 (Ai_Step).
Ai_OpcodeHandlers:
    .addr .loword(sub_C102F8)
    .addr .loword(sub_C10285)
    .addr .loword(sub_C10645)
    .addr .loword(sub_C10655)
    .addr .loword(sub_C10665)
    .addr .loword(sub_C10675)
    .addr .loword(sub_C10685)
    .addr .loword(sub_C10695)
    .addr .loword(sub_C106A5)
    .addr .loword(sub_C106B5)
    .addr .loword(sub_C11741)
    .addr .loword(sub_C11756)
    .addr .loword(sub_C1176B)
    .addr .loword(sub_C11780)
    .addr .loword(sub_C11795)
    .addr .loword(sub_C117AA)
    .addr .loword(sub_C117BF)
    .addr .loword(sub_C117D4)
    .addr .loword(sub_C117E9)
    .addr .loword(sub_C11800)
    .addr .loword(sub_C11817)
    .addr .loword(sub_C1182E)
    .addr .loword(sub_C11845)
    .addr .loword(sub_C1185A)
    .addr .loword(sub_C1186F)
    .addr .loword(sub_C11884)
    .addr .loword(sub_C105DA)
    .addr .loword(sub_C105E4)
    .addr .loword(sub_C105EE)
    .addr .loword(sub_C105F8)
    .addr .loword(sub_C10602)
    .addr .loword(sub_C1060C)
    .addr .loword(sub_C10616)
    .addr .loword(sub_C10620)
    .addr .loword(sub_C1062A)
    .addr .loword(sub_C10633)
    .addr .loword(sub_C1063C)
    .addr .loword(sub_C116B8)
    .addr .loword(sub_C116C7)
    .addr .loword(sub_C116D6)
    .addr .loword(sub_C116E5)
    .addr .loword(sub_C1171D)
    .addr .loword(sub_C11726)
    .addr .loword(sub_C1172F)
    .addr .loword(sub_C11738)
    .addr .loword(sub_C12042)
    .addr .loword(sub_C1205A)
    .addr .loword(sub_C12072)
    .addr .loword(sub_C1208A)
    .addr .loword(sub_C108AC)
    .addr .loword(sub_C10B23)
    .addr .loword(sub_C10DB1)
    .addr .loword(sub_C11195)
    .addr .loword(sub_C11286)
    .addr .loword(sub_C11899)
    .addr .loword(sub_C108F3)
    .addr .loword(sub_C10B6A)
    .addr .loword(sub_C10DF8)
    .addr .loword(sub_C111AA)
    .addr .loword(sub_C1129B)
    .addr .loword(sub_C118C4)
    .addr .loword(sub_C1093A)
    .addr .loword(sub_C10BB1)
    .addr .loword(sub_C10E3F)
    .addr .loword(sub_C111BF)
    .addr .loword(sub_C112B0)
    .addr .loword(sub_C118EF)
    .addr .loword(sub_C10981)
    .addr .loword(sub_C10BF8)
    .addr .loword(sub_C10E86)
    .addr .loword(sub_C111D4)
    .addr .loword(sub_C112C5)
    .addr .loword(sub_C1191A)
    .addr .loword(sub_C10A01)
    .addr .loword(sub_C10C41)
    .addr .loword(sub_C10ECF)
    .addr .loword(sub_C111E9)
    .addr .loword(sub_C112DA)
    .addr .loword(sub_C10A4A)
    .addr .loword(sub_C10C8A)
    .addr .loword(sub_C10F18)
    .addr .loword(sub_C11200)
    .addr .loword(sub_C112F1)
    .addr .loword(sub_C10A93)
    .addr .loword(sub_C10CD3)
    .addr .loword(sub_C10F61)
    .addr .loword(sub_C11217)
    .addr .loword(sub_C11308)
    .addr .loword(sub_C10ADC)
    .addr .loword(sub_C1122E)
    .addr .loword(sub_C11245)
    .addr .loword(sub_C1125A)
    .addr .loword(sub_C11271)
    .addr .loword(sub_C11367)
    .addr .loword(sub_C11515)
    .addr .loword(sub_C12194)
    .addr .loword(sub_C121DD)
    .addr .loword(sub_C11FC8)
    .addr .loword(sub_C11CB0)
    .addr .loword(sub_C106FD)
    .addr .loword(sub_C1078D)
    .addr .loword(sub_C1081D)
    .addr .loword(sub_C10F71)
    .addr .loword(sub_C1102B)
    .addr .loword(sub_C10F90)
    .addr .loword(sub_C1104A)
    .addr .loword(sub_C10FAF)
    .addr .loword(sub_C11069)
    .addr .loword(sub_C10745)
    .addr .loword(sub_C107D5)
    .addr .loword(sub_C10865)
    .addr .loword(sub_C10FCE)
    .addr .loword(sub_C11088)
    .addr .loword(sub_C10FED)
    .addr .loword(sub_C110A7)
    .addr .loword(sub_C1100C)
    .addr .loword(sub_C110C6)
    .addr .loword(sub_C110E5)
    .addr .loword(sub_C1113D)
    .addr .loword(sub_C110FB)
    .addr .loword(sub_C11153)
    .addr .loword(sub_C11111)
    .addr .loword(sub_C11169)
    .addr .loword(sub_C11127)
    .addr .loword(sub_C1117F)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C1214D)
    .addr .loword(sub_C12168)
    .addr .loword(sub_C12183)
    .addr .loword(sub_C114C5)
    .addr .loword(sub_C114BC)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C114AB)
    .addr .loword(sub_C1131F)
    .addr .loword(sub_C113AF)
    .addr .loword(sub_C1142D)
    .addr .loword(sub_C11331)
    .addr .loword(sub_C113C1)
    .addr .loword(sub_C1143F)
    .addr .loword(sub_C11343)
    .addr .loword(sub_C113D3)
    .addr .loword(sub_C11451)
    .addr .loword(sub_C11355)
    .addr .loword(sub_C113E5)
    .addr .loword(sub_C11463)
    .addr .loword(sub_C11379)
    .addr .loword(sub_C113F7)
    .addr .loword(sub_C11475)
    .addr .loword(sub_C1138B)
    .addr .loword(sub_C11409)
    .addr .loword(sub_C11487)
    .addr .loword(sub_C1139D)
    .addr .loword(sub_C1141B)
    .addr .loword(sub_C11499)
    .addr .loword(sub_C120A4)
    .addr .loword(sub_C120BE)
    .addr .loword(sub_C120D8)
    .addr .loword(sub_C120F2)
    .addr .loword(sub_C11B0E)
    .addr .loword(sub_C11B51)
    .addr .loword(sub_C1164F)
    .addr .loword(sub_C11646)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C11635)
    .addr .loword(sub_C114CD)
    .addr .loword(sub_C1155D)
    .addr .loword(sub_C115DB)
    .addr .loword(sub_C114DF)
    .addr .loword(sub_C1156F)
    .addr .loword(sub_C115ED)
    .addr .loword(sub_C114F1)
    .addr .loword(sub_C11581)
    .addr .loword(sub_C115FF)
    .addr .loword(sub_C11503)
    .addr .loword(sub_C11593)
    .addr .loword(sub_C11611)
    .addr .loword(sub_C11527)
    .addr .loword(sub_C115A5)
    .addr .loword(sub_C11623)
    .addr .loword(sub_C11539)
    .addr .loword(sub_C115B7)
    .addr .loword(sub_C10D20)
    .addr .loword(sub_C1154B)
    .addr .loword(sub_C115C9)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C1210E)
    .addr .loword(sub_C12124)
    .addr .loword(sub_C1213A)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C11D74)
    .addr .loword(sub_C11C8E)
    .addr .loword(sub_C11D52)
    .addr .loword(sub_C11E02)
    .addr .loword(sub_C11C24)
    .addr .loword(sub_C119FE)
    .addr .loword(sub_C11A40)
    .addr .loword(sub_C11A82)
    .addr .loword(sub_C11AC8)
    .addr .loword(sub_C11D5C)
    .addr .loword(sub_C11E47)
    .addr .loword(sub_C11E98)
    .addr .loword(sub_C11F66)
    .addr .loword(sub_C11DAA)
    .addr .loword(sub_C11F37)
    .addr .loword(sub_C11DF8)
    .addr .loword(sub_C11F4B)
    .addr .loword(sub_C11FD1)
    .addr .loword(sub_C11FDE)
    .addr .loword(sub_C12226)
    .addr .loword(sub_C11DCD)
    .addr .loword(sub_C11DB4)
    .addr .loword(sub_C10D63)
    .addr .loword(sub_C11CFF)
    .addr .loword(sub_C11F98)
    .addr .loword(sub_C10100)
    .addr .loword(sub_C119F1)
    .addr .loword(sub_C11D8E)
    .addr .loword(sub_C11657)
    .addr .loword(sub_C11673)
    .addr .loword(sub_C11B98)
    .addr .loword(sub_C11BDC)
    .addr .loword(sub_C102B7)

; Holds a character's AI script while no party member can act. Walks the three
; character records; if none is free of the blocking status bits ($C57B) the script
; waits (aiFlags bit 1 set) and is restarted with Ai_Restart when the hold ends.
; In: Y = actor. Called by Ai_Run for actors with typeId >= $80.
Ai_CheckPartyControl:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    lda #$0003
    sta z:$01
    .i16
    ldx #$E000
@loop1:
    lda a:Actor::status,x
    and #$C57B
    bne @letScriptRun
    clc
    txa
    adc #$0200
    tax
    dec z:$01
    bne @loop1
    sep #$20
    .a8
    lda #$03
    sta z:$01
@loop2:
    lda #$03
    sec
    sbc z:$01
    jsr sub_C104D3
    cpx #$0000
    beq @loc_C12499
    lda a:$0011,x
    cmp #$02
    bne @loc_C12499
    lda a:$001C,x
    cmp #$00
    beq @restartForLeader
@loc_C12499:
    dec z:$01
    bne @loop2
@letScriptRun:
    sep #$20
    lda a:Actor::aiFlags,y
    and #$FD
    sta a:Actor::aiFlags,y
    lda #$FF
    bra @return
@restartForLeader:
    lda a:Actor::aiFlags,y
    pha
    lda a:Actor::typeId,y
    tyx
    phy
    jsr Ai_Restart
    ply
    pla
    bit #$02
    beq @loc_C124C1
    lda #$01
    bra @loc_C124C3
@loc_C124C1:
    lda #$07
@loc_C124C3:
    sta a:Actor::aiAction,y
    lda a:Actor::aiFlags,y
    ora #$02
    sta a:Actor::aiFlags,y
    lda #$00
@return:
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Reverses the direction of a move/turn action ($C1 or $40) when the actor has
; status bit 7 set: flips the horizontal (bits 0-1) and vertical (bits 2-3)
; direction bits in aiActionArgs. In: Y = actor.
Ai_ReverseActionDirection:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda a:Actor::aiAction,y
    cmp #$C1
    beq @loc_C124EB
    cmp #$40
    bne @done
@loc_C124EB:
    lda a:Actor::status,y
    and #$80
    beq @done
    stz z:$01
    lda a:Actor::aiActionArgs,y
    bit #$0C
    beq @loc_C12502
    lda #$0C
    sta z:$01
    lda a:Actor::aiActionArgs,y
@loc_C12502:
    bit #$03
    beq @loc_C1250F
    lda #$03
    ora z:$01
    sta z:$01
    lda a:Actor::aiActionArgs,y
@loc_C1250F:
    eor z:$01
    sta a:Actor::aiActionArgs,y
@done:
    sta $01,s
    pla
    plp
    pld
    rts

; Runs one AI instruction: reads the opcode at Ai_Scripts + aiScriptPos and
; calls its handler through Ai_OpcodeHandlers. In: Y = actor.
Ai_Step:
    phd
    php
    rep #$20
    .a16
    ldx a:Actor::aiScriptPos,y
    lda f:Ai_Scripts,x
    and #$00FF
    asl a
    tax
    sep #$20
    .a8
    jsr (.loword(Ai_OpcodeHandlers),x)
    rep #$20
    .a16
    plp
    pld
    rts

; Sets the actor's action to move ($C1) in the direction from C1:0502, with
; argument bytes 0 and 5. In: Y = actor.
Ai_SetFacingMoveAction:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda #$C1
    sta a:Actor::aiAction,y
    jsr sub_C10502
    sta a:Actor::aiActionArgs,y
    lda #$00
    sta a:Actor::aiActionArgs+1,y
    lda #$05
    sta a:Actor::aiActionArgs+2,y
    plp
    pld
    rts

; Runs the AI of one actor for this frame (far entry C1:0028).
; In: X = actor (any mirror; Y = X & $1FFF | $E000). Characters first pass
; Ai_CheckPartyControl. Steps the script until a handler ends the frame (at most
; 256 steps, then the script is restarted through C1:0100), copies aiAction to
; aiLastAction and applies Ai_ReverseActionDirection.
Ai_Run:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    txa
    and #$1FFF
    ora #$E000
    tay
    cmp #$E600
    sep #$20
    .a8
    bcs @runSteps
    jsr Ai_CheckPartyControl
    cmp #$00
    beq @endFrame
@runSteps:
    stz z:$01
@stepLoop:
    jsr Ai_Step
    cmp #$00
    beq @endFrame
    dec z:$01
    bne @stepLoop
    jsr sub_C10100
@endFrame:
    jsr Ai_ReverseActionDirection
    lda a:Actor::aiAction,y
    sta a:Actor::aiLastAction,y
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; For character types $80-$82: jsl C0:0036 (Stats_RecalculateEntry) with
; X = actor. In: A = AI type, Y = actor.
Ai_RecalculateCharacterStats:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    clc
    adc #$80
    cmp #$03
    bcs @return
    tyx
    jsl sub_C00036
@return:
    plb
    plp
    pld
    rts

; Starts an actor's AI script (far entry C1:0020): aiScriptPos = word +9 of the
; 16-byte AI type record A at D0:0000; clears aiTargetA/B, counters, aiFlags,
; $014E and the call depth. A character (types $80-$82) with a status bit of
; $5760 set also enters reaction 1. In: A = AI type, X = actor.
Ai_Start:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0002
    tcd
    tcs
    lda $03,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:$01
    txa
    and #$1FFF
    ora #$E000
    sta z:$03
    tay
    lda #$FFFF
    sta a:Actor::aiTargetA,y
    lda z:$01
    sep #$20
    .a8
    xba
    lda #$10
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    tax
    lda f:data_D00009,x
    sta a:Actor::aiScriptPos,y
    lda #$0000
    sta a:Actor::aiCounters,y
    sta a:Actor::aiFlags,y
    sep #$20
    .a8
    sta a:$014E,y
    sta a:Actor::aiCallDepth,y
    rep #$20
    .a16
    lda z:$01
    sec
    sbc #AI_TYPE_FIRST_CHARACTER
    cmp #$0003
    bcs @notify
    lda a:Actor::status,y
    and #$5760
    beq @notify
    tyx
    lda #$0001
    jsr Ai_CallReaction
@notify:
    lda z:$01
    ldy z:$03
    jsr Ai_RecalculateCharacterStats
    plb
    sep #$20
    .a8
    sta $04,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Restarts an actor's AI script: as Ai_Start, but at the type's position + 3
; (skips the opening call). In: A = AI type, X = actor.
; Used by opcode $00 (end), by Ai_CheckPartyControl and on call-stack overflow.
Ai_Restart:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:$01
    txa
    and #$1FFF
    ora #$E000
    tay
    lda #$FFFF
    sta a:Actor::aiTargetA,y
    lda z:$01
    sep #$20
    .a8
    xba
    lda #$10
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    tax
    lda f:data_D00009,x
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$0000
    sta a:Actor::aiCounters,y
    sta a:Actor::aiFlags,y
    sep #$20
    .a8
    sta a:$014E,y
    sta a:Actor::aiCallDepth,y
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Calls reaction script A: pushes aiScriptPos on aiCallStack and sets aiScriptPos
; from Ai_ReactionScripts (D0:4ED3) entry A. In: A = reaction, Y = actor.
Ai_CallReaction:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0002
    tcd
    tcs
    lda $03,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:$01
    txa
    and #$1FFF
    ora #$E000
    tay
    lda a:Actor::aiCallDepth,y
    asl a
    and #$00FF
    clc
    adc #$0150
    sta z:$03
    lda a:Actor::aiScriptPos,y
    sta ($03),y
    lda z:$01
    asl a
    and #$00FF
    tax
    lda f:Ai_ReactionScripts,x
    sta a:Actor::aiScriptPos,y
    sep #$20
    .a8
    lda a:Actor::aiCallDepth,y

; Shared tail: A = old aiCallDepth; increments it, or restarts the script when
; it would reach 16. Needs the frame set up by Ai_CallReaction.
Ai_CommitCallDepth:
    inc a
    .a8
    cmp #$10
    bcs @overflow
    sta a:Actor::aiCallDepth,y
    bra @return
@overflow:
    lda a:Actor::typeId,y
    tyx
    jsr Ai_Restart
@return:
    plb
    sta $04,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Returns a random byte (jsl C0:0018) with DB = $7E.
Ai_Random:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    jsl Stub_Random_Next
    plb
    plp
    pld
    rts

; Returns in A the index (0-15) of the highest set bit of X, or $FF if X = 0.
Ai_HighestSetBit:
    phd
    php
    rep #$30
    .a16
    .i16
    txa
    ldx #$0010
@loop:
    asl a
    bcs @found
    dex
    bne @loop
    lda #$00FF
    bra @return
@found:
    txa
    dec a
@return:
    plp
    pld
    rts

sub_C12728:
    rts

sub_C12729:
    phd
    php
    rep #$30
    .a16
    .i16
    txa
    ldx #$0010
@loc_C12731:
    asl a
    bcs @loc_C1273C
    dex
    bne @loc_C12731
    lda #$00FF
    bra @loc_C1273E
@loc_C1273C:
    txa
    dec a
@loc_C1273E:
    plp
    pld
    rts
    .incbin "rom/C12741.bin"

sub_C1275A:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    jsl Stub_Random_Next
    plb
    plp
    pld
    rts

sub_C1276F:
    phd
    php
    rep #$30
    .a16
    .i16
    txa
    ldx #$0010
@loc_C12777:
    asl a
    bcs @loc_C12782
    dex
    bne @loc_C12777
    lda #$00FF
    bra @loc_C12784
@loc_C12782:
    txa
    dec a
@loc_C12784:
    plp
    pld
    rts

sub_C12787:
    bcs @loc_C1278E
    sta a:$014F,y
    bra @loc_C12795
@loc_C1278E:
    lda a:$0180,y
    tyx
    jsr Ai_CommitCallDepth
@loc_C12795:
    plb
    sta $04,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_C1279F:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    jsl Stub_Random_Next
    plb
    plp
    pld
    rts

sub_C127B4:
    phd
    php
    rep #$30
    .a16
    .i16
    txa
    ldx #$0010
@loc_C127BC:
    asl a
    bcs @loc_C127C7
    dex
    bne @loc_C127BC
    lda #$00FF
    bra @loc_C127C9
@loc_C127C7:
    txa
    dec a
@loc_C127C9:
    plp
    pld
    rts
    .res 52, $FF

sub_C12800:
    jsl sub_D3EA00
    rts

sub_C12805:
    jsl sub_D3ED09
    rts

sub_C1280A:
    jsl sub_D3EBFF
    rts

; Allocates the DMA descriptor array (32 x 16 bytes) on the Fx heap and resets
; the queue counters and HDMA channel use.
Fx_InitDmaQueue:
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
    .i16
    ldx #$0200
    lda #$00
    jsr Fx_AllocFilled
    stx a:$8212
    lda #$00
    ldx #$0060
    jsr Fx_AllocFilled
    stx a:$8214
    rep #$20
    .a16
    clc
    txa
    adc #$0040
    tax
    stx a:$8216
    ldx #$00C0
    jsr Fx_Alloc
    stx a:$8218
    stz a:$821A
    plb
    plp
    pld
    rts

; Frees the DMA descriptor array.
Fx_FreeDmaQueue:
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
    ldx a:$8212
    jsr Fx_Free
    ldx a:$8214
    jsr Fx_Free
    ldx a:$8218
    jsr Fx_Free
    plb
    plp
    pld
    rts

sub_C1286C:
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
    ldx a:$8216
    .i16
    ldy #$0020
@loc_C1287D:
    lda a:$0000,x
    beq @loc_C12885
    dey
    bne @loc_C1287D
@loc_C12885:
    tya
    beq @loc_C1288B
    inc a:$0000,x
@loc_C1288B:
    sec
    sbc #$20
    eor #$FF
    inc a
    inc a
    plb
    plp
    pld
    rts

; Returns a free DMA descriptor. Out: X = descriptor (kind 0 = free).
Fx_AllocDmaDescriptor:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    pha
    sep #$20
    .a8
@searchAgain:
    ldx a:$8212
    ldy #$0020
@searchLoop:
    lda a:FxDma::kind,x
    beq @found
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dey
    bne @searchLoop
    jsr Fx_KickDmaQueue
    jsr Fx_WaitFrame
    bra @searchAgain
@found:
    rep #$20
    .a16
    pla
    sep #$20
    .a8
    sta a:FxDma::kind,x
    xba
    sta a:FxDma::group,x
    phx
    cmp #$00
    beq @setDefaults
    cmp #$20
    beq @loc_C128E4
    bcs @setDefaults
@loc_C128E4:
    dec a
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:$8216
    tax
    sep #$20
    .a8
    inc a:$0000,x
@setDefaults:
    plx
    lda #$00
    xba
    lda a:$000F,x
    and #$07
    dec a
    txy
    tax
    lda f:data_DCF838,x
    sta a:FxDma::dmap,y
    lda f:data_DCF83D,x
    sta a:FxDma::vmain,y
    lda f:data_DCF842,x
    sta a:FxDma::bbad,y
    tyx
    lda a:FxDma::kind,x
    cmp #FX_DMA_HDMA
    bne @loc_C1291D
@loc_C1291D:
    plb
    pla
    pla
    plp
    pld
    rts

; Releases a DMA descriptor; frees its source block when FX_DMA_FREE_SOURCE is set.
; In: X = descriptor.
Fx_ReleaseDmaDescriptor:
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
    .i16
    cpx #$0000
    beq @done
    lda a:FxDma::group,x
    beq @checkHdma
    cmp #$20
    beq @loc_C1293E
    bcs @checkHdma
@loc_C1293E:
    dec a
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:$8216
    tay
    sep #$20
    .a8
    lda a:$0000,y
    dec a
    cmp #$01
    beq @loc_C12955
    bcs @loc_C12957
@loc_C12955:
    lda #$00
@loc_C12957:
    sta a:$0000,y
@checkHdma:
    lda a:FxDma::kind,x
    cmp #FX_DMA_HDMA
    bne @clearType
    lda a:FxDma::vmain,x
    eor #$FF
    and a:$821E
    sta a:$821E
    lda a:FxDma::vmain,x
    phx
    rep #$20
    .a16
    and #$00FF
    tax
    jsr Fx_HighestSetBit
    and #$0007
    tax
    sep #$20
    .a8
    stz a:$8220,x
    plx
    lda a:FxDma::vmain,x
    cmp #$80
    bne @clearType
    stz a:$8228
    stz a:$8229
@clearType:
    stz a:FxDma::kind,x
@done:
    plb
    plp
    pld
    rts

; Queues a filled-in DMA descriptor (sets FX_DMA_QUEUED, counts it in its group);
; HDMA descriptors get a free channel. In: X = descriptor.
Fx_SubmitDmaDescriptor:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    .i16
    cpx #$0000
    bne @loc_C129AD
    jmp @done
@loc_C129AD:
    stx z:$01
    lda a:FxDma::kind,x
    cmp #FX_DMA_HDMA
    beq @programHdma
    ora #FX_DMA_QUEUED
    sta a:FxDma::kind,x
    rep #$20
    .a16
    lda a:$821A
    asl a
    clc
    adc a:$8214
    tax
    lda z:$01
    sta a:$0000,x
    sep #$20
    .a8
    inc a:$821A
    bra @done
@programHdma:
    lda a:FxDma::vmain,x
    rep #$20
    .a16
    and #$00FF
    tax
    jsr Fx_HighestSetBit
    asl a
    asl a
    asl a
    asl a
    tax
    ldy z:$01
    lda a:FxDma::dmap,y
    sta f:DMAP7,x
    lda a:FxDma::bbad,y
    sta f:BBAD7,x
    lda a:FxDma::source+2,y
    sta f:A1B7,x
    rep #$20
    lda a:FxDma::source,y
    sta f:A1TL7,x
    sep #$20
    .a8
    lda a:FxDma::vmain,y
    ora a:$821E
    sta a:$821E
    lda a:FxDma::vmain,y
    cmp #$80
    bne @done
    sty a:$8228
@done:
    plb
    pla
    pla
    plp
    pld
    rts

; Runs the queue now if fxDmaImmediate is set, else schedules it for the NMI.
Fx_KickDmaQueue:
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
    php
    sei
    ldx a:$8212
    beq @done
    lda a:$821A
    beq @done
    lda a:$8210
    bne @loc_C12A3F
    jsr Fx_ScheduleDmaQueue
    bra @done
@loc_C12A3F:
    jsr Fx_RunDmaQueueNow
@done:
    inc a:$8230
    plp
    dec a:$8230
    plb
    plp
    pld
    rts

; Marks the queue to run at the next NMI.
Fx_ScheduleDmaQueue:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:$821A
    sta a:$821C
    plp
    pld
    rts

; Runs the queue at once (outside the NMI) and releases the descriptors.
Fx_RunDmaQueueNow:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    lda a:$821A
    sta a:$821C
    jsr Fx_ExecuteDmaQueue
    jsr Fx_RetireDmaQueue
    rep #$20
    .a16
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Executes every queued descriptor: programs the DMA registers from the
; per-kind tables at DC:F838 (DMAP), DC:F83D (VMAIN), DC:F842 (BBAD); HDMA
; descriptors program their channel and are enabled in HDMAEN.
Fx_ExecuteDmaQueue:
    phd
    php
    rep #$20
    .a16
    phb
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda a:$821C
    bne @loc_C12A99
    jmp @done
@loc_C12A99:
    phd
    lda #$4300
    tcd
    lda a:$821C
    ldy a:$8214
@nextDescriptor:
    pha
    phy
    ldx a:$0000,y
    phx
    sep #$20
    .a8
    lda #$00
    sta f:MDMAEN
    lda a:FxDma::dmap,x
    sta z:$70
    rep #$20
    .a16
    lda a:FxDma::bbad,x
    sta z:$71
    lda a:FxDma::source+1,x
    sta z:$73
    lda a:FxDma::size,x
    sta z:$75
    plx
    lda #$2100
    tcd
    sep #$20
    .a8
    lda a:FxDma::vmain,x
    sta z:$15
    lda a:FxDma::kind,x
    and #$07
    dec a
    beq @setVramAddress
    dec a
    beq @setCgramAddress
    dec a
    beq @setWramAddress
    rep #$20
    .a16
    lda a:FxDma::dest,x
    sta z:$02
    sep #$20
    .a8
    bra @startTransfer
@setWramAddress:
    lda a:FxDma::dest,x
    sta z:$81
    lda a:FxDma::dest+1,x
    sta z:$82
    lda a:FxDma::dest+2,x
    sta z:$83
    bra @startTransfer
@setCgramAddress:
    lda a:FxDma::dest,x
    sta z:$21
    bra @startTransfer
@setVramAddress:
    rep #$20
    .a16
    lda a:FxDma::dest,x
    sta z:$16
    sep #$20
    .a8
@startTransfer:
    lda #$80
    sta f:MDMAEN
    nop
    nop
    nop
    nop
    rep #$20
    .a16
    ply
    iny
    iny
    lda #$4300
    tcd
    sep #$20
    .a8
    lda f:SLHV
    lda f:OPVCT
    xba
    lda f:OPVCT
    rep #$20
    .a16
    cmp #$E000
    bcc @outOfVblank
    lda f:HVBJOY
    bit #$0080
    beq @outOfVblank
    lda z:$75
    bne @outOfVblank
    pla
    dec a
    beq @loc_C12B4B
    jmp @nextDescriptor
@loc_C12B4B:
    pld
    sep #$20
    .a8
    lda f:HVBJOY
    bit #$80
    bne @done
    lda a:$8210
    bne @done
    dec a:$821C
    lda #$00
    sta f:MDMAEN
    bra @done
@outOfVblank:
    stz z:$75
    pla
    sec
    sbc a:$821C
    .a16
    eor #$FFFF
    inc a
    sta a:$821C
    pld
@done:
    rep #$20
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    plp
    pld
    rts

; Releases the descriptors that have run.
Fx_RetireDmaQueue:
    phd
    php
    rep #$20
    .a16
    phb
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda a:$821C
    beq @done
    sta z:$01
    ldy a:$8214
@nextDescriptor:
    phy
    ldx a:$0000,y
    lda a:FxDma::kind,x
    and #FX_DMA_FREE_SOURCE
    beq @release
    ldy a:FxDma::source,x
    tyx
    jsr Fx_Free
    ply
    phy
    ldx a:$0000,y
@release:
    jsr Fx_ReleaseDmaDescriptor
    ply
    iny
    iny
    dec z:$01
    bne @nextDescriptor
    lda a:$821C
    asl a
    rep #$20
    and #$00FF
    clc
    adc a:$8214
    tax
    lda a:$821A
    sec
    sbc a:$821C
    sta a:$821A
    asl a
    ldy a:$8214
    jsr Fx_CopyBytes
    stz a:$821C
@done:
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    plp
    pld
    rts

sub_C12BE8:
    jsl sub_D3EE5C
    rts

sub_C12BED:
    jsl sub_D3F159
    rts

sub_C12BF2:
    jsl sub_D3EE14
    rts

sub_C12BF7:
    jsl sub_DCF927
    rts

sub_C12BFC:
    jsl sub_DCFA04
    rts

sub_C12C01:
    jsl sub_DCFA6A
    rts

sub_C12C06:
    jsl Fx_StartTargetBurstsFar
    rts

; End handler of a target burst: frees it (Fx_FreeTargetBurst).
Fx_EndTargetBurstHandler:
    jsl Fx_FreeTargetBurstFar
    rts

; Step handler of a target burst (Fx_StepTargetBurst).
Fx_StepTargetBurstHandler:
    jsl Fx_StepTargetBurstFar
    rts

; Far wrapper of Fx_StartTargetBursts.
Fx_StartTargetBurstsFar:
    jsr Fx_StartTargetBursts
    rtl

; Starts one burst per spell target: fills an effect slot per target with the
; burst step/end handlers. In: X = FxSpellEffect.
Fx_StartTargetBursts:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000A
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    sty z:$02
    stz z:$0A
    lda #$FF
    sta z:$09
    .i16
    ldx #$FAFD
    lda a:FxSpellEffect::kind,y
    cmp #$01
    beq @loadDefinition
    ldx #$FB0D
    cmp #$03
    beq @loadDefinition
    lda a:FxSpellEffect::repeat,y
    beq @loc_C12C4E
    ldx #$FB2D
    bra @loadDefinition
@loc_C12C4E:
    lda #$01
    sta z:$0A
    lda a:FxSpellEffect::caster+1,y
    and #$1E
    lsr a
    sta z:$09
    ldx #$FB1D
@loadDefinition:
    jsl Fx_LoadEffectFar
    stx z:$07
    ldy z:$02
    lda z:$0A
    sta a:FxSpellEffect::repeat,y
    rep #$20
    .a16
    txa
    ldx z:$02
    sta a:$001A,x
    lda #$0000
    sta a:$002A,x
    lda #$3711
    sta a:$001C,x
    lda #$345A
    sta a:$001E,x
    sep #$20
    .a8
    lda a:$0027,x
    sta z:$01
@nextTarget:
    stx z:$04
    lda z:$09
    cmp #$FF
    bne @loc_C12C96
    lda a:$0000,x
@loc_C12C96:
    ldx z:$07
    jsr Fx_AllocTargetBurst
    rep #$20
    .a16
    txa
    ldx z:$04
    sta a:$0002,x
    lda #.loword(Fx_StepTargetBurstHandler)
    sta a:$0004,x
    lda #.loword(Fx_EndTargetBurstHandler)
    sta a:$0006,x
    clc
    txa
    adc #$0008
    tax
    sep #$20
    .a8
    dec z:$01
    bne @nextTarget
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; Allocates a burst record and its sprites.
Fx_AllocTargetBurst:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0002
    tcd
    tcs
    lda $03,s
    sep #$20
    .a8
    sta z:$01
    lda a:$0018,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:$04
    ldx #$003A
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:$02
    clc
    rep #$20
    .a16
    txa
    adc #$0034
    tax
    sep #$20
    .a8
    lda z:$01
    jsl Fx_GetActorPositionFar
    ldx z:$02
    lda #$14
    sta a:$0039,x
    lda #$0A
    sta a:$0018,x
    sta a:$0032,x
    lda z:$04
    xba
    lda #$0A
    jsl Fx_AllocSpriteListFar
    rep #$20
    .a16
    lda z:$02
    clc
    adc #$001A
    tax
    sep #$20
    .a8
    lda z:$04
    xba
    lda #$0A
    jsl Fx_AllocSpriteListFar
    ldx z:$02
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Far wrapper of Fx_FreeTargetBurst.
Fx_FreeTargetBurstFar:
    jsr Fx_FreeTargetBurst
    rtl

; Frees a burst record and its sprites.
Fx_FreeTargetBurst:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    stx z:$01
    lda #$000A
    jsl Fx_FreeSpriteListFar
    lda z:$01
    clc
    adc #$001A
    tax
    lda #$000A
    jsl Fx_FreeSpriteListFar
    ldx z:$01
    jsl Fx_FreeFar
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Draws the current frame of a burst.
Fx_DrawBurstFrame:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    sep #$20
    .a8
    lda a:$0018,x
    sta z:$01
    asl a
    asl a
    clc
    adc z:$01
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    clc
    adc #$FB3D
    sec
    sbc #$F800
    txy
    tax
    lda a:$0014,y
    pha
    lda a:$0016,y
    pha
    sep #$20
    .a8
    lda #$0A
    sta z:$04
@loop:
    sty z:$02
    jsl Fx_SetSpriteFromFrameFar
    ldy z:$02
    iny
    iny
    dec z:$04
    bne @loop
    ply
    ply
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Gives a burst a random offset and speed (Fx_RandomBelow).
Fx_RandomizeBurst:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:$01
    sty z:$03
    lda #$0040
    jsl Fx_RandomBelowFar
    sec
    sbc #$0020
    ldy z:$03
    clc
    adc a:$0002,y
    ldx z:$01
    sta a:$0016,x
    lda #$0040
    jsl Fx_RandomBelowFar
    sec
    sbc #$0020
    ldy z:$03
    clc
    adc a:$0000,y
    ldx z:$01
    sta a:$0014,x
    sep #$20
    .a8
    lda #$04
    jsl Fx_RandomBelowFar
    eor #$FF
    inc a
    ldx z:$01
    sta a:$0018,x
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Far wrapper of Fx_StepTargetBurst.
Fx_StepTargetBurstFar:
    jsr Fx_StepTargetBurst
    rtl

; Advances a burst one frame. Out: A = $FF while running, 0 when done.
Fx_StepTargetBurst:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    sep #$20
    .a8
    lda a:$0039,x
    beq @loc_C12E6F
    stx z:$01
    lda a:$0038,x
    eor #$FF
    sta a:$0038,x
    beq @loc_C12E2E
    clc
    rep #$20
    .a16
    txa
    adc #$001A
    tax
    sep #$20
    .a8
@loc_C12E2E:
    stx z:$03
@loop:
    lda a:$0018,x
    bmi @loc_C12E63
    cmp #$0A
    bcc @loc_C12E5E
    ldy z:$01
    lda a:$0039,y
    dec a
    sta a:$0039,y
    cmp #$02
    bcc @loc_C12E57
    clc
    rep #$20
    .a16
    tya
    adc #$0034
    tay
    sep #$20
    .a8
    jsr Fx_RandomizeBurst
    ldx z:$03
    bra @loop
@loc_C12E57:
    lda #$80
    sta a:$0018,x
    bra @loc_C12E63
@loc_C12E5E:
    jsr Fx_DrawBurstFrame
    ldx z:$03
@loc_C12E63:
    inc a:$0018,x
    ldx z:$01
    lda a:$0039,x
    beq @loc_C12E6F
    lda #$FF
@loc_C12E6F:
    sta $04,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Far wrappers (jsr + rtl) of the Fx services, called by the effect code in D3/DC.
Fx_AllocFilledFar:
    jsr Fx_AllocFilled
    rtl

Fx_FreeFar:
    jsr Fx_Free
    rtl

Fx_AllocSpriteFar:
    jsr Fx_AllocSprite
    rtl

Fx_DrawSpriteFar:
    jsr Fx_DrawSprite
    rtl

Fx_FreeSpriteFar:
    jsr Fx_FreeSprite
    rtl

Fx_HideSpriteFar:
    jsr Fx_HideSprite
    rtl

Fx_LoadEffectFar:
    jsr Fx_LoadEffect
    rtl

Fx_SetSpriteFromFrameFar:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    lda z:$0A
    pha
    lda z:$08
    pha
    jsr Fx_SetSpriteFromFrame
    pla
    pla
    sep #$20
    .a8
    sta $01,s
    pla
    plp
    pld
    rtl

Fx_GetActorPositionFar:
    jsr Fx_GetActorPosition
    rtl

Fx_AllocSpriteListFar:
    jsr Fx_AllocSpriteList
    rtl

Fx_FreeSpriteListFar:
    jsr Fx_FreeSpriteList
    rtl

Fx_PlaySoundFar:
    jsr Fx_PlaySound
    rtl

Fx_ScaleByteByCosineFar:
    jsr Fx_ScaleByteByCosine
    rtl

Fx_ScaleByteBySineFar:
    jsr Fx_ScaleByteBySine
    rtl

Fx_ScaleBySineFar:
    jsr Fx_ScaleBySine
    rtl

Fx_ScaleByCosineFar:
    jsr Fx_ScaleByCosine
    rtl

Fx_RandomBelowFar:
    jsr Fx_RandomBelow
    rtl

Fx_NewRegisterWriteFar:
    jsr Fx_NewRegisterWrite
    rtl

Fx_SubmitRegisterWriteFar:
    jsr Fx_SubmitRegisterWrite
    rtl

sub_C12EDD:
    jsl sub_D3F228
    rts

sub_C12EE2:
    jsl sub_D3F306
    rts

sub_C12EE7:
    jsl sub_D3F4AF
    rts

; Installs Fx_Nmi: saves the NMI vector bytes (fxSavedNmiVector) and writes a
; JML Fx_Nmi in their place. Nested calls only count fxNmiDepth.
Fx_InstallNmiHandler:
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
    rep #$20
    .a16
    lda #$00C0
    sta f:VTIMEL
    lda f:nmiVector
    sta a:$822C
    lda f:nmiVector+2
    sta a:$822E
    sep #$20
    .a8
    lda #$5C
    sta f:nmiVector
    lda #.lobyte(Fx_Nmi)
    sta f:nmiVector+1
    lda #.hibyte(Fx_Nmi)
    sta f:nmiVector+2
    lda #.bankbyte(Fx_Nmi)
    sta f:nmiVector+3
    inc a:$822A
    lda f:RDNMI
    plb
    plp
    pld
    rts

; Restores the saved NMI vector when fxNmiDepth drops to 0.
Fx_RestoreNmiHandler:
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
    lda a:$822A
    beq @restore
    dec a:$822A
    bne @done
@restore:
    rep #$20
    .a16
    lda a:$822C
    sta f:nmiVector
    lda a:$822E
    sta f:nmiVector+2
    sep #$20
    .a8
@done:
    plb
    plp
    pld
    rts

; NMI handler of the effect engine: runs the DMA queue, writes the queued PPU
; registers and counts fxFramesPending.
Fx_Nmi:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    pha
    phx
    phy
    sep #$20
    .a8
    lda f:tmShadow
    sta f:TM
    lda f:tsShadow
    sta f:TS
    lda f:bgModeShadow
    sta f:BGMODE
    lda a:$822A
    beq @done
    lda a:$8230
    bne @countFrame
    lda f:RDNMI
    lda #$00
    sta f:nmiRequest
    lda #$80
    sta f:INIDISP
    jsr Fx_KickDmaQueue
    jsr Fx_ExecuteDmaQueue
    jsr Fx_WriteQueuedRegisters
    lda #$0F
    sta f:INIDISP
    jsr Fx_RetireDmaQueue
    jsr Fx_CommitRegisterShadows
    jsr Fx_QueueOamUpload
    lda #FX_DMA_CGRAM
    jsr Fx_AllocDmaDescriptor
    stz a:FxDma::source+2,x
    stz a:FxDma::dest,x
    rep #$20
    .a16
    lda #$0600
    sta a:FxDma::source,x
    lda #$0018
    sta a:FxDma::size,x
    jsr Fx_SubmitDmaDescriptor
@countFrame:
    inc a:$8230
@done:
    rep #$20
    ply
    plx
    pla
    plb
    plp
    pld
    rti

; Waits for the next NMI (fxWaitingForFrame / fxFramesPending).
Fx_WaitFrame:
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
    rep #$20
    .a16
    inc a:$8232
@wait:
    lda f:TIMEUP
    lda a:$8230
    beq @wait
    dec a:$8230
    dec a:$8232
    plb
    plp
    pld
    rts

sub_C13007:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$D4
    pha
    plb
    pla
    rep #$20
    .a16
    pha
    lda #$0000
    tcd
    sec
    txa
    sbc #$2000
    tax
    pla
    sep #$20
    .a8
    jsl sub_C18009
    plb
    plp
    pld
    rts

; A zero word used as a DMA source to clear VRAM.
Fx_ZeroWord:
    .word $0000

; Queues VRAM blocks from the DC:FC6A/FC7C list as DMA descriptors (bit 7 of a
; block = read back into fxVramSave instead of clear).
Fx_QueueVramBlocks:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda $05,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    stx z:$03
    and #$00FF
    sta z:$01
    tya
    sec
    sbc #$F800
    tax
@nextBlock:
    stx z:$05
    lda #FX_DMA_VRAM
    jsr Fx_AllocDmaDescriptor
    txy
    ldx z:$05
    lda f:data_DCF800,x
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$7000
    sta a:FxDma::dest,y
    lda f:data_DCF801,x
    and #$00FF
    cmp #$00FF
    beq @clearBlock
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$03
    sta a:FxDma::source,y
    sep #$20
    .a8
    lda f:data_DCF802,x
    and #$80
    beq @loc_C1309C
    lda #$81
    sta a:FxDma::dmap,y
    lda #$39
    sta a:FxDma::bbad,y
@loc_C1309C:
    lda #$7E
    sta a:FxDma::source+2,y
    rep #$20
    .a16
    bra @setSize
@clearBlock:
    lda #.loword(Fx_ZeroWord)
    sta a:FxDma::source,y
    sep #$20
    .a8
    lda #.bankbyte(Fx_ZeroWord)
    sta a:FxDma::source+2,y
    lda #$09
    sta a:FxDma::dmap,y
    rep #$20
    .a16
@setSize:
    lda f:data_DCF802,x
    and #$007F
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:FxDma::size,y
    tyx
    jsr Fx_SubmitDmaDescriptor
    ldx z:$05
    inx
    inx
    inx
    dec z:$01
    beq @loc_C130D8
    jmp @nextBlock
@loc_C130D8:
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Frees the palette slots whose bit is set in the mask. In: A = mask.
Fx_FreePalettesByMask:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    sep #$20
    .a8
    sta z:$01
    phx
    dex
    dex
@nextBit:
    inx
    inx
    lsr z:$01
    bcc @loc_C1310C
    ldy a:$0000,x
    beq @nextBit
    phx
    tyx
    jsr Fx_FreePalette
    plx
    stz a:$0000,x
    stz a:$0001,x
    bra @nextBit
@loc_C1310C:
    bne @nextBit
    plx
    pla
    plp
    pld
    rts

sub_C13113:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    lda $0C,s
    sep #$20
    .a8
    sta z:$01
    stx z:$02
    sty z:$04
    lda a:$0000,y
    rep #$20
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    sta z:$08
    ldx #$0020
    lda #$0000
    jsr Fx_AllocFilled
    stx z:$06
    lda #$0008
    sta z:$0A
@loc_C13149:
    stx z:$0C
    lda #$0000
    jsr Fx_AllocPalette
    txa
    ldx z:$0C
    sta a:$0000,x
    inx
    inx
    dec z:$0A
    bne @loc_C13149
    lda #$0008
    sta z:$0A
@loc_C13162:
    stx z:$0C
    lda #$0008
    jsr Fx_AllocPalette
    txa
    ldx z:$0C
    sta a:$0000,x
    inx
    inx
    dec z:$0A
    bne @loc_C13162
    ldx z:$06
    ldy z:$02
    lda z:$01
    and #$00FF
    cmp #$00C0
    bcc @loc_C1318F
    lda a:$0018,x
    sta a:$0000,y
    stz a:$0018,x
    bra @loc_C13198
@loc_C1318F:
    lda a:$0010,x
    sta a:$0000,y
    stz a:$0010,x
@loc_C13198:
    iny
    iny
    sty z:$0C
    lda #$0004
    sta z:$0A
@loc_C131A1:
    ldx z:$08
    lda a:$0018,x
    inx
    stx z:$08
    and #$00FF
    beq @loc_C131C0
    asl a
    clc
    adc z:$06
    tax
    lda a:$0000,x
    beq @loc_C131C0
    sta a:$0000,y
    iny
    iny
    stz a:$0000,x
@loc_C131C0:
    dec z:$0A
    bne @loc_C131A1
    ldy z:$06
    lda #$0010
    sta z:$0A
@loc_C131CB:
    ldx a:$0000,y
    beq @loc_C131D5
    phy
    jsr Fx_FreePalette
    ply
@loc_C131D5:
    iny
    iny
    dec z:$0A
    bne @loc_C131CB
    tsc
    clc
    adc #$000D
    tcs
    plp
    pld
    rts

sub_C131E4:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    lda $0A,s
    sep #$20
    .a8
    stx z:$02
    sty z:$04
    sta z:$01
    rep #$20
    .a16
    lda #$0008
    sta z:$08
@loc_C13201:
    stx z:$06
    lda #$0008
    jsr Fx_AllocPalette
    txa
    ldx z:$06
    sta a:$0000,x
    inx
    inx
    dec z:$08
    bne @loc_C13201
    ldx z:$02
    lda z:$01
    and #$00FF
    cmp #$00C0
    bcc @loc_C1324B
    lda #$00E1
    jsr Fx_FreePalettesByMask
    lda a:$0008,x
    sta a:$0000,x
    lda a:$0002,x
    sta a:$000A,x
    lda a:$0004,x
    sta a:$000C,x
    lda a:$0006,x
    sta a:$000E,x
    stz a:$0002,x
    stz a:$0004,x
    stz a:$0006,x
    stz a:$0008,x
@loc_C1324B:
    lda #$001E
    jsr Fx_FreePalettesByMask
    ldy z:$02
    iny
    iny
    ldx z:$04
    lda a:$0027,x
    and #$00FF
    sta z:$08
@loc_C1325F:
    stx z:$0A
    lda a:$0000,x
    and #$0007
    dec a
    dec a
    asl a
    clc
    adc z:$02
    tax
    lda a:$0008,x
    beq @loc_C1327B
    sta a:$0000,y
    stz a:$0008,x
    iny
    iny
@loc_C1327B:
    lda z:$0A
    clc
    adc #$0008
    tax
    dec z:$08
    bne @loc_C1325F
    ldx z:$02
    lda #$00F0
    jsr Fx_FreePalettesByMask
    tsc
    clc
    adc #$000B
    tcs
    plp
    pld
    rts
