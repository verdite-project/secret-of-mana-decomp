; object/records.s
; C2:0A47-C2:102B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export SetupObj_StepWithSlide, SetupObj_CheckDefeated, SetupObj_StartDeath, SetupObj_DoNothing
.export SetupObj_DeathFade, SetupObj_DeathExplosions, SetupObj_DeathFadeWithCall
.export SetupObj_TriggerEvent, SetupObj_SpawnAtRandomWithPalette, SetupObj_SpawnAtRandomOffset
.export SetupObj_CyclePaletteRows, SetupObj_SelectFrameBankC7, SetupObj_ClearAll, Setup_ZeroByte
.export SetupObj_Allocate, SetupObj_UpdateAll, SetupObj_Draw

; Steps the object by xSpeed then ySpeed; a step that hits the map or a character is undone,
; and unless A bit 0 is set the object is nudged along the other axis to slide round corners.
; In: X = object, A = flags (bit 0 = no slide).
SetupObj_StepWithSlide:
    sta z:<setupNoNudge
    lda a:SetupObject::mapX,x
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @undoX
    jsr SetupObj_TestCharacterCollision
    bcc @moveY
@undoX:
    lda a:SetupObject::mapX,x
    sec
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    lda z:<setupNoNudge
    .a16
    bit #$0001
    bne @moveY
    jsr SetupObj_NudgeVertical
@moveY:
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoY
    jsr SetupObj_TestCharacterCollision
    bcc @done
@undoY:
    lda a:SetupObject::mapY,x
    sec
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    lda z:<setupNoNudge
    bit #$0001
    bne @done
    jsr SetupObj_NudgeHorizontal
@done:
    rts

; Unreferenced. Steps the object by the 8.8 speeds (xSpeedSub/xSpeed, then ySpeedSub/ySpeed); a step that
; hits the map or a character is undone. Unlike SetupObj_StepWithSlide there is no slide: A is stored to
; setupNoNudge but not read. In: X = object.
SetupObj_StepSubpixel:
    sta z:<setupNoNudge
    lda a:SetupObject::mapXSub,x
    clc
    adc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @undoX
    jsr SetupObj_TestCharacterCollision
    bcc @moveY
@undoX:
    lda a:SetupObject::mapXSub,x
    sec
    sbc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
@moveY:
    lda a:SetupObject::mapYSub,x
    clc
    adc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoY
    jsr SetupObj_TestCharacterCollision
    bcc @done
@undoY:
    lda a:SetupObject::mapYSub,x
    sec
    sbc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
@done:
    rts

; State routine: when effectState is 0 and the word at +$4C is 0 (BossObject::extraStates in a scripted
; object: one with its own table of states 4 and up is left to that table), advances state and starts the
; death (SetupObj_StartDeath). Out: carry clear (keep the record).
SetupObj_CheckDefeated:
    ldx z:<setupCurObject
    lda a:Actor::effectState,x
    .a16
    and #$00FF
    bne @done
    lda a:BossObject::extraStates,x
    bne @done
    inc a:SetupObject::state,x
    jsr SetupObj_StartDeath
@done:
    clc
    rts

; Starts the death: effectState = $20, stateTimer = 0, each palette row id in paletteRows (up to 4, ending at
; 0) set to $49 (Setup_SetPaletteRow), unpack entry $27 to RAM, Setup_RunAnimCommand with $8B00.
; In: X = object. Out: X = setupCurObject.
SetupObj_StartDeath:
    sep #$20
    .a8
    lda #EFFECT_CASTING
    sta a:Actor::effectState,x
    rep #$20
    .a16
    stz a:SetupObject::stateTimer,x
    .i16
    ldy #$0000
@nextRow:
    lda a:SetupObject::paletteRows,x
    and #$00FF
    beq @rowsDone
    phx
    phy
    tax
    lda #$0049
    jsr Setup_SetPaletteRow
    ply
    plx
    inx
    iny
    cpy #$0004
    bcc @nextRow
@rowsDone:
    lda #$0027
    jsr Setup_UnpackEntryToRam
    lda #$8B00
    jsr Setup_RunAnimCommand
    jsr SetupObj_DoNothing
    ldx z:<setupCurObject
    rts

; Empty routine (RTS), called (JSR) by SetupObj_StartDeath, GreatViper_StartBurst and ManaBeast_StartDeath.
SetupObj_DoNothing:
    rts

; State routine: cycles the palette rows (SetupObj_CyclePaletteRows) while stateTimer < $80, starting the
; death effects (SetupObj_StartDeathEffects) at 8; then, unless a controllerCharMask byte has bit 7 or
; dialogueRequests bit 5, triggers defeatEvent (when non-zero) and returns carry set (free the record);
; carry clear otherwise.
SetupObj_DeathFade:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0080
    bcs @fadeOver
    cmp #$0008
    bne @cycle
    jsr SetupObj_StartDeathEffects
@cycle:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@fadeOver:
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    bit #$0080
    bne @wait
    lda a:dialogueRequests
    bit #DIALOGUE_REQ_WINDOW
    bne @wait
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    beq @noEvent
    jsr SetupObj_TriggerEvent
@noEvent:
    sec
    rts
@wait:
    clc
    rts

; State routine: at stateTimer $18 triggers event $07F8 and kills the monster (Stub_Combat_KillMonster);
; below $34 cycles the palette rows (SetupObj_CyclePaletteRows) and every 4th frame spawns an explosion
; (SetupObj_SpawnAtRandomWithPalette); from $34 clears shadowSize, advances state and runs Setup_RunAnimCommand
; with $8A00. Out: carry clear.
SetupObj_DeathExplosions:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bne @checkExplosions
    lda #$07F8
    jsr SetupObj_TriggerEvent
    ldx z:<setupCurObject
    jsl Stub_Combat_KillMonster
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
@checkExplosions:
    cmp #$0034
    bcs @finished
    and #$0003
    bne @cycle
    jsr SetupObj_SpawnAtRandomWithPalette
@cycle:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@finished:
    stz a:SetupObject::shadowSize,x
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    lda #$8A00
    jsr Setup_RunAnimCommand
    clc
    rts

; Calls the routine at A (JMP (setupCallVector)); it returns to our caller.
SetupObj_CallVector:
    sta z:<setupCallVector
    jmp (setupCallVector)

; SetupObj_DeathFade that also calls deathRoutine (if set) at frame 8.
SetupObj_DeathFadeWithCall:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0080
    bcs @fadeOver
    cmp #$0008
    bne @cycle
    lda a:SetupObject::deathRoutine,x
    beq @noDeathRoutine
    jsr SetupObj_CallVector
@noDeathRoutine:
    jsr SetupObj_StartDeathEffects
@cycle:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@fadeOver:
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    bit #$0080
    bne @wait
    lda a:dialogueRequests
    bit #DIALOGUE_REQ_WINDOW
    bne @wait
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    beq @noEvent
    jsr SetupObj_TriggerEvent
@noEvent:
    sec
    rts
@wait:
    clc
    rts

; Marks the controller busy and triggers event A (Stub_Event_TriggerFarResetDP). X is not kept.
SetupObj_TriggerEvent:
    pha
    jsr SetupObj_MarkControllerBusy
    pla
    jsl Stub_Event_TriggerFarResetDP
    rts

; Sets bit 7 of the first non-zero controllerCharMask byte. Returns with 16-bit A/X/Y; X is not kept.
SetupObj_MarkControllerBusy:
    sep #$30
    .a8
    .i8
    ldx #$00
@nextController:
    lda a:controllerCharMask,x
    beq @emptyMask
    ora #$80
    sta a:controllerCharMask,x
    bra @done
@emptyMask:
    inx
    cpx #$03
    bcc @nextController
@done:
    rep #$30
    .a16
    .i16
    rts

; Sets palette row $0F to $48, then falls into SetupObj_SpawnAtRandomOffset.
SetupObj_SpawnAtRandomWithPalette:
    .a16
    lda #$0048
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow

; Spawns an explosion (SetupExplosion_Update, object) at a random offset from the current object's
; mapX/mapY (x -32..+32, y -64..0), with the object's camera bits and flags $A920. Out: X = setupCurObject.
SetupObj_SpawnAtRandomOffset:
    .a16
    lda #$0040
    jsr SetupRng_Range
    sta z:<randomDx
    lda #$0040
    jsr SetupRng_Range
    sta z:<randomDy
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sta z:<objectX
    lda a:SetupObject::mapY,x
    sta z:<objectY
    lda a:SetupObject::flags,x
    and #SETUPOBJ_CAMERA_MASK
    ora #SETUPOBJ_FIXED_SCREEN_Y|SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|SETUPOBJ_CELL_TILES|$100
    tay
    .i16
    ldx #.loword(SetupExplosion_Update)
    jsr SetupObj_Allocate
    bcs @done
    lda z:<randomDx
    sec
    sbc #$0020
    eor #$FFFF
    inc a
    clc
    adc z:<objectX
    sta a:SetupObject::mapX,x
    lda z:<randomDy
    sec
    sbc #$0040
    clc
    adc z:<objectY
    sta a:SetupObject::mapY,x
@done:
    ldx z:<setupCurObject
    rts

; Rotates each palette row of paletteRows by one colour (bgPaletteShadow, colours 2-15). The list is read up
; to its first 0 byte, with no limit of four. Out: X = setupCurObject.
SetupObj_CyclePaletteRows:
    ldx z:<setupCurObject
@nextRow:
    lda a:SetupObject::paletteRows,x
    .a16
    and #$00FF
    beq @done
    phx
    xba
    lsr a
    lsr a
    lsr a
    sta z:<rowColourOffset
    clc
    adc #$001E
    adc #.loword(bgPaletteShadow)
    sta z:<setupCallVector
    lda z:<rowColourOffset
    clc
    adc #$0004
    adc #.loword(bgPaletteShadow)
    sta z:<setupPalettePtr
    lda (<setupCallVector)
    sta z:<wrappedColour
    lda z:<rowColourOffset
    clc
    adc #$001C
    tax
    lda z:<rowColourOffset
    clc
    adc #$001E
    tay
    lda z:<rowColourOffset
    clc
    adc #$0004
    sta z:<shiftStopOffset
@shiftColor:
    lda a:bgPaletteShadow,x
    sta a:bgPaletteShadow,y
    txy
    dex
    dex
    cpy z:<shiftStopOffset
    bne @shiftColor
    lda z:<wrappedColour
    sta (<setupPalettePtr)
    plx
    inx
    bra @nextRow
@done:
    ldx z:<setupCurObject
    rts

; Sets the frame bank (framePtr+2) to $C7. In: X = object.
SetupObj_SelectFrameBankC7:
    sep #$20
    .a8
    lda #$C7
    sta a:SetupObject::framePtr+2,x
    rep #$20
    .a16
    rts

; Clears the object records 7E:E600-F7FF, oamBuffer + oamHighBuffer (7E:0800-0A1F) and 7E:0E60-105F by fixed-source WRAM
; DMA of Setup_ZeroByte.
; Never runs: its only caller is Setup_OpClearObjects (set-up opcode $07), which no set-up script uses.
SetupObj_ClearAll:
    .a16
    lda #.loword(actors+3*.sizeof(Actor))
    sta f:WMADDL
    lda #.loword(Setup_ZeroByte)
    sta f:A1TL7
    lda #$1200
    sta f:DASL7
    sep #$20
    .a8
    lda #$00
    sta f:WMADDH
    lda #DMAP_1REG|DMAP_FIXED
    sta f:DMAP7
    lda #<WMDATA
    sta f:BBAD7
    lda #^Setup_ZeroByte
    sta f:A1B7
    lda #DMA_CH7
    sta f:MDMAEN
    rep #$20
    .a16
    lda #.loword(oamBuffer)
    sta f:WMADDL
    lda #$0220
    sta f:DASL7
    sep #$20
    .a8
    lda #DMA_CH7
    sta f:MDMAEN
    rep #$20
    .a16
    lda #.loword(setupObjectBusy)
    sta f:WMADDL
    lda #$0200
    sta f:DASL7
    sep #$20
    .a8
    lda #DMA_CH7
    sta f:MDMAEN
    rep #$20
    .a16
    rts

Setup_ZeroByte:
    .byte $00

; Allocates an object record. In: X = updateHandler, Y = flags (SETUPOBJ_UPPER_SLOT searches records 3-8
; only). Out: carry clear, X = record, A = record number, flags, handler and state fields set or cleared;
; carry set if all records are busy. The clears of setupAllocClearedWord/2 are absolute (no ,x).
SetupObj_Allocate:
    stx z:<allocHandler
    sty z:<allocFlags
    sep #$20
    .a8
    .i16
    ldx #$0000
    lda z:<(allocFlags+1)
    bit #$20
    beq @findFree
    ldx #$0003
@findFree:
    lda a:setupObjectBusy,x
    beq @found
    inx
    cpx #$0009
    bne @findFree
    rep #$20
    .a16
    sec
    rts
@found:
    .a8
    lda #$01
    sta a:setupObjectBusy,x
    rep #$20
    .a16
    txa
    pha
    xba
    asl a
    clc
    adc #.loword(actors+3*.sizeof(Actor))
    tax
    lda z:<allocFlags
    sta a:SetupObject::flags,x
    lda z:<allocHandler
    stz a:Actor::pendingHits,x
    sta a:SetupObject::updateHandler,x
    stz a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::frameCounter,x
    stz a:SetupObject::actionHandler,x
    stz a:SetupObject::drawFlags,x
    stz a:SetupObject::centerYOffset,x
    stz a:SetupObject::paletteBase,x
    stz a:SetupObject::pieceXOffset,x
    stz a:setupAllocClearedWord
    stz a:setupAllocClearedWord2
    pla
    clc
    rts

; Runs one frame of every busy object: copies fieldFramePhase to setupFramePhase, loads the cell table on
; phase 0, clears cellUploadCount, skips objects not in this frame's
; phase (SETUPOBJ_EVERY_FRAME overrides). A SETUPOBJ_UPPER_SLOT object goes straight to its handler; the
; others, if their state is non-zero, are skipped during events (eventFlags+255 bit 0) or dialogue
; (dialogueRequests bit 6), and run character offsets and combat first. Carry set from the handler frees the
; record, else SetupObj_PostUpdate.
SetupObj_UpdateAll:
    stz a:setupObjectClearedWord
    sep #$20
    .a8
    lda a:fieldFramePhase
    sta a:setupFramePhase
    bne @notPhase0
    jsr SetupObj_LoadCellTable
@notPhase0:
    stz z:<cellUploadCount
    .i16
    ldx #$0000
@nextObject:
    lda a:setupObjectBusy,x
    beq @skip
    phx
    rep #$20
    .a16
    txa
    sta z:<setupCurIndex
    xba
    asl a
    clc
    adc #.loword(actors+3*.sizeof(Actor))
    tax
    stx z:<setupCurObject
    lda z:<setupCurIndex
    xba
    lsr a
    clc
    adc #.loword(setupPieceLists)
    sta z:<setupCurPieces
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_EVERY_FRAME
    bne @inPhase
    lda a:SetupObject::flags+1,x
    eor a:setupFramePhase
    and #.hibyte(SETUPOBJ_PHASE_MASK)
    bne @next
@inPhase:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_UPPER_SLOT
    bne @callHandler
    lda a:SetupObject::state,x
    beq @update
    lda f:eventFlags+255
    bit #$0001
    bne @next
    lda a:dialogueRequests
    bit #DIALOGUE_REQ_TILEMAP
    bne @next
@update:
    jsr SetupObj_MeasureCharacterOffsets
    jsr SetupObj_UpdateCombat
    ldx z:<setupCurObject
@callHandler:
    jsr SetupObj_CallHandler
@handlerReturned:
    ldx z:<setupCurObject               ; JMP ($0276) handlers return here by RTS: carry set = free the record
    bcc @keepRecord
    stz a:Actor::slotState,x
    stz a:SetupObject::selfDraw,x
    plx
    sep #$20
    .a8
    stz a:setupObjectBusy,x
    bra @skip
@keepRecord:
    jsr SetupObj_PostUpdate
@next:
    plx
    sep #$20
@skip:
    inx
    cpx #$0009
    bne @nextObject
    rep #$20
    .a16
    rts

; After the handler: a SETUPOBJ_BG_FRAME object sets the BG origin to its position; an
; SETUPOBJ_ANIMATED object steps its sprite script. In: X = object.
SetupObj_PostUpdate:
    lda a:SetupObject::flags,x
    .a16
    bit #SETUPOBJ_BG_FRAME
    beq @notBgFrame
    lda a:SetupObject::mapX,x
    sta a:setupBgOriginX
    lda a:SetupObject::z,x
    lsr a
    eor z:<setupAllOnes
    inc a
    clc
    adc a:SetupObject::mapY,x
    sta a:setupBgOriginY
@notBgFrame:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_ANIMATED
    beq @done
    jsr SetupObj_UpdateAnimation
@done:
    rts

; Copies 77 bytes of the cell table from C1:(setupCellTableSource) to cellSlotTiles and resets
; the low/high cell cursors (0, $30). 8-bit A on entry.
SetupObj_LoadCellTable:
    .a8
    lda #^Setup_CellTables
    sta z:<(cellTablePtr+2)
    lda #$00
    sta f:WMADDH
    rep #$20
    .a16
    lda #.loword(cellSlotTiles)
    sta f:WMADDL
    lda z:<setupCellTableSource
    sta z:<cellTablePtr
    sep #$30
    .a8
    .i8
    ldy #$00
@copyByte:
    lda [<cellTablePtr],y
    sta f:WMDATA
    iny
    cpy #$4D
    bne @copyByte
    stz a:cellLowNext
    lda #$30
    sta a:cellHighNext
    rep #$10
    .i16
    rts

; Stores, for each character 0-2, |dx| and |dy| (max $80) from the object in charOffsets; byte
; +2 of each triple has bit 7 if the character is right of it, bit 6 if below. Only the first two flag bytes are
; cleared first: the third (+8) keeps last frame's bits while character 2 is not right of the object.
SetupObj_MeasureCharacterOffsets:
    stz a:SetupObject::charOffsets+2,x
    stz a:SetupObject::charOffsets+5,x
    lda a:SetupObject::mapX,x
    sta z:<selfMapX
    lda a:SetupObject::mapY,x
    sta z:<selfMapY
    .i16
    ldy #$0000
@nextCharacter:
    lda z:<selfMapX
    sec
    sbc a:.loword(actors+Actor::xPos),y
    bmi @characterRight
    .a16
    cmp #$0080
    bcc @storeDx
    lda #$0080
@storeDx:
    sep #$20
    .a8
    sta a:SetupObject::charOffsets,x
    rep #$20
    .a16
    bra @measureY
@characterRight:
    eor #$FFFF
    inc a
    cmp #$0080
    bcc @storeDxRight
    lda #$0080
@storeDxRight:
    sep #$20
    .a8
    sta a:SetupObject::charOffsets,x
    lda #$80
    sta a:SetupObject::charOffsets+2,x
    rep #$20
    .a16
@measureY:
    lda z:<selfMapY
    sec
    sbc a:.loword(actors+Actor::yPos),y
    bmi @characterBelow
    cmp #$0080
    bcc @storeDy
    lda #$0080
@storeDy:
    sep #$20
    .a8
    sta a:SetupObject::charOffsets+1,x
    rep #$20
    .a16
    bra @nextOffsets
@characterBelow:
    eor #$FFFF
    inc a
    cmp #$0080
    bcc @storeDyBelow
    lda #$0080
@storeDyBelow:
    sep #$20
    .a8
    sta a:SetupObject::charOffsets+1,x
    lda #$40
    ora a:SetupObject::charOffsets+2,x
    sta a:SetupObject::charOffsets+2,x
    rep #$20
    .a16
@nextOffsets:
    txa
    clc
    adc #$0003
    tax
    tya
    clc
    adc #.sizeof(Actor)
    tay
    cmp #3*.sizeof(Actor)
    bcc @nextCharacter
    ldx z:<setupCurObject
    rts

; Records strikes both ways, then runs the combat update (Stub_Combat_UpdateActor): result 1 shows the
; number (Actor_ShowNumberFar, X = the object's actor offset), 2 starts a hit reaction. In: none (uses setupCurObject).
SetupObj_UpdateCombat:
    ldx z:<setupCurObject
    jsr SetupObj_RecordStrikeOnCharacter
    jsr SetupObj_RecordCharacterStrike
    jsl Stub_Combat_UpdateActor
    sta z:<combatResult
    .a16
    and #$00FF
    beq @done
    cmp #$0001
    beq @showNumber
    cmp #$0002
    bne @done
    jsr SetupObj_StartHitReaction
    rts
@showNumber:
    stx z:<numberColourSet
    sty z:<numberValue
    lda z:<setupCurObject
    and #$1FFF
    tax
    lda z:<numberColourSet
    jsl Actor_ShowNumberFar
@done:
    rts

; For a hit of kind 8 or 9 (high byte of combatResult): sets hitReaction bit 0 plus bits 5-7 from
; bits 4-6, and colorCycle = $C0.
SetupObj_StartHitReaction:
    lda z:<combatResult
    xba
    .a16
    and #$00FF
    cmp #$0008
    beq @hitKind8or9
    cmp #$0009
    bne @done
@hitKind8or9:
    sep #$20
    .a8
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    and #$70
    asl a
    ora #$01
    ora a:SetupObject::hitReaction,x
    sta a:SetupObject::hitReaction,x
    lda #$C0
    sta a:Actor::colorCycle,x
    rep #$20
    .a16
@done:
    rts

; Calls the object's updateHandler through JMP (handlerVector) after counting stateTimer and
; frameCounter. The handler returns by RTS to SetupObj_UpdateAll with carry set to free the
; record. In: X = object, 16-bit A/X/Y.
SetupObj_CallHandler:
    inc a:SetupObject::stateTimer,x
    inc a:SetupObject::frameCounter,x
    lda a:SetupObject::updateHandler,x
    sta z:<handlerVector
    jmp (handlerVector)

; Draws one object. In: X = record offset from actors. Sets the current object, scrolls the BG
; for a SETUPOBJ_BG_FRAME object, skips objects without SETUPOBJ_LOW_CELLS while mapEntityMode bit 6, runs
; the colour commands and the action handler, handles flicker (SETUPOBJ_DRAW_FLICKER: every
; other frame hidden), then emits the sprite pieces at oamIndex and sets setupDrawnFlag.
SetupObj_Draw:
    txa
    sta z:<setupCurIndex
    clc
    .a16
    adc #.loword(actors)
    sta z:<setupCurObject
    tax
    sec
    sbc #.loword(actors+3*.sizeof(Actor))
    lsr a
    lsr a
    clc
    adc #.loword(setupPieceLists)
    sta z:<setupCurPieces
    lda a:SetupObject::flags,x
    sta z:<setupCurFlags
    bit #SETUPOBJ_BG_FRAME
    beq @notBgFrame
    jsr SetupObj_ScrollBgToObject
@notBgFrame:
    ldx z:<setupCurObject
    lda a:mapEntityMode
    bit #$0040                          ; mapEntityMode bit 6
    beq @runCommands
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_LOW_CELLS
    bne @runCommands
    rts
@runCommands:
    jsr SetupObj_RunColorCommands
    jsr SetupObj_RunActionHandler
    ldx z:<setupCurObject
    lda a:SetupObject::drawFlags,x
    bit #SETUPOBJ_DRAW_FLICKER
    beq @drawPieces
    bit #SETUPOBJ_DRAW_HIDDEN
    beq @hideThisFrame
    lda #SETUPOBJ_DRAW_HIDDEN
    eor a:SetupObject::drawFlags,x
    sta a:SetupObject::drawFlags,x
    rts
@hideThisFrame:
    lda #SETUPOBJ_DRAW_HIDDEN
    ora a:SetupObject::drawFlags,x
    sta a:SetupObject::drawFlags,x
@drawPieces:
    lda a:oamIndex
    lsr a
    lsr a
    sta z:<setupOamSlot
    lda a:oamHighBit
    sta z:<setupOamHighBitCopy
    lda #$0080
    sta z:<setupOamHighInit
    jsr SetupObj_DrawPieces
    lda z:<setupOamSlot
    asl a
    asl a
    sta a:oamIndex
    lda z:<setupOamSlot
    and #$0003
    tax
    lda z:<setupOamSlot
    lsr a
    lsr a
    tay
    sep #$20
    .a8
    lda f:SetupObj_OamHighBitA,x
    sta a:oamHighBit
    tya
    sta a:oamHighIndex
    rep #$20
    .a16
    lda #$0001
    sta a:setupDrawnFlag
    rts
