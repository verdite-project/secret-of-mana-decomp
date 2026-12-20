; engine/engine_c1e40e.s
; C1:E40E-C1:F413  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export AttackAnim_Choose, Hud_DrawIconSpritesFar, Hud_LoadIconTilesSyncedFar, Hud_LoadIconTiles
.export Event_TriggerFarResetDP, Event_TriggerFar, Event_UpdateFar, Field_InitDialogueWindowHdma
.export Map_LoadTileGraphics

; Chooses the animation of an attack: AttackAnim_GetTargetRange gives the target and a
; distance band (0-3); index = band * 144 + attackLevel * 16 + status kind (bit 0 / 1 / 4 of the
; target's status -> 1 / 2 / 3) * 4 + (target combatFlags & 2) + frameCounter bit 0 (status and combatFlags
; only for a live target). Characters: AttackAnim_CharChoice then AttackAnim_ByWeaponType (Actor +$68 * 40);
; monsters: AttackAnim_MonsterChoice (+$10 while weaponType bit 7) then AttackAnim_ByMonsterType (typeId * 32).
; In: X = attacker, carry as for AttackAnim_GetTargetRange. Out: A = animId, X preserved; the target actor
; is stored in the attacker's animReturnPos. DB = $7E inside. RTL. (format: animation-scripts.md)
AttackAnim_Choose:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    jsr AttackAnim_GetTargetRange
    sta f:WRMPYA
    lda #$90
    sta f:WRMPYB
    lda a:.loword(actors+Actor::attackLevel),x
    asl a
    asl a
    asl a
    asl a
    sta z:attackAnimKey
    stz z:attackAnimKey+1
    lda a:.loword(actors+Actor::slotState),y
    beq @addFrameBit
    bmi @addFrameBit
    lda a:.loword(actors+Actor::status),y
    bit #$01
    beq @testStatus2
    lda #$01
    bra @addStatusKind
@testStatus2:
    bit #$02
    beq @testStatus10
    lda #$02
    bra @addStatusKind
@testStatus10:
    bit #$10
    beq @addCombatFlag
    lda #$03
@addStatusKind:
    asl a
    asl a
    ora z:attackAnimKey
    sta z:attackAnimKey
@addCombatFlag:
    lda a:.loword(actors+Actor::combatFlags),y
    and #$02
    ora z:attackAnimKey
    sta z:attackAnimKey
@addFrameBit:
    lda z:frameCounter
    and #$01
    ora z:attackAnimKey
    sta z:attackAnimKey
    rep #$20
    .a16
    tya
    sta a:.loword(actors+Actor::animReturnPos),x
    lda f:RDMPYL
    clc
    adc z:attackAnimKey
    txy
    tax
    sep #$20
    .a8
    .i16
    cpy #$0600
    bcc @character
    lda a:.loword(actors+Actor::typeId),y
    sta f:WRMPYA
    lda #$20
    sta f:WRMPYB
    lda a:.loword(actors+Actor::weaponType),y
    asl a
    lda f:AttackAnim_MonsterChoice,x
    rep #$20
    .a16
    and #$00FF
    bcc @addTypeBase
    clc
    adc #$0010
@addTypeBase:
    adc f:RDMPYL
    tax
    sep #$20
    .a8
    lda f:AttackAnim_ByMonsterType,x
    bra @done
@character:
    lda a:.loword(actors+104),y
    sta f:WRMPYA
    lda #$28
    sta f:WRMPYB
    lda f:AttackAnim_CharChoice,x
    rep #$20
    .a16
    and #$00FF
    clc
    adc f:RDMPYL
    tax
    sep #$20
    .a8
    lda f:AttackAnim_ByWeaponType,x
@done:
    tyx
    plb
    rtl

; Finds the target of an attack and its distance band. Carry set: the target is the slot in aiTargetA's
; low nibble (* $200). Carry clear: the nearest present slot of the opposing three (objects 3-5 for a
; character, characters 0-2 for a monster; the second and third are skipped in objectSetupMode).
; Distance = the larger of the two distance bytes the monster keeps per character (+$50/+$53/+$56 of the
; monster, by character). In: X = attacker, carry. Out: Y = target actor, A = distance / 16, capped at 3. RTS.
AttackAnim_GetTargetRange:
    bcc @nearest
    lda a:.loword(actors+Actor::aiTargetA),x
    rep #$20
    .a16
    xba
    and #$0F00
    asl a
    tay
    .i16
    cpx #$0600
    bcs @attackerMonster
    cpx #$0000
    bne @attackerNotChar0
    lda a:.loword(actors+80),y
    bra @pickLarger
@attackerNotChar0:
    cpx #$0200
    bne @attackerChar2
    lda a:.loword(actors+83),y
    bra @pickLarger
@attackerChar2:
    lda a:.loword(actors+86),y
    bra @pickLarger
@attackerMonster:
    cpy #$0000
    bne @targetNotChar0
    lda a:.loword(actors+80),x
    bra @pickLarger
@targetNotChar0:
    cpy #$0200
    bne @targetIsChar2
    lda a:.loword(actors+83),x
    bra @pickLarger
@targetIsChar2:
    lda a:.loword(actors+86),x
@pickLarger:
    sep #$20
    .a8
    sta z:targetDistances
    xba
    cmp z:targetDistances
    bcs @haveDistance
    xba
@haveDistance:
    brl @toBand
@nearest:
    cpx #$0600
    bcc @characterAttacker
    brl @monsterNearest
@characterAttacker:
    ldy #$0050
    cpx #$0000
    beq @haveDistanceField
    ldy #$0053
    cpx #$0200
    beq @haveDistanceField
    ldy #$0056
@haveDistanceField:
    lda #$FD
    sta z:targetDistances
    lda a:.loword(actors+$600+Actor::slotState)
    beq @testObject4
    bmi @testObject4
    lda a:.loword(actors+$600),y
    cmp a:.loword(actors+$601),y
    bcs @storeObject3
    lda a:.loword(actors+$601),y
@storeObject3:
    sta z:targetDistances
@testObject4:
    lda #$FE
    sta z:targetDistances+1
    bit z:objectSetupMode
    bmi @testObject5
    lda a:.loword(actors+$800+Actor::slotState)
    beq @testObject5
    bmi @testObject5
    lda a:.loword(actors+$800),y
    cmp a:.loword(actors+$801),y
    bcs @storeObject4
    lda a:.loword(actors+$801),y
@storeObject4:
    sta z:targetDistances+1
@testObject5:
    lda #$FF
    sta z:targetDistances+2
    bit z:objectSetupMode
    bmi @pickNearestObject
    lda a:.loword(actors+$A00+Actor::slotState)
    beq @pickNearestObject
    bmi @pickNearestObject
    lda a:.loword(actors+$A00),y
    cmp a:.loword(actors+$A01),y
    bcs @storeObject5
    lda a:.loword(actors+$A01),y
@storeObject5:
    sta z:targetDistances+2
@pickNearestObject:
    lda z:targetDistances
    cmp z:targetDistances+1
    bcc @object3Nearer
    lda z:targetDistances+1
    cmp z:targetDistances+2
    bcs @nearestObject5
    ldy #$0800
    bra @toBand
@object3Nearer:
    cmp z:targetDistances+2
    bcc @nearestObject3
@nearestObject5:
    ldy #$0A00
    bra @toBand
@nearestObject3:
    ldy #$0600
    bra @toBand
@monsterNearest:
    lda #$FD
    sta z:targetDistances
    lda a:.loword(actors+Actor::slotState)
    beq @testChar1
    bmi @testChar1
    lda a:.loword(actors+80),x
    cmp a:.loword(actors+81),x
    bcs @storeChar0
    lda a:.loword(actors+81),x
@storeChar0:
    sta z:targetDistances
@testChar1:
    lda #$FE
    sta z:targetDistances+1
    bit z:objectSetupMode
    bmi @testChar2
    lda a:.loword(actors+$200+Actor::slotState)
    beq @testChar2
    bmi @testChar2
    lda a:.loword(actors+595),x
    cmp a:.loword(actors+596),x
    bcs @storeChar1
    lda a:.loword(actors+596),x
@storeChar1:
    sta z:targetDistances+1
@testChar2:
    lda #$FF
    sta z:targetDistances+2
    bit z:objectSetupMode
    bmi @pickNearestChar
    lda a:.loword(actors+$400+Actor::slotState)
    beq @pickNearestChar
    bmi @pickNearestChar
    lda a:.loword(actors+1110),x
    cmp a:.loword(actors+1111),x
    bcs @storeChar2
    lda a:.loword(actors+1111),x
@storeChar2:
    sta z:targetDistances+2
@pickNearestChar:
    lda z:targetDistances
    cmp z:targetDistances+1
    bcc @char0Nearer
    lda z:targetDistances+1
    cmp z:targetDistances+2
    bcs @nearestChar2
    ldy #$0200
    bra @toBand
@char0Nearer:
    cmp z:targetDistances+2
    bcc @nearestChar0
@nearestChar2:
    ldy #$0400
    bra @toBand
@nearestChar0:
    ldy #$0000
@toBand:
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$04
    bcc @done
    lda #$03
@done:
    rts

; Far entry of Hud_DrawIconSprites.
Hud_DrawIconSpritesFar:
    jsr Hud_DrawIconSprites
    rtl

; Adds the HUD icon sprites of the characters shown (hudCharacters x byte non-zero) to oamBuffer:
; Hud_AddIconSprite with that x byte, the character's framePieces+3 byte and tile $1E8 / $1EA / $1EC.
; Skipped while eventFlags byte 0 is zero, bg3SceneState is non-zero or mapChangeFlags = 3. RTS.
Hud_DrawIconSprites:
    sep #$20
    .a8
    lda f:eventFlags
    bne @enabled
    rts
@enabled:
    rep #$10
    .i16
    lda z:bg3SceneState
    beq @noScene
@return:
    rts
@noScene:
    lda z:mapChangeFlags
    cmp #$03
    beq @return
    lda a:hudCharacters+5
    beq @testChar1
    xba
    ldy #$01E8
    lda f:actors+Actor::framePieces+3
    jsr Hud_AddIconSprite
@testChar1:
    lda a:hudCharacters+21
    beq @testChar2
    xba
    ldy #$01EA
    lda f:actors+$200+Actor::framePieces+3
    jsr Hud_AddIconSprite
@testChar2:
    lda a:hudCharacters+37
    beq @done
    xba
    ldy #$01EC
    lda f:actors+$400+Actor::framePieces+3
    jsr Hud_AddIconSprite
@done:
    rts

; Adds one HUD icon sprite at oamIndex: x = ((HUD x byte & $1F) - 2) * 8, y = $C7, tile Y, priority 3,
; palette from bits 1-3 of the framePieces+3 byte; oamIndex += 4 and oamHighBit / oamHighIndex step to the
; next sprite (the high table itself is not written here).
; In: A low = framePieces+3 byte, B (high) = HUD x byte, Y = tile number. RTS.
Hud_AddIconSprite:
    xba
    .a8
    and #$1F
    dec a
    dec a
    asl a
    asl a
    asl a
    sta z:iconScreenX
    lda #$C7
    sta z:iconScreenY
    rep #$20
    .a16
    and #$0E00
    ora #$3000
    sta z:iconAttrBits
    tya
    ldy z:oamIndex
    ora z:iconAttrBits
    sta a:oamBuffer+2,y
    lda z:iconScreenX
    sta a:oamBuffer,y
    tya
    clc
    adc #$0004
    tay
    sty z:oamIndex
    sep #$20
    .a8
    lda z:oamHighBit
    asl a
    asl a
    bcc @storeHighBit
    inc z:oamHighIndex
    lda #$01
@storeHighBit:
    sta z:oamHighBit
    rts

; Far entry of Hud_LoadIconTiles (no caller found).
Hud_LoadIconTilesFar:
    jsr Hud_LoadIconTiles
    rtl

; Far entry of Hud_LoadIconTilesSynced.
Hud_LoadIconTilesSyncedFar:
    jsr Hud_LoadIconTilesSynced
    rtl

; Waits for one NMI (nmiRequest = 2 until the handler clears it), then falls through into
; Hud_LoadIconTiles.
Hud_LoadIconTilesSynced:
    sep #$20
    .a8
    lda #$02
    sta z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi

; Loads the HUD icon tiles of the three characters (by typeId) to VRAM from $7E80, $20 words apart
; (Hud_LoadIconForType); VMAIN = $80. RTS.
Hud_LoadIconTiles:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$80
    sta a:VMAIN
    ldy #$7E80
    sty z:hudIconVram
    lda f:actors+Actor::typeId
    jsr Hud_LoadIconForType
    lda f:actors+1*.sizeof(Actor)+Actor::typeId
    jsr Hud_LoadIconForType
    lda f:actors+2*.sizeof(Actor)+Actor::typeId
    jsr Hud_LoadIconForType
    rts

; Loads the 2x2-tile HUD icon of one type: icon = type & 3 for types below $EC, else type - $E9; its 4 tile
; words (Hud_IconTiles + icon * 8) are DMAed at hudIconVram (top row) and +$100 (bottom row), then
; hudIconVram += $20. In: A (8-bit) = typeId. X clobbered. RTS.
Hud_LoadIconForType:
    .a8
    cmp #$EC
    bcs @highType
    and #$03
    bra @haveIcon
@highType:
    sec
    sbc #$E9
@haveIcon:
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    tax
    lda z:hudIconVram
    sta a:VMADDL
    lda f:Hud_IconTiles,x
    jsr Hud_DmaTile
    lda f:Hud_IconTiles+2,x
    jsr Hud_DmaTile
    lda z:hudIconVram
    clc
    adc #$0100
    sta a:VMADDL
    lda f:Hud_IconTiles+4,x
    jsr Hud_DmaTile
    lda f:Hud_IconTiles+6,x
    jsr Hud_DmaTile
    lda z:hudIconVram
    clc
    adc #$0020
    sta z:hudIconVram
    sep #$20
    .a8
    rts

; DMAs one 4bpp tile (32 bytes) to VMDATA at once on channel 7 (not queued): source = bank $D5 + bits 12-14
; of A, offset (A & $7FF) * 32. In: A (16-bit) = tile word, VMADD already set. Returns with 16-bit A. RTS.
Hud_DmaTile:
    pha
    .a16
    and #$07FF
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:A1TL7
    lda #$1801
    sta a:DMAP7
    lda #$0020
    sta a:DASL7
    pla
    sep #$20
    .a8
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    clc
    adc #$D5
    sta a:A1B7
    lda #$80
    sta a:MDMAEN
    rep #$20
    .a16
    rts

; Far entry of Event_Trigger for code that runs with another D or DB: sets
; D = 0 and DB = $7E. In: A (16 bit) = script id.
Event_TriggerFarResetDP:
    php
    phd
    phb
    rep #$20
    .a16
    pha
    lda #$0000
    tcd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    pla
    jsr Event_Trigger
    plb
    pld
    plp
    rtl

; Far entry of Event_Trigger: sets DB = $7E. In: A (16-bit) = event id. X preserved. RTL.
Event_TriggerFar:
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    jsr Event_Trigger
    plb
    rtl

; Starts event A. Ids below EVENT_ID_DOOR are scripts (EventScripts_Low in bank $C9, from
; EVENT_ID_SECOND_BANK EventScripts_High in $CA), started only when eventState is idle or in-call: it sets
; eventScriptPtr and eventState = RUNNING; from idle it also marks eventTriggerActor's controller in
; controllerCharMask (bit 7), stops that actor unless a map change runs, and calls Event_ResetActorState.
; $0800-$0BFF take door id & $3FF (lastDoor; mapId, doorTargetX/Y from Map_Doors; mapChangeState = $40,
; mapChangeFlags = 0, Camera_SaveStateAndBackup first). $0C00-$0CFF: flight to the Map_SpotsC00 cell
; (flightX/Y, heading 0, mapChangeFlags = 4, Camera_SaveState); $0D00-$0D7F: landing at the Map_SpotsD00
; record (flightX/Y, flightTargetCellX, Field_RequestWorldMapLanding); both skipped while flightSpin
; bit 7. Higher ids: nothing. Every path clears controllerNewButtons. In: A (16-bit) = id. X preserved. RTS.
Event_Trigger:
    rep #$30
    .a16
    .i16
    phx
    cmp #EVENT_ID_DOOR
    bcs @doorId
    sta z:triggerEventId
    lda z:eventState
    and #$00FF
    beq @idle
    cmp #$00FF
    beq @idle
    brl @finish
@idle:
    lda z:triggerEventId
    cmp #EVENT_ID_SECOND_BANK
    php
    and #$03FF
    asl a
    tax
    plp
    bcs @secondBank
    lda f:EventScripts_Low,x
    sta z:eventScriptPtr
    sep #$20
    .a8
    lda #$C9
    bra @storeBank
@secondBank:
    lda f:EventScripts_High,x
    sta z:eventScriptPtr
    sep #$20
    lda #$CA
@storeBank:
    sta z:eventScriptPtr+2
    lda z:eventState
    cmp #EVENT_STATE_RUNNING
    lda #EVENT_STATE_RUNNING
    sta z:eventState
    bcc @jumpStartScript
    plx
    rts
@jumpStartScript:
    brl @startScript
@doorId:
    .a16
    cmp #$0C00
    bcs @spotC00
    pha
    jsl Camera_SaveStateAndBackup
    rep #$20
    pla
    and #$03FF
    sta a:lastDoor
    asl a
    asl a
    tax
    lda f:Map_Doors,x
    and #$01FF
    sta z:mapId
    lda f:Map_Doors+1,x
    and #$00FF
    lsr a
    sta z:doorTargetX
    lda f:Map_Doors+2,x
    sta z:doorTargetY
    sep #$20
    .a8
    lda #$40
    sta z:mapChangeState
    stz z:mapChangeFlags
    brl @finish
@spotC00:
    .a16
    cmp #$0D00
    bcs @spotD00
    bit z:flightSpin
    bmi @spotC00Done
    and #$00FF
    asl a
    tax
    lda f:Map_SpotsC00,x
    sta z:spotCellX
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:flightX
    lda z:spotCellY
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:flightY
    stz z:flightHeading
    sep #$20
    .a8
    lda #$04
    sta z:mapChangeFlags
    jsl Camera_SaveState
@spotC00Done:
    brl @finish
@spotD00:
    .a16
    cmp #$0D80
    bcs @idAboveD80
    bit z:flightSpin
    bmi @spotD00Done
    and #$007F
    asl a
    asl a
    tax
    lda f:Map_SpotsD00,x
    sta z:spotCellX
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:flightX
    lda z:spotCellY
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:flightY
    lda f:Map_SpotsD00+2,x
    sta a:flightTargetCellX
    jsl Field_RequestWorldMapLanding
@spotD00Done:
    brl @finish
@idAboveD80:
    cmp #$0E00
    bcs @idAboveE00
    brl @finish
@idAboveE00:
    cmp #$0F00
    bcs @finish
    brl @finish
@finish:
    rep #$10
    sep #$20
    .a8
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    stz z:controllerNewButtons+2
    plx
    rts
@startScript:
    rep #$10
    sep #$20
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    stz z:controllerNewButtons+2
    ldx z:eventTriggerActor
    ldy #$0000
    lda a:.loword(actors+Actor::controllerMask),x
    and #$07
    beq @testMapChange
    lsr a
    beq @markController
    iny
    lsr a
    beq @markController
    iny
@markController:
    lda a:controllerCharMask,y
    ora #$80
    sta a:controllerCharMask,y
@testMapChange:
    lda z:mapChangeState
    bne @resetState
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
@resetState:
    jsr Event_ResetActorState
    plx
    rts

; Far entry of Event_Update: sets DB = $7E.
Event_UpdateFar:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    jsr Event_Update
    plb
    rtl

; Runs the event VM for one frame: a wait state's handler (Event_WaitHandlers) while eventState has bit 7
; set, otherwise the handler of the next opcode (eventOpcode = the next 2 script bytes; all opcodes $50
; and up are text). Handlers run with A/X/Y 8 bit and jump back here to continue, or rts to end the
; frame. Skipped while a fade runs (screenEffects bit 0), mapChangeState or bg3SceneState is non-zero, or
; mapChangeFlags bit 2.
Event_Update:
    sep #$30
    .a8
    .i8
    lda z:screenEffects
    and #$01
    ora z:mapChangeState
    ora z:bg3SceneState
    beq @active
@done:
    rts
@active:
    lda z:mapChangeFlags
    and #$04
    bne @done
    lda z:eventState
    bpl @runOpcode
    asl a
    tax
    jmp (.loword(Event_WaitHandlers),x)
@runOpcode:
    rep #$20
    .a16
    lda [eventScriptPtr]
    sta z:eventOpcode
    sep #$20
    .a8
    cmp #$50
    bcc @dispatchOpcode
    lda #$50
@dispatchOpcode:
    asl a
    tax
    jmp (.loword(Event_OpcodeHandlers),x)

Event_WaitHandlers:
    ; handlers of eventState $80-$8F
    .addr .loword(Event_WaitGather)
    .addr .loword(Event_WaitText)
    .addr .loword(Event_WaitTimer)
    .addr .loword(Event_WaitButton)
    .addr .loword(Event_WaitNone)
    .addr .loword(Event_WaitMovesDone)
    .addr .loword(Event_WaitScreenRequest)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)

Event_OpcodeHandlers:
    ; handlers of opcodes $00-$50
    .addr .loword(Event_OpEnd)
    .addr .loword(Event_OpYield)
    .addr .loword(Event_OpReturn)
    .addr .loword(Event_OpGatherParty)
    .addr .loword(Event_OpToggleCharacterDisplayBit7)
    .addr .loword(Event_OpToggleCharacterDisplayBit7)
    .addr .loword(Event_OpHoldParty)
    .addr .loword(Event_OpReleaseParty)
    .addr .loword(Event_OpWaitMoves)
    .addr .loword(Event_OpRefreshObjects)
    .addr .loword(Event_OpRebuildMap)
    .addr .loword(Event_OpSaveMap)
    .addr .loword(Event_OpClearSavedMap)
    .addr .loword(Event_OpWarpSavedMap)
    .addr .loword(Event_OpShopSell)
    .addr .loword(Event_OpShopForge)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpWarp)
    .addr .loword(Event_OpWarp)
    .addr .loword(Event_OpWarp)
    .addr .loword(Event_OpWarp)
    .addr .loword(Event_OpTriggerSpot)
    .addr .loword(Event_OpTriggerWorldSpot)
    .addr .loword(Event_OpGiveItem)
    .addr .loword(Event_OpSystem)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpWait)
    .addr .loword(Event_OpIncFlag)
    .addr .loword(Event_OpDecFlag)
    .addr .loword(Event_OpPartyAdd)
    .addr .loword(Event_OpPartyRemove)
    .addr .loword(Event_OpScreenEffect)
    .addr .loword(Event_OpShopBuy)
    .addr .loword(Event_OpRestore)
    .addr .loword(Event_OpSetFlag)
    .addr .loword(Event_OpStartAction)
    .addr .loword(Event_OpWalk)
    .addr .loword(Event_OpSetBackdrop)
    .addr .loword(Event_OpStartActionNoWait)
    .addr .loword(Event_OpRedrawHud)
    .addr .loword(Event_OpAddSubGold)
    .addr .loword(Event_OpAddSubGold)
    .addr .loword(Event_OpIfTrigger)
    .addr .loword(Event_OpSetActorByte)
    .addr .loword(Event_OpSetAnimStep)
    .addr .loword(Event_OpIfController)
    .addr .loword(Event_OpIfPlayerCount)
    .addr .loword(Event_OpStall3D)
    .addr .loword(Event_OpStall3E)
    .addr .loword(Event_OpStall3F)
    .addr .loword(Event_OpSound)
    .addr .loword(Event_OpDrawMapPiece)
    .addr .loword(Event_OpIfFlagInRange)
    .addr .loword(Event_OpCombineFlag)
    .addr .loword(Event_OpStall44)
    .addr .loword(Event_OpStall45)
    .addr .loword(Event_OpStall46)
    .addr .loword(Event_OpStall47)
    .addr .loword(Event_OpCombineFlags)
    .addr .loword(Event_OpIfActorByte)
    .addr .loword(Event_OpIfActorByte)
    .addr .loword(Event_OpIfActorByte)
    .addr .loword(Event_OpIfActorByte)
    .addr .loword(Event_OpIfActorByte)
    .addr .loword(Event_OpIfActorByte)
    .addr .loword(Event_OpStall4F)
    .addr .loword(Event_OpText)

; Opcode $00: ends the script and releases the party (clears eventState, partyScriptControl,
; eventGatherPending, eventOtherActor, controllerNewButtons and bit 7 of each controllerCharMask byte);
; ends the frame (RTS). Also the tail of Event_OpTriggerSpot and Event_OpSystem 3/4.
Event_OpEnd:
    stz z:partyScriptControl
    stz z:eventState
    stz z:eventGatherPending
    stz z:eventOtherActor
    stz z:eventOtherActor+1
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    stz z:controllerNewButtons+2
    lda z:controllerCharMask
    .a8
    and #$7F
    sta z:controllerCharMask
    lda z:controllerCharMask+1
    and #$7F
    sta z:controllerCharMask+1
    lda z:controllerCharMask+2
    and #$7F
    sta z:controllerCharMask+2
    rts

; Opcode $01: skips the opcode and ends the frame.
Event_OpYield:
    rep #$20
    .a16
    inc z:eventScriptPtr
    rts

; Opcode $02: returns from a script call (eventScriptPtr = eventReturnPtr) and continues with the next opcode.
Event_OpReturn:
    lda z:eventReturnPtr
    sta z:eventScriptPtr
    lda z:eventReturnPtr+1
    sta z:eventScriptPtr+1
    lda z:eventReturnPtr+2
    sta z:eventScriptPtr+2
    brl Event_Update

; Opcode $03: stops the characters other than eventTriggerActor (Actor_StopMotion), sets eventGatherPending
; and enters wait state EVENT_WAIT_GATHER (Event_WaitGather); steps 1 byte and ends the frame.
Event_OpGatherParty:
    .a8
    lda #EVENT_WAIT_GATHER
    sta z:eventGatherPending
    sta z:eventState
    rep #$10
    .i16
    ldx #$0000
    cpx z:eventTriggerActor
    beq @testChar1
    jsr Actor_StopMotion
@testChar1:
    ldx #$0200
    cpx z:eventTriggerActor
    beq @testChar2
    jsr Actor_StopMotion
@testChar2:
    ldx #$0400
    cpx z:eventTriggerActor
    beq @done
    jsr Actor_StopMotion
@done:
    rep #$20
    .a16
    inc z:eventScriptPtr
    rts

; Opcodes $04 / $05: toggles bit 7 of displayFlags of the three characters and ends the frame.
; What bit 7 shows is not established.
Event_OpToggleCharacterDisplayBit7:
    lda a:.loword(actors+Actor::displayFlags)
    .a8
    eor #$80
    sta a:.loword(actors+Actor::displayFlags)
    lda a:.loword(actors+$200+Actor::displayFlags)
    eor #$80
    sta a:.loword(actors+$200+Actor::displayFlags)
    lda a:.loword(actors+$400+Actor::displayFlags)
    eor #$80
    sta a:.loword(actors+$400+Actor::displayFlags)
    rep #$20
    .a16
    inc z:eventScriptPtr
    rts

; Opcode $06: sets partyScriptControl bit 7 and calls Party_StopIfIdle; when it returns carry clear the
; opcode is stepped over (Event_YieldNext), otherwise it is retried next frame. Ends the frame.
Event_OpHoldParty:
    .a8
    lda #$80
    tsb z:partyScriptControl
    jsl Party_StopIfIdle
    bcc Event_YieldNext
    rts

; Opcode $07: gives the party back to the player (clears partyScriptControl bit 7); falls through into
; Event_YieldNext.
Event_OpReleaseParty:
    lda z:partyScriptControl
    .a8
    and #$7F
    sta z:partyScriptControl

; Steps over the opcode and ends the frame.
Event_YieldNext:
    rep #$20
    .a16
    inc z:eventScriptPtr
    rts

; Opcode $08: waits until scripted moves are done.
Event_OpWaitMoves:
    .a8
    lda #EVENT_WAIT_MOVES
    sta z:eventState
    rep #$20
    .a16
    inc z:eventScriptPtr
    rts

; Opcode $09: re-checks the objects of the map (Event_RefreshObject) from slot 11 (slot 5 when mapEntityMode
; bit 7) down to slot 3; steps 1 byte and ends the frame.
Event_OpRefreshObjects:
    rep #$10
    .i16
    ldx #$1600
    bit z:mapEntityMode
    bpl @nextObject
    ldx #$0A00
@nextObject:
    stx z:refreshActor
    jsr Event_RefreshObject
    rep #$20
    .a16
    lda z:refreshActor
    sec
    sbc #$0200
    tax
    cmp #$0600
    bcs @nextObject
    inc z:eventScriptPtr
    rts

; Re-evaluates one object's flag condition (Object_CheckFlagCondition with Y = entityOffset) and removes it
; (Object_Remove) when the condition fails or the slot is already empty. In: X = object. RTS.
Event_RefreshObject:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @remove
    ldy a:.loword(actors+Actor::entityOffset),x
    jsl Object_CheckFlagCondition
    bcs @done
@remove:
    jsl Object_Remove
@done:
    rts

; Opcode $0A: steps 1 byte, then Map_RefreshLayersFar with carry set (reloads the map frames, renumbers the
; trigger tiles and redraws the screen); ends the frame.
Event_OpRebuildMap:
    rep #$20
    .a16
    inc z:eventScriptPtr
    sec
    jsl Map_RefreshLayersFar
    rts

; Opcode $0B: stores lastDoor in returnDoor; steps 1 byte and ends the frame.
Event_OpSaveMap:
    rep #$20
    .a16
    lda a:lastDoor
    sta a:returnDoor
    bra Event_AdvanceYield

; Opcode $0C: clears returnDoor; steps 1 byte and ends the frame.
Event_OpClearSavedMap:
    rep #$20
    .a16
    stz a:returnDoor
    bra Event_AdvanceYield

; Opcode $0D: steps 1 byte and changes map through door returnDoor (tail-jumps to Event_Trigger with
; returnDoor | $0800).
Event_OpWarpSavedMap:
    rep #$20
    .a16
    inc z:eventScriptPtr
    lda a:returnDoor
    ora #$0800
    brl Event_Trigger

; Opcode $0E: opens the sell menu: Event_BeginShopMenu (X = eventOtherActor), Stub_Shop_OpenSell with
; A = mapHeaderBit8, then Event_EndShopMenu. Steps 1 byte.
Event_OpShopSell:
    rep #$30
    .a16
    .i16
    inc z:eventScriptPtr
    ldx z:eventOtherActor
    jsr Event_BeginShopMenu
    lda z:mapHeaderBit8
    and #$00FF
    jsl Stub_Shop_OpenSell
    brl Event_EndShopMenu

; Opcode $0F: opens the forge menu: Event_BeginShopMenu (X = eventOtherActor), Stub_Shop_OpenForge with
; A = mapHeaderBit8, then Event_EndShopMenu. Steps 1 byte.
Event_OpShopForge:
    rep #$30
    .a16
    .i16
    inc z:eventScriptPtr
    ldx z:eventOtherActor
    jsr Event_BeginShopMenu
    lda z:mapHeaderBit8
    and #$00FF
    jsl Stub_Shop_OpenForge
    brl Event_EndShopMenu

; Steps over the opcode and ends the frame.
Event_AdvanceYield:
    rep #$20
    .a16
    inc z:eventScriptPtr
    rts

; Opcodes $10-$17: jump to script (opcode & 7) * $100 + operand: clears eventState so that Event_Trigger
; starts it, and continues with it in the same frame when it started (eventState non-zero); otherwise
; (a door or spot id) the script ends and the frame ends.
Event_OpJump:
    stz z:eventState
    rep #$20
    .a16
    lda z:eventOpcode
    xba
    and #$07FF
    jsr Event_Trigger
    sep #$20
    .a8
    lda z:eventState
    bne @continue
    rts
@continue:
    brl Event_Update

; Opcodes $18-$1B: steps 2 bytes and changes map through door (opcode & 3) * $100 + operand (tail-jumps to
; Event_Trigger with $0800 added).
Event_OpWarp:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    lda z:eventOpcode
    xba
    and #$03FF
    ora #$0800
    brl Event_Trigger

; Opcode $1C: steps 2 bytes, triggers id $0C00 + operand (Event_Trigger: flight to the Map_SpotsC00 cell),
; then ends the script (Event_OpEnd).
Event_OpTriggerSpot:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    lda z:eventOperand
    and #$00FF
    ora #$0C00
    jsr Event_Trigger
    sep #$20
    .a8
    brl Event_OpEnd

; Opcode $1D: steps 2 bytes, sets flightMode = (flightMode & $F0) | operand bit 6 (as bit 0) and tail-jumps
; to Event_Trigger with id $0D00 + (operand & $3F) (landing at the Map_SpotsD00 record,
; Field_RequestWorldMapLanding).
Event_OpTriggerWorldSpot:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    sep #$20
    .a8
    lda z:flightMode
    and #$F0
    bit z:eventOperand
    bvc @storeFlightMode
    ora #$01
@storeFlightMode:
    sta z:flightMode
    rep #$20
    .a16
    lda z:eventOperand
    and #$003F
    ora #$0D00
    brl Event_Trigger

; Opcode $1E: steps 2 bytes, gives item operand (Stub_Inventory_AddItem, X = eventTriggerActor) and
; continues with the next opcode.
Event_OpGiveItem:
    rep #$10
    .i16
    ldx z:eventScriptPtr
    inx
    inx
    stx z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    jsl Stub_Inventory_AddItem
    brl Event_Update

; Opcode $1F: steps 2 bytes and runs system command operand: 0-2 Stub_Menu_RunScreen (X = command, A = 0)
; then Screen_RestoreAfterMenu; 3 / 4 flightX = flightY = $0D80, flightMode = 2 / $84,
; Field_RequestWorldMapLanding and Event_OpEnd; 5 nothing; 6 Stub_Menu_RunSaveScreen (A = lastDoor) then
; Screen_RestoreAfterMenu; 7 jml Reset_Entry; 8-11 Stub_Party_ReequipWeapons; 12 Stub_Treasure_Open
; (A = eventTriggerActor, X = eventOtherActor); 16 Stub_Party_SaveTriggerPosition (A = eventTriggerActor);
; 13-15 and 17+ jml Stub_Boot_ReloadProgram. Ends the frame.
Event_OpSystem:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    sep #$20
    .a8
    lda z:eventOperand
    cmp #$03
    bcs @sub3Up
    tax
    lda #$00
    jsl Stub_Menu_RunScreen
    jsr Screen_RestoreAfterMenu
    rts
@sub3Up:
    cmp #$05
    bcs @sub5Up
    cmp #$03
    bne @sub4
    rep #$20
    .a16
    lda #$0D80
    sta z:flightX
    lda #$0D80
    sta z:flightY
    sep #$20
    .a8
    lda #$02
    bra @startFlight
@sub4:
    rep #$20
    .a16
    lda #$0D80
    sta z:flightX
    lda #$0D80
    sta z:flightY
    sep #$20
    .a8
    lda #$84
@startFlight:
    sta z:flightMode
    jsl Field_RequestWorldMapLanding
    brl Event_OpEnd
@sub5Up:
    bne @sub6Up
    rts
@sub6Up:
    cmp #$06
    bne @sub7Up
    rep #$20
    .a16
    lda a:lastDoor
    jsl Stub_Menu_RunSaveScreen
    jsr Screen_RestoreAfterMenu
    rts
@sub7Up:
    .a8
    cmp #$07
    bne @sub8Up
    jml Reset_Entry
@sub8Up:
    cmp #$0C
    bcs @sub12Up
    jsl Stub_Party_ReequipWeapons
    rts
@sub12Up:
    bne @sub13Up
    rep #$30
    .a16
    .i16
    lda z:eventTriggerActor
    ldx z:eventOtherActor
    jsl Stub_Treasure_Open
    rts
@sub13Up:
    .a8
    cmp #$10
    bne @reloadProgram
    rep #$30
    .a16
    lda z:eventTriggerActor
    jsl Stub_Party_SaveTriggerPosition
    rts
@reloadProgram:
    jml Stub_Boot_ReloadProgram

; Opcodes $20-$27: call script (opcode & 7) * $100 + operand and come back (one level): eventReturnPtr =
; the next opcode, eventState = EVENT_STATE_IN_CALL, Event_Trigger; continues with the called script in
; the same frame when eventState is non-zero.
Event_OpCall:
    lda z:eventScriptPtr+2
    sta z:eventReturnPtr+2
    .a8
    lda #$FF
    sta z:eventState
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0002
    sta z:eventReturnPtr
    sep #$20
    .a8
    lda z:eventOpcode
    and #$07
    xba
    lda z:eventOperand
    jsr Event_Trigger
    sep #$20
    lda z:eventState
    bne @continue
    rts
@continue:
    brl Event_Update

; Opcode $28: operand 0 waits for a button (EVENT_WAIT_BUTTON; clears controllerNewButtons of
; eventTriggerActor's controller), otherwise waits operand frames (eventWaitTimer, EVENT_WAIT_TIMER).
; Steps 2 bytes and ends the frame.
Event_OpWait:
    lda z:eventOperand
    bne @timed
    .a8
    lda #EVENT_WAIT_BUTTON
    sta z:eventState
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::controllerMask),x
    dec a
    cmp #$03
    bne @haveController
    lda #$02
@haveController:
    sep #$20
    tax
    lda #$00
    sta z:controllerNewButtons,x
    bra @advance
@timed:
    sta z:eventWaitTimer
    lda #EVENT_WAIT_TIMER
    sta z:eventState
@advance:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    rts

; Opcode $29: increments the low nibble of eventFlags[operand] (stops at 15) and continues. Flag 0 at 0
; is special: with mapEntityMode bit 7 clear it sets that bit, clears controllerNewButtons and leaves the
; flag 0 (continues); with bit 7 set it sets the flag to 1, runs IrisEffect_Run and tail-jumps to
; Hud_RebuildSynced (ends the frame).
Event_OpIncFlag:
    ldx z:eventOperand
    beq @flag0
    lda a:.loword(eventFlags),x
@increment:
    inc a
    .a8
    and #$0F
    bne @storeValue
    lda #$0F
@storeValue:
    sta z:flagNibble
    bra Event_StoreFlagNibble
@flag0:
    lda a:.loword(eventFlags),x
    bne @increment
    lda z:mapEntityMode
    bmi @enableHud
    eor #$80
    sta z:mapEntityMode
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    stz z:controllerNewButtons+2
    stz z:flagNibble
    bra Event_StoreFlagNibble
@enableHud:
    inc a:.loword(eventFlags),x
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    jsl IrisEffect_Run
    jmp Hud_RebuildSynced

; Opcode $2A: decrements the low nibble of eventFlags[operand] (stops at 0), falls into
; Event_StoreFlagNibble and continues.
Event_OpDecFlag:
    ldx z:eventOperand
    lda a:.loword(eventFlags),x
    .a8
    and #$0F
    dec a
    bpl @storeValue
    lda #$00
@storeValue:
    sta z:flagNibble

; Stores flagNibble in the low nibble of eventFlags,x, steps 2 bytes and continues with the next opcode.
Event_StoreFlagNibble:
    lda a:.loword(eventFlags),x
    .a8
    and #$F0
    ora z:flagNibble
    sta a:.loword(eventFlags),x
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    brl Event_Update

; Opcode $2B: adds character (operand & $0F) to the party: slotState = 1 (word store: +1 cleared),
; position of eventOtherActor, speeds 0, layerFlags / +$8E / groundTile of eventTriggerActor, facing opposite
; to eventTriggerActor's, animKey = $FF; starts its AI (Ai_StartFar) and tail-jumps to Hud_RebuildSynced.
; Steps 2 bytes.
Event_OpPartyAdd:
    rep #$30
    .a16
    .i16
    ldy z:eventTriggerActor
    lda z:eventOpcode
    and #$0F00
    asl a
    tax
    lda #$0001
    sta a:.loword(actors+Actor::slotState),x
    ldy z:eventOtherActor
    lda a:.loword(actors+Actor::xPos),y
    sta a:.loword(actors+Actor::xPos),x
    lda a:.loword(actors+Actor::yPos),y
    sta a:.loword(actors+Actor::yPos),x
    lda #$0000
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
    ldy z:eventTriggerActor
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    sep #$20
    .a8
    lda a:.loword(actors+Actor::layerFlags),y
    sta a:.loword(actors+Actor::layerFlags),x
    lda a:.loword(actors+Actor::groundAttr),y
    sta a:.loword(actors+Actor::groundAttr),x
    lda a:.loword(actors+Actor::groundTile),y
    sta a:.loword(actors+Actor::groundTile),x
    lda a:.loword(actors+Actor::facing),y
    cmp #$02
    bcc @oppositeVertical
    eor #$80
    bra @storeFacing
@oppositeVertical:
    eor #$01
@storeFacing:
    sta a:.loword(actors+Actor::facing),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    lda a:.loword(actors+Actor::typeId),x
    jsl Ai_StartFar
    jmp Hud_RebuildSynced

; Opcode $2C: removes character (operand & $0F) from the party: slotState = $80 (word store: +1 cleared);
; if a controller drove it, clears its controllerMask and that controller's controllerCharMask byte and calls
; Controller_ToggleCharacterFar. Steps 2 bytes and tail-jumps to Hud_RebuildSynced.
Event_OpPartyRemove:
    rep #$30
    .a16
    .i16
    lda z:eventOpcode
    and #$0F00
    asl a
    tax
    lda #$0080
    sta a:.loword(actors+Actor::slotState),x
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    sep #$20
    .a8
    lda a:.loword(actors+Actor::controllerMask),x
    beq @rebuildHud
    stz a:.loword(actors+Actor::controllerMask),x
    and #$0F
    dec a
    cmp #$03
    bne @haveController
    lda #$02
@haveController:
    sep #$10
    .i8
    tax
    lda #$00
    sta z:controllerCharMask,x
    jsl Controller_ToggleCharacterFar
@rebuildHud:
    jmp Hud_RebuildSynced

; Opcode $2D: screen and palette functions by the operand: 0 start a flash (effectCounter = 0, brightness saved
; in flashSavedBrightness, screenEffects bit 2), 1 effectCounter = 1, 2 / 3 / 4 screenShake = $E0 / $60 / 0,
; 5 / 6 / $80-$8F start a tint fade toward the colour word that follows (paletteAltSource = $20 / $60 / low
; nibble; Palette_SaveForFade; tintColour = 0; steps 4), 7 fade the tint back (paletteAltSource bit 7, only
; when it is non-zero), 8 screenEffects bit 3 (camera recentre) and wait (EVENT_WAIT_SCREEN). 5, 6, $80-$8F,
; 8 and 7 with a tint end the frame; the rest step 2 and continue with Event_Update. (event-script.md, op_2D)
Event_OpScreenEffect:
    lda z:eventOperand
    bpl @below80
    .a8
    cmp #$90
    bcs @jumpContinue
    and #$0F
    bra @startTint
@jumpContinue:
    brl @continue
@below80:
    bne @notFlash
    lda #$00
    sta a:effectCounter
    lda z:brightness
    sta a:flashSavedBrightness
    lda #$04
    tsb z:screenEffects
    bra @continue
@notFlash:
    cmp #$01
    bne @notCounter
    lda #$01
    sta a:effectCounter
    bra @continue
@notCounter:
    cmp #$02
    bne @notShakeE0
    lda #$E0
    sta z:screenShake
    bra @continue
@notShakeE0:
    cmp #$03
    bne @notShake60
    lda #$60
    sta z:screenShake
    bra @continue
@notShake60:
    cmp #$04
    bne @notStopShake
    stz z:screenShake
    bra @continue
@notStopShake:
    cmp #$05
    bne @notTint20
    lda #$20
    bra @startTint
@notTint20:
    cmp #$06
    bne @notTint60
    lda #$60
@startTint:
    pha
    jsl Palette_SaveForFade
    pla
    sta z:paletteAltSource
    rep #$20
    .a16
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta a:fadeTargetColour
    stz a:tintColour
    lda z:eventScriptPtr
    clc
    adc #$0004
    sta z:eventScriptPtr
    rts
@notTint60:
    .a8
    cmp #$07
    bne @notTintBack
    lda z:paletteAltSource
    beq @continue
    ora #$80
    sta z:paletteAltSource
@endFrame:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    rts
@notTintBack:
    .a8
    cmp #$08
    bne @continue
    lda #$08
    tsb z:screenEffects
    lda #EVENT_WAIT_SCREEN
    sta z:eventState
    bra @endFrame
@continue:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    brl Event_Update

; Opcode $2E: opens the buy menu: Event_BeginShopMenu (X = eventOtherActor), Stub_Shop_OpenBuy with
; A = mapHeaderBit8, Y = operand (shop), then Event_EndShopMenu. Steps 2 bytes.
Event_OpShopBuy:
    rep #$30
    .a16
    .i16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    lda z:eventOperand
    and #$00FF
    tay
    ldx z:eventOtherActor
    jsr Event_BeginShopMenu
    lda z:mapHeaderBit8
    and #$00FF
    jsl Stub_Shop_OpenBuy
    brl Event_EndShopMenu

; Opcode $2F: restores HP (operand bits 6-7 clear: hp = hpMax), MP (bit 7: mp = mpMax) or status (bit 6:
; Event_RunCombatUpdate). Target from the low bits: 0 eventTriggerActor, 1-3 character n-1, 4+ all three.
; Steps 2 bytes and continues.
Event_OpRestore:
    rep #$10
    .i16
    ldy z:eventScriptPtr
    iny
    iny
    sty z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    bmi @mpBit
    .a8
    cmp #$40
    bcs @statusBit
    and #$3F
    beq @restoreHp
    cmp #$04
    bcs @restoreAllHp
    dec a
    asl a
    xba
    lda #$00
    tax
@restoreHp:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hpMax),x
    sta a:.loword(actors+Actor::hp),x
    bra @continue
@restoreAllHp:
    rep #$20
    lda a:.loword(actors+Actor::hpMax)
    sta a:.loword(actors+Actor::hp)
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::hpMax)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::hp)
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::hpMax)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::hp)
    bra @continue
@mpBit:
    .a8
    and #$7F
    beq @restoreMp
    cmp #$04
    bcs @restoreAllMp
    dec a
    asl a
    xba
    lda #$00
    tax
@restoreMp:
    lda a:.loword(actors+Actor::mpMax),x
    sta a:.loword(actors+Actor::mp),x
    bra @continue
@restoreAllMp:
    lda a:.loword(actors+Actor::mpMax)
    sta a:.loword(actors+Actor::mp)
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::mpMax)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::mp)
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::mpMax)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::mp)
@continue:
    brl Event_Update
@statusBit:
    and #$3F
    beq @restoreStatus
    cmp #$04
    bcs @restoreAllStatus
    dec a
    asl a
    xba
    lda #$00
    tax
@restoreStatus:
    jsr Event_RunCombatUpdate
    brl Event_Update
@restoreAllStatus:
    ldx #$0000
    jsr Event_RunCombatUpdate
    ldx #$0200
    jsr Event_RunCombatUpdate
    ldx #$0400
    jsr Event_RunCombatUpdate
    brl Event_Update

; Runs Actor_RunCombatUpdate with A = $FF on actor X (Event_OpRestore's status restore). RTS.
Event_RunCombatUpdate:
    sep #$20
    .a8
    lda #$FF
    jsl Actor_RunCombatUpdate
    rts

; Opcode $30: sets the low nibble of eventFlags[operand] to the value byte that follows (ORed in after
; clearing the low nibble). Steps 3 bytes and ends the frame.
Event_OpSetFlag:
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:flagNibble
    ldx z:eventOperand
    lda a:.loword(eventFlags),x
    .a8
    and #$F0
    ora z:flagNibble
    sta a:.loword(eventFlags),x
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0003
    sta z:eventScriptPtr
    rts

; Opcode $31: starts an action on an actor (Event_StartActorAction, which sets scriptedActionPending for
; a later wait) and continues with the next opcode.
Event_OpStartAction:
    jsr Event_StartActorAction
    brl Event_Update

; Starts a scripted action on the actor named by the operand (0 eventTriggerActor, bit 7 eventOtherActor,
; else character n-1): Actor_StopMotion, actionKind = $40, animId = the byte after the operand,
; animKey = $FF, scriptedActionPending = 1. Steps 3 bytes. Out: X = actor, 8-bit A. RTS.
Event_StartActorAction:
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:actionAnimId
    rep #$30
    .a16
    .i16
    ldy z:eventScriptPtr
    iny
    iny
    iny
    sty z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    and #$00FF
    beq @haveActor
    ldx z:eventOtherActor
    bit #$0080
    bne @haveActor
    dec a
    asl a
    xba
    tax
@haveActor:
    jsr Actor_StopMotion
    .a8
    lda #$40
    sta a:.loword(actors+Actor::actionKind),x
    lda z:actionAnimId
    sta a:.loword(actors+Actor::animId),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    lda #$01
    sta a:.loword(actors+Actor::scriptedActionPending),x
    rts

; Opcode $32: walks an actor (operand 0 eventTriggerActor, negative eventOtherActor, else character n-1)
; by the byte that follows: bits 6-7 direction (0 up, $40 down, $80 right, $C0 left; sets facing), bits 0-5
; moveTimer at speed 2 (0: one frame, speed 0 = turn only). Clears actionKind, +$13, +$67; sets
; scriptedActionPending. Objects (slots 3+) also get animKey $FF and animId 1 (0 when turning, or when
; typeRecord+1 bits 5-6 say so; bit 6 also facing 0). Steps 3 bytes and continues.
Event_OpWalk:
    rep #$10
    .i16
    ldy #$0002
    lda [eventScriptPtr],y
    sta z:walkOperand
    ldy z:eventScriptPtr
    iny
    iny
    iny
    sty z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    beq @haveActor
    bpl @partyMember
    ldx z:eventOtherActor
    bra @haveActor
@partyMember:
    dec a
    asl a
    xba
    .a8
    lda #$00
    tax
@haveActor:
    stz a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+19),x
    lda #$FF
    sta z:walkSpeedMask
    lda z:walkOperand
    and #$3F
    bne @storeMoveTimer
    stz z:walkSpeedMask
    lda #$01
@storeMoveTimer:
    sta a:.loword(actors+Actor::moveTimer),x
    stz a:.loword(actors+103),x
    lda #$01
    sta a:.loword(actors+Actor::scriptedActionPending),x
    lda z:walkOperand
    and #$C0
    beq @walkUp
    cmp #$40
    beq @walkDown
    cmp #$80
    beq @walkRight
    lda #$82
    and z:walkSpeedMask
    sta a:.loword(actors+Actor::xSpeed),x
    lda #$00
    sta a:.loword(actors+Actor::ySpeed),x
    lda #$82
    sta a:.loword(actors+Actor::facing),x
    cpx #$0600
    bcc @continue
    bra @objectAnim
@walkRight:
    lda #$02
    and z:walkSpeedMask
    sta a:.loword(actors+Actor::xSpeed),x
    lda #$00
    sta a:.loword(actors+Actor::ySpeed),x
    lda #$02
    sta a:.loword(actors+Actor::facing),x
    cpx #$0600
    bcc @continue
    bra @objectAnim
@walkUp:
    lda #$00
    sta a:.loword(actors+Actor::xSpeed),x
    lda #$82
    and z:walkSpeedMask
    sta a:.loword(actors+Actor::ySpeed),x
    lda #$00
    sta a:.loword(actors+Actor::facing),x
    cpx #$0600
    bcc @continue
    bra @objectAnim
@walkDown:
    lda #$00
    sta a:.loword(actors+Actor::xSpeed),x
    lda #$02
    and z:walkSpeedMask
    sta a:.loword(actors+Actor::ySpeed),x
    lda #$01
    sta a:.loword(actors+Actor::facing),x
    cpx #$0600
    bcc @continue
@objectAnim:
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    lda a:.loword(actors+Actor::typeRecord+1),x
    and #$60
    beq @walkAnim
    and #$40
    beq @standAnim
    stz a:.loword(actors+Actor::facing),x
@standAnim:
    lda #$00
    bra @storeAnim
@walkAnim:
    lda #$01
    and z:walkSpeedMask
@storeAnim:
    sta a:.loword(actors+Actor::animId),x
@continue:
    brl Event_Update

; Opcode $33: sets the backdrop colour (bgPaletteShadow colour 0) to the word operand + next byte * $100.
; Steps 3 bytes and continues.
Event_OpSetBackdrop:
    rep #$10
    .i16
    ldy #$0002
    lda [eventScriptPtr],y
    xba
    ldy z:eventScriptPtr
    iny
    iny
    iny
    sty z:eventScriptPtr
    lda z:eventOperand
    rep #$20
    .a16
    sta a:bgPaletteShadow
    brl Event_Update

; Opcode $34: starts an action on an actor (Event_StartActorAction), then sets actionKind = $30 and clears
; scriptedActionPending so nothing waits for it; continues.
Event_OpStartActionNoWait:
    jsr Event_StartActorAction
    .a8
    lda #$30
    sta a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::scriptedActionPending),x
    brl Event_Update

; Opcode $35: steps 1 byte, redraws the HUD numbers (Hud_RedrawNumbers) and ends the frame.
Event_OpRedrawHud:
    rep #$20
    .a16
    inc z:eventScriptPtr
    jsr Hud_RedrawNumbers
    rts

; Opcodes $36/$37: add or subtract gold: Stub_Gold_AddOrSubtract with A (16-bit) = the 2 bytes after the
; opcode and X (8-bit) = the opcode. Steps 3 bytes and ends the frame.
Event_OpAddSubGold:
    rep #$20
    .a16
    .i8
    ldy #$01
    lda [eventScriptPtr],y
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    ldx z:eventOpcode
    jsl Stub_Gold_AddOrSubtract
    rts

; Opcode $38: runs the 2-byte opcode that follows only when eventTriggerActor is character operand (0-2);
; otherwise skips it (steps 4 instead of 2). Continues. A on entry is stored in opIfTriggerUnusedA, never read.
Event_OpIfTrigger:
    rep #$10
    .i16
    sta z:opIfTriggerUnusedA
    ldy z:eventScriptPtr
    iny
    iny
    lda z:eventTriggerActor+1
    lsr a
    cmp z:eventOperand
    beq @storePtr
    iny
    iny
@storePtr:
    sty z:eventScriptPtr
    brl Event_Update

; Opcode $39: writes the 4th byte into Actor field $100 + the 3rd byte of the actor named by the operand
; (0 eventTriggerActor, bit 7 eventOtherActor, else character n-1). Steps 4 bytes and ends the frame.
Event_OpSetActorByte:
    rep #$30
    .a16
    .i16
    ldy #$0002
    lda [eventScriptPtr],y
    sta z:actorByteOffset
    lda z:eventScriptPtr
    clc
    adc #$0004
    sta z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    and #$00FF
    beq @haveActor
    ldx z:eventOtherActor
    bit #$0080
    bne @haveActor
    dec a
    asl a
    xba
    tax
@haveActor:
    stx z:actorByteTarget
    lda z:actorByteOffset
    and #$00FF
    clc
    adc #$0100
    ora z:actorByteTarget
    tax
    sep #$20
    .a8
    lda z:actorByteValue
    sta a:.loword(actors),x
    rts

; Opcode $3A: sets animStep (word after the operand) of the trigger actor (operand 0) or character n-1.
; Steps 4 bytes and ends the frame.
Event_OpSetAnimStep:
    rep #$30
    .a16
    .i16
    ldy #$0002
    lda [eventScriptPtr],y
    sta z:newAnimStep
    lda z:eventScriptPtr
    clc
    adc #$0004
    sta z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    and #$00FF
    beq @haveActor
    dec a
    asl a
    xba
    tax
@haveActor:
    lda z:newAnimStep
    sta a:.loword(actors+Actor::animStep),x
    rts

; Opcode $3B: runs the 2-byte opcode that follows only when a controller test matches, else skips it.
; Operand high nibble n: test controllerCharMask byte n-1 (n = 0: byte 2; see the trap below); low nibble =
; character bits to test (3 means 4); 0 matches when the byte is 0, else when any tested bit is set.
; Trap: with n = 0, controllerCharMask byte 0 or 1 having bit 7 branches back to @storeTestMask and loops forever.
Event_OpIfController:
    lda z:eventOperand
    .a8
    and #$0F
    cmp #$03
    bne @storeTestMask
    lda #$04
@storeTestMask:
    sta z:testCharacterBits
    lda z:eventOperand
    lsr a
    lsr a
    lsr a
    lsr a
    bne @characterGiven
    lda z:controllerCharMask
    bmi @storeTestMask
    lda z:controllerCharMask+1
    bmi @storeTestMask
    lda z:controllerCharMask+2
    bra @storeCharMask
@characterGiven:
    dec a
    bne @notChar1
    lda z:controllerCharMask
    bra @storeCharMask
@notChar1:
    dec a
    bne @char2Mask
    lda z:controllerCharMask+1
    bra @storeCharMask
@char2Mask:
    lda z:controllerCharMask+2
@storeCharMask:
    sta z:controllerCharBits
    lda z:testCharacterBits
    beq @testNone
    and z:controllerCharBits
    bne @matched
    beq @notMatched
@testNone:
    lda z:controllerCharBits
    beq @matched
@notMatched:
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0004
    bra @storePtr
@matched:
    rep #$20
    lda z:eventScriptPtr
    clc
    adc #$0002
@storePtr:
    sta z:eventScriptPtr
    brl Event_Update

; Opcode $3C: runs the 2-byte opcode that follows only when the player count equals the operand, else skips
; it (steps 2 or 4). The count is the number of leading non-zero controllerCharMask bytes (0-3). Continues.
Event_OpIfPlayerCount:
    .i8
    ldx #$00
    lda z:controllerCharMask
    beq @haveCount
    inx
    lda z:controllerCharMask+1
    beq @haveCount
    inx
    lda z:controllerCharMask+2
    beq @haveCount
    inx
@haveCount:
    txa
    rep #$10
    .i16
    ldy z:eventScriptPtr
    iny
    iny
    cmp z:eventOperand
    beq @storePtr
    iny
    iny
@storePtr:
    sty z:eventScriptPtr
    brl Event_Update

; Opcode $3D: unused, rts without stepping (the VM stops on it).
Event_OpStall3D:
    rts

; Opcode $3E: unused, rts without stepping.
Event_OpStall3E:
    rts

; Opcode $3F: unused, rts without stepping.
Event_OpStall3F:
    rts

; Opcode $40: sends a sound command: soundCommand = operand, soundOperands = the next three bytes.
; Steps 5 bytes, Sound_Command, ends the frame.
Event_OpSound:
    lda z:eventOperand
    sta a:soundCommand
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta a:soundOperands
    rep #$20
    .a16
    ldy #$03
    lda [eventScriptPtr],y
    sta a:soundOperands+1
    lda z:eventScriptPtr
    clc
    adc #$0005
    sta z:eventScriptPtr
    jsl Sound_Command
    rts

; Opcode $41 v1 v2 ww: drawPieceId = v1, v2; pieceRowAddr = ww repacked ((hi & $7F) | (lo & $7F) << 7 |
; hi bit 7 << 14, hi/lo = the word's high/low byte), then Map_RefreshLayersFar with carry clear (draws that one
; piece and redraws the screen). Steps 5 bytes and ends the frame.
Event_OpDrawMapPiece:
    lda z:eventOperand
    sta z:drawPieceId
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:drawPieceId+1
    iny
    rep #$20
    .a16
    lda [eventScriptPtr],y
    sta z:eventPieceWord
    lda z:eventScriptPtr
    clc
    adc #$0005
    sta z:eventScriptPtr
    lda z:eventPieceWord
    sep #$20
    .a8
    xba
    asl a
    rep #$20
    .a16
    and #$7FFF
    bcc @storeWord
    ora #$8000
@storeWord:
    lsr a
    sta z:pieceRowAddr
    clc
    jsl Map_RefreshLayersFar
    rts

; Opcode $42: runs the 2-byte opcode that follows only when the whole byte eventFlags[operand] lies in
; min..max (next byte: high nibble min, low nibble max), else skips it (steps 3 or 5). Continues.
Event_OpIfFlagInRange:
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:flagRangeByte
    .a8
    and #$0F
    sta z:flagRangeMax
    lda z:flagRangeByte
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:flagRangeMin
    ldx z:eventOperand
    rep #$10
    .i16
    ldy z:eventScriptPtr
    iny
    iny
    iny
    lda a:.loword(eventFlags),x
    cmp z:flagRangeMin
    bcc @outOfRange
    cmp z:flagRangeMax
    beq @storePtr
    bcc @storePtr
@outOfRange:
    iny
    iny
@storePtr:
    sty z:eventScriptPtr
    brl Event_Update

; Opcode $43 v f: combines the low nibble of eventFlags[f] with v: bit 4 or bit 5 of v = OR, bit 6 = EOR,
; none = the flag value itself (the low nibble of v is the value); bit 7 stores the result back. A non-zero
; result steps 3 bytes and continues; a zero result returns without stepping, so the opcode is retried
; next frame (a wait until the result is non-zero). Falls into Event_CombineFlag.
Event_OpCombineFlag:
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:eventOpcode

; In: $04 = flag index, eventOperand = operation and value.
Event_CombineFlag:
    ldx z:eventOpcode
    lda a:.loword(eventFlags),x
    .a8
    and #$0F
    sta z:combinedFlagValue
    lda z:eventOperand
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bcs @opBit4Or
    lsr a
    bcs @opBit5Or
    lsr a
    bcc @testWrite
    lda z:eventOperand
    eor z:combinedFlagValue
    bra @storeResult
@opBit5Or:
    lda z:eventOperand
    ora z:combinedFlagValue
    bra @storeResult
@opBit4Or:
    lda z:eventOperand
    ora z:combinedFlagValue
@storeResult:
    and #$0F
    sta z:combinedFlagValue
@testWrite:
    lda z:eventOperand
    bpl @testResult
    lda a:.loword(eventFlags),x
    and #$F0
    ora z:combinedFlagValue
    sta a:.loword(eventFlags),x
@testResult:
    lda z:combinedFlagValue
    beq @done
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0003
    bra Event_StorePtrContinue
@done:
    rts

; No static reference (tier 2): steps eventScriptPtr over a 5-byte instruction and continues into
; Event_StorePtrContinue (which jump opcode's fall-through it was is not known).
Unused_Event_SkipFiveBytes:
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0005

; Stores A in eventScriptPtr and continues with the next opcode.
Event_StorePtrContinue:
    sta z:eventScriptPtr
    brl Event_Update

; Opcode $44: unused, rts without stepping (the VM stalls on it).
Event_OpStall44:
    rts

; Opcode $45: unused, rts without stepping.
Event_OpStall45:
    rts

; Opcode $46: unused, rts without stepping.
Event_OpStall46:
    rts

; Opcode $47: unused, rts without stepping.
Event_OpStall47:
    rts

; Opcode $48 v f g: as Event_OpCombineFlag on flag f, with the low nibble of v replaced by the low nibble of
; eventFlags[g]. Steps 1 byte and branches to Event_CombineFlag (3 more on success). Trap: on a zero result
; the 1-byte step is kept, so the retry next frame starts one byte into the instruction.
Event_OpCombineFlags:
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:eventOpcode
    iny
    lda [eventScriptPtr],y
    tax
    lda z:eventOperand
    .a8
    and #$F0
    sta z:eventOperand
    lda a:.loword(eventFlags),x
    and #$0F
    ora z:eventOperand
    sta z:eventOperand
    rep #$20
    .a16
    inc z:eventScriptPtr
    sep #$20
    .a8
    brl Event_CombineFlag

; Opcodes $49-$4E: run the 2-byte opcode that follows only when Actor field $100 + byte 2 of the actor named by
; the operand (0 eventTriggerActor, $80+ eventOtherActor, else character n-1) passes the test against byte 3:
; $49 >=, $4A <=, $4B AND non-zero, $4C OR non-zero, $4D not equal, $4E equal (unsigned). Steps 4 when true,
; 6 when false; continues.
Event_OpIfActorByte:
    .i8
    ldy #$02
    rep #$20
    .a16
    lda [eventScriptPtr],y
    sta z:ifFieldOffset
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda z:eventOperand
    and #$00FF
    beq @haveActor
    ldx z:eventOtherActor
    cmp #$0080
    bcs @haveActor
    dec a
    asl a
    xba
    tax
@haveActor:
    txa
    ora #$0100
    sep #$20
    .a8
    lda z:ifFieldOffset
    tax
    lda a:.loword(actors),x
    sta z:ifFieldValue
    lda z:eventOpcode
    and #$07
    dec a
    beq @opGreaterEqual
    dec a
    beq @opLessEqual
    dec a
    beq @opAnd
    dec a
    beq @opOr
    dec a
    beq @opNotEqual
    lda z:ifFieldValue
    cmp z:ifCompareValue
    beq @conditionTrue
    bra @conditionFalse
@opNotEqual:
    lda z:ifFieldValue
    eor z:ifCompareValue
    bne @conditionTrue
    beq @conditionFalse
@opGreaterEqual:
    lda z:ifFieldValue
    cmp z:ifCompareValue
    bcs @conditionTrue
    bcc @conditionFalse
@opLessEqual:
    lda z:ifFieldValue
    cmp z:ifCompareValue
    beq @conditionTrue
    bcs @conditionFalse
    bcc @conditionTrue
@opAnd:
    lda z:ifFieldValue
    and z:ifCompareValue
    bne @conditionTrue
    beq @conditionFalse
@opOr:
    lda z:ifFieldValue
    ora z:ifCompareValue
    bne @conditionTrue
@conditionFalse:
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0006
    sta z:eventScriptPtr
    bra @storePtr
@conditionTrue:
    rep #$20
    lda z:eventScriptPtr
    clc
    adc #$0004
@storePtr:
    sta z:eventScriptPtr
    brl Event_Update

; Opcode $4F: unused, rts without stepping.
Event_OpStall4F:
    rts

; Opcodes $50 and up: text. Points textStreamPtr at the script, sets dialogueBgMode from mapHeaderFlags
; bits 7-6, sets textBusy and waits until the dialogue engine is done (EVENT_WAIT_TEXT). Ends the frame.
Event_OpText:
    lda z:eventScriptPtr
    sta a:textStreamPtr
    lda z:eventScriptPtr+1
    sta a:textStreamPtr+1
    lda z:eventScriptPtr+2
    sta a:textStreamPtr+2
    lda z:mapHeaderFlags
    asl a
    rol a
    rol a
    .a8
    and #$03
    sta a:dialogueBgMode
    lda #$01
    sta z:textBusy
    lda #EVENT_WAIT_TEXT
    sta z:eventState
    rts

; From Map_Load: clears screenEffects bit 4 (colour-math timer) and runs Field_CopyDialogueWindowHdma
; with DB = $7E. Entered with jsl, returns with rtl.
Field_InitDialogueWindowHdma:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda #$10
    trb z:screenEffects
    jsr Field_CopyDialogueWindowHdma
    plb
    rtl

; Copies bgPaletteShadow colours 1-7 to bgPaletteCopy, then the HDMA tables Field_DialogueWindowHdma
; to 7E:05D0 (mvn, 40 bytes; the copy runs 7 bytes past the tables into the code after them), the
; tables Field_NmiDialogueWindow uses for the open dialogue window. Needs DB = $7E; mvn leaves DB = $7E. RTS.
Field_CopyDialogueWindowHdma:
    rep #$20
    .a16
    lda a:bgPaletteShadow+2
    sta a:.loword(bgPaletteCopy+2)
    lda a:bgPaletteShadow+4
    sta a:.loword(bgPaletteCopy+4)
    lda a:bgPaletteShadow+6
    sta a:.loword(bgPaletteCopy+6)
    lda a:bgPaletteShadow+8
    sta a:.loword(bgPaletteCopy+8)
    lda a:bgPaletteShadow+10
    sta a:.loword(bgPaletteCopy+10)
    lda a:bgPaletteShadow+12
    sta a:.loword(bgPaletteCopy+12)
    lda a:bgPaletteShadow+14
    sta a:.loword(bgPaletteCopy+14)
    phb
    rep #$30
    .i16
    ldx #.loword(Field_DialogueWindowHdma)
    ldy #$05D0
    lda #$0027
    mvn Field_DialogueWindowHdma,$7E0000
    plb
    rts

; Wait $80: until the party has gathered.
Event_WaitGather:
    lda z:eventGatherPending
    beq @gathered
    rts
@gathered:
    .a8
    lda #$01
    sta z:eventState
    brl Event_Update

; Wait $81: until the text is printed; the script continues after it.
Event_WaitText:
    lda z:textBusy
    beq @textDone
    rts
@textDone:
    lda a:textStreamPtr
    sta z:eventScriptPtr
    lda a:textStreamPtr+1
    sta z:eventScriptPtr+1
    lda a:textStreamPtr+2
    sta z:eventScriptPtr+2
    .a8
    lda #$01
    sta z:eventState
    brl Event_Update

; Wait $82: until eventWaitTimer runs out.
Event_WaitTimer:
    dec z:eventWaitTimer
    beq @expired
    rts
@expired:
    .a8
    lda #$01
    sta z:eventState
    brl Event_Update

; Wait $83: until a button (new-button bits $FC) is pressed on eventTriggerActor's controller (controller 0
; when it has none); then clears that controller's controllerNewButtons and continues.
Event_WaitButton:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::controllerMask),x
    beq @haveController
    dec a
    .a8
    cmp #$03
    bne @haveController
    lda #$02
@haveController:
    sep #$10
    .i8
    tax
    lda #$FC
    bit z:controllerNewButtons,x
    bne @pressed
    rts
@pressed:
    lda #$00
    sta z:controllerNewButtons,x
    lda #$01
    sta z:eventState
    brl Event_Update

; Wait $84: continues at once.
Event_WaitNone:
    .a8
    lda #$01
    sta z:eventState
    brl Event_Update

; Wait $85: until no live actor has scriptedActionPending: slots 11..0, or 5..0 with mapEntityMode bit 7
; (2..0 when objectSetupMode bit 7 too). Then eventState = RUNNING and continues.
Event_WaitMovesDone:
    rep #$10
    .i16
    ldx #$1600
    bit z:mapEntityMode
    bpl @nextActor
    ldx #$0A00
    bit z:objectSetupMode
    bpl @nextActor
    ldx #$0400
@nextActor:
    lda a:.loword(actors+Actor::slotState),x
    beq @actorDone
    bmi @actorDone
    lda a:.loword(actors+Actor::scriptedActionPending),x
    beq @actorDone
    rts
@actorDone:
    rep #$20
    .a16
    txa
    sec
    sbc #$0200
    tax
    sep #$20
    .a8
    bpl @nextActor
    lda #$01
    sta z:eventState
    brl Event_Update

; Wait $86: until the screen request (screenEffects bit 3, camera recentre) is served; then continues.
Event_WaitScreenRequest:
    lda z:screenEffects
    .a8
    bit #$08
    beq @served
    rts
@served:
    lda #$01
    sta z:eventState
    brl Event_Update

; Waits $87-$8F: not used; continue at once.
Event_WaitNoneUnused:
    .a8
    lda #$01
    sta z:eventState
    brl Event_Update

; Clears the action state of actor X (the character that triggered the script): chargeGauge,
; animStepActive, actionKind, +$1D, animId, +$13, +$63 (animKey = $FF), and resets its hudCharacters
; record (character * 16): bytes 0-4 cleared, bytes 6/7 = $17/$28. In: X = character actor (slot 0-2). RTS.
Event_ResetActorState:
    rep #$20
    .a16
    txa
    xba
    asl a
    asl a
    asl a
    tay
    lda #$0000
    sta a:hudCharacters,y
    sta a:hudCharacters+2,y
    sta a:hudCharacters+3,y
    sta a:.loword(actors+Actor::chargeGauge),x
    lda #$2817
    sta a:hudCharacters+6,y
    sep #$20
    .a8
    lda #$00
    sta a:.loword(actors+Actor::animStepActive),x
    sta a:.loword(actors+Actor::actionKind),x
    sta a:.loword(actors+29),x
    sta a:.loword(actors+Actor::animId),x
    sta a:.loword(actors+19),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    stz a:.loword(actors+99),x
    rts

; Two HDMA tables, copied to 7E:05D0 by Field_CopyDialogueWindowHdma (the 40-byte copy takes 7 bytes
; of the code after them). Field_NmiDialogueWindow points channel 1 (indirect, two writes to CGDATA)
; at 7E:05D0 and channel 0 (CGADD) at 7E:05DB while the dialogue window is open: the first table
; reads $0620, $0620, then 15 lines from bgPaletteCopy+2; the second writes CGADD $10, $10, then 1-15.
Field_DialogueWindowHdma:
    .byte $7F, $20, $06, $20, $20, $06, $8F, $02, $DE, $00, $00
    .byte $7F, $10, $20, $10, $8F, $01, $02, $03, $04, $05, $06
    .byte $07, $08, $09, $0A, $0B, $0C, $0D, $0E, $0F, $00, $00

; After a shop menu opened by a script: Oam_ClearFar, then Palette_RestoreSprites. RTS.
Event_EndShopMenu:
    jsl Oam_ClearFar
    jsl Palette_RestoreSprites
    rts

; Before a shop menu opened by a script: Oam_RedrawObjectsForMenuFar, then Oam_RemapSpritePalettes.
; X and Y preserved; returns with 16-bit A and index. RTS.
Event_BeginShopMenu:
    phy
    phx
    jsl Oam_RedrawObjectsForMenuFar
    rep #$30
    .a16
    .i16
    jsr Oam_RemapSpritePalettes
    rep #$30
    plx
    ply
    rts

; Loads the graphics of the current map: animated tiles, BG palettes, BG3, object
; tiles, then the tile graphics list. In: mapHeaderArg / mapHeaderByte1 = map header bytes 0 / 1. RTL.
Map_LoadTileGraphics:
    jsr TileGfx_LoadAnimatedTiles
    jsr Map_LoadBgPalettes
    jsr Map_InitBg3
    jsr Obj_LoadMirroredTiles
    jsr TileGfx_LoadList
    rtl
