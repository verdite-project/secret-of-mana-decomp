; sound/sound_c30000.s
; C3:0000-C3:06C8
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C3"

.export Sound_Init, Sound_Command

; Cold start of the sound driver: uploads the SPC700 program and the built-in
; sound effects, or, if the driver is already running, just stops everything.
; Called with jsl; preserves all registers.
Sound_Init:
    jmp Sound_InitBody

sub_C30003:
    nop                                 ; filler between the two entry vectors

; Runs the host command in soundCommand with operands soundOperands..+2.
; Called with jsl after the caller stores the command; preserves all registers.
; The command byte is cleared once it is taken (0 = nothing to do).
Sound_Command:
    jmp Sound_CommandBody
    .byte $EA

Sound_UploadSources:
    ; ROM blocks uploaded at cold start (bank $C3), each a length word then data
    .addr .loword(Sound_DriverBlock)
    .addr .loword(Sound_SfxSequenceBlock)
    .addr .loword(Sound_SfxSampleBlock)
    .addr .loword(Sound_SfxDirectoryBlock)
    .addr .loword(Sound_StaticAdsrBlock)
    .addr .loword(Sound_StaticTuningBlock)

Sound_UploadTargets:
    ; ARAM address of each block in Sound_UploadSources
    .word $0200, $2C00, $4800, $1900, $1880, $1800

Sound_TablePointers:
    ; addresses of the song tables; nothing reads this list
    .addr .loword(Sound_SongPointers)
    .addr .loword(Sound_SamplePointers)
    .addr .loword(Sound_SampleLoopOffsets)
    .addr .loword(Sound_SampleAdsr)
    .addr .loword(Sound_SampleTuning)
    .addr .loword(Sound_SongInstruments)

; Body of Sound_Init. Sets DB = $00 and D = $1E00, waits for the IPL ready
; signature $BBAA, then sends the six blocks of Sound_UploadSources with the
; IPL protocol, starts the driver at SOUND_ARAM_DRIVER, clears the variables,
; sets the sample base and the default echo, and returns through Sound_Exit.
Sound_InitBody:
    phb
    phd
    php
    rep #$20
    .a16
    rep #$10
    .i16
    pha
    phx
    phy
    sep #$20
    .a8
    lda #$00
    pha
    plb
    ldx #.loword(soundCommand)
    phx
    pld
    ldx #$BBAA
    ldy #$0800
@waitIplReady:
    cpx a:APUIO0
    beq @uploadDriver
    dey
    bne @waitIplReady
@warmStart:
    ; no IPL signature: driver already running if the sample base is intact and
    ; the last command was STOP_ALL; then close the transfer and stop everything
    ldy z:<soundSampleBase
    beq @uploadDriver
    cpy z:<soundSlotStart
    bne @uploadDriver
    lda #SOUND_CMD_STOP_ALL
    cmp z:<soundCommand
    bne @uploadDriver
    lda #$08
    sta a:APUIO1
    lda #$00
    sta a:APUIO0
    ldx #$00F0
@clearWarm:
    sta a:soundCommand-1,x
    dex
    bne @clearWarm
    ldy z:<soundSampleBase
    sty z:<soundSlotStart
    dec a
    sta z:<soundCurrentSong
    lda #SOUND_CMD_STOP_ALL
    sta z:<soundCommand
    jmp Sound_Dispatch
@uploadDriver:
    ; IPL handshake: wait for $BBAA, send the first block address and $CC
    cpx a:APUIO0
    bne @uploadDriver
    ldx #$0000
    lda f:Sound_UploadTargets
    sta a:APUIO2
    lda f:Sound_UploadTargets+1
    sta a:APUIO3
    lda #$CC
    sta a:APUIO1
    sta a:APUIO0
@loc_C3009C:
    cmp a:APUIO0
    bne @loc_C3009C
@nextBlock:
    lda #$00
    xba
    lda f:Sound_UploadSources,x
    sta z:<soundSrcPtr
    lda f:Sound_UploadSources+1,x
    sta z:<(soundSrcPtr+1)
    lda #^Sound_DriverBlock
    sta z:<(soundSrcPtr+2)
    ldy #$0000
    lda [<soundSrcPtr],y
    clc
    adc #$02
    sta z:<soundBlockEnd
    iny
    lda [<soundSrcPtr],y
    adc #$00
    sta z:<(soundBlockEnd+1)
    iny
@sendByte:
    lda [<soundSrcPtr],y
    sta a:APUIO1
    xba
    sta a:APUIO0
@loc_C300CF:
    cmp a:APUIO0
    bne @loc_C300CF
    inc a
    xba
    iny
    cpy z:<soundBlockEnd
    bne @sendByte
    xba
    inc a
    inc a
    inc a
    bne @loc_C300E2
    inc a
@loc_C300E2:
    inx
    inx
    cpx #$000C
    beq @startDriver
    xba
    lda f:Sound_UploadTargets,x
    sta a:APUIO2
    lda f:Sound_UploadTargets+1,x
    sta a:APUIO3
    xba
    sta a:APUIO1
    sta a:APUIO0
@loc_C300FF:
    cmp a:APUIO0
    bne @loc_C300FF
    bra @nextBlock
@startDriver:
    ; all blocks sent: jump to the driver
    ldy #SOUND_ARAM_DRIVER
    sty a:APUIO2
    xba
    lda #$00
    sta a:APUIO1
    xba
    sta a:APUIO0
@loc_C30116:
    cmp a:APUIO0
    bne @loc_C30116
    xba
    sta a:APUIO0
    ldx #$0100
@clearVariables:
    sta a:soundCommand-1,x              ; clear soundCommand..$1EFF
    dex
    bne @clearVariables
    lda #$FF
    sta z:<soundCurrentSong
    rep #$20
    .a16
    ; song samples go after the built-in sfx samples
    lda f:Sound_SfxSampleBlock
    clc
    adc #SOUND_ARAM_BOOT_SAMPLES
    sta z:<soundSampleBase
    sta z:<soundSlotStart
    ldx #$0800
@loc_C3013D:
    dex
    bne @loc_C3013D
    sep #$20
    .a8
    lda #$00
    sta z:<soundPtrBias
    lda #$C3
    sta z:<(soundPtrBias+1)
    ; default echo delay 2; buffer start = end - delay * $800
    lda #$02
    sta z:<soundEchoDelay
    bne @loc_C30151
    inc a
@loc_C30151:
    asl a
    asl a
    asl a
    eor #$FF
    inc a
    clc
    adc #SOUND_ECHO_BUFFER_END_HI
    sta z:<(soundEchoBufferStart+1)
    stz z:<soundEchoBufferStart
    bra Sound_Exit

; Body of Sound_Command: sets DB = $00, D = $1E00 and dispatches the command.
Sound_CommandBody:
    phb
    phd
    php
    rep #$20
    .a16
    rep #$10
    .i16
    pha
    phx
    phy
    sep #$20
    .a8
    lda #$00
    pha
    plb
    ldx #.loword(soundCommand)
    phx
    pld

; Dispatches soundCommand: 0 returns, $01 loads a song, $70-$7F expands a
; macro, everything else is sent to the driver as is.
Sound_Dispatch:
    sep #$20
    .a8
    lda z:<soundCommand
    stz z:<soundCommand
    beq Sound_Exit
    bmi @send
    cmp #SOUND_CMD_PLAY_SONG
    beq Sound_PlaySong
    cmp #SOUND_CMD_MACRO
    bcs @macro
@send:
    jmp Sound_SendCommand
@macro:
    jmp Sound_ExpandMacro

; Common exit: restores the registers saved by Sound_InitBody/Sound_CommandBody
; and returns to the jsl caller.
Sound_Exit:
    rep #$20
    .a16
    rep #$10
    .i16
    ply
    plx
    pla
    plp
    pld
    plb
    rtl

; PLAY_SONG: operand 1 = song, operand 2 = echo preset (low nibble) and fade
; (high nibble), operand 3 = volume. Does nothing if the song is already playing.
; Saves the current song as the previous one, sends the song number, sets the
; echo, uploads the song data to SOUND_ARAM_SONG, then works out which of the
; song's instruments are already in ARAM, frees the rest, packs the kept samples,
; uploads the missing ones and their tuning, directory and ADSR entries.
; Entered by branch from Sound_Dispatch (C3:0181); leaves through Sound_Exit.
Sound_PlaySong:
    sep #$20
    .a8
    xba
    lda z:<(soundOperands+1)
    and #$0F
    pha
    lda z:<soundOperands
    pha
    plx
    cpx z:<soundCurrentSong
    beq Sound_Exit
    ; music still playing and a fade requested: tell the driver first
    lda a:APUIO2
    beq @saveCurrentSong
    lda z:<(soundOperands+1)
    and #$F0
    beq @saveCurrentSong
    sta a:APUIO1
    lda #SOUND_CMD_MUSIC_FADE_REPORT
@loc_C301B8:
    cmp a:APUIO0
    beq @loc_C301B8
    sta a:APUIO0
@loc_C301C0:
    cmp a:APUIO0
    bne @loc_C301C0
    lda #$00
    sta a:APUIO0
@saveCurrentSong:
    lda z:<soundCurrentSong
    bmi @loc_C301D4
    sta z:<soundPreviousSong
    ldx z:<soundCurrentEcho
    stx z:<(soundPreviousSong+1)
@loc_C301D4:
    lda z:<soundOperands
    sta a:APUIO1
    sta z:<soundCurrentSong
    lda z:<(soundOperands+1)
    sta a:APUIO2
    and #$0F
    sta z:<soundCurrentEcho
    lda z:<(soundOperands+2)
    sta a:APUIO3
    sta z:<soundCurrentVolume
@loc_C301EB:
    lda a:APUIO1
    bne @loc_C301EB
    xba
@loc_C301F1:
    cmp a:APUIO0
    beq @loc_C301F1
    sta a:APUIO0
@loc_C301F9:
    cmp a:APUIO0
    bne @loc_C301F9
    inc a
    xba
    jsr Sound_SendEchoPreset
    lda #$02
    sta a:APUIO1
    lda z:<soundSfxOverwritten
    beq @loc_C3020F
    jsr Sound_ReuploadSfxSequences      ; last song overwrote the sfx sequences: send them again
@loc_C3020F:
    .i16
    ldx #SOUND_ARAM_SONG
    stx a:APUIO2
    xba
    sta a:APUIO0
@loc_C30219:
    cmp a:APUIO0
    bne @loc_C30219
    rep #$20
    .a16
    lda z:<soundCurrentSong
    and #$00FF
    pha
    asl a
    sta z:<soundTemp
    pla
    clc
    adc z:<soundTemp
    tax
    sep #$20
    .a8
    lda f:Sound_SongPointers,x
    sta z:<soundSrcPtr
    lda f:Sound_SongPointers+1,x
    sta z:<(soundSrcPtr+1)
    lda f:Sound_SongPointers+2,x
    sta z:<(soundSrcPtr+2)
    ldy z:<soundSrcPtr
    stz z:<soundSrcPtr
    stz z:<(soundSrcPtr+1)
    lda [<soundSrcPtr],y
    xba
    iny
    bne @loc_C30250
    inc z:<(soundSrcPtr+2)
@loc_C30250:
    lda [<soundSrcPtr],y
    pha
    iny
    bne @loc_C30258
    inc z:<(soundSrcPtr+2)
@loc_C30258:
    xba
    pha
    plx
    stz z:<soundSfxOverwritten
    ; a song this long overruns the sfx sequences at SOUND_ARAM_SFX_TABLE
    cpx #SOUND_SONG_SIZE_LIMIT
    bcc @loc_C30264
    inc z:<soundSfxOverwritten
@loc_C30264:
    lda #$80
    xba
@sendSongWord:
    lda [<soundSrcPtr],y
    sta a:APUIO2
    iny
    bne @loc_C30271
    inc z:<(soundSrcPtr+2)
@loc_C30271:
    lda [<soundSrcPtr],y
    sta a:APUIO3
    iny
    bne @loc_C3027B
    inc z:<(soundSrcPtr+2)
@loc_C3027B:
    xba
    sta a:APUIO0
@loc_C3027F:
    cmp a:APUIO0
    bne @loc_C3027F
    inc a
    bne @loc_C30288
    inc a
@loc_C30288:
    xba
    dex
    dex
    bpl @sendSongWord
    rep #$20
    .a16
    ldx #$0000
@clearLists:
    stz z:<soundSlotKeep,x
    stz z:<soundLoadList,x
    inx
    inx
    cpx #$0020
    bne @clearLists
    ; build the list of instruments the new song wants
    lda z:<(soundCurrentSong-1)
    and #$FF00
    lsr a
    lsr a
    lsr a
    tax
    clc
    adc #$0020
    sta z:<soundListEnd
    lda #.loword(soundWantedInstruments)
    sta z:<soundWantedPtr
    lda #.loword(soundLoadList)
    sta z:<soundLoadPtr
@nextWantedInstrument:
    lda f:Sound_SongInstruments,x
    sta (<soundWantedPtr)
    inc z:<soundWantedPtr
    inc z:<soundWantedPtr
    ldy #$0000
@loc_C302C3:
    cmp a:soundSlotInstrument,y
    beq @loc_C302D7
    iny
    iny
    cpy #$0020
    bne @loc_C302C3
    sta (<soundLoadPtr)
    inc z:<soundLoadPtr
    inc z:<soundLoadPtr
    bra @loc_C302DA
@loc_C302D7:
    sta a:soundSlotKeep,y
@loc_C302DA:
    inx
    inx
    cpx z:<soundListEnd
    bne @nextWantedInstrument
    lda z:<soundLoadList
    bne @loc_C302E7
    jmp @stageTables
@loc_C302E7:
    stz z:<soundBytesNeeded
    sep #$20
    .a8
    ldx #$0000
@loc_C302EE:
    lda z:<soundLoadList,x
    beq @loc_C30333
    phx
    dec a
    rep #$20
    .a16
    and #$00FF
    pha
    asl a
    sta z:<soundTemp
    pla
    clc
    adc z:<soundTemp
    tax
    sep #$20
    .a8
    lda f:Sound_SamplePointers,x
    sta z:<soundSrcPtr
    lda f:Sound_SamplePointers+1,x
    sta z:<(soundSrcPtr+1)
    lda f:Sound_SamplePointers+2,x
    sta z:<(soundSrcPtr+2)
    ldy z:<soundSrcPtr
    stz z:<soundSrcPtr
    stz z:<(soundSrcPtr+1)
    lda [<soundSrcPtr],y
    clc
    adc z:<soundBytesNeeded
    sta z:<soundBytesNeeded
    iny
    bne @loc_C30328
    inc z:<(soundSrcPtr+2)
@loc_C30328:
    lda [<soundSrcPtr],y
    adc z:<(soundBytesNeeded+1)
    sta z:<(soundBytesNeeded+1)
    plx
    inx
    inx
    bra @loc_C302EE
@loc_C30333:
    ldx #$0000
    rep #$20
    .a16
@loc_C30338:
    lda z:<soundSlotInstrument,x
    beq @loc_C30340
    inx
    inx
    bra @loc_C30338
@loc_C30340:
    lda z:<soundSlotStart,x
    clc
    adc z:<soundBytesNeeded
    bcs @loc_C3034E
    cmp z:<soundEchoBufferStart
    bcs @loc_C3034E
    jmp @uploadMissingSamples
@loc_C3034E:
    ldx #$001E
@loc_C30351:
    lda z:<(soundSlotLength+30),x
    bne @loc_C30359
    dex
    dex
    bne @loc_C30351
@loc_C30359:
    stx z:<soundSlotIndex
    ldx #$0000
@loc_C3035E:
    lda z:<soundSlotKeep,x
    beq @loc_C30369
    inx
    inx
    cpx #$0020
    bne @loc_C3035E
@loc_C30369:
    cpx z:<soundSlotIndex
    bne @packKeptSamples
@loc_C3036D:
    stz z:<soundSlotInstrument,x
    inx
    inx
    cpx #$0020
    bne @loc_C3036D
    jmp @uploadMissingSamples
@packKeptSamples:
    ; move the kept samples down to close the gaps
    sep #$20
    .a8
    lda #$07
    sta a:APUIO1
    stz z:<soundXferCounter
    ldy #$0000
    rep #$20
    .a16
@loc_C30387:
    lda a:soundSlotKeep,y
    beq @loc_C30394
@loc_C3038C:
    iny
    iny
    cpy z:<soundSlotIndex
    bne @loc_C30387
    bra @loc_C303F6
@loc_C30394:
    tyx
    bra @loc_C3039B
@loc_C30397:
    lda z:<soundSlotKeep,x
    bne @loc_C303A3
@loc_C3039B:
    inx
    inx
    cpx z:<soundSlotIndex
    bne @loc_C30397
    bra @loc_C303F6
@loc_C303A3:
    stz z:<soundSlotInstrument,x
    stz z:<soundSlotKeep,x
    sta a:soundSlotInstrument,y
    lda z:<soundSlotStart,x
    sta a:APUIO2
    sep #$20
    .a8
    lda z:<soundXferCounter
    sta a:APUIO0
@loc_C303B6:
    cmp a:APUIO0
    bne @loc_C303B6
    inc z:<soundXferCounter
    rep #$20
    .a16
    lda a:soundSlotStart,y
    sta a:APUIO2
    sep #$20
    .a8
    lda z:<soundXferCounter
    sta a:APUIO0
@loc_C303CC:
    cmp a:APUIO0
    bne @loc_C303CC
    inc z:<soundXferCounter
    rep #$20
    .a16
    lda z:<soundSlotLength,x
    sta a:APUIO2
    sta a:soundSlotLength,y
    clc
    adc a:soundSlotStart,y
    sta a:soundSlotStart+2,y
    sep #$20
    .a8
    lda z:<soundXferCounter
    sta a:APUIO0
@loc_C303EB:
    cmp a:APUIO0
    bne @loc_C303EB
    inc z:<soundXferCounter
    rep #$20
    .a16
    bra @loc_C3038C
@loc_C303F6:
    tyx
@loc_C303F7:
    stz z:<soundSlotInstrument,x
    inx
    inx
    cpx #$0020
    bne @loc_C303F7
@uploadMissingSamples:
    ; upload the missing samples after the last kept one
    sep #$20
    .a8
    lda #$03
    sta a:APUIO1
    ldx #$0000
@loc_C3040A:
    lda z:<soundSlotInstrument,x
    beq @loc_C30412
    inx
    inx
    bra @loc_C3040A
@loc_C30412:
    stx z:<soundSlotIndex
    lda z:<soundSlotStart,x
    sta a:APUIO2
    lda z:<(soundSlotStart+1),x
    sta a:APUIO3
    lda #$00
    sta a:APUIO0
@loc_C30423:
    cmp a:APUIO0
    bne @loc_C30423
    inc a
    sta z:<soundXferCounter
    ldx #$0000
@loc_C3042E:
    sep #$20
    lda z:<soundLoadList,x
    bne @loc_C30437
    jmp @stageTables
@loc_C30437:
    ldy z:<soundSlotIndex
    sta a:soundSlotInstrument,y
    phx
    dec a
    rep #$20
    .a16
    and #$00FF
    pha
    asl a
    sta z:<soundTemp
    pla
    clc
    adc z:<soundTemp
    tax
    sep #$20
    .a8
    lda f:Sound_SamplePointers,x
    sta z:<soundSrcPtr
    lda f:Sound_SamplePointers+1,x
    sta z:<(soundSrcPtr+1)
    lda f:Sound_SamplePointers+2,x
    sta z:<(soundSrcPtr+2)
    ldy z:<soundSrcPtr
    stz z:<soundSrcPtr
    stz z:<(soundSrcPtr+1)
    lda [<soundSrcPtr],y
    xba
    iny
    bne @loc_C3046E
    inc z:<(soundSrcPtr+2)
@loc_C3046E:
    lda [<soundSrcPtr],y
    iny
    bne @loc_C30475
    inc z:<(soundSrcPtr+2)
@loc_C30475:
    xba
    rep #$20
    .a16
    pha
    ldx z:<soundSlotIndex
    sta z:<soundSlotLength,x
    clc
    adc z:<soundSlotStart,x
    sta z:<(soundSlotStart+2),x
    inx
    inx
    stx z:<soundSlotIndex
    plx
    sep #$20
    .a8
@sendSampleBytes:
    lda [<soundSrcPtr],y
    sta a:APUIO1
    iny
    bne @loc_C30493
    inc z:<(soundSrcPtr+2)
@loc_C30493:
    lda [<soundSrcPtr],y
    sta a:APUIO2
    iny
    bne @loc_C3049D
    inc z:<(soundSrcPtr+2)
@loc_C3049D:
    lda [<soundSrcPtr],y
    sta a:APUIO3
    iny
    bne @loc_C304A7
    inc z:<(soundSrcPtr+2)
@loc_C304A7:
    lda z:<soundXferCounter
    sta a:APUIO0
@loc_C304AC:
    cmp a:APUIO0
    bne @loc_C304AC
    inc z:<soundXferCounter
    bne @loc_C304B7
    inc z:<soundXferCounter
@loc_C304B7:
    dex
    dex
    dex
    bne @sendSampleBytes
    plx
    inx
    inx
    brl @loc_C3042E
@stageTables:
    ; stage tuning, directory and ADSR entries for the song's instruments
    rep #$20
    .a16
    lda z:<soundWantedInstruments
    bne @loc_C304CB
    jmp @loc_C30592
@loc_C304CB:
    lda #.loword(soundWantedInstruments)
    sta z:<soundListPtr
    lda #.loword(soundTuningBuffer)
    sta z:<soundTuningPtr
    lda #.loword(soundDirectoryBuffer)
    sta z:<soundDirectoryPtr
    lda #.loword(soundAdsrBuffer)
    sta z:<soundAdsrPtr
@loc_C304DF:
    lda (<soundListPtr)
    beq @loc_C30520
    inc z:<soundListPtr
    inc z:<soundListPtr
    ldy #$0000
@loc_C304EA:
    cmp a:soundSlotInstrument,y
    beq @loc_C304F3
    iny
    iny
    bra @loc_C304EA
@loc_C304F3:
    dec a
    asl a
    tax
    lda f:Sound_SampleTuning,x
    sta (<soundTuningPtr)
    inc z:<soundTuningPtr
    inc z:<soundTuningPtr
    lda a:soundSlotStart,y
    sta (<soundDirectoryPtr)
    inc z:<soundDirectoryPtr
    inc z:<soundDirectoryPtr
    clc
    adc f:Sound_SampleLoopOffsets,x
    sta (<soundDirectoryPtr)
    inc z:<soundDirectoryPtr
    inc z:<soundDirectoryPtr
    lda f:Sound_SampleAdsr,x
    sta (<soundAdsrPtr)
    inc z:<soundAdsrPtr
    inc z:<soundAdsrPtr
    bra @loc_C304DF
@loc_C30520:
    sep #$20
    .a8
    lda #$02
    sta a:APUIO1
    ; send the three staged tables (D = $1F00 while they are read)
    ldx #.loword(soundTuningBuffer)
    phx
    pld
    ldx #SOUND_ARAM_SONG_TUNING
    stx a:APUIO2
    lda #$00
    ldx #$FFFE
    bra @loc_C3053E
@loc_C30539:
    ldy z:<soundCommand,x
    sty a:APUIO2
@loc_C3053E:
    sta a:APUIO0
@loc_C30541:
    cmp a:APUIO0
    bne @loc_C30541
    inc a
    inx
    inx
    cpx #$0040
    bne @loc_C30539
    ldx #SOUND_ARAM_SONG_DIRECTORY
    stx a:APUIO2
    lda #$00
    ldx #$FFFE
    bra @loc_C30560
@loc_C3055B:
    ldy z:<(soundSlotInstrument+24),x
    sty a:APUIO2
@loc_C30560:
    sta a:APUIO0
@loc_C30563:
    cmp a:APUIO0
    bne @loc_C30563
    inc a
    inx
    inx
    cpx #$0080
    bne @loc_C3055B
    ldx #SOUND_ARAM_SONG_ADSR
    stx a:APUIO2
    lda #$00
    ldx #$FFFE
    bra @loc_C30582
@loc_C3057D:
    ldy z:<(soundWantedInstruments+22),x
    sty a:APUIO2
@loc_C30582:
    sta a:APUIO0
@loc_C30585:
    cmp a:APUIO0
    bne @loc_C30585
    inc a
    inx
    inx
    cpx #$0040
    bne @loc_C3057D
@loc_C30592:
    sep #$20
    lda #$00
    sta a:APUIO1
    sta a:APUIO0
    jmp Sound_Exit

; Sends soundCommand and its three operands to the driver and waits for the echo.
; STOP_ALL and STOP_MUSIC first save the current song as the previous one and
; mark no song playing. Returns through Sound_Exit.
Sound_SendCommand:
    sep #$20
    .a8
    xba
    lda z:<(soundOperands+2)
    sta a:APUIO3
    lda z:<(soundOperands+1)
    sta a:APUIO2
    lda z:<soundOperands
    sta a:APUIO1
    xba
@loc_C305B2:
    cmp a:APUIO0
    beq @loc_C305B2
    sta a:APUIO0
    cmp #SOUND_CMD_STOP_ALL
    bcc @waitEcho
    cmp #SOUND_CMD_STOP_SFX
    bcs @waitEcho
    xba
    lda z:<soundCurrentSong
    bmi @loc_C305CD
    sta z:<soundPreviousSong
    ldx z:<soundCurrentEcho
    stx z:<(soundPreviousSong+1)
@loc_C305CD:
    lda #$FF
    sta z:<soundCurrentSong
    xba
@waitEcho:
    cmp a:APUIO0
    bne @waitEcho
    lda #$00
    sta a:APUIO0
    jmp Sound_Exit

; Unreferenced: computes an offset from $1E15 and $1EFA. No caller in the ROM.
sub_C305DF:
    php
    rep #$20
    .a16
    pha
    lda z:<(soundSrcPtr+1)
    and #$FF80
    sec
    sbc z:<soundPtrBias
    clc
    adc z:<(soundSrcPtr+1)
    sta z:<(soundSrcPtr+1)
    pla
    plp
    rts

; Command $70-$7F: replaces the command and operand 2 with the pair stored in
; Sound_CommandMacros for that id and dispatches it again.
Sound_ExpandMacro:
    rep #$20
    .a16
    and #$000F
    asl a
    asl a
    tax
    lda f:Sound_CommandMacros+2,x
    sta z:<(soundOperands+1)
    lda f:Sound_CommandMacros,x
    sta z:<soundCommand
    jmp Sound_Dispatch

; Sends the echo preset selected by soundOperands+1 (low nibble) from Sound_EchoPresets:
; delay, feedback, volume and FIR set. Changes the echo buffer start, and the
; sample slots that now overlap the buffer, when the delay differs from soundEchoDelay.
Sound_SendEchoPreset:
    php
    sep #$20
    .a8
    lda #$00
    pha
    lda z:<(soundOperands+1)
    and #$0F
    asl a
    asl a
    pha
    plx
    lda f:Sound_EchoPresets,x
    sta a:APUIO2
    cmp z:<soundEchoDelay
    beq @loc_C30651
    sta z:<soundEchoDelay
    lda z:<soundEchoDelay
    bne @loc_C3062A
    inc a
@loc_C3062A:
    asl a
    asl a
    asl a
    eor #$FF
    inc a
    clc
    adc #SOUND_ECHO_BUFFER_END_HI
    sta z:<(soundEchoBufferStart+1)
    txy
    .i16
    ldx #$0000
@loc_C30639:
    lda z:<(soundSlotStart+3),x
    cmp z:<(soundEchoBufferStart+1)
    bcs @loc_C30648
    inx
    inx
    cpx #$0020
    bne @loc_C30639
    bra @loc_C30650
@loc_C30648:
    stz z:<soundSlotInstrument,x
    inx
    cpx #$0020
    bne @loc_C30648
@loc_C30650:
    tyx
@loc_C30651:
    lda f:Sound_EchoPresets+1,x
    sta a:APUIO3
    xba
    sta a:APUIO0
@loc_C3065C:
    cmp a:APUIO0
    bne @loc_C3065C
    inc a
    xba
    lda f:Sound_EchoPresets+2,x
    sta a:APUIO2
    lda f:Sound_EchoPresets+3,x
    sta a:APUIO3
    xba
    sta a:APUIO0
@loc_C30675:
    cmp a:APUIO0
    bne @loc_C30675
    inc a
    xba
    plp
    rts

; Uploads Sound_SfxSequenceBlock again to SOUND_ARAM_SFX_TABLE (a long song
; overwrote it).
Sound_ReuploadSfxSequences:
    php
    sep #$20
    .a8
    .i16
    ldx #SOUND_ARAM_SFX_TABLE
    stx a:APUIO2
    xba
    sta a:APUIO0
@loc_C3068B:
    cmp a:APUIO0
    bne @loc_C3068B
    inc a
    xba
    ldx #$0000
    lda f:Sound_SfxSequenceBlock
    sta z:<soundBlockEnd
    lda f:Sound_SfxSequenceBlock+1
    sta z:<(soundBlockEnd+1)
@loc_C306A1:
    lda f:Sound_SfxSequenceBlock+2,x
    sta a:APUIO2
    lda f:Sound_SfxSequenceBlock+3,x
    sta a:APUIO3
    inx
    inx
    xba
    sta a:APUIO0
@loc_C306B5:
    cmp a:APUIO0
    bne @loc_C306B5
    inc a
    bne @loc_C306BE
    inc a
@loc_C306BE:
    xba
    cpx z:<soundBlockEnd
    bne @loc_C306A1
    lda #$00
    xba
    plp
    rts
