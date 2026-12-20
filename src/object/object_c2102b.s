; object/object_c2102b.s
; C2:102B-C2:27F2
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export SetupObj_ScrollBgToObject, SetupObj_RunColorCommands, SetupObj_RunActionHandler
.export SetupObj_MarkCharacterContacts, SetupObj_DrawSelfDrawn, SetupObj_SetAnimation
.export SetupObj_UpdateAnimation, SetupObj_NudgeVertical, SetupObj_NudgeHorizontal
.export SetupObj_TestMapCollision, SetupObj_TestCharacterCollision, SetupObj_TestCharacterOverlap
.export SetupObj_AllocateCellLow, SetupObj_DrawPieces, Setup_RunScript, Setup_UnpackSetListToRam
.export Setup_UnpackEntryToRam, Setup_UnpackEntryToVramHigh, Setup_LoadPaletteRow
.export Setup_SetPaletteRow, Setup_CopyPaletteRow, SetupObj_SpawnPaletteTask

; Sets the BG origin from the object (mapX, mapY - z/2) and writes the BG1 (Mode 7) or BG2 scroll
; so the layer follows it; off-screen BG2 frames are parked at x = -$110. Then the screen
; position (SetupObj_UpdateScreenPos).
SetupObj_ScrollBgToObject:
    lda a:SetupObject::mapX,x
    sta a:setupBgOriginX
    lda a:SetupObject::z,x
    lsr a
    eor z:<setupAllOnes
    inc a
    clc
    adc a:SetupObject::mapY,x
    sta a:setupBgOriginY
    lda z:<setupCurFlags
    .a16
    and #SETUPOBJ_MODE7
    eor #SETUPOBJ_MODE7
    tax
    lda a:setupBgOriginX
    clc
    adc a:setupBgFrameX
    sec
    sbc a:cameraX1
    eor #$FFFF
    inc a
    sta a:bg1ScrollX,x
    sta a:setupBgScreenX
    lda z:<setupCurFlags
    bit #SETUPOBJ_MODE7
    bne @loc_C21079
    lda a:setupBgScreenX
    clc
    adc #$0110
    bmi @loc_C21073
    sec
    sbc #$01A0
    bmi @loc_C21079
@loc_C21073:
    lda #$FEF0
    sta a:bg1ScrollX,x
@loc_C21079:
    lda a:cameraY1
    sta z:<setupScratch
    lda a:layer1PixelHeight
    sec
    sbc #$00E0
    cmp z:<setupScratch
    bcs @loc_C21092
    lda a:cameraY1
    sec
    sbc a:layer1PixelHeight
    sta z:<setupScratch
@loc_C21092:
    lda a:setupBgOriginY
    clc
    adc a:setupBgFrameY
    sec
    sbc z:<setupScratch
    sta a:setupBgScreenY
    eor #$FFFF
    inc a
    sta a:bg1ScrollY,x
    ldx z:<setupCurObject
    jsr SetupObj_UpdateScreenPos
    rts

; Runs the object's two colour commands, colorCycle+2/+3 then colorCycle+0/+1 (command, arg).
SetupObj_RunColorCommands:
    sep #$20
    .a8
    lda a:Actor::colorCycle,x
    beq @loc_C210CF
    lda a:Actor::colorCycle+2,x
    beq @loc_C210C3
    xba
    lda a:Actor::colorCycle+3,x
    xba
    txy
    iny
    iny
    jsr SetupObj_DoColorCommand
@loc_C210C3:
    lda a:Actor::colorCycle,x
    xba
    lda a:Actor::colorCycle+1,x
    xba
    txy
    jsr SetupObj_DoColorCommand
@loc_C210CF:
    rep #$20
    .a16
    rts

; Colour command A (8-bit), argument in B: $80 restores the rows from paletteRowIds, $B0 loads
; colour set B (SetupObj_LoadColorSet), $B4 rotates colours, $C0 flashes white, $C1 ends the
; flash (sets $80). In: X = object, Y = the command's address.
SetupObj_DoColorCommand:
    .a8
    cmp #$80
    bne @loc_C210D9
    jmp @loc_C210F6
@loc_C210D9:
    cmp #$B0
    bne @loc_C210E0
    jmp @loc_C2111C
@loc_C210E0:
    cmp #$B4
    bne @loc_C210E7
    jmp SetupObj_RotateRowColors
@loc_C210E7:
    cmp #$C0
    bne @loc_C210EE
    jmp SetupObj_FlashRows
@loc_C210EE:
    cmp #$C1
    bne @loc_C210F5
    jmp SetupObj_EndFlash
@loc_C210F5:
    rts
@loc_C210F6:
    phy
@loc_C210F7:
    lda a:SetupObject::paletteRows,x
    beq @loc_C21115
    rep #$20
    .a16
    phx
    and #$00FF
    tax
    lda a:paletteRowIds,x
    and #$00FF
    jsr Setup_SetPaletteRow
    plx
    sep #$20
    .a8
    inx
    txa
    and #$04
    beq @loc_C210F7
@loc_C21115:
    plx
    stz a:Actor::colorCycle,x
    ldx z:<setupCurObject
    rts
@loc_C2111C:
    phy
    xba
    sta z:<(setupWorkArea+10)
@loc_C21120:
    lda a:SetupObject::paletteRows,x
    beq @loc_C2112E
    jsr SetupObj_LoadColorSet
    inx
    txa
    and #$04
    beq @loc_C21120
@loc_C2112E:
    plx
    stz a:Actor::colorCycle,x
    ldx z:<setupCurObject
    rts

; Copies 7 colours (colours 1-7) of colour set z:$46 from C8:1000 + 30 * set to palette row A.
SetupObj_LoadColorSet:
    phx
    sta z:<(setupWorkArea+18)
    .a8
    lda #$C8
    sta z:<(setupWorkPtr+2)
    rep #$20
    .a16
    lda z:<(setupWorkArea+18)
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda z:<(setupWorkArea+10)
    and #$00FF
    asl a
    sta z:<(setupWorkArea+18)
    asl a
    asl a
    asl a
    asl a
    sbc z:<(setupWorkArea+18)
    adc #.loword(Pal_Sprites)
    sta z:<setupWorkPtr
    .i16
    ldy #$0000
@loc_C2115F:
    lda [<setupWorkPtr],y
    sta a:bgPaletteShadow+2,x
    inx
    inx
    iny
    iny
    cpy #$000E
    bne @loc_C2115F
    sep #$20
    .a8
    plx
    rts

; Rotates the colour range z:$46 (high nibble = first, low = last colour) in each paletteRows row.
SetupObj_RotateRowColors:
    xba
    sta z:<(setupWorkArea+10)
@loc_C21174:
    lda a:SetupObject::paletteRows,x
    beq @loc_C21184
    phx
    jsr SetupObj_RotateColorRange
    plx
    inx
    txa
    .a8
    and #$04
    beq @loc_C21174
@loc_C21184:
    ldx z:<setupCurObject
    rts

; Rotates colours first-last of palette row A one step up in bgPaletteShadow. 8-bit A in/out.
SetupObj_RotateColorRange:
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    sta z:<(setupWorkArea+26)
    lda z:<(setupWorkArea+10)
    and #$00F0
    lsr a
    lsr a
    lsr a
    adc z:<(setupWorkArea+26)
    sta z:<(setupWorkArea+34)
    lda z:<(setupWorkArea+10)
    and #$000F
    asl a
    adc z:<(setupWorkArea+26)
    tay
    sec
    sbc #$0002
    tax
    lda a:bgPaletteShadow,y
    sta z:<setupScratch
@loc_C211B2:
    lda a:bgPaletteShadow,x
    sta a:bgPaletteShadow,y
    txy
    dex
    dex
    cpy z:<(setupWorkArea+34)
    bne @loc_C211B2
    lda z:<setupScratch
    sta a:bgPaletteShadow,y
    sep #$20
    .a8
    rts

; Copies palette row 1 (white) over each paletteRows row and sets colorCycle = $C1.
SetupObj_FlashRows:
    phy
@loc_C211C8:
    lda a:SetupObject::paletteRows,x
    beq @loc_C211E3
    rep #$20
    .a16
    phx
    and #$00FF
    tax
    lda #$0001
    jsr Setup_CopyPaletteRow
    plx
    sep #$20
    .a8
    inx
    txa
    and #$04
    beq @loc_C211C8
@loc_C211E3:
    plx
    lda #$C1
    sta a:Actor::colorCycle,x
    ldx z:<setupCurObject
    rts

; Sets colorCycle = $80, so the next frame restores the rows.
SetupObj_EndFlash:
    ldx z:<setupCurObject
    .a8
    lda #$80
    sta a:Actor::colorCycle,x
    rts

; Applies gravity (SETUPOBJ_DRAW_GRAVITY), then calls actionHandler through JMP (setupWorkPtr),
; unless event flag 255 bit 0, dialogueRequests bit 6, effectState $C0 or no handler.
SetupObj_RunActionHandler:
    lda a:SetupObject::drawFlags,x
    .a16
    bit #SETUPOBJ_DRAW_GRAVITY
    beq @loc_C211FF
    jsr SetupObj_ApplyGravity
@loc_C211FF:
    lda f:eventFlags+255
    bit #$0001
    bne @loc_C21225
    lda a:dialogueRequests
    bit #$0040
    bne @loc_C21225
    lda a:Actor::effectState,x
    and #$00FF
    cmp #$00C0
    beq @loc_C21225
    lda a:SetupObject::actionHandler,x
    beq @loc_C21225
    sta z:<setupWorkPtr
    jmp (setupWorkPtr)
@loc_C21225:
    rts

; Adds zSpeed to z (clamped at 0, which also stops the fall) and setupGravity to zSpeed.
SetupObj_ApplyGravity:
    lda a:SetupObject::zSpeedSub,x
    clc
    adc a:SetupObject::zSub,x
    sta a:SetupObject::zSub,x
    lda a:SetupObject::zSpeed,x
    adc a:SetupObject::z,x
    sta a:SetupObject::z,x
    bpl @loc_C21247
    stz a:SetupObject::zSub,x
    stz a:SetupObject::z,x
    stz a:SetupObject::zSpeedSub,x
    stz a:SetupObject::zSpeed,x
@loc_C21247:
    lda a:SetupObject::zSpeedSub,x
    clc
    adc a:setupGravity
    sta a:SetupObject::zSpeedSub,x
    lda a:SetupObject::zSpeed,x
    adc a:setupGravity+2
    sta a:SetupObject::zSpeed,x
    rts

; For a SETUPOBJ_SOLID object below z $40: tests each character against the object's size
; (D9:7F09 by sizeIndex, at mapY + groundOffset) and sets its block bits. Out: carry clear.
SetupObj_MarkCharacterContacts:
    lda a:SetupObject::flags,x
    .a16
    bit #SETUPOBJ_SOLID
    beq @loc_C212A0
    lda a:SetupObject::z,x
    cmp #$0040
    bcs @loc_C212A0
    lda a:SetupObject::mapX,x
    sta z:<bodyBoxX
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::groundOffset,x
    sta z:<bodyBoxY
    lda a:SetupObject::sizeIndex,x
    beq @loc_C212A0
    asl a
    tax
    lda f:Math_SineQuarterBytes+297,x
    and #$00FF
    sta z:<bodyBoxHalfWidth
    lda f:Math_SineQuarterBytes+298,x
    and #$00FF
    sta z:<bodyBoxHalfHeight
    .i16
    ldy #$0000
@loc_C21295:
    jsr SetupObj_TestCharacterContact
    iny
    cpy #$0003
    bne @loc_C21295
    ldx z:<setupCurObject
@loc_C212A0:
    clc
    rts

; Character Y against the box in $46-$50: loads its position and size (D9:7F09 by shadowSize).
SetupObj_TestCharacterContact:
    tya
    xba
    asl a
    clc
    .a16
    adc #$E000
    sta z:<bodyContactActor
    tax
    lda a:Actor::slotState,x
    cmp #$0001
    bne @loc_C212E1
    lda a:Actor::xPos,x
    sta z:<charBoxX
    lda a:Actor::yPos,x
    sta z:<charBoxY
    lda a:Actor::xSpeed,x
    sta z:<charSpeed
    lda a:Actor::shadowSize,x
    and #$0003
    inc a
    asl a
    tax
    lda f:Math_SineQuarterBytes+297,x
    and #$00FF
    sta z:<charBoxHalfWidth
    lda f:Math_SineQuarterBytes+298,x
    and #$00FF
    sta z:<charBoxHalfHeight
    jsr SetupObj_SetCharacterBlockBits
@loc_C212E1:
    rts

; If the boxes overlap, sets bit 0 (x) / bit 1 (y) in the character's moveOverride (+$29) when it moves
; toward the object, so the character's movement code blocks that axis. In: z:$95 = character.
SetupObj_SetCharacterBlockBits:
    stz z:<blockBits
    lda z:<bodyBoxX
    sec
    sbc z:<charBoxX
    bpl @loc_C212EF
    .a16
    eor #$FFFF
    inc a
@loc_C212EF:
    sta z:<boxDistance
    lda z:<bodyBoxHalfWidth
    clc
    adc z:<charBoxHalfWidth
    cmp z:<boxDistance
    bcc @loc_C21330
    lda z:<bodyBoxY
    sec
    sbc z:<charBoxY
    bpl @loc_C21305
    eor #$FFFF
    inc a
@loc_C21305:
    sta z:<boxDistance
    lda z:<bodyBoxHalfHeight
    clc
    adc z:<charBoxHalfHeight
    cmp z:<boxDistance
    bcc @loc_C21330
    lda z:<bodyBoxX
    sec
    sbc z:<charBoxX
    eor z:<(charBoxHalfWidth+1)
    bmi @loc_C21320
    lda #$0001
    ora z:<blockBits
    sta z:<blockBits
@loc_C21320:
    lda z:<bodyBoxY
    sec
    sbc z:<charBoxY
    eor z:<charSpeed
    bmi @loc_C21330
    lda #$0002
    ora z:<blockBits
    sta z:<blockBits
@loc_C21330:
    sep #$20
    .a8
    ldx z:<bodyContactActor
    lda z:<blockBits
    ora a:Actor::moveOverride,x
    sta a:Actor::moveOverride,x
    rep #$20
    .a16
    rts

; Runs the action handler and draws the pieces of every record with a selfDraw word; selfDraw
; bit 1 toggles each frame (drawn every other frame) unless mapEntityMode bit 6.
SetupObj_DrawSelfDrawn:
    lda a:oamIndex
    lsr a
    lsr a
    sta z:<setupOamSlot
    lda a:oamHighBit
    sta z:<ram_7E0281
    .a16
    lda #$0080
    sta z:<ram_7E0283
    .i16
    ldy #$0000
@loc_C21353:
    tya
    xba
    asl a
    clc
    adc #$E600
    sta z:<setupCurObject
    tax
    lda a:SetupObject::selfDraw,x
    beq @loc_C21380
    lda a:mapEntityMode
    bit #$0040
    bne @loc_C21378
    lda a:SetupObject::selfDraw,x
    eor #$0002
    sta a:SetupObject::selfDraw,x
    bit #$0002
    beq @loc_C21380
@loc_C21378:
    phy
    jsr SetupObj_RunActionHandler
    jsr SetupObj_DrawPieces
    ply
@loc_C21380:
    iny
    cpy #$0009
    bne @loc_C21353
    lda z:<setupOamSlot
    asl a
    asl a
    sta a:oamIndex
    lda #$0001
    sta a:setupDrawnFlag
    rts

; Starts sprite script A: animScript = A, animPos = 0, animDelay = 1, frame bank $CA.
SetupObj_SetAnimation:
    sta a:SetupObject::animScript,x
    .a16
    lda #$0001
    sta a:SetupObject::animDelay,x
    stz a:SetupObject::animPos,x
    sep #$20
    .a8
    stz a:Actor::struckMask,x
    lda #$CA
    sta a:SetupObject::framePtr+2,x
    rep #$20
    .a16
    rts

; Counts animDelay down and steps the script at 0; SETUPOBJ_CELL_TILES objects allocate their
; frame cells and rebuild the frame every frame, others only on a step.
SetupObj_UpdateAnimation:
    lda a:SetupObject::flags,x
    bpl @loc_C213D0
    sep #$20
    .a8
    lda #$C1
    sta z:<(setupWorkPtr+2)
    lda a:SetupObject::animDelay,x
    beq @loc_C213C5
    dec a:SetupObject::animDelay,x
    bne @loc_C213C5
    jsr SetupObj_StepAnimScript
@loc_C213C5:
    rep #$20
    .a16
    jsr SetupObj_AllocateFrameCells
    jsr SetupObj_BuildFrame
    rep #$20
    rts
@loc_C213D0:
    sep #$20
    .a8
    lda #$C1
    sta z:<(setupWorkPtr+2)
    lda a:SetupObject::animDelay,x
    beq @loc_C213E8
    dec a:SetupObject::animDelay,x
    bne @loc_C213E8
    jsr SetupObj_StepAnimScript
    rep #$20
    .a16
    jsr SetupObj_BuildFrame
@loc_C213E8:
    rep #$20
    rts

; Runs commands (odd bytes, SetupObj_RunAnimCommand) up to the next frame entry: frame pointer
; (2 bytes, even low byte) and delay. Scripts at DB:F9A8[animScript], bank C1 (setupWorkPtr+2).
SetupObj_StepAnimScript:
    rep #$20
    .a16
    lda a:SetupObject::animScript,x
    asl a
    tax
    lda f:SetupAnim_ScriptTable,x
    sta z:<setupWorkPtr
    ldx z:<setupCurObject
    sep #$20
    .a8
    ldy a:SetupObject::animPos,x
@loc_C213FF:
    lda [<setupWorkPtr],y
    sta z:<(setupWorkArea+42)
    iny
    bit #$01
    beq @loc_C2140F
    jsr SetupObj_RunAnimCommand
    sep #$20
    bra @loc_C213FF
@loc_C2140F:
    sta a:SetupObject::framePtr,x
    lda [<setupWorkPtr],y
    sta a:SetupObject::framePtr+1,x
    iny
    lda [<setupWorkPtr],y
    sta a:SetupObject::animDelay,x
    iny
    rep #$20
    .a16
    tya
    sta a:SetupObject::animPos,x
    rts

; Runs sprite script command A (odd, $01-$33) through ObjAnim_CommandHandlers. In: Y = the
; position after the command byte; commands read arguments with [setupWorkPtr],y.
SetupObj_RunAnimCommand:
    rep #$20
    .a16
    and #$00FE
    tax
    jmp (.loword(ObjAnim_CommandHandlers),x)

; 26 command handlers for the sprite script, indexed by command byte & $FE.
ObjAnim_CommandHandlers:
    .addr .loword(ObjAnim_ToggleHFlip)
    .addr .loword(ObjAnim_ToggleVFlip)
    .addr .loword(ObjAnim_ClearHFlip)
    .addr .loword(ObjAnim_SetHFlip)
    .addr .loword(ObjAnim_ClearVFlip)
    .addr .loword(ObjAnim_SetVFlip)
    .addr .loword(ObjAnim_Move)
    .addr .loword(ObjAnim_Nop)
    .addr .loword(ObjAnim_Jump)
    .addr .loword(ObjAnim_SetParam)
    .addr .loword(ObjAnim_StartScript)
    .addr .loword(ObjAnim_Sound)
    .addr .loword(ObjAnim_SetFrameBank)
    .addr .loword(ObjAnim_Restart)
    .addr .loword(ObjAnim_SetLinkedReaction)
    .addr .loword(ObjAnim_PlaceLinked)
    .addr .loword(ObjAnim_SetLinkedAnimStep)
    .addr .loword(ObjAnim_SetLinkedSpeed)
    .addr .loword(ObjAnim_SpawnChild)
    .addr .loword(ObjAnim_ClearBgMap)
    .addr .loword(ObjAnim_StartFlicker)
    .addr .loword(ObjAnim_StopFlicker)
    .addr .loword(ObjAnim_RunActorAnimCommand)
    .addr .loword(ObjAnim_SetScreenY)
    .addr .loword(ObjAnim_SetPieceOffset)
    .addr .loword(ObjAnim_SpawnChildWithFlags)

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
    beq @loc_C214C4
    lda z:<(setupWorkArea+44)
    eor #$FF
    inc a
    sta z:<(setupWorkArea+44)
@loc_C214C4:
    iny
    lda [<setupWorkPtr],y
    sta z:<(setupWorkArea+46)
    lda a:SetupObject::flags,x
    bit #$80
    beq @loc_C214D7
    lda z:<(setupWorkArea+46)
    eor #$FF
    inc a
    sta z:<(setupWorkArea+46)
@loc_C214D7:
    lda z:<(setupWorkArea+44)
    bpl @loc_C214DF
    lda #$FF
    sta z:<(setupWorkArea+45)
@loc_C214DF:
    lda z:<(setupWorkArea+46)
    bpl @loc_C214E7
    lda #$FF
    sta z:<(setupWorkArea+47)
@loc_C214E7:
    iny
    phy
    rep #$20
    .a16
    lda z:<(setupWorkArea+44)
    clc
    adc a:SetupObject::mapX,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C214FE
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C2150A
@loc_C214FE:
    lda a:SetupObject::mapX,x
    sec
    sbc z:<(setupWorkArea+44)
    sta a:SetupObject::mapX,x
    jsr SetupObj_NudgeVertical
@loc_C2150A:
    lda z:<(setupWorkArea+46)
    clc
    adc a:SetupObject::mapY,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C2151D
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C21529
@loc_C2151D:
    lda a:SetupObject::mapY,x
    sec
    sbc z:<(setupWorkArea+46)
    sta a:SetupObject::mapY,x
    jsr SetupObj_NudgeHorizontal
@loc_C21529:
    ply
    rts

; Nudges the object 2 pixels down (up if blockedDirs bit 1) unless that collides.
SetupObj_NudgeVertical:
    lda a:SetupObject::blockedDirs,x
    .a16
    bit #$0002
    bne @loc_C21552
    lda a:SetupObject::mapY,x
    clc
    adc #$0002
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C21547
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C21551
@loc_C21547:
    lda a:SetupObject::mapY,x
    sec
    sbc #$0002
    sta a:SetupObject::mapY,x
@loc_C21551:
    rts
@loc_C21552:
    lda a:SetupObject::mapY,x
    clc
    adc #$FFFE
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C21566
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C21570
@loc_C21566:
    lda a:SetupObject::mapY,x
    sec
    sbc #$FFFE
    sta a:SetupObject::mapY,x
@loc_C21570:
    rts

; Nudges the object 2 pixels right (left if blockedDirs bit 0) unless that collides.
SetupObj_NudgeHorizontal:
    lda a:SetupObject::blockedDirs,x
    .a16
    bit #$0001
    bne @loc_C21598
    lda a:SetupObject::mapX,x
    clc
    adc #$0002
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C2158D
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C21597
@loc_C2158D:
    lda a:SetupObject::mapX,x
    sec
    sbc #$0002
    sta a:SetupObject::mapX,x
@loc_C21597:
    rts
@loc_C21598:
    lda a:SetupObject::mapX,x
    clc
    adc #$FFFE
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C215AC
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C215B6
@loc_C215AC:
    lda a:SetupObject::mapX,x
    sec
    sbc #$FFFE
    sta a:SetupObject::mapX,x
@loc_C215B6:
    rts

; Out: carry set if the object, with SETUPOBJ_MAP_COLLISION, hits a wall tile at one of its four
; edges (box from D9:7EE5 by sizeIndex); also reads its ground layer. Collision map 7F:0000
; (+$4000 for flag bit 1 or actors+11 bit 15), tile attributes 7F:B800 (+$400).
SetupObj_TestMapCollision:
    lda a:SetupObject::flags,x
    sta z:<setupCurFlags
    lda a:SetupObject::mapX,x
    cmp a:layer1PixelWidth
    bcs @loc_C215D2
    sta z:<setupWorkArea
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::groundOffset,x
    cmp a:layer1PixelHeight
    bcc @loc_C215D3
@loc_C215D2:
    rts
@loc_C215D3:
    sta z:<(setupWorkArea+2)
    lda a:SetupObject::sizeIndex,x
    asl a
    tax
    lda f:Math_SineQuarterBytes+261,x
    .a16
    and #$00FF
    sta z:<(setupWorkArea+4)
    lda f:Math_SineQuarterBytes+262,x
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
    beq @loc_C21614
    lda #$4000
    clc
    adc z:<setupSrcPtr
    sta z:<setupSrcPtr
    lda #$0400
    clc
    adc z:<setupDestPtr
    sta z:<setupDestPtr
@loc_C21614:
    lda a:.loword(actors+Actor::layerFlags)
    bpl @loc_C21629
    lda z:<setupSrcPtr
    clc
    adc #$4000
    sta z:<setupSrcPtr
    lda z:<setupDestPtr
    clc
    adc #$0400
    sta z:<setupDestPtr
@loc_C21629:
    ldx z:<setupCurObject
    jsr SetupObj_ReadGroundLayer
    clc
    lda z:<setupCurFlags
    bit #SETUPOBJ_MAP_COLLISION
    beq @loc_C21680
    lda #$0001
    sta z:<(setupWorkArea+52)
    lda z:<setupWorkArea
    clc
    adc z:<(setupWorkArea+4)
    sta z:<(setupWorkArea+48)
    lda z:<(setupWorkArea+2)
    sta z:<(setupWorkArea+50)
    jsr SetupObj_TestTileAt
    bcs @loc_C21680
    lda #$0004
    sta z:<(setupWorkArea+52)
    lda z:<setupWorkArea
    sec
    sbc z:<(setupWorkArea+4)
    sta z:<(setupWorkArea+48)
    jsr SetupObj_TestTileAt
    bcs @loc_C21680
    lda #$0002
    sta z:<(setupWorkArea+52)
    lda z:<setupWorkArea
    sta z:<(setupWorkArea+48)
    lda z:<(setupWorkArea+2)
    clc
    adc z:<(setupWorkArea+6)
    sta z:<(setupWorkArea+50)
    jsr SetupObj_TestTileAt
    bcs @loc_C21680
    lda #$0008
    sta z:<(setupWorkArea+52)
    lda z:<(setupWorkArea+2)
    sec
    sbc z:<(setupWorkArea+6)
    sta z:<(setupWorkArea+50)
    jsr SetupObj_TestTileAt
@loc_C21680:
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

; Out: carry set if the tile at ($6C, $6E) is a wall for the object's layer (attribute bits 0-1
; with layerFlags = 3, or high nibble 1); then contactBits |= z:$70 and the direction is
; blocked (SetupObj_SetBlockedDir).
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
    beq @loc_C216F7
    iny
    iny
    lda [<setupDestPtr],y
    and #$00F0
    cmp #$0010
    beq @loc_C216F7
    clc
    rts
@loc_C216F7:
    lda z:<(setupWorkArea+52)
    ora a:SetupObject::contactBits,x
    sta a:SetupObject::contactBits,x
    jsr SetupObj_SetBlockedDir
    ldx z:<setupCurObject
    sec
    rts

; Records direction z:$70 (1 right, 2 down, 4 left, 8 up) in blockedDirs, clearing the opposite
; one (mask D9:7EE0).
SetupObj_SetBlockedDir:
    sep #$20
    .a8
    lda z:<(setupWorkArea+52)
    lsr a
    tax
    lda f:Math_SineQuarterBytes+256,x
    ldx z:<setupCurObject
    and a:SetupObject::blockedDirs,x
    sta a:SetupObject::blockedDirs,x
    rep #$20
    .a16
    lda z:<(setupWorkArea+52)
    ora a:SetupObject::blockedDirs,x
    sta a:SetupObject::blockedDirs,x
    rts

; Out: carry set if the SETUPOBJ_SOLID object (z below $40) overlaps a live character.
SetupObj_TestCharacterCollision:
    lda a:SetupObject::flags,x
    .a16
    bit #SETUPOBJ_SOLID
    beq @loc_C217A7
    lda a:SetupObject::z,x
    cmp #$0040
    bcs @loc_C217A7
    lda a:SetupObject::mapX,x
    sta z:<bodyBoxX
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::groundOffset,x
    sta z:<bodyBoxY
    lda a:SetupObject::sizeIndex,x
    asl a
    tax
    lda f:Math_SineQuarterBytes+297,x
    and #$00FF
    sta z:<bodyBoxHalfWidth
    lda f:Math_SineQuarterBytes+298,x
    and #$00FF
    sta z:<bodyBoxHalfHeight
    .i16
    ldy #$0000
@loc_C2175B:
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::slotState,x
    cmp #$0001
    bne @loc_C2179F
    lda a:Actor::status,x
    bit #$8000
    bne @loc_C2179F
    lda a:Actor::xPos,x
    sta z:<charBoxX
    lda a:Actor::yPos,x
    sta z:<charBoxY
    lda a:Actor::shadowSize,x
    and #$0003
    inc a
    asl a
    tax
    lda f:Math_SineQuarterBytes+297,x
    and #$00FF
    sta z:<charBoxHalfWidth
    lda f:Math_SineQuarterBytes+298,x
    and #$00FF
    sta z:<charBoxHalfHeight
    jsr SetupObj_TestCharacterOverlap
    bcc @loc_C2179F
    sec
    rts
@loc_C2179F:
    iny
    cpy #$0003
    bne @loc_C2175B
    ldx z:<setupCurObject
@loc_C217A7:
    clc
    rts

; Out: carry set if box $46/$48, $4E/$50 overlaps box $56/$58, $5E/$60; sets bit 4+Y of
; contactBits for character Y.
SetupObj_TestCharacterOverlap:
    lda z:<bodyBoxX
    sec
    sbc z:<charBoxX
    bpl @loc_C217B4
    .a16
    eor #$FFFF
    inc a
@loc_C217B4:
    sta z:<boxDistance
    lda z:<bodyBoxHalfWidth
    clc
    adc z:<charBoxHalfWidth
    cmp z:<boxDistance
    bcc @loc_C217E3
    lda z:<bodyBoxY
    sec
    sbc z:<charBoxY
    bpl @loc_C217CA
    eor #$FFFF
    inc a
@loc_C217CA:
    sta z:<boxDistance
    lda z:<bodyBoxHalfHeight
    clc
    adc z:<charBoxHalfHeight
    cmp z:<boxDistance
    bcc @loc_C217E3
    ldx z:<setupCurObject
    tya
    asl a
    asl a
    asl a
    asl a
    ora a:SetupObject::contactBits,x
    sta a:SetupObject::contactBits,x
    sec
@loc_C217E3:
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

; Script command (word): plays sound n (C2:30E3, X = $0F).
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

; Script command (byte): sets Actor::reaction of the linked actor (linkedSlot) unless it is disabled
; (status & $C568) or has an effect running; the byte is skipped either way.
ObjAnim_SetLinkedReaction:
    ldx z:<setupCurObject
    lda a:SetupObject::linkedSlot,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::status,x
    and #$C568
    bne @loc_C21868
    lda a:Actor::effectState,x
    and #$00FF
    bne @loc_C21868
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
@loc_C21868:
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
    bpl @loc_C21888
    lda #$FF
    sta z:<(setupScratch+5)
@loc_C21888:
    iny
    lda [<setupWorkPtr],y
    sta z:<(setupScratch+6)
    bpl @loc_C21893
    lda #$FF
    sta z:<(setupScratch+7)
@loc_C21893:
    iny
    rep #$20
    .a16
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_HFLIP
    beq @loc_C218A6
    lda z:<(setupScratch+4)
    eor #$FFFF
    inc a
    sta z:<(setupScratch+4)
@loc_C218A6:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_VFLIP
    beq @loc_C218B6
    lda z:<(setupScratch+6)
    eor #$FFFF
    inc a
    sta z:<(setupScratch+6)
@loc_C218B6:
    lda a:SetupObject::linkedSlot,x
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

; Script command (step, active): sets the linked actor's animStep, animStepActive and moveTimer (+$0A),
; and stops it.
ObjAnim_SetLinkedAnimStep:
    ldx z:<setupCurObject
    lda a:SetupObject::linkedSlot,x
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

; Script command (x, y, n bytes): sets the linked actor's xSpeed, ySpeed and moveTimer (+$0A: frames to keep moving).
ObjAnim_SetLinkedSpeed:
    ldx z:<setupCurObject
    lda a:SetupObject::linkedSlot,x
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

; Script command (script word, dx, dy): spawns child object $31D4 (object_2) at the offset with
; sprite script n; params = parent record, dx, dy.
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
    bpl @loc_C21984
    lda #$FF
    sta z:<(setupScratch+5)
@loc_C21984:
    iny
    lda [<setupWorkPtr],y
    sta z:<(setupScratch+6)
    bpl @loc_C2198F
    lda #$FF
    sta z:<(setupScratch+7)
@loc_C2198F:
    iny
    phy
    rep #$20
    .a16
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_HFLIP
    beq @loc_C219A5
    lda z:<(setupScratch+4)
    eor #$FFFF
    inc a
    sta z:<(setupScratch+4)
@loc_C219A5:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_VFLIP
    beq @loc_C219B5
    lda z:<(setupScratch+6)
    eor #$FFFF
    inc a
    sta z:<(setupScratch+6)
@loc_C219B5:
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
    lda #$0D52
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
    lda #$C2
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

; Script command (word): Setup_RunAnimCommand (object_2) with it: engine_3 animation command (high byte) with
; its operand (low byte) on actor setupAnimCommandActor. Was ObjAnim_RunAnimScriptCommand; the header said "third
; interpreter", which is ScriptedObj_RunAction (C2:377A), not this (review-c).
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

; Script command (script word, flags word, dx, dy): ObjAnim_SpawnChild with explicit flags.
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

; Makes sure every 16x16 cell of the current frame is in VRAM: low slots for SETUPOBJ_LOW_CELLS
; objects, high slots otherwise.
SetupObj_AllocateFrameCells:
    lda a:SetupObject::flags,x
    .a16
    bit #SETUPOBJ_LOW_CELLS
    beq @loc_C21A8D
    jsr SetupObj_AllocateCellsLow
    rts
@loc_C21A8D:
    jsr SetupObj_AllocateCellsHigh
    rts

; For each piece of the frame at framePtr (count byte, 4-byte pieces, tile = 9 bits), allocates
; the cell in the low slots. Out: carry set if the upload queue is full.
SetupObj_AllocateCellsLow:
    lda a:SetupObject::framePtr,x
    sta z:<(setupWorkArea+50)
    sep #$20
    .a8
    lda a:SetupObject::framePtr+2,x
    sta z:<(setupWorkArea+52)
    lda [<(setupWorkArea+50)]
    beq @loc_C21AC4
    sta z:<(setupWorkArea+42)
    rep #$20
    .a16
    sep #$10
    .i8
    inc z:<(setupWorkArea+50)
    ldy #$03
    ldx #$00
@loc_C21AAD:
    lda [<(setupWorkArea+50)],y
    and #$01FF
    phx
    jsr SetupObj_AllocateCellLow
    plx
    bcs @loc_C21AC5
    tya
    clc
    adc #$0004
    tay
    inx
    cpx z:<(setupWorkArea+42)
    bne @loc_C21AAD
@loc_C21AC4:
    clc
@loc_C21AC5:
    rep #$30
    .i16
    ldx z:<setupCurObject
    rts

; As SetupObj_AllocateCellsLow for the high slots ($30-$4C).
SetupObj_AllocateCellsHigh:
    lda a:SetupObject::framePtr,x
    sta z:<(setupWorkArea+50)
    sep #$20
    .a8
    lda a:SetupObject::framePtr+2,x
    sta z:<(setupWorkArea+52)
    lda [<(setupWorkArea+50)]
    beq @loc_C21AFD
    sta z:<(setupWorkArea+42)
    rep #$20
    .a16
    sep #$10
    .i8
    inc z:<(setupWorkArea+50)
    ldy #$03
    ldx #$00
@loc_C21AE6:
    lda [<(setupWorkArea+50)],y
    and #$01FF
    phx
    jsr SetupObj_AllocateCellHigh
    plx
    bcs @loc_C21AFE
    tya
    clc
    adc #$0004
    tay
    inx
    cpx z:<(setupWorkArea+42)
    bne @loc_C21AE6
@loc_C21AFD:
    clc
@loc_C21AFE:
    rep #$30
    .i16
    ldx z:<setupCurObject
    rts

; Finds the cell's slot or registers it in a free low slot. In: A = tile number.
SetupObj_AllocateCellLow:
    jsr SetupObj_GetCellKey
    sep #$20
    .a8
    jsr SetupObj_FindCellLow
    bcc @loc_C21B15
    jsr SetupObj_FindFreeSlotLow
    bcs @loc_C21B15
    jsr SetupObj_RegisterCellLow
@loc_C21B15:
    rep #$20
    .a16
    rts

; Finds the cell's slot or registers it in a free high slot. In: A = tile number.
SetupObj_AllocateCellHigh:
    jsr SetupObj_GetCellKey
    sep #$20
    .a8
    jsr SetupObj_FindCellHigh
    bcc @loc_C21B2A
    jsr SetupObj_FindFreeSlotHigh
    bcs @loc_C21B2A
    jsr SetupObj_RegisterCellHigh
@loc_C21B2A:
    rep #$20
    .a16
    rts

; z:$68 = the 16x16 cell key of tile A ((A & $1E0) / 4 | (A & $0F) / 2); z:$6C = A.
SetupObj_GetCellKey:
    sta z:<(setupWorkArea+48)
    .a16
    and #$000F
    lsr a
    sta z:<(setupWorkArea+46)
    lda z:<(setupWorkArea+48)
    and #$01E0
    lsr a
    lsr a
    ora z:<(setupWorkArea+46)
    sta z:<(setupWorkArea+44)
    rts

; Out: carry clear if cell z:$68 is in a low slot (0 to cellLowNext - 1). 8-bit A.
SetupObj_FindCellLow:
    .i8
    ldx #$00
    lda z:<(setupWorkArea+44)
@loc_C21B45:
    cmp a:cellSlotTiles,x
    beq @loc_C21B51
    inx
    cpx a:cellLowNext
    bcc @loc_C21B45
    rts
@loc_C21B51:
    clc
    rts

; Out: carry clear if cell z:$68 is in a high slot ($30 to cellHighNext - 1). 8-bit A.
SetupObj_FindCellHigh:
    .i8
    ldx #$30
    lda z:<(setupWorkArea+44)
@loc_C21B57:
    cmp a:cellSlotTiles,x
    beq @loc_C21B63
    inx
    cpx a:cellHighNext
    bcc @loc_C21B57
    rts
@loc_C21B63:
    clc
    rts

; Out: A = the first low slot from cellLowNext that is free (bit 7 set, not $80/$FE), carry
; clear; carry set if none.
SetupObj_FindFreeSlotLow:
    ldx a:cellLowNext
@loc_C21B68:
    lda a:cellSlotTiles,x
    bpl @loc_C21B78
    .a8
    cmp #$FE
    beq @loc_C21B78
    cmp #$80
    beq @loc_C21B78
    txa
    clc
    rts
@loc_C21B78:
    inx
    .i8
    cpx #$4D
    bne @loc_C21B68
    sec
    rts

; Out: A = the first high slot from cellHighNext holding $80 (free), carry clear; else carry set.
SetupObj_FindFreeSlotHigh:
    ldx a:cellHighNext
@loc_C21B82:
    lda a:cellSlotTiles,x
    .a8
    cmp #$80
    bne @loc_C21B8C
    txa
    clc
    rts
@loc_C21B8C:
    inx
    .i8
    cpx #$4D
    bne @loc_C21B82
    sec
    rts

; Registers cell z:$68 in low slot A (cellSlotOfTile, cellSlotTiles) and queues its upload
; (cellUploadQueue: source 7F:2000+, VRAM address from D9:7F35); at most 22 uploads a frame
; (carry set when full).
SetupObj_RegisterCellLow:
    ldx z:<(setupWorkArea+44)
    sta a:cellSlotOfTile,x
    tax
    lda z:<(setupWorkArea+44)
    sta a:cellSlotTiles,x
    stx z:<(setupWorkArea+46)
    lda z:<cellUploadCount
    .a8
    cmp #$16
    bcs @loc_C21BE3
    asl a
    asl a
    tax
    stx z:<(setupWorkArea+44)
    inc z:<cellUploadCount
    lda z:<(setupWorkArea+46)
    inc a
    sta a:cellLowNext
    rep #$20
    .a16
    lda z:<(setupWorkArea+48)
    asl a
    asl a
    asl a
    asl a
    asl a
    cmp #$2000
    bcc @loc_C21BC5
    clc
    adc #$2000
@loc_C21BC5:
    clc
    adc #$2000
    sta a:cellUploadQueue,x
    lda z:<(setupWorkArea+46)
    asl a
    tax
    lda f:Math_SineQuarterBytes+341,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    ldx z:<(setupWorkArea+44)
    sta a:cellUploadQueue+2,x
    clc
    rts
@loc_C21BE3:
    sec
    rts

; As SetupObj_RegisterCellLow, for a high slot (advances cellHighNext).
SetupObj_RegisterCellHigh:
    ldx z:<(setupWorkArea+44)
    sta a:cellSlotOfTile,x
    tax
    lda z:<(setupWorkArea+44)
    sta a:cellSlotTiles,x
    stx z:<(setupWorkArea+46)
    lda z:<cellUploadCount
    .a8
    cmp #$16
    bcs @loc_C21C35
    asl a
    asl a
    tax
    stx z:<(setupWorkArea+44)
    inc z:<cellUploadCount
    lda z:<(setupWorkArea+46)
    inc a
    sta a:cellHighNext
    rep #$20
    .a16
    lda z:<(setupWorkArea+48)
    asl a
    asl a
    asl a
    asl a
    asl a
    cmp #$2000
    bcc @loc_C21C17
    clc
    adc #$2000
@loc_C21C17:
    clc
    adc #$2000
    sta a:cellUploadQueue,x
    lda z:<(setupWorkArea+46)
    asl a
    tax
    lda f:Math_SineQuarterBytes+341,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    ldx z:<(setupWorkArea+44)
    sta a:cellUploadQueue+2,x
    clc
    rts
@loc_C21C35:
    sec
    rts

; Builds the current frame from framePtr: a sprite frame (count byte >= 0) becomes the piece
; list at setupCurPieces (7E:F800 + $80 per object); a BG frame (bit 7) is drawn into the frame
; map by SetupObj_DrawBgFrameBlocks. Then the frame's boxes (SetupObj_LoadFrameBoxes).
SetupObj_BuildFrame:
    lda a:SetupObject::framePtr,x
    sta z:<setupSrcPtr
    lda a:SetupObject::framePtr+2,x
    sta z:<(setupSrcPtr+2)
    lda [<setupSrcPtr]
    bmi @bgFrame
    lda a:SetupObject::pieceXOffset,x
    sta z:<setupPieceOffset
    lda z:<setupCurPieces
    sta z:<setupDestPtr
    lda [<setupSrcPtr]
    .a16
    and #$00FF
    sta (<setupDestPtr)
    beq @loc_C21C69
    sta z:<setupPieceCount
    inc z:<setupSrcPtr
    inc z:<setupSrcPtr
    inc z:<setupDestPtr
    stz z:<(setupWorkArea+42)
    lda a:SetupObject::flags,x
    sta z:<setupCurFlags
    jsr SetupObj_BuildPieceList
@loc_C21C69:
    ldx z:<setupCurObject
    jsr SetupObj_LoadFrameBoxes
    rts
@bgFrame:
    lda a:SetupObject::pieceXOffset,x
    sta z:<setupPieceOffset
    sep #$10
    .i8
    lda [<setupSrcPtr]
    and #$00FF
    sta z:<(setupWorkArea+42)
    ldy #$02
    lda [<setupSrcPtr],y
    sta a:setupBgFrameX
    ldy #$04
    lda [<setupSrcPtr],y
    sta a:setupBgFrameY
    lda z:<setupSrcPtr
    clc
    adc #$0006
    sta z:<setupSrcPtr
    jsr SetupObj_DrawBgFrameBlocks
    rep #$10
    .i16
    ldx z:<setupCurObject
    tya
    clc
    adc z:<setupSrcPtr
    sta z:<setupSrcPtr
    jsr SetupObj_LoadFrameBoxes
    rts

; Draws z:$66 BG blocks (6 bytes each: column/row word, width/height word, data pointer in C1).
SetupObj_DrawBgFrameBlocks:
    .i8
    ldx #$00
    ldy #$00
@loc_C21CA8:
    lda [<setupSrcPtr],y
    sta z:<(setupWorkArea+48)
    iny
    iny
    lda [<setupSrcPtr],y
    sta z:<(setupWorkArea+50)
    iny
    iny
    lda z:<(setupWorkArea+51)
    .a16
    and #$00FF
    sta a:setupBgBlockRow
    lda [<setupSrcPtr],y
    sta z:<setupWorkPtr
    iny
    iny
    phx
    phy
    jsr SetupObj_DrawBgBlock
    ply
    plx
    inx
    cpx z:<(setupWorkArea+42)
    bne @loc_C21CA8
    rts

; Draws one BG block into the frame map 7F:BC00 ($40-byte rows): copied raw (first byte 0) or
; unpacked with the mask-and-history scheme; Mode 7 objects use 1-byte cells (upload mode 2),
; others 2-byte (mode 1). Also sets the BG scroll and screen position like SetupObj_ScrollBgToObject.
SetupObj_DrawBgBlock:
    lda z:<mathSector
    .a16
    and #$FF00
    lsr a
    lsr a
    sta z:<(setupWorkArea+54)
    lda z:<mathSector
    and #$00FF
    asl a
    adc z:<(setupWorkArea+54)
    adc #$BC00
    sta z:<setupDestPtr
    sep #$20
    .a8
    lda #$C1
    sta z:<(setupWorkPtr+2)
    lda #$7F
    sta z:<(setupDestPtr+2)
    lda z:<(setupWorkArea+50)
    sta z:<mathOperandA
    lda z:<(setupWorkArea+51)
    sta z:<mathOperandB
    jsr Math_Multiply8
    rep #$30
    .a16
    .i16
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_MODE7
    bne @loc_C21D18
    lda z:<(setupWorkArea+50)
    and #$00FF
    asl a
    sta z:<(setupWorkArea+54)
    lda z:<mathResult
    asl a
    sta z:<(setupWorkArea+56)
    lda #$0001
    bra @loc_C21D26
@loc_C21D18:
    lda z:<(setupWorkArea+50)
    and #$00FF
    sta z:<(setupWorkArea+54)
    lda z:<mathResult
    sta z:<(setupWorkArea+56)
    lda #$0002
@loc_C21D26:
    sta a:setupBgUploadMode
    lda a:SetupObject::flags,x
    and #SETUPOBJ_MODE7
    eor #SETUPOBJ_MODE7
    tax
    lda a:setupBgOriginX
    clc
    adc a:setupBgFrameX
    sec
    sbc a:cameraX1
    eor #$FFFF
    inc a
    sta a:bg1ScrollX,x
    sta a:setupBgScreenX
    lda a:cameraY1
    sta z:<setupScratch
    lda a:layer1PixelHeight
    sec
    sbc #$00E0
    cmp z:<setupScratch
    bcs @loc_C21D61
    lda a:cameraY1
    sec
    sbc a:layer1PixelHeight
    sta z:<setupScratch
@loc_C21D61:
    lda a:setupBgOriginY
    clc
    adc a:setupBgFrameY
    sec
    sbc z:<setupScratch
    sta a:setupBgScreenY
    eor #$FFFF
    inc a
    sta a:bg1ScrollY,x
    ldx z:<setupCurObject
    jsr SetupObj_UpdateScreenPos
    stz z:<setupScratch
    sep #$30
    .a8
    .i8
@copyBlock:
    lda [<setupWorkPtr]
    bne @unpackBlock
    inc z:<setupWorkPtr
    bne @loc_C21D88
    inc z:<(setupWorkPtr+1)
@loc_C21D88:
    ldy #$00
@loc_C21D8A:
    lda [<setupWorkPtr]
    inc z:<setupWorkPtr
    bne @loc_C21D92
    inc z:<(setupWorkPtr+1)
@loc_C21D92:
    sta [<setupDestPtr],y
    rep #$20
    .a16
    dec z:<(setupWorkArea+56)
    sep #$20
    .a8
    beq @loc_C21DB0
    iny
    cpy z:<(setupWorkArea+54)
    bne @loc_C21D8A
    lda z:<setupDestPtr
    clc
    adc #$40
    sta z:<setupDestPtr
    lda z:<(setupDestPtr+1)
    adc #$00
    sta z:<(setupDestPtr+1)
    bra @loc_C21D88
@loc_C21DB0:
    rep #$20
    .a16
    rts
@unpackBlock:
    inc z:<setupWorkPtr
    bne @loc_C21DB9
    inc z:<(setupWorkPtr+1)
@loc_C21DB9:
    ldy #$00
@loc_C21DBB:
    lda [<setupWorkPtr]
    sta z:<(setupScratch+2)
    inc z:<setupWorkPtr
    bne @loc_C21DC5
    inc z:<(setupWorkPtr+1)
@loc_C21DC5:
    ldx #$08
    stx z:<(setupScratch+3)
@loc_C21DC9:
    asl z:<(setupScratch+2)
    bcc @loc_C21DD7
    lda [<setupWorkPtr]
    inc z:<setupWorkPtr
    bne @loc_C21DD9
    inc z:<(setupWorkPtr+1)
    bra @loc_C21DD9
@loc_C21DD7:
    lda z:<(setupScratch+1)
@loc_C21DD9:
    ldx z:<setupScratch
    stx z:<(setupScratch+1)
    sta z:<setupScratch
    sta [<setupDestPtr],y
    rep #$20
    dec z:<(setupWorkArea+56)
    sep #$20
    .a8
    beq @loc_C21E03
    iny
    cpy z:<(setupWorkArea+54)
    bne @loc_C21DFD
    ldy #$00
    lda z:<setupDestPtr
    clc
    adc #$40
    sta z:<setupDestPtr
    lda z:<(setupDestPtr+1)
    adc #$00
    sta z:<(setupDestPtr+1)
@loc_C21DFD:
    dec z:<(setupScratch+3)
    bne @loc_C21DC9
    bra @loc_C21DBB
@loc_C21E03:
    rep #$20
    .a16
    rts

; Loads the frame's hurt, weapon and guard boxes (size word, then offset word if the size is
; non-zero) and mirrors the offsets for SETUPOBJ_HFLIP / SETUPOBJ_VFLIP.
SetupObj_LoadFrameBoxes:
    .i16
    ldy #$0000
    lda [<setupSrcPtr],y
    sta a:SetupObject::hurtBoxSize,x
    beq @loc_C21E17
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::hurtBoxOffset,x
@loc_C21E17:
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::weaponBoxSize,x
    beq @loc_C21E27
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::weaponBoxOffset,x
@loc_C21E27:
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::guardBoxSize,x
    beq @loc_C21E37
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::guardBoxOffset,x
@loc_C21E37:
    sep #$20
    .a8
    lda a:SetupObject::flags,x
    bit #$40
    beq @loc_C21E5B
    lda a:SetupObject::weaponBoxOffset,x
    eor #$FF
    inc a
    sta a:SetupObject::weaponBoxOffset,x
    lda a:SetupObject::hurtBoxOffset,x
    eor #$FF
    inc a
    sta a:SetupObject::hurtBoxOffset,x
    lda a:SetupObject::guardBoxOffset,x
    eor #$FF
    inc a
    sta a:SetupObject::guardBoxOffset,x
@loc_C21E5B:
    lda a:SetupObject::flags,x
    bit #$80
    beq @loc_C21E7D
    lda a:SetupObject::weaponBoxOffset+1,x
    eor #$FF
    inc a
    sta a:SetupObject::weaponBoxOffset+1,x
    lda a:SetupObject::hurtBoxOffset+1,x
    eor #$FF
    inc a
    sta a:SetupObject::hurtBoxOffset+1,x
    lda a:SetupObject::guardBoxOffset+1,x
    eor #$FF
    inc a
    sta a:SetupObject::guardBoxOffset+1,x
@loc_C21E7D:
    rep #$20
    .a16
    rts

; Converts setupPieceCount frame pieces to the piece list (x, y, tile, attr); piece size 8 or 16
; from attribute bit 4, or always 16 for SETUPOBJ_CELL_TILES.
SetupObj_BuildPieceList:
    lda z:<setupCurFlags
    .a16
    bit #SETUPOBJ_CELL_TILES
    bne @fixedSize
@nextPiece:
    sep #$30
    .a8
    .i8
    ldy #$03
    lda [<setupSrcPtr],y
    asl a
    asl a
    asl a
    rol a
    and #$01
    tax
    lda f:SetupObj_PieceSizes,x
    sta z:<(setupWorkArea+52)
    jsr SetupObj_SetPieceX
    jsr SetupObj_SetPieceY
    jsr SetupObj_SetPieceAttr
    rep #$30
    .a16
    .i16
    lda z:<setupSrcPtr
    clc
    adc #$0004
    sta z:<setupSrcPtr
    lda z:<setupDestPtr
    clc
    adc #$0004
    sta z:<setupDestPtr
    inc z:<(setupWorkArea+42)
    lda z:<(setupWorkArea+42)
    cmp z:<setupPieceCount
    bcc @nextPiece
    rts
@fixedSize:
    lda #$0010
    sta z:<(setupWorkArea+52)
@loc_C21EC3:
    sep #$30
    .a8
    .i8
    jsr SetupObj_SetPieceX
    jsr SetupObj_SetPieceY
    jsr SetupObj_SetPieceAttr
    rep #$30
    .a16
    .i16
    lda z:<setupSrcPtr
    clc
    adc #$0004
    sta z:<setupSrcPtr
    lda z:<setupDestPtr
    clc
    adc #$0004
    sta z:<setupDestPtr
    inc z:<(setupWorkArea+42)
    lda z:<(setupWorkArea+42)
    cmp z:<setupPieceCount
    bcc @loc_C21EC3
    rts

SetupObj_PieceSizes:
    .byte $10, $20

; Piece x = frame x + pieceXOffset, mirrored (-(x + size)) for SETUPOBJ_HFLIP. 8-bit A/X/Y.
SetupObj_SetPieceX:
    lda [<setupSrcPtr]
    clc
    adc z:<setupPieceOffset
    sta z:<(setupWorkArea+48)
    lda z:<setupCurFlags
    .a8
    bit #$40
    beq @loc_C21F02
    lda z:<(setupWorkArea+52)
    clc
    adc z:<(setupWorkArea+48)
    eor #$FF
    inc a
    sta z:<(setupWorkArea+48)
@loc_C21F02:
    lda z:<(setupWorkArea+48)
    sta (<setupDestPtr)
    rts

; Piece y = frame y + pieceYOffset, mirrored for SETUPOBJ_VFLIP. 8-bit A/X/Y.
SetupObj_SetPieceY:
    .i8
    ldy #$01
    lda [<setupSrcPtr],y
    clc
    adc z:<(setupPieceOffset+1)
    sta z:<(setupWorkArea+48)
    lda z:<setupCurFlags
    .a8
    bit #$80
    beq @loc_C21F20
    lda z:<(setupWorkArea+52)
    clc
    adc z:<(setupWorkArea+48)
    eor #$FF
    inc a
    sta z:<(setupWorkArea+48)
@loc_C21F20:
    lda z:<(setupWorkArea+48)
    sta (<setupDestPtr),y
    rts

; Piece attribute word: the frame's tile/attr, or for SETUPOBJ_CELL_TILES the tile of the cell's
; VRAM slot (cellSlotOfTile -> D9:7F35); plus paletteBase * 2 in the palette bits, flip bits
; from the object flags. Enters with 8-bit A/X/Y, returns 8-bit A.
SetupObj_SetPieceAttr:
    lda z:<(setupCurFlags+1)
    .a8
    bit #$80
    bne @loc_C21F35
    rep #$20
    .a16
    .i8
    ldy #$02
    lda [<setupSrcPtr],y
    sta z:<(setupWorkArea+48)
    bra @loc_C21F61
@loc_C21F35:
    rep #$20
    ldy #$02
    lda [<setupSrcPtr],y
    sta z:<(setupWorkArea+50)
    and #$000F
    lsr a
    sta z:<(setupWorkArea+46)
    lda z:<(setupWorkArea+50)
    and #$01E0
    lsr a
    lsr a
    ora z:<(setupWorkArea+46)
    tax
    lda a:cellSlotOfTile,x
    asl a
    tax
    lda z:<(setupWorkArea+50)
    and #$FE00
    sta z:<(setupWorkArea+50)
    lda f:Math_SineQuarterBytes+341,x
    ora z:<(setupWorkArea+50)
    sta z:<(setupWorkArea+48)
@loc_C21F61:
    rep #$10
    .i16
    ldx z:<setupCurObject
    lda a:SetupObject::paletteBase,x
    sep #$10
    .i8
    xba
    asl a
    clc
    adc z:<(setupWorkArea+48)
    sta z:<(setupWorkArea+48)
    lda z:<setupCurFlags
    xba
    and #$C000
    eor z:<(setupWorkArea+48)
    ldy #$02
    sta (<setupDestPtr),y
    sep #$20
    .a8
    rts

; Emits the current object's piece list (7E:F800 + $80 per object) into OAM from setupOamSlot
; and advances setupOamSlot by the pieces drawn.
SetupObj_DrawPieces:
    ldx z:<setupCurObject
    jsr SetupObj_UpdateScreenPos
    lda z:<setupCurObject
    sec
    .a16
    sbc #$E600
    lsr a
    lsr a
    clc
    adc #$F800
    sta z:<setupSrcPtr
    lda (<setupSrcPtr)
    and #$00FF
    beq @loc_C21FB4
    sta z:<setupPieceCount
    inc z:<setupSrcPtr
    stz z:<(setupWorkArea+42)
    lda a:SetupObject::flags,x
    sta z:<setupCurFlags
    lda z:<setupOamSlot
    sta z:<setupScratch
    jsr SetupObj_EmitPieces
    lda z:<setupOamSlot
    clc
    adc z:<setupPieceCount
    sta z:<setupOamSlot
    rts
@loc_C21FB4:
    rts

; Emits the pieces last to first at the screen position less z/2; SETUPOBJ_DRAW_LOW_PRIORITY
; uses the low-priority attribute. Off-screen pieces are dropped.
SetupObj_EmitPieces:
    lda a:SetupObject::z,x
    lsr a
    .a16
    eor #$FFFF
    clc
    adc z:<setupScreenY
    sta z:<setupScreenY
    lda z:<setupPieceCount
    dec a
    sta z:<(setupScratch+2)
    asl a
    asl a
    clc
    adc z:<setupSrcPtr
    sta z:<setupSrcPtr
    lda a:SetupObject::drawFlags,x
    bit #SETUPOBJ_DRAW_LOW_PRIORITY
    bne @loc_C21FED
@loc_C21FD5:
    jsr SetupObj_EmitPiece
    bcs @loc_C21FDE
    inc z:<setupScratch
    inc z:<(setupWorkArea+42)
@loc_C21FDE:
    lda z:<setupSrcPtr
    sec
    sbc #$0004
    sta z:<setupSrcPtr
    lda z:<(setupWorkArea+42)
    cmp z:<setupPieceCount
    bcc @loc_C21FD5
    rts
@loc_C21FED:
    jsr SetupObj_EmitPieceLowPriority
    bcs @loc_C21FF6
    inc z:<setupScratch
    inc z:<(setupWorkArea+42)
@loc_C21FF6:
    lda z:<setupSrcPtr
    sec
    sbc #$0004
    sta z:<setupSrcPtr
    lda z:<(setupWorkArea+42)
    cmp z:<setupPieceCount
    bcc @loc_C21FED
    rts

; Copies mapX/mapY to xPos/yPos and computes screenX/screenY by subtracting the camera chosen
; by SETUPOBJ_CAMERA_MASK (with vertical wrap); SETUPOBJ_FIXED_SCREEN_Y keeps screenY; height
; = z / 2.
SetupObj_UpdateScreenPos:
    lda a:SetupObject::mapX,x
    sta z:<setupScreenX
    sta a:Actor::xPos,x
    lda z:<setupCurFlags
    .a16
    and #SETUPOBJ_CAMERA_MASK
    beq @loc_C22020
    dec a
    asl a
    asl a
    tay
    lda z:<setupScreenX
    sec
    sbc a:cameraX1,y
    sta z:<setupScreenX
@loc_C22020:
    lda z:<setupScreenX
    sta a:Actor::screenX,x
    lda a:SetupObject::mapY,x
    sta z:<setupScreenY
    sta a:Actor::yPos,x
    lda z:<setupCurFlags
    and #SETUPOBJ_CAMERA_MASK
    beq @loc_C22054
    dec a
    asl a
    asl a
    tay
    lda z:<setupScreenY
    sec
    sbc a:cameraY1,y
    sta z:<setupScreenY
    lda a:layer1PixelHeight,y
    sec
    sbc #$0070
    cmp a:cameraY1,y
    bcs @loc_C22054
    lda z:<setupScreenY
    clc
    adc a:layer1PixelHeight,y
    sta z:<setupScreenY
@loc_C22054:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_FIXED_SCREEN_Y
    bne @loc_C22061
    lda z:<setupScreenY
    sta a:Actor::screenY,x
@loc_C22061:
    lda a:SetupObject::z,x
    lsr a
    sep #$20
    .a8
    sta a:Actor::height,x
    rep #$20
    .a16
    rts

; Writes one piece to OAM slot z:$95. Out: carry set if it is off screen (not written).
SetupObj_EmitPiece:
    lda z:<setupScratch
    asl a
    asl a
    tax
    jsr SetupObj_SetOamX
    bcs @loc_C22080
    jsr SetupObj_SetOamY
    bcs @loc_C22080
    jsr SetupObj_SetOamAttr
    clc
@loc_C22080:
    rts

; As SetupObj_EmitPiece with priority bit 13 cleared.
SetupObj_EmitPieceLowPriority:
    lda z:<setupScratch
    asl a
    asl a
    tax
    jsr SetupObj_SetOamX
    bcs @loc_C22094
    jsr SetupObj_SetOamY
    bcs @loc_C22094
    jsr SetupObj_SetOamAttrLowPriority
    clc
@loc_C22094:
    rts

; OAM x of the piece (signed byte + setupScreenX). Out: carry set (and setupPieceCount
; decremented) if outside -32..255.
SetupObj_SetOamX:
    lda (<setupSrcPtr)
    .a16
    and #$00FF
    bit #$0080
    beq @loc_C220A2
    ora #$FF00
@loc_C220A2:
    clc
    adc z:<setupScreenX
    sta z:<(setupScratch+2)
    clc
    adc #$0020
    bmi @loc_C220BC
    sec
    sbc #$0120
    bpl @loc_C220BC
    lda z:<(setupScratch+2)
    sta a:oamBuffer,x
    sta z:<(setupScratch+4)
    clc
    rts
@loc_C220BC:
    dec z:<setupPieceCount
    sec
    rts

; OAM y of the piece. Out: carry set (y = $E0, setupPieceCount decremented) if off screen.
SetupObj_SetOamY:
    lda (<setupSrcPtr)
    .a16
    and #$FF00
    bpl @loc_C220CA
    ora #$00FF
@loc_C220CA:
    xba
    clc
    adc z:<setupScreenY
    sta z:<(setupScratch+2)
    clc
    adc #$0020
    bmi @loc_C220E3
    sec
    sbc #$0100
    bpl @loc_C220E3
    lda z:<(setupScratch+2)
    sta a:oamBuffer+1,x
    clc
    rts
@loc_C220E3:
    lda #$00E0
    sta a:oamBuffer+1,x
    dec z:<setupPieceCount
    sec
    rts

; OAM attribute word (with priority bit 13 set) and the high-table bits: x bit 8 and the size
; bit (attribute bit 13 of the source).
SetupObj_SetOamAttr:
    .i16
    ldy #$0002
    lda (<setupSrcPtr),y
    sta z:<(setupScratch+6)
    .a16
    ora #$2000
    sta z:<(setupScratch+2)
    lda z:<(setupScratch+2)
    sta a:oamBuffer+2,x
    sep #$30
    .a8
    .i8
    lda z:<setupScratch
    and #$03
    tax
    lda f:SetupObj_OamHighMasks,x
    tay
    lda z:<setupScratch
    lsr a
    lsr a
    tax
    tya
    and a:oamHighBuffer,x
    sta a:oamHighBuffer,x
    lda z:<(setupScratch+5)
    asl a
    bcc @loc_C22131
    lda z:<setupScratch
    and #$03
    tax
    lda f:Math_SineQuarterBytes+333,x
    tay
    lda z:<setupScratch
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@loc_C22131:
    lda z:<(setupScratch+7)
    bit #$20
    beq @loc_C2214D
    lda z:<setupScratch
    and #$03
    tax
    lda f:Math_SineQuarterBytes+337,x
    tay
    lda z:<setupScratch
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@loc_C2214D:
    rep #$30
    .a16
    .i16
    rts

; As SetupObj_SetOamAttr with priority bit 13 cleared.
SetupObj_SetOamAttrLowPriority:
    .i16
    ldy #$0002
    lda (<setupSrcPtr),y
    sta z:<(setupScratch+6)
    .a16
    and #$DFFF
    sta z:<(setupScratch+2)
    lda z:<(setupScratch+2)
    sta a:oamBuffer+2,x
    sep #$30
    .a8
    .i8
    lda z:<setupScratch
    and #$03
    tax
    lda f:SetupObj_OamHighMasks,x
    tay
    lda z:<setupScratch
    lsr a
    lsr a
    tax
    tya
    and a:oamHighBuffer,x
    sta a:oamHighBuffer,x
    lda z:<(setupScratch+5)
    asl a
    bcc @loc_C22194
    lda z:<setupScratch
    and #$03
    tax
    lda f:Math_SineQuarterBytes+333,x
    tay
    lda z:<setupScratch
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@loc_C22194:
    lda z:<(setupScratch+7)
    bit #$20
    beq @loc_C221B0
    lda z:<setupScratch
    and #$03
    tax
    lda f:Math_SineQuarterBytes+337,x
    tay
    lda z:<setupScratch
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@loc_C221B0:
    rep #$30
    .a16
    .i16
    rts

SetupObj_OamHighMasks:
    .byte $FC, $F3, $CF, $3F

; Runs the set-up script at C1:A until the $FF byte; each opcode goes through Setup_Dispatch.
; In: A = script address, 16-bit A/X/Y. Format: docs/formats/object-scripts.md.
Setup_RunScript:
    sta z:<setupScriptPtr
    .a16
    lda #$00C1
    sta z:<(setupScriptPtr+2)
@nextOpcode:
    sep #$30
    .a8
    .i8
    lda [<setupScriptPtr]
    cmp #$FF
    beq @loc_C221CF
    rep #$30
    .a16
    .i16
    inc z:<setupScriptPtr
    jsr Setup_Dispatch
    bra @nextOpcode
@loc_C221CF:
    rep #$30
    rts

; Jumps to the handler for opcode A (Setup_OpcodeHandlers); setupScriptPtr points past it.
Setup_Dispatch:
    .a16
    and #$00FF
    asl a
    tax
    jmp (.loword(Setup_OpcodeHandlers),x)

; 31 handler addresses for opcodes $00-$1E (23 distinct handlers).
Setup_OpcodeHandlers:
    .addr .loword(Setup_OpLoadPalette)
    .addr .loword(Setup_OpLoadPalette)
    .addr .loword(Setup_OpNop)
    .addr .loword(Setup_OpNop)
    .addr .loword(Setup_OpSpawn)
    .addr .loword(Setup_OpNopAlt)
    .addr .loword(Setup_OpNopAlt)
    .addr .loword(Setup_OpClearObjects)
    .addr .loword(Setup_OpSound)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackVram)
    .addr .loword(Setup_OpPoke)
    .addr .loword(Setup_OpSkipWord)
    .addr .loword(Setup_OpSkipWordAlt)
    .addr .loword(Setup_OpSpawnMain)
    .addr .loword(Setup_OpClearBgMap)
    .addr .loword(Setup_OpClearUpperObjects)
    .addr .loword(Setup_OpSpawnMainRecord)
    .addr .loword(Setup_OpUnpackVramHigh)
    .addr .loword(Setup_OpClearVram)
    .addr .loword(Setup_OpRun)
    .addr .loword(Setup_OpUnpackLzVram)
    .addr .loword(Setup_OpUnpackLzVramHigh)

; Opcode (id word, row word): loads palette id into palette row (Setup_LoadPaletteRow).
Setup_OpLoadPalette:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tay
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tax
    tya
    jmp Setup_LoadPaletteRow

; Opcode with no operands that does nothing.
Setup_OpNop:
    rts

; Opcode (flags word, handler word): SetupObj_Allocate.
Setup_OpSpawn:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tay
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tax
    jmp SetupObj_Allocate

; A second do-nothing opcode.
Setup_OpNopAlt:
    rts

; Opcode: clears all object records (SetupObj_ClearAll).
Setup_OpClearObjects:
    jmp SetupObj_ClearAll

; Opcode (word): sound command (C2:30C2).
Setup_OpSound:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_PlaySong

; Opcode (word): unpacks graphics entry n to RAM (Setup_UnpackEntryToRam).
Setup_OpUnpackRam:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackEntryToRam

; Opcode (word): unpacks graphics entry n to VRAM (Setup_UnpackEntryToVram).
Setup_OpUnpackVram:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackEntryToVram

; Opcode (address word, value word): stores the value at 7E:address.
Setup_OpPoke:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    sta z:<setupScriptArg
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    sta (<setupScriptArg)
    rts

; Opcode (word): reads and ignores the word.
Setup_OpSkipWord:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_DoNothing

; A second opcode that reads and ignores a word.
Setup_OpSkipWordAlt:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_DoNothing

; Opcode (flags word, handler word): allocates the map entity's main object and initialises it
; (Setup_InitMainObject).
Setup_OpSpawnMain:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tay
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tax
    jsr SetupObj_Allocate
    jsr Setup_InitMainObject
    rts

; Initialises the main object X from its map entity (setupEntityOffset): position from entity
; bytes 10/11 * 16, defeatEvent from bytes 14-15, spawnParam, alive, monster stats for
; setupObjectType (Stub_Stats_InitActor), its palettes; then a map collision test.
Setup_InitMainObject:
    stx z:<setupCurObject
    ldy a:setupEntityOffset
    lda a:.loword(entityTable+10),y
    .a16
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:SetupObject::mapX,x
    lda a:.loword(entityTable+11),y
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:SetupObject::mapY,x
    lda a:.loword(entityTable+14),y
    and #$0FFF
    sta a:SetupObject::defeatEvent,x
    lda a:setupSpawnParam
    sta a:SetupObject::spawnParam,x
    lda #$0001
    sta a:Actor::slotState,x
    stz a:SetupObject::mapXSub,x
    stz a:SetupObject::mapYSub,x
    stz a:SetupObject::groundOffset,x
    lda a:SetupObject::mapY,x
    sta a:Actor::screenY,x
    stz a:SetupObject::hitReaction,x
    lda #$3000
    sta a:$0092,x
    stz a:Actor::effectState,x
    sep #$20
    .a8
    stz a:$0046,x
    stz a:$0047,x
    stz a:Actor::typeRecord+4,x
    lda #$01
    sta a:Actor::facing,x
    rep #$20
    .a16
    lda a:setupObjectType
    jsl Stub_Stats_InitActor
    lda a:setupObjectType
    ldx z:<setupCurObject
    jsr Setup_LoadPaletteList
    ldx z:<setupCurObject
    jsr SetupObj_TestMapCollision
    rts

; Loads the palette list Setup_PaletteLists[type - $54] ((row, id) byte pairs to $FF): row +
; setupPaletteBase goes to the object's paletteRows. In: A = object type, X = object.
Setup_LoadPaletteList:
    sec
    .a16
    sbc #$0054
    asl a
    tax
    lda #$C100
    sta z:<(setupScriptArg+1)
    lda f:Setup_PaletteLists,x
    sta z:<setupScriptArg
    ldx z:<setupCurObject
    lda a:setupPaletteBase
    sta a:SetupObject::paletteBase,x
    sta z:<(setupTemp+10)
@loc_C22324:
    lda [<setupScriptArg]
    inc z:<setupScriptArg
    and #$00FF
    cmp #$00FF
    beq @loc_C2234A
    sep #$20
    .a8
    clc
    adc z:<(setupTemp+10)
    sta a:SetupObject::paletteRows,x
    rep #$20
    .a16
    inx
    phx
    tax
    lda [<setupScriptArg]
    inc z:<setupScriptArg
    and #$00FF
    jsr Setup_LoadPaletteRow
    plx
    bra @loc_C22324
@loc_C2234A:
    rts

; Opcode: fills the frame map 7F:BC00 with $0300 words and BG2 map VRAM $3800 ($800 words).
Setup_OpClearBgMap:
    .a16
    lda #$BC00
    sta f:WMADDL
    sep #$20
    .a8
    lda #$01
    sta f:WMADDH
    .i16
    ldx #$0000
@loc_C2235D:
    lda #$00
    sta f:WMDATA
    lda #$03
    sta f:WMDATA
    inx
    cpx #$0200
    bne @loc_C2235D
    rep #$20
    .a16
    lda #$3800
    sta f:VMADDL
    ldx #$0000
    lda #$0300
@loc_C2237E:
    sta f:VMDATAL
    inx
    cpx #$0800
    bne @loc_C2237E
    rts

; Unreferenced RTS.
sub_C22389:
    rts

; Opcode: clears records 7-11 (7E:EC00-FC7F) and the busy bytes (7E:0E60, $200 bytes).
Setup_OpClearUpperObjects:
    .a16
    lda #$EC00
    sta f:WMADDL
    lda #$0D52
    sta f:A1TL7
    lda #$1080
    sta f:DASL7
    sep #$20
    .a8
    lda #$00
    sta f:WMADDH
    lda #$08
    sta f:DMAP7
    lda #$80
    sta f:BBAD7
    lda #$C2
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    lda #$0E60
    sta f:WMADDL
    lda #$0200
    sta f:DASL7
    sep #$20
    .a8
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    rts

; Opcode (record word): spawns the main object from an object record (C2:3438, object_2), then
; Setup_InitMainObject.
Setup_OpSpawnMainRecord:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jsr SetupObj_SpawnFromRecord
    jsr Setup_InitMainObject
    rts

; Opcode (word): unpacks graphics entry n to the VRAM high bytes.
Setup_OpUnpackVramHigh:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackEntryToVramHigh

; Opcode: clears the frame map 7F:BC00-BFFF and all of VRAM ($8000 words) by fixed-source DMA.
Setup_OpClearVram:
    .a16
    lda #$BC00
    sta f:WMADDL
    lda #$0D52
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
    lda #$C2
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    lda #$0000
    sta f:VMADDL
    lda #$0D52
    sta f:A1TL7
    lda #$8000
    sta f:DASL7
    sep #$20
    .a8
    lda #$09
    sta f:DMAP7
    lda #$18
    sta f:BBAD7
    lda #$C2
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    rts

; Opcode (address word): jumps to C2:address, which returns to the interpreter.
Setup_OpRun:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    sta z:<setupScriptArg
    jmp (setupScriptArg)

; Opcode (word): LZ-decompresses graphics entry n to 7F:6000, then unpacks it to VRAM.
Setup_OpUnpackLzVram:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackLzEntryToVram

; Opcode (word): as Setup_OpUnpackLzVram, to the VRAM high bytes.
Setup_OpUnpackLzVramHigh:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackLzEntryToVramHigh

; Unpacks the graphics set A: for each entry of the list D0:BAC0[A] -> D0:BADF (to $FF), the
; $400-byte block DB:(D0:BB0C[n]) into 7F:7000 + $400 * (index & 3). Called from C2:33BE (object_2).
Setup_UnpackSetListToRam:
    tax
    lda f:SetupGfx_Sets,x
    .a16
    and #$00FF
    asl a
    asl a
    sta z:<(setupWorkArea+10)
@loc_C22482:
    ldx z:<(setupWorkArea+10)
    lda f:SetupGfx_Sets+31,x
    and #$00FF
    cmp #$00FF
    beq @loc_C224C2
    asl a
    tax
    lda f:SetupGfx_Sets+76,x
    sta z:<setupSrcPtr
    lda #$0400
    sta z:<(setupWorkArea+44)
    lda z:<(setupWorkArea+10)
    and #$0003
    xba
    asl a
    asl a
    clc
    adc #$7000
    sta z:<setupDestPtr
    sep #$20
    .a8
    lda #$DB
    sta z:<(setupSrcPtr+2)
    lda #$7F
    sta z:<(setupDestPtr+2)
    rep #$20
    .a16
    stz z:<(setupWorkArea+46)
    stz z:<(setupWorkArea+48)
    jsr MaskHist_UnpackToRam
    inc z:<(setupWorkArea+10)
    bra @loc_C22482
@loc_C224C2:
    rts

; Unpacks graphics entry A (8-byte records at D0:BC52: source bank, dest bank, source, dest,
; size) to RAM with the mask-and-history scheme.
Setup_UnpackEntryToRam:
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    lda f:SetupGfx_Entries,x
    sta z:<(setupSrcPtr+2)
    lda f:SetupGfx_Entries+1,x
    sta z:<(setupDestPtr+2)
    rep #$20
    .a16
    lda f:SetupGfx_Entries+2,x
    sta z:<setupSrcPtr
    lda f:SetupGfx_Entries+4,x
    sta z:<setupDestPtr
    lda f:SetupGfx_Entries+6,x
    sta z:<(setupWorkArea+44)
    stz z:<(setupWorkArea+46)
    stz z:<(setupWorkArea+48)
    jsr MaskHist_UnpackToRam
    rts

; Mask-and-history unpacker to RAM: per mask byte (MSB first) a set bit reads a literal, a
; clear bit repeats the byte two back. In: setupSrcPtr, setupDestPtr, z:$68 = size; skips
; 7F:4000-5FFF. 16-bit A, uses 8-bit X/Y internally.
MaskHist_UnpackToRam:
    sep #$10
    .i8
    clc
    lda z:<(setupWorkArea+44)
    .a16
    adc #$0007
    lsr a
    lsr a
    lsr a
    sta z:<(setupWorkArea+44)
@loc_C224FE:
    lda [<setupSrcPtr]
    xba
    sta z:<(setupWorkArea+50)
    inc z:<setupSrcPtr
    ldx #$08
@loc_C22507:
    asl z:<(setupWorkArea+50)
    bcc @loc_C22511
    lda [<setupSrcPtr]
    inc z:<setupSrcPtr
    bra @loc_C22513
@loc_C22511:
    lda z:<(setupWorkArea+48)
@loc_C22513:
    ldy z:<(setupWorkArea+46)
    sty z:<(setupWorkArea+48)
    sta z:<(setupWorkArea+46)
    sta [<setupDestPtr]
    inc z:<setupDestPtr
    dex
    bne @loc_C22507
    lda z:<setupDestPtr
    cmp #$4000
    bne @loc_C2252D
    clc
    adc #$2000
    sta z:<setupDestPtr
@loc_C2252D:
    dec z:<(setupWorkArea+44)
    bne @loc_C224FE
    rep #$10
    .i16
    rts

; Unpacks graphics entry A to VRAM (dest word = VRAM address).
Setup_UnpackEntryToVram:
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    lda f:SetupGfx_Entries,x
    sta z:<(setupSrcPtr+2)
    rep #$20
    .a16
    lda f:SetupGfx_Entries+2,x
    sta z:<setupSrcPtr
    lda f:SetupGfx_Entries+4,x
    sta f:VMADDL
    lda f:SetupGfx_Entries+6,x
    sta z:<(setupWorkArea+44)
    stz z:<(setupWorkArea+46)
    stz z:<(setupWorkArea+48)
    jsr MaskHist_UnpackToVram
    rts

; Mask-and-history unpacker to VRAM, alternating low and high bytes (VMDATAL/VMDATAH). DB = $00.
MaskHist_UnpackToVram:
    sep #$10
    .i8
    phb
    ldx #$00
    phx
    plb
    stz z:<(setupWorkArea+52)
    clc
    lda z:<(setupWorkArea+44)
    .a16
    adc #$0007
    lsr a
    lsr a
    lsr a
    sta z:<(setupWorkArea+44)
@loc_C22572:
    lda [<setupSrcPtr]
    xba
    sta z:<(setupWorkArea+50)
    inc z:<setupSrcPtr
    ldx #$08
@loc_C2257B:
    asl z:<(setupWorkArea+50)
    bcc @loc_C22585
    lda [<setupSrcPtr]
    inc z:<setupSrcPtr
    bra @loc_C22587
@loc_C22585:
    lda z:<(setupWorkArea+48)
@loc_C22587:
    ldy z:<(setupWorkArea+46)
    sty z:<(setupWorkArea+48)
    sta z:<(setupWorkArea+46)
    lda z:<(setupWorkArea+52)
    eor #$0001
    sta z:<(setupWorkArea+52)
    beq @loc_C2259D
    ldy z:<(setupWorkArea+46)
    sty a:VMDATAL
    bra @loc_C225A2
@loc_C2259D:
    ldy z:<(setupWorkArea+46)
    sty a:VMDATAH
@loc_C225A2:
    dex
    bne @loc_C2257B
    dec z:<(setupWorkArea+44)
    bne @loc_C22572
    plb
    rep #$10
    .i16
    rts

; Unpacks graphics entry A to the VRAM high bytes only.
Setup_UnpackEntryToVramHigh:
    asl a
    asl a
    asl a
    tax
    lda f:SetupGfx_Entries+4,x
    sta f:VMADDL
    lda f:SetupGfx_Entries+2,x
    sta z:<setupSrcPtr
    lda f:SetupGfx_Entries+6,x
    sta z:<(setupWorkArea+44)
    stz z:<(setupWorkArea+46)
    stz z:<(setupWorkArea+48)
    sep #$20
    .a8
    lda f:SetupGfx_Entries,x
    sta z:<(setupSrcPtr+2)
    rep #$20
    .a16
    jsr MaskHist_UnpackToVramHigh
    rts

; Mask-and-history unpacker writing only VMDATAH. DB = $00.
MaskHist_UnpackToVramHigh:
    sep #$10
    .i8
    phb
    ldx #$00
    phx
    plb
    clc
    lda z:<(setupWorkArea+44)
    .a16
    adc #$0007
    lsr a
    lsr a
    lsr a
    sta z:<(setupWorkArea+44)
@loc_C225E9:
    lda [<setupSrcPtr]
    xba
    sta z:<(setupWorkArea+50)
    inc z:<setupSrcPtr
    ldx #$08
@loc_C225F2:
    asl z:<(setupWorkArea+50)
    bcc @loc_C225FC
    lda [<setupSrcPtr]
    inc z:<setupSrcPtr
    bra @loc_C225FE
@loc_C225FC:
    lda z:<(setupWorkArea+48)
@loc_C225FE:
    ldy z:<(setupWorkArea+46)
    sty z:<(setupWorkArea+48)
    sta z:<(setupWorkArea+46)
    ldy z:<(setupWorkArea+46)
    sty a:VMDATAH
    dex
    bne @loc_C225F2
    dec z:<(setupWorkArea+44)
    bne @loc_C225E9
    plb
    rep #$10
    .i16
    rts

; LZ-decompresses entry A to 7F:6000 (Lz_DecompressFar), then MaskHist_UnpackToVram.
Setup_UnpackLzEntryToVram:
    asl a
    asl a
    asl a
    tax
    lda f:SetupGfx_Entries,x
    sta z:<setupScratch
    sta z:<(setupScratch+8)
    lda f:SetupGfx_Entries+2,x
    sta z:<(setupScratch+2)
    lda f:SetupGfx_Entries+4,x
    sta z:<(setupScratch+4)
    lda f:SetupGfx_Entries+6,x
    sta z:<(setupScratch+6)
    .i16
    ldy #$6000
    ldx z:<(setupScratch+2)
    .a16
    lda #$007F
    sta z:<(setupScratch+9)
    lda z:<(setupScratch+8)
    jsl Lz_DecompressFar
    sep #$20
    .a8
    lda #$7F
    sta z:<(setupSrcPtr+2)
    rep #$20
    .a16
    lda #$6000
    sta z:<setupSrcPtr
    lda z:<(setupScratch+4)
    sta f:VMADDL
    lda z:<(setupScratch+6)
    sta z:<(setupWorkArea+44)
    stz z:<(setupWorkArea+46)
    stz z:<(setupWorkArea+48)
    jmp MaskHist_UnpackToVram

; LZ-decompresses entry A to 7F:6000, then MaskHist_UnpackToVramHigh.
Setup_UnpackLzEntryToVramHigh:
    asl a
    asl a
    asl a
    tax
    lda f:SetupGfx_Entries,x
    sta z:<setupScratch
    sta z:<(setupScratch+8)
    lda f:SetupGfx_Entries+2,x
    sta z:<(setupScratch+2)
    lda f:SetupGfx_Entries+4,x
    sta z:<(setupScratch+4)
    lda f:SetupGfx_Entries+6,x
    sta z:<(setupScratch+6)
    .i16
    ldy #$6000
    ldx z:<(setupScratch+2)
    .a16
    lda #$007F
    sta z:<(setupScratch+9)
    lda z:<(setupScratch+8)
    jsl Lz_DecompressFar
    sep #$20
    .a8
    lda #$7F
    sta z:<(setupSrcPtr+2)
    rep #$20
    .a16
    lda #$6000
    sta z:<setupSrcPtr
    lda z:<(setupScratch+4)
    sta f:VMADDL
    lda z:<(setupScratch+6)
    sta z:<(setupWorkArea+44)
    stz z:<(setupWorkArea+46)
    stz z:<(setupWorkArea+48)
    jmp MaskHist_UnpackToVramHigh

; Loads palette id A (D0:BB24 pointer table, 32 bytes in bank C2) into palette row X of
; bgPaletteShadow (7E:0600) by WRAM DMA and records it in paletteRowIds.
Setup_LoadPaletteRow:
    sep #$20
    .a8
    sta a:paletteRowIds,x
    rep #$20
    .a16
    tay
    txa
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    sta f:WMADDL
    tya
    asl a
    tax
    lda f:SetupGfx_Sets+100,x
    sta f:A1TL7
    lda #$0020
    sta f:DASL7
    sep #$20
    .a8
    lda #$00
    sta f:WMADDH
    lda #$00
    sta f:DMAP7
    lda #$80
    sta f:BBAD7
    lda #$C2
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    rts

; Records palette id A for row X in paletteRowIds, then falls into Setup_CopyPaletteRow.
Setup_SetPaletteRow:
    sep #$20
    .a8
    sta a:paletteRowIds,x
    rep #$20
    .a16

; Copies palette id A into palette row X of bgPaletteShadow by CPU loop.
Setup_CopyPaletteRow:
    tay
    txa
    .a16
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    sta z:<setupSrcPtr
    lda #$C200
    sta z:<(setupWorkPtr+1)
    tya
    asl a
    tax
    lda f:SetupGfx_Sets+100,x
    sta z:<setupWorkPtr
    .i16
    ldy #$0000
@loc_C22720:
    lda [<setupWorkPtr],y
    sta (<setupSrcPtr),y
    iny
    iny
    cpy #$0020
    bcc @loc_C22720
    rts

; Empty routine (RTS); target of the skip-word opcodes.
Setup_DoNothing:
    rts

; Spawns the palette task object (handler $274C, flags $6000: upper slot, every frame).
; In: A = mode (0 = one-shot), X = palette id, Y = row and options. Carry set if no record.
SetupObj_SpawnPaletteTask:
    pha
    phx
    phy
    .i16
    ldx #.loword(SetupObj_PaletteTaskHandler)
    ldy #$6000
    jsr SetupObj_Allocate
    bcs @loc_C22748
    pla
    sta a:SetupObject::animDelay,x
    pla
    sta a:SetupObject::animPos,x
    pla
    sta a:SetupObject::animScript,x
    rts
@loc_C22748:
    ply
    plx
    pla
    rts

; Handler of the palette task: in one-shot mode copies one colour (option bit 15) or the whole
; palette id into the row and frees itself (carry set); otherwise runs the state routine for
; its state from SetupObj_PaletteTaskStates (or ...Alt when option bit 15 is set).
SetupObj_PaletteTaskHandler:
    lda a:SetupObject::animScript,x
    beq @loc_C22754
    jmp @loc_C227C1
@loc_C22754:
    lda a:SetupObject::animDelay,x
    bpl @loc_C22790
    .a16
    and #$0F00
    xba
    asl a
    sta z:<(setupWorkArea+42)
    lda a:SetupObject::animPos,x
    asl a
    tax
    lda z:<(setupWorkArea+42)
    clc
    adc f:SetupGfx_Sets+100,x
    sta z:<setupWorkPtr
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    adc z:<(setupWorkArea+42)
    sta z:<setupSrcPtr
    sep #$20
    .a8
    lda #$C2
    sta z:<(setupWorkPtr+2)
    rep #$20
    .a16
    lda [<setupWorkPtr]
    sta (<setupSrcPtr)
    sec
    rts
@loc_C22790:
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    sta z:<setupWorkPtr
    lda a:SetupObject::animPos,x
    asl a
    tax
    lda #$C200
    sta z:<(setupSrcPtr+1)
    lda f:SetupGfx_Sets+100,x
    sta z:<setupSrcPtr
    .i16
    ldy #$0000
@loc_C227B0:
    lda [<setupSrcPtr],y
    sta (<setupWorkPtr),y
    iny
    iny
    cpy #$0020
    bne @loc_C227B0
    ldx z:<setupCurObject
    rep #$20
    sec
    rts
@loc_C227C1:
    lda a:SetupObject::animDelay,x
    bmi loc_C227DC
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupObj_PaletteTaskStates),x)

; State routines of the palette task (they run on into object_2: C2:27F2 and up).
SetupObj_PaletteTaskStates:
    .addr .loword(PaletteFade_StartRow)
    .addr .loword(PaletteFade_StepsColors0To3)
    .addr .loword(PaletteFade_StepsColors4To7)
    .addr .loword(PaletteFade_StepsColors8To11)
    .addr .loword(PaletteFade_StepsColors12To15)
    .addr .loword(PaletteFade_StepRow)
    .addr .loword(PaletteFade_Finish)

loc_C227DC:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupObj_PaletteTaskStatesAlt),x)

; State routines of the palette task with option bit 15 (C2:28FA and up).
SetupObj_PaletteTaskStatesAlt:
    .addr .loword(PaletteFade_StartColor)
    .addr .loword(PaletteFade_StepsOneColor)
    .addr .loword(PaletteFade_NextState)
    .addr .loword(PaletteFade_NextState)
    .addr .loword(PaletteFade_NextState)
    .addr .loword(PaletteFade_StepColor)
    .addr .loword(PaletteFade_Finish)
