; object/tasks.s
; C2:300B-C2:3372
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export SetupRng_Range, SetupRng_Seed, Setup_PlaySong, Setup_PlaySfx, Setup_SetMusicVolume
.export SetupShadow_Update, SetupExplosion_Update, SetupChild_Update, SetupObj_FindNearestCharacter
.export SetupObj_FindFarthestCharacter, SetupObj_AccelerateInDirection, SetupObj_AimVelocityAtTarget

; Random number in 0..A: SetupRng_NextByte * (A + 1) / 256; with A = 0 the byte itself (0-255).
; In: A = range (low byte). Out: A = result; returns with 16-bit A and index, X clobbered, Y's high byte cleared.
; Works with DB = $00 or $7E (setupRngTable is in the low 8 KB).
SetupRng_Range:
    sep #$30
    .a8
    .i8
    pha
    jsr SetupRng_NextByte
    sta z:<mathOperandA
    pla
    beq @fullRange
    inc a
    sta z:<mathOperandB
    jsr Math_Multiply8
    lda z:<(mathResult+1)
    rep #$30
    .a16
    .i16
    and #$00FF
    rts
@fullRange:
    lda z:<mathOperandA
    rep #$30
    and #$00FF
    rts

; Next byte of the generator: advances setupRngIndexA / setupRngIndexB (mod 55) and XORs entry B into
; entry A. Out: A = new entry (8-bit A and index, as SetupRng_Range calls it).
SetupRng_NextByte:
    .i8
    ldx #$00
    jsr SetupRng_AdvanceIndex
    jsr SetupRng_AdvanceIndex
    ldx a:setupRngIndexB
    lda a:setupRngTable,x
    sta z:<rngEntryB
    ldx a:setupRngIndexA
    lda a:setupRngTable,x
    eor z:<rngEntryB
    sta a:setupRngTable,x
    rts

; Advances the index at setupRngIndexA + X (mod 55); X + 1. 8-bit A and index.
SetupRng_AdvanceIndex:
    inc a:setupRngIndexA,x
    lda a:setupRngIndexA,x
    .a8
    cmp #$37
    bne @done
    stz a:setupRngIndexA,x
@done:
    inx
    rts

; Seeds the generator: copies SetupRng_SeedTable to setupRngTable, setupRngIndexA = A * 55 / 256,
; setupRngIndexB = 31 entries further. In: A = seed byte (called from Setup_InitGame).
SetupRng_Seed:
    sep #$30
    .a8
    .i8
    sta a:setupRngIndexA
    ldx #$00
@copySeed:
    lda f:SetupRng_SeedTable,x
    sta a:setupRngTable,x
    inx
    cpx #$37
    bne @copySeed
    lda a:setupRngIndexA
    sta z:<mathOperandA
    lda #$37
    sta z:<mathOperandB
    jsr Math_Multiply8
    lda z:<(mathResult+1)
    sta a:setupRngIndexA
    clc
    adc #$1F
    cmp #$37
    bcc @storeIndexB
    sec
    sbc #$37
@storeIndexB:
    sta a:setupRngIndexB
    rep #$30
    .a16
    .i16
    rts

; Initial contents of setupRngTable (55 bytes).
SetupRng_SeedTable:
    .byte $9C, $F6, $F8, $63, $D9, $DB, $CB, $EC, $5E, $23, $1E, $10, $9B, $40, $61, $40
    .byte $7E, $1E, $82, $6B, $7A, $32, $74, $02, $FE, $6A, $27, $F6, $FA, $35, $08, $B6
    .byte $5F, $05, $8B, $B2, $1B, $C8, $1C, $D8, $1E, $F0, $2E, $1B, $DA, $EB, $B0, $6B
    .byte $BD, $A9, $91, $36, $39, $1D, $43

; Starts a song: soundCommand = SOUND_CMD_PLAY_SONG, operands = A (low byte), 4, $0F; Sound_Command.
; Target of the set-up script opcode sound.
Setup_PlaySong:
    sep #$20
    .a8
    xba
    lda #SOUND_CMD_PLAY_SONG
    sta f:soundCommand
    xba
    sta f:soundOperands
    lda #$04
    sta f:soundOperands+1
    lda #$0F
    sta f:soundOperands+2
    jsl Sound_Command
    rep #$20
    .a16
    rts

; Plays a sound effect: soundCommand = SOUND_CMD_PLAY_SFX, operand 0 = A (low byte), operands 1-2 = X (word);
; Sound_Command. Returns with M = 16. X is sent as it stands: the callers of this module load $000F
; first (0 for the guard sound); a caller that does not load it sends whatever X holds.
Setup_PlaySfx:
    sep #$20
    .a8
    xba
    lda #SOUND_CMD_PLAY_SFX
    sta f:soundCommand
    xba
    sta f:soundOperands
    rep #$20
    .a16
    txa
    sta f:soundOperands+1
    jsl Sound_Command
    rts

; Sends sound command A (low byte) without operands. Unreferenced.
Setup_SendSoundCommand:
    sep #$20
    .a8
    sta f:soundCommand
    jsl Sound_Command
    rep #$20
    .a16
    rts

; Sends SOUND_CMD_MUSIC_VOLUME with operand A (low byte).
Setup_SetMusicVolume:
    sep #$20
    .a8
    sta f:soundOperands
    lda #SOUND_CMD_MUSIC_VOLUME
    sta f:soundCommand
    jsl Sound_Command
    rep #$20
    .a16
    rts

; Handler of a shadow object (spawned by SetupObj_SpawnShadow): runs SetupShadow_States[state].
SetupShadow_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupShadow_States),x)

; States of the shadow object.
SetupShadow_States:
    .addr .loword(SetupShadow_Start)
    .addr .loword(SetupShadow_Follow)

; Shadow state 0: clears the sub-pixels and z, selfDraw = 1, sprite script SetupShadow_Anims[shadowSize],
; actionHandler = SetupShadow_StickToParent; falls through into SetupShadow_Follow (state 1).
SetupShadow_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::mapXSub,x
    stz a:SetupObject::mapYSub,x
    stz a:SetupObject::z,x
    .a16
    lda #$0001
    sta a:SetupObject::selfDraw,x
    lda a:SetupObject::shadowSize,x
    asl a
    tax
    lda f:SetupShadow_Anims,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    lda #.loword(SetupShadow_StickToParent)
    sta a:SetupObject::actionHandler,x

; Shadow state 1: follows the parent's shadowSize (params+0 = parent): 0 frees the shadow (carry set);
; a new value changes its sprite script. Carry clear otherwise.
SetupShadow_Follow:
    ldx z:<setupCurObject
    ldy a:SetupObject::params,x
    lda a:SetupObject::shadowSize,y
    beq @freeShadow
    cmp a:SetupObject::shadowSize,x
    beq @done
    sta a:SetupObject::shadowSize,x
    asl a
    tax
    lda f:SetupShadow_Anims,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
@done:
    clc
    rts
@freeShadow:
    sec
    rts

; Sprite script of the shadow for each shadowSize.
SetupShadow_Anims:
    .word $0000, $0003, $0004, $0005, $0006, $0000, $0006, $0005

; Action handler of the shadow: mapX = parent's mapX, mapY = parent's mapY + parent's groundOffset, i.e. the
; ground point under the parent whatever its z. In: X = shadow record, params+0 = parent record.
SetupShadow_StickToParent:
    lda a:SetupObject::params,x
    tay
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    clc
    adc a:SetupObject::groundOffset,y
    sta a:SetupObject::mapY,x
    rts

; Handler of an explosion (spawned by SetupObj_SpawnAtRandomOffset, object): SetupExplosion_States[state].
SetupExplosion_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupExplosion_States),x)

; States of the explosion object.
SetupExplosion_States:
    .addr .loword(SetupExplosion_Start)
    .addr .loword(SetupExplosion_WaitEnd)

; Explosion state 0: screenY = $7FFF (sorted last), layerFlags = 1, sub-pixels and z cleared,
; slotState = 1, sprite script $15C; falls through into SetupExplosion_WaitEnd (state 1).
SetupExplosion_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$7FFF
    sta a:Actor::screenY,x
    lda #$0001
    sta a:Actor::layerFlags,x
    stz a:SetupObject::mapXSub,x
    stz a:SetupObject::mapYSub,x
    stz a:SetupObject::z,x
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$015C
    jsr SetupObj_SetAnimation

; Explosion state 1: frees itself (carry set) once the sprite script has ended (animDelay = 0).
SetupExplosion_WaitEnd:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    beq @animEnded
    clc
    rts
@animEnded:
    sec
    rts

; Handler of a child sprite (ObjAnim_SpawnChild*, object): SetupChild_States[state].
SetupChild_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupChild_States),x)

; States of the child sprite.
SetupChild_States:
    .addr .loword(SetupChild_Start)
    .addr .loword(SetupChild_FollowParent)

; Child state 0: slotState = 1, screenY = $07FF, starts sprite script animScript (set by the spawner);
; falls through into SetupChild_FollowParent (state 1).
SetupChild_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$07FF
    sta a:Actor::screenY,x
    lda a:SetupObject::animScript,x
    jsr SetupObj_SetAnimation

; Child state 1: position = parent (params+0) mapX + params+2, mapY + params+4; frees itself when
; its sprite script has ended.
SetupChild_FollowParent:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    lda a:SetupObject::mapX,x
    sta z:<parentX
    lda a:SetupObject::mapY,x
    sta z:<parentY
    ldx z:<setupCurObject
    lda z:<parentX
    clc
    adc a:SetupObject::params+2,x
    sta a:SetupObject::mapX,x
    lda z:<parentY
    clc
    adc a:SetupObject::params+4,x
    sta a:SetupObject::mapY,x
    lda a:SetupObject::animDelay,x
    bne @keep
    sec
    rts
@keep:
    clc
    rts

; Nearest character: of slots 0-2 with slotState 1 and not STATUS_DEAD, the one with the smallest
; |dx| + |dy| to the current object (SetupObj_GetDistanceTo). Out: A = slot (0 if none),
; bestDistance = its distance ($7FFF if none), bestSlot = A. X = setupCurObject only when slot 2 was measured;
; when slot 2 is skipped (not slotState 1, or dead) X is left at slot 2's record (7E:E400).
SetupObj_FindNearestCharacter:
    .i16
    ldy #$0000
    .a16
    lda #$7FFF
    sta z:<bestDistance
    stz z:<bestSlot
@nextCharacter:
    tya
    xba
    asl a
    clc
    adc #.loword(actors)
    tax
    lda a:Actor::slotState,x
    and #$00FF
    cmp #SLOT_ACTIVE
    bne @skipCharacter
    lda a:Actor::status,x
    bmi @skipCharacter
    jsr SetupObj_GetDistanceTo
    cmp z:<bestDistance
    bcs @skipCharacter
    sta z:<bestDistance
    sty z:<bestSlot
@skipCharacter:
    iny
    cpy #$0003
    bne @nextCharacter
    lda z:<bestSlot
    rts

; Farthest character (as SetupObj_FindNearestCharacter, largest distance). Out: A = slot (0 if none),
; bestDistance = distance, bestSlot = A; X = setupCurObject only when slot 2 was measured, else slot 2's
; record (7E:E400). Ties go to the later slot (bcc after cmp bestDistance).
SetupObj_FindFarthestCharacter:
    .i16
    ldy #$0000
    stz z:<bestDistance
    stz z:<bestSlot
@nextCharacter:
    tya
    xba
    asl a
    clc
    .a16
    adc #.loword(actors)
    tax
    lda a:Actor::slotState,x
    and #$00FF
    cmp #SLOT_ACTIVE
    bne @skipCharacter
    lda a:Actor::status,x
    bmi @skipCharacter
    jsr SetupObj_GetDistanceTo
    cmp z:<bestDistance
    bcc @skipCharacter
    sta z:<bestDistance
    sty z:<bestSlot
@skipCharacter:
    iny
    cpy #$0003
    bne @nextCharacter
    lda z:<bestSlot
    rts

; First active, living character whose status has bit 1 or bit 4 set (part of STATUS_FLINCH, STATUS_UNCONSCIOUS).
; Out: A = slot, or $FFFF. No static caller.
SetupObj_FindStunnedCharacter:
    .i16
    ldy #$0000
@nextCharacter:
    tya
    xba
    asl a
    clc
    .a16
    adc #.loword(actors)
    tax
    lda a:Actor::slotState,x
    and #$00FF
    cmp #SLOT_ACTIVE
    bne @skipCharacter
    lda a:Actor::status,x
    bmi @skipCharacter
    lda a:Actor::status,x
    bit #$0012
    beq @skipCharacter
    tya
    rts
@skipCharacter:
    iny
    cpy #$0003
    bne @nextCharacter
    lda #$FFFF
    rts

; Adds an acceleration to xSpeed / ySpeed and clamps both to +-maxAxisSpeed.
; In: X = self, setupCallVector = long pointer to a table of (x, y) word pairs indexed by targetDir,
; maxAxisSpeed = maximum speed. Uses minAxisSpeed and accelX / accelY.
SetupObj_AccelerateInDirection:
    lda z:<maxAxisSpeed
    .a16
    eor #$FFFF
    inc a
    sta z:<minAxisSpeed
    lda a:BossObject::targetDir,x
    asl a
    asl a
    tay
    lda [<setupCallVector],y
    sta z:<accelX
    iny
    iny
    lda [<setupCallVector],y
    sta z:<accelY
    lda z:<accelX
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::xSpeed,x
    bmi @xNegative
    cmp z:<maxAxisSpeed
    bcc @clampY
    lda z:<maxAxisSpeed
    sta a:SetupObject::xSpeed,x
    bra @clampY
@xNegative:
    cmp z:<minAxisSpeed
    bcs @clampY
    lda z:<minAxisSpeed
    sta a:SetupObject::xSpeed,x
@clampY:
    lda z:<accelY
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::ySpeed,x
    bmi @yNegative
    cmp z:<maxAxisSpeed
    bcc @done
    lda z:<maxAxisSpeed
    sta a:SetupObject::ySpeed,x
    bra @done
@yNegative:
    cmp z:<minAxisSpeed
    bcs @done
    lda z:<minAxisSpeed
    sta a:SetupObject::ySpeed,x
@done:
    rts

; Aims the speed at the target character: xSpeed / ySpeed = unit vector (Math_UnitVector) from self's
; mapX / mapY to actor targetSlot's xPos / yPos, times A (Math_MultiplySigned32, integer part).
; In: A = speed, X = self (= setupCurObject). Out: X = self.
SetupObj_AimVelocityAtTarget:
    sta z:<aimSpeed
    lda a:BossObject::targetSlot,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #.loword(actors)
    tax
    lda a:Actor::xPos,x
    sta z:<vecToX
    lda a:Actor::yPos,x
    sta z:<vecToY
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sta z:<vecFromX
    lda a:SetupObject::mapY,x
    sta z:<vecFromY
    jsr Math_UnitVector
    lda z:<unitX
    sta z:<mathOperandA
    lda z:<(unitX+2)
    sta z:<(mathOperandA+2)
    lda z:<aimSpeed
    sta z:<(mathOperandB+2)
    stz z:<mathOperandB
    jsr Math_MultiplySigned32
    lda z:<(mathResult+4)
    sta z:<aimSpeedX
    lda z:<unitY
    sta z:<mathOperandA
    lda z:<(unitY+2)
    sta z:<(mathOperandA+2)
    lda z:<aimSpeed
    sta z:<(mathOperandB+2)
    stz z:<mathOperandB
    jsr Math_MultiplySigned32
    lda z:<(mathResult+4)
    sta z:<aimSpeedY
    ldx z:<setupCurObject
    lda z:<aimSpeedX
    sta a:SetupObject::xSpeed,x
    lda z:<aimSpeedY
    sta a:SetupObject::ySpeed,x
    rts
