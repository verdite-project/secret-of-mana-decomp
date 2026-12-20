; Per-tick channel effects and the volume / pitch output to the S-DSP.

; Once per sequencer tick: volume fade, pan fade, pitch slide, pan sweep.
Chan_TickEffects:
        mov a, chanVolumeFade+x
        beq @pan
        dec a
        mov chanVolumeFade+x, a
        mov a, chanVolume+x             ; volume fade
        mov scratch, a
        mov a, chanVolume+1+x
        mov scratch+1, a
        mov a, chanVolumeStep+1+x
        mov y, a
        mov a, chanVolumeStep+x
        addw ya, scratch
        mov chanVolume+x, a
        mov a, y
        cmp a, chanVolume+1+x
        mov chanVolume+1+x, a
        beq @pan                        ; rewrite the voice volume only when the integer part changed
        or volumeDirty, chanBit
@pan:
        mov a, chanPanFade+x
        beq @slide
        dec a
        mov chanPanFade+x, a
        mov a, chanPan+x                ; pan fade
        mov scratch, a
        mov a, chanPan+1+x
        mov scratch+1, a
        mov a, chanPanStep+1+x
        mov y, a
        mov a, chanPanStep+x
        addw ya, scratch
        mov chanPan+x, a
        mov a, y
        cmp a, chanPan+1+x
        mov chanPan+1+x, a
        beq @slide
        or volumeDirty, chanBit
@slide:
        mov a, chanSlideStep+x
        mov scratch, a
        mov a, chanSlideStep+1+x
        mov scratch+1, a
        movw ya, scratch
        beq @sweep
        mov a, chanSlideTicks+x         ; pitch slide
        dec a
        bne @slideStore
        mov chanSlideStep+x, a          ; last tick: clear the step
        mov chanSlideStep+1+x, a
@slideStore:
        mov chanSlideTicks+x, a
        mov a, chanPitch+1+x
        mov y, a
        mov a, chanPitch+x
        addw ya, scratch
        mov chanPitch+x, a
        mov a, y
        mov chanPitch+1+x, a
        or pitchDirty, chanBit
@sweep:
        mov a, chanPanSweepDepth+x
        beq @done
        mov a, chanPanSweepStep+x       ; pan sweep: offset += step, clamped to -128..127
        mov scratch, a
        mov a, chanPanSweepStep+1+x
        mov scratch+1, a
        mov a, chanPanSweep+1+x
        mov y, a
        mov scratch2, a
        mov a, chanPanSweep+x
        addw ya, scratch
        mov chanPanSweep+x, a
        mov a, y
        bbs scratch+1.7, @sweepDown
        bbs scratch2.7, @sweepStore
        bpl @sweepStore
        mov a, #$7F
        bra @sweepStore

@sweepDown:
        bbc scratch2.7, @sweepStore
        bmi @sweepStore
        mov a, #$80
@sweepStore:
        cmp a, chanPanSweep+1+x
        mov chanPanSweep+1+x, a
        beq @sweepTimer
        or volumeDirty, chanBit
@sweepTimer:
        mov a, chanPanSweepTimer+x      ; at the end of the half period turn round
        dec a
        bne @sweepSetTimer
        eor scratch, #$FF
        eor scratch+1, #$FF
        incw scratch
        mov a, scratch
        mov chanPanSweepStep+x, a
        mov a, scratch+1
        mov chanPanSweepStep+1+x, a
        mov a, chanPanSweepPeriod+x
@sweepSetTimer:
        mov chanPanSweepTimer+x, a
@done:
        ret

; Once per main-loop pass: advance vibrato and tremolo, then rewrite the voice's
; VOLL/VOLR and PITCH registers if the channel is flagged in volumeDirty / pitchDirty.
Chan_UpdateOutput:
        mov a, chanVibratoDepth+x
        beq @tremolo
        mov y, a
        mov a, chanVibratoWait+x
        bne @tremolo
        mov a, chanVibratoTimer+x       ; vibrato: a step every chanVibratoPeriod passes, after the delay
        dec a
        bne @vibratoTimer
        mov a, chanVibratoRamp+x
        movw scratch, ya
        mov a, chanVibratoPhase+x
        mov scratch2, a
        call Lfo_Step
        mov chanVibratoPhase+x, a
        asl a
        bne @vibratoScale
        mov y, a
        bra @vibratoStore

@vibratoScale:
        push psw
        push a
        push a
        mov a, scratch
        mov chanVibratoRamp+x, a
        mov y, #$0F                     ; scratch2 = pitch * 15 / 256
        mov a, chanPitch+1+x
        mul ya
        movw scratch2, ya
        mov y, #$0F
        mov a, chanPitch+x
        mul ya
        mov a, y
        mov y, #$00
        addw ya, scratch2
        mov scratch2, a
        pop a                           ; offset = that * magnitude * 2 / 256, negated if phase bit 7 is set
        mul ya
        movw scratch3, ya
        pop a
        mov y, scratch2
        mul ya
        mov a, y
        mov y, #$00
        addw ya, scratch3
        pop psw
        bcc @vibratoStore
        eor a, #$FF
        mov scratch3, a
        mov a, y
        eor a, #$FF
        mov scratch3+1, a
        incw scratch3
        movw ya, scratch3
@vibratoStore:
        mov chanVibratoPitch+x, a
        mov a, y
        mov chanVibratoPitch+1+x, a
        or pitchDirty, chanBit
        mov a, chanVibratoPeriod+x
@vibratoTimer:
        mov chanVibratoTimer+x, a
@tremolo:
        mov a, chanTremoloDepth+x
        beq @output
        mov y, a
        mov a, chanTremoloWait+x
        bne @output
        mov a, chanTremoloTimer+x       ; tremolo: a step every chanTremoloPeriod passes, after the delay
        dec a
        bne @tremoloTimer
        mov a, chanTremoloRamp+x
        movw scratch, ya
        mov a, chanTremoloPhase+x
        mov scratch2, a
        call Lfo_Step
        mov chanTremoloPhase+x, a
        mov chanTremoloLevel+x, a
        mov a, scratch
        mov chanTremoloRamp+x, a
        or volumeDirty, chanBit
        mov a, chanTremoloPeriod+x
@tremoloTimer:
        mov chanTremoloTimer+x, a
@output:
        movw ya, volumeDirty            ; anything to rewrite?
        bne @dirty
        ret

@dirty:
        mov a, x
        and a, #$0F
        mov scratch, a
        xcn a                           ; scratch+1 = voice * $10 (VOLL register)
        lsr a
        mov scratch+1, a
        mov a, chanBit
        and a, volumeDirty
        bne @volume
        jmp @pitch

@volume:
        mov scratch2, #$80              ; centre when mono
        bbs flags.FLAG_MONO, @level
        mov a, chanPan+1+x              ; pan + sweep offset, clamped to 0..$FF
        clrc
        adc a, chanPanSweep+1+x
        push a
        mov a, chanPanSweep+1+x
        pop a
        bmi @panBelow
        bcc @panStore
        mov a, #$FF
        bra @panStore

@panBelow:
        bcs @panStore
        mov a, #$00
@panStore:
        eor a, #$FF                     ; left uses 255 - pan, right uses pan
        mov scratch2, a
@level:
        mov a, chanVolume+1+x
        mov y, a
        mov scratch2+1, a
        mov a, chanTremoloLevel+x       ; tremolo: volume * (1 + m / 128) one way, volume * (1 - m / 128) the other
        asl a
        beq @master
        bcc @tremoloMul
        eor a, #$FF
        inc a
@tremoloMul:
        mul ya
        bcs @master
        mov a, y
        adc a, scratch2+1
        bcc @tremoloSet
        mov a, #$FF
@tremoloSet:
        mov y, a
@master:
        cmp x, #SFX_CHANNELS
        bcs @sfxMaster
        mov a, musicVolume+1            ; music: x musicVolume ...
        mul ya
        mov a, groupExempt              ; ... x groupVolume unless the instrument is the exempt one
        cmp a, chanInstrument+x
        beq @masterDone
        mov a, groupVolume
        bra @masterMul

@sfxMaster:
        mov a, #SFX_VOLUME              ; sound effect: fixed master volume
@masterMul:
        mul ya
@masterDone:
        mov scratch2+1, y
        cmp x, #SFX_CHANNELS
        bcc @sides
        mov1 c, flags.FLAG_SFX_SWAP     ; sound effects with swapped sides: store the levels swapped
        mov1 scratch.0, c
@sides:
        mov a, scratch2
@sideLoop:
        mov y, a
        mov a, scratch2+1
        mul ya
        mov a, chanBit                  ; muted voice
        and a, muteBits
        beq @sideStore
        mov y, #$00
@sideStore:
        mov a, y
        mov y, scratch
        mov voiceVolume+y, a
        lsr a                           ; VOLL / VOLR = level / 2
        mov y, a
        mov a, scratch+1
        cmp x, #SFX_CHANNELS
        bcc @sideWrite
        bbc flags.FLAG_SFX_SWAP, @sideWrite ; swapped sides: write the other register
        eor a, #$01
@sideWrite:
        mov DSPADDR, a
        mov DSPDATA, y
        mov a, scratch2
        eor a, #$FF
        not1 scratch.0
        inc scratch+1
        bbc scratch+1.1, @sideLoop
@pitch:
        set1 scratch+1.1                ; scratch+1 = voice * $10 + PITCHL
        mov a, chanBit
        and a, pitchDirty
        beq @clean
        mov a, chanPitch+x              ; pitch = chanPitch + vibrato offset
        mov scratch2, a
        mov a, chanPitch+1+x
        mov scratch2+1, a
        mov a, chanVibratoPitch+1+x
        mov y, a
        mov a, chanVibratoPitch+x
        addw ya, scratch2
        movw scratch2, ya
        cmp x, #SFX_CHANNELS
        bcs @pitchWrite
        mov a, pitchScale+1             ; music: pitchScale.  Below $80: pitch * (scale + $80) / 256 ...
        eor a, #$80
        push psw
        push a
        mul ya
        movw scratch3, ya
        pop a
        mov y, scratch2
        mul ya
        mov a, y
        mov y, #$00
        addw ya, scratch3
        pop psw
        bmi @pitchWrite
        asl a                           ; ... from $80: pitch + 2 * pitch * (scale - $80) / 256
        push a
        mov a, y
        rol a
        mov y, a
        pop a
        addw ya, scratch2
@pitchWrite:
        mov x, scratch+1
        mov DSPADDR, x
        mov DSPDATA, a
        inc x
        mov DSPADDR, x
        mov DSPDATA, y
        mov x, curChan
@clean:
        mov a, chanBit
        tclr1 volumeDirty
        tclr1 pitchDirty
        ret

; One step of the vibrato / tremolo oscillator, a two-level wave.
; In: Y and scratch+1 = depth byte, scratch = ramp stages left, scratch2 = phase.
; Out: A = new phase (bit 7 = negative, bits 0-6 = magnitude); scratch = ramp left.
; Depth byte: amplitude = (low 6 bits) * 2 + 1.  Bits 7 and 6 both set: the output
; alternates between +amplitude and -amplitude.  Otherwise it alternates between 0 and
; the amplitude, positive if bit 6 is set, negative if it is clear.
Lfo_Step:
        mov a, y                        ; amplitude = (depth & $3F) * 2 + 1
        and a, #$3F
        asl a
        inc a
        bbc scratch+1.7, @toggle        ; depth bits 7 and 6 set: flip the sign of the last level
        bbc scratch+1.6, @toggle
        bbc scratch2.7, @negate
        mov scratch2, #$00
@toggle:
        asl scratch2                    ; the last level was not 0: this one is 0
        bne @rest
        mov y, scratch                  ; ramp stages left: 1/4, then 1/2, then 3/4 of the amplitude
        beq @sign
        bbc scratch.0, @half
        clr1 scratch.0
        lsr a
        lsr a
        bne @sign
        inc a
        bra @sign

@half:
        bbc scratch.1, @threeQuarters
        clr1 scratch.1
        lsr a
        bne @sign
        inc a
        bra @sign

@threeQuarters:
        clr1 scratch.2
        lsr a
        mov scratch3, a
        lsr a
        clrc
        adc a, scratch3
        bne @sign
        inc a
        bra @sign

@rest:
        mov a, #$00
@sign:
        and scratch+1, #$40             ; bit 7 of the result = not (depth bit 6)
        asl scratch+1
        eor scratch+1, #$80
        or a, scratch+1
        bra @done

@negate:
        mov a, scratch2                 ; same magnitude, negative
        or a, #$80
@done:
        ret
