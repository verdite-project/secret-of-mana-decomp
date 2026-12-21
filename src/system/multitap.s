; system/multitap.s
; CF:FE00-D0:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CF"

.export Joypad_ReadMultitap

; Reads the controllers through a multitap when one is plugged into port 2
; (Joypad_DetectMultitap): pads 1-3 into joypadHeld, joypadHeld+2, joypadHeld+4.
; Without a multitap it copies JOY1 and JOY2 and clears the third word.
; Called with JSL from Joypad_ReadHardware. Out: A = $FFFF with a multitap, else 0.
; Sets DB = 0 for the reads; 8-bit A, 16-bit index on entry.
Joypad_ReadMultitap:
@multitapFlags = $01                    ; bit 7 = multitap on port 1, bit 6 = on port 2 (Joypad_DetectMultitap); Joypad_ReadMultitapPort2 clears it after use
@pad3Buttons = $06                      ; JOY4, multitap data line 2
@pad2Buttons = $08                      ; JOY2, multitap data line 1
@pad1Buttons = $0A                      ; JOY1
@returnA = $13                          ; stack: the epilogue's PLA pulls it into A
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0014
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    jsr Joypad_DetectMultitap
    lda z:@multitapFlags
    bit #$40
    rep #$20
    .a16
    beq @noMultitap
    jsr Joypad_ReadMultitapPort2
    lda z:@pad1Buttons
    sta a:joypadHeld
    lda z:@pad2Buttons
    sta a:joypadHeld+2
    lda z:@pad3Buttons
    sta a:joypadHeld+4
    lda #$FFFF
    bra @done
@noMultitap:
    ; no multitap: the two auto-read pads, no third pad
    lda a:JOY1L
    sta a:joypadHeld
    lda a:JOY2L
    sta a:joypadHeld+2
    lda #$0000
    sta a:joypadHeld+4
@done:
    plb
    sta @returnA,s                      ; keep A through the epilogue
    tsc
    clc
    adc #$0012
    tcs
    pla
    plp
    pld
    rtl

Multitap_Signature0:
    .incbin "assets/misc/multitap_str0.bin"

; Detects multitaps: waits for auto-read to end, then with the latch held high reads 8 bits of
; data line 2 of each port, then 8 more with it released. A port whose first byte is $FF and
; second is not is a multitap. Uses the caller's frame (D unchanged; port1/port2 Latched/ReleasedBits at z:$11-$14 scratch).
; Out: caller's multitapFlags bit 7 = multitap on port 1, bit 6 = on port 2.
Joypad_DetectMultitap:
@multitapFlags = $01                    ; bit 7 = multitap on port 1, bit 6 = on port 2 (Joypad_DetectMultitap); Joypad_ReadMultitapPort2 clears it after use
@port1ReleasedBits = $11                ; the next 8 bits with the latch released
@port1LatchedBits = $12                 ; 8 bits of data line 2 of port 1 with the latch high
@port2ReleasedBits = $13                ; as port1ReleasedBits, port 2
@port2LatchedBits = $14                 ; as port1LatchedBits, port 2
    php
    sep #$30
    .a8
    .i8
    stz z:@multitapFlags
@waitAutoRead:
    lda a:HVBJOY
    and #HVBJOY_JOYPAD_BUSY
    bne @waitAutoRead
    stz a:JOYSER0                       ; latch low, then high (the store of 1 below)
    lda #$01
    sta a:JOYSER0
    ldx #$08
@readLatched:
    lda a:JOYSER0
    lsr a
    lsr a
    rol z:@port1LatchedBits
    lda a:JOYSER1
    lsr a
    lsr a
    rol z:@port2LatchedBits
    dex
    bne @readLatched
    stz a:JOYSER0                       ; latch low
    ldx #$08
@readReleased:
    lda a:JOYSER0
    lsr a
    lsr a
    rol z:@port1ReleasedBits
    lda a:JOYSER1
    lsr a
    lsr a
    rol z:@port2ReleasedBits
    dex
    bne @readReleased
    lda z:@port1LatchedBits
    cmp #$FF
    bne @checkPort2
    lda z:@port1ReleasedBits
    cmp #$FF
    beq @checkPort2
    lda #$80
    sta z:@multitapFlags
@checkPort2:
    lda z:@port2LatchedBits
    cmp #$FF
    bne @done
    lda z:@port2ReleasedBits
    cmp #$FF
    beq @done
    lda #$40
    ora z:@multitapFlags
    sta z:@multitapFlags
@done:
    plp
    rts

Multitap_Signature1:
    .incbin "assets/misc/multitap_str1.bin"

; Reads five pads through a multitap on port 2: pad 1 = JOY1, pads 2 and 3 = JOY2 and
; JOY4 (data lines 1 and 2 of port 2), then with WRIO bit 7 low it clocks 16 bits of
; pads 4 and 5 serially. Uses the caller's frame (D unchanged).
; Out: caller's pad1Buttons-pad5Buttons (z:$0A, $08, $06, $04, $02); pad1Signature-pad5Signature
; (z:$10-$0C) the signature nibbles plus one more bit per pad; multitapFlags cleared.
Joypad_ReadMultitapPort2:
@multitapFlags = $01                    ; bit 7 = multitap on port 1, bit 6 = on port 2 (Joypad_DetectMultitap); Joypad_ReadMultitapPort2 clears it after use
@pad5Buttons = $02                      ; clocked serially with WRIO bit 7 low; not copied out
@pad4Buttons = $04                      ; clocked serially with WRIO bit 7 low; not copied out
@pad3Buttons = $06                      ; JOY4, multitap data line 2
@pad2Buttons = $08                      ; JOY2, multitap data line 1
@pad1Buttons = $0A                      ; JOY1
@pad5Signature = $0C                    ; as pad1Signature
@pad4Signature = $0D                    ; as pad1Signature
@pad3Signature = $0E                    ; as pad1Signature
@pad2Signature = $0F                    ; as pad1Signature
@pad1Signature = $10                    ; low nibble of the pad word plus one more serial bit; not read
    php
    sep #$30
    .a8
    .i8
    stz z:@multitapFlags
@waitAutoRead:
    lda a:HVBJOY
    and #HVBJOY_JOYPAD_BUSY
    bne @waitAutoRead
    lda a:JOY1H
    sta z:@pad1Buttons+1
    lda a:JOY1L
    sta z:@pad1Buttons
    and #$0F
    sta z:@pad1Signature
    lda a:JOYSER0
    lsr a
    rol z:@pad1Signature
    lda a:JOY2H
    sta z:@pad2Buttons+1
    lda a:JOY2L
    sta z:@pad2Buttons
    and #$0F
    sta z:@pad2Signature
    lda a:JOY4H
    sta z:@pad3Buttons+1
    lda a:JOY4L
    sta z:@pad3Buttons
    and #$0F
    sta z:@pad3Signature
    lda a:JOYSER1
    lsr a
    rol z:@pad2Signature
    lsr a
    rol z:@pad3Signature
    stz a:WRIO                          ; select the second pair of multitap pads
    ldy #$10
@readPads45:
    lda a:JOYSER1
    rep #$20
    .a16
    lsr a
    rol z:@pad4Buttons
    lsr a
    rol z:@pad5Buttons
    sep #$20
    .a8
    dey
    bne @readPads45
    lda z:@pad4Buttons
    and #$0F
    sta z:@pad4Signature
    lda z:@pad5Buttons
    and #$0F
    sta z:@pad5Signature
    lda a:JOYSER1
    lsr a
    rol z:@pad4Signature
    lsr a
    rol z:@pad5Signature
    lda #$80
    sta a:WRIO                          ; select the first pair again
    plp
    rts

Multitap_Signature2:
    .incbin "assets/misc/multitap_str2.bin"
    .incbin "rom/CFFFD3.bin"
