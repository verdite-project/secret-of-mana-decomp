; Commands from the 65816: song start, sound effects, data transfer.

; Check CPUIO0 for a command from the 65816.  The command and its operands are latched
; into hostCmd, the command byte is echoed on CPUIO0 as the acknowledge, and the routine
; waits until the 65816 writes something else (0, or the next byte of a longer exchange).
Host_Poll:
        mov x, CPUIO0
        beq @done
        movw ya, CPUIO2                 ; latch the command and its operands
        movw hostCmd+2, ya
        movw ya, CPUIO0
        movw hostCmd, ya
        cmp a, #HOSTCMD_VOLUME_REPORT   ; command $83: operand to CPUIO1 at once (the 65816 waits for 0 there)
        bne @acknowledge
        mov CPUIO1, y
@acknowledge:
        mov CPUIO0, a                   ; acknowledge: echo the command
@waitRelease:
        cmp a, CPUIO0                   ; wait for the 65816 to change CPUIO0
        beq @waitRelease
        mov x, a
        bpl @lowCommand
        cmp x, #HOSTCMD_TRANSFER
        bne @highCommand
        jmp Xfer_Begin

@highCommand:
        mov CPUIO0, #$00                ; $80-$FF
        jmp Host_DispatchCommand

@lowCommand:
        cmp x, #HOSTCMD_PLAY_SONG
        beq Host_PlaySong
        mov CPUIO0, #$00
        cmp x, #HOSTCMD_PLAY_SFX
        bne @builtin
        jmp Host_PlaySfx

@builtin:
        cmp x, #HOSTCMD_BUILTIN_SFX
        bcc @done
        cmp x, #HOSTCMD_BUILTIN_SFX+$10
        bcs @done
        jmp Host_PlayBuiltinSfx

@done:
        ret

; Command $01: load and start a song.  Two more handshakes deliver the echo preset,
; then Xfer_Begin receives the song (to songHeader), samples and instrument tables.
; hostCmd+2 high nibble = fade-in time, hostCmd+3 = start volume / target volume nibbles.
Host_PlaySong:
        mov a, #$FF                     ; key off every voice
        mov y, #DSP_KOF
        call Dsp_Write
        mov CONTROL, #$00
        mov T0DIV, #$40                 ; one 8 ms tick for the voices to release
        mov CONTROL, #$01
        mov a, T0OUT
@waitTick:
        mov a, T0OUT
        beq @waitTick
        mov CONTROL, #$00
        mov T0DIV, #TICK_DIVIDER
        mov CONTROL, #$01
        mov x, CPUIO0                   ; handshake 1: CPUIO2 = echo delay, CPUIO3 = echo volume
        mov a, CPUIO2
        and a, #$0F
        mov echoDelay, a
        mov a, CPUIO3
        mov echoVolume, a
        mov CPUIO0, x
@waitEcho1:
        cmp x, CPUIO0
        beq @waitEcho1
        mov x, CPUIO0                   ; handshake 2: CPUIO2 = echo feedback, CPUIO3 = FIR preset
        movw ya, CPUIO2
        mov echoFeedback, a
        mov echoFirPreset, y
        mov CPUIO0, x
@waitEcho2:
        cmp x, CPUIO0
        beq @waitEcho2
        call Echo_Stop
        call Xfer_Begin                 ; the song, missing samples and the instrument tables
        mov a, #$00
        mov y, a
        movw musicChans, ya
        movw musicEchoBits, ya
        movw musicNoiseBits, ya
        movw musicPitchModBits, ya
        mov echoBits, a
        mov noiseBits, a
        mov pitchModBits, a
        clr1 flags.FLAG_FAST
        movw keyOnBits, ya
        mov tempoScale+1, a
        set1 tempoScale+1.7
        mov tempoScaleFade, a
        mov pitchScale+1, a
        set1 pitchScale+1.7
        mov pitchScaleFade, a
        movw volumeDirty, ya
        movw musicTieBits, ya
        mov signalBits, a
        movw pausedChans, ya
        mov tempo+1, #$01
        mov tempoCounter, #$FF
        mov groupVolume, #$FF
        bbs flags.FLAG_METER, @startEcho ; the level meter keeps its mute bits
        mov muteBits, a
@startEcho:
        call Echo_Start
        bbc seqByte.3, @start           ; transfer closed with mode byte 8: no song to start
        jmp @restart

@start:
        mov x, #$10                     ; copy the 8 track pointers of the header
@copyTracks:
        mov a, songHeader+1+x
        mov chanSeqPtr-1+x, a
        dec x
        bne @copyTracks
        mov a, songHeader
        mov songAddrDelta, a
        mov a, songHeader+1
        mov songAddrDelta+1, a
        mov a, #<songData               ; songAddrDelta = songData - base
        mov y, #>songData
        subw ya, songAddrDelta
        movw songAddrDelta, ya
        mov x, #$0E
        mov chanBit, #$80
        mov a, songHeader+18            ; tracks that point at the end address are unused
        mov y, songHeader+19
        movw scratch, ya
@trackLoop:
        mov a, chanSeqPtr+x
        mov y, chanSeqPtr+1+x
        cmpw ya, scratch
        beq @trackNext
        or musicChans, chanBit
        addw ya, songAddrDelta
        mov chanSeqPtr+x, a
        mov chanSeqPtr+1+x, y
        mov a, #$FF
        mov groupExempt, a
        call Chan_Reset
@trackNext:
        dec x
        dec x
        lsr chanBit
        bne @trackLoop
        mov a, hostCmd+3                ; musicVolume = high nibble of operand 3, x17
        and a, #$F0
        xcn a
        mov y, #$11
        mul ya
        mov musicVolume+1, a
        mov a, hostCmd+2                ; then fade to its low nibble; length = high nibble of operand 2
        and a, #$F0
        mov hostCmd+1, a
        mov a, hostCmd+3
        and a, #$0F
        or a, hostCmd+1
        mov hostCmd+1, a
        mov a, #$81
        mov hostCmd, a
        call HostCmd_MusicVolume
@restart:
        mov x, #$FF                     ; back to the main loop with an empty stack
        mov sp, x
        mov a, T0OUT
        jmp Driver_MainLoop

; Clear the per-note and per-song effect state of channel X.
Chan_Reset:
        mov a, x                        ; no open loop: level = channel * 4
        asl a
        mov chanLoopLevel+x, a
        mov a, #$00
        mov chanSlideNotes+x, a
        mov chanSlideStep+x, a
        mov chanSlideStep+1+x, a
        mov chanVibratoDepth+x, a
        mov chanTremoloDepth+x, a
        mov chanPanSweepDepth+x, a
        mov chanPanSweep+x, a
        mov chanPanSweep+1+x, a
        mov chanDetune+x, a
        mov chanTranspose+x, a
        mov chanVolumeFade+x, a
        inc a
        mov chanTicksLeft+x, a          ; 1 tick: the first note is read on the next tick
        ret

; Command $02: play sound effect hostCmd+1.  An effect has one or two voice sequences;
; two-voice effects take two neighbouring voices (searched from voice 6/7 downward).
Host_PlaySfx:
        mov workPtr, hostCmd+1          ; workPtr = sfxTable + number * 4
        mov workPtr+1, #$00
        asl workPtr
        rol workPtr+1
        asl workPtr
        rol workPtr+1
        mov a, #<sfxTable
        mov y, #>sfxTable
        addw ya, workPtr
        movw workPtr, ya
        mov x, #$00
        mov y, #$01                     ; high byte of the first voice pointer
        mov a, [workPtr]+y
        bne @hasFirst
        mov y, #$03                     ; high byte of the second voice pointer
        mov a, [workPtr]+y
        beq @done
        dec y
        bra @single

@hasFirst:
        mov y, #$03
        mov a, [workPtr]+y
        bne @pair
        mov y, #$00
@single:
        mov a, [workPtr]+y
        mov sfxStart, a
        inc y
        mov a, [workPtr]+y
        mov sfxStart+1, a
        jmp Sfx_StartSingle

@done:
        ret

@pair:
        mov chanBit, #$40
        mov x, #SFX_CHANNELS+12
        call Sfx_FindPlaying
        mov a, y
        beq @pairNew
        cmp x, #SFX_CHANNELS
        beq @pairStart
        lsr chanBit
        dec x
        dec x
        bra @pairStart

@pairNew:
        cmp sfxChans, #$FE              ; voices 1-7 all busy
        bcc @pairSearch
        ret

@pairSearch:
        mov chanBit, #$40
        mov x, #SFX_CHANNELS+12
@pairLoop:
        mov a, chanBit                  ; two free neighbours, from voices 6+7 down
        and a, sfxChans
        bne @pairNext
        mov a, chanBit
        asl a
        and a, sfxChans
        beq @pairStart
@pairNext:
        dec x
        dec x
        lsr chanBit
        bne @pairLoop
        ret

@pairStart:
        mov a, chanBit                  ; key off both voices and clear their state
        asl chanBit
        or a, chanBit
        tset1 keyOffBits
        tclr1 keyOnBits
        tclr1 volumeDirty
        tclr1 pitchDirty
        tclr1 echoBits
        tclr1 pitchModBits
        tclr1 noiseBits
        tclr1 sfxEchoBits
        tclr1 sfxPitchModBits
        tclr1 sfxNoiseBits
        tclr1 sfxTieBits
        tset1 sfxChans
        inc x
        inc x
        mov a, x
        lsr a
        and a, #$07
        mov y, a
        mov a, hostCmd+1                ; both voices carry the effect number
        mov sfxVoiceId+y, a
        mov sfxVoiceId-1+y, a
        push x
        call Sfx_SetupPan
        pop x
        mov y, #$03                     ; second voice pointer to the upper voice, first to the lower
@pairInit:
        mov a, [workPtr]+y
        mov chanSeqPtr+1+x, a
        dec y
        mov a, [workPtr]+y
        mov chanSeqPtr+x, a
        call Chan_Reset
        inc chanTicksLeft+x             ; 2 ticks before the first note
        mov a, #$64                     ; volume 100
        mov chanVolume+1+x, a
        mov a, hostCmd+3                ; pan start, fade length and step from Sfx_SetupPan
        mov chanPan+1+x, a
        mov a, hostCmd+2
        mov chanPanFade+x, a
        mov a, hostCmd
        mov chanPanStep+x, a
        mov a, hostCmd+1
        mov chanPanStep+1+x, a
        push y
        mov a, #$04                     ; instrument slot 4 until the sequence selects one
        call SeqCmd_Instrument
        pop y
        dec x
        dec x
        lsr chanBit
        dec y
        bpl @pairInit
        ret

; Commands $10-$1F: play one of the sequences built into the driver.
Host_PlayBuiltinSfx:
        mov a, x
        and a, #$0F
        asl a
        mov y, a
        mov a, BuiltinSfx_Pointers+1+y
        bne @start
        ret

@start:
        mov sfxStart+1, a
        mov a, BuiltinSfx_Pointers+y
        mov sfxStart, a
        mov hostCmd+1, #$FE             ; number $FE, restart allowed, centre pan
        mov hostCmd+2, #$0F
        mov hostCmd+3, #$80

; Start a one-voice sound effect at sfxStart on the highest free voice.
Sfx_StartSingle:
        mov chanBit, #$80
        mov x, #SFX_CHANNELS+14
        call Sfx_FindPlaying
        mov a, y
        bne @start
        cmp sfxChans, #$FF              ; all 8 voices busy
        beq @done
        mov chanBit, #$80
        mov x, #SFX_CHANNELS+14
@search:
        mov a, chanBit                  ; highest free voice
        and a, sfxChans
        beq @start
        dec x
        dec x
        lsr chanBit
        bra @search

@start:
        mov a, chanBit
        tset1 keyOffBits
        tclr1 keyOnBits
        tclr1 volumeDirty
        tclr1 pitchDirty
        tclr1 echoBits
        tclr1 pitchModBits
        tclr1 noiseBits
        tclr1 sfxEchoBits
        tclr1 sfxPitchModBits
        tclr1 sfxNoiseBits
        tclr1 sfxTieBits
        tset1 sfxChans
        mov a, x
        lsr a
        and a, #$07
        mov y, a
        mov a, hostCmd+1
        mov sfxVoiceId+y, a
        push x
        call Sfx_SetupPan
        pop x
        movw ya, sfxStart
        mov chanSeqPtr+x, a
        mov chanSeqPtr+1+x, y
        call Chan_Reset
        inc chanTicksLeft+x
        mov a, #$04
        call SeqCmd_Instrument
        mov a, #$64
        mov chanVolume+1+x, a
        mov a, hostCmd+3
        mov chanPan+1+x, a
        mov a, hostCmd+2
        mov chanPanFade+x, a
        mov a, hostCmd
        mov chanPanStep+x, a
        mov a, hostCmd+1
        mov chanPanStep+1+x, a
@done:
        ret

; Turn the pan operands of the sound-effect command into start pan (hostCmd+3),
; fade length (hostCmd+2) and pan step (hostCmd, hostCmd+1).
Sfx_SetupPan:
        mov a, hostCmd+3                ; low nibble of operand 3: pan at the end (0 = centre)
        xcn a
        and a, #$F0
        bne @gotTarget
        mov a, #$80
@gotTarget:
        mov hostCmd+1, a
        and hostCmd+3, #$F0             ; high nibble of operand 3: pan at the start (0 = centre)
        bne @gotStart
        set1 hostCmd+3.7
@gotStart:
        and hostCmd+2, #$F0             ; high nibble of operand 2: fade length in ticks
        mov a, hostCmd+3
        setc
        sbc a, hostCmd+1
        push psw
        bcs @positive
        eor a, #$FF
        inc a
@positive:
        mov x, hostCmd+2
        bne @divide
        pop a                           ; no fade
        bra @done

@divide:
        mov y, #$00                     ; step = (end - start) / length, 8.8
        div ya, x
        mov hostCmd+1, a
        mov a, #$00
        div ya, x
        mov hostCmd, a
        pop psw
        bcc @done
        eor hostCmd, #$FF
        eor hostCmd+1, #$FF
        incw hostCmd
@done:
        ret

; Is sound effect hostCmd+1 already playing?  No: Y = 0.  Yes: if the low nibble of
; hostCmd+2 is 0 the request is dropped (returns to the caller's caller), otherwise
; X / chanBit are moved to the voice that plays it and Y is not 0.
Sfx_FindPlaying:
        mov y, #$08
        mov a, hostCmd+1
@loop:
        cmp a, sfxVoiceId-1+y
        beq @found
        dbnz y, @loop
        bra @done

@found:
        mov a, hostCmd+2                ; low nibble of operand 2 = 0: no restart while it plays
        and a, #$0F
        beq @drop
        mov scratch, y                  ; channel index of the voice that plays it
        dec scratch
        asl scratch
        set1 scratch.4
        mov a, x
        bra @lowerTest

@lower:
        lsr chanBit
        dec a
        dec a
@lowerTest:
        cbne scratch, @lower
        mov x, a
        bra @done

@drop:
        pop a
        pop a
@done:
        ret

; Commands $80-$8F and $F0-$FF go through HostCmd_Handlers.
Host_DispatchCommand:
        cmp x, #$F0
        bcs @dispatch
        cmp x, #$90
        bcs @done
@dispatch:
        mov a, x                        ; $80-$8F -> entries 0-15, $F0-$FF -> entries 16-31
        and a, #$1F
        asl a
        mov y, a
        mov a, HostCmd_Handlers+1+y
        push a
        mov a, HostCmd_Handlers+y
        push a
@done:
        ret

; Command $83: like $80, and report the fade steps left on CPUIO1 until it is done.
HostCmd_MusicVolumeReport:
        set1 flags.FLAG_REPORT_FADE

; Command $80: music master volume.  hostCmd+1: high nibble = fade length (x16 steps),
; low nibble = volume (x17).
HostCmd_MusicVolume:
        mov a, hostCmd+1
        and hostCmd+1, #$F0
        and a, #$0F                     ; volume nibble x17 -> 0..255
        mov y, #$11
        mul ya
        mov hostCmd+2, a
        mov CPUIO1, hostCmd+1           ; CPUIO1 = fade length (see command $83)
        mov y, hostCmd+2
        mov a, hostCmd+1
@setFade:
        mov musicVolumeFade, a
        bne @fade
        mov musicVolume+1, y            ; no fade: set the volume now
        mov musicVolume, a
        mov musicVolumeStep+1, a
        mov musicVolumeStep, a
        or volumeDirty, musicChans
        bra @done

@fade:
        mov a, y                        ; step = (target - volume) / length, 8.8, at least 1
        setc
        sbc a, musicVolume+1
        beq @setFade
        push psw
        bcs @divide
        eor a, #$FF
        inc a
@divide:
        mov x, hostCmd+1
        mov y, #$00
        div ya, x
        mov scratch+1, a
        mov a, #$00
        div ya, x
        mov scratch, a
        movw ya, scratch
        bne @sign
        inc scratch
@sign:
        pop psw
        bcs @store
        eor scratch, #$FF
        eor scratch+1, #$FF
        incw scratch
@store:
        movw ya, scratch
        movw musicVolumeStep, ya
        mov musicVolume, #$00
@done:
        ret

; Command $86: tempo scale.  hostCmd+1: high nibble = fade length, low nibble = speed
; (0 normal, 1-7 faster, 9-15 slower).
HostCmd_TempoScale:
        mov a, hostCmd+1                ; low nibble n: 0 or 8 normal ($80), 1-7 $80 + n * 18, 9-15 (n - 9) * 18
        and a, #$07
        beq @above
        bbc hostCmd+1.3, @scale
        dec a
@scale:
        mov y, #$12
        mul ya
        bbs hostCmd+1.3, @gotValue
@above:
        eor a, #$80
@gotValue:
        mov hostCmd+2, a
        and hostCmd+1, #$F0
        mov y, hostCmd+2
        mov a, hostCmd+1
@setFade:
        mov tempoScaleFade, a
        bne @fade
        mov tempoScale+1, y
        mov tempoScale, a
        mov tempoScaleStep+1, a
        mov tempoScaleStep, a
        bra @done

@fade:
        mov a, y
        setc
        sbc a, tempoScale+1
        beq @setFade
        push psw
        bcs @divide
        eor a, #$FF
        inc a
@divide:
        mov x, hostCmd+1
        mov y, #$00
        div ya, x
        mov scratch+1, a
        mov a, #$00
        div ya, x
        mov scratch, a
        movw ya, scratch
        bne @sign
        inc scratch
@sign:
        pop psw
        bcs @store
        eor scratch, #$FF
        eor scratch+1, #$FF
        incw scratch
@store:
        movw ya, scratch
        movw tempoScaleStep, ya
        mov tempoScale, #$00
@done:
        ret

; Command $89: pitch scale of the music channels, operands as for $86.
HostCmd_PitchScale:
        inc hostCmd                     ; (the command byte is not used afterwards)
        mov a, hostCmd+1
        and a, #$07
        beq @above
        bbc hostCmd+1.3, @scale
        dec a
@scale:
        mov y, #$12
        mul ya
        bbs hostCmd+1.3, @gotValue
@above:
        eor a, #$80
@gotValue:
        mov hostCmd+2, a
        and hostCmd+1, #$F0
        mov y, hostCmd+2
        mov a, hostCmd+1
@setFade:
        mov pitchScaleFade, a
        bne @fade
        mov pitchScale+1, y
        mov pitchScale, a
        mov pitchScaleStep+1, a
        mov pitchScaleStep, a
        or pitchDirty, musicChans
        bra @done

@fade:
        mov a, y
        setc
        sbc a, pitchScale+1
        beq @setFade
        push psw
        bcs @divide
        eor a, #$FF
        inc a
@divide:
        mov x, hostCmd+1
        mov y, #$00
        div ya, x
        mov scratch+1, a
        mov a, #$00
        div ya, x
        mov scratch, a
        movw ya, scratch
        bne @sign
        inc scratch
@sign:
        pop psw
        bcs @store
        eor scratch, #$FF
        eor scratch+1, #$FF
        incw scratch
@store:
        movw ya, scratch
        movw pitchScaleStep, ya
        mov pitchScale, #$00
@done:
        ret

; Commands $F3 (stereo) and $F4 (mono).
HostCmd_StereoMono:
        bbc hostCmd.0, @mono            ; bit 0 of the command: $F3 stereo, $F4 mono
        clr1 flags.FLAG_MONO
        bra @refresh

@mono:
        set1 flags.FLAG_MONO
@refresh:
        mov volumeDirty, #$FF           ; rewrite every voice volume
        ret

; Commands $F0 (stop everything), $F1 (stop the music), $F2 (stop the sound effects).
HostCmd_Stop:
        bbs hostCmd.1, @sfx             ; bit 1 of the command: $F2 leaves the music alone
        mov a, sfxChans
        eor a, #$FF
        tset1 keyOffBits
        tclr1 keyOnBits
        tclr1 echoBits
        tclr1 pitchModBits
        tclr1 noiseBits
        mov a, #$00
        mov musicChans, a
        mov pausedChans, a
        mov musicEchoBits, a
        mov musicPitchModBits, a
        mov musicNoiseBits, a
        clr1 flags.FLAG_REPORT_FADE
        bbs hostCmd.0, @done            ; bit 0 of the command: $F1 leaves the sound effects alone
@sfx:
        mov a, sfxChans
        tset1 keyOffBits
        tclr1 keyOnBits
        tclr1 echoBits
        tclr1 pitchModBits
        tclr1 noiseBits
        clr1 flags.FLAG_SFX_NOISE
        mov a, #$00
        mov sfxChans, a
        mov sfxEchoBits, a
        mov sfxPitchModBits, a
        mov sfxNoiseBits, a
        mov y, #$08
        mov a, #$FF
@freeVoices:
        mov sfxVoiceId-1+y, a
        dbnz y, @freeVoices
@done:
        ret

; Command $F5: hostCmd+1 = voices to silence.
HostCmd_MuteVoices:
        mov muteBits, hostCmd+1
        mov volumeDirty, #$FF           ; rewrite every voice volume
        ret

; Command $FB: raise the signal tested by sequence command $FB on every music channel.
HostCmd_Signal:
        mov signalBits, musicChans
        ret

; Command $FC: hostCmd+1 not 0 = swap left and right for the sound effects.
HostCmd_SfxSwapSides:
        clrc                            ; carry = operand not 0
        mov a, #$FF
        adc a, hostCmd+1
        mov1 flags.FLAG_SFX_SWAP, c
        ret

; Commands $F6 (pause: freeze the envelopes, silence the voices, stop the sequences)
; and $F7 (resume).
HostCmd_Pause:
        bbs hostCmd.0, @resume          ; bit 0 of the command: $F7 resume
        mov y, #DSP_ADSR1               ; ADSR1 bit 7 off: GAIN mode, and GAIN was set to hold the level at reset
@freeze:
        mov DSPADDR, y
        mov a, DSPDATA
        and a, #$7F
        mov DSPDATA, a
        mov a, y
        clrc
        adc a, #$10
        mov y, a
        bpl @freeze
        mov x, #$00                     ; VOLL = VOLR = 0 on every voice
        mov y, #DSP_VOLL
@silence:
        mov DSPADDR, y
        mov DSPDATA, x
        inc y
        mov DSPADDR, y
        mov DSPDATA, x
        mov a, y
        clrc
        adc a, #$0F
        mov y, a
        bpl @silence
        movw ya, musicChans             ; remember which channels were active and stop them
        beq @clearLevels
        movw pausedChans, ya
        movw ya, zero
        movw musicChans, ya
@clearLevels:
        mov keyOnBits, a
        mov y, #$10
@clearLoop:
        mov a:voiceVolume-1+y, a
        dbnz y, @clearLoop
        bra @done

@resume:
        mov y, #DSP_ADSR1               ; ADSR1 bit 7 back on
@thaw:
        mov DSPADDR, y
        mov a, DSPDATA
        or a, #$80
        mov DSPDATA, a
        mov a, y
        clrc
        adc a, #$10
        mov y, a
        bpl @thaw
        movw ya, pausedChans
        beq @done
        mov volumeDirty, #$FF
        movw musicChans, ya
        movw ya, zero
        movw pausedChans, ya
@done:
        ret

; Data transfer from the 65816 (command $FE, and the tail of command $01).
; Each block starts with CPUIO1 = mode and CPUIO2/3 = target address; mode 0 ends the
; transfer.  Within a block the 65816 changes CPUIO0 for every unit and the driver echoes
; it; CPUIO0 = 0 ends the block.
Xfer_Begin:
        mov a, CPUIO1
        mov seqByte, a                  ; kept for Host_PlaySong (bit 3)
        and a, #$07
        mov CPUIO1, a
        bne @block
        mov CPUIO0, x                   ; mode 0: acknowledge, transfer done
        bra @done

@block:
        asl a
        push a
        movw ya, CPUIO2                 ; target address
        movw workPtr, ya
        pop y
        mov a, Xfer_ModeHandlers+1+y
        push a
        mov a, Xfer_ModeHandlers+y
        push a
        mov y, #$00                     ; acknowledge and wait for the first unit
        mov x, CPUIO0
        mov CPUIO0, x
@wait:
        cmp x, CPUIO0
        beq @wait
        mov x, CPUIO0
@done:
        ret

; Mode 3: three bytes per handshake (CPUIO1-3).
Xfer_Bytes3:
        mov a, CPUIO1
        mov [workPtr]+y, a
        mov CPUIO0, x
        inc y
        mov a, CPUIO2
        mov [workPtr]+y, a
        inc y
        mov a, CPUIO3
        mov [workPtr]+y, a
        clrc
        adc workPtr, #$03
        adc workPtr+1, #$00
        mov y, #$00
@wait:
        cmp x, CPUIO0
        beq @wait
        mov x, CPUIO0
        bne Xfer_Bytes3                 ; CPUIO0 = 0 ends the block
        bra Xfer_Begin

; Mode 2: two bytes per handshake (CPUIO2-3).
Xfer_Bytes2:
        mov a, CPUIO2
        mov [workPtr]+y, a
        mov CPUIO0, x
        inc y
        mov a, CPUIO3
        mov [workPtr]+y, a
        incw workPtr
        incw workPtr
        dec y
@wait:
        cmp x, CPUIO0
        beq @wait
        mov x, CPUIO0
        bne Xfer_Bytes2
        bra Xfer_Begin

; Mode 1: one byte per handshake (CPUIO3).
Xfer_Bytes1:
        mov CPUIO0, x
        mov a, CPUIO3
        mov [workPtr]+y, a
        incw workPtr
@wait:
        cmp x, CPUIO0
        beq @wait
        mov x, CPUIO0
        bne Xfer_Bytes1
        bra Xfer_Begin

; Modes 4-6: handshakes are acknowledged, nothing is stored.
Xfer_Skip:
        mov CPUIO0, x
@wait:
        cmp x, CPUIO0
        beq @wait
        mov x, CPUIO0
        bne Xfer_Skip
        jmp Xfer_Begin

; Mode 7: move memory inside ARAM.  Per handshake group: source (from the block
; header or the previous group), destination, length.
Xfer_MoveBlock:
        movw ya, CPUIO2                 ; destination
        movw workPtr2, ya
        mov CPUIO0, x
@waitLength:
        cmp x, CPUIO0
        beq @waitLength
        mov x, CPUIO0
        movw ya, CPUIO2                 ; length
        movw scratch, ya
        mov CPUIO0, x
        mov y, #$00
@copy:
        mov a, [workPtr]+y
        mov [workPtr2]+y, a
        inc y
        bne @count
        inc workPtr+1
        inc workPtr2+1
@count:
        decw scratch
        bne @copy
@waitNext:
        cmp x, CPUIO0
        beq @waitNext
        mov x, CPUIO0
        beq @done                       ; another move: its source
        movw ya, CPUIO2
        movw workPtr, ya
        mov CPUIO0, x
@waitSource:
        cmp x, CPUIO0
        beq @waitSource
        mov x, CPUIO0
        bra Xfer_MoveBlock

@done:
        jmp Xfer_Begin

; Commands $F8/$F9 (fast-forward: a tick on every main-loop pass, timer divider 1)
; and $FA (normal speed).
HostCmd_FastForward:
        not1 hostCmd.1                  ; flags.FLAG_FAST = not bit 1 of the command
        mov1 c, hostCmd.1
        mov1 flags.FLAG_FAST, c
        bcs @fast
        mov a, #TICK_DIVIDER
        bra @setTimer

@fast:
        mov a, #TICK_DIVIDER_FAST
@setTimer:
        mov CONTROL, #$00
        mov T0DIV, a
        mov CONTROL, #$01
        ret

; Command $FF with operands $FE $FD $FC switches the level meter on; any other $FF
; switches it off.
HostCmd_MeterMode:
        mov a, #$FF
        mov y, #$FE
        cmpw ya, hostCmd
        bne @off
        mov a, #$FD
        mov y, #$FC
        cmpw ya, hostCmd+2
        bne @off
        set1 flags.FLAG_METER
        bra @done

@off:
        clr1 flags.FLAG_METER
@done:
        ret

HostCmd_None:
        ret
