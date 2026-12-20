; system/multitap.s
; CF:FE00-D0:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CF"

.export Joy_ReadMultitap

; Reads the controllers through a multitap when one is plugged into port 2
; (Joy_DetectMultitap): pads 1-3 into joypadHeld, joypadHeld+2, joypadHeld+4.
; Without a multitap it copies JOY1 and JOY2 and clears the third word.
; Called with JSL from Joy_ReadHardware. Out: A = $FFFF with a multitap, else 0.
; Sets DB = 0 for the reads; 8-bit A, 16-bit index on entry.
Joy_ReadMultitap:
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
    jsr Joy_DetectMultitap
    lda z:$01
    bit #$40
    rep #$20
    .a16
    beq @noMultitap
    jsr Joy_ReadMultitapPort2
    lda z:$0A
    sta a:joypadHeld
    lda z:$08
    sta a:joypadHeld+2
    lda z:$06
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
    sta $13,s                           ; keep A through the epilogue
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
; second is not is a multitap. Uses the caller's frame (D unchanged; z:$11-$14 scratch).
; Out: caller's z:$01 bit 7 = multitap on port 1, bit 6 = on port 2.
Joy_DetectMultitap:
    php
    sep #$30
    .a8
    .i8
    stz z:$01
@waitAutoRead:
    lda a:HVBJOY
    and #$01
    bne @waitAutoRead
    stz a:JOYSER0                       ; latch high
    lda #$01
    sta a:JOYSER0
    ldx #$08
@readLatched:
    lda a:JOYSER0
    lsr a
    lsr a
    rol z:$12
    lda a:JOYSER1
    lsr a
    lsr a
    rol z:$14
    dex
    bne @readLatched
    stz a:JOYSER0                       ; latch low
    ldx #$08
@readReleased:
    lda a:JOYSER0
    lsr a
    lsr a
    rol z:$11
    lda a:JOYSER1
    lsr a
    lsr a
    rol z:$13
    dex
    bne @readReleased
    lda z:$12
    cmp #$FF
    bne @checkPort2
    lda z:$11
    cmp #$FF
    beq @checkPort2
    lda #$80
    sta z:$01
@checkPort2:
    lda z:$14
    cmp #$FF
    bne @done
    lda z:$13
    cmp #$FF
    beq @done
    lda #$40
    ora z:$01
    sta z:$01
@done:
    plp
    rts

Multitap_Signature1:
    .incbin "assets/misc/multitap_str1.bin"

; Reads five pads through a multitap on port 2: pad 1 = JOY1, pads 2 and 3 = JOY2 and
; JOY4 (data lines 1 and 2 of port 2), then with WRIO bit 7 low it clocks 16 bits of
; pads 4 and 5 serially. Uses the caller's frame (D unchanged).
; Out: caller's z:$0A pad 1, z:$08 pad 2, z:$06 pad 3, z:$04 pad 4, z:$02 pad 5;
; z:$0C-$10 the signature nibbles plus one more bit per pad.
Joy_ReadMultitapPort2:
    php
    sep #$30
    .a8
    .i8
    stz z:$01
@waitAutoRead:
    lda a:HVBJOY
    and #$01
    bne @waitAutoRead
    lda a:JOY1H
    sta z:$0B
    lda a:JOY1L
    sta z:$0A
    and #$0F
    sta z:$10
    lda a:JOYSER0
    lsr a
    rol z:$10
    lda a:JOY2H
    sta z:$09
    lda a:JOY2L
    sta z:$08
    and #$0F
    sta z:$0F
    lda a:JOY4H
    sta z:$07
    lda a:JOY4L
    sta z:$06
    and #$0F
    sta z:$0E
    lda a:JOYSER1
    lsr a
    rol z:$0F
    lsr a
    rol z:$0E
    stz a:WRIO                          ; select the second pair of multitap pads
    ldy #$10
@readPads45:
    lda a:JOYSER1
    rep #$20
    .a16
    lsr a
    rol z:$04
    lsr a
    rol z:$02
    sep #$20
    .a8
    dey
    bne @readPads45
    lda z:$04
    and #$0F
    sta z:$0D
    lda z:$02
    and #$0F
    sta z:$0C
    lda a:JOYSER1
    lsr a
    rol z:$0D
    lsr a
    rol z:$0C
    lda #$80
    sta a:WRIO                          ; select the first pair again
    plp
    rts

Multitap_Signature2:
    .incbin "assets/misc/multitap_str2.bin"
    .incbin "rom/CFFFD3.bin"
