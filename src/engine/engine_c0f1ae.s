; engine/engine_c0f1ae.s
; C0:F1AE-C0:FFB0  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Party_BuildWeaponPiecesSlots12, Field_AnimateParty, Sprite_ParseFrame, Object_UpdateAll
.export Field_AnimateObjectsGroup1, Field_AnimateObjectsGroup2, Field_AnimateObjectsGroup3
.export SineQuarterTable

; Field phase task (Field_RunPhaseTask, jmp): weapon pieces of characters 1 and 2
; (Actor_BuildWeaponPieces), DB = $7E.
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

; Weapon pieces of character 0: tail-jumps to Actor_BuildWeaponPieces with X = 0.
Party_BuildWeaponPiecesSlot0:
    rep #$30
    .a16
    .i16
    ldx #$0000
    jmp Actor_BuildWeaponPieces

; Rebuilds actor X's weapon/effect pieces when frameChanged (always cleared here). Rebuilt for +$2F,
; status+1 & $C5 or mapEntityMode bit 7 (frame data bank $D4), and for an effectState (objects only
; in mapEntityMode bit 7; except $20, Effect_UpdateAnimation first and bank $D4 / $D0 for $80-$BF /
; $D3 for $C0+). The frame [weaponPieceTable + weaponPieceIndex] gives weaponPieceHeader (count in
; the low nibble -> effectPieceCount, 11+ cancels), count * 4 tile-stream words at
; effectStreamPtr (tile n -> actor * 8 + $2000 + n * 32, $7F -> $CB00 blank, runs), then the
; pieces into effectPieces: y and x bytes (bit 7 = flip, offset halved unless header bit 4) plus
; weaponOffset, mirrored with frameFlags, tiles from effectTileWord in steps of 2. effectState $E0
; ends in Actor_DecodeWeaponPieces (brl); $C0 with header bit 5 and effectKind 5 in
; Actor_BuildSwingArc; other $C0 frames clear pieceAnimFlags and start Sprite_StartPieceMorph when
; header bit 5. Without an effectState, header bit 6 gives the weapon hit box (weaponBoxOffset,
; weaponBoxSize; explicit bytes when header bit 4, else packed nibbles * 4); otherwise it is cleared.
Actor_BuildWeaponPieces:
    sep #$20
    .a8
    rep #$10
    .i16
    stx z:spriteActor
    lda a:.loword(actors+47),x
    bne @checkFrameChanged
    lda a:.loword(actors+Actor::effectState),x
    beq @noEffect
    bit z:mapEntityMode
    bmi @effectFrame
    cpx #$0600
    bcs @noRebuild
@effectFrame:
    cmp #$20
    beq @checkFrameChanged
    jsl Effect_UpdateAnimation
    sep #$20
    lda #$D4
    sta z:spriteFramePtr+2
    lda a:.loword(actors+Actor::effectState),x
    and #$E0
    bpl @testChanged
    dec z:spriteFramePtr+2
    cmp #$C0
    bcs @testChanged
    lda #$D0
    sta z:spriteFramePtr+2
@testChanged:
    lda a:.loword(actors+Actor::frameChanged),x
    bne @rebuild
@noRebuild:
    stz a:.loword(actors+Actor::frameChanged),x
    rts
@noEffect:
    lda a:.loword(actors+Actor::status+1),x
    bit #$C5
    bne @checkFrameChanged
    bit z:mapEntityMode
    bpl @noRebuild
@checkFrameChanged:
    lda a:.loword(actors+Actor::frameChanged),x
    beq @noRebuild
    lda #$D4
    sta z:spriteFramePtr+2
@rebuild:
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
    bne @readHeader
    inc z:spriteFramePtr+1
@readHeader:
    sta a:.loword(actors+Actor::weaponPieceHeader),x
    sta z:frameHeader
    asl a
    asl a
    sta z:weaponHeaderFlags
    lda z:frameHeader
    and #$0F
    sta a:.loword(actors+Actor::effectPieceCount),x
    bne @hasPieces
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$7F
    sta z:frameBaseHeight
    lda a:.loword(actors+Actor::frameFlags),x
    and #$C0
    sta z:frameFlipBits
    brl @finish
@tooMany:
    stz a:.loword(actors+Actor::effectPieceCount),x
    rts
@hasPieces:
    cmp #$0B
    bcs @tooMany
    asl a
    asl a
    sta z:frameTileCount
    rep #$20
    .a16
    ldx z:frameTileCount
@tileLoop:
    lda [spriteFramePtr]
    bit #$0080
    bne @tileRun
    inc z:spriteFramePtr
    xba
    and #$7F00
    cmp #$7F00
    bne @tileFromBase
    lda #$CB00
    bra @storeTile
@tileFromBase:
    lsr a
    lsr a
    lsr a
    adc z:frameTileBase
@storeTile:
    sta a:$0000,y
    iny
    iny
    dex
    bne @tileLoop
    beq @buildPieces
@tileRun:
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    bit #$0040
    beq @sameTileRun
    pha
    and #$003F
    sta z:frameTileRun
    pla
    and #$7F00
    lsr a
    lsr a
    lsr a
    adc z:frameTileBase
@rowRunLoop:
    sta a:$0000,y
    iny
    iny
    dex
    beq @buildPieces
    dec z:frameTileRun
    bmi @tileLoop
    clc
    adc #$0020
    bra @rowRunLoop
@sameTileRun:
    pha
    and #$003F
    sta z:frameTileRun
    pla
    and #$7F00
    cmp #$7F00
    bne @runFromBase
    lda #$CB00
    bra @sameTileLoop
@runFromBase:
    lsr a
    lsr a
    lsr a
    adc z:frameTileBase
@sameTileLoop:
    sta a:$0000,y
    iny
    iny
    dex
    beq @buildPieces
    dec z:frameTileRun
    bpl @sameTileLoop
    bmi @tileLoop
@buildPieces:
    rep #$30
    ldx z:spriteActor
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$000F
    tay
    sta z:pieceCountUnread
    lda a:.loword(actors+Actor::frameFlags),x
    and #$00C0
    sta z:frameFlipBits
    lda a:.loword(actors+Actor::effectTileWord),x
    sta z:framePieceTile
    sep #$20
    .a8
    lda a:.loword(actors+Actor::framePieces+3),x
    and #$30
    ora z:framePieceTile+1
    sta z:framePieceTile+1
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$7F
    sta z:frameBaseHeight
    lda a:.loword(actors+Actor::weaponOffset),x
    bne @unpackOffset
    sta z:weaponOffsetX
    bra @storeOffsetY
@unpackOffset:
    pha
    and #$0F
    cmp #$08
    bcc @storeOffsetX
    ora #$F0
@storeOffsetX:
    sta z:weaponOffsetX
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @storeOffsetY
    ora #$F0
@storeOffsetY:
    sta z:weaponOffsetY
    lda a:.loword(actors+Actor::effectState),x
    beq @pieceLoop
    pha
    lda #$30
    tsb z:framePieceTile+1
    pla
    cmp #$E0
    bne @notMissiles
    lda a:.loword(actors+Actor::effectKind),x
    cmp #$04
    bne @plainIndex
    rep #$20
    .a16
    txa
    lsr a
    ora a:.loword(actors+Actor::missileSlots+MissileSlot::trailOffset),x
    bra @decodeMissile
@plainIndex:
    rep #$20
    txa
    lsr a
@decodeMissile:
    tax
    brl Actor_DecodeWeaponPieces
@notMissiles:
    .a8
    cmp #$C0
    bne @pieceLoop
    bit z:weaponHeaderFlags
    bpl @pieceLoop
    lda a:.loword(actors+Actor::effectKind),x
    cmp #$05
    bne @pieceLoop
    jsl Actor_BuildSwingArc
    rts
@pieceLoop:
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
    bcc @yPositive
    bit z:weaponHeaderFlags
    bvs @addOffsetY
    ror a
@addOffsetY:
    clc
    adc z:weaponOffsetY
    bit z:frameFlipBits
    bmi @flipY
    bpl @pieceX
@yPositive:
    bit z:weaponHeaderFlags
    bvs @addOffsetYPos
    lsr a
@addOffsetYPos:
    clc
    adc z:weaponOffsetY
    bit z:frameFlipBits
    bpl @pieceX
@flipY:
    clc
    adc #$0F
    eor #$FF
@pieceX:
    xba
    bpl @xPositive
    bit z:weaponHeaderFlags
    bvs @addOffsetX
    sec
    ror a
@addOffsetX:
    clc
    adc z:weaponOffsetX
    bit z:frameFlipBits
    bvs @flipX
    bvc @storePiece
@xPositive:
    bit z:weaponHeaderFlags
    bvs @addOffsetXPos
    lsr a
@addOffsetXPos:
    clc
    adc z:weaponOffsetX
    bit z:frameFlipBits
    bvc @storePiece
@flipX:
    clc
    adc #$0F
    eor #$FF
@storePiece:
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
    beq @storeTileNumber
    adc #$10
    bcc @storeTileNumber
    inc z:framePieceTile+1
@storeTileNumber:
    sta z:framePieceTile
    inx
    inx
    inx
    inx
    dey
    beq @finish
    brl @pieceLoop
@finish:
    sep #$20
    ldx z:spriteActor
    lda a:.loword(actors+Actor::effectState),x
    beq @noEffectBox
    cmp #$C0
    bne @clearBox
    stz a:.loword(actors+Actor::pieceAnimFlags),x
    bit z:weaponHeaderFlags
    bpl @clearBox
    jsl Sprite_StartPieceMorph
    sep #$20
@clearBox:
    lda #$00
    sta a:.loword(actors+Actor::weaponBoxSize),x
    sta a:.loword(actors+Actor::weaponBoxSize+1),x
    rts
@noEffectBox:
    bit z:frameHeader
    bvc @clearBox
    ldy #$0001
    lda #$10
    bit z:frameHeader
    beq @packedBoxOffset
    lda [spriteFramePtr]
    bit z:frameFlipBits
    bpl @subtractHeight
    eor #$FF
    inc a
@subtractHeight:
    sec
    sbc z:frameBaseHeight
    sbc a:.loword(actors+Actor::height),x
    bvc @storeBoxY
    lda #$80
@storeBoxY:
    sta a:.loword(actors+Actor::weaponBoxOffset+1),x
    lda [spriteFramePtr],y
    bit z:frameFlipBits
    bvc @storeBoxX
    eor #$FF
    inc a
@storeBoxX:
    sta a:.loword(actors+Actor::weaponBoxOffset),x
    iny
    lda [spriteFramePtr],y
    bra @boxSize
@packedBoxOffset:
    lda [spriteFramePtr]
    pha
    and #$0F
    cmp #$08
    bcc @scaleX
    ora #$F0
@scaleX:
    asl a
    asl a
    bit z:frameFlipBits
    bvc @storePackedX
    eor #$FF
    inc a
@storePackedX:
    sta a:.loword(actors+Actor::weaponBoxOffset),x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @scaleY
    ora #$F0
@scaleY:
    asl a
    asl a
    bit z:frameFlipBits
    bpl @subtractHeightPacked
    eor #$FF
    inc a
@subtractHeightPacked:
    sec
    sbc z:frameBaseHeight
    sbc a:.loword(actors+Actor::height),x
    bvc @storePackedY
    lda #$80
@storePackedY:
    sta a:.loword(actors+Actor::weaponBoxOffset+1),x
    lda [spriteFramePtr],y
@boxSize:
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

; Field phase task (Field_RunPhaseTask, jmp): Actor_UpdateAnimation for the three characters, then
; the weapon pieces of character 0 (Party_BuildWeaponPiecesSlot0). DB = $7E.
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

; One animation frame of actor X (stored in spriteActor); nothing while partyScriptControl bit 6.
; A free object slot instead runs scroll spawning into it (jmp Entity_SpawnScrolledIn); an active
; offscreen object runs it too (a new entity may take the slot; then it returns). Counts
; animStepActive down (forcing a new lookup), runs Actor_UpdateCombatIfActive, returns on
; effectState bit 7, runs the AI (Actor_RunAiIfIdle) when the actor has no controller, action,
; effectState, moveTimer, +$62 or +$64, and falls into Actor_RunAnimScript.
Actor_UpdateAnimation:
    rep #$10
    .i16
    stx z:spriteActor
    sep #$20
    .a8
    bit z:partyScriptControl
    bvs @return
    lda a:.loword(actors+Actor::slotState),x
    bne @active
    cpx #$0600
    bcc @return
    jmp Entity_SpawnScrolledIn
@return:
    rts
@active:
    bmi @checkAnimStep
    lda a:.loword(actors+Actor::offscreen),x
    beq @checkAnimStep
    bmi @checkAnimStep
    pha
    phx
    jsr Entity_SpawnScrolledIn
    plx
    sep #$20
    pla
    cmp a:.loword(actors+Actor::offscreen),x
    beq @checkAnimStep
    rts
@checkAnimStep:
    lda a:.loword(actors+Actor::animStepActive),x
    beq @updateCombat
    dec a
    sta a:.loword(actors+Actor::animStepActive),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
@updateCombat:
    jsl Actor_UpdateCombatIfActive
    sep #$20
    lda a:.loword(actors+Actor::effectState),x
    bmi @return
    lda a:.loword(actors+Actor::controllerMask),x
    ora a:.loword(actors+Actor::actionKind),x
    ora a:.loword(actors+Actor::effectState),x
    bne Actor_RunAnimScript
    lda a:.loword(actors+Actor::moveTimer),x
    ora a:.loword(actors+100),x
    ora a:.loword(actors+98),x
    bne Actor_RunAnimScript
    jsr Actor_RunAiIfIdle

; Runs actor X's animation script up to the next frame entry (format: docs/formats/
; animation-scripts.md). When facing/animId differ from animKey: new lookup (clears animCallActive,
; +$36, struckMask), script = entry (animId * 3 + facing) of attackAnimTable while actionKind and
; animId bit 7 clear, else of typeRecord+5 (bank $D1). Same key: waits animDelay, then resumes at
; animScriptPos. Command bytes ($80+) go to AnimScript_Run. A frame entry sets animScriptPos,
; frameChanged, frameFlags (h-flipped for facing bit 7), animDelay (or shadowSize for values 4-7),
; weaponPieceIndex, frameFlip and weaponOffset (characters 1-2 only), then loads the frame record
; pointer from typeRecord+2 (bank frameBank) and falls through into Sprite_ParseFrame.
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
    beq @sameKey
    stz a:.loword(actors+Actor::animCallActive),x
    stz a:.loword(actors+54),x
    stz a:.loword(actors+Actor::struckMask),x
    and #$0F
    sta z:animFacingIndex
    stz z:animFacingIndex+1
    lda a:.loword(actors+Actor::actionKind),x
    beq @noAction
    stz a:.loword(actors+19),x
    xba
    bpl @attackAnimTable
    rep #$20
    .a16
    and #$007F
    bra @typeAnimTable
@attackAnimTable:
    rep #$20
    and #$007F
    sta z:animTableEntryPtr
    asl a
    adc z:animTableEntryPtr
    adc z:animFacingIndex
    asl a
    adc a:.loword(actors+Actor::attackAnimTable),x
    bra @loadScript
@noAction:
    rep #$20
    xba
    and #$00FF
@typeAnimTable:
    sta z:animTableEntryPtr
    asl a
    adc z:animTableEntryPtr
    adc z:animFacingIndex
    asl a
    adc a:.loword(actors+Actor::typeRecord+5),x
@loadScript:
    sta z:animTableEntryPtr
    lda [animTableEntryPtr]
    sta a:.loword(actors+Actor::animScriptStart),x
    sta z:animScriptPtr
    bra @readLoop
@sameKey:
    lda a:.loword(actors+Actor::animDelay),x
    beq @resume
    dec a
    sta a:.loword(actors+Actor::animDelay),x
    rts
@resume:
    rep #$20
    lda a:.loword(actors+Actor::animScriptPos),x
    sta z:animScriptPtr
@readLoop:
    sep #$20
    .a8
    lda [animScriptPtr]
    bpl @frameEntry
    jsr AnimScript_Run
    bcs @readLoop
@frameEntry:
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
    bcc @storeFlags
    eor #$20
@storeFlags:
    pha
    asl a
    sta a:.loword(actors+Actor::frameFlags),x
    pla
    and #$07
    cmp #$04
    bcc @storeDelay
    and #$03
    sta a:.loword(actors+Actor::shadowSize),x
    lda #$00
@storeDelay:
    sta a:.loword(actors+Actor::animDelay),x
    lda #$D1
    sta z:animWeaponOffsetPtr+2
    lda a:.loword(actors+Actor::animStepActive),x
    beq @stepIndex
    lda a:.loword(actors+Actor::animStep),x
    xba
@stepIndex:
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
    bcs @storeFlip
    eor a:.loword(actors+Actor::frameFlags),x
@storeFlip:
    sta a:.loword(actors+Actor::frameFlip),x
    lda #$00
    .i16
    cpx #$0000
    beq @storeWeaponOffset
    cpx #$0600
    bcs @storeWeaponOffset
    lda [animWeaponOffsetPtr]
@storeWeaponOffset:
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

; Parses frame record A of actor spriteActor (bank in spriteFramePtr+2). Header low nibble = piece
; count (0 means 1) -> framePieceCount; count * 4 tile-stream words go to the actor's stream at
; +$6E (tile words (w & $3FF0) * 2 + tileBase, or runs of up to 16, same tile or stepping $20);
; then the pieces into framePieces: y and x as 7-bit signed offsets mirrored by frameFlip, x
; byte bit 7 = h-flip, y byte bit 7 = one priority level up when +$8E is 1-3, tiles from frameTile
; in steps of 2, priority bits changed by +$8E (1, 3: eor $30; 4-7: from its low bits). In
; mapEntityMode bit 7 it also reads the hurt box (header bit 6) and guard box (bit 5): explicit
; y/x/size bytes when bit 4, else packed nibbles * 4, y relative to the height; absent ones cleared.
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
    stz z:pieceRaisePriority
    lda [spriteFramePtr]
    sta z:frameHeader
    and #$0F
    bne @storeCount
    lda #$01
@storeCount:
    sta a:.loword(actors+Actor::framePieceCount),x
    asl a
    asl a
    sta z:frameTileCount
    rep #$20
    .a16
    inc z:spriteFramePtr
    ldx z:frameTileCount
@tileLoop:
    lda [spriteFramePtr]
    bmi @tileRun
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    and #$3FF0
    asl a
    adc z:frameTileBase
    sta a:$0000,y
    iny
    iny
    dex
    bne @tileLoop
    beq @buildPieces
@tileRun:
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    pha
    and #$000F
    sta z:frameTileRun
    pla
    asl a
    bpl @sameTileRun
    and #$7FE0
    clc
    adc z:frameTileBase
@rowRunLoop:
    sta a:$0000,y
    iny
    iny
    dex
    beq @buildPieces
    dec z:frameTileRun
    bmi @tileLoop
    clc
    adc #$0020
    bra @rowRunLoop
@sameTileRun:
    and #$7FE0
    clc
    adc z:frameTileBase
@sameTileLoop:
    sta a:$0000,y
    iny
    iny
    dex
    beq @buildPieces
    dec z:frameTileRun
    bpl @sameTileLoop
    bmi @tileLoop
@buildPieces:
    rep #$30
    .i16
    ldx z:spriteActor
    lda a:.loword(actors+Actor::framePieceCount),x
    and #$000F
    tay
    sta z:pieceCountUnread
    lda a:.loword(actors+Actor::frameTile),x
    sta z:framePieceTile
    sep #$20
    .a8
    stz z:pieceRaisePriority
    lda a:.loword(actors+Actor::groundAttr),x
    beq @flipAndHeight
    cmp #$04
    bcs @priorityFromValue
    sec
    ror z:pieceRaisePriority
    cmp #$02
    beq @flipAndHeight
    lda #$30
    bra @applyPriority
@priorityFromValue:
    and #$03
    asl a
    asl a
    asl a
    asl a
    eor #$20
@applyPriority:
    eor z:framePieceTile+1
    sta z:framePieceTile+1
@flipAndHeight:
    lda a:.loword(actors+Actor::frameFlip),x
    and #$C0
    sta z:frameFlipBits
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$7F
    sta z:frameBaseHeight
@pieceLoop:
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
    bcc @yPositive
    ror a
    bit z:frameFlipBits
    bmi @flipY
    bpl @pieceX
@yPositive:
    lsr a
    bit z:frameFlipBits
    bpl @pieceX
@flipY:
    clc
    adc #$0F
    eor #$FF
@pieceX:
    xba
    bpl @xPositive
    sec
    ror a
    bit z:frameFlipBits
    bvs @flipX
    bvc @storePiece
@xPositive:
    lsr a
    bit z:frameFlipBits
    bvc @storePiece
@flipX:
    clc
    adc #$0F
    eor #$FF
@storePiece:
    rep #$20
    .a16
    sta a:.loword(actors+Actor::framePieces),x
    sep #$20
    .a8
    lda z:frameOffsetSigns
    bpl @plainAttr
    bit z:pieceRaisePriority
    bpl @plainAttr
    and #$40
    eor z:frameFlipBits
    ora z:framePieceTile+1
    clc
    adc #$10
    bra @storeAttr
@plainAttr:
    and #$40
    eor z:frameFlipBits
    ora z:framePieceTile+1
@storeAttr:
    sta a:.loword(actors+Actor::framePieces+3),x
    lda z:framePieceTile
    sta a:.loword(actors+Actor::framePieces+2),x
    clc
    adc #$02
    bit #$10
    beq @storeTileNumber
    adc #$10
    bcc @storeTileNumber
    inc z:framePieceTile+1
@storeTileNumber:
    sta z:framePieceTile
    inx
    inx
    inx
    inx
    dey
    beq @finish
    brl @pieceLoop
@finish:
    sep #$20
    bit z:mapEntityMode
    bmi @boxes
    rts
@boxes:
    ldx z:spriteActor
    lda #$60
    bit z:frameHeader
    bne @hasBoxes
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(actors+Actor::hurtBoxSize),x
    sta a:.loword(actors+Actor::guardBoxSize),x
    rts
@hasBoxes:
    ldy #$0000
    .a8
    lda #$40
    bit z:frameHeader
    beq @noHurtBox
    lda #$10
    bit z:frameHeader
    beq @packedHurtOffset
    lda [spriteFramePtr],y
    bit z:frameFlipBits
    bpl @subtractHeight
    eor #$FF
    inc a
@subtractHeight:
    iny
    sec
    sbc z:frameBaseHeight
    sbc a:.loword(actors+Actor::height),x
    bvc @storeHurtY
    lda #$80
@storeHurtY:
    sta a:.loword(actors+Actor::hurtBoxOffset+1),x
    lda [spriteFramePtr],y
    bit z:frameFlipBits
    bvc @storeHurtX
    eor #$FF
    inc a
@storeHurtX:
    iny
    sta a:.loword(actors+Actor::hurtBoxOffset),x
    lda [spriteFramePtr],y
    iny
    bra @hurtSize
@packedHurtOffset:
    lda [spriteFramePtr],y
    iny
    pha
    and #$0F
    cmp #$08
    bcc @scaleHurtX
    ora #$F0
@scaleHurtX:
    asl a
    asl a
    bit z:frameFlipBits
    bvc @storePackedHurtX
    eor #$FF
    inc a
@storePackedHurtX:
    sta a:.loword(actors+Actor::hurtBoxOffset),x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @scaleHurtY
    ora #$F0
@scaleHurtY:
    asl a
    asl a
    bit z:frameFlipBits
    bpl @subtractHeightPacked
    eor #$FF
    inc a
@subtractHeightPacked:
    sec
    sbc z:frameBaseHeight
    sbc a:.loword(actors+Actor::height),x
    bvc @storePackedHurtY
    lda #$80
@storePackedHurtY:
    sta a:.loword(actors+Actor::hurtBoxOffset+1),x
    lda [spriteFramePtr],y
    iny
@hurtSize:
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
    bra @guardBox
@noHurtBox:
    lda #$00
    sta a:.loword(actors+Actor::hurtBoxSize),x
    sta a:.loword(actors+Actor::hurtBoxSize+1),x
@guardBox:
    lda #$20
    bit z:frameHeader
    bne @hasGuardBox
    lda #$00
    sta a:.loword(actors+Actor::guardBoxSize),x
    sta a:.loword(actors+Actor::guardBoxSize+1),x
    rts
@hasGuardBox:
    lda #$10
    bit z:frameHeader
    beq @packedGuardOffset
    lda [spriteFramePtr],y
    bit z:frameFlipBits
    bpl @guardSubtractHeight
    eor #$FF
    inc a
@guardSubtractHeight:
    iny
    sec
    sbc z:frameBaseHeight
    sbc a:.loword(actors+Actor::height),x
    bvc @storeGuardY
    lda #$80
@storeGuardY:
    sta a:.loword(actors+Actor::guardBoxOffset+1),x
    lda [spriteFramePtr],y
    bit z:frameFlipBits
    bvc @storeGuardX
    eor #$FF
    inc a
@storeGuardX:
    iny
    sta a:.loword(actors+Actor::guardBoxOffset),x
    lda [spriteFramePtr],y
    bra @guardSize
@packedGuardOffset:
    lda [spriteFramePtr],y
    iny
    pha
    and #$0F
    cmp #$08
    bcc @scaleGuardX
    ora #$F0
@scaleGuardX:
    asl a
    asl a
    bit z:frameFlipBits
    bvc @storePackedGuardX
    eor #$FF
    inc a
@storePackedGuardX:
    sta a:.loword(actors+Actor::guardBoxOffset),x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @scaleGuardY
    ora #$F0
@scaleGuardY:
    asl a
    asl a
    bit z:frameFlipBits
    bpl @guardSubtractHeightPacked
    eor #$FF
    inc a
@guardSubtractHeightPacked:
    sec
    sbc z:frameBaseHeight
    sbc a:.loword(actors+Actor::height),x
    bvc @storePackedGuardY
    lda #$80
@storePackedGuardY:
    sta a:.loword(actors+Actor::guardBoxOffset+1),x
    lda [spriteFramePtr],y
@guardSize:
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

; Runs actor X's AI (Ai_RunAndApplyAction) unless a scene, map change, scripted party or
; mapChangeFlags bit 2 is active or slotState is negative. Characters also need hideTimer 0 and
; status bit 15 clear (while eventGatherPending bit 7 they get +$67 cleared instead); objects need
; entityFlags bit 7 clear and must not be eventOtherActor.
Actor_RunAiIfIdle:
    sep #$20
    .a8
    lda z:bg3SceneState
    ora z:mapChangeState
    ora z:partyScriptControl
    bne @done
    lda z:mapChangeFlags
    and #$04
    bne @done
    lda a:.loword(actors+Actor::slotState),x
    bmi @done
    .i16
    cpx #$0600
    bcs @object
    lda a:.loword(actors+Actor::hideTimer),x
    bne @done
    lda a:.loword(actors+Actor::status+1),x
    bmi @done
    bit z:eventGatherPending
    bpl @runAi
    stz a:.loword(actors+103),x
    bra @done
@object:
    lda a:.loword(actors+Actor::entityFlags),x
    bmi @done
    cpx z:eventOtherActor
    beq @done
@runAi:
    jsl Ai_RunAndApplyAction
@done:
    rts

; Script end for AnimScript_Run (beq/brl): forces a new lookup (animKey = $FF), runs
; Actor_RunAiIfIdle when the actor has no controller or effectState and +$64 bit 7, pulls the
; return address of the jsr AnimScript_Run and jumps back to Actor_RunAnimScript.
AnimScript_Restart:
    sep #$20
    .a8
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    lda a:.loword(actors+Actor::controllerMask),x
    ora a:.loword(actors+Actor::effectState),x
    bne @lookup
    lda a:.loword(actors+100),x
    bpl @lookup
    jsr Actor_RunAiIfIdle
@lookup:
    rep #$20
    .a16
    pla
    jmp Actor_RunAnimScript

; Animation-script command interpreter. In: A (8-bit) = command byte ($80+), X = actor,
; animScriptPtr = the script. $FB-$FF are handled here, $80-$FA by AnimScript_Cmd1Byte ($80-$AF),
; Cmd2Byte ($B0-$EF), Cmd3Byte ($F0-$F7) and Cmd4Byte ($F8-$FA) in engine_6. $FF ends the script:
; returns from a call (animReturnPos), or ends the action (attacks also clear chargeGauge,
; attackLevel and set attackRecoveryTimer = 50 + (100 - agility) / 2 unless a weapon trail runs;
; action $30 during an event restarts its script) and goes to AnimScript_Restart. $FE holds while
; status & $7B, $FC while effectState bit 6 or status & 3, $FD while an effectState other than $20
; ($20: Spell_StartEffect); $FB starts the weapon trail. Out: carry set = read the next byte.
; To stop for this frame it saves animScriptPos and pulls its return address (16-bit pla), so the
; rts goes to Actor_UpdateAnimation's caller; also after a 1-byte command that freed the slot.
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
    bcs @twoByteCmd
    jsl AnimScript_Cmd1Byte
    sep #$20
    lda a:.loword(actors+Actor::slotState),x
    beq @holdHere
    sec
    rts
@twoByteCmd:
    cmp #$F0
    bcs @threeByteCmd
    jsl AnimScript_Cmd2Byte
    sec
    rts
@threeByteCmd:
    cmp #$F8
    bcs @fourByteCmd
    jsl AnimScript_Cmd3Byte
    sec
    rts
@fourByteCmd:
    jsl AnimScript_Cmd4Byte
    sec
    rts

; Decodes Y weapon pieces from [spriteFramePtr] into spritePieceBuffers at X (same coding as
; Actor_BuildWeaponPieces: offsets halved unless weaponHeaderFlags bit 6, plus weaponOffsetX/Y,
; mirrored by frameFlipBits), looping by brl. Then for effectKind 4 (three missiles) it records
; this frame's byte count in missileSlots[0].trailBytes, saves this frame's tile-stream words
; (effectStreamPtr) at spritePieceBuffers+$60 + trail offset, appends the saved words of missiles
; 2 and 3, sets effectPieceCount to the total and renumbers the tiles of their pieces to follow
; the first's. effectKind 0, 2, 3: Sprite_BuildMirroredPieces; 1 and 5+: nothing more.
; In: X = actor / 2 (| trail offset), spriteActor.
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
    bcc @yPositive
    bit z:weaponHeaderFlags
    bvs @addOffsetY
    ror a
@addOffsetY:
    clc
    adc z:weaponOffsetY
    bit z:frameFlipBits
    bmi @flipY
    bpl @pieceX
@yPositive:
    bit z:weaponHeaderFlags
    bvs @addOffsetYPos
    lsr a
@addOffsetYPos:
    clc
    adc z:weaponOffsetY
    bit z:frameFlipBits
    bpl @pieceX
@flipY:
    clc
    adc #$0F
    eor #$FF
@pieceX:
    xba
    bpl @xPositive
    bit z:weaponHeaderFlags
    bvs @addOffsetX
    sec
    ror a
@addOffsetX:
    clc
    adc z:weaponOffsetX
    bit z:frameFlipBits
    bvs @flipX
    bvc @storePiece
@xPositive:
    bit z:weaponHeaderFlags
    bvs @addOffsetXPos
    lsr a
@addOffsetXPos:
    clc
    adc z:weaponOffsetX
    bit z:frameFlipBits
    bvc @storePiece
@flipX:
    clc
    adc #$0F
    eor #$FF
@storePiece:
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
    beq @storeTileNumber
    adc #$10
    bcc @storeTileNumber
    inc z:framePieceTile+1
@storeTileNumber:
    sta z:framePieceTile
    inx
    inx
    inx
    inx
    dey
    beq @finish
    brl Actor_DecodeWeaponPieces
@finish:
    ldx z:spriteActor
    sep #$20
    lda a:.loword(actors+Actor::effectKind),x
    cmp #$04
    beq @mergeMissiles
    brl @otherMode
@mergeMissiles:
    lda a:.loword(actors+Actor::effectPieceCount),x
    asl a
    asl a
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::trailBytes),x
    rep #$20
    .a16
    and #$007F
    sta z:pieceCopyLeft
    phx
    txa
    lsr a
    sta z:pieceBufferSlot
    ldy a:.loword(actors+Actor::effectStreamPtr),x
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::trailOffset),x
    asl a
    ora z:pieceBufferSlot
    tax
@saveLoop:
    lda a:$0000,y
    sta a:.loword(spritePieceBuffers+96),x
    inx
    inx
    iny
    iny
    dec z:pieceCopyLeft
    bne @saveLoop
    plx
    phx
    lda a:.loword(actors+Actor::missileSlots+$10+MissileSlot::trailBytes),x
    and #$007F
    sta z:pieceCopyLeft
    lda a:.loword(actors+Actor::missileSlots+$10+MissileSlot::trailOffset),x
    asl a
    ora z:pieceBufferSlot
    tax
@copySecond:
    lda a:.loword(spritePieceBuffers+96),x
    sta a:$0000,y
    iny
    iny
    inx
    inx
    dec z:pieceCopyLeft
    bne @copySecond
    plx
    phx
    lda a:.loword(actors+Actor::missileSlots+$20+MissileSlot::trailBytes),x
    and #$007F
    sta z:pieceCopyLeft
    lda a:.loword(actors+Actor::missileSlots+$20+MissileSlot::trailOffset),x
    asl a
    ora z:pieceBufferSlot
    tax
@copyThird:
    lda a:.loword(spritePieceBuffers+96),x
    sta a:$0000,y
    iny
    iny
    inx
    inx
    dec z:pieceCopyLeft
    bne @copyThird
    plx
    sep #$20
    .a8
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::trailBytes),x
    clc
    adc a:.loword(actors+Actor::missileSlots+$10+MissileSlot::trailBytes),x
    adc a:.loword(actors+Actor::missileSlots+$20+MissileSlot::trailBytes),x
    lsr a
    lsr a
    sta a:.loword(actors+Actor::effectPieceCount),x
    rep #$20
    .a16
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::trailBytes),x
    and #$007F
    dec a
    dec a
    clc
    adc a:.loword(actors+Actor::missileSlots+MissileSlot::trailOffset),x
    ora z:pieceBufferSlot
    tay
    lda a:.loword(spritePieceBuffers),y
    and #$01FF
    sta z:pieceNextTile
    lda a:.loword(actors+Actor::missileSlots+$10+MissileSlot::trailBytes),x
    and #$007F
    lsr a
    lsr a
    sta z:pieceCopyLeft
    lda a:.loword(actors+Actor::missileSlots+$10+MissileSlot::trailOffset),x
    ora z:pieceBufferSlot
    tay
@retileSecond:
    lda z:pieceNextTile
    clc
    adc #$0002
    bit #$0010
    beq @storeSecondTile
    adc #$0010
@storeSecondTile:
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
    bne @retileSecond
    lda a:.loword(actors+Actor::missileSlots+$20+MissileSlot::trailBytes),x
    and #$007F
    lsr a
    lsr a
    sta z:pieceCopyLeft
    lda a:.loword(actors+Actor::missileSlots+$20+MissileSlot::trailOffset),x
    ora z:pieceBufferSlot
    tay
@retileThird:
    lda z:pieceNextTile
    clc
    adc #$0002
    bit #$0010
    beq @storeThirdTile
    adc #$0010
@storeThirdTile:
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
    bne @retileThird
@return:
    rts
@otherMode:
    bcs @modeAbove4
    .a8
    cmp #$01
    beq @return
    jsl Sprite_BuildMirroredPieces
    rts
@modeAbove4:
    rts

; Per-frame update of the object slots (Object_UpdateOne), slot 11 down to 3 (5 down to 3 in
; mapEntityMode bit 7).
Object_UpdateAll:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$0A00
    bit z:mapEntityMode
    bmi @slotLoop
    ldx #$1600
@slotLoop:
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
    bcs @slotLoop

; Shared rts (Object_UpdateOne's early exits).
Object_UpdateAllDone:
    rts

; Per-frame update of object X (skipped unless slotState is positive). In mapEntityMode bit 7 it
; first runs weapon trails, the attackRecoveryTimer count-down and colour cycle 1 (not while
; objectSetupMode bit 7), colour cycle 2, and Effect_UpdateMotion when effectState (then returns).
; Otherwise, unless partyScriptControl bit 6 or objectSetupMode bit 7: Object_DespawnIfOffscreen,
; then the moveTimer / +$62 count-downs as in Party_UpdateCharacter.
Object_UpdateOne:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    bmi Object_UpdateAllDone
    beq Object_UpdateAllDone
    bit z:mapEntityMode
    bpl @despawnAndTimers
    bit z:objectSetupMode
    bmi @paletteCycle2
    lda a:.loword(actors+Actor::weaponTrailActive),x
    beq @recoveryTimer
    jsl WeaponTrail_UpdateAll
@recoveryTimer:
    sep #$20
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    beq @paletteCycle
    dec a
    sta a:.loword(actors+Actor::attackRecoveryTimer),x
@paletteCycle:
    lda a:.loword(actors+Actor::colorCycle),x
    bpl @paletteCycle2
    jsr Actor_StepPaletteCycle
@paletteCycle2:
    lda a:.loword(actors+Actor::colorCycle2),x
    bpl @motion
    jsr Actor_StepPaletteCycle2
@motion:
    lda a:.loword(actors+Actor::effectState),x
    beq @despawnAndTimers
    jsl Effect_UpdateMotion
    rts
@despawnAndTimers:
    sep #$20
    bit z:partyScriptControl
    bvs @return
    bit z:objectSetupMode
    bmi @return
    jsr Object_DespawnIfOffscreen
    sep #$20
    lda a:.loword(actors+Actor::moveTimer),x
    beq @noMoveTimer
    dec a
    sta a:.loword(actors+Actor::moveTimer),x
    bne @return
    sta a:.loword(actors+Actor::animId),x
    sta a:.loword(actors+Actor::scriptedActionPending),x
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::ySpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
    sta a:.loword(actors+100),x
    sta a:.loword(actors+98),x
@return:
    rts
@noMoveTimer:
    lda a:.loword(actors+100),x
    bmi @done
    lda a:.loword(actors+98),x
    beq @done
    dec a
    sta a:.loword(actors+98),x
@done:
    rts

; Off-screen handling of object X on a map with many entities (10+, or 4+ in mapEntityMode bit 7),
; unless entityFlags bit 6, an event runs or it is eventOtherActor: clears offscreen, then when it
; is more than 64 px outside the screen frees the slot if removeWhenOffscreen (and clears it),
; else sets offscreen = 1.
Object_DespawnIfOffscreen:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::entityFlags),x
    and #$40
    bne @keep
    lda z:eventState
    bne @keep
    cpx z:eventOtherActor
    beq @keep
    lda z:entityCount
    bit z:mapEntityMode
    bpl @normalMode
    cmp #$04
    bcs @test
    rts
@normalMode:
    cmp #$0A
    bcs @test
@keep:
    rts
@test:
    stz a:.loword(actors+Actor::offscreen),x
    rep #$20
    .a16
    lda a:.loword(actors+Actor::screenX),x
    bmi @leftOfScreen
    cmp #$0140
    bcc @testY
@toOffScreen:
    brl @offScreen
@leftOfScreen:
    cmp #$FFC0
    bcc @toOffScreen
@testY:
    lda a:.loword(actors+Actor::screenY),x
    bmi @aboveScreen
    cmp #$0120
    bcc @onScreen
    bcs @toOffScreen
@aboveScreen:
    cmp #$FFC0
    bcc @toOffScreen
@onScreen:
    rts
@offScreen:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::removeWhenOffscreen),x
    beq @markOffscreen
    stz a:.loword(actors+Actor::slotState),x
    stz a:.loword(actors+Actor::removeWhenOffscreen),x
    rts
@markOffscreen:
    lda #$01
    sta a:.loword(actors+Actor::offscreen),x
    rts

; Field phase task (DB = $7E): object slots 3-5 through Object_UpdateAnimation; in mapEntityMode
; bit 7 only slot 3, through Object_AnimateOne.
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
    bpl @allSlots
    ldx #$0600
    jsr Object_AnimateOne
    plb
    rts
@allSlots:
    ldx #$0600
    jsr Object_UpdateAnimation
    ldx #$0800
    jsr Object_UpdateAnimation
    ldx #$0A00
    jsr Object_UpdateAnimation
    plb
    rts

; Field phase task (jmp from Field_RunPhaseTask, DB = $7E): slots 6-8 through
; Object_UpdateAnimation; in mapEntityMode bit 7 only slot 4, through Object_AnimateOne.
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
    bpl @allSlots
    ldx #$0800
    jsr Object_AnimateOne
    plb
    rts
@allSlots:
    ldx #$0C00
    jsr Object_UpdateAnimation
    ldx #$0E00
    jsr Object_UpdateAnimation
    ldx #$1000
    jsr Object_UpdateAnimation
    plb
    rts

; Field phase task (DB = $7E): slots 9-11 through Object_UpdateAnimation; in mapEntityMode bit 7
; only slot 5, through Object_AnimateOne.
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
    bpl @allSlots
    ldx #$0A00
    jsr Object_AnimateOne
    plb
    rts
@allSlots:
    ldx #$1200
    jsr Object_UpdateAnimation
    ldx #$1400
    jsr Object_UpdateAnimation
    ldx #$1600
    jsr Object_UpdateAnimation
    plb
    rts

; Animates object X in mapEntityMode bit 7: while objectSetupMode bit 7 it runs
; Setup_UpdateObjectsFar (A 16-bit) unless effectState bit 7; otherwise Actor_UpdateAnimation. Both
; the effectState path and the normal one end in Actor_BuildWeaponPieces (jmp).
Object_AnimateOne:
    bit z:objectSetupMode
    bpl @normal
    lda a:.loword(actors+Actor::effectState),x
    bmi @buildPieces
    rep #$20
    .a16
    jsl Setup_UpdateObjectsFar
    rts
@normal:
    jsr Actor_UpdateAnimation
    ldx z:spriteActor
@buildPieces:
    jmp Actor_BuildWeaponPieces

; Tail-jumps to Actor_UpdateAnimation (the Field_AnimateObjectsGroup* tasks).
Object_UpdateAnimation:
    jmp Actor_UpdateAnimation
    ; words, 514 bytes: not listed (see docs/database.md, "Data")

; Quarter sine wave: word n = sin(n * 90 / 256 degrees) * 256, n = 0-256. Callers mirror
; the index (eor #$01FE) for the cosine and the other quadrants.
SineQuarterTable:
    .incbin "rom/C0FD22.bin"
    .incbin "rom/C0FF24.bin"
