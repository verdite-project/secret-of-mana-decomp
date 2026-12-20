; engine/engine_c0f1ae.s
; C0:F1AE-C0:FFB0  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Party_BuildWeaponPiecesSlots12, Field_AnimateParty, Sprite_ParseFrame, Object_UpdateAll
.export Field_AnimateObjectsGroup1, Field_AnimateObjectsGroup2, Field_AnimateObjectsGroup3
.export SineQuarterTable

; Field phase task: weapon pieces of characters 1 and 2 (DB = $7E).
Party_BuildWeaponPiecesSlots12:
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$7E
    pha
    plb
    ldx #$0200
    jsr Actor_BuildWeaponPieces
    rep #$10
    ldx #$0400
    jsr Actor_BuildWeaponPieces
    plb
    rts

; Weapon pieces of character 0.
Party_BuildWeaponPiecesSlot0:
    rep #$30
    .a16
    .i16
    ldx #$0000
    jmp Actor_BuildWeaponPieces

; Builds the extra (weapon) sprite pieces of an actor from weaponPieceTable when the frame
; changed (frameChanged) or effectState asks for it; tiles go to VRAM $2000 + X * 8.
Actor_BuildWeaponPieces:
    sep #$20
    .a8
    rep #$10
    .i16
    stx z:spriteActor
    lda a:.loword(actors+47),x
    bne @loc_C0F21B
    lda a:.loword(actors+Actor::effectState),x
    beq @loc_C0F210
    bit z:mapEntityMode
    bmi @loc_C0F1E8
    cpx #$0600
    bcs @loc_C0F20C
@loc_C0F1E8:
    cmp #$20
    beq @loc_C0F21B
    jsl Effect_UpdateAnimation
    sep #$20
    lda #$D4
    sta z:spriteFramePtr+2
    lda a:.loword(actors+Actor::effectState),x
    and #$E0
    bpl @loc_C0F207
    dec z:spriteFramePtr+2
    cmp #$C0
    bcs @loc_C0F207
    lda #$D0
    sta z:spriteFramePtr+2
@loc_C0F207:
    lda a:.loword(actors+Actor::frameChanged),x
    bne @loc_C0F224
@loc_C0F20C:
    stz a:.loword(actors+Actor::frameChanged),x
    rts
@loc_C0F210:
    lda a:.loword(actors+Actor::status+1),x
    bit #$C5
    bne @loc_C0F21B
    bit z:mapEntityMode
    bpl @loc_C0F20C
@loc_C0F21B:
    lda a:.loword(actors+Actor::frameChanged),x
    beq @loc_C0F20C
    lda #$D4
    sta z:spriteFramePtr+2
@loc_C0F224:
    stz a:.loword(actors+Actor::frameChanged),x
    rep #$20
    .a16
    clc
    lda a:.loword(actors+Actor::weaponPieceTable),x
    adc a:.loword(actors+Actor::weaponPieceIndex),x
    sta z:spriteFramePtr
    lda [spriteFramePtr]
    sta z:spriteFramePtr
    txa
    asl a
    asl a
    asl a
    clc
    adc #$2000
    sta z:frameTileBase
    ldy a:.loword(actors+Actor::effectStreamPtr),x
    sep #$20
    .a8
    stz z:frameTileCount+1
    lda [spriteFramePtr]
    inc z:spriteFramePtr
    bne @loc_C0F24F
    inc z:spriteFramePtr+1
@loc_C0F24F:
    sta a:.loword(actors+Actor::weaponPieceHeader),x
    sta z:frameHeader
    asl a
    asl a
    sta z:weaponHeaderFlags
    lda z:frameHeader
    and #$0F
    sta a:.loword(actors+Actor::effectPieceCount),x
    bne @loc_C0F276
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$7F
    sta z:frameBaseHeight
    lda a:.loword(actors+Actor::frameFlags),x
    and #$C0
    sta z:frameFlipBits
    brl @loc_C0F409
@loc_C0F272:
    stz a:.loword(actors+Actor::effectPieceCount),x
    rts
@loc_C0F276:
    cmp #$0B
    bcs @loc_C0F272
    asl a
    asl a
    sta z:frameTileCount
    rep #$20
    .a16
    ldx z:frameTileCount
@loc_C0F282:
    lda [spriteFramePtr]
    bit #$0080
    bne @loc_C0F2A8
    inc z:spriteFramePtr
    xba
    and #$7F00
    cmp #$7F00
    bne @loc_C0F299
    lda #$CB00
    bra @loc_C0F29E
@loc_C0F299:
    lsr a
    lsr a
    lsr a
    adc z:frameTileBase
@loc_C0F29E:
    sta a:$0000,y
    iny
    iny
    dex
    bne @loc_C0F282
    beq @loc_C0F2F9
@loc_C0F2A8:
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    bit #$0040
    beq @loc_C0F2D2
    pha
    and #$003F
    sta z:frameTileRun
    pla
    and #$7F00
    lsr a
    lsr a
    lsr a
    adc z:frameTileBase
@loc_C0F2C0:
    sta a:$0000,y
    iny
    iny
    dex
    beq @loc_C0F2F9
    dec z:frameTileRun
    bmi @loc_C0F282
    clc
    adc #$0020
    bra @loc_C0F2C0
@loc_C0F2D2:
    pha
    and #$003F
    sta z:frameTileRun
    pla
    and #$7F00
    cmp #$7F00
    bne @loc_C0F2E6
    lda #$CB00
    bra @loc_C0F2EB
@loc_C0F2E6:
    lsr a
    lsr a
    lsr a
    adc z:frameTileBase
@loc_C0F2EB:
    sta a:$0000,y
    iny
    iny
    dex
    beq @loc_C0F2F9
    dec z:frameTileRun
    bpl @loc_C0F2EB
    bmi @loc_C0F282
@loc_C0F2F9:
    rep #$30
    ldx z:spriteActor
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$000F
    tay
    sta z:ram_7E0006
    lda a:.loword(actors+Actor::frameFlags),x
    and #$00C0
    sta z:frameFlipBits
    lda a:.loword(actors+134),x
    sta z:framePieceTile
    sep #$20
    .a8
    lda a:.loword(actors+147),x
    and #$30
    ora z:framePieceTile+1
    sta z:framePieceTile+1
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$7F
    sta z:frameBaseHeight
    lda a:.loword(actors+Actor::weaponOffset),x
    bne @loc_C0F32E
    sta z:weaponOffsetX
    bra @loc_C0F344
@loc_C0F32E:
    pha
    and #$0F
    cmp #$08
    bcc @loc_C0F337
    ora #$F0
@loc_C0F337:
    sta z:weaponOffsetX
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @loc_C0F344
    ora #$F0
@loc_C0F344:
    sta z:weaponOffsetY
    lda a:.loword(actors+Actor::effectState),x
    beq @loc_C0F381
    pha
    lda #$30
    tsb z:framePieceTile+1
    pla
    cmp #$E0
    bne @loc_C0F36D
    lda a:.loword(actors+272),x
    cmp #$04
    bne @loc_C0F365
    rep #$20
    .a16
    txa
    lsr a
    ora a:.loword(actors+284),x
    bra @loc_C0F369
@loc_C0F365:
    rep #$20
    txa
    lsr a
@loc_C0F369:
    tax
    brl Actor_DecodeWeaponPieces
@loc_C0F36D:
    .a8
    cmp #$C0
    bne @loc_C0F381
    bit z:weaponHeaderFlags
    bpl @loc_C0F381
    lda a:.loword(actors+272),x
    cmp #$05
    bne @loc_C0F381
    jsl Actor_BuildSwingArc
    rts
@loc_C0F381:
    rep #$20
    .a16
    lda [spriteFramePtr]
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    sep #$20
    .a8
    xba
    asl a
    ror z:weaponOffsetSigns
    xba
    asl a
    ror z:weaponOffsetSigns
    cmp #$80
    bcc @loc_C0F3A5
    bit z:weaponHeaderFlags
    bvs @loc_C0F39C
    ror a
@loc_C0F39C:
    clc
    adc z:weaponOffsetY
    bit z:frameFlipBits
    bmi @loc_C0F3B1
    bpl @loc_C0F3B6
@loc_C0F3A5:
    bit z:weaponHeaderFlags
    bvs @loc_C0F3AA
    lsr a
@loc_C0F3AA:
    clc
    adc z:weaponOffsetY
    bit z:frameFlipBits
    bpl @loc_C0F3B6
@loc_C0F3B1:
    clc
    adc #$0F
    eor #$FF
@loc_C0F3B6:
    xba
    bpl @loc_C0F3C8
    bit z:weaponHeaderFlags
    bvs @loc_C0F3BF
    sec
    ror a
@loc_C0F3BF:
    clc
    adc z:weaponOffsetX
    bit z:frameFlipBits
    bvs @loc_C0F3D4
    bvc @loc_C0F3D9
@loc_C0F3C8:
    bit z:weaponHeaderFlags
    bvs @loc_C0F3CD
    lsr a
@loc_C0F3CD:
    clc
    adc z:weaponOffsetX
    bit z:frameFlipBits
    bvc @loc_C0F3D9
@loc_C0F3D4:
    clc
    adc #$0F
    eor #$FF
@loc_C0F3D9:
    rep #$20
    .a16
    sta a:.loword(actors+Actor::effectPieces),x
    sep #$20
    .a8
    lda z:weaponOffsetSigns
    eor z:frameFlipBits
    and #$C0
    ora z:framePieceTile+1
    sta a:.loword(actors+Actor::effectPieces+3),x
    lda z:framePieceTile
    sta a:.loword(actors+Actor::effectPieces+2),x
    clc
    adc #$02
    bit #$10
    beq @loc_C0F3FD
    adc #$10
    bcc @loc_C0F3FD
    inc z:framePieceTile+1
@loc_C0F3FD:
    sta z:framePieceTile
    inx
    inx
    inx
    inx
    dey
    beq @loc_C0F409
    brl @loc_C0F381
@loc_C0F409:
    sep #$20
    ldx z:spriteActor
    lda a:.loword(actors+Actor::effectState),x
    beq @loc_C0F42C
    cmp #$C0
    bne @loc_C0F423
    stz a:.loword(actors+276),x
    bit z:weaponHeaderFlags
    bpl @loc_C0F423
    jsl Sprite_StartPieceMorph
    sep #$20
@loc_C0F423:
    lda #$00
    sta a:.loword(actors+Actor::weaponBoxSize),x
    sta a:.loword(actors+Actor::weaponBoxSize+1),x
    rts
@loc_C0F42C:
    bit z:frameHeader
    bvc @loc_C0F423
    ldy #$0001
    lda #$10
    bit z:frameHeader
    beq @loc_C0F460
    lda [spriteFramePtr]
    bit z:frameFlipBits
    bpl @loc_C0F442
    eor #$FF
    inc a
@loc_C0F442:
    sec
    sbc z:frameBaseHeight
    sbc a:.loword(actors+Actor::height),x
    bvc @loc_C0F44C
    lda #$80
@loc_C0F44C:
    sta a:.loword(actors+Actor::weaponBoxOffset+1),x
    lda [spriteFramePtr],y
    bit z:frameFlipBits
    bvc @loc_C0F458
    eor #$FF
    inc a
@loc_C0F458:
    sta a:.loword(actors+Actor::weaponBoxOffset),x
    iny
    lda [spriteFramePtr],y
    bra @loc_C0F49A
@loc_C0F460:
    lda [spriteFramePtr]
    pha
    and #$0F
    cmp #$08
    bcc @loc_C0F46B
    ora #$F0
@loc_C0F46B:
    asl a
    asl a
    bit z:frameFlipBits
    bvc @loc_C0F474
    eor #$FF
    inc a
@loc_C0F474:
    sta a:.loword(actors+Actor::weaponBoxOffset),x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @loc_C0F482
    ora #$F0
@loc_C0F482:
    asl a
    asl a
    bit z:frameFlipBits
    bpl @loc_C0F48B
    eor #$FF
    inc a
@loc_C0F48B:
    sec
    sbc z:frameBaseHeight
    sbc a:.loword(actors+Actor::height),x
    bvc @loc_C0F495
    lda #$80
@loc_C0F495:
    sta a:.loword(actors+Actor::weaponBoxOffset+1),x
    lda [spriteFramePtr],y
@loc_C0F49A:
    pha
    and #$0F
    asl a
    asl a
    sta a:.loword(actors+Actor::weaponBoxSize),x
    pla
    lsr a
    lsr a
    and #$3C
    sta a:.loword(actors+Actor::weaponBoxSize+1),x
    rts

; Field phase task: animates character 0 (DB = $7E).
Field_AnimateParty:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$10
    .i16
    ldx #$0000
    jsr Actor_UpdateAnimation
    ldx #$0200
    jsr Actor_UpdateAnimation
    ldx #$0400
    jsr Actor_UpdateAnimation
    jsr Party_BuildWeaponPiecesSlot0
    plb
    rts

; Runs an actor's animation script one frame. Looks the script up again when facing /
; animId differ from animKey (see docs/formats/animation-scripts.md), else waits animDelay.
Actor_UpdateAnimation:
    rep #$10
    .i16
    stx z:spriteActor
    sep #$20
    .a8
    bit z:partyScriptControl
    bvs @loc_C0F4E2
    lda a:.loword(actors+Actor::slotState),x
    bne @loc_C0F4E3
    cpx #$0600
    bcc @loc_C0F4E2
    jmp Entity_SpawnScrolledIn
@loc_C0F4E2:
    rts
@loc_C0F4E3:
    bmi @loc_C0F4FB
    lda a:.loword(actors+67),x
    beq @loc_C0F4FB
    bmi @loc_C0F4FB
    pha
    phx
    jsr Entity_SpawnScrolledIn
    plx
    sep #$20
    pla
    cmp a:.loword(actors+67),x
    beq @loc_C0F4FB
    rts
@loc_C0F4FB:
    lda a:.loword(actors+Actor::animStepActive),x
    beq @loc_C0F509
    dec a
    sta a:.loword(actors+Actor::animStepActive),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
@loc_C0F509:
    jsl Actor_UpdateCombatIfActive
    sep #$20
    lda a:.loword(actors+Actor::effectState),x
    bmi @loc_C0F4E2
    lda a:.loword(actors+Actor::controllerMask),x
    ora a:.loword(actors+Actor::actionKind),x
    ora a:.loword(actors+Actor::effectState),x
    bne Actor_RunAnimScript
    lda a:.loword(actors+Actor::moveTimer),x
    ora a:.loword(actors+100),x
    ora a:.loword(actors+98),x
    bne Actor_RunAnimScript
    jsr Actor_RunAiIfIdle

; Reads script bytes from animScriptPos until a frame entry is shown.
Actor_RunAnimScript:
    rep #$20
    .a16
    lda #$00D1
    sta z:animTableEntryPtr+2
    lda a:.loword(actors+Actor::facing),x
    cmp a:.loword(actors+Actor::animKey),x
    sta a:.loword(actors+Actor::animKey),x
    sep #$20
    .a8
    beq @loc_C0F590
    stz a:.loword(actors+Actor::animCallActive),x
    stz a:.loword(actors+54),x
    stz a:.loword(actors+Actor::struckMask),x
    and #$0F
    sta z:animFacingIndex
    stz z:ram_7E0004
    lda a:.loword(actors+Actor::actionKind),x
    beq @loc_C0F574
    stz a:.loword(actors+19),x
    xba
    bpl @loc_C0F562
    rep #$20
    .a16
    and #$007F
    bra @loc_C0F57A
@loc_C0F562:
    rep #$20
    and #$007F
    sta z:animTableEntryPtr
    asl a
    adc z:animTableEntryPtr
    adc z:animFacingIndex
    asl a
    adc a:.loword(actors+Actor::attackAnimTable),x
    bra @loc_C0F585
@loc_C0F574:
    rep #$20
    xba
    and #$00FF
@loc_C0F57A:
    sta z:animTableEntryPtr
    asl a
    adc z:animTableEntryPtr
    adc z:animFacingIndex
    asl a
    adc a:.loword(actors+Actor::typeRecord+5),x
@loc_C0F585:
    sta z:animTableEntryPtr
    lda [animTableEntryPtr]
    sta a:.loword(actors+Actor::animScriptStart),x
    sta z:animScriptPtr
    bra @loc_C0F5A1
@loc_C0F590:
    lda a:.loword(actors+Actor::animDelay),x
    beq @loc_C0F59A
    dec a
    sta a:.loword(actors+Actor::animDelay),x
    rts
@loc_C0F59A:
    rep #$20
    lda a:.loword(actors+Actor::animScriptPos),x
    sta z:animScriptPtr
@loc_C0F5A1:
    sep #$20
    .a8
    lda [animScriptPtr]
    bpl @loc_C0F5AC
    jsr AnimScript_Run
    bcs @loc_C0F5A1
@loc_C0F5AC:
    rep #$20
    .a16
    lda z:animScriptPtr
    inc a
    inc a
    sta a:.loword(actors+Actor::animScriptPos),x
    sep #$20
    .a8
    inc a:.loword(actors+Actor::frameChanged),x
    lda a:.loword(actors+Actor::facing),x
    asl a
    rep #$20
    .a16
    lda [animScriptPtr]
    sep #$20
    .a8
    bcc @loc_C0F5C8
    eor #$20
@loc_C0F5C8:
    pha
    asl a
    sta a:.loword(actors+Actor::frameFlags),x
    pla
    and #$07
    cmp #$04
    bcc @loc_C0F5DB
    and #$03
    sta a:.loword(actors+Actor::shadowSize),x
    lda #$00
@loc_C0F5DB:
    sta a:.loword(actors+Actor::animDelay),x
    lda #$D1
    sta z:animWeaponOffsetPtr+2
    lda a:.loword(actors+Actor::animStepActive),x
    beq @loc_C0F5EB
    lda a:.loword(actors+Actor::animStep),x
    xba
@loc_C0F5EB:
    xba
    rep #$20
    .a16
    and #$00FF
    pha
    asl a
    sta a:.loword(actors+Actor::weaponPieceIndex),x
    clc
    adc a:.loword(actors+Actor::animListPtr),x
    sta z:animStepPtr
    pla
    clc
    adc a:.loword(actors+Actor::typeRecord+14),x
    sta z:animWeaponOffsetPtr
    lda [animStepPtr]
    pha
    xba
    and #$00FF
    asl a
    sta z:animFrameEntry
    pla
    sep #$20
    .a8
    and #$C0
    xba
    lda a:.loword(actors+Actor::animStepActive),x
    cmp #$01
    xba
    bcs @loc_C0F61E
    eor a:.loword(actors+Actor::frameFlags),x
@loc_C0F61E:
    sta a:.loword(actors+Actor::frameFlip),x
    lda #$00
    .i16
    cpx #$0000
    beq @loc_C0F62F
    cpx #$0600
    bcs @loc_C0F62F
    lda [animWeaponOffsetPtr]
@loc_C0F62F:
    sta a:.loword(actors+Actor::weaponOffset),x
    lda a:.loword(actors+Actor::frameBank),x
    sta z:animFrameEntry+2
    sta z:spriteFramePtr+2
    rep #$20
    .a16
    lda a:.loword(actors+Actor::typeRecord+2),x
    clc
    adc z:animFrameEntry
    sta z:animFrameEntry
    lda [animFrameEntry]

; Parses a sprite frame record into pieces for OAM and tile streaming (framePieceCount).
Sprite_ParseFrame:
    rep #$20
    .a16
    ldx z:spriteActor
    sta z:spriteFramePtr
    lda a:.loword(actors+Actor::tileBase),x
    sta z:frameTileBase
    ldy a:.loword(actors+110),x
    sep #$20
    .a8
    stz z:frameTileCount+1
    lda [spriteFramePtr]
    sta z:frameHeader
    and #$0F
    bne @loc_C0F661
    lda #$01
@loc_C0F661:
    sta a:.loword(actors+Actor::framePieceCount),x
    asl a
    asl a
    sta z:frameTileCount
    rep #$20
    .a16
    inc z:spriteFramePtr
    ldx z:frameTileCount
@loc_C0F66E:
    lda [spriteFramePtr]
    bmi @loc_C0F686
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    and #$3FF0
    asl a
    adc z:frameTileBase
    sta a:$0000,y
    iny
    iny
    dex
    bne @loc_C0F66E
    beq @loc_C0F6C0
@loc_C0F686:
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    pha
    and #$000F
    sta z:frameTileRun
    pla
    asl a
    bpl @loc_C0F6AC
    and #$7FE0
    clc
    adc z:frameTileBase
@loc_C0F69A:
    sta a:$0000,y
    iny
    iny
    dex
    beq @loc_C0F6C0
    dec z:frameTileRun
    bmi @loc_C0F66E
    clc
    adc #$0020
    bra @loc_C0F69A
@loc_C0F6AC:
    and #$7FE0
    clc
    adc z:frameTileBase
@loc_C0F6B2:
    sta a:$0000,y
    iny
    iny
    dex
    beq @loc_C0F6C0
    dec z:frameTileRun
    bpl @loc_C0F6B2
    bmi @loc_C0F66E
@loc_C0F6C0:
    rep #$30
    .i16
    ldx z:spriteActor
    lda a:.loword(actors+Actor::framePieceCount),x
    and #$000F
    tay
    sta z:ram_7E0006
    lda a:.loword(actors+138),x
    sta z:framePieceTile
    sep #$20
    .a8
    stz z:ram_7E0001
    lda a:.loword(actors+142),x
    beq @loc_C0F6F6
    cmp #$04
    bcs @loc_C0F6EA
    sec
    ror z:ram_7E0001
    cmp #$02
    beq @loc_C0F6F6
    lda #$30
    bra @loc_C0F6F2
@loc_C0F6EA:
    and #$03
    asl a
    asl a
    asl a
    asl a
    eor #$20
@loc_C0F6F2:
    eor z:framePieceTile+1
    sta z:framePieceTile+1
@loc_C0F6F6:
    lda a:.loword(actors+Actor::frameFlip),x
    and #$C0
    sta z:frameFlipBits
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$7F
    sta z:frameBaseHeight
@loc_C0F704:
    rep #$20
    .a16
    lda [spriteFramePtr]
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    sep #$20
    .a8
    xba
    asl a
    ror z:frameOffsetSigns
    xba
    asl a
    ror z:frameOffsetSigns
    cmp #$80
    bcc @loc_C0F721
    ror a
    bit z:frameFlipBits
    bmi @loc_C0F726
    bpl @loc_C0F72B
@loc_C0F721:
    lsr a
    bit z:frameFlipBits
    bpl @loc_C0F72B
@loc_C0F726:
    clc
    adc #$0F
    eor #$FF
@loc_C0F72B:
    xba
    bpl @loc_C0F736
    sec
    ror a
    bit z:frameFlipBits
    bvs @loc_C0F73B
    bvc @loc_C0F740
@loc_C0F736:
    lsr a
    bit z:frameFlipBits
    bvc @loc_C0F740
@loc_C0F73B:
    clc
    adc #$0F
    eor #$FF
@loc_C0F740:
    rep #$20
    .a16
    sta a:.loword(actors+144),x
    sep #$20
    .a8
    lda z:frameOffsetSigns
    bpl @loc_C0F75A
    bit z:ram_7E0001
    bpl @loc_C0F75A
    and #$40
    eor z:frameFlipBits
    ora z:framePieceTile+1
    clc
    adc #$10
    bra @loc_C0F760
@loc_C0F75A:
    and #$40
    eor z:frameFlipBits
    ora z:framePieceTile+1
@loc_C0F760:
    sta a:.loword(actors+147),x
    lda z:framePieceTile
    sta a:.loword(actors+146),x
    clc
    adc #$02
    bit #$10
    beq @loc_C0F775
    adc #$10
    bcc @loc_C0F775
    inc z:framePieceTile+1
@loc_C0F775:
    sta z:framePieceTile
    inx
    inx
    inx
    inx
    dey
    beq @loc_C0F781
    brl @loc_C0F704
@loc_C0F781:
    sep #$20
    bit z:mapEntityMode
    bmi @loc_C0F788
    rts
@loc_C0F788:
    ldx z:spriteActor
    lda #$60
    bit z:frameHeader
    bne @loc_C0F79C
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(actors+Actor::hurtBoxSize),x
    sta a:.loword(actors+Actor::guardBoxSize),x
    rts
@loc_C0F79C:
    ldy #$0000
    .a8
    lda #$40
    bit z:frameHeader
    beq @loc_C0F822
    lda #$10
    bit z:frameHeader
    beq @loc_C0F7D4
    lda [spriteFramePtr],y
    bit z:frameFlipBits
    bpl @loc_C0F7B4
    eor #$FF
    inc a
@loc_C0F7B4:
    iny
    sec
    sbc z:frameBaseHeight
    sbc a:.loword(actors+Actor::height),x
    bvc @loc_C0F7BF
    lda #$80
@loc_C0F7BF:
    sta a:.loword(actors+Actor::hurtBoxOffset+1),x
    lda [spriteFramePtr],y
    bit z:frameFlipBits
    bvc @loc_C0F7CB
    eor #$FF
    inc a
@loc_C0F7CB:
    iny
    sta a:.loword(actors+Actor::hurtBoxOffset),x
    lda [spriteFramePtr],y
    iny
    bra @loc_C0F810
@loc_C0F7D4:
    lda [spriteFramePtr],y
    iny
    pha
    and #$0F
    cmp #$08
    bcc @loc_C0F7E0
    ora #$F0
@loc_C0F7E0:
    asl a
    asl a
    bit z:frameFlipBits
    bvc @loc_C0F7E9
    eor #$FF
    inc a
@loc_C0F7E9:
    sta a:.loword(actors+Actor::hurtBoxOffset),x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @loc_C0F7F7
    ora #$F0
@loc_C0F7F7:
    asl a
    asl a
    bit z:frameFlipBits
    bpl @loc_C0F800
    eor #$FF
    inc a
@loc_C0F800:
    sec
    sbc z:frameBaseHeight
    sbc a:.loword(actors+Actor::height),x
    bvc @loc_C0F80A
    lda #$80
@loc_C0F80A:
    sta a:.loword(actors+Actor::hurtBoxOffset+1),x
    lda [spriteFramePtr],y
    iny
@loc_C0F810:
    pha
    and #$0F
    asl a
    asl a
    sta a:.loword(actors+Actor::hurtBoxSize),x
    pla
    lsr a
    lsr a
    and #$3C
    sta a:.loword(actors+Actor::hurtBoxSize+1),x
    bra @loc_C0F82A
@loc_C0F822:
    lda #$00
    sta a:.loword(actors+Actor::hurtBoxSize),x
    sta a:.loword(actors+Actor::hurtBoxSize+1),x
@loc_C0F82A:
    lda #$20
    bit z:frameHeader
    bne @loc_C0F839
    lda #$00
    sta a:.loword(actors+Actor::guardBoxSize),x
    sta a:.loword(actors+Actor::guardBoxSize+1),x
    rts
@loc_C0F839:
    lda #$10
    bit z:frameHeader
    beq @loc_C0F867
    lda [spriteFramePtr],y
    bit z:frameFlipBits
    bpl @loc_C0F848
    eor #$FF
    inc a
@loc_C0F848:
    iny
    sec
    sbc z:frameBaseHeight
    sbc a:.loword(actors+Actor::height),x
    bvc @loc_C0F853
    lda #$80
@loc_C0F853:
    sta a:.loword(actors+Actor::guardBoxOffset+1),x
    lda [spriteFramePtr],y
    bit z:frameFlipBits
    bvc @loc_C0F85F
    eor #$FF
    inc a
@loc_C0F85F:
    iny
    sta a:.loword(actors+Actor::guardBoxOffset),x
    lda [spriteFramePtr],y
    bra @loc_C0F8A2
@loc_C0F867:
    lda [spriteFramePtr],y
    iny
    pha
    and #$0F
    cmp #$08
    bcc @loc_C0F873
    ora #$F0
@loc_C0F873:
    asl a
    asl a
    bit z:frameFlipBits
    bvc @loc_C0F87C
    eor #$FF
    inc a
@loc_C0F87C:
    sta a:.loword(actors+Actor::guardBoxOffset),x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @loc_C0F88A
    ora #$F0
@loc_C0F88A:
    asl a
    asl a
    bit z:frameFlipBits
    bpl @loc_C0F893
    eor #$FF
    inc a
@loc_C0F893:
    sec
    sbc z:frameBaseHeight
    sbc a:.loword(actors+Actor::height),x
    bvc @loc_C0F89D
    lda #$80
@loc_C0F89D:
    sta a:.loword(actors+Actor::guardBoxOffset+1),x
    lda [spriteFramePtr],y
@loc_C0F8A2:
    pha
    and #$0F
    asl a
    asl a
    sta a:.loword(actors+Actor::guardBoxSize),x
    pla
    lsr a
    lsr a
    and #$3C
    sta a:.loword(actors+Actor::guardBoxSize+1),x
    rts

; Runs the AI when the actor is idle at the end of an animation.
Actor_RunAiIfIdle:
    sep #$20
    .a8
    lda z:bg3SceneState
    ora z:mapChangeState
    ora z:partyScriptControl
    bne @loc_C0F8ED
    lda z:mapChangeFlags
    and #$04
    bne @loc_C0F8ED
    lda a:.loword(actors+Actor::slotState),x
    bmi @loc_C0F8ED
    .i16
    cpx #$0600
    bcs @loc_C0F8E0
    lda a:.loword(actors+Actor::hideTimer),x
    bne @loc_C0F8ED
    lda a:.loword(actors+Actor::status+1),x
    bmi @loc_C0F8ED
    bit z:eventGatherPending
    bpl @loc_C0F8E9
    stz a:.loword(actors+103),x
    bra @loc_C0F8ED
@loc_C0F8E0:
    lda a:.loword(actors+Actor::entityFlags),x
    bmi @loc_C0F8ED
    cpx z:eventOtherActor
    beq @loc_C0F8ED
@loc_C0F8E9:
    jsl Ai_RunAndApplyAction
@loc_C0F8ED:
    rts

; Forces a new script lookup (animKey = $FF) and goes back to the lookup.
AnimScript_Restart:
    sep #$20
    .a8
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    lda a:.loword(actors+Actor::controllerMask),x
    ora a:.loword(actors+Actor::effectState),x
    bne @loc_C0F905
    lda a:.loword(actors+100),x
    bpl @loc_C0F905
    jsr Actor_RunAiIfIdle
@loc_C0F905:
    rep #$20
    .a16
    pla
    jmp Actor_RunAnimScript

; Animation-script command interpreter. In: A = command byte (>= $80), X = actor,
; [$00] = script. $FB-$FF here, $80-$FA through the AnimScript_Cmd* handlers in engine_6.
; Out: carry set = read the next byte, clear = stop for this frame.
AnimScript_Run:
    .a8
    cmp #$FF
    bne @notEnd
    lda #$00
    sta a:.loword(actors+Actor::animDelay),x
    lda a:.loword(actors+Actor::animCallActive),x
    beq @endNoCall
    stz a:.loword(actors+Actor::animCallActive),x
    rep #$20
    .a16
    lda a:.loword(actors+Actor::animReturnPos),x
    sta z:animScriptPtr
    sec
    rts
@endNoCall:
    lda a:.loword(actors+Actor::actionKind),x
    beq AnimScript_Restart
    bpl @checkActionKind
    stz a:.loword(actors+Actor::chargeGauge),x
    stz a:.loword(actors+Actor::chargeGauge+1),x
@endAttack:
    lda a:.loword(actors+Actor::weaponTrailActive),x
    bne @endAction
    stz a:.loword(actors+Actor::attackLevel),x
    .a8
    lda #$64
    sec
    sbc a:.loword(actors+Actor::agility),x
    lsr a
    clc
    adc #$32
    sta a:.loword(actors+Actor::attackRecoveryTimer),x
    bra @endAction
@checkActionKind:
    cmp #$20
    beq @endAttack
    cmp #$30
    bne @endAction
    lda z:eventState
    bne @restartScript
@endAction:
    stz a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::animId),x
    stz a:.loword(actors+Actor::animStepActive),x
    stz a:.loword(actors+Actor::scriptedActionPending),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    stz a:.loword(actors+Actor::zSpeed),x
    brl AnimScript_Restart
@restartScript:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::animScriptStart),x
    sta z:animScriptPtr
    sec
    rts
@notEnd:
    .a8
    cmp #$FE
    bne @notHold
    lda a:.loword(actors+Actor::status),x
    and #$7B
    bne @holdHere
@continue:
    rep #$20
    .a16
    inc z:animScriptPtr
    sec
    rts
@notHold:
    .a8
    cmp #$FB
    bcc @delegate
    bne @notTrail
    jsl WeaponTrail_Start
    bra @continue
@notTrail:
    cmp #$FC
    bne @notWaitState
    lda a:.loword(actors+Actor::effectState),x
    and #$40
    bne @holdHere
    lda a:.loword(actors+Actor::status),x
    and #$03
    bne @holdHere
    bra @continue
@holdHere:
    rep #$20
    .a16
    lda z:animScriptPtr
    sta a:.loword(actors+Actor::animScriptPos),x
    pla
    rts
@notWaitState:
    lda a:.loword(actors+Actor::effectState),x
    beq @continue
    .a8
    cmp #$20
    bne @holdHere
    rep #$20
    .a16
    lda z:animScriptPtr
    sta a:.loword(actors+Actor::animScriptPos),x
    pla
    jsl Spell_StartEffect
    rts
@delegate:
    .a8
    cmp #$B0
    bcs @loc_C0F9D7
    jsl AnimScript_Cmd1Byte
    sep #$20
    lda a:.loword(actors+Actor::slotState),x
    beq @holdHere
    sec
    rts
@loc_C0F9D7:
    cmp #$F0
    bcs @loc_C0F9E1
    jsl AnimScript_Cmd2Byte
    sec
    rts
@loc_C0F9E1:
    cmp #$F8
    bcs @loc_C0F9EB
    jsl AnimScript_Cmd3Byte
    sec
    rts
@loc_C0F9EB:
    jsl AnimScript_Cmd4Byte
    sec
    rts

; Decodes a weapon piece list (2-byte coordinates, half scale unless $05 bit 6, mirrored
; by the $02 flip bits) into the actor's piece buffer.
Actor_DecodeWeaponPieces:
    rep #$20
    .a16
    lda [spriteFramePtr]
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    sep #$20
    .a8
    xba
    asl a
    ror z:weaponOffsetSigns
    xba
    asl a
    ror z:weaponOffsetSigns
    cmp #$80
    bcc @loc_C0FA15
    bit z:weaponHeaderFlags
    bvs @loc_C0FA0C
    ror a
@loc_C0FA0C:
    clc
    adc z:weaponOffsetY
    bit z:frameFlipBits
    bmi @loc_C0FA21
    bpl @loc_C0FA26
@loc_C0FA15:
    bit z:weaponHeaderFlags
    bvs @loc_C0FA1A
    lsr a
@loc_C0FA1A:
    clc
    adc z:weaponOffsetY
    bit z:frameFlipBits
    bpl @loc_C0FA26
@loc_C0FA21:
    clc
    adc #$0F
    eor #$FF
@loc_C0FA26:
    xba
    bpl @loc_C0FA38
    bit z:weaponHeaderFlags
    bvs @loc_C0FA2F
    sec
    ror a
@loc_C0FA2F:
    clc
    adc z:weaponOffsetX
    bit z:frameFlipBits
    bvs @loc_C0FA44
    bvc @loc_C0FA49
@loc_C0FA38:
    bit z:weaponHeaderFlags
    bvs @loc_C0FA3D
    lsr a
@loc_C0FA3D:
    clc
    adc z:weaponOffsetX
    bit z:frameFlipBits
    bvc @loc_C0FA49
@loc_C0FA44:
    clc
    adc #$0F
    eor #$FF
@loc_C0FA49:
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers),x
    sep #$20
    .a8
    lda z:weaponOffsetSigns
    eor z:frameFlipBits
    and #$C0
    ora z:framePieceTile+1
    sta a:.loword(spritePieceBuffers+3),x
    lda z:framePieceTile
    sta a:.loword(spritePieceBuffers+2),x
    clc
    adc #$02
    bit #$10
    beq @loc_C0FA6D
    adc #$10
    bcc @loc_C0FA6D
    inc z:framePieceTile+1
@loc_C0FA6D:
    sta z:framePieceTile
    inx
    inx
    inx
    inx
    dey
    beq @loc_C0FA79
    brl Actor_DecodeWeaponPieces
@loc_C0FA79:
    ldx z:spriteActor
    sep #$20
    lda a:.loword(actors+272),x
    cmp #$04
    beq @loc_C0FA87
    brl @loc_C0FB83
@loc_C0FA87:
    lda a:.loword(actors+Actor::effectPieceCount),x
    asl a
    asl a
    sta a:.loword(actors+275),x
    rep #$20
    .a16
    and #$007F
    sta z:pieceCopyLeft
    phx
    txa
    lsr a
    sta z:pieceBufferSlot
    ldy a:.loword(actors+Actor::effectStreamPtr),x
    lda a:.loword(actors+284),x
    asl a
    ora z:pieceBufferSlot
    tax
@loc_C0FAA5:
    lda a:$0000,y
    sta a:.loword(spritePieceBuffers+96),x
    inx
    inx
    iny
    iny
    dec z:pieceCopyLeft
    bne @loc_C0FAA5
    plx
    phx
    lda a:.loword(actors+291),x
    and #$007F
    sta z:pieceCopyLeft
    lda a:.loword(actors+300),x
    asl a
    ora z:pieceBufferSlot
    tax
@loc_C0FAC4:
    lda a:.loword(spritePieceBuffers+96),x
    sta a:$0000,y
    iny
    iny
    inx
    inx
    dec z:pieceCopyLeft
    bne @loc_C0FAC4
    plx
    phx
    lda a:.loword(actors+307),x
    and #$007F
    sta z:pieceCopyLeft
    lda a:.loword(actors+316),x
    asl a
    ora z:pieceBufferSlot
    tax
@loc_C0FAE3:
    lda a:.loword(spritePieceBuffers+96),x
    sta a:$0000,y
    iny
    iny
    inx
    inx
    dec z:pieceCopyLeft
    bne @loc_C0FAE3
    plx
    sep #$20
    .a8
    lda a:.loword(actors+275),x
    clc
    adc a:.loword(actors+291),x
    adc a:.loword(actors+307),x
    lsr a
    lsr a
    sta a:.loword(actors+Actor::effectPieceCount),x
    rep #$20
    .a16
    lda a:.loword(actors+275),x
    and #$007F
    dec a
    dec a
    clc
    adc a:.loword(actors+284),x
    ora z:pieceBufferSlot
    tay
    lda a:.loword(spritePieceBuffers),y
    and #$01FF
    sta z:pieceNextTile
    lda a:.loword(actors+291),x
    and #$007F
    lsr a
    lsr a
    sta z:pieceCopyLeft
    lda a:.loword(actors+300),x
    ora z:pieceBufferSlot
    tay
@loc_C0FB2C:
    lda z:pieceNextTile
    clc
    adc #$0002
    bit #$0010
    beq @loc_C0FB3A
    adc #$0010
@loc_C0FB3A:
    sta z:pieceNextTile
    lda a:.loword(spritePieceBuffers+2),y
    and #$FE00
    ora z:pieceNextTile
    sta a:.loword(spritePieceBuffers+2),y
    iny
    iny
    iny
    iny
    dec z:pieceCopyLeft
    bne @loc_C0FB2C
    lda a:.loword(actors+307),x
    and #$007F
    lsr a
    lsr a
    sta z:pieceCopyLeft
    lda a:.loword(actors+316),x
    ora z:pieceBufferSlot
    tay
@loc_C0FB5F:
    lda z:pieceNextTile
    clc
    adc #$0002
    bit #$0010
    beq @loc_C0FB6D
    adc #$0010
@loc_C0FB6D:
    sta z:pieceNextTile
    lda a:.loword(spritePieceBuffers+2),y
    and #$FE00
    ora z:pieceNextTile
    sta a:.loword(spritePieceBuffers+2),y
    iny
    iny
    iny
    iny
    dec z:pieceCopyLeft
    bne @loc_C0FB5F
@loc_C0FB82:
    rts
@loc_C0FB83:
    bcs @loc_C0FB8E
    .a8
    cmp #$01
    beq @loc_C0FB82
    jsl Sprite_BuildMirroredPieces
    rts
@loc_C0FB8E:
    rts

; Updates every object slot (Object_UpdateOne).
Object_UpdateAll:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$0A00
    bit z:mapEntityMode
    bmi @loc_C0FB9D
    ldx #$1600
@loc_C0FB9D:
    phx
    jsr Object_UpdateOne
    rep #$30
    .a16
    plx
    txa
    sec
    sbc #$0200
    tax
    cpx #$0600
    bcs @loc_C0FB9D

Object_UpdateAllDone:
    rts

; Updates one object: weapon trails, palette cycles, Effect_UpdateMotion, despawn test.
; In: X = actor.
Object_UpdateOne:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    bmi Object_UpdateAllDone
    beq Object_UpdateAllDone
    bit z:mapEntityMode
    bpl @loc_C0FBEF
    bit z:objectSetupMode
    bmi @loc_C0FBDD
    lda a:.loword(actors+Actor::weaponTrailActive),x
    beq @loc_C0FBCA
    jsl WeaponTrail_UpdateAll
@loc_C0FBCA:
    sep #$20
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    beq @loc_C0FBD5
    dec a
    sta a:.loword(actors+Actor::attackRecoveryTimer),x
@loc_C0FBD5:
    lda a:.loword(actors+Actor::colorCycle),x
    bpl @loc_C0FBDD
    jsr Actor_StepPaletteCycle
@loc_C0FBDD:
    lda a:.loword(actors+Actor::colorCycle2),x
    bpl @loc_C0FBE5
    jsr Actor_StepPaletteCycle2
@loc_C0FBE5:
    lda a:.loword(actors+Actor::effectState),x
    beq @loc_C0FBEF
    jsl Effect_UpdateMotion
    rts
@loc_C0FBEF:
    sep #$20
    bit z:partyScriptControl
    bvs @loc_C0FC1E
    bit z:objectSetupMode
    bmi @loc_C0FC1E
    jsr Object_DespawnIfOffscreen
    sep #$20
    lda a:.loword(actors+Actor::moveTimer),x
    beq @loc_C0FC1F
    dec a
    sta a:.loword(actors+Actor::moveTimer),x
    bne @loc_C0FC1E
    sta a:.loword(actors+Actor::animId),x
    sta a:.loword(actors+Actor::scriptedActionPending),x
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::ySpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
    sta a:.loword(actors+100),x
    sta a:.loword(actors+98),x
@loc_C0FC1E:
    rts
@loc_C0FC1F:
    lda a:.loword(actors+100),x
    bmi @loc_C0FC2D
    lda a:.loword(actors+98),x
    beq @loc_C0FC2D
    dec a
    sta a:.loword(actors+98),x
@loc_C0FC2D:
    rts

; Removes an object that went far off screen (+$32 set), else marks it on screen (+$43).
Object_DespawnIfOffscreen:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::entityFlags),x
    and #$40
    bne @loc_C0FC4E
    lda z:eventState
    bne @loc_C0FC4E
    cpx z:eventOtherActor
    beq @loc_C0FC4E
    lda z:entityCount
    bit z:mapEntityMode
    bpl @loc_C0FC4A
    cmp #$04
    bcs @loc_C0FC4F
    rts
@loc_C0FC4A:
    cmp #$0A
    bcs @loc_C0FC4F
@loc_C0FC4E:
    rts
@loc_C0FC4F:
    stz a:.loword(actors+67),x
    rep #$20
    .a16
    lda a:.loword(actors+Actor::screenX),x
    bmi @loc_C0FC61
    cmp #$0140
    bcc @loc_C0FC66
@loc_C0FC5E:
    brl @loc_C0FC78
@loc_C0FC61:
    cmp #$FFC0
    bcc @loc_C0FC5E
@loc_C0FC66:
    lda a:.loword(actors+Actor::screenY),x
    bmi @loc_C0FC72
    cmp #$0120
    bcc @loc_C0FC77
    bcs @loc_C0FC5E
@loc_C0FC72:
    cmp #$FFC0
    bcc @loc_C0FC5E
@loc_C0FC77:
    rts
@loc_C0FC78:
    sep #$20
    .a8
    lda a:.loword(actors+50),x
    beq @loc_C0FC86
    stz a:.loword(actors+Actor::slotState),x
    stz a:.loword(actors+50),x
    rts
@loc_C0FC86:
    lda #$01
    sta a:.loword(actors+67),x
    rts

; Field phase task (DB = $7E): animates object slots 3-5; when mapEntityMode bit 7 (only
; slots 3-5 exist) just slot 3, through Object_AnimateOne.
Field_AnimateObjectsGroup1:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    bit z:mapEntityMode
    bpl @loc_C0FCA1
    ldx #$0600
    jsr Object_AnimateOne
    plb
    rts
@loc_C0FCA1:
    ldx #$0600
    jsr Object_UpdateAnimation
    ldx #$0800
    jsr Object_UpdateAnimation
    ldx #$0A00
    jsr Object_UpdateAnimation
    plb
    rts

; Field phase task: slots 6-8, or slot 4 alone when mapEntityMode bit 7.
Field_AnimateObjectsGroup2:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    bit z:mapEntityMode
    bpl @loc_C0FCCA
    ldx #$0800
    jsr Object_AnimateOne
    plb
    rts
@loc_C0FCCA:
    ldx #$0C00
    jsr Object_UpdateAnimation
    ldx #$0E00
    jsr Object_UpdateAnimation
    ldx #$1000
    jsr Object_UpdateAnimation
    plb
    rts

; Field phase task: slots 9-11, or slot 5 alone when mapEntityMode bit 7.
Field_AnimateObjectsGroup3:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    bit z:mapEntityMode
    bpl @loc_C0FCF3
    ldx #$0A00
    jsr Object_AnimateOne
    plb
    rts
@loc_C0FCF3:
    ldx #$1200
    jsr Object_UpdateAnimation
    ldx #$1400
    jsr Object_UpdateAnimation
    ldx #$1600
    jsr Object_UpdateAnimation
    plb
    rts

; Animates one object: set-up objects through C2:0003 when objectSetupMode bit 7.
Object_AnimateOne:
    bit z:objectSetupMode
    bpl @loc_C0FD17
    lda a:.loword(actors+Actor::effectState),x
    bmi @loc_C0FD1C
    rep #$20
    .a16
    jsl Setup_UpdateObjectsFar
    rts
@loc_C0FD17:
    jsr Actor_UpdateAnimation
    ldx z:spriteActor
@loc_C0FD1C:
    jmp Actor_BuildWeaponPieces

; Jump to Actor_UpdateAnimation for the object animation tasks.
Object_UpdateAnimation:
    jmp Actor_UpdateAnimation
    ; words, 514 bytes: not listed (see docs/database.md, "Data")

; Quarter sine wave: word n = sin(n * 90 / 256 degrees) * 256, n = 0-256. Callers mirror
; the index (eor #$01FE) for the cosine and the other quadrants.
SineQuarterTable:
    .incbin "rom/C0FD22.bin"
    .incbin "rom/C0FF24.bin"
