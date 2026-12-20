; engine/engine_c1e40e.s
; C1:E40E-C1:F413  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export AttackAnim_Choose, Hud_DrawIconSpritesFar, Hud_LoadIconTilesSyncedFar, Hud_LoadIconTiles
.export Event_TriggerFarResetDP, Event_TriggerFar, Event_UpdateFar, sub_C1F29C, Map_LoadTileGraphics

; Chooses the animation of an attack: AttackAnim_GetTargetRange gives the target and a
; distance band (0-3); index = band * 144 + attackLevel * 16 + status kind (bit 0 / 1 / 4 of the
; target's status -> 1 / 2 / 3) * 4 + target combatFlags bit 1 + frameCounter bit 0. Characters:
; AttackAnim_CharChoice then AttackAnim_ByWeaponType (weapon type at +$68 * 40); monsters:
; AttackAnim_MonsterChoice (+$10 while weaponType bit 7) then AttackAnim_ByMonsterType (typeId * 32).
; In: X = attacker, carry as for AttackAnim_GetTargetRange. Out: A = animId; the target actor
; is stored in the attacker's +$5E. Sets DB = $7E for the call. RTL. (format: animation-scripts.md)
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
    sta z:ram_7E0000
    stz z:ram_7E0001
    lda a:.loword(actors+Actor::slotState),y
    beq @loc_C1E45C
    bmi @loc_C1E45C
    lda a:.loword(actors+Actor::status),y
    bit #$01
    beq @loc_C1E43F
    lda #$01
    bra @loc_C1E44D
@loc_C1E43F:
    bit #$02
    beq @loc_C1E447
    lda #$02
    bra @loc_C1E44D
@loc_C1E447:
    bit #$10
    beq @loc_C1E453
    lda #$03
@loc_C1E44D:
    asl a
    asl a
    ora z:ram_7E0000
    sta z:ram_7E0000
@loc_C1E453:
    lda a:.loword(actors+Actor::combatFlags),y
    and #$02
    ora z:ram_7E0000
    sta z:ram_7E0000
@loc_C1E45C:
    lda z:frameCounter
    and #$01
    ora z:ram_7E0000
    sta z:ram_7E0000
    rep #$20
    .a16
    tya
    sta a:.loword(actors+Actor::animReturnPos),x
    lda f:RDMPYL
    clc
    adc z:ram_7E0000
    txy
    tax
    sep #$20
    .a8
    .i16
    cpy #$0600
    bcc @loc_C1E4A7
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
    bcc @loc_C1E49A
    clc
    adc #$0010
@loc_C1E49A:
    adc f:RDMPYL
    tax
    sep #$20
    .a8
    lda f:AttackAnim_ByMonsterType,x
    bra @loc_C1E4C9
@loc_C1E4A7:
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
@loc_C1E4C9:
    tyx
    plb
    rtl

; Finds the target of an attack and its distance band. Carry set: the target is the slot in
; aiTargetA (high nibble). Carry clear: the nearest of the three opposing slots that is present
; (objects 3-5 for a character, characters 0-2 for a monster; slots skipped in objectSetupMode).
; Distance = the larger of the two per-character distance bytes (+$50/+$53/+$56 of the object).
; Out: Y = target actor offset, A = distance / 16, capped at 3.
AttackAnim_GetTargetRange:
    bcc @loc_C1E51B
    lda a:.loword(actors+Actor::aiTargetA),x
    rep #$20
    .a16
    xba
    and #$0F00
    asl a
    tay
    .i16
    cpx #$0600
    bcs @loc_C1E4F7
    cpx #$0000
    bne @loc_C1E4E8
    lda a:.loword(actors+80),y
    bra @loc_C1E50E
@loc_C1E4E8:
    cpx #$0200
    bne @loc_C1E4F2
    lda a:.loword(actors+83),y
    bra @loc_C1E50E
@loc_C1E4F2:
    lda a:.loword(actors+86),y
    bra @loc_C1E50E
@loc_C1E4F7:
    cpy #$0000
    bne @loc_C1E501
    lda a:.loword(actors+80),x
    bra @loc_C1E50E
@loc_C1E501:
    cpy #$0200
    bne @loc_C1E50B
    lda a:.loword(actors+83),x
    bra @loc_C1E50E
@loc_C1E50B:
    lda a:.loword(actors+86),x
@loc_C1E50E:
    sep #$20
    .a8
    sta z:targetDistances
    xba
    cmp z:targetDistances
    bcs @loc_C1E518
    xba
@loc_C1E518:
    brl @loc_C1E612
@loc_C1E51B:
    cpx #$0600
    bcc @loc_C1E523
    brl @loc_C1E5A5
@loc_C1E523:
    ldy #$0050
    cpx #$0000
    beq @loc_C1E536
    ldy #$0053
    cpx #$0200
    beq @loc_C1E536
    ldy #$0056
@loc_C1E536:
    lda #$FD
    sta z:targetDistances
    lda a:.loword(actors+$600+Actor::slotState)
    beq @loc_C1E54E
    bmi @loc_C1E54E
    lda a:.loword(actors+$600),y
    cmp a:.loword(actors+$601),y
    bcs @loc_C1E54C
    lda a:.loword(actors+$601),y
@loc_C1E54C:
    sta z:targetDistances
@loc_C1E54E:
    lda #$FE
    sta z:targetDistances+1
    bit z:objectSetupMode
    bmi @loc_C1E56A
    lda a:.loword(actors+$800+Actor::slotState)
    beq @loc_C1E56A
    bmi @loc_C1E56A
    lda a:.loword(actors+$800),y
    cmp a:.loword(actors+$801),y
    bcs @loc_C1E568
    lda a:.loword(actors+$801),y
@loc_C1E568:
    sta z:targetDistances+1
@loc_C1E56A:
    lda #$FF
    sta z:targetDistances+2
    bit z:objectSetupMode
    bmi @loc_C1E586
    lda a:.loword(actors+$A00+Actor::slotState)
    beq @loc_C1E586
    bmi @loc_C1E586
    lda a:.loword(actors+$A00),y
    cmp a:.loword(actors+$A01),y
    bcs @loc_C1E584
    lda a:.loword(actors+$A01),y
@loc_C1E584:
    sta z:targetDistances+2
@loc_C1E586:
    lda z:targetDistances
    cmp z:targetDistances+1
    bcc @loc_C1E597
    lda z:targetDistances+1
    cmp z:targetDistances+2
    bcs @loc_C1E59B
    ldy #$0800
    bra @loc_C1E612
@loc_C1E597:
    cmp z:targetDistances+2
    bcc @loc_C1E5A0
@loc_C1E59B:
    ldy #$0A00
    bra @loc_C1E612
@loc_C1E5A0:
    ldy #$0600
    bra @loc_C1E612
@loc_C1E5A5:
    lda #$FD
    sta z:targetDistances
    lda a:.loword(actors+Actor::slotState)
    beq @loc_C1E5BD
    bmi @loc_C1E5BD
    lda a:.loword(actors+80),x
    cmp a:.loword(actors+81),x
    bcs @loc_C1E5BB
    lda a:.loword(actors+81),x
@loc_C1E5BB:
    sta z:targetDistances
@loc_C1E5BD:
    lda #$FE
    sta z:targetDistances+1
    bit z:objectSetupMode
    bmi @loc_C1E5D9
    lda a:.loword(actors+$200+Actor::slotState)
    beq @loc_C1E5D9
    bmi @loc_C1E5D9
    lda a:.loword(actors+595),x
    cmp a:.loword(actors+596),x
    bcs @loc_C1E5D7
    lda a:.loword(actors+596),x
@loc_C1E5D7:
    sta z:targetDistances+1
@loc_C1E5D9:
    lda #$FF
    sta z:targetDistances+2
    bit z:objectSetupMode
    bmi @loc_C1E5F5
    lda a:.loword(actors+$400+Actor::slotState)
    beq @loc_C1E5F5
    bmi @loc_C1E5F5
    lda a:.loword(actors+1110),x
    cmp a:.loword(actors+1111),x
    bcs @loc_C1E5F3
    lda a:.loword(actors+1111),x
@loc_C1E5F3:
    sta z:targetDistances+2
@loc_C1E5F5:
    lda z:targetDistances
    cmp z:targetDistances+1
    bcc @loc_C1E606
    lda z:targetDistances+1
    cmp z:targetDistances+2
    bcs @loc_C1E60A
    ldy #$0200
    bra @loc_C1E612
@loc_C1E606:
    cmp z:targetDistances+2
    bcc @loc_C1E60F
@loc_C1E60A:
    ldy #$0400
    bra @loc_C1E612
@loc_C1E60F:
    ldy #$0000
@loc_C1E612:
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$04
    bcc @loc_C1E61C
    lda #$03
@loc_C1E61C:
    rts

; Far entry of Hud_DrawIconSprites.
Hud_DrawIconSpritesFar:
    jsr Hud_DrawIconSprites
    rtl

; Adds the HUD icon sprites of the three characters to oamBuffer.
Hud_DrawIconSprites:
    sep #$20
    .a8
    lda f:eventFlags
    bne @loc_C1E62A
    rts
@loc_C1E62A:
    rep #$10
    .i16
    lda z:bg3SceneState
    beq @loc_C1E631
@loc_C1E630:
    rts
@loc_C1E631:
    lda z:mapChangeFlags
    cmp #$03
    beq @loc_C1E630
    lda a:hudCharacters+5
    beq @loc_C1E647
    xba
    ldy #$01E8
    lda f:actors+147
    jsr Hud_AddIconSprite
@loc_C1E647:
    lda a:hudCharacters+21
    beq @loc_C1E657
    xba
    ldy #$01EA
    lda f:actors+659
    jsr Hud_AddIconSprite
@loc_C1E657:
    lda a:hudCharacters+37
    beq @loc_C1E667
    xba
    ldy #$01EC
    lda f:actors+1171
    jsr Hud_AddIconSprite
@loc_C1E667:
    rts

; Adds one 16x16 HUD icon sprite at oamIndex (y = $C7, tiles $1E8/$1EA/$1EC,
; palette from the type record), sets its high-table bits.
Hud_AddIconSprite:
    xba
    .a8
    and #$1F
    dec a
    dec a
    asl a
    asl a
    asl a
    sta z:ram_7E0002
    lda #$C7
    sta z:ram_7E0003
    rep #$20
    .a16
    and #$0E00
    ora #$3000
    sta z:ram_7E0000
    tya
    ldy z:oamIndex
    ora z:ram_7E0000
    sta a:oamBuffer+2,y
    lda z:ram_7E0002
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
    bcc @loc_C1E6A1
    inc z:oamHighIndex
    lda #$01
@loc_C1E6A1:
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

; Hud_LoadIconTiles between two NMIs.
Hud_LoadIconTilesSynced:
    sep #$20
    .a8
    lda #$02
    sta z:nmiRequest
@loc_C1E6B2:
    bit z:nmiRequest
    bne @loc_C1E6B2

; Loads the HUD icon tiles of the three characters to VRAM $7E80.
Hud_LoadIconTiles:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$80
    sta a:VMAIN
    ldy #$7E80
    sty z:ram_7E0000
    lda f:actors+Actor::typeId
    jsr Hud_LoadIconForType
    lda f:actors+1*.sizeof(Actor)+Actor::typeId
    jsr Hud_LoadIconForType
    lda f:actors+2*.sizeof(Actor)+Actor::typeId
    jsr Hud_LoadIconForType
    rts

; Loads the icon of one type (D2:C600 + type * size). In: X = actor.
Hud_LoadIconForType:
    .a8
    cmp #$EC
    bcs @loc_C1E6E2
    and #$03
    bra @loc_C1E6E5
@loc_C1E6E2:
    sec
    sbc #$E9
@loc_C1E6E5:
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    tax
    lda z:ram_7E0000
    sta a:VMADDL
    lda f:Hud_IconTiles,x
    jsr Hud_DmaTile
    lda f:Hud_IconTiles+2,x
    jsr Hud_DmaTile
    lda z:ram_7E0000
    clc
    adc #$0100
    sta a:VMADDL
    lda f:Hud_IconTiles+4,x
    jsr Hud_DmaTile
    lda f:Hud_IconTiles+6,x
    jsr Hud_DmaTile
    lda z:ram_7E0000
    clc
    adc #$0020
    sta z:ram_7E0000
    sep #$20
    .a8
    rts

; Queues a DMA of one tile to VRAM.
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

; Far entry of Event_Trigger: sets DB = $7E. In: A = script id.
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

; Starts event script A unless one is already running (state other than idle
; or in-call). Ids below EVENT_ID_DOOR are scripts in banks $C9/$CA; $0800-$0BFF
; take a door (C8:3000); $0C00-$0CFF and $0D00-$0D7F use records at C6:7A80/C6:7C80.
; In: A (16 bit) = id. Sets eventScriptPtr and eventState = RUNNING.
Event_Trigger:
    rep #$30
    .a16
    .i16
    phx
    cmp #EVENT_ID_DOOR
    bcs @loc_C1E7C9
    sta z:ram_7E0000
    lda z:eventState
    and #$00FF
    beq @loc_C1E794
    cmp #$00FF
    beq @loc_C1E794
    brl @loc_C1E881
@loc_C1E794:
    lda z:ram_7E0000
    cmp #EVENT_ID_SECOND_BANK
    php
    and #$03FF
    asl a
    tax
    plp
    bcs @loc_C1E7AE
    lda f:EventScripts_Low,x
    sta z:eventScriptPtr
    sep #$20
    .a8
    lda #$C9
    bra @loc_C1E7B8
@loc_C1E7AE:
    lda f:EventScripts_High,x
    sta z:eventScriptPtr
    sep #$20
    lda #$CA
@loc_C1E7B8:
    sta z:eventScriptPtr+2
    lda z:eventState
    cmp #EVENT_STATE_RUNNING
    lda #EVENT_STATE_RUNNING
    sta z:eventState
    bcc @loc_C1E7C6
    plx
    rts
@loc_C1E7C6:
    brl @loc_C1E88D
@loc_C1E7C9:
    .a16
    cmp #$0C00
    bcs @loc_C1E803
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
    brl @loc_C1E881
@loc_C1E803:
    .a16
    cmp #$0D00
    bcs @loc_C1E83A
    bit z:flightSpin
    bmi @loc_C1E837
    and #$00FF
    asl a
    tax
    lda f:Map_SpotsC00,x
    sta z:ram_7E0000
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:flightX
    lda z:ram_7E0001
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
@loc_C1E837:
    brl @loc_C1E881
@loc_C1E83A:
    .a16
    cmp #$0D80
    bcs @loc_C1E871
    bit z:flightSpin
    bmi @loc_C1E86E
    and #$007F
    asl a
    asl a
    tax
    lda f:Map_SpotsD00,x
    sta z:ram_7E0000
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:flightX
    lda z:ram_7E0001
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:flightY
    lda f:Map_SpotsD00+2,x
    sta a:ram_7E0110
    jsl Field_RequestWorldMapLanding
@loc_C1E86E:
    brl @loc_C1E881
@loc_C1E871:
    cmp #$0E00
    bcs @loc_C1E879
    brl @loc_C1E881
@loc_C1E879:
    cmp #$0F00
    bcs @loc_C1E881
    brl @loc_C1E881
@loc_C1E881:
    rep #$10
    sep #$20
    .a8
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    stz z:controllerNewButtons+2
    plx
    rts
@loc_C1E88D:
    rep #$10
    sep #$20
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    stz z:controllerNewButtons+2
    ldx z:eventTriggerActor
    ldy #$0000
    lda a:.loword(actors+Actor::controllerMask),x
    and #$07
    beq @loc_C1E8B3
    lsr a
    beq @loc_C1E8AB
    iny
    lsr a
    beq @loc_C1E8AB
    iny
@loc_C1E8AB:
    lda a:controllerCharMask,y
    ora #$80
    sta a:controllerCharMask,y
@loc_C1E8B3:
    lda z:mapChangeState
    bne @loc_C1E8C2
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
@loc_C1E8C2:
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

; Runs the event VM for one frame: a wait state's handler while eventState
; has bit 7 set, otherwise the handler of the next opcode (all opcodes $50
; and up are text). Handlers run with A/X/Y 8 bit and jump back here to
; continue, or rts to end the frame. Skipped during map changes.
Event_Update:
    sep #$30
    .a8
    .i8
    lda z:screenEffects
    and #$01
    ora z:mapChangeState
    ora z:bg3SceneState
    beq @loc_C1E8E0
@done:
    rts
@loc_C1E8E0:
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

; Opcode $00: ends the script and releases the party (clears eventState,
; partyScriptControl, eventGatherPending, eventOtherActor, bit 7 of
; controllerCharMask).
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

; Opcode $02: returns from a script call (eventReturnPtr).
Event_OpReturn:
    lda z:eventReturnPtr
    sta z:eventScriptPtr
    lda z:eventReturnPtr+1
    sta z:eventScriptPtr+1
    lda z:eventReturnPtr+2
    sta z:eventScriptPtr+2
    brl Event_Update

; Opcode $03: walks the other two characters to the leader and waits.
Event_OpGatherParty:
    .a8
    lda #EVENT_WAIT_GATHER
    sta z:eventGatherPending
    sta z:eventState
    rep #$10
    .i16
    ldx #$0000
    cpx z:eventTriggerActor
    beq @loc_C1EA0D
    jsr Actor_StopMotion
@loc_C1EA0D:
    ldx #$0200
    cpx z:eventTriggerActor
    beq @loc_C1EA17
    jsr Actor_StopMotion
@loc_C1EA17:
    ldx #$0400
    cpx z:eventTriggerActor
    beq @loc_C1EA21
    jsr Actor_StopMotion
@loc_C1EA21:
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

; Opcode $06: takes control of the party (partyScriptControl bit 7) once it
; stands still (C2:B053).
Event_OpHoldParty:
    .a8
    lda #$80
    tsb z:partyScriptControl
    jsl Party_StopIfIdle
    bcc Event_YieldNext
    rts

; Opcode $07: gives the party back to the player.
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

; Opcode $09: refreshes the objects of the map (Event_RefreshObject each).
Event_OpRefreshObjects:
    rep #$10
    .i16
    ldx #$1600
    bit z:mapEntityMode
    bpl @loc_C1EA6E
    ldx #$0A00
@loc_C1EA6E:
    stx z:ram_7E0010
    jsr Event_RefreshObject
    rep #$20
    .a16
    lda z:ram_7E0010
    sec
    sbc #$0200
    tax
    cmp #$0600
    bcs @loc_C1EA6E
    inc z:eventScriptPtr
    rts

; Re-evaluates one object's flag condition (C2:C757); removes it (C0:E00C)
; when the condition fails. In: X = object.
Event_RefreshObject:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @loc_C1EA94
    ldy a:.loword(actors+Actor::entityOffset),x
    jsl Object_CheckFlagCondition
    bcs @loc_C1EA98
@loc_C1EA94:
    jsl Object_Remove
@loc_C1EA98:
    rts

; Opcode $0A: Map_RefreshLayersFar with carry set (rebuilds every frame of the map and the trigger
; tiles, then redraws the screen); ends the frame.
Event_OpRebuildMap:
    rep #$20
    .a16
    inc z:eventScriptPtr
    sec
    jsl Map_RefreshLayersFar
    rts

; Opcode $0B: stores lastDoor in returnDoor.
Event_OpSaveMap:
    rep #$20
    .a16
    lda a:lastDoor
    sta a:returnDoor
    bra Event_AdvanceYield

; Opcode $0C: clears returnDoor.
Event_OpClearSavedMap:
    rep #$20
    .a16
    stz a:returnDoor
    bra Event_AdvanceYield

; Opcode $0D: changes map to returnDoor.
Event_OpWarpSavedMap:
    rep #$20
    .a16
    inc z:eventScriptPtr
    lda a:returnDoor
    ora #$0800
    brl Event_Trigger

; Opcode $0E: opens the sell menu (C0:004B).
Event_OpShopSell:
    rep #$30
    .a16
    .i16
    inc z:eventScriptPtr
    ldx z:eventOtherActor
    jsr Event_BeginShopMenu
    lda z:ram_7E0099
    and #$00FF
    jsl Stub_Shop_OpenSell
    brl Event_EndShopMenu

; Opcode $0F: opens the forge menu (C0:004E).
Event_OpShopForge:
    rep #$30
    .a16
    .i16
    inc z:eventScriptPtr
    ldx z:eventOtherActor
    jsr Event_BeginShopMenu
    lda z:ram_7E0099
    and #$00FF
    jsl Stub_Shop_OpenForge
    brl Event_EndShopMenu

; Steps over the opcode and ends the frame.
Event_AdvanceYield:
    rep #$20
    .a16
    inc z:eventScriptPtr
    rts

; Opcodes $10-$17: jump to the script id in the low 3 bits and the operand.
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
    bne @loc_C1EB04
    rts
@loc_C1EB04:
    brl Event_Update

; Opcodes $18-$1B: change map (id $0800 + low bits and operand).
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

; Opcode $1C: triggers id $0C00 + operand (Event_Trigger: spot record at C6:7A80, Mode 7 scene
; request), then ends the script (Event_OpEnd).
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

; Opcode $1D: copies operand bit 6 to bit 0 of $E3 (flightMode; high nibble kept, bits 1-3 cleared)
; and triggers id $0D00 + (operand & $3F) (Event_Trigger: spot record at C6:7C80 gives flightX/Y,
; then Field_RequestWorldMapLanding: the party flies off to the world map).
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
    bvc @loc_C1EB41
    ora #$01
@loc_C1EB41:
    sta z:flightMode
    rep #$20
    .a16
    lda z:eventOperand
    and #$003F
    ora #$0D00
    brl Event_Trigger

; Opcode $1E: gives an item (operand) to the party.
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

; Opcode $1F: system sub-commands selected by the operand.
Event_OpSystem:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    sep #$20
    .a8
    lda z:eventOperand
    cmp #$03
    bcs @loc_C1EB7C
    tax
    lda #$00
    jsl Stub_Menu_RunScreen
    jsr Screen_RestoreAfterMenu
    rts
@loc_C1EB7C:
    cmp #$05
    bcs @loc_C1EBAF
    cmp #$03
    bne @loc_C1EB96
    rep #$20
    .a16
    lda #$0D80
    sta z:flightX
    lda #$0D80
    sta z:flightY
    sep #$20
    .a8
    lda #$02
    bra @loc_C1EBA6
@loc_C1EB96:
    rep #$20
    .a16
    lda #$0D80
    sta z:flightX
    lda #$0D80
    sta z:flightY
    sep #$20
    .a8
    lda #$84
@loc_C1EBA6:
    sta z:flightMode
    jsl Field_RequestWorldMapLanding
    brl Event_OpEnd
@loc_C1EBAF:
    bne @loc_C1EBB2
    rts
@loc_C1EBB2:
    cmp #$06
    bne @loc_C1EBC3
    rep #$20
    .a16
    lda a:lastDoor
    jsl Stub_Menu_RunSaveScreen
    jsr Screen_RestoreAfterMenu
    rts
@loc_C1EBC3:
    .a8
    cmp #$07
    bne @loc_C1EBCB
    jml Reset_Entry
@loc_C1EBCB:
    cmp #$0C
    bcs @loc_C1EBD4
    jsl Stub_Party_ReequipWeapons
    rts
@loc_C1EBD4:
    bne @loc_C1EBE1
    rep #$30
    .a16
    .i16
    lda z:eventTriggerActor
    ldx z:eventOtherActor
    jsl Stub_Treasure_Open
    rts
@loc_C1EBE1:
    .a8
    cmp #$10
    bne @loc_C1EBEE
    rep #$30
    .a16
    lda z:eventTriggerActor
    jsl Stub_Party_SaveTriggerPosition
    rts
@loc_C1EBEE:
    jml Stub_Boot_ReloadProgram

; Opcodes $20-$27: call a script and come back (one level; eventReturnPtr).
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
    bne @loc_C1EC17
    rts
@loc_C1EC17:
    brl Event_Update

; Opcode $28: operand 0 waits for a button, otherwise waits that many frames.
Event_OpWait:
    lda z:eventOperand
    bne @loc_C1EC39
    .a8
    lda #EVENT_WAIT_BUTTON
    sta z:eventState
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::controllerMask),x
    dec a
    cmp #$03
    bne @loc_C1EC30
    lda #$02
@loc_C1EC30:
    sep #$20
    tax
    lda #$00
    sta z:controllerNewButtons,x
    bra @loc_C1EC3F
@loc_C1EC39:
    sta z:eventWaitTimer
    lda #EVENT_WAIT_TIMER
    sta z:eventState
@loc_C1EC3F:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    rts

; Opcode $29: increments the 4-bit value of event flag n (stops at 15).
Event_OpIncFlag:
    ldx z:eventOperand
    beq @loc_C1EC58
    lda a:.loword(eventFlags),x
@loc_C1EC4D:
    inc a
    .a8
    and #$0F
    bne @loc_C1EC54
    lda #$0F
@loc_C1EC54:
    sta z:ram_7E0000
    bra Event_StoreFlagNibble
@loc_C1EC58:
    lda a:.loword(eventFlags),x
    bne @loc_C1EC4D
    lda z:mapEntityMode
    bmi @loc_C1EC6F
    eor #$80
    sta z:mapEntityMode
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    stz z:controllerNewButtons+2
    stz z:ram_7E0000
    bra Event_StoreFlagNibble
@loc_C1EC6F:
    inc a:.loword(eventFlags),x
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    jsl IrisEffect_Run
    jmp Hud_RebuildSynced

; Opcode $2A: decrements the 4-bit value of event flag n (stops at 0).
Event_OpDecFlag:
    ldx z:eventOperand
    lda a:.loword(eventFlags),x
    .a8
    and #$0F
    dec a
    bpl @loc_C1EC8B
    lda #$00
@loc_C1EC8B:
    sta z:ram_7E0000

; Stores the new value in the low nibble of eventFlags,x and continues.
Event_StoreFlagNibble:
    lda a:.loword(eventFlags),x
    .a8
    and #$F0
    ora z:ram_7E0000
    sta a:.loword(eventFlags),x
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    brl Event_Update

; Opcode $2B: adds a character to the party.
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
    lda a:.loword(actors+142),y
    sta a:.loword(actors+142),x
    lda a:.loword(actors+Actor::groundTile),y
    sta a:.loword(actors+Actor::groundTile),x
    lda a:.loword(actors+Actor::facing),y
    cmp #$02
    bcc @loc_C1ECED
    eor #$80
    bra @loc_C1ECEF
@loc_C1ECED:
    eor #$01
@loc_C1ECEF:
    sta a:.loword(actors+Actor::facing),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    lda a:.loword(actors+Actor::typeId),x
    jsl Ai_StartFar
    jmp Hud_RebuildSynced

; Opcode $2C: removes a character from the party.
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
    beq @loc_C1ED32
    stz a:.loword(actors+Actor::controllerMask),x
    and #$0F
    dec a
    cmp #$03
    bne @loc_C1ED27
    lda #$02
@loc_C1ED27:
    sep #$10
    .i8
    tax
    lda #$00
    sta z:controllerCharMask,x
    jsl Controller_ToggleCharacterFar
@loc_C1ED32:
    jmp Hud_RebuildSynced

; Opcode $2D: screen and palette functions by the operand: 0 start a flash (screenEffects bit 2),
; 1 effectCounter = 1, 2 / 3 / 4 screenShake = $E0 / $60 / 0, 5 / 6 / $80-$8F start a tint fade
; toward the colour word that follows (paletteAltSource = $20 / $60 / low nibble; Palette_SaveForFade),
; 7 fade the tint back (paletteAltSource bit 7), 8 screenEffects bit 3 (camera recentre) and wait
; (EVENT_WAIT_SCREEN). 0-4 and other values continue with Event_Update; 5-8 end the frame.
; (event-script.md, op_2D)
Event_OpScreenEffect:
    lda z:eventOperand
    bpl @loc_C1ED44
    .a8
    cmp #$90
    bcs @loc_C1ED41
    and #$0F
    bra @loc_C1ED8B
@loc_C1ED41:
    brl @loc_C1EDC9
@loc_C1ED44:
    bne @loc_C1ED56
    lda #$00
    sta a:effectCounter
    lda z:brightness
    sta a:ram_7E1058
    lda #$04
    tsb z:screenEffects
    bra @loc_C1EDC9
@loc_C1ED56:
    cmp #$01
    bne @loc_C1ED61
    lda #$01
    sta a:effectCounter
    bra @loc_C1EDC9
@loc_C1ED61:
    cmp #$02
    bne @loc_C1ED6B
    lda #$E0
    sta z:screenShake
    bra @loc_C1EDC9
@loc_C1ED6B:
    cmp #$03
    bne @loc_C1ED75
    lda #$60
    sta z:screenShake
    bra @loc_C1EDC9
@loc_C1ED75:
    cmp #$04
    bne @loc_C1ED7D
    stz z:screenShake
    bra @loc_C1EDC9
@loc_C1ED7D:
    cmp #$05
    bne @loc_C1ED85
    lda #$20
    bra @loc_C1ED8B
@loc_C1ED85:
    cmp #$06
    bne @loc_C1EDA8
    lda #$60
@loc_C1ED8B:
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
@loc_C1EDA8:
    .a8
    cmp #$07
    bne @loc_C1EDBB
    lda z:paletteAltSource
    beq @loc_C1EDC9
    ora #$80
    sta z:paletteAltSource
@loc_C1EDB4:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    rts
@loc_C1EDBB:
    .a8
    cmp #$08
    bne @loc_C1EDC9
    lda #$08
    tsb z:screenEffects
    lda #EVENT_WAIT_SCREEN
    sta z:eventState
    bra @loc_C1EDB4
@loc_C1EDC9:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    brl Event_Update

; Opcode $2E: opens the buy menu (C0:0048).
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
    lda z:ram_7E0099
    and #$00FF
    jsl Stub_Shop_OpenBuy
    brl Event_EndShopMenu

; Opcode $2F: restores the party: bit 0 HP (hp = hpMax), bit 7 MP
; (mp = mpMax), bit 6 status (C1:80BA with A = $FF).
Event_OpRestore:
    rep #$10
    .i16
    ldy z:eventScriptPtr
    iny
    iny
    sty z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    bmi @loc_C1EE2F
    .a8
    cmp #$40
    bcs @loc_C1EE5A
    and #$3F
    beq @loc_C1EE0F
    cmp #$04
    bcs @loc_C1EE19
    dec a
    asl a
    xba
    lda #$00
    tax
@loc_C1EE0F:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hpMax),x
    sta a:.loword(actors+Actor::hp),x
    bra @loc_C1EE57
@loc_C1EE19:
    rep #$20
    lda a:.loword(actors+Actor::hpMax)
    sta a:.loword(actors+Actor::hp)
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::hpMax)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::hp)
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::hpMax)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::hp)
    bra @loc_C1EE57
@loc_C1EE2F:
    .a8
    and #$7F
    beq @loc_C1EE3D
    cmp #$04
    bcs @loc_C1EE45
    dec a
    asl a
    xba
    lda #$00
    tax
@loc_C1EE3D:
    lda a:.loword(actors+Actor::mpMax),x
    sta a:.loword(actors+Actor::mp),x
    bra @loc_C1EE57
@loc_C1EE45:
    lda a:.loword(actors+Actor::mpMax)
    sta a:.loword(actors+Actor::mp)
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::mpMax)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::mp)
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::mpMax)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::mp)
@loc_C1EE57:
    brl Event_Update
@loc_C1EE5A:
    and #$3F
    beq @loc_C1EE68
    cmp #$04
    bcs @loc_C1EE6E
    dec a
    asl a
    xba
    lda #$00
    tax
@loc_C1EE68:
    jsr Event_RunCombatUpdate
    brl Event_Update
@loc_C1EE6E:
    ldx #$0000
    jsr Event_RunCombatUpdate
    ldx #$0200
    jsr Event_RunCombatUpdate
    ldx #$0400
    jsr Event_RunCombatUpdate
    brl Event_Update

; Runs Actor_RunCombatUpdate (A = $FF) on actor X, so a restored status takes effect (Event_OpRestore).
Event_RunCombatUpdate:
    sep #$20
    .a8
    lda #$FF
    jsl Actor_RunCombatUpdate
    rts

; Opcode $30: sets event flag n to the 4-bit value in the operand.
Event_OpSetFlag:
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:ram_7E0000
    ldx z:eventOperand
    lda a:.loword(eventFlags),x
    .a8
    and #$F0
    ora z:ram_7E0000
    sta a:.loword(eventFlags),x
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0003
    sta z:eventScriptPtr
    rts

; Opcode $31: starts an action on an actor and waits for it (Event_StartActorAction).
Event_OpStartAction:
    jsr Event_StartActorAction
    brl Event_Update

; Starts a scripted action on the actor named by the operand: stops it (C1:CA6C),
; sets $1C = $40, $11 = action, $30 = $FF and scriptedActionPending = 1.
; Out: X = actor.
Event_StartActorAction:
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:ram_7E0002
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
    beq @loc_C1EED2
    ldx z:eventOtherActor
    bit #$0080
    bne @loc_C1EED2
    dec a
    asl a
    xba
    tax
@loc_C1EED2:
    jsr Actor_StopMotion
    .a8
    lda #$40
    sta a:.loword(actors+Actor::actionKind),x
    lda z:ram_7E0002
    sta a:.loword(actors+Actor::animId),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    lda #$01
    sta a:.loword(actors+Actor::scriptedActionPending),x
    rts

; Opcode $32: walks an actor to a position.
Event_OpWalk:
    rep #$10
    .i16
    ldy #$0002
    lda [eventScriptPtr],y
    sta z:ram_7E0000
    ldy z:eventScriptPtr
    iny
    iny
    iny
    sty z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    beq @loc_C1EF0C
    bpl @loc_C1EF06
    ldx z:eventOtherActor
    bra @loc_C1EF0C
@loc_C1EF06:
    dec a
    asl a
    xba
    .a8
    lda #$00
    tax
@loc_C1EF0C:
    stz a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+19),x
    lda #$FF
    sta z:ram_7E0001
    lda z:ram_7E0000
    and #$3F
    bne @loc_C1EF20
    stz z:ram_7E0001
    lda #$01
@loc_C1EF20:
    sta a:.loword(actors+Actor::moveTimer),x
    stz a:.loword(actors+103),x
    lda #$01
    sta a:.loword(actors+Actor::scriptedActionPending),x
    lda z:ram_7E0000
    and #$C0
    beq @loc_C1EF69
    cmp #$40
    beq @loc_C1EF81
    cmp #$80
    beq @loc_C1EF51
    lda #$82
    and z:ram_7E0001
    sta a:.loword(actors+Actor::xSpeed),x
    lda #$00
    sta a:.loword(actors+Actor::ySpeed),x
    lda #$82
    sta a:.loword(actors+Actor::facing),x
    cpx #$0600
    bcc @loc_C1EFB5
    bra @loc_C1EF97
@loc_C1EF51:
    lda #$02
    and z:ram_7E0001
    sta a:.loword(actors+Actor::xSpeed),x
    lda #$00
    sta a:.loword(actors+Actor::ySpeed),x
    lda #$02
    sta a:.loword(actors+Actor::facing),x
    cpx #$0600
    bcc @loc_C1EFB5
    bra @loc_C1EF97
@loc_C1EF69:
    lda #$00
    sta a:.loword(actors+Actor::xSpeed),x
    lda #$82
    and z:ram_7E0001
    sta a:.loword(actors+Actor::ySpeed),x
    lda #$00
    sta a:.loword(actors+Actor::facing),x
    cpx #$0600
    bcc @loc_C1EFB5
    bra @loc_C1EF97
@loc_C1EF81:
    lda #$00
    sta a:.loword(actors+Actor::xSpeed),x
    lda #$02
    and z:ram_7E0001
    sta a:.loword(actors+Actor::ySpeed),x
    lda #$01
    sta a:.loword(actors+Actor::facing),x
    cpx #$0600
    bcc @loc_C1EFB5
@loc_C1EF97:
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    lda a:.loword(actors+Actor::typeRecord+1),x
    and #$60
    beq @loc_C1EFAE
    and #$40
    beq @loc_C1EFAA
    stz a:.loword(actors+Actor::facing),x
@loc_C1EFAA:
    lda #$00
    bra @loc_C1EFB2
@loc_C1EFAE:
    lda #$01
    and z:ram_7E0001
@loc_C1EFB2:
    sta a:.loword(actors+Actor::animId),x
@loc_C1EFB5:
    brl Event_Update

; Opcode $33: sets the backdrop colour (bgPaletteShadow colour 0, fadeTargetColour).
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

; Opcode $34: starts an action on an actor without waiting for it.
Event_OpStartActionNoWait:
    jsr Event_StartActorAction
    .a8
    lda #$30
    sta a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::scriptedActionPending),x
    brl Event_Update

; Opcode $35: redraws the HUD numbers.
Event_OpRedrawHud:
    rep #$20
    .a16
    inc z:eventScriptPtr
    jsr Hud_RedrawNumbers
    rts

; Opcodes $36/$37: add or subtract gold.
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

; Opcode $38: jumps if the script was started by a given trigger.
Event_OpIfTrigger:
    rep #$10
    .i16
    sta z:ram_7E0000
    ldy z:eventScriptPtr
    iny
    iny
    lda z:eventTriggerActor+1
    lsr a
    cmp z:eventOperand
    beq @loc_C1F00B
    iny
    iny
@loc_C1F00B:
    sty z:eventScriptPtr
    brl Event_Update

; Opcode $39: writes a byte into an actor record.
Event_OpSetActorByte:
    rep #$30
    .a16
    .i16
    ldy #$0002
    lda [eventScriptPtr],y
    sta z:ram_7E0000
    lda z:eventScriptPtr
    clc
    adc #$0004
    sta z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    and #$00FF
    beq @loc_C1F035
    ldx z:eventOtherActor
    bit #$0080
    bne @loc_C1F035
    dec a
    asl a
    xba
    tax
@loc_C1F035:
    stx z:ram_7E0002
    lda z:ram_7E0000
    and #$00FF
    clc
    adc #$0100
    ora z:ram_7E0002
    tax
    sep #$20
    .a8
    lda z:ram_7E0001
    sta a:.loword(actors),x
    rts

; Opcode $3A: sets animStep of the trigger actor (operand 0) or character n-1.
Event_OpSetAnimStep:
    rep #$30
    .a16
    .i16
    ldy #$0002
    lda [eventScriptPtr],y
    sta z:ram_7E0000
    lda z:eventScriptPtr
    clc
    adc #$0004
    sta z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    and #$00FF
    beq @loc_C1F069
    dec a
    asl a
    xba
    tax
@loc_C1F069:
    lda z:ram_7E0000
    sta a:.loword(actors+Actor::animStep),x
    rts

; Opcode $3B: jumps on which controller drives a character.
Event_OpIfController:
    lda z:eventOperand
    .a8
    and #$0F
    cmp #$03
    bne @loc_C1F079
    lda #$04
@loc_C1F079:
    sta z:ram_7E0002
    lda z:eventOperand
    lsr a
    lsr a
    lsr a
    lsr a
    bne @loc_C1F08F
    lda z:controllerCharMask
    bmi @loc_C1F079
    lda z:controllerCharMask+1
    bmi @loc_C1F079
    lda z:controllerCharMask+2
    bra @loc_C1F09F
@loc_C1F08F:
    dec a
    bne @loc_C1F096
    lda z:controllerCharMask
    bra @loc_C1F09F
@loc_C1F096:
    dec a
    bne @loc_C1F09D
    lda z:controllerCharMask+1
    bra @loc_C1F09F
@loc_C1F09D:
    lda z:controllerCharMask+2
@loc_C1F09F:
    sta z:ram_7E0003
    lda z:ram_7E0002
    beq @loc_C1F0AB
    and z:ram_7E0003
    bne @loc_C1F0B9
    beq @loc_C1F0AF
@loc_C1F0AB:
    lda z:ram_7E0003
    beq @loc_C1F0B9
@loc_C1F0AF:
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0004
    bra @loc_C1F0C1
@loc_C1F0B9:
    rep #$20
    lda z:eventScriptPtr
    clc
    adc #$0002
@loc_C1F0C1:
    sta z:eventScriptPtr
    brl Event_Update

; Opcode $3C: jumps on the number of players.
Event_OpIfPlayerCount:
    .i8
    ldx #$00
    lda z:controllerCharMask
    beq @loc_C1F0D7
    inx
    lda z:controllerCharMask+1
    beq @loc_C1F0D7
    inx
    lda z:controllerCharMask+2
    beq @loc_C1F0D7
    inx
@loc_C1F0D7:
    txa
    rep #$10
    .i16
    ldy z:eventScriptPtr
    iny
    iny
    cmp z:eventOperand
    beq @loc_C1F0E4
    iny
    iny
@loc_C1F0E4:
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

; Opcode $40: sends a sound command (soundCommand = operand, then two bytes).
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

; Opcode $41 v1 v2 ww: $00 = v1, $01 = v2, $12 = ww repacked (bytes swapped, 7 bits of each kept
; plus the top bit; see the code), then Map_RefreshLayersFar with carry clear (draws that one piece
; and redraws the screen); ends the frame.
Event_OpDrawMapPiece:
    lda z:eventOperand
    sta z:ram_7E0000
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:ram_7E0001
    iny
    rep #$20
    .a16
    lda [eventScriptPtr],y
    sta z:ram_7E0002
    lda z:eventScriptPtr
    clc
    adc #$0005
    sta z:eventScriptPtr
    lda z:ram_7E0002
    sep #$20
    .a8
    xba
    asl a
    rep #$20
    .a16
    and #$7FFF
    bcc @loc_C1F137
    ora #$8000
@loc_C1F137:
    lsr a
    sta z:ram_7E0012
    clc
    jsl Map_RefreshLayersFar
    rts

; Opcode $42: jumps if event flag n is in a range.
Event_OpIfFlagInRange:
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta z:ram_7E0001
    .a8
    and #$0F
    sta z:ram_7E0000
    lda z:ram_7E0001
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:ram_7E0001
    ldx z:eventOperand
    rep #$10
    .i16
    ldy z:eventScriptPtr
    iny
    iny
    iny
    lda a:.loword(eventFlags),x
    cmp z:ram_7E0001
    bcc @loc_C1F168
    cmp z:ram_7E0000
    beq @loc_C1F16A
    bcc @loc_C1F16A
@loc_C1F168:
    iny
    iny
@loc_C1F16A:
    sty z:eventScriptPtr
    brl Event_Update

; Opcode $43: combines the 4-bit value of event flag n with the operand (or /
; eor per the operand bits), stores it when bit 7 is set, and jumps when the
; result is not zero.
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
    sta z:ram_7E0002
    lda z:eventOperand
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bcs @loc_C1F199
    lsr a
    bcs @loc_C1F193
    lsr a
    bcc @loc_C1F1A1
    lda z:eventOperand
    eor z:ram_7E0002
    bra @loc_C1F19D
@loc_C1F193:
    lda z:eventOperand
    ora z:ram_7E0002
    bra @loc_C1F19D
@loc_C1F199:
    lda z:eventOperand
    ora z:ram_7E0002
@loc_C1F19D:
    and #$0F
    sta z:ram_7E0002
@loc_C1F1A1:
    lda z:eventOperand
    bpl @loc_C1F1AF
    lda a:.loword(eventFlags),x
    and #$F0
    ora z:ram_7E0002
    sta a:.loword(eventFlags),x
@loc_C1F1AF:
    lda z:ram_7E0002
    beq @loc_C1F1BD
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0003
    bra Event_StorePtrContinue
@loc_C1F1BD:
    rts

; No static reference (tier 2): steps eventScriptPtr over a 5-byte instruction and continues;
; left automatic (which jump opcode's fall-through it is was not found).
sub_C1F1BE:
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0005

; Stores A in eventScriptPtr and continues with the next opcode.
Event_StorePtrContinue:
    sta z:eventScriptPtr
    brl Event_Update

; Opcodes $44-$47: unused, rts without stepping.
Event_OpStall44:
    rts

Event_OpStall45:
    rts

Event_OpStall46:
    rts

Event_OpStall47:
    rts

; Opcode $48: as Event_OpCombineFlag with the value taken from a second flag.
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

; Opcodes $49-$4E: jump on a byte of an actor record.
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
    beq @loc_C1F20F
    ldx z:eventOtherActor
    cmp #$0080
    bcs @loc_C1F20F
    dec a
    asl a
    xba
    tax
@loc_C1F20F:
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
    beq @loc_C1F240
    dec a
    beq @loc_C1F248
    dec a
    beq @loc_C1F252
    dec a
    beq @loc_C1F25A
    dec a
    beq @loc_C1F238
    lda z:ifFieldValue
    cmp z:ifCompareValue
    beq @loc_C1F26C
    bra @loc_C1F260
@loc_C1F238:
    lda z:ifFieldValue
    eor z:ifCompareValue
    bne @loc_C1F26C
    beq @loc_C1F260
@loc_C1F240:
    lda z:ifFieldValue
    cmp z:ifCompareValue
    bcs @loc_C1F26C
    bcc @loc_C1F260
@loc_C1F248:
    lda z:ifFieldValue
    cmp z:ifCompareValue
    beq @loc_C1F26C
    bcs @loc_C1F260
    bcc @loc_C1F26C
@loc_C1F252:
    lda z:ifFieldValue
    and z:ifCompareValue
    bne @loc_C1F26C
    beq @loc_C1F260
@loc_C1F25A:
    lda z:ifFieldValue
    ora z:ifCompareValue
    bne @loc_C1F26C
@loc_C1F260:
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0006
    sta z:eventScriptPtr
    bra @loc_C1F274
@loc_C1F26C:
    rep #$20
    lda z:eventScriptPtr
    clc
    adc #$0004
@loc_C1F274:
    sta z:eventScriptPtr
    brl Event_Update

; Opcode $4F: unused, rts without stepping.
Event_OpStall4F:
    rts

; Opcodes $50 and up: text. Points textStreamPtr at the script, sets textBusy
; and waits until the dialogue engine is done (EVENT_WAIT_TEXT).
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

; From Map_Load: clears screenEffects bit 4 (colour-math timer) and runs sub_C1F2AC with DB = $7E.
; Left automatic: the use of the 7E:05D0 table it installs was not found. RTL.
sub_C1F29C:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda #$10
    trb z:screenEffects
    jsr sub_C1F2AC
    plb
    rtl

; Copies bgPaletteShadow colours 1-7 to bgPaletteCopy, then 40 bytes from data_C1F3C9 to 7E:05D0
; (mvn; the data has the shape of an HDMA table: counts $7F/$8F with addresses in $06xx). The copy
; runs past the table's typed end into the code after it. Left automatic: reader of 7E:05D0 not found.
sub_C1F2AC:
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
    ldx #.loword(data_C1F3C9)
    ldy #$05D0
    lda #$0027
    mvn data_C1F3C9,$7E0000
    plb
    rts

; Wait $80: until the party has gathered.
Event_WaitGather:
    lda z:eventGatherPending
    beq @loc_C1F2EE
    rts
@loc_C1F2EE:
    .a8
    lda #$01
    sta z:eventState
    brl Event_Update

; Wait $81: until the text is printed; the script continues after it.
Event_WaitText:
    lda z:textBusy
    beq @loc_C1F2FA
    rts
@loc_C1F2FA:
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
    beq @loc_C1F315
    rts
@loc_C1F315:
    .a8
    lda #$01
    sta z:eventState
    brl Event_Update

; Wait $83: until a button is pressed.
Event_WaitButton:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::controllerMask),x
    beq @loc_C1F32C
    dec a
    .a8
    cmp #$03
    bne @loc_C1F32C
    lda #$02
@loc_C1F32C:
    sep #$10
    .i8
    tax
    lda #$FC
    bit z:controllerNewButtons,x
    bne @loc_C1F336
    rts
@loc_C1F336:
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

; Wait $85: until no character has scriptedActionPending.
Event_WaitMovesDone:
    rep #$10
    .i16
    ldx #$1600
    bit z:mapEntityMode
    bpl @loc_C1F35B
    ldx #$0A00
    bit z:objectSetupMode
    bpl @loc_C1F35B
    ldx #$0400
@loc_C1F35B:
    lda a:.loword(actors+Actor::slotState),x
    beq @loc_C1F368
    bmi @loc_C1F368
    lda a:.loword(actors+Actor::scriptedActionPending),x
    beq @loc_C1F368
    rts
@loc_C1F368:
    rep #$20
    .a16
    txa
    sec
    sbc #$0200
    tax
    sep #$20
    .a8
    bpl @loc_C1F35B
    lda #$01
    sta z:eventState
    brl Event_Update

; Wait $86: until the screen request ($E2 bit 3) is served.
Event_WaitScreenRequest:
    lda z:screenEffects
    .a8
    bit #$08
    beq @loc_C1F382
    rts
@loc_C1F382:
    lda #$01
    sta z:eventState
    brl Event_Update

; Waits $87-$8F: not used; continue at once.
Event_WaitNoneUnused:
    .a8
    lda #$01
    sta z:eventState
    brl Event_Update

; Clears the action state of actor X (the one that triggered the script) and its
; hudCharacters record. In: X = actor.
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

data_C1F3C9:
    .byte $7F, $20, $06, $20, $20, $06, $8F, $02, $DE, $00, $00
    .byte $7F, $10, $20, $10, $8F, $01, $02, $03, $04, $05, $06
    .byte $07, $08, $09, $0A, $0B, $0C, $0D, $0E, $0F, $00, $00

; After a shop menu opened by a script: C0:E351, C2:AB30.
Event_EndShopMenu:
    jsl Oam_ClearFar
    jsl Palette_RestoreSprites
    rts

; Before a shop menu opened by a script: C0:E328, C1:CB88. Keeps X and Y.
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
; tiles, then the tile graphics list. In: $1C / $1B = map header bytes 0 / 1.
Map_LoadTileGraphics:
    jsr TileGfx_LoadAnimatedTiles
    jsr Map_LoadBgPalettes
    jsr Map_InitBg3
    jsr Obj_LoadMirroredTiles
    jsr TileGfx_LoadList
    rtl
