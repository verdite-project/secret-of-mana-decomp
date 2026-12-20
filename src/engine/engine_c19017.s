; engine/engine_c19017.s
; C1:9017-C1:A185  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Spell_GetTripleSprite, Spell_GetMissileSprite, Effect_MoveOnTarget
.export Sprite_BuildMirroredPieces, Actor_ApplyRefreshFlags, Sprite_StreamTiles

; Far: gets the sprite pieces for a three-part effect. Called by the missile
; sprite drawer at C0:E88A.
Spell_GetTripleSprite:
    sep #$20
    .a8
    ldx z:ram_7E0014
    lda a:.loword(actors+272),x
    ora a:.loword(actors+288),x
    ora a:.loword(actors+304),x
    cmp #$03
    beq @loc_C1902A
    clc
    rtl
@loc_C1902A:
    rep #$20
    .a16
    txa
    lsr a
    tay
    lda a:.loword(spritePieceBuffers+108),y
    sta a:.loword(spritePieceBuffers+96),y
    sta a:.loword(spritePieceBuffers+100),y
    sta a:.loword(spritePieceBuffers+104),y
    lda #$0000
    sep #$20
    .a8
    lda a:.loword(actors+Actor::facing),x
    rep #$20
    .a16
    beq @loc_C1905E
    bmi @loc_C19051
    dec a
    beq @loc_C19059
    lda #$0018
    bra @loc_C19054
@loc_C19051:
    lda #$FFE8
@loc_C19054:
    .i16
    ldy #$0000
    bra @loc_C19064
@loc_C19059:
    ldy #$0018
    bra @loc_C19061
@loc_C1905E:
    ldy #$FFE8
@loc_C19061:
    lda #$0000
@loc_C19064:
    clc
    adc a:.loword(actors+Actor::screenX),x
    sta z:ram_7E0004
    sty z:ram_7E0006
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    sec
    adc z:ram_7E0006
    clc
    adc a:.loword(actors+Actor::screenY),x
    sta z:ram_7E0006
    rep #$20
    stz z:ram_7E0002
    lda z:ram_7E0014
    lsr a
    ora #$0060
    tax
    ldy z:ram_7E0014
    jsr Spell_OffsetTriplePiece
    rep #$20
    lda z:ram_7E0014
    ora #$0010
    tay
    jsr Spell_OffsetTriplePiece
    rep #$20
    lda z:ram_7E0014
    ora #$0020
    tay
    jsr Spell_OffsetTriplePiece
    rep #$20
    lda z:ram_7E0014
    lsr a
    ora #$C060
    tax
    lda z:ram_7E0002
    cmp #$0001
    rtl

; Offsets one piece of a three-part sprite.
Spell_OffsetTriplePiece:
    sep #$20
    .a8
    lda a:.loword(actors+276),y
    bne @loc_C190C5
    lda a:.loword(actors+272),y
    cmp #$03
    beq @loc_C190C6
@loc_C190C5:
    rts
@loc_C190C6:
    lda a:.loword(actors+275),y
    cmp #$50
    bcs @loc_C190C5
    tya
    beq @loc_C190F6
    cmp #$10
    beq @loc_C190E5
    lda a:.loword(spritePieceBuffers),x
    sec
    sbc #$08
    sta a:.loword(spritePieceBuffers),x
    lda a:.loword(spritePieceBuffers+1),x
    clc
    adc #$08
    bra @loc_C190FC
@loc_C190E5:
    lda a:.loword(spritePieceBuffers),x
    clc
    adc #$08
    sta a:.loword(spritePieceBuffers),x
    lda a:.loword(spritePieceBuffers+1),x
    clc
    adc #$05
    bra @loc_C190FC
@loc_C190F6:
    lda a:.loword(spritePieceBuffers+1),x
    sec
    sbc #$08
@loc_C190FC:
    sta a:.loword(spritePieceBuffers+1),x
    inc z:ram_7E0002
    inx
    inx
    inx
    inx
    rts

; Far: gets the sprite piece for one missile (Spell_DrawMissileSprites).
Spell_GetMissileSprite:
    sep #$20
    .a8
    lda a:.loword(actors+272),y
    beq @loc_C19116
    cmp #$04
    bcs @loc_C19118
    lda a:.loword(actors+276),y
    beq @loc_C19118
@loc_C19116:
    clc
    rtl
@loc_C19118:
    rep #$20
    .a16
    ldx z:ram_7E0014
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$000F
    sta z:ram_7E0002
    lda a:.loword(actors+280),y
    clc
    adc a:.loword(actors+Actor::screenX),x
    sta z:ram_7E0004
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    sec
    adc a:.loword(actors+282),y
    adc a:.loword(actors+Actor::screenY),x
    sta z:ram_7E0006
    lda z:ram_7E0014
    lsr a
    ora #$C000
    tax
    sep #$20
    .a8
    lda a:.loword(actors+272),y
    cmp #$01
    bne @loc_C1915B
    lda z:ram_7E0002
    beq @loc_C19159
    sec
    rtl
@loc_C19159:
    clc
    rtl
@loc_C1915B:
    cmp #$04
    bcs @loc_C1916B
    lda #$03
    sta z:ram_7E0002
    lda a:.loword(actors+274),y
    jsr Spell_GetMissileFrameOffset
    sec
    rtl
@loc_C1916B:
    bne @loc_C19188
    rep #$20
    .a16
    lda z:ram_7E0014
    lsr a
    ora a:.loword(actors+284),y
    ora #$C000
    tax
    sep #$20
    .a8
    lda a:.loword(actors+275),y
    lsr a
    lsr a
    sta z:ram_7E0002
    beq @loc_C19186
    sec
    rtl
@loc_C19186:
    clc
    rtl
@loc_C19188:
    clc
    rtl

; Computes the frame offset of a missile sprite from its heading.
Spell_GetMissileFrameOffset:
    .a8
    cmp #$10
    bcs @loc_C19190
    bra @loc_C191BA
@loc_C19190:
    cmp #$30
    bcs @loc_C19196
    bra @loc_C191BE
@loc_C19196:
    cmp #$50
    bcs @loc_C1919C
    bra @loc_C191C2
@loc_C1919C:
    cmp #$70
    bcs @loc_C191A2
    bra @loc_C191C6
@loc_C191A2:
    cmp #$90
    bcs @loc_C191A8
    bra @loc_C191CA
@loc_C191A8:
    cmp #$B0
    bcs @loc_C191AE
    bra @loc_C191CE
@loc_C191AE:
    cmp #$D0
    bcs @loc_C191B4
    bra @loc_C191D2
@loc_C191B4:
    cmp #$F0
    bcs @loc_C191BA
    bra @loc_C191D3
@loc_C191BA:
    lda #$18
    bra @loc_C191D5
@loc_C191BE:
    lda #$48
    bra @loc_C191D5
@loc_C191C2:
    lda #$24
    bra @loc_C191D5
@loc_C191C6:
    lda #$54
    bra @loc_C191D5
@loc_C191CA:
    lda #$3C
    bra @loc_C191D5
@loc_C191CE:
    lda #$30
    bra @loc_C191D5
@loc_C191D2:
    rts
@loc_C191D3:
    lda #$0C
@loc_C191D5:
    rep #$20
    .a16
    and #$00FF
    sta z:ram_7E0000
    txa
    ora z:ram_7E0000
    tax
    rts

; Moves the on-target effect with its target.
Effect_MoveOnTarget:
    lda a:.loword(actors+286),x
    beq @loc_C191EE
    dec a:.loword(actors+287),x
    bpl @loc_C1922C
    sta a:.loword(actors+287),x
@loc_C191EE:
    lda a:.loword(actors+284),x
    beq @loc_C1920C
    .a8
    cmp #$80
    rep #$20
    .a16
    bcc @loc_C19202
    and #$007F
    eor #$FFFF
    inc a
    bra @loc_C19205
@loc_C19202:
    and #$007F
@loc_C19205:
    clc
    adc a:.loword(actors+280),x
    sta a:.loword(actors+280),x
@loc_C1920C:
    sep #$20
    .a8
    lda a:.loword(actors+285),x
    beq @loc_C1922C
    cmp #$80
    rep #$20
    .a16
    bcc @loc_C19222
    and #$007F
    eor #$FFFF
    inc a
    bra @loc_C19225
@loc_C19222:
    and #$007F
@loc_C19225:
    clc
    adc a:.loword(actors+282),x
    sta a:.loword(actors+282),x
@loc_C1922C:
    sep #$20
    .a8
    lda a:.loword(actors+276),x
    bpl @loc_C19238
    jsl Sprite_StepPieceMorph
    rts
@loc_C19238:
    bit #$40
    beq @loc_C19246
    lda a:.loword(actors+272),x
    cmp #$05
    beq @loc_C19247
    inc a:.loword(actors+278),x
@loc_C19246:
    rts
@loc_C19247:
    jsl Actor_StepSwingArcFar
    rts

; Builds mirrored sprite pieces in spritePieceBuffers for actor X. Entered with jsl.
Sprite_BuildMirroredPieces:
    rep #$20
    .a16
    txa
    lsr a
    tax
    lda a:.loword(spritePieceBuffers+38),x
    sta a:.loword(spritePieceBuffers+98),x
    sta a:.loword(spritePieceBuffers+102),x
    sta a:.loword(spritePieceBuffers+106),x
    lda a:.loword(spritePieceBuffers+36),x
    sta a:.loword(spritePieceBuffers+108),x
    lda a:.loword(spritePieceBuffers),x
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+36),x
    lda a:.loword(spritePieceBuffers+2),x
    eor #$8000
    sta a:.loword(spritePieceBuffers+38),x
    lda a:.loword(spritePieceBuffers+4),x
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+40),x
    lda a:.loword(spritePieceBuffers+6),x
    eor #$8000
    sta a:.loword(spritePieceBuffers+42),x
    lda a:.loword(spritePieceBuffers+8),x
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+44),x
    lda a:.loword(spritePieceBuffers+10),x
    eor #$8000
    sta a:.loword(spritePieceBuffers+46),x
    lda a:.loword(spritePieceBuffers+12),x
    pha
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+72),x
    pla
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers+48),x
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+84),x
    lda a:.loword(spritePieceBuffers+14),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+50),x
    eor #$C000
    sta a:.loword(spritePieceBuffers+74),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+86),x
    lda a:.loword(spritePieceBuffers+16),x
    pha
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+76),x
    pla
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers+52),x
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+88),x
    lda a:.loword(spritePieceBuffers+18),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+54),x
    eor #$C000
    sta a:.loword(spritePieceBuffers+78),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+90),x
    lda a:.loword(spritePieceBuffers+20),x
    pha
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+80),x
    pla
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers+56),x
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+92),x
    lda a:.loword(spritePieceBuffers+22),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+58),x
    eor #$C000
    sta a:.loword(spritePieceBuffers+82),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+94),x
    lda a:.loword(spritePieceBuffers+24),x
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers+60),x
    lda a:.loword(spritePieceBuffers+26),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+62),x
    lda a:.loword(spritePieceBuffers+28),x
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers+64),x
    lda a:.loword(spritePieceBuffers+30),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+66),x
    lda a:.loword(spritePieceBuffers+32),x
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers+68),x
    lda a:.loword(spritePieceBuffers+34),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+70),x
    rtl

; Applies the refresh flags returned by Combat_UpdateActor (code 4) to actor X:
; bit 0 = type changed: restart AI (Ai_StartFar), HUD icons for characters,
; palette and type record;
; bit 2 = reload weapon/effect tiles (C0:E9F4) with baseColorSet 0;
; bit 1 = status changed (Y high byte = status bits): on a downed status
; drop controller ownership; when all three characters are down,
; trigger event $7FF.
; In: A = flags, X = actor, Y = status change.
Actor_ApplyRefreshFlags:
    phy
    .a8
    bit #$01
    beq @notTypeChange
    pha
    phx
    jsr Actor_ClearActionState
    sep #$20
    lda a:.loword(actors+Actor::typeId),x
    jsl Ai_StartFar
    plx
    .i16
    cpx #$0600
    bcs @loc_C193C3
    phx
    phb
    lda #$00
    pha
    plb
    jsl Hud_LoadIconTilesSyncedFar
    plb
    rep #$10
    plx
@loc_C193C3:
    jsr Actor_LoadPalette
    jsr Object_LoadTypeRecord
    jsl Actor_LoadAttackRecordFar
    sep #$20
    pla
@notTypeChange:
    bit #$04                            ; bit 2: reload weapon tiles
    beq @loc_C193E4
    pha
    phx
    stz a:.loword(actors+Actor::baseColorSet),x
    jsr Actor_ClearActionState
    jsl Actor_LoadWeaponGraphicsFar
    sep #$20
    plx
    pla
@loc_C193E4:
    ply
    bit #$02
    bne @statusChange
@loc_C193E9:
    rts
@statusChange:
    rep #$20                            ; bit 1: status change
    .a16
    tya
    sep #$20
    .a8
    xba
    bpl @otherStatusBits
    jsr Actor_ClearActionState
    cpx #$0600
    bcs @loc_C193FE
    jsl Actor_ResetAttackCharge
@loc_C193FE:
    lda a:.loword(actors+Actor::status+1),x
    bpl @checkPartyWiped
    stz a:.loword(actors+103),x
    cpx #$0600
    bcs @loc_C193E9
    lda a:.loword(actors+Actor::controllerMask),x
    bne @loc_C19415
    lda a:.loword(actors+Actor::heldControllerMask),x
    beq @checkPartyWiped
@loc_C19415:
    stz a:.loword(actors+Actor::controllerMask),x
    stz a:.loword(actors+Actor::heldControllerMask),x
    phx
    sep #$10
    .i8
    dec a
    cmp #$03
    bcc @loc_C19425
    lda #$02
@loc_C19425:
    tax
    stz z:controllerCharMask,x
    jsl Controller_ToggleCharacterFar
    rep #$10
    .i16
    plx
@checkPartyWiped:
    lda a:.loword(actors+Actor::slotState) ; all three characters down or absent -> event $7FF
    beq @loc_C1943B
    bmi @loc_C1943B
    lda a:.loword(actors+Actor::status+1)
    bpl @loc_C19462
@loc_C1943B:
    lda a:.loword(actors+$200+Actor::slotState)
    beq @loc_C19447
    bmi @loc_C19447
    lda a:.loword(actors+$200+Actor::status+1)
    bpl @loc_C19462
@loc_C19447:
    lda a:.loword(actors+$400+Actor::slotState)
    beq @loc_C19453
    bmi @loc_C19453
    lda a:.loword(actors+$400+Actor::status+1)
    bpl @loc_C19462
@loc_C19453:
    phx
    rep #$20
    .a16
    stz z:eventTriggerActor
    lda #$07FF
    jsl Event_TriggerFar
    rep #$10
    plx
@loc_C19462:
    rts
@otherStatusBits:
    .a8
    bit #$20
    beq @loc_C19472
    pha
    xba
    pha
    jsr Actor_LoadPalette
    sep #$20
    pla
    xba
    pla
@loc_C19472:
    bit #$41
    bne @loc_C1947B
    xba
    bit #$60
    beq @loc_C194E9
@loc_C1947B:
    cpx #$0600
    bcs @loc_C19498
    lda a:.loword(actors+Actor::status+1),x
    bit #$41
    bne @loc_C1948E
    lda a:.loword(actors+Actor::status),x
    bit #$60
    beq @loc_C194B5
@loc_C1948E:
    lda a:.loword(actors+Actor::heldControllerMask),x
    bne @loc_C19498
    lda a:.loword(actors+Actor::controllerMask),x
    bne @loc_C19499
@loc_C19498:
    rts
@loc_C19499:
    sta a:.loword(actors+Actor::heldControllerMask),x
    stz a:.loword(actors+Actor::controllerMask),x
    stz a:.loword(actors+100),x
    stz a:.loword(actors+98),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    phx
    lda a:.loword(actors+Actor::typeId),x
    jsl Ai_StartFar
    plx
    rts
@loc_C194B5:
    lda a:.loword(actors+Actor::heldControllerMask),x
    bne @loc_C194BB
@loc_C194BA:
    rts
@loc_C194BB:
    stz a:.loword(actors+Actor::heldControllerMask),x
    sta z:ram_7E0000
    lda a:.loword(actors+Actor::controllerMask),x
    bne @loc_C194BA
    lda #$00
    xba
    lda z:ram_7E0000
    dec a
    cmp #$03
    bcc @loc_C194D1
    lda #$02
@loc_C194D1:
    tay
    lda a:controllerCharMask,y
    beq @loc_C194BA
    lda z:ram_7E0000
    sta a:.loword(actors+Actor::controllerMask),x
    stz a:.loword(actors+19),x
    phx
    pla
    pla
    bne @loc_C194E6
    lda #$01
@loc_C194E6:
    sta a:controllerCharMask,y
@loc_C194E9:
    rts

; Stops actor X (Actor_StopMotion) and clears its action id ($11), action mode
; ($1C), effect state and piece count, and $0A/$61/$62/$64.
Actor_ClearActionState:
    jsr Actor_StopMotion
    lda a:.loword(actors+Actor::effectState),x
    beq @loc_C194F4
    sep #$20
    .a8
@loc_C194F4:
    stz a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::animId),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    stz a:.loword(actors+Actor::effectState),x
    stz a:.loword(actors+Actor::weaponTrailActive),x
    stz a:.loword(actors+100),x
    stz a:.loword(actors+98),x
    stz a:.loword(actors+Actor::moveTimer),x
    rts

; Streams this frame's sprite tiles to VRAM through the handler table chosen by
; mapEntityMode (3 objects, 3 objects alternate, 9 objects). Entered with jsl.
Sprite_StreamTiles:
    rep #$20
    .a16
    sep #$10
    .i8
    phd
    lda #$4300
    tcd
    ldx #$00
    stx z:<DASH4
    stx z:<DASH5
    stx z:<DASH6
    stx z:<DASH7
    lda #$1801
    sta z:<DMAP4
    sta z:<DMAP5
    sta z:<DMAP6
    sta z:<DMAP7
    ldx #$80
    stx a:VMAIN
    lda a:fieldFramePhase
    asl a
    tax
    ldy a:mapEntityMode
    bne @loc_C1953D
    jmp (.loword(Sprite_StreamHandlers9Objects),x)
@loc_C1953D:
    ldy a:objectSetupMode
    bpl @loc_C19545
    jmp (.loword(Sprite_StreamHandlers3ObjectsAlt),x)
@loc_C19545:
    jmp (.loword(Sprite_StreamHandlers3Objects),x)

; Handlers for 3-object maps.
Sprite_StreamHandlers3Objects:
    .addr .loword(Sprite_StreamObject3Tiles)
    .addr .loword(Sprite_StreamObject4Tiles)
    .addr .loword(Sprite_StreamObject5Tiles)
    .addr .loword(Sprite_StreamCharacterTiles)
    .addr .loword(Sprite_StreamCharacterEffectTiles)

; Handlers for 3-object maps, alternate mode ($5C bit 7).
Sprite_StreamHandlers3ObjectsAlt:
    .addr .loword(Sprite_StreamAltObject3)
    .addr .loword(Sprite_StreamAltObject4)
    .addr .loword(Sprite_StreamAltObject5)
    .addr .loword(Sprite_StreamCharacterTiles)
    .addr .loword(Sprite_StreamCharacterEffectTiles)

; Handlers for 9-object maps.
Sprite_StreamHandlers9Objects:
    .addr .loword(Sprite_StreamObjects3To5Tiles)
    .addr .loword(Sprite_StreamObjects6To8Tiles)
    .addr .loword(Sprite_StreamObjects9To11Tiles)
    .addr .loword(Sprite_StreamCharacterTiles)
    .addr .loword(Sprite_StreamCharacterEffectTiles)

; Alternate mode, object 3. Branches to Sprite_StreamAltObject.
Sprite_StreamAltObject3:
    rep #$10
    .i16
    ldx #$0600
    bra Sprite_StreamAltObject

; Alternate mode, object 4.
Sprite_StreamAltObject4:
    rep #$10
    .i16
    ldx #$0800
    bra Sprite_StreamAltObject

; Alternate mode, object 5.
Sprite_StreamAltObject5:
    rep #$10
    .i16
    ldx #$0A00

; Shared body: streams one object's tiles in alternate mode.
Sprite_StreamAltObject:
    sep #$20
    .a8
    lda f:actors+Actor::effectState,x
    beq @loc_C195B4
    bmi @loc_C19595
    lda f:actors+Actor::weaponTrailActive,x
    beq @loc_C195B4
    lda #$00
    sta f:actors+Actor::weaponTrailActive,x
    phx
    jsl Setup_UploadVramFar
    plx
@loc_C19595:
    .i16
    cpx #$0600
    beq @loc_C195AD
    cpx #$0800
    beq @loc_C195A6
    rep #$20
    .a16
    sep #$10
    .i8
    brl Sprite_StreamObject5EffectTiles
@loc_C195A6:
    rep #$20
    sep #$10
    brl Sprite_StreamObject4EffectTiles
@loc_C195AD:
    rep #$20
    sep #$10
    brl Sprite_StreamObject3EffectTiles
@loc_C195B4:
    pld
    rep #$30
    .i16
    jsl Setup_UploadVramFar
    rtl

; Streams the three characters' frame tiles (DMA, D = $4300).
Sprite_StreamCharacterTiles:
    lda f:actors+Actor::framePieceCount
    tax
    bne @loc_C195C6
    brl @loc_C19678
@loc_C195C6:
    .a16
    lda #$7C00
    sta a:VMADDL
    lda a:tileStreamList
    sta z:<A1TL4
    lda a:tileStreamList+2
    sta z:<A1TL5
    lda a:tileStreamList+8
    sta z:<A1TL6
    lda a:tileStreamList+10
    sta z:<A1TL7
    lda f:actors+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$7D00
    sta a:VMADDL
    lda a:tileStreamList+4
    sta z:<A1TL4
    lda a:tileStreamList+6
    sta z:<A1TL5
    lda a:tileStreamList+12
    sta z:<A1TL6
    lda a:tileStreamList+14
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C19678
    dex
    beq @loc_C19678
    lda #$7C40
    sta a:VMADDL
    lda a:tileStreamList+16
    sta z:<A1TL4
    lda a:tileStreamList+18
    sta z:<A1TL5
    lda a:tileStreamList+24
    sta z:<A1TL6
    lda a:tileStreamList+26
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7D40
    sta a:VMADDL
    lda a:tileStreamList+20
    sta z:<A1TL4
    lda a:tileStreamList+22
    sta z:<A1TL5
    lda a:tileStreamList+28
    sta z:<A1TL6
    lda a:tileStreamList+30
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
@loc_C19678:
    lda f:actors+1*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @loc_C19682
    brl @loc_C19734
@loc_C19682:
    lda #$7C80
    sta a:VMADDL
    lda a:tileStreamList+32
    sta z:<A1TL4
    lda a:tileStreamList+34
    sta z:<A1TL5
    lda a:tileStreamList+40
    sta z:<A1TL6
    lda a:tileStreamList+42
    sta z:<A1TL7
    lda f:actors+1*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    ldy #$F0
    sty a:MDMAEN
    lda #$7D80
    sta a:VMADDL
    lda a:tileStreamList+36
    sta z:<A1TL4
    lda a:tileStreamList+38
    sta z:<A1TL5
    lda a:tileStreamList+44
    sta z:<A1TL6
    lda a:tileStreamList+46
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C19734
    dex
    beq @loc_C19734
    lda #$7CC0
    sta a:VMADDL
    lda a:tileStreamList+48
    sta z:<A1TL4
    lda a:tileStreamList+50
    sta z:<A1TL5
    lda a:tileStreamList+56
    sta z:<A1TL6
    lda a:tileStreamList+58
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7DC0
    sta a:VMADDL
    lda a:tileStreamList+52
    sta z:<A1TL4
    lda a:tileStreamList+54
    sta z:<A1TL5
    lda a:tileStreamList+60
    sta z:<A1TL6
    lda a:tileStreamList+62
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
@loc_C19734:
    lda f:actors+2*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @loc_C1973E
    brl @character0Effect
@loc_C1973E:
    lda #$7E00
    sta a:VMADDL
    lda a:tileStreamList+64
    sta z:<A1TL4
    lda a:tileStreamList+66
    sta z:<A1TL5
    lda a:tileStreamList+72
    sta z:<A1TL6
    lda a:tileStreamList+74
    sta z:<A1TL7
    lda f:actors+2*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    ldy #$F0
    sty a:MDMAEN
    lda #$7F00
    sta a:VMADDL
    lda a:tileStreamList+68
    sta z:<A1TL4
    lda a:tileStreamList+70
    sta z:<A1TL5
    lda a:tileStreamList+76
    sta z:<A1TL6
    lda a:tileStreamList+78
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @character0Effect
    dex
    beq @character0Effect
    lda #$7E40
    sta a:VMADDL
    lda a:tileStreamList+80
    sta z:<A1TL4
    lda a:tileStreamList+82
    sta z:<A1TL5
    lda a:tileStreamList+88
    sta z:<A1TL6
    lda a:tileStreamList+90
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7F40
    sta a:VMADDL
    lda a:tileStreamList+84
    sta z:<A1TL4
    lda a:tileStreamList+86
    sta z:<A1TL5
    lda a:tileStreamList+92
    sta z:<A1TL6
    lda a:tileStreamList+94
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
@character0Effect:
    lda f:actors+Actor::effectPieceCount
    tax
    bne @loc_C197FA
    brl @extraTiles
@loc_C197FA:
    lda #$7440
    sta a:VMADDL
    lda a:tileStreamList+96
    sta z:<A1TL4
    lda a:tileStreamList+98
    sta z:<A1TL5
    lda a:tileStreamList+104
    sta z:<A1TL6
    lda a:tileStreamList+106
    sta z:<A1TL7
    lda #$207E
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    ldy #$F0
    sty a:MDMAEN
    lda #$7540
    sta a:VMADDL
    lda a:tileStreamList+100
    sta z:<A1TL4
    lda a:tileStreamList+102
    sta z:<A1TL5
    lda a:tileStreamList+108
    sta z:<A1TL6
    lda a:tileStreamList+110
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19853
@loc_C19850:
    brl @extraTiles
@loc_C19853:
    dex
    beq @loc_C19850
    lda #$7480
    sta a:VMADDL
    lda a:tileStreamList+112
    sta z:<A1TL4
    lda a:tileStreamList+114
    sta z:<A1TL5
    lda a:tileStreamList+120
    sta z:<A1TL6
    lda a:tileStreamList+122
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7580
    sta a:VMADDL
    lda a:tileStreamList+116
    sta z:<A1TL4
    lda a:tileStreamList+118
    sta z:<A1TL5
    lda a:tileStreamList+124
    sta z:<A1TL6
    lda a:tileStreamList+126
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C198AE
@loc_C198AB:
    brl @extraTiles
@loc_C198AE:
    dex
    beq @loc_C198AB
    lda #$74C0
    sta a:VMADDL
    lda a:tileStreamList+128
    sta z:<A1TL4
    lda a:tileStreamList+130
    sta z:<A1TL5
    lda a:tileStreamList+136
    sta z:<A1TL6
    lda a:tileStreamList+138
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$75C0
    sta a:VMADDL
    lda a:tileStreamList+132
    sta z:<A1TL4
    lda a:tileStreamList+134
    sta z:<A1TL5
    lda a:tileStreamList+140
    sta z:<A1TL6
    lda a:tileStreamList+142
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19909
@loc_C19906:
    brl @extraTiles
@loc_C19909:
    dex
    beq @loc_C19906
    lda #$7600
    sta a:VMADDL
    lda a:tileStreamList+144
    sta z:<A1TL4
    lda a:tileStreamList+146
    sta z:<A1TL5
    lda a:tileStreamList+152
    sta z:<A1TL6
    lda a:tileStreamList+154
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7700
    sta a:VMADDL
    lda a:tileStreamList+148
    sta z:<A1TL4
    lda a:tileStreamList+150
    sta z:<A1TL5
    lda a:tileStreamList+156
    sta z:<A1TL6
    lda a:tileStreamList+158
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @extraTiles
    dex
    beq @extraTiles
@loc_C19964:
    lda #$7640
    sta a:VMADDL
    lda a:tileStreamList+160
    sta z:<A1TL4
    lda a:tileStreamList+162
    sta z:<A1TL5
    lda a:tileStreamList+168
    sta z:<A1TL6
    lda a:tileStreamList+170
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7740
    sta a:VMADDL
    lda a:tileStreamList+164
    sta z:<A1TL4
    lda a:tileStreamList+166
    sta z:<A1TL5
    lda a:tileStreamList+172
    sta z:<A1TL6
    lda a:tileStreamList+174
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
@extraTiles:
    lda f:actors+141
    tax
    beq @loc_C199C9
    and #$FF00
    sta f:actors+141
    ldx #$04
    brl @loc_C19964
@loc_C199C9:
    pld
    rtl

; Streams the three characters' effect tiles.
Sprite_StreamCharacterEffectTiles:
    lda f:actors+1*.sizeof(Actor)+Actor::effectPieceCount
    tax
    bne @loc_C199D5
    brl @loc_C19B91
@loc_C199D5:
    .a16
    lda #$7680
    sta a:VMADDL
    lda a:tileStreamList+176
    sta z:<A1TL4
    lda a:tileStreamList+178
    sta z:<A1TL5
    lda a:tileStreamList+184
    sta z:<A1TL6
    lda a:tileStreamList+186
    sta z:<A1TL7
    lda #$207E
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$7780
    sta a:VMADDL
    lda a:tileStreamList+180
    sta z:<A1TL4
    lda a:tileStreamList+182
    sta z:<A1TL5
    lda a:tileStreamList+188
    sta z:<A1TL6
    lda a:tileStreamList+190
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19A2E
@loc_C19A2B:
    brl @loc_C19B91
@loc_C19A2E:
    dex
    beq @loc_C19A2B
    lda #$76C0
    sta a:VMADDL
    lda a:tileStreamList+192
    sta z:<A1TL4
    lda a:tileStreamList+194
    sta z:<A1TL5
    lda a:tileStreamList+200
    sta z:<A1TL6
    lda a:tileStreamList+202
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$77C0
    sta a:VMADDL
    lda a:tileStreamList+196
    sta z:<A1TL4
    lda a:tileStreamList+198
    sta z:<A1TL5
    lda a:tileStreamList+204
    sta z:<A1TL6
    lda a:tileStreamList+206
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19A89
@loc_C19A86:
    brl @loc_C19B91
@loc_C19A89:
    dex
    beq @loc_C19A86
    lda #$7800
    sta a:VMADDL
    lda a:tileStreamList+208
    sta z:<A1TL4
    lda a:tileStreamList+210
    sta z:<A1TL5
    lda a:tileStreamList+216
    sta z:<A1TL6
    lda a:tileStreamList+218
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7900
    sta a:VMADDL
    lda a:tileStreamList+212
    sta z:<A1TL4
    lda a:tileStreamList+214
    sta z:<A1TL5
    lda a:tileStreamList+220
    sta z:<A1TL6
    lda a:tileStreamList+222
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19AE4
@loc_C19AE1:
    brl @loc_C19B91
@loc_C19AE4:
    dex
    beq @loc_C19AE1
    lda #$7840
    sta a:VMADDL
    lda a:tileStreamList+224
    sta z:<A1TL4
    lda a:tileStreamList+226
    sta z:<A1TL5
    lda a:tileStreamList+232
    sta z:<A1TL6
    lda a:tileStreamList+234
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7940
    sta a:VMADDL
    lda a:tileStreamList+228
    sta z:<A1TL4
    lda a:tileStreamList+230
    sta z:<A1TL5
    lda a:tileStreamList+236
    sta z:<A1TL6
    lda a:tileStreamList+238
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C19B91
    dex
    beq @loc_C19B91
@loc_C19B3F:
    lda #$7880
    sta a:VMADDL
    lda a:tileStreamList+240
    sta z:<A1TL4
    lda a:tileStreamList+242
    sta z:<A1TL5
    lda a:tileStreamList+248
    sta z:<A1TL6
    lda a:tileStreamList+250
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7980
    sta a:VMADDL
    lda a:tileStreamList+244
    sta z:<A1TL4
    lda a:tileStreamList+246
    sta z:<A1TL5
    lda a:tileStreamList+252
    sta z:<A1TL6
    lda a:tileStreamList+254
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
@loc_C19B91:
    lda f:actors+653
    tax
    beq @loc_C19BA4
    and #$FF00
    sta f:actors+653
    ldx #$04
    brl @loc_C19B3F
@loc_C19BA4:
    lda f:actors+2*.sizeof(Actor)+Actor::effectPieceCount
    tax
    bne @loc_C19BAE
    brl @loc_C19D6A
@loc_C19BAE:
    lda #$78C0
    sta a:VMADDL
    lda a:tileStreamList+256
    sta z:<A1TL4
    lda a:tileStreamList+258
    sta z:<A1TL5
    lda a:tileStreamList+264
    sta z:<A1TL6
    lda a:tileStreamList+266
    sta z:<A1TL7
    lda #$207E
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    ldy #$F0
    sty a:MDMAEN
    lda #$79C0
    sta a:VMADDL
    lda a:tileStreamList+260
    sta z:<A1TL4
    lda a:tileStreamList+262
    sta z:<A1TL5
    lda a:tileStreamList+268
    sta z:<A1TL6
    lda a:tileStreamList+270
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19C07
@loc_C19C04:
    brl @loc_C19D6A
@loc_C19C07:
    dex
    beq @loc_C19C04
    lda #$7A00
    sta a:VMADDL
    lda a:tileStreamList+272
    sta z:<A1TL4
    lda a:tileStreamList+274
    sta z:<A1TL5
    lda a:tileStreamList+280
    sta z:<A1TL6
    lda a:tileStreamList+282
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7B00
    sta a:VMADDL
    lda a:tileStreamList+276
    sta z:<A1TL4
    lda a:tileStreamList+278
    sta z:<A1TL5
    lda a:tileStreamList+284
    sta z:<A1TL6
    lda a:tileStreamList+286
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19C62
@loc_C19C5F:
    brl @loc_C19D6A
@loc_C19C62:
    dex
    beq @loc_C19C5F
    lda #$7A40
    sta a:VMADDL
    lda a:tileStreamList+288
    sta z:<A1TL4
    lda a:tileStreamList+290
    sta z:<A1TL5
    lda a:tileStreamList+296
    sta z:<A1TL6
    lda a:tileStreamList+298
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7B40
    sta a:VMADDL
    lda a:tileStreamList+292
    sta z:<A1TL4
    lda a:tileStreamList+294
    sta z:<A1TL5
    lda a:tileStreamList+300
    sta z:<A1TL6
    lda a:tileStreamList+302
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19CBD
@loc_C19CBA:
    brl @loc_C19D6A
@loc_C19CBD:
    dex
    beq @loc_C19CBA
    lda #$7A80
    sta a:VMADDL
    lda a:tileStreamList+304
    sta z:<A1TL4
    lda a:tileStreamList+306
    sta z:<A1TL5
    lda a:tileStreamList+312
    sta z:<A1TL6
    lda a:tileStreamList+314
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7B80
    sta a:VMADDL
    lda a:tileStreamList+308
    sta z:<A1TL4
    lda a:tileStreamList+310
    sta z:<A1TL5
    lda a:tileStreamList+316
    sta z:<A1TL6
    lda a:tileStreamList+318
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C19D6A
    dex
    beq @loc_C19D6A
@loc_C19D18:
    lda #$7AC0
    sta a:VMADDL
    lda a:tileStreamList+320
    sta z:<A1TL4
    lda a:tileStreamList+322
    sta z:<A1TL5
    lda a:tileStreamList+328
    sta z:<A1TL6
    lda a:tileStreamList+330
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$7BC0
    sta a:VMADDL
    lda a:tileStreamList+324
    sta z:<A1TL4
    lda a:tileStreamList+326
    sta z:<A1TL5
    lda a:tileStreamList+332
    sta z:<A1TL6
    lda a:tileStreamList+334
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
@loc_C19D6A:
    lda f:actors+1165
    tax
    beq @loc_C19D7D
    and #$FF00
    sta f:actors+1165
    ldx #$04
    brl @loc_C19D18
@loc_C19D7D:
    pld
    rtl

; Streams object 3's frame tiles; entry ...EffectTiles streams its effect tiles.
Sprite_StreamObject3Tiles:
    lda f:actors+3*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @loc_C19D89
    brl Sprite_StreamObject3EffectTiles
@loc_C19D89:
    .a16
    lda #$6400
    sta a:VMADDL
    lda a:tileStreamList+608
    sta z:<A1TL4
    lda a:tileStreamList+610
    sta z:<A1TL5
    lda a:tileStreamList+616
    sta z:<A1TL6
    lda a:tileStreamList+618
    sta z:<A1TL7
    lda f:actors+3*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$6500
    sta a:VMADDL
    lda a:tileStreamList+612
    sta z:<A1TL4
    lda a:tileStreamList+614
    sta z:<A1TL5
    lda a:tileStreamList+620
    sta z:<A1TL6
    lda a:tileStreamList+622
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19DE9
@loc_C19DE6:
    brl Sprite_StreamObject3EffectTiles
@loc_C19DE9:
    dex
    beq @loc_C19DE6
    lda #$6440
    sta a:VMADDL
    lda a:tileStreamList+624
    sta z:<A1TL4
    lda a:tileStreamList+626
    sta z:<A1TL5
    lda a:tileStreamList+632
    sta z:<A1TL6
    lda a:tileStreamList+634
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6540
    sta a:VMADDL
    lda a:tileStreamList+628
    sta z:<A1TL4
    lda a:tileStreamList+630
    sta z:<A1TL5
    lda a:tileStreamList+636
    sta z:<A1TL6
    lda a:tileStreamList+638
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19E44
@loc_C19E41:
    brl Sprite_StreamObject3EffectTiles
@loc_C19E44:
    dex
    beq @loc_C19E41
    lda #$6480
    sta a:VMADDL
    lda a:tileStreamList+640
    sta z:<A1TL4
    lda a:tileStreamList+642
    sta z:<A1TL5
    lda a:tileStreamList+648
    sta z:<A1TL6
    lda a:tileStreamList+650
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6580
    sta a:VMADDL
    lda a:tileStreamList+644
    sta z:<A1TL4
    lda a:tileStreamList+646
    sta z:<A1TL5
    lda a:tileStreamList+652
    sta z:<A1TL6
    lda a:tileStreamList+654
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19E9F
@loc_C19E9C:
    brl Sprite_StreamObject3EffectTiles
@loc_C19E9F:
    dex
    beq @loc_C19E9C
    lda #$64C0
    sta a:VMADDL
    lda a:tileStreamList+656
    sta z:<A1TL4
    lda a:tileStreamList+658
    sta z:<A1TL5
    lda a:tileStreamList+664
    sta z:<A1TL6
    lda a:tileStreamList+666
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$65C0
    sta a:VMADDL
    lda a:tileStreamList+660
    sta z:<A1TL4
    lda a:tileStreamList+662
    sta z:<A1TL5
    lda a:tileStreamList+668
    sta z:<A1TL6
    lda a:tileStreamList+670
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19EFA
@loc_C19EF7:
    brl Sprite_StreamObject3EffectTiles
@loc_C19EFA:
    dex
    beq @loc_C19EF7
    lda #$6600
    sta a:VMADDL
    lda a:tileStreamList+672
    sta z:<A1TL4
    lda a:tileStreamList+674
    sta z:<A1TL5
    lda a:tileStreamList+680
    sta z:<A1TL6
    lda a:tileStreamList+682
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6700
    sta a:VMADDL
    lda a:tileStreamList+676
    sta z:<A1TL4
    lda a:tileStreamList+678
    sta z:<A1TL5
    lda a:tileStreamList+684
    sta z:<A1TL6
    lda a:tileStreamList+686
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19F55
@loc_C19F52:
    brl Sprite_StreamObject3EffectTiles
@loc_C19F55:
    dex
    beq @loc_C19F52
    lda #$6640
    sta a:VMADDL
    lda a:tileStreamList+688
    sta z:<A1TL4
    lda a:tileStreamList+690
    sta z:<A1TL5
    lda a:tileStreamList+696
    sta z:<A1TL6
    lda a:tileStreamList+698
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6740
    sta a:VMADDL
    lda a:tileStreamList+692
    sta z:<A1TL4
    lda a:tileStreamList+694
    sta z:<A1TL5
    lda a:tileStreamList+700
    sta z:<A1TL6
    lda a:tileStreamList+702
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN

Sprite_StreamObject3EffectTiles:
    lda f:actors+3*.sizeof(Actor)+Actor::effectPieceCount
    tax
    bne @loc_C19FB4
    brl @loc_C1A170
@loc_C19FB4:
    .a16
    lda #$6C80
    sta a:VMADDL
    lda a:tileStreamList+352
    sta z:<A1TL4
    lda a:tileStreamList+354
    sta z:<A1TL5
    lda a:tileStreamList+360
    sta z:<A1TL6
    lda a:tileStreamList+362
    sta z:<A1TL7
    lda #$207E
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$6D80
    sta a:VMADDL
    lda a:tileStreamList+356
    sta z:<A1TL4
    lda a:tileStreamList+358
    sta z:<A1TL5
    lda a:tileStreamList+364
    sta z:<A1TL6
    lda a:tileStreamList+366
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A00D
@loc_C1A00A:
    brl @loc_C1A170
@loc_C1A00D:
    dex
    beq @loc_C1A00A
    lda #$6CC0
    sta a:VMADDL
    lda a:tileStreamList+368
    sta z:<A1TL4
    lda a:tileStreamList+370
    sta z:<A1TL5
    lda a:tileStreamList+376
    sta z:<A1TL6
    lda a:tileStreamList+378
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6DC0
    sta a:VMADDL
    lda a:tileStreamList+372
    sta z:<A1TL4
    lda a:tileStreamList+374
    sta z:<A1TL5
    lda a:tileStreamList+380
    sta z:<A1TL6
    lda a:tileStreamList+382
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A068
@loc_C1A065:
    brl @loc_C1A170
@loc_C1A068:
    dex
    beq @loc_C1A065
    lda #$6E00
    sta a:VMADDL
    lda a:tileStreamList+384
    sta z:<A1TL4
    lda a:tileStreamList+386
    sta z:<A1TL5
    lda a:tileStreamList+392
    sta z:<A1TL6
    lda a:tileStreamList+394
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6F00
    sta a:VMADDL
    lda a:tileStreamList+388
    sta z:<A1TL4
    lda a:tileStreamList+390
    sta z:<A1TL5
    lda a:tileStreamList+396
    sta z:<A1TL6
    lda a:tileStreamList+398
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A0C3
@loc_C1A0C0:
    brl @loc_C1A170
@loc_C1A0C3:
    dex
    beq @loc_C1A0C0
    lda #$6E40
    sta a:VMADDL
    lda a:tileStreamList+400
    sta z:<A1TL4
    lda a:tileStreamList+402
    sta z:<A1TL5
    lda a:tileStreamList+408
    sta z:<A1TL6
    lda a:tileStreamList+410
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6F40
    sta a:VMADDL
    lda a:tileStreamList+404
    sta z:<A1TL4
    lda a:tileStreamList+406
    sta z:<A1TL5
    lda a:tileStreamList+412
    sta z:<A1TL6
    lda a:tileStreamList+414
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1A170
    dex
    beq @loc_C1A170
@loc_C1A11E:
    lda #$6E80
    sta a:VMADDL
    lda a:tileStreamList+416
    sta z:<A1TL4
    lda a:tileStreamList+418
    sta z:<A1TL5
    lda a:tileStreamList+424
    sta z:<A1TL6
    lda a:tileStreamList+426
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
    lda #$6F80
    sta a:VMADDL
    lda a:tileStreamList+420
    sta z:<A1TL4
    lda a:tileStreamList+422
    sta z:<A1TL5
    lda a:tileStreamList+428
    sta z:<A1TL6
    lda a:tileStreamList+430
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #$F0
    sty a:MDMAEN
@loc_C1A170:
    lda f:actors+1677
    tax
    beq @loc_C1A183
    and #$FF00
    sta f:actors+1677
    ldx #$04
    brl @loc_C1A11E
@loc_C1A183:
    pld
    rtl
