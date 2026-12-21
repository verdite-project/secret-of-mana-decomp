; sound/driver.s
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
@vectorPadding:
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

; Body of Sound_Init. Sets DB = $00 and D = $1E00 and waits up to $800 polls for the IPL
; signature $BBAA. Without it, when soundSampleBase is set and equals soundSlotStart and
; soundCommand holds SOUND_CMD_STOP_ALL (stored by the caller; driver still running), it clears $1E00-$1EEF
; and dispatches SOUND_CMD_STOP_ALL. Otherwise it sends the six blocks of
; Sound_UploadSources with the IPL protocol, starts the driver at SOUND_ARAM_DRIVER,
; clears soundCommand..$1EFF, sets the sample base and the default echo, and returns
; through Sound_Exit.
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
    ; soundCommand holds SOUND_CMD_STOP_ALL; then close the transfer and stop everything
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
@waitHandshake:
    cmp a:APUIO0
    bne @waitHandshake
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
@waitByteAck:
    cmp a:APUIO0
    bne @waitByteAck
    inc a
    xba
    iny
    cpy z:<soundBlockEnd
    bne @sendByte
    xba
    inc a
    inc a
    inc a
    bne @nextTarget
    inc a
@nextTarget:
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
@waitBlockAck:
    cmp a:APUIO0
    bne @waitBlockAck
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
@waitStartAck:
    cmp a:APUIO0
    bne @waitStartAck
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
@settleDelay:
    dex
    bne @settleDelay
    sep #$20
    .a8
    lda #$00
    sta z:<soundPtrBias
    lda #$C3
    sta z:<(soundPtrBias+1)
    ; default echo delay 2; buffer start = end - delay * $800
    lda #$02
    sta z:<soundEchoDelay
    bne @echoStart
    inc a
@echoStart:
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

; SOUND_CMD_PLAY_SONG: operand 1 = song, operand 2 = echo preset (low nibble) and fade
; (high nibble), operand 3 = volume. Does nothing when song and echo preset both equal
; the current ones. Saves the current song as the previous one, sends the song number,
; sets the echo, uploads the song data to SOUND_ARAM_SONG (and the sfx sequences again
; when the last song overran them), then lists the song's 16 instruments, keeping the
; slots already loaded. Only when the missing samples do not fit after the loaded ones
; are the unkept slots dropped and the kept samples packed down (no second fit check).
; Uploads the missing samples and their tuning, directory and ADSR entries.
; Entered by branch from Sound_Dispatch; leaves through Sound_Exit.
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
@waitPortFree:
    cmp a:APUIO0
    beq @waitPortFree
    sta a:APUIO0
@waitFadeAck:
    cmp a:APUIO0
    bne @waitFadeAck
    lda #$00
    sta a:APUIO0
@saveCurrentSong:
    lda z:<soundCurrentSong
    bmi @sendSong
    sta z:<soundPreviousSong
    ldx z:<soundCurrentEcho
    stx z:<(soundPreviousSong+1)
@sendSong:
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
@waitDriverIdle:
    lda a:APUIO1
    bne @waitDriverIdle
    xba
@waitPortChange:
    cmp a:APUIO0
    beq @waitPortChange
    sta a:APUIO0
@waitSongAck:
    cmp a:APUIO0
    bne @waitSongAck
    inc a
    xba
    jsr Sound_SendEchoPreset
    lda #$02
    sta a:APUIO1
    lda z:<soundSfxOverwritten
    beq @startSongUpload
    jsr Sound_ReuploadSfxSequences      ; last song overwrote the sfx sequences: send them again
@startSongUpload:
    .i16
    ldx #SOUND_ARAM_SONG
    stx a:APUIO2
    xba
    sta a:APUIO0
@waitUploadAck:
    cmp a:APUIO0
    bne @waitUploadAck
    rep #$20
    .a16
    lda z:<soundCurrentSong
    and #$00FF
    pha
    asl a
    sta z:<songMulPartial
    pla
    clc
    adc z:<songMulPartial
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
    bne @readSizeHigh
    inc z:<(soundSrcPtr+2)
@readSizeHigh:
    lda [<soundSrcPtr],y
    pha
    iny
    bne @checkSize
    inc z:<(soundSrcPtr+2)
@checkSize:
    xba
    pha
    plx
    stz z:<soundSfxOverwritten
    ; a song this long overruns the sfx sequences at SOUND_ARAM_SFX_TABLE
    cpx #SOUND_SONG_SIZE_LIMIT
    bcc @startCounter
    inc z:<soundSfxOverwritten
@startCounter:
    lda #$80
    xba
@sendSongWord:
    lda [<soundSrcPtr],y
    sta a:APUIO2
    iny
    bne @readHighByte
    inc z:<(soundSrcPtr+2)
@readHighByte:
    lda [<soundSrcPtr],y
    sta a:APUIO3
    iny
    bne @sendWord
    inc z:<(soundSrcPtr+2)
@sendWord:
    xba
    sta a:APUIO0
@waitWordAck:
    cmp a:APUIO0
    bne @waitWordAck
    inc a
    bne @nextWord
    inc a
@nextWord:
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
@findLoadedLoop:
    cmp a:soundSlotInstrument,y
    beq @keepSlot
    iny
    iny
    cpy #$0020
    bne @findLoadedLoop
    sta (<soundLoadPtr)
    inc z:<soundLoadPtr
    inc z:<soundLoadPtr
    bra @nextInstrument
@keepSlot:
    sta a:soundSlotKeep,y
@nextInstrument:
    inx
    inx
    cpx z:<soundListEnd
    bne @nextWantedInstrument
    lda z:<soundLoadList
    bne @sumSizes
    jmp @stageTables
@sumSizes:
    stz z:<soundBytesNeeded
    sep #$20
    .a8
    ldx #$0000
@sizeLoop:
    lda z:<soundLoadList,x
    beq @findFreeSlot
    phx
    dec a
    rep #$20
    .a16
    and #$00FF
    pha
    asl a
    sta z:<songMulPartial
    pla
    clc
    adc z:<songMulPartial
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
    bne @addHighByte
    inc z:<(soundSrcPtr+2)
@addHighByte:
    lda [<soundSrcPtr],y
    adc z:<(soundBytesNeeded+1)
    sta z:<(soundBytesNeeded+1)
    plx
    inx
    inx
    bra @sizeLoop
@findFreeSlot:
    ldx #$0000
    rep #$20
    .a16
@freeSlotLoop:
    lda z:<soundSlotInstrument,x
    beq @checkFits
    inx
    inx
    bra @freeSlotLoop
@checkFits:
    lda z:<soundSlotStart,x
    clc
    adc z:<soundBytesNeeded
    bcs @noRoom
    cmp z:<soundEchoBufferStart
    bcs @noRoom
    jmp @uploadMissingSamples
@noRoom:
    ldx #$001E
@lastKeptLoop:
    lda z:<(soundSlotKeep-2),x
    bne @storeLastSlot
    dex
    dex
    bne @lastKeptLoop
@storeLastSlot:
    stx z:<soundSlotIndex
    ldx #$0000
@firstGapLoop:
    lda z:<soundSlotKeep,x
    beq @checkGap
    inx
    inx
    cpx #$0020
    bne @firstGapLoop
@checkGap:
    cpx z:<soundSlotIndex
    bne @packKeptSamples
@clearTailLoop:
    stz z:<soundSlotInstrument,x
    inx
    inx
    cpx #$0020
    bne @clearTailLoop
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
@packLoop:
    lda a:soundSlotKeep,y
    beq @gapFound
@nextPackSlot:
    iny
    iny
    cpy z:<soundSlotIndex
    bne @packLoop
    bra @packDone
@gapFound:
    tyx
    bra @nextKept
@findKeptLoop:
    lda z:<soundSlotKeep,x
    bne @moveSample
@nextKept:
    inx
    inx
    cpx z:<soundSlotIndex
    bne @findKeptLoop
    bra @packDone
@moveSample:
    stz z:<soundSlotInstrument,x
    stz z:<soundSlotKeep,x
    sta a:soundSlotInstrument,y
    lda z:<soundSlotStart,x
    sta a:APUIO2
    sep #$20
    .a8
    lda z:<soundXferCounter
    sta a:APUIO0
@waitSourceAck:
    cmp a:APUIO0
    bne @waitSourceAck
    inc z:<soundXferCounter
    rep #$20
    .a16
    lda a:soundSlotStart,y
    sta a:APUIO2
    sep #$20
    .a8
    lda z:<soundXferCounter
    sta a:APUIO0
@waitDestAck:
    cmp a:APUIO0
    bne @waitDestAck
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
@waitLengthAck:
    cmp a:APUIO0
    bne @waitLengthAck
    inc z:<soundXferCounter
    rep #$20
    .a16
    bra @nextPackSlot
@packDone:
    tyx
@clearRestLoop:
    stz z:<soundSlotInstrument,x
    inx
    inx
    cpx #$0020
    bne @clearRestLoop
@uploadMissingSamples:
    ; upload the missing samples after the last kept one
    sep #$20
    .a8
    lda #$03
    sta a:APUIO1
    ldx #$0000
@findEndLoop:
    lda z:<soundSlotInstrument,x
    beq @startUpload
    inx
    inx
    bra @findEndLoop
@startUpload:
    stx z:<soundSlotIndex
    lda z:<soundSlotStart,x
    sta a:APUIO2
    lda z:<(soundSlotStart+1),x
    sta a:APUIO3
    lda #$00
    sta a:APUIO0
@waitUploadStartAck:
    cmp a:APUIO0
    bne @waitUploadStartAck
    inc a
    sta z:<soundXferCounter
    ldx #$0000
@sampleLoop:
    sep #$20
    lda z:<soundLoadList,x
    bne @uploadSample
    jmp @stageTables
@uploadSample:
    ldy z:<soundSlotIndex
    sta a:soundSlotInstrument,y
    phx
    dec a
    rep #$20
    .a16
    and #$00FF
    pha
    asl a
    sta z:<songMulPartial
    pla
    clc
    adc z:<songMulPartial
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
    bne @readLengthHigh
    inc z:<(soundSrcPtr+2)
@readLengthHigh:
    lda [<soundSrcPtr],y
    iny
    bne @recordSlot
    inc z:<(soundSrcPtr+2)
@recordSlot:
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
    bne @secondByte
    inc z:<(soundSrcPtr+2)
@secondByte:
    lda [<soundSrcPtr],y
    sta a:APUIO2
    iny
    bne @thirdByte
    inc z:<(soundSrcPtr+2)
@thirdByte:
    lda [<soundSrcPtr],y
    sta a:APUIO3
    iny
    bne @sendTriple
    inc z:<(soundSrcPtr+2)
@sendTriple:
    lda z:<soundXferCounter
    sta a:APUIO0
@waitTripleAck:
    cmp a:APUIO0
    bne @waitTripleAck
    inc z:<soundXferCounter
    bne @nextTriple
    inc z:<soundXferCounter
@nextTriple:
    dex
    dex
    dex
    bne @sendSampleBytes
    plx
    inx
    inx
    brl @sampleLoop
@stageTables:
    ; stage tuning, directory and ADSR entries for the song's instruments
    rep #$20
    .a16
    lda z:<soundWantedInstruments
    bne @stageEntries
    jmp @finish
@stageEntries:
    lda #.loword(soundWantedInstruments)
    sta z:<soundListPtr
    lda #.loword(soundTuningBuffer)
    sta z:<soundTuningPtr
    lda #.loword(soundDirectoryBuffer)
    sta z:<soundDirectoryPtr
    lda #.loword(soundAdsrBuffer)
    sta z:<soundAdsrPtr
@stageLoop:
    lda (<soundListPtr)
    beq @sendTables
    inc z:<soundListPtr
    inc z:<soundListPtr
    ldy #$0000
@findSlotLoop:
    cmp a:soundSlotInstrument,y
    beq @stageEntry
    iny
    iny
    bra @findSlotLoop
@stageEntry:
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
    bra @stageLoop
@sendTables:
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
    bra @sendTuningWord
@tuningLoop:
    ldy z:<soundTuningBuffer,x
    sty a:APUIO2
@sendTuningWord:
    sta a:APUIO0
@waitTuningAck:
    cmp a:APUIO0
    bne @waitTuningAck
    inc a
    inx
    inx
    cpx #$0040
    bne @tuningLoop
    ldx #SOUND_ARAM_SONG_DIRECTORY
    stx a:APUIO2
    lda #$00
    ldx #$FFFE
    bra @sendDirectoryWord
@directoryLoop:
    ldy z:<soundDirectoryBuffer,x
    sty a:APUIO2
@sendDirectoryWord:
    sta a:APUIO0
@waitDirectoryAck:
    cmp a:APUIO0
    bne @waitDirectoryAck
    inc a
    inx
    inx
    cpx #$0080
    bne @directoryLoop
    ldx #SOUND_ARAM_SONG_ADSR
    stx a:APUIO2
    lda #$00
    ldx #$FFFE
    bra @sendAdsrWord
@adsrLoop:
    ldy z:<soundAdsrBuffer,x
    sty a:APUIO2
@sendAdsrWord:
    sta a:APUIO0
@waitAdsrAck:
    cmp a:APUIO0
    bne @waitAdsrAck
    inc a
    inx
    inx
    cpx #$0040
    bne @adsrLoop
@finish:
    sep #$20
    lda #$00
    sta a:APUIO1
    sta a:APUIO0
    jmp Sound_Exit

; Sends soundCommand and its three operands to the driver and waits for the echo.
; SOUND_CMD_STOP_ALL and SOUND_CMD_STOP_MUSIC, once sent, also save the current song as the
; previous one and mark no song playing. Returns through Sound_Exit.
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
@waitPortChange:
    cmp a:APUIO0
    beq @waitPortChange
    sta a:APUIO0
    cmp #SOUND_CMD_STOP_ALL
    bcc @waitEcho
    cmp #SOUND_CMD_STOP_SFX
    bcs @waitEcho
    xba
    lda z:<soundCurrentSong
    bmi @markNoSong
    sta z:<soundPreviousSong
    ldx z:<soundCurrentEcho
    stx z:<(soundPreviousSong+1)
@markNoSong:
    lda #$FF
    sta z:<soundCurrentSong
    xba
@waitEcho:
    cmp a:APUIO0
    bne @waitEcho
    lda #$00
    sta a:APUIO0
    jmp Sound_Exit

; Unreferenced: soundSrcPtr+1 += (soundSrcPtr+1 & $FF80) - soundPtrBias; keeps A and P. No caller in the ROM.
Unused_Sound_RebaseSrcPtr:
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

; Command $70-$7F: replaces the command and its three operands with the 4-byte entry of
; Sound_CommandMacros for that id (low nibble * 4) and dispatches it again.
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
; In: B (high byte of A) = next APUIO0 handshake value, sent with each of the two port writes;
; returned advanced by 2 (caller sets it with inc a / xba). Out: X = preset index * 4; Y changed
; when the delay changed; P (widths) restored.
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
    beq @sendPreset
    sta z:<soundEchoDelay
    lda z:<soundEchoDelay
    bne @computeStart
    inc a
@computeStart:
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
@overlapLoop:
    lda z:<(soundSlotStart+3),x
    cmp z:<(soundEchoBufferStart+1)
    bcs @dropLoop
    inx
    inx
    cpx #$0020
    bne @overlapLoop
    bra @restoreIndex
@dropLoop:
    stz z:<soundSlotInstrument,x
    inx
    cpx #$0020
    bne @dropLoop
@restoreIndex:
    tyx
@sendPreset:
    lda f:Sound_EchoPresets+1,x
    sta a:APUIO3
    xba
    sta a:APUIO0
@waitFirstAck:
    cmp a:APUIO0
    bne @waitFirstAck
    inc a
    xba
    lda f:Sound_EchoPresets+2,x
    sta a:APUIO2
    lda f:Sound_EchoPresets+3,x
    sta a:APUIO3
    xba
    sta a:APUIO0
@waitSecondAck:
    cmp a:APUIO0
    bne @waitSecondAck
    inc a
    xba
    plp
    rts

; Uploads Sound_SfxSequenceBlock again to SOUND_ARAM_SFX_TABLE (a long song
; overwrote it).
; In: B (high byte of A) = next APUIO0 handshake value; X 16-bit. Out: A low byte = the next
; handshake value, high byte 0 (so the caller's xba sends 0 next); X changed; P restored.
Sound_ReuploadSfxSequences:
    php
    sep #$20
    .a8
    .i16
    ldx #SOUND_ARAM_SFX_TABLE
    stx a:APUIO2
    xba
    sta a:APUIO0
@waitStartAck:
    cmp a:APUIO0
    bne @waitStartAck
    inc a
    xba
    ldx #$0000
    lda f:Sound_SfxSequenceBlock
    sta z:<soundBlockEnd
    lda f:Sound_SfxSequenceBlock+1
    sta z:<(soundBlockEnd+1)
@wordLoop:
    lda f:Sound_SfxSequenceBlock+2,x
    sta a:APUIO2
    lda f:Sound_SfxSequenceBlock+3,x
    sta a:APUIO3
    inx
    inx
    xba
    sta a:APUIO0
@waitWordAck:
    cmp a:APUIO0
    bne @waitWordAck
    inc a
    bne @nextWord
    inc a
@nextWord:
    xba
    cpx z:<soundBlockEnd
    bne @wordLoop
    lda #$00
    xba
    plp
    rts
