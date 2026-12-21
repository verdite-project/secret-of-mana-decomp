; boot/vram.s
; 7E:D5C4-7E:D6D3
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Vram_Init, Vram_AllocUnits, Vram_FreeUnits, Vram_GetOwner

; Allocates vramOwners: 32 zeroed owner bytes, one per 1K-word VRAM unit.
Vram_Init:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    lda #$00
    ldx #$0020
    jsr Mem_AllocFilled
    stx a:.loword(vramOwners)
    plb
    plp
    pld
    rts

; Frees the owner bytes. Unreferenced.
Vram_Shutdown:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    ldx a:.loword(vramOwners)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; In: A low = units, A high = owner (layer code; its high nibble is the alignment step in
; units: 4 for BG tiles, 8 for OBJ, 1 for Tmap_Alloc's tilemaps). Finds that many free consecutive units at an aligned start and
; marks them with the owner. Out: A low = first unit, $FF if none. An owner with high
; nibble 0 would never leave the alignment loop.
Vram_AllocUnits:
@candidatesLeft = $01                   ; aligned start units left to try: 32 halved per alignment bit
@unitsToMark = $01
@unitCount = $02                        ; A low at entry
@runLeft = $03                          ; free units still to find from the candidate
@owner = $04                            ; A high at entry
@alignStep = $05                        ; owner >> 4 (high byte cleared)
@candidate = $07                        ; vramOwners address of the start unit tried
@enteredA = $07                         ; stack: A at entry, the copy the prologue pushed
@returnA = $07                          ; stack: the epilogue's PLA pulls it into A
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    sta z:@unitCount
    xba
    sta z:@owner
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:@alignStep
    stz z:@alignStep+1
    lda #$20
    sta z:@candidatesLeft
    lda z:@alignStep
    ldx a:.loword(vramOwners)
@alignLoop:
    lsr a
    bcs @scanLoop
    lsr z:@candidatesLeft
    bra @alignLoop
@scanLoop:
    lda a:$0000,x
    bne @nextCandidate
    stx z:@candidate
    lda z:@unitCount
    sta z:@runLeft
@runLoop:
    dec z:@runLeft
    beq @runFound
    inx
    lda a:$0000,x
    beq @runLoop
    ldx z:@candidate
@nextCandidate:
    clc
    rep #$20
    .a16
    txa
    adc z:@alignStep
    tax
    sep #$20
    .a8
    dec z:@candidatesLeft
    bne @scanLoop
    lda #$FF
    bra @return
@runFound:
    lda z:@unitCount
    sta z:@unitsToMark
    ldx z:@candidate
    lda z:@owner
@markLoop:
    sta a:$0000,x
    inx
    dec z:@unitsToMark
    bne @markLoop
    rep #$20
    .a16
    lda z:@candidate
    sec
    sbc a:.loword(vramOwners)
    sep #$20
    .a8
@return:
    plb
    rep #$20
    .a16
    sta @returnA,s
    tsc
    clc
    adc #$0006
    tcs
    pla
    plp
    pld
    rts

; In: A low = unit. Frees every unit whose owner byte equals that unit's (all VRAM of the
; same layer code). A, X clobbered.
Vram_FreeUnits:
@unitsLeft = $01
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(vramOwners)
    tax
    sep #$20
    .a8
    lda #$20
    sta z:@unitsLeft
    lda a:$0000,x
    ldx a:.loword(vramOwners)
@scanLoop:
    cmp a:$0000,x
    bne @nextUnit
    stz a:$0000,x
@nextUnit:
    inx
    dec z:@unitsLeft
    bne @scanLoop
    plb
    pla
    plp
    pld
    rts

; In: X = VRAM word address. Out: A = the owner byte of its 1K-word unit. X clobbered.
Vram_GetOwner:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    txa
    and #$FC00
    xba
    lsr a
    lsr a
    clc
    adc a:.loword(vramOwners)
    tax
    lda a:$0000,x
    plb
    plp
    pld
    rts
