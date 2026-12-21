; system/far_calls_c1.s
; C1:0000-C1:0100
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Boot_ResetFar, Lz_DecompressFar, Boot_ResetToAlternateFar, Ai_StartFar, Ai_CallReactionFar
.export Ai_RunFar, Fx_InitFieldEffectFar, Fx_UpdateFieldEffectFar, Fx_RunSpellEffectFar

    .res 12, $FF
; Stale far stub (jsr $0040 / rtl), not reached: nothing jumps to C1:000C.
    .byte $20, $40, $00, $6B

; Far entry of the reset path: jml Boot_Reset (resets S and DB, loads the boot program and jumps to
; Boot_Main). Reached from Reset_Entry, the soft reset in Joypad_PollSaveRegs and Title_RunFileSelect. Does not return.
Boot_ResetFar:
    jml Boot_Reset

; Far entry: jsr Lz_Decompress, rtl. Registers as Lz_Decompress expects.
Lz_DecompressFar:
    jsr Lz_Decompress
    rtl

; Far entry: jml Boot_ResetToAlternate (loads the boot program and runs its second entry). Reached
; from Jump_Boot_ReloadProgram. Does not return.
Boot_ResetToAlternateFar:
    jml Boot_ResetToAlternate
    .res 4, $00

; Far entry: jsr Ai_Start, rtl. In: A = AI type id, X = actor record.
; Combat_OnRevive calls it with A = $80 + slot.
Ai_StartFar:
    jsr Ai_Start
    rtl

; Far entry: jsr Ai_CallReaction, rtl. In: A = reaction index 0-2, X = actor.
Ai_CallReactionFar:
    jsr Ai_CallReaction
    rtl

; Far entry: jsr Ai_Run, rtl. In: X = actor. Called once per frame per actor by
; Ai_RunAndApplyAction.
Ai_RunFar:
    jsr Ai_Run
    rtl
    .res 4, $FF

; Far entry: jsr Fx_InitFieldEffect, rtl.
Fx_InitFieldEffectFar:
    jsr Fx_InitFieldEffect
    rtl

; Far entry: jsr Fx_UpdateFieldEffect, rtl.
Fx_UpdateFieldEffectFar:
    jsr Fx_UpdateFieldEffect
    rtl

; Far entry: jsr Fx_RunSpellEffect, rtl.
Fx_RunSpellEffectFar:
    jsr Fx_RunSpellEffect
    rtl
; C1:0040-0078 is the unreached routine the stub at C1:000C calls: with an RTI in nmiVector it repeats WAI
; and a delay loop until JOY2L bit 4 (R of controller 2) reads set, then restores nmiVector (registers saved, RTS).
; C1:0080-00FF: stale copies of the handler helpers at C1:0100-017F (for example C1:0091-00DA
; repeats C1:0111-015A), reached by nothing. The tier 2/3 routines the tracer found in it are named
; Unused_OldCopy_<original name> after the routine they copy.
    .incbin "rom/C1003C.bin"

; C1:0080-00FF is an older copy of C1:0100-017F, byte for byte except the low byte of this jsr's operand
; ($26E0, now Ai_CommitCallDepth, instead of Ai_Restart's $263C), reached by nothing. This label is 5 bytes
; into the copy of Ai_OpEnd (the tracer started at the jsr).
Unused_OldCopy_Ai_OpEnd:
    jsr Ai_CommitCallDepth
    ply
    .a8
    lda #$00
    sta a:Actor::aiAction,y
    lda #$00
    rts

; Older copy of Ai_AdvanceAndYield (C1:0080-00FF repeats C1:0100-017F); unreferenced.
Unused_OldCopy_Ai_AdvanceAndYield:
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:Actor::aiScriptPos,y
    sta a:Actor::aiScriptPos,y
    lda #$0000
    rts

; Older copy of Ai_Advance1 (C1:0080-00FF repeats C1:0100-017F); unreferenced.
Unused_OldCopy_Ai_Advance1:
    rep #$20
    .a16
    tyx
    inc a:Actor::aiScriptPos,x
    lda #$FFFF
    rts

; Older copy of Ai_Advance2 (C1:0080-00FF repeats C1:0100-017F); unreferenced.
Unused_OldCopy_Ai_Advance2:
    rep #$20
    .a16
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0002
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
    rts

; Older copy of Ai_Advance3 (C1:0080-00FF repeats C1:0100-017F); unreferenced.
Unused_OldCopy_Ai_Advance3:
    rep #$20
    .a16
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0003
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
    rts

; Older copy of Ai_Advance4 (C1:0080-00FF repeats C1:0100-017F); unreferenced.
Unused_OldCopy_Ai_Advance4:
    rep #$20
    .a16
    lda a:Actor::aiScriptPos,y
    clc
    adc #$0004
    sta a:Actor::aiScriptPos,y
    lda #$FFFF
    rts

; Older copy of Ai_GetCounter0 (C1:0080-00FF repeats C1:0100-017F); unreferenced.
Unused_OldCopy_Ai_GetCounter0:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:Actor::aiCounters,y
    and #$0F
    plp
    pld
    rts

; Older copy of Ai_GetCounter1 (C1:0080-00FF repeats C1:0100-017F); unreferenced.
Unused_OldCopy_Ai_GetCounter1:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:Actor::aiCounters,y
    lsr a
    lsr a
    lsr a
    lsr a
    plp
    pld
    rts
    .byte $0B, $08, $C2, $20, $E2, $20, $B9
