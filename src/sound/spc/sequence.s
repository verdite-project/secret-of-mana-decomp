; Reading a channel's sequence: notes, pitch, command dispatch, look-ahead.

; Run the channel's sequence up to and including its next note.  X = curChan.
; Commands are executed on the way; SeqCmd_End leaves through the caller's caller.
Seq_NextNote:
        call Seq_ReadByte
        cmp a, #FIRST_COMMAND
        bcc @note
        call Seq_DispatchCommand
        bra Seq_NextNote

@note:
        mov y, #$00                     ; A = pitch (0-11 note, 12 tie, 13 rest), Y = length index
        mov x, #NOTE_LENGTHS
        div ya, x
        mov x, curChan
        mov a, Note_LengthTicks+y
        mov chanTicksLeft+x, a
        call Seq_PeekNextNote
        cmp seqByte, #NOTE_TIE
        bcc @pitched
        cmp seqByte, #NOTE_REST         ; rest
        bcs @done
        jmp @slide                      ; tie: only a pending pitch slide is started

@done:
        ret

@pitched:
        cmp x, #SFX_CHANNELS
        bcs @start
        mov a, sfxChans                 ; the voice is playing a sound effect: no note
        and a, chanBit
        bne @done
@start:
        mov a, seqByte
        mov y, #$00
        mov x, #NOTE_LENGTHS
        div ya, x
        mov seqByte, a
        mov x, curChan
        mov a, chanOctave+x             ; note number = octave * 12 + pitch + transpose - 10
        mov y, #$0C
        mul ya
        clrc
        adc a, seqByte
        clrc
        adc a, chanTranspose+x
        setc
        sbc a, #$0A
        mov chanNote+x, a
        call Note_CalcPitch
        mov a, pitchResult
        mov chanPitch+x, a
        mov a, pitchResult+1
        mov chanPitch+1+x, a
        mov y, #$07                     ; 7: fade in over three stages when there is a delay (Lfo_Step)
        mov a, chanVibratoDepth+x
        beq @tremolo
        cmp a, #$C0                     ; depth $C0 and above (two-sided wave) starts from phase $80
        bcs @vibratoHigh
        mov a, #$00
        bra @vibratoPhase

@vibratoHigh:
        mov a, #$80
@vibratoPhase:
        mov chanVibratoPhase+x, a
        mov a, #$01
        mov chanVibratoTimer+x, a
        mov a, chanVibratoDelay+x
        mov chanVibratoWait+x, a
        beq @vibratoNoRamp
        mov a, y
        bra @vibratoRamp

@vibratoNoRamp:
        mov a, #$00
@vibratoRamp:
        mov chanVibratoRamp+x, a
@tremolo:
        mov a, chanTremoloDepth+x
        beq @clearOffsets
        cmp a, #$C0
        bcs @tremoloHigh
        mov a, #$00
        bra @tremoloPhase

@tremoloHigh:
        mov a, #$80
@tremoloPhase:
        mov chanTremoloPhase+x, a
        mov a, #$01
        mov chanTremoloTimer+x, a
        mov a, chanTremoloDelay+x
        mov chanTremoloWait+x, a
        beq @tremoloNoRamp
        mov a, y
        bra @tremoloRamp

@tremoloNoRamp:
        mov a, #$00
@tremoloRamp:
        mov chanTremoloRamp+x, a
        mov a, #$00
@clearOffsets:
        mov chanVibratoPitch+x, a
        mov chanVibratoPitch+1+x, a
        mov chanTremoloLevel+x, a
        mov chanSlideStep+x, a
        mov chanSlideStep+1+x, a
        cmp x, #SFX_CHANNELS
        bcs @keyOn
        mov a, sfxChans                 ; the voice is playing a sound effect: no key on
        and a, chanBit
        bne @slide
@keyOn:
        or volumeDirty, chanBit
        or pitchDirty, chanBit
        or keyOnBits, chanBit
        call Chan_WriteInstrument
@slide:
        mov a, chanSlideNotes+x         ; pending pitch_slide: retarget the note ...
        beq @slideDone
        clrc
        adc a, chanNote+x
        mov chanNote+x, a
        call Note_CalcPitch
        mov a, chanPitch+x
        mov scratch, a
        mov a, chanPitch+1+x
        mov scratch+1, a
        movw ya, pitchResult            ; ... and spread the pitch difference over chanSlideTicks
        setc
        subw ya, scratch
        movw scratch, ya
        push psw
        bcs @slideRate
        eor scratch, #$FF
        eor scratch+1, #$FF
        incw scratch
@slideRate:
        mov a, chanSlideTicks+x
        bne @slideDivide
        mov scratch, scratch+1
        mov scratch+1, #$00
        bra @slideMin

@slideDivide:
        mov x, a
        mov a, scratch+1
        mov y, #$00
        div ya, x
        mov scratch+1, a
        mov a, scratch
        div ya, x
        mov scratch, a
@slideMin:
        movw ya, scratch                ; a slide moves by at least 1 per tick
        bne @slideSign
        inc scratch
@slideSign:
        pop psw
        bcs @slideStore
        eor scratch, #$FF
        eor scratch+1, #$FF
        incw scratch
@slideStore:
        mov x, curChan
        mov a, scratch
        mov chanSlideStep+x, a
        mov a, scratch+1
        mov chanSlideStep+1+x, a
        mov a, #$00
        mov chanSlideNotes+x, a
@slideDone:
        ret

; A = note number (octave * 12 + semitone).  Returns the S-DSP pitch in pitchResult:
; table pitch of the semitone, scaled by the instrument tuning (chanTuning) and the
; channel detune, then shifted by the octave (the table is for octave 4).
Note_CalcPitch:
        mov x, #$0C                     ; A = note / 12 (octave), Y = note % 12
        mov y, #$00
        div ya, x
        mov x, curChan
        mov pitchOctave, a
        mov a, y
        asl a
        mov y, a
        mov a, Note_PitchTable+y
        mov pitchBase, a
        mov a, Note_PitchTable+1+y
        mov pitchBase+1, a
        mov y, a
        mov a, chanTuning+x             ; fine tune + detune, signed
        clrc
        adc a, chanDetune+x
        push psw
        push a
        mul ya                          ; pitchResult = pitchBase * fine / 256
        movw pitchResult, ya
        mov y, pitchBase
        pop a
        mul ya
        mov a, y
        mov y, #$00
        addw ya, pitchResult
        movw pitchResult, ya
        mov a, chanTuning+1+x           ; scale: add (high byte of that) * scale / 256
        beq @noScale
        mul ya
        mov a, y
        mov y, #$00
        addw ya, pitchResult
        bra @addBase

@noScale:
        mov a, pitchResult
@addBase:
        pop psw
        bmi @octave                     ; fine < 0: the product is the pitch, ratio (256 + fine) / 256
        addw ya, pitchBase              ; fine >= 0: add the table pitch, ratio 1 + fine / 256
@octave:
        movw pitchResult, ya
        mov a, #$04                     ; Note_PitchTable is for note / 12 = 4: shift by the difference
        mov y, pitchOctave
        bmi @shiftDown
        cmp a, pitchOctave
        bcs @shiftDownTest
@shiftUp:
        asl pitchResult
        rol pitchResult+1
        inc a
        cbne pitchOctave, @shiftUp
        bra @done

@shiftDown:
        lsr pitchResult+1
        ror pitchResult
        dec a
@shiftDownTest:
        cbne pitchOctave, @shiftDown
@done:
        ret

; A = command byte ($D2-$FF).  Pushes the handler address and "returns" into it with
; the first operand (if the command has any) in A and seqByte.
Seq_DispatchCommand:
        sbc a, #FIRST_COMMAND           ; carry is set: the caller compared with FIRST_COMMAND
        asl a
        mov y, a
        mov a, SeqCmd_Handlers+1+y
        push a
        mov a, SeqCmd_Handlers+y
        push a
        mov a, y
        lsr a
        mov y, a
        mov a, SeqCmd_OperandCounts+y
        beq Seq_ReadByteDone            ; no operand: RET enters the handler with A = 0

; Next byte of the channel's sequence -> A and seqByte.
Seq_ReadByte:
        mov a, [chanSeqPtr+x]
        mov seqByte, a
        inc chanSeqPtr+x
        bne Seq_ReadByteDone
        inc chanSeqPtr+1+x

Seq_ReadByteDone:
        ret

; Look ahead in the sequence, following jumps and loops without executing anything,
; and record in musicTieBits / sfxTieBits whether the next note is a tie.
Seq_PeekNextNote:
        mov a, chanSeqPtr+x
        mov y, chanSeqPtr+1+x
        movw workPtr, ya
        mov a, chanLoopLevel+x
        mov peekLoopLevel, a
@next:
        mov y, #$00
@peek:
        mov a, [workPtr]+y
        cmp a, #FIRST_COMMAND
        bcc @found
        incw workPtr
        cmp a, #CMD_END                 ; end of the track: not a tie
        beq @found
        cmp a, #CMD_JUMP
        bne @notJump
@follow:
        mov a, [workPtr]+y
        push a
        inc y
        mov a, [workPtr]+y
        mov y, a
        pop a
        addw ya, songAddrDelta
        movw workPtr, ya
        bra @next

@notJump:
        cmp a, #CMD_LOOP_END
        bne @notLoopEnd
        mov y, peekLoopLevel            ; loop_end: does the real pass go back?
        mov a, loopCount+y
        beq @loopBack
        dec a
        bne @loopBack
        dec peekLoopLevel               ; last pass: leave the loop (the level wraps like SeqCmd_LoopEnd)
        mov a, x
        asl a
        dec a
        cbne peekLoopLevel, @next
        clrc
        adc peekLoopLevel, #$04
        bra @next

@loopBack:
        mov a, y
        asl a
        mov y, a
        mov a, loopStart+y
        mov workPtr, a
        mov a, loopStart+1+y
        mov workPtr+1, a
        bra @next

@notLoopEnd:
        cmp a, #CMD_JUMP_ON_PASS
        bne @notPassJump

; jump_on_pass.  SeqCmd_JumpOnPass tests chanPassCount+x against the operand; this copy
; indexes the counter and the sequence with the loop level in Y instead, so it only
; predicts the jump correctly where that level is 0 (channel 0, outside its loops).
        mov y, peekLoopLevel
        mov a, chanPassCount+y
        inc a
        cmp a, [workPtr]+y
        bne @passNoJump
        inc y
        bra @follow

@passNoJump:
        mov y, #$03
        bra @skip

@notPassJump:
        cmp a, #CMD_JUMP_ON_SIGNAL
        bne @other
        mov a, chanBit                  ; jump_on_signal: will jump if the signal is pending
        and a, signalBits
        bne @follow
        mov y, #$02
        bra @skip

@other:
        setc
        sbc a, #FIRST_COMMAND
        mov y, a
        mov a, SeqCmd_OperandCounts+y   ; any other command: skip its operands
        beq @next
        mov y, a
@skip:
        incw workPtr
        dbnz y, @skip
        bra @peek

@found:
        mov y, a
        mov a, chanBit
        cmp y, #NOTE_REST               ; tie if NOTE_TIE <= byte < NOTE_REST
        bcs @noTie
        cmp y, #NOTE_TIE
        bcc @noTie
        cmp x, #SFX_CHANNELS
        bcs @sfxTie
        tset1 musicTieBits
        bra @done

@sfxTie:
        tset1 sfxTieBits
        bra @done

@noTie:
        cmp x, #SFX_CHANNELS
        bcs @sfxNoTie
        tclr1 musicTieBits
        bra @done

@sfxNoTie:
        tclr1 sfxTieBits
@done:
        ret

; Write A to S-DSP register Y.
Dsp_Write:
        mov DSPADDR, y
        mov DSPDATA, a
        ret
