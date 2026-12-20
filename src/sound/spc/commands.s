; Sequence command handlers ($D2-$FF).

; $F3 tempo: music only.
SeqCmd_Tempo:
        cmp x, #SFX_CHANNELS
        bcs SeqCmd_TempoDone
        mov tempo+1, a
        mov a, #$00
        mov tempo, a

SeqCmd_TempoNoFade:
        mov tempoFadeTicks, a

SeqCmd_TempoDone:
        ret

; $F4 tempo_fade ticks, target: music only.
SeqCmd_TempoFade:
        mov tempoFadeTicks, a
        call Seq_ReadByte
        cmp x, #SFX_CHANNELS
        bcs @done
        mov y, tempoFadeTicks
        beq SeqCmd_Tempo
        setc
        sbc a, tempo+1                  ; fade: step = (target - tempo) / ticks, 8.8
        beq SeqCmd_TempoNoFade
        push psw
        bcs @divide
        eor a, #$FF
        inc a
@divide:
        mov x, tempoFadeTicks
        mov y, #$00
        div ya, x
        mov scratch+1, a
        mov a, #$00
        div ya, x
        mov scratch, a
        mov x, curChan
        pop psw
        bcs @store
        eor scratch, #$FF
        eor scratch+1, #$FF
        incw scratch
@store:
        movw ya, scratch
        mov tempoFadeStep, a
        mov tempoFadeStep+1, y
@done:
        ret

; $F8 group_volume.
SeqCmd_GroupVolume:
        mov groupVolume, a
        ret

; $D2 volume.
SeqCmd_Volume:
        mov chanVolume+1+x, a
        mov a, #$00
        mov chanVolume+x, a

SeqCmd_VolumeNoFade:
        mov chanVolumeFade+x, a
        ret

; $D3 volume_fade ticks, target.
SeqCmd_VolumeFade:
        mov scratch, a
        mov chanVolumeFade+x, a
        call Seq_ReadByte
        mov y, scratch
        beq SeqCmd_Volume
        setc                            ; step = (target - volume) / ticks, 8.8
        sbc a, chanVolume+1+x
        beq SeqCmd_VolumeNoFade
        push psw
        bcs @divide
        eor a, #$FF
        inc a
@divide:
        mov x, scratch
        mov y, #$00
        div ya, x
        mov scratch+1, a
        mov a, #$00
        div ya, x
        mov scratch, a
        mov x, curChan
        pop psw
        bcs @store
        eor scratch, #$FF
        eor scratch+1, #$FF
        incw scratch
@store:
        mov a, scratch
        mov chanVolumeStep+x, a
        mov a, scratch+1
        mov chanVolumeStep+1+x, a
        ret

; $F6: two operands, no effect.
SeqCmd_UnusedF6:
        call Seq_ReadByte

; $F5: one operand, no effect.
SeqCmd_UnusedF5:
        ret

; $D4 pan.  Music: sets the pan.  Sound effects: moves the pan the effect was started
; with by (operand - $80).
SeqCmd_Pan:
        cmp x, #SFX_CHANNELS
        bcs SeqCmd_PanSfx

SeqCmd_PanSet:
        mov chanPan+1+x, a
        mov a, #$00
        mov chanPan+x, a

SeqCmd_PanNoFade:
        mov chanPanFade+x, a
        ret

SeqCmd_PanSfx:
        mov y, a                        ; sound effect: pan += operand - $80, clamped to $FF
        push psw
        eor a, #$80
        pop psw
        bpl @below
        clrc
        adc a, chanPan+1+x
        bcc @store
        mov a, #$FF
        bra @store

@below:
        eor a, #$FF                     ; operand below $80: pan + ($80 - operand) if that carries, else 0
        inc a
        clrc
        adc a, chanPan+1+x
        bcs @store
        mov a, #$00
@store:
        mov chanPan+1+x, a
        ret

; $D5 pan_fade ticks, target.
SeqCmd_PanFade:
        mov scratch, a
        mov chanPanFade+x, a
        call Seq_ReadByte
        mov y, scratch
        beq SeqCmd_PanSet
        setc                            ; step = (target - pan) / ticks, 8.8
        sbc a, chanPan+1+x
        beq SeqCmd_PanNoFade
        push psw
        bcs @divide
        eor a, #$FF
        inc a
@divide:
        mov x, scratch
        mov y, #$00
        div ya, x
        mov scratch+1, a
        mov a, #$00
        div ya, x
        mov scratch, a
        mov x, curChan
        pop psw
        bcs @store
        eor scratch, #$FF
        eor scratch+1, #$FF
        incw scratch
@store:
        mov a, scratch
        mov chanPanStep+x, a
        mov a, scratch+1
        mov chanPanStep+1+x, a
        ret

; $D6 pitch_slide ticks, semitones: takes effect on the next note or tie.
SeqCmd_PitchSlide:
        inc a                           ; ticks + 1
        mov chanSlideTicks+x, a
        call Seq_ReadByte
        mov chanSlideNotes+x, a
        ret

; $E8 transpose_add.
SeqCmd_TransposeAdd:
        clrc
        adc a, chanTranspose+x

; $E7 transpose.
SeqCmd_Transpose:
        mov chanTranspose+x, a
        ret

; $F7: two operands, no effect.
SeqCmd_UnusedF7:
        call Seq_ReadByte
        ret

; $D7 vibrato delay, period, depth.
SeqCmd_Vibrato:
        mov chanVibratoDelay+x, a
        call Seq_ReadByte
        inc a
        mov chanVibratoPeriod+x, a
        mov a, #$01
        mov chanVibratoTimer+x, a
        call Seq_ReadByte

; $D8 vibrato_off (A = 0).
SeqCmd_VibratoOff:
        mov chanVibratoDepth+x, a
        ret

; $D9 tremolo delay, period, depth.
SeqCmd_Tremolo:
        mov chanTremoloDelay+x, a
        call Seq_ReadByte
        inc a
        mov chanTremoloPeriod+x, a
        mov a, #$01
        mov chanTremoloTimer+x, a
        call Seq_ReadByte

; $DA tremolo_off (A = 0).
SeqCmd_TremoloOff:
        mov chanTremoloDepth+x, a
        ret

; $DB pan_sweep period, depth.
SeqCmd_PanSweep:
        clrc                            ; period + 1; the first half sweep takes half of it
        inc a
        mov chanPanSweepPeriod+x, a
        bne @halve
        setc
@halve:
        ror a
        bne @setTimer
        inc a
@setTimer:
        mov chanPanSweepTimer+x, a
        mov y, a
        call Seq_ReadByte
        asl a                           ; bit 7 of the depth: start towards the other side
        mov a, seqByte
        and a, #$7F
        bcc @gotDepth
        eor a, #$7F
@gotDepth:
        mov scratch, a
        mov a, y
        bpl @divide
        mov scratch+1, #$00
        bra @sign

@divide:
        mov x, a
        mov y, #$00
        mov a, scratch                  ; step = depth * 256 / period
        div ya, x
        mov scratch+1, a
        mov a, #$00
        div ya, x
        mov scratch, a
        movw ya, scratch
        bne @sign
        inc scratch
@sign:
        bcc @store
        eor scratch, #$FF
        eor scratch+1, #$FF
        incw scratch
@store:
        mov x, curChan
        mov a, scratch
        mov chanPanSweepStep+x, a
        mov a, scratch+1
        mov chanPanSweepStep+1+x, a
        mov a, seqByte

; $DC pan_sweep_off (A = 0).
SeqCmd_PanSweepOff:
        mov chanPanSweepDepth+x, a
        mov a, #$00
        mov chanPanSweep+x, a
        mov chanPanSweep+1+x, a
        ret

; $E5 octave up.
SeqCmd_OctaveUp:
        mov a, a:chanOctave+x
        inc a
        bra SeqCmd_Octave

; $E6 octave down.
SeqCmd_OctaveDown:
        mov a, a:chanOctave+x
        dec a

; $E4 octave.
SeqCmd_Octave:
        mov a:chanOctave+x, a
        ret

; $E2 echo_on.
SeqCmd_EchoOn:
        cmp x, #SFX_CHANNELS
        bcs @sfx
        or musicEchoBits, chanBit
        bra Echo_UpdateBits

@sfx:
        or sfxEchoBits, chanBit

; echoBits = music bits of the voices not taken by sound effects, plus the sfx bits.
Echo_UpdateBits:
        mov a, sfxChans
        eor a, #$FF
        and a, musicEchoBits
        or a, sfxEchoBits
        mov echoBits, a
        ret

; $E3 echo_off.
SeqCmd_EchoOff:
        mov a, chanBit
        cmp x, #SFX_CHANNELS
        bcs @sfx
        tclr1 musicEchoBits
        bra Echo_UpdateBits

@sfx:
        tclr1 sfxEchoBits
        bra Echo_UpdateBits

; $DE noise_on.
SeqCmd_NoiseOn:
        cmp x, #SFX_CHANNELS
        bcs @sfx
        or musicNoiseBits, chanBit
        bra Noise_UpdateBits

@sfx:
        or sfxNoiseBits, chanBit
        set1 flags.FLAG_SFX_NOISE

; Rebuild the NON shadow and the noise clock in the FLG shadow; the sound-effect
; noise clock wins while any sound-effect channel has noise on (flags bit 4).
Noise_UpdateBits:
        mov a, flgShadow                ; keep the top three bits of FLG, replace the noise clock
        and a, #$E0
        bbs flags.FLAG_SFX_NOISE, @sfxClock
        or a, musicNoiseClock
        bra @store

@sfxClock:
        or a, sfxNoiseClock
@store:
        mov flgShadow, a
        mov a, sfxChans
        eor a, #$FF
        and a, musicNoiseBits
        or a, sfxNoiseBits
        mov noiseBits, a
        ret

; $DF noise_off.
SeqCmd_NoiseOff:
        mov a, chanBit
        cmp x, #SFX_CHANNELS
        bcs @sfx
        tclr1 musicNoiseBits
        bra Noise_UpdateBits

@sfx:
        tclr1 sfxNoiseBits
        bne Noise_UpdateBits
        clr1 flags.FLAG_SFX_NOISE
        bra Noise_UpdateBits

; $DD noise_clock.
SeqCmd_NoiseClock:
        and a, #$1F
        cmp x, #SFX_CHANNELS
        bcs @sfx
        mov musicNoiseClock, a
        bra Noise_UpdateBits

@sfx:
        mov sfxNoiseClock, a
        bra Noise_UpdateBits

; $E0 pitch_mod_on.
SeqCmd_PitchModOn:
        cmp x, #SFX_CHANNELS
        bcs @sfx
        or musicPitchModBits, chanBit
        bra PitchMod_UpdateBits

@sfx:
        or sfxPitchModBits, chanBit

PitchMod_UpdateBits:
        mov a, sfxChans
        eor a, #$FF
        and a, musicPitchModBits
        or a, sfxPitchModBits
        mov pitchModBits, a
        ret

; $E1 pitch_mod_off.
SeqCmd_PitchModOff:
        mov a, chanBit
        cmp x, #SFX_CHANNELS
        bcs @sfx
        tclr1 musicPitchModBits
        bra PitchMod_UpdateBits

@sfx:
        tclr1 sfxPitchModBits
        bra PitchMod_UpdateBits

; $EA instrument: loads the slot's tuning and ADSR; SRCN is written at the next key on.
SeqCmd_Instrument:
        mov chanInstrument+x, a
        asl a
        mov y, a
        mov a, instrumentTuning+y
        mov chanTuning+x, a
        mov a, instrumentTuning+1+y
        mov chanTuning+1+x, a
        mov a, instrumentAdsr+y
        mov chanAdsr+x, a
        mov a, instrumentAdsr+1+y
        mov chanAdsr+1+x, a
        ret

; Write the channel's instrument to SRCN and its ADSR to the voice.
Chan_WriteInstrument:
        mov y, chanInstrument+x
        mov a, x                        ; A = voice * $10 + SRCN
        xcn a
        lsr a
        or a, #DSP_SRCN
        mov DSPADDR, a
        mov DSPDATA, y
        bra Chan_WriteAdsr

; $EB attack.
SeqCmd_Attack:
        and a, #$0F
        mov seqByte, a
        mov a, chanAdsr+x
        and a, #$70
        or a, seqByte
        or a, #$80
        mov chanAdsr+x, a

; Write chanAdsr to the voice unless a sound effect has taken it from this music channel.
Chan_WriteAdsr:
        cmp x, #SFX_CHANNELS
        bcs @write
        mov a, sfxChans
        and a, chanBit
        beq @write
        ret

@write:
        mov a, x                        ; Y = voice * $10 + ADSR1
        xcn a
        lsr a
        or a, #DSP_ADSR1
        mov y, a
        mov a, chanAdsr+x
        call Dsp_Write
        inc y
        mov a, chanAdsr+1+x
        jmp Dsp_Write

; $EC decay.
SeqCmd_Decay:
        and a, #$07
        xcn a
        mov seqByte, a
        mov a, chanAdsr+x
        and a, #$0F
        or a, seqByte
        or a, #$80
        mov chanAdsr+x, a
        bra Chan_WriteAdsr

; $ED sustain_level.
SeqCmd_SustainLevel:
        and a, #$07
        xcn a
        asl a
        mov seqByte, a
        mov a, chanAdsr+1+x
        and a, #$1F
        or a, seqByte
        mov chanAdsr+1+x, a
        bra Chan_WriteAdsr

; $EE sustain_rate.
SeqCmd_SustainRate:
        and a, #$1F
        mov seqByte, a
        mov a, chanAdsr+1+x
        and a, #$E0
        or a, seqByte
        mov chanAdsr+1+x, a
        bra Chan_WriteAdsr

; $EF adsr_default: back to the instrument's ADSR.
SeqCmd_AdsrDefault:
        mov a, chanInstrument+x
        asl a
        mov y, a
        mov a, instrumentAdsr+y
        mov chanAdsr+x, a
        mov a, instrumentAdsr+1+y
        mov chanAdsr+1+x, a
        bra Chan_WriteAdsr

; $FA jump address: music only (operands are skipped on a sound-effect channel).
SeqCmd_Jump:
        mov y, a
        call Seq_ReadByte
        cmp x, #SFX_CHANNELS
        bcs @done
        mov a, y                        ; target = operand + songAddrDelta
        mov y, seqByte
        addw ya, songAddrDelta
        mov chanSeqPtr+x, a
        mov chanSeqPtr+1+x, y
@done:
        ret

; $F9 jump_on_pass n, address: counts its executions and jumps on the n-th. Music only.
SeqCmd_JumpOnPass:
        mov scratch2, a
        call Seq_ReadByte
        mov scratch, a
        call Seq_ReadByte
        mov scratch+1, a
        cmp x, #SFX_CHANNELS
        bcs @done
        mov a, chanPassCount+x
        inc a
        mov chanPassCount+x, a
        cbne scratch2, @done
        movw ya, scratch
        addw ya, songAddrDelta
        mov chanSeqPtr+x, a
        mov chanSeqPtr+1+x, y
@done:
        ret

; $FC pass_reset: clears the counter of $F9.  Music only.
SeqCmd_PassReset:
        cmp x, #SFX_CHANNELS
        bcs @done
        mov a, #$00
        mov chanPassCount+x, a
@done:
        ret

; $F0 loop n: opens a loop (4 levels per channel, the 5th wraps to the 1st).
; The body is played n + 1 times; n = 0 repeats for ever.
SeqCmd_Loop:
        inc chanLoopLevel+x             ; next level; the 5th wraps to the channel's first
        mov a, x
        asl a
        clrc
        adc a, #$04
        cbne chanLoopLevel+x, @open
        setc
        sbc a, #$04
        mov chanLoopLevel+x, a
@open:
        mov y, chanLoopLevel+x
        mov a, seqByte                  ; stored count = operand + 1, 0 stays 0 (endless)
        beq @store
        inc a
@store:
        mov loopCount+y, a
        mov a, y                        ; remember where the body starts
        asl a
        mov y, a
        mov a, chanSeqPtr+x
        mov loopStart+y, a
        mov a, chanSeqPtr+1+x
        mov loopStart+1+y, a
        ret

; $F1 loop_end.
SeqCmd_LoopEnd:
        mov y, chanLoopLevel+x
        mov a, loopCount+y
        beq @restart                    ; 0: endless
        dec a                           ; passes left
        bne @again
        mov a, x                        ; last pass done: close the level (wrapping like SeqCmd_Loop)
        asl a
        dec a
        dec chanLoopLevel+x
        cbne chanLoopLevel+x, @done
        clrc
        adc a, #$04
        mov chanLoopLevel+x, a
        bra @done

@again:
        mov loopCount+y, a
@restart:
        mov a, y
        asl a
        mov y, a
        mov a, loopStart+y
        mov chanSeqPtr+x, a
        mov a, loopStart+1+y
        mov chanSeqPtr+1+x, a
@done:
        ret

; $FB jump_on_signal address: jumps once if the host sent command $FB since the last
; time this channel tested it.  Music only.
SeqCmd_JumpOnSignal:
        mov y, a
        call Seq_ReadByte
        cmp x, #SFX_CHANNELS
        bcs @done
        mov a, chanBit
        and a, signalBits
        beq @done
        tclr1 signalBits
        mov a, y
        mov y, seqByte
        addw ya, songAddrDelta
        mov chanSeqPtr+x, a
        mov chanSeqPtr+1+x, y
@done:
        ret

; $E9 detune.
SeqCmd_Detune:
        mov chanDetune+x, a
        ret

; $FD group_volume_except: music only.
SeqCmd_GroupVolumeExcept:
        cmp x, #SFX_CHANNELS
        bcs @done
        mov groupExempt, a
@done:
        ret

; $F2 / $FE / $FF end: stops the channel.  Drops the return address into Seq_NextNote,
; so the final RET goes back to Seq_Tick.
SeqCmd_End:
        pop a                           ; drop the return address into Seq_NextNote
        pop a
        mov a, chanBit
        cmp x, #SFX_CHANNELS
        bcs @sfx
        tclr1 musicChans
        bra @voiceOff

@sfx:
        tclr1 sfxChans
        mov a, x                        ; free the voice for Sfx_FindPlaying
        lsr a
        and a, #$07
        mov y, a
        mov a, #$FF
        mov sfxVoiceId+y, a
@voiceOff:
        call SeqCmd_NoiseOff
        call SeqCmd_PitchModOff
        jmp SeqCmd_EchoOff
