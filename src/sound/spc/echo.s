; Echo set-up, the level meter and the global fades.

; Silence the echo and move the echo buffer for the delay in echoDelay
; (buffer start = $FA00 - delay * $800).  Starts timer 1 (16 ms) for Echo_Start.
Echo_Stop:
        mov DSPADDR, #DSP_FLG
        mov a, DSPDATA                  ; no echo writes while the buffer moves
        or a, #FLG_ECHO_OFF
        mov DSPDATA, a
        mov a, #$00
        mov y, #DSP_EON
        call Dsp_Write
        mov y, #DSP_EFB
        call Dsp_Write
        mov y, #DSP_EVOLL
        call Dsp_Write
        mov y, #DSP_EVOLR
        call Dsp_Write
        mov y, #DSP_EDL
        mov DSPADDR, y
        mov a, DSPDATA                  ; the delay in effect until now
        and a, #$0F
        mov echoDelayOld, a
        mov a, echoDelay
        call Dsp_Write
        mov y, a                        ; a delay of 0 still needs a 4-byte buffer: treat as 1
        bne @nonZero
        inc a
@nonZero:
        asl a                           ; ESA = $FA - delay * 8
        asl a
        asl a
        eor a, #$FF
        inc a
        clrc
        adc a, #ECHO_BUFFER_END
        mov y, #DSP_ESA
        call Dsp_Write
        mov echoBuffer+1, a
        mov echoBuffer, #$00
        mov CONTROL, #$01
        mov T1DIV, #$80                 ; timer 1: 128 / 8000 Hz = 16 ms, the unit of EDL
        mov CONTROL, #$03
        mov a, T1OUT
        ret

; Clear the new echo buffer, wait out the old and the new delay with echo writes
; off / on, then set echo volume, FIR filter and feedback.
Echo_Start:
        mov a, #$00                     ; clear from echoBuffer to $F9FF
        mov y, a
@clear:
        mov [echoBuffer]+y, a
        inc y
        bne @clear
        inc echoBuffer+1
        cmp echoBuffer+1, #ECHO_BUFFER_END
        bne @clear
        mov a, T1OUT                    ; wait echoDelayOld * 16 ms: the DSP may still write the old buffer
        bra @waitOldTest

@waitOld:
        mov y, T1OUT
        beq @waitOld
        inc a
@waitOldTest:
        cmp a, echoDelayOld
        bcc @waitOld
        mov DSPADDR, #DSP_FLG           ; echo writes on
        mov a, DSPDATA
        and a, #$FF^FLG_ECHO_OFF
        mov DSPDATA, a
        mov a, T1OUT                    ; wait echoDelay * 16 ms
        bra @waitNewTest

@waitNew:
        mov y, T1OUT
        beq @waitNew
        inc a
@waitNewTest:
        cmp a, echoDelay
        bcc @waitNew
        mov a, echoVolume
        mov y, #DSP_EVOLL
        call Dsp_Write
        mov y, #DSP_EVOLR
        call Dsp_Write
        and echoFirPreset, #$03         ; 8 coefficients of the chosen preset to FIR0-FIR7
        mov a, echoFirPreset
        asl a
        asl a
        asl a
        mov y, a
        mov x, #DSP_FIR
@firLoop:
        mov a, Echo_FirPresets+y
        mov DSPADDR, x
        mov DSPDATA, a
        inc y
        mov a, x
        clrc
        adc a, #$10
        mov x, a
        bpl @firLoop
        mov y, #DSP_EFB
        mov a, echoFeedback
        jmp Dsp_Write

; Level meter (host command $FF): instead of the normal status, CPUIO0-3 carry the
; output levels of four voices, alternating between voices 0-3 and 4-7 each pass.
; Each byte: bits 4-6 left, bits 0-2 right (voiceVolume x OUTX), bit 7 = voices 4-7.
Meter_Report:
        mov a, #scratch
        mov scratch3+1, a
        mov a, #voiceVolume
        mov pitchOctave, #$00           ; (pitchOctave is scratch here: bit 7 marks voices 4-7)
        bbs flags.FLAG_METER_HALF, @upper ; this pass: voices 0-3 or 4-7
        mov chanBit, #DSP_OUTX          ; (chanBit is scratch here: the OUTX register number)
        bra @run

@upper:
        mov chanBit, #$40+DSP_OUTX
        clrc
        adc a, #$08
        set1 pitchOctave.7
@run:
        mov scratch4, a
        clrc
        adc a, #$08
        mov chanScanBits, a
@loop:
        mov x, scratch4
        mov y, chanBit
        mov DSPADDR, y
        mov y, DSPDATA
        push y
        mov a, (x)+                     ; left level * OUTX -> bits 4-6
        mul ya
        mov a, y
        and a, #$70
        mov scratch3, a
        pop y
        mov a, (x)+                     ; right level * OUTX -> bits 0-2
        mul ya
        mov a, y
        mov scratch4, x
        mov x, scratch3+1
        xcn a
        and a, #$07
        or a, scratch3
        or a, pitchOctave
        mov (x)+, a
        mov scratch3+1, x
        clrc
        adc chanBit, #$10
        cmp scratch4, chanScanBits
        bne @loop
        movw ya, scratch                ; the four bytes go out on CPUIO0-3
        movw CPUIO0, ya
        movw ya, scratch2
        movw CPUIO2, ya
        eor flags, #$04
        ret

; Step the music volume, tempo scale and pitch scale fades (every 7th main-loop pass).
Global_TickFades:
        mov a, musicVolumeFade          ; music volume
        beq @tempo
        dec musicVolumeFade
        movw ya, musicVolumeStep
        addw ya, musicVolume
        cmp y, musicVolume+1
        movw musicVolume, ya
        beq @tempo
        or volumeDirty, musicChans
@tempo:
        mov a, tempoScaleFade           ; tempo scale
        beq @pitch
        dec tempoScaleFade
        movw ya, tempoScaleStep
        addw ya, tempoScale
        movw tempoScale, ya
@pitch:
        mov a, pitchScaleFade           ; pitch scale
        beq @done
        dec pitchScaleFade
        movw ya, pitchScaleStep
        addw ya, pitchScale
        cmp y, pitchScale+1
        movw pitchScale, ya
        beq @done
        or pitchDirty, musicChans
@done:
        ret
