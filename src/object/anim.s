; object/anim.s
; C2:1462-C2:1A81
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export ObjAnim_ToggleHFlip, ObjAnim_ToggleVFlip, ObjAnim_ClearHFlip, ObjAnim_ClearVFlip
.export ObjAnim_SetHFlip, ObjAnim_SetVFlip, ObjAnim_Move, SetupObj_NudgeVertical
.export SetupObj_NudgeHorizontal, SetupObj_TestMapCollision, SetupObj_TestCharacterCollision
.export SetupObj_TestCharacterOverlap, ObjAnim_Nop, ObjAnim_Jump, ObjAnim_SetParam
.export ObjAnim_StartScript, ObjAnim_Sound, ObjAnim_SetFrameBank, ObjAnim_Restart
.export ObjAnim_SetLinkedReaction, ObjAnim_PlaceLinked, ObjAnim_SetLinkedAnimStep
.export ObjAnim_SetLinkedSpeed, ObjAnim_SpawnChild, ObjAnim_ClearBgMap, ObjAnim_StartFlicker
.export ObjAnim_StopFlicker, ObjAnim_RunActorAnimCommand, ObjAnim_SetScreenY, ObjAnim_SetPieceOffset
.export ObjAnim_SpawnChildWithFlags

; Script command: flips the object horizontally (toggles SETUPOBJ_HFLIP).
ObjAnim_ToggleHFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    eor #SETUPOBJ_HFLIP
    sta a:SetupObject::flags,x
    rts

; Script command: toggles SETUPOBJ_VFLIP.
ObjAnim_ToggleVFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    eor #SETUPOBJ_VFLIP
    sta a:SetupObject::flags,x
    rts

; Script command: clears SETUPOBJ_HFLIP.
ObjAnim_ClearHFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    and #$FFFF^SETUPOBJ_HFLIP
    sta a:SetupObject::flags,x
    rts

; Script command: clears SETUPOBJ_VFLIP.
ObjAnim_ClearVFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    and #$FFFF^SETUPOBJ_VFLIP
    sta a:SetupObject::flags,x
    rts

; Script command: sets SETUPOBJ_HFLIP.
ObjAnim_SetHFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    ora #SETUPOBJ_HFLIP
    sta a:SetupObject::flags,x
    rts

; Script command: sets SETUPOBJ_VFLIP.
ObjAnim_SetVFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    ora #SETUPOBJ_VFLIP
    sta a:SetupObject::flags,x
    rts

; Script command (dx, dy signed bytes, mirrored by the flip flags): moves the object, undoing a
; step blocked by the map or a character and nudging along the other axis.
ObjAnim_Move:
    sep #$20
    .a8
    stz z:<(setupWorkArea+45)
    stz z:<(setupWorkArea+47)
    ldx z:<setupCurObject
    lda [<setupWorkPtr],y
    sta z:<(setupWorkArea+44)
    lda a:SetupObject::flags,x
    bit #$40
    beq @noHflip
    lda z:<(setupWorkArea+44)
    eor #$FF
    inc a
    sta z:<(setupWorkArea+44)
@noHflip:
    iny
    lda [<setupWorkPtr],y
    sta z:<(setupWorkArea+46)
    lda a:SetupObject::flags,x
    bit #$80
    beq @extendDx
    lda z:<(setupWorkArea+46)
    eor #$FF
    inc a
    sta z:<(setupWorkArea+46)
@extendDx:
    lda z:<(setupWorkArea+44)
    bpl @extendDy
    lda #$FF
    sta z:<(setupWorkArea+45)
@extendDy:
    lda z:<(setupWorkArea+46)
    bpl @move
    lda #$FF
    sta z:<(setupWorkArea+47)
@move:
    iny
    phy
    rep #$20
    .a16
    lda z:<(setupWorkArea+44)
    clc
    adc a:SetupObject::mapX,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @undoX
    jsr SetupObj_TestCharacterCollision
    bcc @moveY
@undoX:
    lda a:SetupObject::mapX,x
    sec
    sbc z:<(setupWorkArea+44)
    sta a:SetupObject::mapX,x
    jsr SetupObj_NudgeVertical
@moveY:
    lda z:<(setupWorkArea+46)
    clc
    adc a:SetupObject::mapY,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoY
    jsr SetupObj_TestCharacterCollision
    bcc @done
@undoY:
    lda a:SetupObject::mapY,x
    sec
    sbc z:<(setupWorkArea+46)
    sta a:SetupObject::mapY,x
    jsr SetupObj_NudgeHorizontal
@done:
    ply
    rts

; Nudges the object 2 pixels down (up if blockedDirs bit 1) unless that collides.
SetupObj_NudgeVertical:
    lda a:SetupObject::blockedDirs,x
    .a16
    bit #$0002
    bne @nudgeUp
    lda a:SetupObject::mapY,x
    clc
    adc #$0002
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoDown
    jsr SetupObj_TestCharacterCollision
    bcc @doneDown
@undoDown:
    lda a:SetupObject::mapY,x
    sec
    sbc #$0002
    sta a:SetupObject::mapY,x
@doneDown:
    rts
@nudgeUp:
    lda a:SetupObject::mapY,x
    clc
    adc #$FFFE
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoUp
    jsr SetupObj_TestCharacterCollision
    bcc @doneUp
@undoUp:
    lda a:SetupObject::mapY,x
    sec
    sbc #$FFFE
    sta a:SetupObject::mapY,x
@doneUp:
    rts

; Nudges the object 2 pixels right (left if blockedDirs bit 0) unless that collides.
SetupObj_NudgeHorizontal:
    lda a:SetupObject::blockedDirs,x
    .a16
    bit #$0001
    bne @nudgeLeft
    lda a:SetupObject::mapX,x
    clc
    adc #$0002
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @undoRight
    jsr SetupObj_TestCharacterCollision
    bcc @doneRight
@undoRight:
    lda a:SetupObject::mapX,x
    sec
    sbc #$0002
    sta a:SetupObject::mapX,x
@doneRight:
    rts
@nudgeLeft:
    lda a:SetupObject::mapX,x
    clc
    adc #$FFFE
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @undoLeft
    jsr SetupObj_TestCharacterCollision
    bcc @doneLeft
@undoLeft:
    lda a:SetupObject::mapX,x
    sec
    sbc #$FFFE
    sta a:SetupObject::mapX,x
@doneLeft:
    rts

; Out: carry set if the object is off the map, or, with SETUPOBJ_MAP_COLLISION, hits a wall tile at one of the
; points (x + w, y), (x - w, y), (x, y + h), (x, y - h) around (mapX, mapY + groundOffset), w/h from
; SetupObj_MapBoxSizes by sizeIndex (contact bits 1, 4, 2, 8). Also reads its ground layer. Collision map 7F:0000,
; tile attributes 7F:B800, each +$4000/+$400 for flag bit 1 and again for bit 15 of actor 0's layerFlags word.
; Out: X = setupCurObject (not on the off-map exit).
SetupObj_TestMapCollision:
    lda a:SetupObject::flags,x
    sta z:<setupCurFlags
    lda a:SetupObject::mapX,x
    cmp a:layer1PixelWidth
    bcs @offMap
    sta z:<setupWorkArea
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::groundOffset,x
    cmp a:layer1PixelHeight
    bcc @onMap
@offMap:
    rts
@onMap:
    sta z:<(setupWorkArea+2)
    lda a:SetupObject::sizeIndex,x
    asl a
    tax
    lda f:SetupObj_MapBoxSizes,x
    .a16
    and #$00FF
    sta z:<(setupWorkArea+4)
    lda f:SetupObj_MapBoxSizes+1,x
    and #$00FF
    sta z:<(setupWorkArea+6)
    lda #$7F00
    sta z:<(setupSrcPtr+1)
    sta z:<(setupDestPtr+1)
    lda #$0000
    sta z:<setupSrcPtr
    lda #$B800
    sta z:<setupDestPtr
    lda z:<setupCurFlags
    bit #$0002
    beq @checkLayer
    lda #$4000
    clc
    adc z:<setupSrcPtr
    sta z:<setupSrcPtr
    lda #$0400
    clc
    adc z:<setupDestPtr
    sta z:<setupDestPtr
@checkLayer:
    lda a:.loword(actors+Actor::layerFlags)
    bpl @testEdges
    lda z:<setupSrcPtr
    clc
    adc #$4000
    sta z:<setupSrcPtr
    lda z:<setupDestPtr
    clc
    adc #$0400
    sta z:<setupDestPtr
@testEdges:
    ldx z:<setupCurObject
    jsr SetupObj_ReadGroundLayer
    clc
    lda z:<setupCurFlags
    bit #SETUPOBJ_MAP_COLLISION
    beq @done
    lda #$0001
    sta z:<(setupWorkArea+52)
    lda z:<setupWorkArea
    clc
    adc z:<(setupWorkArea+4)
    sta z:<(setupWorkArea+48)
    lda z:<(setupWorkArea+2)
    sta z:<(setupWorkArea+50)
    jsr SetupObj_TestTileAt
    bcs @done
    lda #$0004
    sta z:<(setupWorkArea+52)
    lda z:<setupWorkArea
    sec
    sbc z:<(setupWorkArea+4)
    sta z:<(setupWorkArea+48)
    jsr SetupObj_TestTileAt
    bcs @done
    lda #$0002
    sta z:<(setupWorkArea+52)
    lda z:<setupWorkArea
    sta z:<(setupWorkArea+48)
    lda z:<(setupWorkArea+2)
    clc
    adc z:<(setupWorkArea+6)
    sta z:<(setupWorkArea+50)
    jsr SetupObj_TestTileAt
    bcs @done
    lda #$0008
    sta z:<(setupWorkArea+52)
    lda z:<(setupWorkArea+2)
    sec
    sbc z:<(setupWorkArea+6)
    sta z:<(setupWorkArea+50)
    jsr SetupObj_TestTileAt
@done:
    ldx z:<setupCurObject
    rts

; Stores the layer bits (0-1) of the tile under ($3C, $3E) in the object's layerFlags.
SetupObj_ReadGroundLayer:
    lda z:<(setupWorkArea+2)
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:<mathOperandA
    .a16
    lda #$0080
    sta z:<mathOperandB
    sep #$20
    .a8
    jsr Math_Multiply8
    rep #$20
    .a16
    lda z:<setupWorkArea
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc z:<mathResult
    tay
    lda [<setupSrcPtr],y
    and #$00FF
    asl a
    asl a
    tay
    lda [<setupDestPtr],y
    and #$0003
    sep #$20
    .a8
    sta a:Actor::layerFlags,x
    rep #$20
    .a16
    rts

; Out: carry set if the tile at ($6C, $6E) is a wall for the object: (attribute bits 0-1 | layerFlags) = 3, or
; the high nibble of attribute byte 2 is 1; then contactBits |= z:$70, the direction is blocked
; (SetupObj_SetBlockedDir) and X = setupCurObject.
SetupObj_TestTileAt:
    lda z:<(setupWorkArea+50)
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:<mathOperandA
    .a16
    lda #$0080
    sta z:<mathOperandB
    sep #$20
    .a8
    jsr Math_Multiply8
    rep #$20
    .a16
    lda z:<mathSector
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc z:<mathResult
    tay
    lda [<setupSrcPtr],y
    and #$00FF
    asl a
    asl a
    tay
    lda [<setupDestPtr],y
    ora a:Actor::layerFlags,x
    and #$0003
    cmp #$0003
    beq @wall
    iny
    iny
    lda [<setupDestPtr],y
    and #$00F0
    cmp #$0010
    beq @wall
    clc
    rts
@wall:
    lda z:<(setupWorkArea+52)
    ora a:SetupObject::contactBits,x
    sta a:SetupObject::contactBits,x
    jsr SetupObj_SetBlockedDir
    ldx z:<setupCurObject
    sec
    rts

; Records direction z:$70 (1 right, 2 down, 4 left, 8 up) in blockedDirs, clearing the opposite one
; (SetupObj_DirKeepMasks). Out: X = setupCurObject.
SetupObj_SetBlockedDir:
    sep #$20
    .a8
    lda z:<(setupWorkArea+52)
    lsr a
    tax
    lda f:SetupObj_DirKeepMasks,x
    ldx z:<setupCurObject
    and a:SetupObject::blockedDirs,x
    sta a:SetupObject::blockedDirs,x
    rep #$20
    .a16
    lda z:<(setupWorkArea+52)
    ora a:SetupObject::blockedDirs,x
    sta a:SetupObject::blockedDirs,x
    rts

; Out: carry set if the SETUPOBJ_SOLID object (z below $40; box SetupObj_BodyBoxes by sizeIndex at mapX,
; mapY + groundOffset) overlaps a character with slotState 1 and status bit 15 clear. X = setupCurObject.
SetupObj_TestCharacterCollision:
    lda a:SetupObject::flags,x
    .a16
    bit #SETUPOBJ_SOLID
    beq @noCollision
    lda a:SetupObject::z,x
    cmp #$0040
    bcs @noCollision
    lda a:SetupObject::mapX,x
    sta z:<bodyBoxX
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::groundOffset,x
    sta z:<bodyBoxY
    lda a:SetupObject::sizeIndex,x
    asl a
    tax
    lda f:SetupObj_BodyBoxes,x
    and #$00FF
    sta z:<bodyBoxHalfWidth
    lda f:SetupObj_BodyBoxes+1,x
    and #$00FF
    sta z:<bodyBoxHalfHeight
    .i16
    ldy #$0000
@nextCharacter:
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::slotState,x
    cmp #$0001
    bne @skipCharacter
    lda a:Actor::status,x
    bit #$8000
    bne @skipCharacter
    lda a:Actor::xPos,x
    sta z:<charBoxX
    lda a:Actor::yPos,x
    sta z:<charBoxY
    lda a:Actor::shadowSize,x
    and #$0003
    inc a
    asl a
    tax
    lda f:SetupObj_BodyBoxes,x
    and #$00FF
    sta z:<charBoxHalfWidth
    lda f:SetupObj_BodyBoxes+1,x
    and #$00FF
    sta z:<charBoxHalfHeight
    jsr SetupObj_TestCharacterOverlap
    bcc @skipCharacter
    sec
    rts
@skipCharacter:
    iny
    cpy #$0003
    bne @nextCharacter
    ldx z:<setupCurObject
@noCollision:
    clc
    rts

; Out: carry set if the bodyBox (bodyBoxX/Y, half sizes) overlaps the charBox; then ORs Y * $10 into
; contactBits (character 1 bit 4, character 2 bit 5, character 0 nothing) and X = setupCurObject.
SetupObj_TestCharacterOverlap:
    lda z:<bodyBoxX
    sec
    sbc z:<charBoxX
    bpl @dxAbs
    .a16
    eor #$FFFF
    inc a
@dxAbs:
    sta z:<boxDistance
    lda z:<bodyBoxHalfWidth
    clc
    adc z:<charBoxHalfWidth
    cmp z:<boxDistance
    bcc @done
    lda z:<bodyBoxY
    sec
    sbc z:<charBoxY
    bpl @dyAbs
    eor #$FFFF
    inc a
@dyAbs:
    sta z:<boxDistance
    lda z:<bodyBoxHalfHeight
    clc
    adc z:<charBoxHalfHeight
    cmp z:<boxDistance
    bcc @done
    ldx z:<setupCurObject
    tya
    asl a
    asl a
    asl a
    asl a
    ora a:SetupObject::contactBits,x
    sta a:SetupObject::contactBits,x
    sec
@done:
    rts

; Script command: no operation.
ObjAnim_Nop:
    ldx z:<setupCurObject
    rts

; Script command (word): continues the script at that position.
ObjAnim_Jump:
    ldx z:<setupCurObject
    lda [<setupWorkPtr],y
    tay
    sta a:SetupObject::animPos,x
    rts

; Script command (offset word, value word): params[offset] = value.
ObjAnim_SetParam:
    lda [<setupWorkPtr],y
    clc
    adc z:<setupCurObject
    tax
    iny
    iny
    lda [<setupWorkPtr],y
    sta a:SetupObject::params,x
    iny
    iny
    ldx z:<setupCurObject
    rts

; Script command (word): switches to sprite script n from its start.
ObjAnim_StartScript:
    ldx z:<setupCurObject
    lda [<setupWorkPtr],y
    sta a:SetupObject::animScript,x
    stz a:SetupObject::animPos,x
    asl a
    tax
    lda f:SetupAnim_ScriptTable,x
    sta z:<setupWorkPtr
    .i16
    ldy #$0000
    ldx z:<setupCurObject
    rts

; Script command (word): plays sound n (Setup_PlaySfx, X = $0F).
ObjAnim_Sound:
    lda [<setupWorkPtr],y
    iny
    iny
    .i16
    ldx #$000F
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
    rts

; Script command (byte): sets the frame bank (framePtr+2).
ObjAnim_SetFrameBank:
    ldx z:<setupCurObject
    lda [<setupWorkPtr],y
    iny
    sep #$20
    .a8
    sta a:SetupObject::framePtr+2,x
    rep #$20
    .a16
    rts

; Script command: restarts the script from position 0.
ObjAnim_Restart:
    ldx z:<setupCurObject
    .i16
    ldy #$0000
    rts

; Script command (byte): sets Actor::reaction of the linked actor (targetSlot) unless it is disabled
; (status & $C568) or has an effect running; the byte is skipped either way.
ObjAnim_SetLinkedReaction:
    ldx z:<setupCurObject
    lda a:SetupObject::targetSlot,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::status,x
    and #$C568
    bne @skipByte
    lda a:Actor::effectState,x
    and #$00FF
    bne @skipByte
    lda [<setupWorkPtr],y
    iny
    phy
    sep #$20
    .a8
    sta a:Actor::reaction,x
    rep #$20
    .a16
    ply
    ldx z:<setupCurObject
    rts
@skipByte:
    iny
    ldx z:<setupCurObject
    rts

; Script command (dx, dy signed bytes, mirrored by the flip flags): places the linked actor at
; the object's position plus the offset.
ObjAnim_PlaceLinked:
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+2)
    sep #$20
    .a8
    stz z:<(setupScratch+5)
    stz z:<(setupScratch+7)
    lda [<setupWorkPtr],y
    sta z:<(setupScratch+4)
    bpl @extendDy
    lda #$FF
    sta z:<(setupScratch+5)
@extendDy:
    iny
    lda [<setupWorkPtr],y
    sta z:<(setupScratch+6)
    bpl @mirror
    lda #$FF
    sta z:<(setupScratch+7)
@mirror:
    iny
    rep #$20
    .a16
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_HFLIP
    beq @noHflip
    lda z:<(setupScratch+4)
    eor #$FFFF
    inc a
    sta z:<(setupScratch+4)
@noHflip:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_VFLIP
    beq @place
    lda z:<(setupScratch+6)
    eor #$FFFF
    inc a
    sta z:<(setupScratch+6)
@place:
    lda a:SetupObject::targetSlot,x
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda z:<setupScratch
    clc
    adc z:<(setupScratch+4)
    sta a:Actor::xPos,x
    lda z:<(setupScratch+2)
    clc
    adc z:<(setupScratch+6)
    sta a:Actor::yPos,x
    ldx z:<setupCurObject
    rts

; Script command (step, active bytes): sets the linked actor's animStep and animStepActive, moveTimer =
; 5 * active, and clears its xSpeed/ySpeed.
ObjAnim_SetLinkedAnimStep:
    ldx z:<setupCurObject
    lda a:SetupObject::targetSlot,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda [<setupWorkPtr],y
    iny
    sta a:Actor::animStep,x
    lda [<setupWorkPtr],y
    sta a:Actor::animStepActive,x
    asl a
    asl a
    clc
    adc [<setupWorkPtr],y
    iny
    sta a:Actor::moveTimer,x
    stz a:Actor::xSpeed,x
    stz a:Actor::ySpeed,x
    rep #$20
    .a16
    ldx z:<setupCurObject
    rts

; Script command (x, y, n bytes): sets the linked actor's xSpeed, ySpeed and moveTimer = 5 * n.
ObjAnim_SetLinkedSpeed:
    ldx z:<setupCurObject
    lda a:SetupObject::targetSlot,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda [<setupWorkPtr],y
    iny
    sta a:Actor::xSpeed,x
    lda [<setupWorkPtr],y
    iny
    sta a:Actor::ySpeed,x
    lda [<setupWorkPtr],y
    asl a
    asl a
    clc
    adc [<setupWorkPtr],y
    iny
    sta a:Actor::moveTimer,x
    rep #$20
    .a16
    ldx z:<setupCurObject
    rts

; Script command (script word, dx, dy): spawns a child (SetupChild_Update, object; flags = parent flags & $88E7
; | $0220) at the offset with sprite script n; params = parent record, dx, dy. The allocation's carry is not
; checked: with no free record the fields are written at X = 9.
ObjAnim_SpawnChild:
    stz z:<(setupScratch+5)
    stz z:<(setupScratch+7)
    lda [<setupWorkPtr],y
    iny
    iny
    sta z:<(setupScratch+2)
    jsr SetupObj_GetChildPosition
    phy
    lda a:SetupObject::flags,x
    .a16
    and #$88E7
    ora #$0220
    tay
    .i16
    ldx #.loword(SetupChild_Update)
    jsr SetupObj_Allocate
    lda z:<(setupScratch+2)
    sta a:SetupObject::animScript,x
    lda z:<(setupScratch+10)
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+12)
    sta a:SetupObject::mapY,x
    lda z:<(setupScratch+8)
    sta a:SetupObject::z,x
    lda z:<(setupScratch+14)
    sta a:SetupObject::params,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::params+2,x
    lda z:<(setupScratch+6)
    sta a:SetupObject::params+4,x
    ldx z:<setupCurObject
    ply
    rts

; Reads a signed dx, dy (mirrored by the flip flags) and returns the child position in $9F/$A1,
; z in $9D, the parent record in $A3.
SetupObj_GetChildPosition:
    sep #$20
    .a8
    lda [<setupWorkPtr],y
    sta z:<(setupScratch+4)
    bpl @extendDy
    lda #$FF
    sta z:<(setupScratch+5)
@extendDy:
    iny
    lda [<setupWorkPtr],y
    sta z:<(setupScratch+6)
    bpl @mirror
    lda #$FF
    sta z:<(setupScratch+7)
@mirror:
    iny
    phy
    rep #$20
    .a16
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_HFLIP
    beq @noHflip
    lda z:<(setupScratch+4)
    eor #$FFFF
    inc a
    sta z:<(setupScratch+4)
@noHflip:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_VFLIP
    beq @store
    lda z:<(setupScratch+6)
    eor #$FFFF
    inc a
    sta z:<(setupScratch+6)
@store:
    lda a:SetupObject::mapX,x
    clc
    adc z:<(setupScratch+4)
    sta z:<(setupScratch+10)
    lda a:SetupObject::mapY,x
    clc
    adc z:<(setupScratch+6)
    sta z:<(setupScratch+12)
    lda a:SetupObject::z,x
    sta z:<(setupScratch+8)
    stx z:<(setupScratch+14)
    ply
    rts

; Script command: clears the frame map buffer 7F:BC00-BFFF by fixed-source DMA.
ObjAnim_ClearBgMap:
    .a16
    lda #$BC00
    sta f:WMADDL
    lda #.loword(Setup_ZeroByte)
    sta f:A1TL7
    lda #$0400
    sta f:DASL7
    sep #$20
    .a8
    lda #$01
    sta f:WMADDH
    lda #$08
    sta f:DMAP7
    lda #$80
    sta f:BBAD7
    lda #^Setup_ZeroByte
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    rts

; Script command: sets SETUPOBJ_DRAW_FLICKER.
ObjAnim_StartFlicker:
    ldx z:<setupCurObject
    lda a:SetupObject::drawFlags,x
    .a16
    ora #SETUPOBJ_DRAW_FLICKER
    sta a:SetupObject::drawFlags,x
    rts

; Script command: clears SETUPOBJ_DRAW_FLICKER and SETUPOBJ_DRAW_HIDDEN.
ObjAnim_StopFlicker:
    ldx z:<setupCurObject
    lda a:SetupObject::drawFlags,x
    .a16
    and #$FFFF^(SETUPOBJ_DRAW_HIDDEN|SETUPOBJ_DRAW_FLICKER)
    sta a:SetupObject::drawFlags,x
    rts

; Script command (word): Setup_RunAnimCommand (object) with it: actor animation command (high byte) with
; its operand (low byte) on actor setupAnimCommandActor.
ObjAnim_RunActorAnimCommand:
    lda [<setupWorkPtr],y
    iny
    iny
    phy
    jsr Setup_RunAnimCommand
    ply
    ldx z:<setupCurObject
    rts

; Script command (word): sets screenY.
ObjAnim_SetScreenY:
    lda [<setupWorkPtr],y
    iny
    iny
    ldx z:<setupCurObject
    sta a:Actor::screenY,x
    rts

; Script command (word): sets pieceXOffset/pieceYOffset.
ObjAnim_SetPieceOffset:
    lda [<setupWorkPtr],y
    ldx z:<setupCurObject
    sta a:SetupObject::pieceXOffset,x
    iny
    iny
    rts

; Script command (script word, flags word, dx, dy): ObjAnim_SpawnChild with explicit flags (also no check for a
; failed allocation).
ObjAnim_SpawnChildWithFlags:
    stz z:<(setupScratch+5)
    stz z:<(setupScratch+7)
    lda [<setupWorkPtr],y
    iny
    iny
    sta z:<(setupScratch+2)
    lda [<setupWorkPtr],y
    iny
    iny
    sta z:<(setupScratch+16)
    jsr SetupObj_GetChildPosition
    phy
    ldy z:<(setupScratch+16)
    .i16
    ldx #.loword(SetupChild_Update)
    jsr SetupObj_Allocate
    lda z:<(setupScratch+2)
    sta a:SetupObject::animScript,x
    lda z:<(setupScratch+10)
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+12)
    sta a:SetupObject::mapY,x
    lda z:<(setupScratch+8)
    sta a:SetupObject::z,x
    lda z:<(setupScratch+14)
    sta a:SetupObject::params,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::params+2,x
    lda z:<(setupScratch+6)
    sta a:SetupObject::params+4,x
    ldx z:<setupCurObject
    ply
    rts
