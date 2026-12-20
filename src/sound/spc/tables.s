; Dispatch tables and constant data.

Xfer_ModeHandlers:
        .word Xfer_Skip                 ; mode 0 is the end marker and never dispatched
        .word Xfer_Bytes1               ; mode 1
        .word Xfer_Bytes2               ; mode 2
        .word Xfer_Bytes3               ; mode 3
        .word Xfer_Skip                 ; mode 4
        .word Xfer_Skip                 ; mode 5
        .word Xfer_Skip                 ; mode 6
        .word Xfer_MoveBlock            ; mode 7

SeqCmd_Handlers:
        .word SeqCmd_Volume             ; $D2 volume  (1 operand byte)
        .word SeqCmd_VolumeFade         ; $D3 volume_fade  (2 operand bytes)
        .word SeqCmd_Pan                ; $D4 pan  (1 operand byte)
        .word SeqCmd_PanFade            ; $D5 pan_fade  (2 operand bytes)
        .word SeqCmd_PitchSlide         ; $D6 pitch_slide  (2 operand bytes)
        .word SeqCmd_Vibrato            ; $D7 vibrato  (3 operand bytes)
        .word SeqCmd_VibratoOff         ; $D8 vibrato_off
        .word SeqCmd_Tremolo            ; $D9 tremolo  (3 operand bytes)
        .word SeqCmd_TremoloOff         ; $DA tremolo_off
        .word SeqCmd_PanSweep           ; $DB pan_sweep  (2 operand bytes)
        .word SeqCmd_PanSweepOff        ; $DC pan_sweep_off
        .word SeqCmd_NoiseClock         ; $DD noise_clock  (1 operand byte)
        .word SeqCmd_NoiseOn            ; $DE noise_on
        .word SeqCmd_NoiseOff           ; $DF noise_off
        .word SeqCmd_PitchModOn         ; $E0 pitch_mod_on
        .word SeqCmd_PitchModOff        ; $E1 pitch_mod_off
        .word SeqCmd_EchoOn             ; $E2 echo_on
        .word SeqCmd_EchoOff            ; $E3 echo_off
        .word SeqCmd_Octave             ; $E4 octave  (1 operand byte)
        .word SeqCmd_OctaveUp           ; $E5 octave up
        .word SeqCmd_OctaveDown         ; $E6 octave down
        .word SeqCmd_Transpose          ; $E7 transpose  (1 operand byte)
        .word SeqCmd_TransposeAdd       ; $E8 transpose_add  (1 operand byte)
        .word SeqCmd_Detune             ; $E9 detune  (1 operand byte)
        .word SeqCmd_Instrument         ; $EA instrument  (1 operand byte)
        .word SeqCmd_Attack             ; $EB attack  (1 operand byte)
        .word SeqCmd_Decay              ; $EC decay  (1 operand byte)
        .word SeqCmd_SustainLevel       ; $ED sustain_level  (1 operand byte)
        .word SeqCmd_SustainRate        ; $EE sustain_rate  (1 operand byte)
        .word SeqCmd_AdsrDefault        ; $EF adsr_default
        .word SeqCmd_Loop               ; $F0 loop  (1 operand byte)
        .word SeqCmd_LoopEnd            ; $F1 loop_end
        .word SeqCmd_End                ; $F2 end
        .word SeqCmd_Tempo              ; $F3 tempo  (1 operand byte)
        .word SeqCmd_TempoFade          ; $F4 tempo_fade  (2 operand bytes)
        .word SeqCmd_UnusedF5           ; $F5 unused_f5  (1 operand byte)
        .word SeqCmd_UnusedF6           ; $F6 unused_f6  (2 operand bytes)
        .word SeqCmd_UnusedF7           ; $F7 unused_f7  (2 operand bytes)
        .word SeqCmd_GroupVolume        ; $F8 group_volume  (1 operand byte)
        .word SeqCmd_JumpOnPass         ; $F9 jump_on_pass  (3 operand bytes)
        .word SeqCmd_Jump               ; $FA jump  (2 operand bytes)
        .word SeqCmd_JumpOnSignal       ; $FB jump_on_signal  (2 operand bytes)
        .word SeqCmd_PassReset          ; $FC pass_reset
        .word SeqCmd_GroupVolumeExcept  ; $FD group_volume_except  (1 operand byte)
        .word SeqCmd_End                ; $FE end_fe
        .word SeqCmd_End                ; $FF end_ff

; Number of operand bytes of each sequence command, $D2-$FF.
SeqCmd_OperandCounts:
        .byte $01, $02, $01, $02, $02, $03, $00, $03, $00, $02, $00, $01, $00, $00, $00, $00
        .byte $00, $00, $01, $00, $00, $01, $01, $01, $01, $01, $01, $01, $01, $00, $01, $00
        .byte $00, $01, $02, $01, $02, $02, $01, $03, $02, $02, $00, $01, $00, $00

HostCmd_Handlers:
        .word HostCmd_MusicVolume       ; $80 music volume
        .word HostCmd_None              ; $81
        .word HostCmd_None              ; $82
        .word HostCmd_MusicVolumeReport ; $83 music volume, fade progress reported
        .word HostCmd_None              ; $84
        .word HostCmd_None              ; $85
        .word HostCmd_TempoScale        ; $86 tempo scale
        .word HostCmd_None              ; $87
        .word HostCmd_None              ; $88
        .word HostCmd_PitchScale        ; $89 pitch scale
        .word HostCmd_None              ; $8A
        .word HostCmd_None              ; $8B
        .word HostCmd_None              ; $8C
        .word HostCmd_None              ; $8D
        .word HostCmd_None              ; $8E
        .word HostCmd_None              ; $8F
        .word HostCmd_Stop              ; $F0 stop music and sound effects
        .word HostCmd_Stop              ; $F1 stop music
        .word HostCmd_Stop              ; $F2 stop sound effects
        .word HostCmd_StereoMono        ; $F3 stereo
        .word HostCmd_StereoMono        ; $F4 mono
        .word HostCmd_MuteVoices        ; $F5 mute voices
        .word HostCmd_Pause             ; $F6 pause
        .word HostCmd_Pause             ; $F7 resume
        .word HostCmd_FastForward       ; $F8 fast-forward on
        .word HostCmd_FastForward       ; $F9 fast-forward on
        .word HostCmd_FastForward       ; $FA fast-forward off
        .word HostCmd_Signal            ; $FB signal
        .word HostCmd_SfxSwapSides      ; $FC swap sound-effect sides
        .word HostCmd_None              ; $FD
        .word HostCmd_None              ; $FE data transfer (taken by Host_Poll before the table is used)
        .word HostCmd_MeterMode         ; $FF level meter

; S-DSP pitch for note numbers 48-59 (other octaves are shifted from these).  Entry 11,
; $1000, plays a sample at its recorded rate; with the -10 applied in Seq_NextNote that
; is the note "a" of octave 5.  The 13th entry is never read.
Note_PitchTable:
        .word $0879, $08FA, $0983, $0A14, $0AAD, $0B50
        .word $0BFC, $0CB2, $0D74, $0E41, $0F1A, $1000
        .word $10F3

; Four sets of the eight echo FIR coefficients (echo preset byte 3).
Echo_FirPresets:
        .byte $7F, $00, $00, $00, $00, $00, $00, $00
        .byte $0C, $21, $2B, $2B, $13, $FE, $F3, $F9
        .byte $58, $BF, $DB, $F0, $FE, $07, $0C, $0C
        .byte $34, $33, $00, $D9, $E5, $01, $FC, $EB

; Note length in ticks for each of the 15 length indexes (a whole note is 192).
Note_LengthTicks:
        .byte $C0, $90, $60, $40, $48, $30, $20, $24, $18, $10, $0C, $08, $06, $04, $03

; Sequences for host commands $10-$1F (0 = none).
BuiltinSfx_Pointers:
        .word BuiltinSfx_0, BuiltinSfx_1, BuiltinSfx_2, $0000
        .word $0000, $0000, $0000, $0000
        .word $0000, $0000, $0000, $0000
        .word $0000, $0000, $0000, $0000

; Built-in sound effect 0 (host command $10):
; volume 255
; instrument 3
; octave 8
; pitch_slide 40, 116
; vibrato 0, 4, 255
; f24
; end
BuiltinSfx_0:
        .byte $D2, $FF, $EA, $03, $E4, $08, $D6, $28, $74, $D7, $00, $04, $FF, $56, $F2

; Built-in sound effect 1 (host command $11):
; volume 255
; instrument 0
; octave 4
; vibrato 0, 0, 255
; pitch_slide 4, 12
; c24 c+32
; end
BuiltinSfx_1:
        .byte $D2, $FF, $EA, $00, $E4, $04, $D7, $00, $00, $FF, $D6, $04, $0C, $0B, $1B, $F2

; Built-in sound effect 2 (host command $12):
; volume 255
; instrument 3
; octave 7
; vibrato 0, 24, 221
; a48
; pitch_slide 24, 126
; sustain_rate 20
; g8
; end
BuiltinSfx_2:
        .byte $D2, $FF, $EA, $03, $E4, $07, $D7, $00, $18, $DD, $94, $D6, $18, $7E, $EE, $14, $71, $F2

; The registers written from their shadows at the start of every main-loop pass,
; read from the last entry to the first (KON is written last).
Dsp_FlushRegisters:
        .byte DSP_KON, DSP_KOF, DSP_PMON, DSP_NON, DSP_EON, DSP_FLG

Dsp_FlushShadows:
        .byte keyOnBits, keyOffBits, pitchModBits, noiseBits, echoBits, flgShadow
