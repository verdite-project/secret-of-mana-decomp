; engine/engine_c2a000.s
; C2:A000-C2:AFE3  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Tileset_Load, Actor_ClearMotionState, Object_FindFreeOrOffscreenSlot, Object_CloneActor
.export Sprite_StepPieceMorph, Sprite_StartPieceMorph, Map_ApplyScrollPresetFar
.export Globe_UploadMarkerOam, FlatMap_UploadMarkerOam, WorldMap_PlayMusic
.export Field_SelectNextCharacter, Field_ResetState, Map_ApplyDisplaySettingsFar, Map_SetHeaderByte4
.export Palette_RestoreSprites, Palette_SaveSprites, Sprite_AddMirroredPieces, Actor_BuildSwingArc
.export Actor_StepSwingArcFar, WorldMap_InitHdma, Map_InitMarkerSprites, AnimScript_LoadSpeedTable
.export WorldMap_BuildHorizonHdma, Party_ClearBarrelStatusFar

; Loads the tileset of the current map: Tileset_UnpackMetatiles into 7F:C000 / 7F:C800,
; then Tileset_ExpandProperties (DB = $7F).
Tileset_Load:
    sep #$30
    .a8
    .i8
    phb
    lda #$7F
    pha
    plb
    lda z:mapHeaderArg
    and #$3F
    xba
    and #$00
    rep #$30
    .a16
    .i16
    sta z:ram_7E0010
    lsr a
    adc z:ram_7E0010
    sta z:ram_7E0010
    tax
    clc
    adc #$00C0
    sta z:ram_7E0012
    lda #$B800
    sta z:ram_7E0014
    bit z:mapHeaderByte1
    bvc @loc_C2A029
    ldx z:ram_7E0012
@loc_C2A029:
    jsr Tileset_ExpandProperties
    lda #$BC00
    sta z:ram_7E0014
    ldx z:ram_7E0012
    bit z:mapHeaderByte1
    bmi @loc_C2A039
    ldx z:ram_7E0010
@loc_C2A039:
    jsr Tileset_ExpandProperties
    jsr Tileset_UnpackMetatiles
    sep #$30
    .a8
    .i8
    plb
    rtl

; Expands the tile property bytes into the 4-byte tables at 7F:B800 / 7F:BC00.
Tileset_ExpandProperties:
    .i16
    ldy #$0000
@loc_C2A046:
    lda f:Tilesets_PropertiesAndData+1024,x
    .a16
    and #$00FF
    inx
    asl a
    asl a
    phx
    tax
    lda f:Tilesets_PropertiesAndData,x
    sta (ram_7E0014),y
    iny
    iny
    lda f:Tilesets_PropertiesAndData+2,x
    sta (ram_7E0014),y
    iny
    iny
    plx
    cpy #$0300
    bcc @loc_C2A046
    rts

; Unpacks a metatile stream (3-byte pointer from CB:4000) with the 2-bit code loop;
; $1C = tileset number (header byte 2); bits 6 / 7 of $1B (header byte 1) choose the destination layer.
Tileset_UnpackMetatiles:
    sep #$30
    .a8
    .i8
    lda z:ram_7E001C
    and #$3F
    sta z:tilesetCodeBits
    asl a
    clc
    adc z:tilesetCodeBits
    tax
    rep #$20
    .a16
    lda f:Tilesets_PropertiesAndData+16384,x
    sta z:tilesetStreamPtr
    lda f:Tilesets_PropertiesAndData+16386,x
    ora #$00C0
    sta z:tilesetStreamPtr+2
    lda #$C000
    sta z:tilesetDestFirst
    lda #$C800
    sta z:tilesetDestSecond
    lda #$0300
    sta z:tilesetWordsBeforeSplit
    stz z:tilesetPrevWord
    sep #$20
    .a8
    ldy #$00
    lda [tilesetStreamPtr],y
    sta z:tilesetCodeBits
    ldx #$04
@loc_C2A0A2:
    sep #$20
    asl z:tilesetCodeBits
    rol a
    asl z:tilesetCodeBits
    rol a
    dex
    bne @loc_C2A0BF
    ldx #$04
    inc z:tilesetStreamPtr
    bne @loc_C2A0B9
    inc z:tilesetStreamPtr+1
    bne @loc_C2A0B9
    inc z:tilesetStreamPtr+2
@loc_C2A0B9:
    pha
    lda [tilesetStreamPtr],y
    sta z:tilesetCodeBits
    pla
@loc_C2A0BF:
    and #$03
    beq @loc_C2A0D1
    cmp #$03
    beq @loc_C2A11B
    cmp #$01
    bne @loc_C2A0CF
    inc z:tilesetPrevWord
    bra @loc_C2A0D1
@loc_C2A0CF:
    dec z:tilesetPrevWord
@loc_C2A0D1:
    rep #$20
    .a16
    lda z:tilesetPrevWord
    bit z:ram_7E001B
    bpl @loc_C2A0FF
    bvc @loc_C2A0F3
    dec z:tilesetWordsBeforeSplit
    bpl @loc_C2A0A2
@loc_C2A0DF:
    sta (tilesetDestFirst),y
    inc z:tilesetDestFirst
    inc z:tilesetDestFirst
@loc_C2A0E5:
    sta (tilesetDestSecond),y
    lda z:tilesetDestSecond
    inc a
    inc a
    sta z:tilesetDestSecond
    cmp #$CE00
    bcc @loc_C2A0A2
    rts
@loc_C2A0F3:
    dec z:tilesetWordsBeforeSplit
    bmi @loc_C2A0E5
    sta (tilesetDestFirst),y
    inc z:tilesetDestFirst
    inc z:tilesetDestFirst
    bra @loc_C2A0A2
@loc_C2A0FF:
    bvc @loc_C2A0DF
    dec z:tilesetWordsBeforeSplit
    bmi @loc_C2A10D
    sta (tilesetDestSecond),y
    inc z:tilesetDestSecond
    inc z:tilesetDestSecond
    bra @loc_C2A0A2
@loc_C2A10D:
    sta (tilesetDestFirst),y
    lda z:tilesetDestFirst
    inc a
    inc a
    sta z:tilesetDestFirst
    cmp #$C600
    bcc @loc_C2A0A2
    rts
@loc_C2A11B:
    asl z:tilesetCodeBits
    rol a
    asl z:tilesetCodeBits
    rol a
    dex
    bne @loc_C2A136
    ldx #$04
    inc z:tilesetStreamPtr
    bne @loc_C2A130
    inc z:tilesetStreamPtr+1
    bne @loc_C2A130
    inc z:tilesetStreamPtr+2
@loc_C2A130:
    pha
    lda [tilesetStreamPtr],y
    sta z:tilesetCodeBits
    pla
@loc_C2A136:
    .a8
    and #$03
    cmp #$02
    bcs @loc_C2A147
    sta z:ram_7E0001
    jsr Tileset_ReadDelta
    jsr Tileset_AddDelta
    jmp @loc_C2A0D1
@loc_C2A147:
    bne @loc_C2A155
    jsr Tileset_ReadAttributeBits
    jsr Tileset_ReadDelta
    jsr Tileset_AddDeltaWithAttributes
    jmp @loc_C2A0D1
@loc_C2A155:
    jsr Tileset_ReadRawWord
    jmp @loc_C2A0D1

; Adds a signed 6-bit delta (sign in $01) to the previous metatile word.
Tileset_AddDelta:
    sep #$30
    .a8
    .i8
    lsr z:ram_7E0001
    bcs @loc_C2A16B
    clc
    adc z:tilesetPrevWord
    sta z:tilesetPrevWord
    bcc @loc_C2A16A
    inc z:tilesetPrevWord+1
@loc_C2A16A:
    rts
@loc_C2A16B:
    eor #$3F
    inc a
    sta z:ram_7E0001
    lda z:tilesetPrevWord
    sec
    sbc z:ram_7E0001
    sta z:tilesetPrevWord
    bcs @loc_C2A17B
    dec z:tilesetPrevWord+1
@loc_C2A17B:
    rts

; Same after Tileset_ReadAttributeBits changed the attribute bits.
Tileset_AddDeltaWithAttributes:
    sep #$30
    .a8
    .i8
    cmp #$20
    bcs @loc_C2A18C
    clc
    adc z:tilesetPrevWord
    sta z:tilesetPrevWord
    bcc @loc_C2A18B
    inc z:tilesetPrevWord+1
@loc_C2A18B:
    rts
@loc_C2A18C:
    eor #$3F
    inc a
    sta z:ram_7E0001
    lda z:tilesetPrevWord
    sec
    sbc z:ram_7E0001
    sta z:tilesetPrevWord
    bcs @loc_C2A19C
    dec z:tilesetPrevWord+1
@loc_C2A19C:
    rts

; Reads a raw 16-bit metatile word from the bit stream.
Tileset_ReadRawWord:
    lda z:tilesetCodeBits
    sta z:ram_7E0002
    rep #$20
    .a16
    iny
    lda [tilesetStreamPtr],y
    xba
    sta z:tilesetCodeBits
    dey
    lda z:tilesetStreamPtr
    clc
    adc #$0002
    sta z:tilesetStreamPtr
    bcc @loc_C2A1B6
    inc z:tilesetStreamPtr+2
@loc_C2A1B6:
    lda z:ram_7E0001
    sta z:tilesetPrevWord
    .i8
    cpx #$04
    bne @loc_C2A1BF
    rts
@loc_C2A1BF:
    cpx #$03
    bne @loc_C2A1DE
    sep #$20
    .a8
    xba
    lsr a
    lsr a
    xba
    rep #$20
    .a16
    asl a
    asl a
    sta z:tilesetPrevWord
    sep #$20
    .a8
    asl z:tilesetCodeBits
    rol a
    asl z:tilesetCodeBits
    rol a
    and #$03
    ora z:tilesetPrevWord
    sta z:tilesetPrevWord
    rts
@loc_C2A1DE:
    cpx #$02
    bne @loc_C2A204
    sep #$20
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    xba
    rep #$20
    .a16
    asl a
    asl a
    asl a
    asl a
    sta z:tilesetPrevWord
    sep #$20
    .a8
    lda z:tilesetCodeBits
    asl a
    rol a
    rol a
    rol a
    sta z:tilesetCodeBits
    rol a
    and #$0F
    ora z:tilesetPrevWord
    sta z:tilesetPrevWord
    rts
@loc_C2A204:
    sep #$20
    xba
    asl a
    rol a
    rol a
    xba
    rep #$20
    .a16
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta z:tilesetPrevWord
    sep #$20
    .a8
    lda z:tilesetCodeBits
    lsr a
    ror a
    pha
    ror a
    sta z:tilesetCodeBits
    pla
    and #$3F
    ora z:tilesetPrevWord
    sta z:tilesetPrevWord
    rts

; Reads a 6-bit delta from the bit stream.
Tileset_ReadDelta:
    .i8
    cpx #$03
    bcc @loc_C2A24C
    lda z:tilesetCodeBits
    pha
    lsr a
    ror a
    ror a
    sta z:tilesetCodeBits
    dex
    dex
    dex
    bne @loc_C2A248
    ldx #$04
    inc z:tilesetStreamPtr
    bne @loc_C2A244
    inc z:tilesetStreamPtr+1
    bne @loc_C2A244
    inc z:tilesetStreamPtr+2
@loc_C2A244:
    lda [tilesetStreamPtr],y
    sta z:tilesetCodeBits
@loc_C2A248:
    pla
    lsr a
    lsr a
    rts
@loc_C2A24C:
    lda z:tilesetCodeBits
    lsr a
    lsr a
    .a8
    and #$3C
    cpx #$02
    beq @loc_C2A258
    and #$30
@loc_C2A258:
    sta z:ram_7E0002
    inc z:tilesetStreamPtr
    bne @loc_C2A264
    inc z:tilesetStreamPtr+1
    bne @loc_C2A264
    inc z:tilesetStreamPtr+2
@loc_C2A264:
    lda [tilesetStreamPtr],y
    asl a
    rol a
    sta z:tilesetCodeBits
    rol a
    cpx #$02
    bne @loc_C2A275
    and #$03
    ldx #$03
    bra @loc_C2A27F
@loc_C2A275:
    asl z:tilesetCodeBits
    rol a
    asl z:tilesetCodeBits
    rol a
    and #$0F
    ldx #$02
@loc_C2A27F:
    ora z:ram_7E0002
    rts

; Reads new attribute bits (flip / priority / palette) from the bit stream.
Tileset_ReadAttributeBits:
    .i8
    cpx #$02
    bcc @loc_C2A2C6
    lda z:tilesetCodeBits
    asl a
    rol a
    rol a
    rol a
    sta z:tilesetCodeBits
    rol a
    pha
    dex
    dex
    bne @loc_C2A2A4
    ldx #$04
    inc z:tilesetStreamPtr
    bne @loc_C2A2A0
    inc z:tilesetStreamPtr+1
    bne @loc_C2A2A0
    inc z:tilesetStreamPtr+2
@loc_C2A2A0:
    lda [tilesetStreamPtr],y
    sta z:tilesetCodeBits
@loc_C2A2A4:
    pla
@loc_C2A2A5:
    .a8
    and #$0F
    asl a
    asl a
    cmp #$20
    bcs @loc_C2A2B8
    sta z:ram_7E0001
    lda z:tilesetPrevWord+1
    and #$E3
    ora z:ram_7E0001
    sta z:tilesetPrevWord+1
    rts
@loc_C2A2B8:
    asl a
    asl a
    asl a
    sta z:ram_7E0001
    lda z:tilesetPrevWord+1
    and #$1F
    ora z:ram_7E0001
    sta z:tilesetPrevWord+1
    rts
@loc_C2A2C6:
    lda z:tilesetCodeBits
    asl a
    rol a
    rol a
    asl a
    asl a
    sta z:ram_7E0001
    inc z:tilesetStreamPtr
    bne @loc_C2A2D9
    inc z:tilesetStreamPtr+1
    bne @loc_C2A2D9
    inc z:tilesetStreamPtr+2
@loc_C2A2D9:
    lda [tilesetStreamPtr],y
    asl a
    rol a
    sta z:tilesetCodeBits
    rol a
    and #$03
    ldx #$03
    ora z:ram_7E0001
    bra @loc_C2A2A5

; Clears an actor's motion, animation and display state (Party_InitCharacter); animKey =
; $FF so the next frame looks its script up. In: X = actor. RTL.
Actor_ClearMotionState:
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
    sta a:.loword(actors+Actor::moveTimer),x
    sta a:.loword(actors+Actor::facing),x
    sta a:.loword(actors+Actor::animDelay),x
    sta a:.loword(actors+20),x
    sta a:.loword(actors+Actor::animScriptPos),x
    sta a:.loword(actors+Actor::animScriptStart),x
    sta a:.loword(actors+Actor::chargeGauge),x
    sta a:.loword(actors+Actor::actionKind),x
    sta a:.loword(actors+30),x
    sta a:.loword(actors+Actor::screenX),x
    sta a:.loword(actors+Actor::screenY),x
    sta a:.loword(actors+Actor::controllerMask),x
    sta a:.loword(actors+46),x
    sta a:.loword(actors+Actor::animKey),x
    sta a:.loword(actors+54),x
    sta a:.loword(actors+56),x
    sta a:.loword(actors+Actor::animStep),x
    sta a:.loword(actors+Actor::scriptedActionPending),x
    sta a:.loword(actors+Actor::entityFlags),x
    sta a:.loword(actors+70),x
    sta a:.loword(actors+72),x
    sta a:.loword(actors+Actor::returnTileFlag),x
    sta a:.loword(actors+Actor::groundTile),x
    sta a:.loword(actors+78),x
    sta a:.loword(actors+80),x
    sta a:.loword(actors+82),x
    sta a:.loword(actors+84),x
    sta a:.loword(actors+86),x
    sta a:.loword(actors+88),x
    sta a:.loword(actors+Actor::effectState),x
    sta a:.loword(actors+Actor::framePieceCount),x
    sta a:.loword(actors+Actor::colorCycle),x
    sta a:.loword(actors+Actor::colorCycle2),x
    sta a:.loword(actors+Actor::pendingSpellHit),x
    lda #$00FF
    sta a:.loword(actors+Actor::animKey),x
    rtl

; Finds an object slot for a cloned object (only when mapEntityMode bit 7): from slot 5
; down to 3, a free slot or one more than 32 pixels off screen, not X itself.
; Out: carry set = found, Y = slot. RTL.
Object_FindFreeOrOffscreenSlot:
    clc
    bit z:mapEntityMode
    bpl @loc_C2A39C
    .i16
    ldy #$0A00
@loc_C2A368:
    lda a:.loword(actors+Actor::slotState),y
    beq @loc_C2A39D
    rep #$20
    .a16
    stx z:ram_7E0000
    cpy z:ram_7E0000
    beq @loc_C2A38F
    lda a:.loword(actors+Actor::screenX),y
    cmp #$0120
    bcc @loc_C2A382
    cmp #$FFE0
    bcc @loc_C2A39D
@loc_C2A382:
    lda a:.loword(actors+Actor::screenY),y
    cmp #$0100
    bcc @loc_C2A38F
    cmp #$FFE0
    bcc @loc_C2A39D
@loc_C2A38F:
    tya
    sec
    sbc #$0200
    tay
    sep #$20
    .a8
    cpy #$0600
    bcs @loc_C2A368
@loc_C2A39C:
    rtl
@loc_C2A39D:
    sec
    rtl

; Copies actor X to slot Y with MVN except +$6C-$6F and +$86-$8B; keeps Y's palette bits
; of oamAttr and resets its animation, effect and action state. RTL.
Object_CloneActor:
    rep #$20
    .a16
    phx
    phy
    txa
    ora #$E000
    tax
    tya
    ora #$E000
    tay
    lda #$006B
    mvn $7E0000,$7E0000
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    lda #$0015
    mvn $7E0000,$7E0000
    tya
    clc
    adc #$0006
    tay
    txa
    clc
    adc #$0006
    tax
    lda #$0173
    mvn $7E0000,$7E0000
    ply
    plx
    sep #$20
    .a8
    lda a:.loword(actors+Actor::oamAttr),x
    and #$F0
    sta z:ram_7E0000
    lda a:.loword(actors+Actor::oamAttr),y
    and #$0F
    ora z:ram_7E0000
    sta a:.loword(actors+Actor::oamAttr),y
    lda #$FF
    sta a:.loword(actors+Actor::animKey),y
    tyx
    stz a:.loword(actors+Actor::colorCycle2),x
    stz a:.loword(actors+Actor::colorCycle),x
    stz a:.loword(actors+Actor::framePieceCount),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    stz a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::moveTimer),x
    stz a:.loword(actors+100),x
    stz a:.loword(actors+98),x
    rtl

; Steps a piece morph: moves every sprite piece toward its target position.
Sprite_StepPieceMorph:
    rep #$20
    .a16
    phx
    txa
    lsr a
    tay
    lda a:.loword(spritePieceBuffers+96),y
    sta z:morphPiecesLeft
    sep #$20
    .a8
    lda z:morphPiecesLeft
    bne @loc_C2A41A
    plx
    rtl
@loc_C2A41A:
    lda a:.loword(spritePieceBuffers),y
    clc
    adc a:.loword(actors+Actor::effectPieces),x
    sta a:.loword(actors+Actor::effectPieces),x
    lda a:.loword(spritePieceBuffers+1),y
    clc
    adc a:.loword(actors+Actor::effectPieces+1),x
    sta a:.loword(actors+Actor::effectPieces+1),x
    lda a:.loword(spritePieceBuffers+2),y
    clc
    adc a:.loword(spritePieceBuffers+50),y
    cmp z:morphStepModulus
    bcc @loc_C2A44D
    sbc z:morphStepModulus
    sta a:.loword(spritePieceBuffers+2),y
    lda a:.loword(spritePieceBuffers+48),y
    bmi @loc_C2A448
    inc a:.loword(actors+Actor::effectPieces),x
    bra @loc_C2A450
@loc_C2A448:
    dec a:.loword(actors+Actor::effectPieces),x
    bra @loc_C2A450
@loc_C2A44D:
    sta a:.loword(spritePieceBuffers+2),y
@loc_C2A450:
    lda a:.loword(spritePieceBuffers+3),y
    clc
    adc a:.loword(spritePieceBuffers+51),y
    cmp z:morphStepModulus
    bcc @loc_C2A46F
    sbc z:morphStepModulus
    sta a:.loword(spritePieceBuffers+3),y
    lda a:.loword(spritePieceBuffers+49),y
    bmi @loc_C2A46A
    inc a:.loword(actors+Actor::effectPieces+1),x
    bra @loc_C2A472
@loc_C2A46A:
    dec a:.loword(actors+Actor::effectPieces+1),x
    bra @loc_C2A472
@loc_C2A46F:
    sta a:.loword(spritePieceBuffers+3),y
@loc_C2A472:
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    dec z:morphPiecesLeft
    bne @loc_C2A41A
    plx
    rtl

; Starts a piece morph (C1:9233, Actor_BuildWeaponPieces).
Sprite_StartPieceMorph:
    ldx z:spriteActor
    lda a:.loword(actors+272),x
    .a8
    cmp #$05
    bcs @loc_C2A48F
    jsr Sprite_SetupPieceMorph
    ldx z:spriteActor
    rtl
@loc_C2A48F:
    stz a:.loword(actors+Actor::animDelay),x
    lda #$40
    sta a:.loword(actors+276),x
    lda a:.loword(actors+Actor::effectPieceCount),x
    sec
    sbc #$04
    bpl @loc_C2A4A1
    lda #$00
@loc_C2A4A1:
    sta a:.loword(actors+278),x
    rtl

; Sets up the start and target pieces and the per-piece steps of a morph.
Sprite_SetupPieceMorph:
    rep #$20
    .a16
    lda #$00D1
    sta z:morphScriptPtr+2
    lda a:.loword(actors+Actor::effectScriptPtr),x
    sta z:morphScriptPtr
@loc_C2A4B1:
    sep #$20
    .a8
    lda [morphScriptPtr]
    bpl @loc_C2A4BC
    jsr AnimScript_SkipCommand
    bra @loc_C2A4B1
@loc_C2A4BC:
    rep #$20
    .a16
    lda [morphScriptPtr]
    sep #$20
    .a8
    asl a
    sta z:morphFrameByte
    xba
    rep #$20
    .a16
    and #$00FF
    asl a
    adc a:.loword(actors+Actor::weaponPieceTable),x
    sta z:spriteFramePtr
    lda [spriteFramePtr]
    sta z:spriteFramePtr
    sep #$20
    .a8
    stz z:morphOffsetSigns
    lda [spriteFramePtr]
    sta z:morphListHeader
    asl a
    asl a
    sta z:morphListFlags
    lda z:morphListHeader
    and #$0F
    sta z:morphTargetCount
    bne @loc_C2A4EA
    rts
@loc_C2A4EA:
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    tax
    inc z:spriteFramePtr
@loc_C2A4F4:
    lda [spriteFramePtr]
    bit #$0080
    bne @loc_C2A502
    inc z:spriteFramePtr
    dex
    bne @loc_C2A4F4
    beq @loc_C2A523
@loc_C2A502:
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    bit #$0040
    beq @loc_C2A517
    and #$003F
    tay
@loc_C2A50F:
    dex
    beq @loc_C2A523
    dey
    bmi @loc_C2A4F4
    bra @loc_C2A50F
@loc_C2A517:
    and #$003F
    tay
@loc_C2A51B:
    dex
    beq @loc_C2A523
    dey
    bpl @loc_C2A51B
    bmi @loc_C2A4F4
@loc_C2A523:
    rep #$30
    .i16
    ldx z:spriteActor
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$000F
    pha
    lda z:morphTargetCount
    and #$000F
    tay
    sta z:ram_7E0006
    lda z:morphFrameByte
    and #$00C0
    sta z:morphFlipFlags
    txa
    lsr a
    tax
    pla
    sep #$20
    .a8
    cmp z:morphTargetCount
    beq @loc_C2A552
    bcc @loc_C2A552
    sbc z:morphTargetCount
@loc_C2A54B:
    inx
    inx
    inx
    inx
    dec a
    bne @loc_C2A54B
@loc_C2A552:
    rep #$20
    .a16
    lda [spriteFramePtr]
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    sep #$20
    .a8
    xba
    asl a
    ror z:morphOffsetSigns
    xba
    asl a
    ror z:morphOffsetSigns
    cmp #$80
    bcc @loc_C2A574
    bit z:morphListFlags
    bvs @loc_C2A56D
    ror a
@loc_C2A56D:
    clc
    bit z:morphFlipFlags
    bmi @loc_C2A57E
    bpl @loc_C2A583
@loc_C2A574:
    bit z:morphListFlags
    bvs @loc_C2A579
    lsr a
@loc_C2A579:
    clc
    bit z:morphFlipFlags
    bpl @loc_C2A583
@loc_C2A57E:
    clc
    adc #$0F
    eor #$FF
@loc_C2A583:
    xba
    bpl @loc_C2A593
    bit z:morphListFlags
    bvs @loc_C2A58C
    sec
    ror a
@loc_C2A58C:
    clc
    bit z:morphFlipFlags
    bvs @loc_C2A59D
    bvc @loc_C2A5A2
@loc_C2A593:
    bit z:morphListFlags
    bvs @loc_C2A598
    lsr a
@loc_C2A598:
    clc
    bit z:morphFlipFlags
    bvc @loc_C2A5A2
@loc_C2A59D:
    clc
    adc #$0F
    eor #$FF
@loc_C2A5A2:
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers),x
    inx
    inx
    inx
    inx
    dey
    bne @loc_C2A552
    ldx z:spriteActor
    txa
    lsr a
    tay
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$0F
    cmp z:morphTargetCount
    beq @loc_C2A5C2
    bcs @loc_C2A5C2
    sta z:morphTargetCount
@loc_C2A5C2:
    sta a:.loword(spritePieceBuffers+96),y
    lda a:.loword(actors+Actor::animDelay),x
    sta z:ram_7E0000
    asl a
    asl a
    adc z:ram_7E0000
    adc #$05
    sta z:morphStepDivisor
    sta a:.loword(spritePieceBuffers+97),y
    lda #$80
    sta a:.loword(actors+276),x
    lda a:.loword(spritePieceBuffers+96),y
    cmp z:morphTargetCount
    beq @loc_C2A603
    bcc @loc_C2A603
    sbc z:morphTargetCount
    sta z:morphExtraPieces
    phx
    phy
@loc_C2A5E9:
    lda a:.loword(actors+Actor::effectPieces),x
    sta a:.loword(spritePieceBuffers),y
    lda a:.loword(actors+Actor::effectPieces+1),x
    sta a:.loword(spritePieceBuffers+1),y
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    dec z:morphExtraPieces
    bne @loc_C2A5E9
    ply
    plx
@loc_C2A603:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::effectPieces),x
    sta z:morphDelta
    lda a:.loword(spritePieceBuffers),y
    jsr Sprite_ComputePieceStep
    rep #$20
    sta a:.loword(spritePieceBuffers),y
    lda z:morphStepFraction
    sta a:.loword(spritePieceBuffers+2),y
    sta a:.loword(spritePieceBuffers+50),y
    lda z:morphDelta
    sta a:.loword(spritePieceBuffers+48),y
    sep #$20
    .a8
    iny
    iny
    iny
    iny
    inx
    inx
    inx
    inx
    dec z:morphTargetCount
    bne @loc_C2A603
    rts

; Computes one piece's step from the start / target distance.
Sprite_ComputePieceStep:
    sep #$20
    .a8
    sec
    sbc z:morphDelta
    sta z:morphDelta
    bpl @loc_C2A63D
    eor #$FF
    inc a
@loc_C2A63D:
    sta f:WRDIVL
    lda #$00
    sta f:WRDIVH
    lda z:morphStepDivisor
    sta f:WRDIVB
    xba
    sec
    sbc z:morphDelta+1
    sta z:morphDelta+1
    bpl @loc_C2A658
    eor #$FF
    inc a
@loc_C2A658:
    pha
    nop
    nop
    lda f:RDDIVL
    sta z:morphStepX
    lda f:RDMPYL
    sta z:morphStepFraction
    pla
    sta f:WRDIVL
    lda #$00
    sta f:WRDIVH
    lda z:morphStepDivisor
    sta f:WRDIVB
    lda z:morphStepX
    bit z:morphDelta
    bpl @loc_C2A681
    eor #$FF
    inc a
@loc_C2A681:
    xba
    nop
    nop
    nop
    nop
    lda f:RDMPYL
    sta z:morphStepFraction+1
    lda f:RDDIVL
    bit z:morphDelta+1
    bpl @loc_C2A697
    eor #$FF
    inc a
@loc_C2A697:
    xba
    rts

; ply (16-bit Y) drops the return address of the AnimScript_SkipCommand call, then sec / rts: the
; caller (Sprite_SetupPieceMorph, C2:A4B7) returns at once with carry set. Runtime: SP moves 01EF -> 01F1.
AnimScript_DropCaller:
    ply
    sec
    rts

; Skips one animation-script command: 1 byte for $80-$AF, 2 for $B0-$EF, 3 for $F0-$F7,
; 4 for $F8-$FE; $FF ends the scan (AnimScript_DropCaller).
AnimScript_SkipCommand:
    .a8
    cmp #$FF
    beq AnimScript_DropCaller
    cmp #$B0
    bcs @loc_C2A6A8
    lda #$01
    bra @loc_C2A6BA
@loc_C2A6A8:
    cmp #$F0
    bcs @loc_C2A6B0
    lda #$02
    bra @loc_C2A6BA
@loc_C2A6B0:
    cmp #$F8
    bcs @loc_C2A6B8
    lda #$03
    bra @loc_C2A6BA
@loc_C2A6B8:
    lda #$04
@loc_C2A6BA:
    rep #$20
    .a16
    and #$0007
    clc
    adc z:ram_7E0000
    sta z:ram_7E0000
    rts

Map_ApplyScrollPresetFar:
    jsr Map_ApplyScrollPreset
    rtl

; Applies the map's scroll preset (scrollPreset): clears layerScrollState, reads the 4-byte
; record C8:0000 + 4 * n and sets the per-layer follow / auto-scroll modes and speeds.
Map_ApplyScrollPreset:
    sep #$30
    .a8
    .i8
    lda #$00
    tax
@loc_C2A6CE:
    sta a:layerScrollState,x
    inx
    cpx #$40
    bcc @loc_C2A6CE
    lda z:scrollPreset
    asl a
    asl a
    tax
    lda f:Map_ScrollPresets,x
    ldy z:layer1Width
    bne @loc_C2A6E5
    and #$F0
@loc_C2A6E5:
    ldy z:layer2Width
    bne @loc_C2A6EB
    and #$0F
@loc_C2A6EB:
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
    beq @loc_C2A739
    lda f:Map_ScrollPresets+3,x
    and #$0F
    beq @loc_C2A723
    jsr Layer_SetWaveFromTable
    bra @loc_C2A739
@loc_C2A723:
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
@loc_C2A739:
    ldy #$20
    lda z:layer2Width
    beq @loc_C2A764
    lda f:Map_ScrollPresets+3,x
    lsr a
    lsr a
    lsr a
    lsr a
    beq @loc_C2A74E
    jsr Layer_SetWaveFromTable
    bra @loc_C2A764
@loc_C2A74E:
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
@loc_C2A764:
    rts

; Sets one layer axis's scroll mode and speed.
Layer_SetScrollMode:
    .a8
    and #$0F
    beq @loc_C2A799
    cmp #$08
    beq @loc_C2A79A
    bcc @loc_C2A776
    pha
    lda #$80
    sta a:layerScrollState+5,y
    pla
@loc_C2A776:
    pha
    lda #$02
    sta a:layerScrollState+2,y
    pla
    and #$07
    dec a
    bne @loc_C2A788
    lda #$55
    sta a:layerScrollState+6,y
    rts
@loc_C2A788:
    dec a
    bne @loc_C2A790
    lda #$80
    sta a:layerScrollState+6,y
@loc_C2A790:
    cmp #$05
    bne @loc_C2A796
    lda #$08
@loc_C2A796:
    sta a:layerScrollState+7,y
@loc_C2A799:
    rts
@loc_C2A79A:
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

; Wave scroll: parameters from the table at C8:0000 + 2 * n.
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

; Stores the wave amplitude / speed in layerScrollState.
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

; Copies the position marker sprites to OAM on the globe screen (Globe_Nmi).
Globe_UploadMarkerOam:
    .a16
    bit #$0010
    beq @loc_C2A817
    lda #$E0FF
    sta a:oamBuffer
    sta a:oamBuffer+4
    sta a:oamBuffer+8
    sta a:oamBuffer+16
    bra @loc_C2A82C
@loc_C2A817:
    lda #$6070
    sta a:oamBuffer
    lda #$6080
    sta a:oamBuffer+4
    lda #$7070
    sta a:oamBuffer+8
    lda #$7080
@loc_C2A82C:
    sta a:oamBuffer+12
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #$0400
    sta a:DMAP7
    .i8
    ldx #$00
    stx a:A1B7
    lda #$0010
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    rtl

; Copies the marker sprites to OAM on the flat map screen.
FlatMap_UploadMarkerOam:
    rep #$20
    .a16
    sep #$10
    .i8
    lda z:$F4
    bit #$0008
    bne @loc_C2A862
    lda #$3FE1
    bra @loc_C2A865
@loc_C2A862:
    lda #$3FE2
@loc_C2A865:
    sta a:oamBuffer+18
    lda z:$F4
    bit #$0010
    beq @loc_C2A87D
    lda #$E0FF
    sta a:oamBuffer
    sta a:oamBuffer+4
    sta a:oamBuffer+8
    bra @loc_C2A8A2
@loc_C2A87D:
    jsr FlatMap_GetMarkerPosition
    sta a:oamBuffer
    sep #$20
    .a8
    pha
    clc
    adc #$10
    rep #$20
    .a16
    sta a:oamBuffer+4
    sep #$20
    .a8
    pla
    xba
    clc
    adc #$10
    xba
    rep #$20
    .a16
    sta a:oamBuffer+8
    sep #$20
    .a8
    clc
    adc #$10
    rep #$20
    .a16
@loc_C2A8A2:
    sta a:oamBuffer+12
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #$0400
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0014
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    rtl

; Marker position on the flat map from the world position.
FlatMap_GetMarkerPosition:
    sep #$20
    .a8
    lda z:$15
    beq @loc_C2A8D0
    lda #$20
@loc_C2A8D0:
    sta z:$02
    bit z:$E3
    bvc @loc_C2A8F7
    rep #$20
    .a16
    lda a:ram_7E0128
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$00
    lda a:ram_7E012A
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    sec
    sbc z:$02
    sbc #$08
    sta a:oamBuffer+17
    lda z:$00
    sta a:oamBuffer+16
@loc_C2A8F7:
    lda z:$09
    lsr a
    lda z:$08
    ror a
    sec
    sbc #$10
    sta z:$00
    lda z:$0B
    lsr a
    lda z:$0A
    ror a
    sec
    sbc #$10
    sbc z:$02
    sta z:$01
    rep #$20
    .a16
    lda z:$00
    rts

; Starts the world-map music (WorldMap_Init).
WorldMap_PlayMusic:
    sep #$20
    .a8
    lda z:autoFlightActive
    bne @loc_C2A942
    rep #$10
    .i16
    bit z:flightMode
    bmi @loc_C2A932
    bvs @loc_C2A92A
    ldx #$0101
    ldy #$FF09
    bra @loc_C2A938
@loc_C2A92A:
    ldx #$0301
    ldy #$FF0B
    bra @loc_C2A938
@loc_C2A932:
    ldx #$0201
    ldy #$FF0D
@loc_C2A938:
    stx a:soundCommand
    sty a:soundOperands+1
    jsl Sound_Command
@loc_C2A942:
    rtl

; Picks the next character a controller can switch to (Field_HandleActionButtons).
; Out: X = actor, carry.
Field_SelectNextCharacter:
    lda z:controllerCharMask,x
    .a8
    and #$06
    xba
    lda #$00
    rep #$10
    .i16
    tay
    cpy #$0000
    beq @loc_C2A9B7
    cpy #$0200
    beq @loc_C2A986
    stz z:otherCharactersFree
    ldx #$0000
    jsr Party_IsCharacterAvailable
    bcs @loc_C2A963
    inc z:otherCharactersFree
@loc_C2A963:
    ldx #$0200
    jsr Party_IsCharacterAvailable
    bcs @loc_C2A96F
    inc z:otherCharactersFree
    inc z:otherCharactersFree
@loc_C2A96F:
    lda z:otherCharactersFree
    beq @loc_C2A9B5
    cmp #$01
    beq @loc_C2A9EC
    cmp #$02
    beq @loc_C2A9E8
    lda z:characterSwitchToggle
    eor #$01
    sta z:characterSwitchToggle
    lsr a
    bcs @loc_C2A9EC
    bcc @loc_C2A9E8
@loc_C2A986:
    stz z:otherCharactersFree
    ldx #$0000
    jsr Party_IsCharacterAvailable
    bcs @loc_C2A992
    inc z:otherCharactersFree
@loc_C2A992:
    ldx #$0400
    jsr Party_IsCharacterAvailable
    bcs @loc_C2A99E
    inc z:otherCharactersFree
    inc z:otherCharactersFree
@loc_C2A99E:
    lda z:otherCharactersFree
    beq @loc_C2A9B5
    cmp #$01
    beq @loc_C2A9EC
    cmp #$02
    beq @loc_C2A9E4
    lda z:characterSwitchToggle
    eor #$01
    sta z:characterSwitchToggle
    lsr a
    bcs @loc_C2A9EC
    bcc @loc_C2A9E4
@loc_C2A9B5:
    sec
    rtl
@loc_C2A9B7:
    stz z:otherCharactersFree
    ldx #$0200
    jsr Party_IsCharacterAvailable
    bcs @loc_C2A9C3
    inc z:otherCharactersFree
@loc_C2A9C3:
    ldx #$0400
    jsr Party_IsCharacterAvailable
    bcs @loc_C2A9CF
    inc z:otherCharactersFree
    inc z:otherCharactersFree
@loc_C2A9CF:
    lda z:otherCharactersFree
    beq @loc_C2A9B5
    cmp #$01
    beq @loc_C2A9E8
    cmp #$02
    beq @loc_C2A9E4
    lda z:characterSwitchToggle
    eor #$01
    sta z:characterSwitchToggle
    lsr a
    bcs @loc_C2A9E8
@loc_C2A9E4:
    lda #$04
    bra @loc_C2A9EE
@loc_C2A9E8:
    lda #$02
    bra @loc_C2A9EE
@loc_C2A9EC:
    lda #$00
@loc_C2A9EE:
    xba
    lda #$00
    tax
    clc
    rtl

; Tests whether a character can be selected (present, not switched off, no blocking status).
Party_IsCharacterAvailable:
    lda f:actors+Actor::slotState,x
    beq @loc_C2AA15
    bmi @loc_C2AA15
    lda f:actors+Actor::controllerMask,x
    ora f:actors+Actor::heldControllerMask,x
    bne @loc_C2AA15
    rep #$20
    .a16
    lda f:actors+Actor::status,x
    bit #$C160
    sep #$20
    .a8
    bne @loc_C2AA15
    clc
    rts
@loc_C2AA15:
    sec
    rts

; Resets the field state at start-up and on loading: $F2-$FC, flightMode from eventFlags + 2.
Field_ResetState:
    sep #$10
    .i8
    rep #$20
    .a16
    stz z:eventState
    stz z:eventScriptPtr+1
    stz z:eventTriggerActor
    stz z:eventReturnPtr
    stz z:eventReturnPtr+1
    stz z:doorMode
    stz z:screenEffects
    stz z:fadeDelay
    stz z:brightness
    stz z:mapChangeFlags
    stz z:joypadPrevious+1
    stz z:partyScriptControl
    stz z:flightSpin
    lda #$0000
    sta z:flightHeading
    lda #$0044
    sta z:flightAltitude
    lda #$0080
    sta z:flightView
    lda #$0200
    sta z:flightX
    lda #$0208
    sta z:flightY
    sep #$20
    .a8
    lda f:eventFlags+2
    lsr a
    ror a
    ror a
    and #$C0
    sta z:flightMode
    rtl

Map_ApplyDisplaySettingsFar:
    jsr Map_ApplyDisplaySettings
    rtl

; Writes the map's display settings (displaySetting copy at $20-$28) to the PPU shadows.
Map_ApplyDisplaySettings:
    rep #$30
    .a16
    .i16
    lda z:displaySettingByte
    and #$003F
    sta z:ram_7E0000
    asl a
    asl a
    asl a
    clc
    adc z:ram_7E0000
    tax
    lda f:Map_DisplaySettings,x
    sta z:ram_7E0020
    lda f:Map_DisplaySettings+2,x
    sta z:tsShadow
    lda f:Map_DisplaySettings+4,x
    sta z:ram_7E0024
    lda f:Map_DisplaySettings+5,x
    sta z:ram_7E0025
    lda f:Map_DisplaySettings+7,x
    sta z:ram_7E0027
    sta a:bgPaletteShadow
    sta f:bgPaletteCopy
    stz z:hdmaenShadow
    stz z:rowDrawRequest
    stz a:DASH0
    stz a:DASH1
    stz a:DASH2
    stz a:DASH3
    stz a:DASH4
    stz a:DASH5
    stz a:DASH6
    stz a:DASH7
    sep #$30
    .a8
    .i8
    lda z:ram_7E0020
    sta a:MOSAIC
    stz a:W12SEL
    stz a:W34SEL
    stz a:WOBJSEL
    stz a:WBGLOG
    stz a:WOBJLOG
    lda z:tmShadow
    sta a:TM
    lda z:tsShadow
    sta a:TS
    stz a:TMW
    stz a:TSW
    lda #$02
    sta a:CGWSEL
    lda z:cgadsubShadow
    sta a:CGADSUB
    stz a:COLDATA
    lda #$00
    sta a:WH0
    sta a:WH2
    lda #$FF
    sta a:WH1
    sta a:WH3
    lda #$60
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora #$60
    sta z:ram_7E0091
    sta a:OBSEL
    rts

; Header byte 4 handler: keeps the door number in returnDoor.
Map_SetHeaderByte4:
    pha
    .a8
    and #$1F
    sta z:scrollPreset
    pla
    xba
    lda z:mapChangeFlags
    cmp #$83
    beq @loc_C2AB2D
    lda a:ram_7E011F
    rep #$20
    .a16
    sta a:ram_7E011E
    and #$2020
    beq @loc_C2AB2D
    cmp #$2020
    beq @loc_C2AB2D
    eor #$0020
    beq @loc_C2AB2A
    lda a:lastDoor
@loc_C2AB2A:
    sta a:returnDoor
@loc_C2AB2D:
    sep #$20
    .a8
    rtl

; Restores spritePaletteShadow from the copy at $C600 (Menu_CallAndApply). RTL.
Palette_RestoreSprites:
    rep #$30
    .a16
    .i16
    phy
    ldy #$00FE
@loc_C2AB36:
    lda a:.loword(spritePaletteSave),y
    sta a:spritePaletteShadow,y
    dey
    dey
    bpl @loc_C2AB36
    ply
    rtl

; Saves spritePaletteShadow to $C600. RTL.
Palette_SaveSprites:
    rep #$30
    .a16
    .i16
    phy
    ldy #$00FE
@loc_C2AB48:
    lda a:spritePaletteShadow,y
    sta a:.loword(spritePaletteSave),y
    dey
    dey
    bpl @loc_C2AB48
    ply
    rtl

; Copies a piece list twice into the actor's piece buffer (7E:C000 + X / 2) and mirrors
; the first copy through the centre (x, y -> -(n + 15), both flips toggled). Out: X =
; buffer, $02 doubled. RTL.
Sprite_AddMirroredPieces:
    rep #$20
    .a16
    txa
    lsr a
    tax
    phx
    phy
    jsr Sprite_CopyPiecesToBuffer
    ply
    jsr Sprite_CopyPiecesToBuffer
    plx
    phx
    sep #$20
    .a8
    lda z:ram_7E0002
    asl z:ram_7E0002
@loc_C2AB6A:
    pha
    lda a:.loword(spritePieceBuffers),x
    bmi @loc_C2AB76
    cmp #$71
    bcc @loc_C2AB76
    lda #$70
@loc_C2AB76:
    clc
    adc #$0F
    eor #$FF
    sta a:.loword(spritePieceBuffers),x
    lda a:.loword(spritePieceBuffers+1),x
    bmi @loc_C2AB89
    cmp #$71
    bcc @loc_C2AB89
    lda #$70
@loc_C2AB89:
    clc
    adc #$0F
    eor #$FF
    sta a:.loword(spritePieceBuffers+1),x
    lda a:.loword(spritePieceBuffers+3),x
    eor #$C0
    sta a:.loword(spritePieceBuffers+3),x
    inx
    inx
    inx
    inx
    pla
    dec a
    bne @loc_C2AB6A
    rep #$20
    .a16
    pla
    ora #$C000
    tax
    rtl

; Copies $02 pieces from Y to the piece buffer at 7E:C000 + X.
Sprite_CopyPiecesToBuffer:
    rep #$20
    .a16
    lda z:ram_7E0002
    and #$00FF
@loc_C2ABB0:
    pha
    lda a:$0000,y
    sta a:.loword(spritePieceBuffers),x
    lda a:$0002,y
    sta a:.loword(spritePieceBuffers+2),x
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    pla
    dec a
    bne @loc_C2ABB0
    rts

; Builds a swing arc: decodes a piece list from [$10] (like Actor_DecodeWeaponPieces) into
; the piece buffer, then starts Actor_StepSwingArc. RTL.
Actor_BuildSwingArc:
    sep #$20
    .a8
    lda #$0A
    sta z:ram_7E0004
    rep #$20
    .a16
    lda [ram_7E0010]
    inc z:ram_7E0010
    and #$003F
    sta a:.loword(actors+276),x
    tay
    txa
    lsr a
    tax
@loc_C2ABE0:
    rep #$20
    lda [ram_7E0010]
    inc z:ram_7E0010
    inc z:ram_7E0010
    sep #$20
    .a8
    xba
    asl a
    ror z:ram_7E0001
    xba
    asl a
    ror z:ram_7E0001
    cmp #$80
    bcc @loc_C2AC04
    bit z:ram_7E0005
    bvs @loc_C2ABFB
    ror a
@loc_C2ABFB:
    clc
    adc z:ram_7E000B
    bit z:ram_7E0002
    bmi @loc_C2AC10
    bpl @loc_C2AC15
@loc_C2AC04:
    bit z:ram_7E0005
    bvs @loc_C2AC09
    lsr a
@loc_C2AC09:
    clc
    adc z:ram_7E000B
    bit z:ram_7E0002
    bpl @loc_C2AC15
@loc_C2AC10:
    clc
    adc #$0F
    eor #$FF
@loc_C2AC15:
    xba
    bpl @loc_C2AC27
    bit z:ram_7E0005
    bvs @loc_C2AC1E
    sec
    ror a
@loc_C2AC1E:
    clc
    adc z:ram_7E000A
    bit z:ram_7E0002
    bvs @loc_C2AC33
    bvc @loc_C2AC38
@loc_C2AC27:
    bit z:ram_7E0005
    bvs @loc_C2AC2C
    lsr a
@loc_C2AC2C:
    clc
    adc z:ram_7E000A
    bit z:ram_7E0002
    bvc @loc_C2AC38
@loc_C2AC33:
    clc
    adc #$0F
    eor #$FF
@loc_C2AC38:
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers),x
    sep #$20
    .a8
    lda z:ram_7E0001
    eor z:ram_7E0002
    and #$C0
    ora z:ram_7E000D
    sta a:.loword(spritePieceBuffers+3),x
    lda z:ram_7E000C
    sta a:.loword(spritePieceBuffers+2),x
    clc
    adc #$02
    bit #$10
    beq @loc_C2AC5C
    adc #$10
    bcc @loc_C2AC5C
    inc z:ram_7E000D
@loc_C2AC5C:
    sta z:ram_7E000C
    dec z:ram_7E0004
    bne @loc_C2AC7A
    lda #$0A
    sta z:ram_7E0004
    rep #$20
    .a16
    lda z:ram_7E000C
    sec
    sbc #$0024
    bit #$0010
    beq @loc_C2AC76
    sbc #$0010
@loc_C2AC76:
    sta z:ram_7E000C
    sep #$20
    .a8
@loc_C2AC7A:
    inx
    inx
    inx
    inx
    dey
    beq @loc_C2AC84
    brl @loc_C2ABE0
@loc_C2AC84:
    ldx z:ram_7E0014
    rep #$20
    .a16
    sep #$20
    .a8
    stz a:.loword(actors+Actor::weaponBoxSize),x
    stz a:.loword(actors+Actor::weaponBoxSize+1),x
    lda a:.loword(actors+276),x
    sta a:.loword(actors+279),x
    stz a:.loword(actors+277),x
    stz a:.loword(actors+278),x
    stz a:.loword(actors+294),x
    lda #$40
    sta a:.loword(actors+276),x
    jsr Actor_StepSwingArc
    rtl

Actor_StepSwingArcFar:
    jsr Actor_StepSwingArc
    rtl

; Steps a swing arc: while +$117 counts down, copies one more piece into a ring of 10 at
; actor +$D0; afterwards removes one piece a frame, clearing +$114 and effectPieceCount at 0.
Actor_StepSwingArc:
    sep #$20
    .a8
    lda a:.loword(actors+279),x
    bne @loc_C2ACB6
    brl @loc_C2AD0D
@loc_C2ACB6:
    rep #$20
    .a16
    txa
    lsr a
    sta z:ram_7E0000
    lda a:.loword(actors+277),x
    and #$00FF
    ora z:ram_7E0000
    tay
    phx
    stx z:ram_7E0000
    lda a:.loword(actors+294),x
    and #$00FF
    asl a
    asl a
    clc
    adc #$00D0
    ora z:ram_7E0000
    tax
    lda a:.loword(spritePieceBuffers),y
    sta a:.loword(actors),x
    lda a:.loword(spritePieceBuffers+2),y
    sta a:.loword(actors+2),x
    plx
    sep #$20
    .a8
    lda a:.loword(actors+277),x
    clc
    adc #$04
    sta a:.loword(actors+277),x
    lda a:.loword(actors+294),x
    inc a
    cmp #$0A
    bcc @loc_C2ACF9
    lda #$00
@loc_C2ACF9:
    sta a:.loword(actors+294),x
    lda a:.loword(actors+278),x
    inc a
    cmp #$0B
    bcc @loc_C2AD06
    lda #$0A
@loc_C2AD06:
    sta a:.loword(actors+278),x
    dec a:.loword(actors+279),x
    rts
@loc_C2AD0D:
    lda a:.loword(actors+278),x
    dec a
    sta a:.loword(actors+278),x
    bne @loc_C2AD1D
    stz a:.loword(actors+276),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    rts
@loc_C2AD1D:
    pha
    stx z:ram_7E0000
    asl a
    asl a
    sta z:ram_7E0000
    lda a:.loword(actors+277),x
    sec
    sbc z:ram_7E0000
    sta z:ram_7E0000
    lsr z:ram_7E0001
    ldy z:ram_7E0000
    pla
    rep #$20
    .a16
    and #$00FF
    phx
@loc_C2AD37:
    pha
    lda a:.loword(spritePieceBuffers),y
    sta a:.loword(actors+Actor::effectPieces),x
    lda a:.loword(spritePieceBuffers+2),y
    sta a:.loword(actors+Actor::effectPieces+2),x
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    pla
    dec a
    bne @loc_C2AD37
    plx
    rts

WorldMap_HdmaSetup:
    .byte $60, $00, $10, $FF, $02, $10, $A0, $00
    .byte $0C, $00, $60, $00, $11, $FF, $02, $11
    .byte $A0, $40, $0C, $00, $60, $00, $12, $FF
    .byte $02, $12, $A0, $80, $0C, $00, $60, $00
    .byte $13, $FF, $02, $13, $A0, $C0, $0C, $00

data_C2AD7A:
    .byte $42, $1B, $D8, $0F, $00, $00, $00, $00
    .byte $42, $1C, $E2, $0F, $00, $00, $00, $00
    .byte $42, $1D, $EC, $0F, $00, $00, $00, $00
    .byte $42, $1E, $D8, $0F, $00, $00, $00, $00
    .byte $42, $0E, $F6, $0F, $00, $00, $00, $00
    .byte $40, $32, $00, $0F, $00, $00, $00, $00

; World map HDMA set-up: WorldMap_HdmaSetup to 7E:0FD8 and the DMA channel blocks after it.
WorldMap_InitHdma:
    phb
    .i8
    ldx #$02
    phx
    plb
    ldx #$26
@loc_C2ADB1:
    lda f:WorldMap_HdmaSetup,x
    sta a:ram_7E0FD8,x
    dex
    dex
    bpl @loc_C2ADB1
    ldx #$06
@loc_C2ADBE:
    lda f:data_C2AD7A,x
    sta a:DMAP0,x
    lda f:data_C2AD7A+8,x
    sta a:DMAP1,x
    lda f:data_C2AD7A+16,x
    sta a:DMAP2,x
    lda f:data_C2AD7A+24,x
    sta a:DMAP3,x
    lda f:data_C2AD7A+32,x
    sta a:DMAP4,x
    lda f:data_C2AD7A+40,x
    sta a:DMAP5,x
    dex
    dex
    bpl @loc_C2ADBE
    plb
    rtl

; Loads the marker sprites of the globe / flat map screens (tiles from Map_MarkerTileRows).
Map_InitMarkerSprites:
    sep #$20
    .a8
    lda #$80
    sta a:VMAIN
    stz a:VMADDL
    lda #$7E
    sta a:VMADDH
    .i8
    ldx #$00
    jsr Map_UploadMarkerTilesTop
    jsr Map_UploadMarkerTilesTop
    jsr Map_UploadMarkerTilesBottom
    stz a:VMADDL
    lda #$7F
    sta a:VMADDH
    jsr Map_UploadMarkerTilesTop
    jsr Map_UploadMarkerTilesTop
    jsr Oam_InitBuffers
    jsr Oam_DmaBuffer
    rtl

; Uploads the upper marker tile rows.
Map_UploadMarkerTilesTop:
    .i8
    ldy #$00
@loc_C2AE1F:
    lda f:Map_MarkerTileRows,x
    sta a:VMDATAL
    stz a:VMDATAH
    inx
    iny
    cpy #$08
    bcc @loc_C2AE1F
@loc_C2AE2F:
    stz a:VMDATAL
    stz a:VMDATAH
    dey
    bne @loc_C2AE2F
    rts

; Uploads the lower marker tile rows.
Map_UploadMarkerTilesBottom:
    .i8
    ldy #$00
@loc_C2AE3B:
    stz a:VMDATAL
    lda f:Map_MarkerTileRows,x
    sta a:VMDATAH
    inx
    iny
    cpy #$08
    bcc @loc_C2AE3B
@loc_C2AE4B:
    stz a:VMDATAL
    stz a:VMDATAH
    dey
    bne @loc_C2AE4B
    rts

; Hides every sprite in oamBuffer ($E0FF) and clears oamHighBuffer.
Oam_InitBuffers:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$E0FF
@loc_C2AE5D:
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    cpx #$0200
    bcc @loc_C2AE5D
@loc_C2AE69:
    stz a:oamBuffer,x
    inx
    cpx #$0220
    bcc @loc_C2AE69
    lda #$00AA
    sta a:oamHighBuffer
    lda #$3FE0
    sta a:oamBuffer+2
    lda #$7FE0
    sta a:oamBuffer+6
    lda #$BFE0
    sta a:oamBuffer+10
    lda #$FFE0
    sta a:oamBuffer+14
    sep #$30
    .a8
    .i8
    lda #$03
    sta a:OBSEL
    lda #$81
    sta a:CGADD
    lda #$FF
    sta a:CGDATA
    sta a:CGDATA
    rts

; DMAs oamBuffer to OAM now (channel 7, $220 bytes); for forced blank.
Oam_DmaBuffer:
    rep #$20
    .a16
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #$0400
    sta a:DMAP7
    lda #$0220
    sta a:DASL7
    sep #$20
    .a8
    .i8
    ldx #$00
    stx a:A1B7
    ldx #$80
    stx a:MDMAEN
    rts

Map_MarkerTileRows:
    .incbin "rom/C2AECC.bin"

; Copies AnimScript_SpeedTableRom ($70 bytes) to animSpeedTable (7E:C700).
AnimScript_LoadSpeedTable:
    phb
    rep #$30
    .a16
    .i16
    ldx #.loword(AnimScript_SpeedTableRom)
    ldy #$C700
    lda #$006F
    mvn AnimScript_SpeedTableRom,$7E0000
    plb
    rtl

; Speeds for animation-script commands $8F-$AA, 4 bytes each: x, y, z, unused. The x
; speed is mirrored by facing; $80 leaves a speed unchanged.
AnimScript_SpeedTableRom:
    .byte $00, $00, $00, $00
    .byte $01, $80, $80, $00
    .byte $02, $80, $80, $00
    .byte $03, $80, $80, $00
    .byte $04, $80, $80, $00
    .byte $81, $80, $80, $00
    .byte $82, $80, $80, $00
    .byte $83, $80, $80, $00
    .byte $84, $80, $80, $00
    .byte $80, $01, $80, $00
    .byte $80, $02, $80, $00
    .byte $80, $03, $80, $00
    .byte $80, $04, $80, $00
    .byte $80, $81, $80, $00
    .byte $80, $82, $80, $00
    .byte $80, $83, $80, $00
    .byte $80, $84, $80, $00
    .byte $80, $80, $01, $00
    .byte $80, $80, $02, $00
    .byte $80, $80, $03, $00
    .byte $80, $80, $04, $00
    .byte $80, $80, $FF, $00
    .byte $80, $80, $FE, $00
    .byte $80, $80, $FD, $00
    .byte $80, $80, $FC, $00
    .byte $00, $80, $80, $00
    .byte $80, $00, $80, $00
    .byte $80, $80, $00, $00

WorldMap_HorizonHdmaHead:
    .byte $60, $07, $0F, $C2, $08, $0F, $00, $E0

; Builds the world-map horizon HDMA table (curve from Math_SquareDiv144).
WorldMap_BuildHorizonHdma:
    sep #$30
    .a8
    .i8
    ldx #$07
@loc_C2AF81:
    lda f:WorldMap_HorizonHdmaHead,x
    sta a:tileStreamList+768,x
    dex
    bpl @loc_C2AF81
    ldx #$00
@loc_C2AF8D:
    txa
    eor #$3F
    inc a
    jsr Math_SquareDiv144
    ora #$E0
    sta a:tileStreamList+776,x
    inx
    cpx #$40
    bcc @loc_C2AF8D
    lda #$E0
@loc_C2AFA0:
    sta a:tileStreamList+776,x
    inx
    cpx #$98
    bcc @loc_C2AFA0
    rtl

; A * A / $90. In/out: A (8-bit).
Math_SquareDiv144:
    sta a:WRMPYA
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYL
    sta a:WRDIVL
    lda a:RDMPYH
    sta a:WRDIVH
    .a8
    lda #$90
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    rts

; Actor_ClearBarrelStatus for characters 0-2 (far body of Party_ClearBarrelStatus, which sets DB = $7E). RTL.
Party_ClearBarrelStatusFar:
    .i16
    ldx #$0000
    jsr Actor_ClearBarrelStatus
    ldx #$0200
    jsr Actor_ClearBarrelStatus
    ldx #$0400
    jsr Actor_ClearBarrelStatus
    rtl
