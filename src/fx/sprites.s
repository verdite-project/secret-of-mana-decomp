; fx/sprites.s
; C1:3D8F-C1:4161
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Fx_InitSprites, Fx_AllocSprite, Fx_HideSprite, Fx_FreeSprite, Fx_DrawSprite
.export Fx_QueueOamUpload

; Initialises the sprite pool: 64 FxSprite ($400 heap bytes, OAM entries 0-63, hidden) and 16
; FxSpriteGroup ($100 bytes) of 4 consecutive sprites; fxOamBuffer = oamBuffer (not allocated).
; In: A low byte = mode (bit 0 -> fxSingleSprites, bit 1 -> fxNoOamHighWrites; both callers
; set bit 0), A high byte = group priority (sprite priority = it / 4).
Fx_InitSprites:
@itemsLeft = $01                        ; sprites left (byte), then groups left (word)
@enteredA = $03                         ; stack: A at entry, the copy the prologue pushed
@groupPriority = $03                    ; A high byte at entry
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0002
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    pha
    and #$02
    sta a:.loword(fxNoOamHighWrites)
    pla
    and #$01
    sta a:.loword(fxSingleSprites)
    xba
    sta z:@groupPriority
    stz a:.loword(fxSpriteClearedByte)
    lda #$00
    ldx #$0400
    jsr Fx_AllocFilled
    stx a:.loword(fxSprites)
    ldx #.loword(oamBuffer)
    stx a:.loword(fxOamBuffer)
    lda #$00
    ldx #$0100
    jsr Fx_AllocFilled
    stx a:.loword(fxSpriteGroups)
    ldx a:.loword(fxSprites)
    lda #$40
    sta z:@itemsLeft
@loop1:
    phx
    rep #$20
    .a16
    lda #$FFF0
    sta a:FxSprite::posY,x
    stz a:FxSprite::posX,x
    sep #$20
    .a8
    lda #$40
    sec
    sbc z:@itemsLeft
    sta a:FxSprite::oamIndex,x
    lda z:@groupPriority
    lsr a
    lsr a
    sta a:FxSprite::priority,x
    stz a:FxSprite::active,x
    jsr Fx_WriteSpriteToOam
    plx
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:@itemsLeft
    bne @loop1
    ldx a:.loword(fxSpriteGroups)
    ldy a:.loword(fxSprites)
    rep #$20
    .a16
    lda #$0010
    sta z:@itemsLeft
@loop2:
    tya
    sta a:FxSpriteGroup::sprites,x
    tay
    txa
    sta a:FxSprite::group,y
    clc
    tya
    adc #$0010
    tay
    sta a:FxSpriteGroup::sprites+2,x
    txa
    sta a:FxSprite::group,y
    clc
    tya
    adc #$0010
    tay
    sta a:FxSpriteGroup::sprites+4,x
    txa
    sta a:FxSprite::group,y
    clc
    tya
    adc #$0010
    tay
    sta a:FxSpriteGroup::sprites+6,x
    txa
    sta a:FxSprite::group,y
    clc
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    lda #$10
    sec
    sbc z:@itemsLeft
    asl a
    asl a
    sta a:FxSpriteGroup::firstOamIndex,x
    asl a
    sta a:FxSpriteGroup::groupTimes8,x
    lda z:@groupPriority
    sta a:FxSpriteGroup::priority,x
    rep #$20
    .a16
    clc
    txa
    adc #$0010
    tax
    dec z:@itemsLeft
    bne @loop2
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Frees fxSprites and fxSpriteGroups, and passes fxOamBuffer (oamBuffer, not a heap block) to
; Fx_Free too.
; Never runs: nothing references it.
Fx_FreeSprites:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    ldx a:.loword(fxSprites)
    jsr Fx_Free
    ldx a:.loword(fxSpriteGroups)
    jsr Fx_Free
    ldx a:.loword(fxOamBuffer)
    jsr Fx_Free
    plb
    plp
    pld
    rts

; Writes one sprite to its OAM entry (oamIndex) in fxOamBuffer: Y = $F0 if inactive or off screen
; (posY + 16 >= $F0 or posX + 16 >= $110); else tile, position and attributes (flip bits, priority,
; palette, tileHigh), plus the size and x bit 8 in the high table unless fxNoOamHighWrites.
; In: X = FxSprite. Out: Y = the sprite, X = an address in the OAM buffer (X is not kept).
Fx_WriteSpriteToOam:
@attrBits = $01                         ; stack: OAM attribute byte without the flip bits: priority, palette, tile bit 8 (flags bits 6-7 are ored in on the way to OamEntry::attr)
@highBits = $01                         ; stack: the sprite's two bits of the OAM high table: size (flags bit 1), X bit 8; shifted into place
@oamIndex = $01
@shiftCount = $02                       ; oamIndex & 3, plus 1: 2-bit shifts to the entry's pair in the high table
@highBitsMask = $03                     ; the entry's two bits, then inverted to keep the others
    phd
    php
    rep #$20
    .a16
    phb
    phx
    tsc
    tcd
    sep #$20
    .a8
    txy
    lda a:FxSprite::oamIndex,x
    sta z:@oamIndex
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(fxOamBuffer)
    tax
    lda a:FxSprite::active,y
    and #$00FF
    beq @hide
    lda a:FxSprite::posY,y
    clc
    adc #$0010
    cmp #$00F0
    bcs @hide
    lda a:FxSprite::posX,y
    clc
    adc #$0010
    cmp #$0110
    bcc @visible
@hide:
    sep #$20
    .a8
    lda #$F0
    sta a:OamEntry::posY,x
    jmp @done
@visible:
    sep #$20
    lda a:FxSprite::priority,y
    and #$03
    asl a
    asl a
    asl a
    pha
    lda a:FxSprite::palette,y
    and #$07
    ora @attrBits,s
    asl a
    sta @attrBits,s
    lda a:FxSprite::tileHigh,y
    and #$01
    ora @attrBits,s
    sta @attrBits,s
    lda a:FxSprite::flags,y
    and #$C0
    ora @attrBits,s
    sta a:OamEntry::attr,x
    lda a:FxSprite::tile,y
    sta a:OamEntry::tile,x
    lda a:FxSprite::posY,y
    sta a:OamEntry::posY,x
    lda a:FxSprite::posX,y
    sta a:OamEntry::posX,x
    lda a:.loword(fxNoOamHighWrites)
    bne @skipHighBits
    lda a:FxSprite::flags,y
    and #$02
    sta @highBits,s
    lda a:FxSprite::posX+1,y
    and #$01
    ora @highBits,s
    sta @highBits,s
    lda z:@oamIndex
    and #$03
    inc a
    sta z:@shiftCount
    lda #$03
    sta z:@highBitsMask
    pla
@loop:
    dec z:@shiftCount
    beq @writeHighBits
    asl a
    asl a
    asl z:@highBitsMask
    asl z:@highBitsMask
    bra @loop
@writeHighBits:
    pha
    lda z:@highBitsMask
    eor #$FF
    sta z:@highBitsMask
    lda z:@oamIndex
    lsr a
    lsr a
    rep #$20
    .a16
    and #$001F
    clc
    adc a:.loword(fxOamBuffer)
    tax
    sep #$20
    .a8
    lda a:OamBuffer::highTable,x
    and z:@highBitsMask
    ora @highBits,s
    sta a:OamBuffer::highTable,x
@skipHighBits:
    pla
@done:
    pla
    pla
    pla
    plp
    pld
    rts

; Finds a free sprite, last first: an inactive one of priority A, else any inactive one.
; In: A low byte = priority. Out: X = FxSprite, or 0 (none, or no pool).
Fx_FindFreeSprite:
@priority = $01                         ; A low byte at entry, kept in the pushed-DB byte (PLA'd at the end)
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
    ldx a:.loword(fxSprites)
    beq @return
    sta z:@priority
    clc
    rep #$20
    .a16
    txa
    adc #$0400
    tax
    sep #$20
    .a8
    ldy #$0040
@loop1:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:FxSprite::active,x
    bne @nextSamePriority
    lda a:FxSprite::priority,x
    cmp z:@priority
    beq @return
@nextSamePriority:
    dey
    bne @loop1
    clc
    rep #$20
    .a16
    txa
    adc #$0400
    tax
    sep #$20
    .a8
    ldy #$0040
@loop2:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:FxSprite::active,x
    beq @return
    dey
    bne @loop2
    ldx #$0000
@return:
    pla
    plp
    pld
    rts

; Finds a free sprite group, last first: an inactive one of priority A, else any inactive one.
; In: A low byte = priority. Out: X = FxSpriteGroup, or 0 (none, or no pool).
; Never runs: its only caller is the group path of Fx_AllocSprite, and fxSingleSprites is always 1.
Fx_FindFreeSpriteGroup:
@priority = $01                         ; A low byte at entry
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
    ldx a:.loword(fxSpriteGroups)
    beq @return
    sta z:@priority
    clc
    rep #$20
    .a16
    txa
    adc #$0100
    tax
    sep #$20
    .a8
    ldy #$0010
@loop1:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:FxSpriteGroup::active,x
    bne @nextSamePriority
    lda a:FxSpriteGroup::priority,x
    cmp z:@priority
    beq @return
@nextSamePriority:
    dey
    bne @loop1
    clc
    rep #$20
    .a16
    txa
    adc #$0100
    tax
    sep #$20
    .a8
    ldy #$0010
@loop2:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:FxSpriteGroup::active,x
    beq @return
    dey
    bne @loop2
    ldx #$0000
@return:
    pla
    plp
    pld
    rts

; Allocates a sprite and marks it active with priority A. In: A low byte = priority.
; Out: X = FxSprite, or 0 when none is free. With fxSingleSprites = 0 it allocates a group
; instead, but that path pulls 2 bytes more than it pushed (plx) and cannot return; both pools
; are set up with fxSingleSprites = 1.
Fx_AllocSprite:
@spritesLeft = $01                      ; the group's 4 sprites
@priority = $02                         ; A low byte at entry
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    sta z:@priority
    lda a:.loword(fxSingleSprites)
    beq @allocGroup
    lda z:@priority
    jsr Fx_FindFreeSprite
    cpx #$0000
    beq @return
    lda #$01
    sta a:FxSprite::active,x
    lda z:@priority
    sta a:FxSprite::priority,x
    bra @return
@allocGroup:
    ; Never runs: fxSingleSprites is always 1 (Fx_InitSprites is called with $0F01 and $0F03 only).
    lda z:@priority
    jsr Fx_FindFreeSpriteGroup
    cpx #$0000
    beq @return
    lda #$01
    sta a:FxSpriteGroup::active,x
    lda z:@priority
    sta a:FxSpriteGroup::priority,x
    lda #$04
    sta z:@spritesLeft
@loop:
    ldy a:FxSpriteGroup::sprites,x
    lda #$01
    sta a:FxSprite::active,y
    lda z:@priority
    sta a:FxSprite::priority,y
    inx
    inx
    dec z:@spritesLeft
    bne @loop
    plx
@return:
    plb
    pla
    pla
    plp
    pld
    rts

; Hides a sprite: posY = -16, posX = 0 and its OAM entry's y = $F0 (it stays allocated).
; In: X = FxSprite. Out: X = its OAM entry.
Fx_HideSprite:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$FFF0
    sta a:FxSprite::posY,x
    stz a:FxSprite::posX,x
    lda a:FxSprite::oamIndex,x
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(fxOamBuffer)
    tax
    sep #$20
    .a8
    lda #$F0
    sta a:OamEntry::posY,x
    plb
    plp
    pld
    rts

; Frees a sprite: posY = -16, posX = 0, active = 0 and its OAM entry's y = $F0.
; In: X = FxSprite (DB = $7E). Out: X = its OAM entry.
Fx_FreeSpriteEntry:
    phd
    php
    rep #$20
    .a16
    lda #$FFF0
    sta a:FxSprite::posY,x
    stz a:FxSprite::posX,x
    stz a:FxSprite::active,x
    lda a:FxSprite::oamIndex,x
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(fxOamBuffer)
    tax
    sep #$20
    .a8
    lda #$F0
    sta a:OamEntry::posY,x
    plp
    pld
    rts

; Frees a sprite (fxSingleSprites set) or a group with its 4 sprites. In: X = FxSprite or
; FxSpriteGroup.
Fx_FreeSprite:
@spritesLeft = $01                      ; the group's 4 sprites
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda a:.loword(fxSingleSprites)
    beq @freeGroup
    jsr Fx_FreeSpriteEntry
    bra @return
@freeGroup:
    ; Never runs: fxSingleSprites is always 1 (Fx_InitSprites is called with $0F01 and $0F03 only).
    stz a:FxSpriteGroup::active,x
    txy
    lda #$04
    sta z:@spritesLeft
@loop:
    phy
    ldx a:FxSpriteGroup::sprites,y
    jsr Fx_FreeSpriteEntry
    ply
    iny
    iny
    dec z:@spritesLeft
    bne @loop
@return:
    plb
    pla
    plp
    pld
    rts

; Writes the sprite to its OAM entry (Fx_WriteSpriteToOam with DB = $7E). In: X = FxSprite.
; Out: Y = the sprite, X = an address in the OAM buffer (X is not kept).
Fx_DrawSprite:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    jsr Fx_WriteSpriteToOam
    plb
    plp
    pld
    rts

; Queues a DMA of the $220 bytes at fxOamBuffer to OAM address 0 (kind FX_DMA_OAM, group $FF);
; nothing when fxOamBuffer is 0.
Fx_QueueOamUpload:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    ldx a:.loword(fxOamBuffer)
    beq @return
    lda #$FF
    xba
    lda #FX_DMA_OAM
    jsr Fx_AllocDmaDescriptor
    lda #$7E
    sta a:FxDma::source+2,x
    rep #$20
    .a16
    lda a:.loword(fxOamBuffer)
    sta a:FxDma::source,x
    lda #$0220
    sta a:FxDma::size,x
    stz a:FxDma::dest,x
    sep #$20
    .a8
    jsr Fx_SubmitDmaDescriptor
@return:
    plb
    plp
    pld
    rts
