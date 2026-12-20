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
; units: 4 for BG, 8 for OBJ). Finds that many free consecutive units at an aligned start and
; marks them with the owner. Out: A low = first unit, $FF if none.
Vram_AllocUnits:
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
    lda $07,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    sta z:$02
    xba
    sta z:$04
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$05
    stz z:$06
    lda #$20
    sta z:$01
    lda z:$05
    ldx a:.loword(vramOwners)
@alignLoop:
    lsr a
    bcs @scanLoop
    lsr z:$01
    bra @alignLoop
@scanLoop:
    lda a:$0000,x
    bne @nextCandidate
    stx z:$07
    lda z:$02
    sta z:$03
@runLoop:
    dec z:$03
    beq @runFound
    inx
    lda a:$0000,x
    beq @runLoop
    ldx z:$07
@nextCandidate:
    clc
    rep #$20
    .a16
    txa
    adc z:$05
    tax
    sep #$20
    .a8
    dec z:$01
    bne @scanLoop
    lda #$FF
    bra @return
@runFound:
    lda z:$02
    sta z:$01
    ldx z:$07
    lda z:$04
@markLoop:
    sta a:$0000,x
    inx
    dec z:$01
    bne @markLoop
    rep #$20
    .a16
    lda z:$07
    sec
    sbc a:.loword(vramOwners)
    sep #$20
    .a8
@return:
    plb
    rep #$20
    .a16
    sta $07,s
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
    sta z:$01
    lda a:$0000,x
    ldx a:.loword(vramOwners)
@scanLoop:
    cmp a:$0000,x
    bne @nextUnit
    stz a:$0000,x
@nextUnit:
    inx
    dec z:$01
    bne @scanLoop
    plb
    pla
    plp
    pld
    rts

; In: X = VRAM word address. Out: A = the owner byte of its 1K-word unit.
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
