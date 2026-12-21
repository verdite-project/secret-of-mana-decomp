; fx/spell.s
; C1:376A-C1:3BD3
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Fx_PlaySound, Fx_LoadEffect, Fx_SetSpriteFromFrame, Fx_GetActorPosition, Fx_AllocSpriteList
.export Fx_FreeSpriteList, Fx_RunSpellEffect

; Plays sound effect A (sound command 2): In: A low byte = sound id (0 = none), A high byte =
; screen x; the third operand is (x + 8, capped at $FF) / 16 (at least 1) in both nibbles. DB = 0.
Fx_PlaySound:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$00
    pha
    plb
    pla
    cmp #$00
    beq @return
    sta a:soundOperands
    lda #SOUND_CMD_PLAY_SFX
    sta a:soundCommand
    lda #$00
    sta a:soundOperands+1
    xba
    clc
    adc #$08
    bcc @scaleVolume
    lda #$FF
@scaleVolume:
    lsr a
    lsr a
    lsr a
    lsr a
    bne @storeVolume
    lda #$01
@storeVolume:
    sta a:soundOperands+2
    asl a
    asl a
    asl a
    asl a
    ora a:soundOperands+2
    sta a:soundOperands+2
    jsl Sound_Command
@return:
    plb
    plp
    pld
    rts

; Plays the effect's sound: In: A low byte = sound id (0 = none), A high byte non-zero = pan by
; the screenX of slot 0's target, 0 = by the effect's posX; X = FxSpellEffect.
Fx_PlayEffectSound:
@enteredA = $03                         ; stack: A at entry, the copy the prologue pushed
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
    cmp #$00
    beq @return
    xba
    cmp #$00
    beq @usePosX
    xba
    pha
    lda a:FxSpellEffect::slots+FxEffectSlot::target,x
    asl a
    ora #$E0
    xba
    lda #$00
    tax
    lda a:Actor::screenX,x
    xba
    pla
    bra @play
@usePosX:
    lda a:FxSpellEffect::posX,x
    xba
@play:
    jsr Fx_PlaySound
@return:
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Loads an effect definition: Fx_InitSprites, allocates a tile buffer of byte 0 * 32 bytes,
; expands its tiles (Fx_ExpandEffectTiles, source word 1, colour set of the caster slot), waits
; a frame, queues its VRAM blocks (count byte 3, list word 4), plays its sound (word 14) and
; starts its palette layer (Fx_StartPaletteLayer). In: X = definition address in the
; Fx_EffectData bank, Y = FxSpellEffect. Out: X = palette layer. The tile buffer is not freed.
Fx_LoadEffect:
@spellEffect = $01                      ; Y at entry
@tileBuffer = $03                       ; Fx_Alloc of tileCount * 32 bytes
@definition = $05                       ; X at entry, then its offset in Fx_EffectData
@tileCount = $07                        ; definition byte 0
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    stx z:@definition
    sty z:@spellEffect
    lda #$0F
    xba
    lda #$01
    jsr Fx_InitSprites
    rep #$20
    .a16
    lda z:@definition
    sec
    sbc #.loword(Fx_EffectData)
    sta z:@definition
    tax
    lda f:Fx_EffectData,x
    and #$00FF
    sta z:@tileCount
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    jsr Fx_Alloc
    stx z:@tileBuffer
    ldx z:@definition
    lda f:Fx_EffectData+1,x
    tay
    sep #$20
    .a8
    ldx z:@spellEffect
    lda a:FxSpellEffect::caster+1,x
    sec
    sbc #$E0
    lsr a
    xba
    lda z:@tileCount
    ldx z:@tileBuffer
    jsr Fx_ExpandEffectTiles
    jsr Fx_WaitFrame
    ldx z:@definition
    rep #$20
    .a16
    lda f:Fx_EffectData+4,x
    tay
    lda f:Fx_EffectData+3,x
    ldx z:@tileBuffer
    jsr Fx_QueueVramBlocks
    ldx z:@definition
    lda f:Fx_EffectData+14,x
    ldx z:@spellEffect
    jsr Fx_PlayEffectSound
    ldy z:@spellEffect
    ldx z:@definition
    jsr Fx_StartPaletteLayer
    plb
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

; Places sprite *Y from frame word X (offset in Fx_EffectData): $FF hides it (Fx_HideSprite);
; else tile = bits 0-5 (+ $10 from $30) + $100, flags = bits 6-7, and posX / posY = the stack
; arguments (x at z:$08, y at z:$0A) + 4 * the high byte's low / high nibble - 32; then
; Fx_DrawSprite. The palette is not touched. Out: X += 2.
Fx_SetSpriteFromFrame:
@frameWord = $01                        ; low byte: tile bits 0-5, flags bits 6-7; high byte: x / y offset nibbles
@argPosX = $08                          ; stack argument pushed last by the caller
@argPosY = $0A                          ; stack argument pushed first by the caller
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    phx
    lda f:Fx_EffectData,x
    sta z:@frameWord
    ldx a:$0000,y
    sep #$20
    .a8
    lda z:@frameWord
    cmp #$FF
    beq @hide
    rep #$20
    .a16
    and #$003F
    cmp #$0030
    bcc @addTileBase
    clc
    adc #$0010
@addTileBase:
    clc
    adc #$0100
    sta a:FxSprite::tile,x
    sep #$20
    .a8
    lda z:@frameWord
    and #$C0
    sta a:FxSprite::flags,x
    lda z:@frameWord+1
    lsr a
    lsr a
    rep #$20
    .a16
    and #$003C
    sec
    sbc #$0020
    clc
    adc z:@argPosY
    sta a:FxSprite::posY,x
    sep #$20
    .a8
    lda z:@frameWord+1
    asl a
    asl a
    rep #$20
    .a16
    and #$003C
    sec
    sbc #$0020
    clc
    adc z:@argPosX
    sta a:FxSprite::posX,x
    sep #$20
    .a8
    jsr Fx_DrawSprite
    bra @nextFrame
@hide:
    jsr Fx_HideSprite
@nextFrame:
    plx
    inx
    inx
    plb
    pla
    pla
    plp
    pld
    rts

; Gets the effect position of actor slot A: posX = screenX, posY = screenY - height - 8.
; In: A low byte = actor slot, X = FxPosition record. Out: Y = the record, X = slot * $200.
Fx_GetActorPosition:
@height = $01                           ; Actor::height of the slot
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
    rep #$20
    .a16
    and #$00FF
    asl a
    xba
    txy
    tax
    lda f:actors+Actor::height,x
    and #$00FF
    sta z:@height
    lda f:actors+Actor::screenX,x
    sta a:FxPosition::posX,y
    lda f:actors+Actor::screenY,x
    sec
    sbc z:@height
    sec
    sbc #$0008
    sta a:FxPosition::posY,y
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Allocates a list of sprites and stores their addresses as words at X.
; In: A low = count, A high = palette, X = list. Out: X = the end of the list.
Fx_AllocSpriteList:
@spritesLeft = $01                      ; A low byte at entry
@palette = $02                          ; A high byte at entry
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
    sta z:@spritesLeft
    xba
    sta z:@palette
@loop:
    phx
    lda #$0F
    jsl Fx_AllocSpriteFar
    lda z:@palette
    sta a:FxSprite::palette,x
    rep #$20
    .a16
    txa
    plx
    sta a:$0000,x
    sep #$20
    .a8
    inx
    inx
    dec z:@spritesLeft
    bne @loop
    pla
    pla
    plp
    pld
    rts

; Frees a list of sprites (Fx_FreeSpriteFar). In: A low byte = count, X = list of sprite words.
Fx_FreeSpriteList:
@spritesLeft = $01                      ; A low byte at entry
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
    sta z:@spritesLeft
    txy
@loop:
    phy
    ldx a:$0000,y
    jsl Fx_FreeSpriteFar
    ply
    iny
    iny
    dec z:@spritesLeft
    bne @loop
    pla
    plp
    pld
    rts

; Out: A = the 256-step heading of the actor's facing: facing 0 -> $C0 (-y), 1 -> $40 (+y), 2 -> $00 (+x),
; other -> $80 (-x). Fx_BeginSpellEffect offsets the effect origin $14 pixels that way. In: Y = actor.
Fx_FacingToHeading:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:Actor::facing,y
    beq @facing0
    cmp #FACING_DOWN
    beq @facing1
    cmp #FACING_RIGHT
    beq @facing2
    lda #$80
    bra @return
@facing0:
    lda #$C0
    bra @return
@facing1:
    lda #$40
    bra @return
@facing2:
    lda #$00
@return:
    plp
    pld
    rts

; Allocates $380 bytes at fxVramSave and queues read-back of the 6 VRAM blocks of
; Fx_VramSaveBlocks into it (Fx_QueueVramBlocks).
Fx_SaveVramBlocks:
    phd
    php
    rep #$20
    .a16
    .i16
    ldx #$0380
    jsr Fx_Alloc
    stx a:.loword(fxVramSave)
    ldy #.loword(Fx_VramSaveBlocks)
    lda #$0006
    jsr Fx_QueueVramBlocks
    plp
    pld
    rts

; Queues the 6 VRAM blocks of Fx_VramRestoreBlocks back from fxVramSave (the buffer is not freed here).
Fx_RestoreVramBlocks:
    phd
    php
    rep #$20
    .a16
    ldx a:.loword(fxVramSave)
    .i16
    ldy #.loword(Fx_VramRestoreBlocks)
    lda #$0006
    jsr Fx_QueueVramBlocks
    plp
    pld
    rts

; Begins a spell effect: sets up heap ($238 engine bytes), register writes, palette pool,
; DMA queue (first job: colours 0-11 from bgPaletteShadow to CGRAM), NMI handler and VRAM save,
; then allocates a zeroed FxSpellEffect: flags = mapHeaderBit8 bit 3, kind 0-6 from
; spellId $0C/$0D/$24/$25/$10/$1F/$28, heading, up to 3 targets, position = caster's
; screen position moved $14 pixels along the heading, caster. In: X = caster.
; Out: X = effect, or X = 0 for any other spell (the effect is freed again).
Fx_BeginSpellEffect:
    phd
    php
    rep #$20
    .a16
    phx
    lda #$8438
    sec
    sbc #$8200
    tax
    jsr Fx_InitHeap
    jsr Fx_InitRegisterWrites
    jsr Fx_InitPalettePool
    jsr Fx_InitDmaQueue
    lda #FX_DMA_CGRAM
    jsr Fx_AllocDmaDescriptor
    stz a:FxDma::source+2,x
    stz a:FxDma::dest,x
    rep #$20
    lda #.loword(bgPaletteShadow)
    sta a:FxDma::source,x
    lda #$0018
    sta a:FxDma::size,x
    jsr Fx_SubmitDmaDescriptor
    jsr Fx_InstallNmiHandler
    jsr Fx_SaveVramBlocks
    sep #$20
    .a8
    .i16
    ldx #$002E
    lda #$00
    jsr Fx_AllocFilled
    lda f:mapHeaderBit8
    and #$08
    sta a:FxSpellEffect::flags,x
    ply
    lda a:Actor::spellId,y
    cmp #$0C
    beq @kind0
    cmp #$0D
    beq @kind1
    cmp #$24
    beq @kind2
    cmp #$25
    beq @kind3
    cmp #$10
    beq @kind4
    cmp #$1F
    beq @kind5
    cmp #$28
    beq @kind6
    jsr Fx_Free
    ldx #$0000
    bra @return
@kind0:
    lda #$00
    bra @setKind
@kind1:
    lda #$01
    bra @setKind
@kind2:
    lda #$02
    bra @setKind
@kind3:
    lda #$03
    bra @setKind
@kind4:
    lda #$04
    bra @setKind
@kind5:
    lda #$05
    bra @setKind
@kind6:
    lda #$06
    bra @setKind
@setKind:
    sta a:FxSpellEffect::kind,x
    jsr Fx_FacingToHeading
    sta a:FxSpellEffect::heading,x
    lda a:Actor::spellTargets,y
    dec a
    sta a:FxSpellEffect::slots,x
    inc a:FxSpellEffect::targetCount,x
    lda a:Actor::spellTargets+1,y
    beq @setPosition
    dec a
    sta a:FxSpellEffect::slots+8,x
    inc a:FxSpellEffect::targetCount,x
    lda a:Actor::spellTargets+2,y
    beq @setPosition
    dec a
    sta a:FxSpellEffect::slots+16,x
    inc a:FxSpellEffect::targetCount,x
@setPosition:
    rep #$20
    .a16
    lda a:Actor::screenX,y
    sta a:FxSpellEffect::posX,x
    lda a:Actor::screenY,y
    sta a:FxSpellEffect::posY,x
    tya
    sta a:FxSpellEffect::caster,x
    ldy #$0014
    lda a:FxSpellEffect::heading,x
    bit #$0080
    beq @testVertical
    ldy #$FFEC
@testVertical:
    bit #$0040
    beq @offsetX
    tya
    clc
    adc a:FxSpellEffect::posY,x
    sta a:FxSpellEffect::posY,x
    bra @return
@offsetX:
    tya
    clc
    adc a:FxSpellEffect::posX,x
    sta a:FxSpellEffect::posX,x
@return:
    plp
    pld
    rts

; Ends one round of a spell effect: calls the end handler of each of the 4 slots
; (X = slot arg, Y = effect) and clears them. While repeat is non-zero X is returned
; unchanged for another round; otherwise frees the effect, restores the VRAM blocks and
; the NMI vector and returns X = 0. In: X = effect or 0 (0 only restores).
Fx_EndSpellEffectRound:
@slotsLeft = $01
@spellEffect = $03                      ; X at entry
@effectSlot = $05
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    .i16
    cpx #$0000
    beq @finish
    stx z:@spellEffect
    lda #$0004
    sta z:@slotsLeft
    clc
    txa
    adc #$0000
    tax
@nextSlot:
    stx z:@effectSlot
    lda a:FxEffectSlot::endHandler,x
    beq @clearSlot
    pea .loword(@clearSlot-1)
    txy
    ldx a:FxEffectSlot::arg,y
    ldy z:@spellEffect
    dec a
    pha
    rts
@clearSlot:
    ldx z:@effectSlot
    stz a:FxEffectSlot::stepHandler,x
    stz a:FxEffectSlot::arg,x
    stz a:FxEffectSlot::endHandler,x
    clc
    txa
    adc #$0008
    tax
    dec z:@slotsLeft
    bne @nextSlot
    ldx z:@spellEffect
    lda a:FxSpellEffect::repeat,x
    bne @return
    ldx z:@spellEffect
    jsr Fx_Free
    jsr Fx_WaitFrame
@finish:
    jsr Fx_RestoreVramBlocks
    jsr Fx_WaitFrame
    jsr Fx_RestoreNmiHandler
    ldx #$0000
@return:
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Spell kind handlers (kind 0-6), JSL thunks into the effect code (D3/DC; kinds 1 and 5 into bank C1).
Fx_SpellKindHandlers:
    .addr .loword(Fx_StartFireballThunk)
    .addr .loword(Fx_StartTargetBurstsThunk)
    .addr .loword(Fx_StartEvilGateThunk)
    .addr .loword(Fx_StartDarkForceThunk)
    .addr .loword(Fx_StartFireBouquetThunk)
    .addr .loword(Fx_StartTargetBurstsThunk)
    .addr .loword(Fx_StartLucentBeamThunk)

; Runs the visual effect of a spell (Fx_RunSpellEffectFar). Each round calls the kind
; handler (Y = effect), then steps the 4 slots' step handlers (X = arg, Y = slot) once per
; frame until none returns $FF or frameLimit frames have passed (0 = 65536), then
; Fx_EndSpellEffectRound. In: X = caster (any actor address; reduced to its record).
Fx_RunSpellEffect:
@framesLeft = $01                       ; from frameLimit (0 = 65536)
@spellEffect = $03
@effectSlot = $05
@slotsLeft = $07
@allFinished = $09                      ; low byte $FF until a step handler returns $FF
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000A
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    txa
    and #$1E00
    clc
    adc #$E000
    tax
    jsr Fx_BeginSpellEffect
    .i16
    cpx #$0000
    beq @checkRepeat
    stx z:@spellEffect
@nextRound:
    jsr Fx_WaitFrame
    ldx z:@spellEffect
    lda a:FxSpellEffect::kind,x
    and #$00FF
    asl a
    txy
    tax
    jsr (.loword(Fx_SpellKindHandlers),x)
    ldx z:@spellEffect
    lda a:FxSpellEffect::frameLimit,x
    sta z:@framesLeft
    jsr Fx_WaitFrame
@frameLoop:
    ldx z:@spellEffect
    lda #$00FF
    sta z:@allFinished
    lda #$0004
    sta z:@slotsLeft
    txa
    clc
    adc #$0000
@nextSlot:
    sta z:@effectSlot
    tay
    lda a:FxEffectSlot::stepHandler,y
    beq @slotDone
    pea .loword(@slotDone-1)
    ldx a:FxEffectSlot::arg,y
    dec a
    pha
    rts
@slotDone:
    eor #$00FF
    and z:@allFinished
    sta z:@allFinished
    lda z:@effectSlot
    clc
    adc #$0008
    dec z:@slotsLeft
    bne @nextSlot
    jsr Fx_WaitFrame
    lda z:@allFinished
    and #$00FF
    bne @endRound
    dec z:@framesLeft
    bne @frameLoop
@endRound:
    ldx z:@spellEffect
@checkRepeat:
    jsr Fx_EndSpellEffectRound
    cpx #$0000
    bne @nextRound
    plb
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts
