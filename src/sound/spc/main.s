; Reset, the main loop and the sequencer tick.

; Entry point (the loader jumps here after the upload, and again after a warm start).
Driver_Reset:
        clrp
        di
        mov x, #$FF
        mov sp, x
        mov a, #$00
        mov x, a
@clearPage:
        mov (x)+, a
        cmp x, #$F0
        bne @clearPage
        mov a, #$00
        mov y, #DSP_MVOLL
        call Dsp_Write
        mov y, #DSP_MVOLR
        call Dsp_Write
        mov y, #DSP_EVOLL
        call Dsp_Write
        mov y, #DSP_EVOLR
        call Dsp_Write
        mov y, #DSP_PMON
        call Dsp_Write
        mov y, #DSP_NON
        call Dsp_Write
        mov y, #DSP_EON
        call Dsp_Write
        mov y, #DSP_DIR
        mov a, #>sampleDirectory
        call Dsp_Write
        mov y, #DSP_GAIN
        mov x, #$A0
@gainLoop:
        mov DSPADDR, y
        mov DSPDATA, x
        mov a, y
        clrc
        adc a, #$10
        mov y, a
        bpl @gainLoop
        mov CONTROL, #$F0               ; clear the input ports, stop the timers
        mov T0DIV, #TICK_DIVIDER
        mov CONTROL, #$01               ; start timer 0
        mov echoDelay, #$02
        call Echo_Stop
        call Echo_Start
        mov a, #$7F
        mov y, #DSP_MVOLL
        call Dsp_Write
        mov y, #DSP_MVOLR
        call Dsp_Write
        mov keyOffBits, #$FF            ; key off every voice on the first pass
        mov fadeDivider, #$07
        set1 tempoScale+1.7             ; tempoScale and pitchScale = $80: no change
        set1 pitchScale+1.7
        mov y, #$08
        mov a, #$FF                     ; no sound effect on any voice
@freeVoices:
        mov sfxVoiceId-1+y, a
        dbnz y, @freeVoices

; One pass per timer 0 tick (222 Hz): write the latched key on/off and voice-enable
; registers, report to the 65816, step fades and sequences, refresh voice outputs.
; Host commands are polled while waiting for the tick.
Driver_MainLoop:
        call Host_Poll
        mov y, T0OUT                    ; wait for the next timer 0 tick
        beq Driver_MainLoop
        mov y, #$06                     ; FLG, EON, NON, PMON, KOF, KON from their shadows
@flushDsp:
        mov a, Dsp_FlushRegisters-1+y
        mov DSPADDR, a
        mov a, Dsp_FlushShadows-1+y
        mov x, a
        mov a, (x)
        mov DSPDATA, a
        dbnz y, @flushDsp
        mov keyOffBits, y               ; Y = 0: the key on / key off requests are done
        mov keyOnBits, y
        bbs flags.FLAG_METER, @meter
        movw ya, musicChans             ; status: CPUIO2 = musicChans, CPUIO3 = sfxChans
        movw CPUIO2, ya
        bbs flags.FLAG_REPORT_FADE, @reportFade
        mov a, #$00                     ; CPUIO1 = 0, or the fade steps left after command $83
        bra @setPort1

@reportFade:
        mov a, musicVolumeFade
        bne @setPort1
        clr1 flags.FLAG_REPORT_FADE
@setPort1:
        mov CPUIO1, a
        bra @fades

@meter:
        call Meter_Report
@fades:
        movw ya, pausedChans            ; no global fades while paused
        bne @sequence
        dec fadeDivider
        bne @sequence
        mov fadeDivider, #$07
        call Global_TickFades
@sequence:
        call Seq_Tick
        mov x, #$00
        mov chanBit, #$01
        mov a, sfxChans                 ; music channels whose voice is not taken by a sound effect
        eor a, #$FF
        and a, musicChans
        mov chanScanBits, a
@musicLoop:
        lsr chanScanBits
        bcc @musicNext
        mov curChan, x
        call Chan_UpdateOutput
@musicNext:
        inc x
        inc x
        asl chanBit
        bne @musicLoop
        mov x, #SFX_CHANNELS
        mov chanBit, #$01
        mov a, sfxChans
        mov chanScanBits, a
@sfxLoop:
        lsr chanScanBits
        bcc @sfxNext
        mov curChan, x
        call Chan_UpdateOutput
@sfxNext:
        inc x
        inc x
        asl chanBit
        bne @sfxLoop
        jmp Driver_MainLoop

; Add the tempo to the tick accumulators; on overflow every active channel counts its
; note down by one tick, reads its next note when it reaches 0, and steps its fades.
; A note is keyed off when 2 ticks are left unless the next note is a tie.
Seq_Tick:
        mov a, tempoScale+1
        eor a, #$80                     ; A = high byte of tempo * (tempoScale ^ $80)
        mov y, tempo+1
        mul ya
        mov a, y
        bbc tempoScale+1.7, @slower     ; scale below $80: that product is the tempo (at least 1)
        asl a                           ; scale $80 and above: tempo + 2 * product, at most $FF
        clrc
        adc a, tempo+1
        bcc @accumulate
        mov a, #$FF
        bra @accumulate

@slower:
        bne @accumulate
        inc a
@accumulate:
        clrc
        adc a, tempoCounter
        mov tempoCounter, a
        bbs flags.FLAG_FAST, @musicTick ; fast-forward: a tick on every pass
        bcc @sfx
@musicTick:
        mov x, #$00
        mov chanBit, #$01
        mov chanScanBits, musicChans
@musicLoop:
        lsr chanScanBits
        bcc @musicNext
        mov curChan, x
        dec chanTicksLeft+x
        bne @musicHeld
        call Seq_NextNote
        bra @musicEffects

@musicHeld:
        mov a, sfxChans                 ; the voice is playing a sound effect
        and a, chanBit
        bne @musicNext
        mov a, #$02                     ; 2 ticks left: key off, unless the next note is a tie
        cbne chanTicksLeft+x, @musicWaits
        mov a, musicTieBits
        and a, chanBit
        bne @musicWaits
        or keyOffBits, chanBit
@musicWaits:
        setp
        mov a, <chanVibratoWait+x
        beq @musicTremoloWait
        dec <chanVibratoWait+x
@musicTremoloWait:
        mov a, <chanTremoloWait+x
        beq @musicEffects
        dec <chanTremoloWait+x
@musicEffects:
        clrp
        call Chan_TickEffects
@musicNext:
        inc x
        inc x
        asl chanBit
        bne @musicLoop
        mov a, tempoFadeTicks           ; tempo fade
        beq @sfx
        dec tempoFadeTicks
        movw ya, tempoFadeStep
        addw ya, tempo
        movw tempo, ya
@sfx:
        mov a, #SFX_TEMPO
        clrc
        adc a, sfxTempoCounter
        mov sfxTempoCounter, a
        bbs flags.FLAG_FAST, @sfxTick
        bcc @done
@sfxTick:
        mov x, #SFX_CHANNELS
        mov chanBit, #$01
        mov a, sfxChans
        mov chanScanBits, a
@sfxLoop:
        lsr chanScanBits
        bcc @sfxNext
        mov curChan, x
        dec chanTicksLeft+x
        bne @sfxHeld
        call Seq_NextNote
        bra @sfxEffects

@sfxHeld:
        mov a, #$02                     ; 2 ticks left: key off, unless the next note is a tie
        cbne chanTicksLeft+x, @sfxWaits
        mov a, sfxTieBits
        and a, chanBit
        bne @sfxWaits
        or keyOffBits, chanBit
@sfxWaits:
        setp
        mov a, <chanVibratoWait+x
        beq @sfxTremoloWait
        dec <chanVibratoWait+x
@sfxTremoloWait:
        mov a, <chanTremoloWait+x
        beq @sfxEffects
        dec <chanTremoloWait+x
@sfxEffects:
        clrp
        call Chan_TickEffects
@sfxNext:
        inc x
        inc x
        asl chanBit
        bne @sfxLoop
@done:
        ret
