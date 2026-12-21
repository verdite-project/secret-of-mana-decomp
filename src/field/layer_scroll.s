; field/layer_scroll.s
; C2:A6C5-C2:A801  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Map_ApplyScrollPresetFar

; Far entry of Map_ApplyScrollPreset for Map_Load. Leaves 8-bit A/X/Y. RTL.
Map_ApplyScrollPresetFar:
    jsr Map_ApplyScrollPreset
    rtl

; Applies the map's scroll preset: clears layerScrollState ($40 bytes), takes byte 0 of the 4-byte
; record Map_ScrollPresets + 4 * scrollPreset (low nibble cleared when layer1Width = 0, high nibble when
; layer2Width = 0) back into scrollPreset and its four 2-bit fields into layerScrollState +$00/+$10/
; +$20/+$30. Per layer present: record byte 3 nibble non-zero = Layer_SetWaveFromTable, else byte 1
; (layer 1) / byte 2 (layer 2) nibbles = Layer_SetScrollMode for its two axes. 8-bit A/X/Y. RTS.
Map_ApplyScrollPreset:
    sep #$30
    .a8
    .i8
    lda #$00
    tax
@clearState:
    sta a:layerScrollState,x
    inx
    cpx #$40
    bcc @clearState
    lda z:scrollPreset
    asl a
    asl a
    tax
    lda f:Map_ScrollPresets,x
    ldy z:layer1Width
    bne @testLayer2
    and #$F0
@testLayer2:
    ldy z:layer2Width
    bne @storePreset
    and #$0F
@storePreset:
    sta z:scrollPreset
    and #$03
    sta a:layerScrollState
    lda z:scrollPreset
    lsr a
    lsr a
    and #$03
    sta a:layerScrollState+16
    lda z:scrollPreset
    lsr a
    lsr a
    lsr a
    lsr a
    and #$03
    sta a:layerScrollState+32
    lda z:scrollPreset
    asl a
    rol a
    rol a
    and #$03
    sta a:layerScrollState+48
    ldy #$00
    lda z:layer1Width
    beq @layer2
    lda f:Map_ScrollPresets+3,x
    and #$0F
    beq @layer1Modes
    ; Never runs: no scroll preset that a map header selects has a non-zero byte-3 nibble (presets 20-31, the $FF fill, belong to no map).
    jsr Layer_SetWaveFromTable
    bra @layer2
@layer1Modes:
    lda f:Map_ScrollPresets+1,x
    and #$0F
    jsr Layer_SetScrollMode
    ldy #$10
    lda f:Map_ScrollPresets+1,x
    lsr a
    lsr a
    lsr a
    lsr a
    jsr Layer_SetScrollMode
@layer2:
    ldy #$20
    lda z:layer2Width
    beq @done
    lda f:Map_ScrollPresets+3,x
    lsr a
    lsr a
    lsr a
    lsr a
    beq @layer2Modes
    ; Never runs: no scroll preset that a map header selects has a non-zero byte-3 nibble (presets 20-31, the $FF fill, belong to no map).
    jsr Layer_SetWaveFromTable
    bra @done
@layer2Modes:
    lda f:Map_ScrollPresets+2,x
    and #$0F
    jsr Layer_SetScrollMode
    ldy #$30
    lda f:Map_ScrollPresets+2,x
    lsr a
    lsr a
    lsr a
    lsr a
    jsr Layer_SetScrollMode
@done:
    rts

; Sets one axis's scroll mode from the low nibble of A (Y = axis offset in layerScrollState): 0 nothing;
; 1-7 auto-scroll (+2 = 2) at speed +6/+7 = $0.55, $80.80, 1, 2, 3, 4, 8 pixels (mode 2 stores its $80 in +7 as well: half a pixel with the step's back bit set, the same way as mode 10); 9-15 the same with
; +5 = $80; 8 wave (+2 = 1) with Layer_SetWaveParams from frameCounter & $13FF (frameCounter++).
; In: 8-bit A/X/Y. RTS.
Layer_SetScrollMode:
    .a8
    and #$0F
    beq @done
    cmp #$08
    beq @mode8Wave
    bcc @setAutoScroll
    pha
    lda #$80
    sta a:layerScrollState+5,y
    pla
@setAutoScroll:
    pha
    lda #$02
    sta a:layerScrollState+2,y
    pla
    and #$07
    dec a
    bne @notSpeed1
    lda #$55
    sta a:layerScrollState+6,y
    rts
@notSpeed1:
    dec a
    bne @testSpeed5
    lda #$80
    sta a:layerScrollState+6,y
@testSpeed5:
    cmp #$05
    bne @storeSpeed
    ; Never runs: no scroll preset that a map header selects has a speed nibble of 7 or 15.
    lda #$08
@storeSpeed:
    sta a:layerScrollState+7,y
@done:
    rts
@mode8Wave:
    ; Never runs: no scroll preset that a map header selects has a mode nibble of 8 (presets 5 and 9 do).
    lda #$01
    sta a:layerScrollState+2,y
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:frameCounter
    inc z:frameCounter
    and #$13FF
    jmp Layer_SetWaveParams

; Wave scroll for a layer: Layer_SetWaveParams for axis Y with the word at Map_ScrollPresets + X and for
; axis Y+$10 with the word at +X+2 (the preset record itself: the A * 2 it computes is never used), then
; mode 3 at +2 of axes Y+$10 and Y+$20 (Y is already advanced: the first axis keeps mode 0, and for layer 2 the second store lands at layerScrollState+$42, past the four records). In: X = record offset (kept), Y = axis offset.
; Out: Y = Y+$10. 8-bit A. RTS.
; Never runs: called only for a non-zero byte-3 nibble of the scroll preset, which no preset a map header selects has.
Layer_SetWaveFromTable:
    .a8
    and #$0F
    asl a
    phx
    rep #$20
    .a16
    lda f:$7FFFFF & Map_ScrollPresets,x
    jsr Layer_SetWaveParams
    rep #$20
    tya
    clc
    adc #$0010
    tay
    lda f:$7FFFFF & (Map_ScrollPresets+2),x
    jsr Layer_SetWaveParams
    sep #$20
    .a8
    lda #$03
    sta a:layerScrollState+2,y
    sta a:layerScrollState+18,y
    plx
    rts

; Stores wave parameters for axis Y from the word in A: layerScrollState +$0A = (A & $1F) << 5,
; +$0C = bits 5-7 of A + 1, +$0E = high byte of A + 1 (word), +$06 = 0 (word). Leaves 8-bit A. RTS.
; Never runs: called only for wave scrolling; no map header selects a scroll preset with a wave nibble (8: presets 5 and 9) or a byte-3 nibble (20-31, the $FF fill).
Layer_SetWaveParams:
    rep #$20
    .a16
    pha
    and #$001F
    xba
    lsr a
    lsr a
    lsr a
    sta a:layerScrollState+10,y
    pla
    sep #$20
    .a8
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    sta a:layerScrollState+12,y
    xba
    rep #$20
    .a16
    and #$00FF
    inc a
    sta a:layerScrollState+14,y
    lda #$0000
    sta a:layerScrollState+6,y
    sep #$20
    .a8
    rts
