; ai/actions.s
; C1:D942-C1:DC8F  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Ai_RunAndApplyAction, Menu_ApplyResult

; Runs the actor's AI script (Ai_RunFar) and carries out the action it leaves in aiAction / aiActionArgs.
; In: X = actor offset from actors (slot * .sizeof(Actor)). Clears aiWaitAnimEnd first. Actions: 1 stop moving
; (if aiMoveActive set), 2 attack (Actor_StartAttackFar),
; 3/6 swing (characters only, with mapEntityMode bit 7 and no charge), 4 free own slot, 5 clone self,
; 7 Actor_ResetAttackCharge, $40 play animation args, $43 spawn a clone of type args, $44 cast spell args,
; $81 turn into type args+1, $C0 sound command from args, $C1 move in direction args (facing from
; Ai_DirectionToFacing, animation args+1, aiMoveFrames = args+2); others nothing. Entered with jsl, but the $C0 path
; ends with rts (see the inline comment).
Ai_RunAndApplyAction:
    sep #$20
    .a8
    phx
    stz a:.loword(actors+Actor::aiWaitAnimEnd),x
    jsl Ai_RunFar
    plx
    sep #$20
    lda a:.loword(actors+Actor::aiAction),x
    bne @haveAction
    rtl
@haveAction:
    bmi @action80Up
    bit #$40
    beq @actionBelow40
    cmp #$45
    bcs @return
    brl @action40To44
@action80Up:
    bit #$40
    bne @actionC0Up
    cmp #$81
    bne @return
    brl @transform
@actionC0Up:
    cmp #$C2
    bcs @return
    brl @actionC0OrC1
@actionBelow40:
    cmp #$07
    bcc @actionBelow7
    bne @return
    jml Actor_ResetAttackCharge
@return:
    rtl
@actionBelow7:
    cmp #$01
    beq @stopMoving
    cmp #$02
    beq @startAttack
    cmp #$04
    beq @removeSelf
    cmp #$05
    beq @spawnClone
    brl @startSwing
@removeSelf:
    lda #$00
    sta a:.loword(actors+Actor::slotState),x
    sta a:.loword(actors+Actor::offscreen),x
    rtl
@startAttack:
    lda #$80
    sta a:.loword(actors+Actor::aiWaitAnimEnd),x
    stz a:.loword(actors+Actor::aiHoldCharge),x
    jml Actor_StartAttackFar
@stopMoving:
    lda a:.loword(actors+Actor::aiMoveActive),x
    beq @done
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    stz a:.loword(actors+Actor::zSpeed),x
    stz a:.loword(actors+Actor::diagonalMove),x
    stz a:.loword(actors+Actor::animId),x
    stz a:.loword(actors+Actor::aiMoveActive),x
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),x
@done:
    rtl
@spawnClone:
    jsl Object_FindFreeOrOffscreenSlot
    bcc @done
    phx
    jsl Object_CloneActor
    jsl Object_SetPaletteOffsets3To5Far
    jsr Actor_LoadPalette
    sep #$20
    lda #$01
    sta a:.loword(actors+Actor::removeWhenOffscreen),x
    jsl Object_InitMonsterFar
    plx
    rtl
@startSwing:
    .i16
    cpx #3*.sizeof(Actor)
    bcs @done
    bit z:mapEntityMode
    bpl @done
    lda a:.loword(actors+Actor::chargeGauge),x
    ora a:.loword(actors+Actor::chargeGauge+1),x
    bne @done
    lda #$80
    sta a:.loword(actors+Actor::aiWaitAnimEnd),x
    sta a:.loword(actors+Actor::aiHoldCharge),x
    jml Actor_StartSwingFar
@castSpell:
    lda a:.loword(actors+Actor::aiActionArgs),x
    sta a:.loword(actors+Actor::animId),x
    lda #$40
    sta a:.loword(actors+Actor::actionKind),x
    lda #$80
    sta a:.loword(actors+Actor::aiWaitAnimEnd),x
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    stz a:.loword(actors+Actor::zSpeed),x
    jsr Spell_StartCasting
    rtl
@action40To44:
    cmp #$40
    beq @playAnim
    cmp #$41
    beq @ignoreAction
    cmp #$42
    beq @ignoreAction
    cmp #$43
    beq @spawnObject
    bra @castSpell
@playAnim:
    lda a:.loword(actors+Actor::aiActionArgs),x
    sta a:.loword(actors+Actor::animId),x
    lda #$40
    sta a:.loword(actors+Actor::actionKind),x
    lda #$80
    sta a:.loword(actors+Actor::aiWaitAnimEnd),x
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    stz a:.loword(actors+Actor::zSpeed),x
    rtl
@ignoreAction:
    rtl
@spawnObject:
    jsl Object_FindFreeOrOffscreenSlot
    bcc @ignoreAction
    phx
    jsl Object_CloneActor
    sep #$20
    lda a:.loword(actors+Actor::aiActionArgs),x
    sta a:.loword(actors+Actor::spawnTypeId),x
    sta a:.loword(actors+Actor::typeId),x
    lda #$01
    sta a:.loword(actors+Actor::removeWhenOffscreen),x
    sta a:.loword(actors+Actor::slotState),x
    lda #$00
    sta a:.loword(actors+Actor::offscreen),x
    jsl Object_SetPaletteOffsets3To5Far
    jsr Object_LoadTypeRecord
    jsl Object_InitPaletteAndMonsterFar
    plx
    rtl
@transform:
    lda #$00
    sta a:.loword(actors+Actor::offscreen),x
    lda a:.loword(actors+Actor::aiActionArgs+1),x
    sta a:.loword(actors+Actor::spawnTypeId),x
    sta a:.loword(actors+Actor::typeId),x
    lda #$01
    sta a:.loword(actors+Actor::removeWhenOffscreen),x
    jsr Object_LoadTypeRecord
    jsl Object_InitPaletteAndMonsterFar
    sep #$20
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),x
    stz a:.loword(actors+Actor::colorCycle2),x
    stz a:.loword(actors+Actor::colorCycle),x
    stz a:.loword(actors+Actor::framePieceCount),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    stz a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::moveTimer),x
    stz a:.loword(actors+Actor::aiWaitAnimEnd),x
    stz a:.loword(actors+Actor::aiMoveFrames),x
    rtl
@actionC0OrC1:
    cmp #$C0
    bne @moveInDirection
    lda a:.loword(actors+Actor::aiActionArgs),x
    sta a:soundCommand
    lda a:.loword(actors+Actor::aiActionArgs+1),x
    sta a:soundOperands
    lda a:.loword(actors+Actor::aiActionArgs+2),x
    sta a:soundOperands+1
    phx
    jsl Sound_Command
    rep #$10
    plx
    rts                                 ; rts in a routine entered with jsl (retail bug or unreachable path)
@moveInDirection:
    lda #$80
    sta a:.loword(actors+Actor::aiMoveActive),x
    stz a:.loword(actors+Actor::diagonalMove),x
    lda a:.loword(actors+Actor::facing),x
    sta z:prevFacing
    lda a:.loword(actors+Actor::animId),x
    sta z:prevAnimId
    lda a:.loword(actors+Actor::aiActionArgs+1),x
    sta a:.loword(actors+Actor::animId),x
    lda a:.loword(actors+Actor::aiActionArgs+2),x
    bne @storeMoveArg
    lda #$80
    sta a:.loword(actors+Actor::aiWaitAnimEnd),x
    lda #$00
@storeMoveArg:
    sta a:.loword(actors+Actor::aiMoveFrames),x
    jsr Ai_DirectionToFacing
    sta a:.loword(actors+Actor::facing),x
    lda a:.loword(actors+Actor::animKey),x
    cmp #ANIM_KEY_RESTART
    rep #$20
    .a16
    beq @storeAnimKey
    lda a:.loword(actors+Actor::facing),x
    cmp z:prevFacing
    beq @keepAnim
    lda #ANIM_KEY_RESTART
@storeAnimKey:
    sta a:.loword(actors+Actor::animKey),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::zSpeed),x
@keepAnim:
    rtl

; Converts the direction bits in aiActionArgs to a facing in A: bit 0 -> 2, bit 1 -> $82, else
; bit 2 -> 1, bit 3 or none -> 0. With bit 0 or 1 plus bit 2 or 3 (a diagonal) it also sets diagonalMove
; to 1 or $80. In: X = actor, 8-bit A. RTS.
Ai_DirectionToFacing:
    lda a:.loword(actors+Actor::aiActionArgs),x
    .a8
    bit #$01
    beq @testBit1
    bit #$04
    beq @bit0TestBit3
    lda #$01
    bra @bit0StoreDiagonal
@bit0TestBit3:
    bit #$08
    beq @returnFacing2
    lda #$80
@bit0StoreDiagonal:
    sta a:.loword(actors+Actor::diagonalMove),x
@returnFacing2:
    lda #$02
    rts
@testBit1:
    bit #$02
    beq @testBit2
    bit #$04
    beq @bit1TestBit3
    lda #$80
    bra @bit1StoreDiagonal
@bit1TestBit3:
    bit #$08
    beq @returnFacing82
    lda #$01
@bit1StoreDiagonal:
    sta a:.loword(actors+Actor::diagonalMove),x
@returnFacing82:
    lda #$82
    rts
@testBit2:
    bit #$04
    beq @testBit3Only
    lda #$01
    rts
@testBit3Only:
    bit #$08
    beq @noDirection
    lda #$00
    rts
@noDirection:
    lda #$00
    rts

; Applies the result of the ring menu (Menu_CallAndApply) from menuResultKind: 0 item
; (Menu_ApplyItemResult), 1 spell (Menu_ApplySpellResult), 2 equipment (Menu_ReloadCharacterWeapon
; for each character in menuResultCharacters), $C0 clears dialogueRequests and restores the screen
; (Screen_RestoreAfterMenu); other negative values and 3+ do nothing. RTS.
Menu_ApplyResult:
    sep #$20
    .a8
    lda a:menuResultKind
    bpl @kindPositive
    cmp #MENU_RESULT_SCREEN
    bne @done
    stz a:dialogueRequests
    jmp Screen_RestoreAfterMenu
@done:
    rts
@kindPositive:
    bne @notItem
    bra Menu_ApplyItemResult
@notItem:
    cmp #$01
    bne @notSpell
    brl Menu_ApplySpellResult
@notSpell:
    cmp #$02
    beq @equipment
    rts
@equipment:
    lda a:menuResultCharacters
    lsr a
    bcc @testCharacter1
    lda #$00
    jsr Menu_ReloadCharacterWeapon
@testCharacter1:
    sep #$20
    lda a:menuResultCharacters
    and #$02
    beq @testCharacter2
    jsr Menu_ReloadCharacterWeapon
@testCharacter2:
    sep #$20
    lda a:menuResultCharacters
    and #$04
    bne Menu_ReloadCharacterWeapon
    rts

; Menu result kind 2 (equipment changed), once per character in menuResultCharacters: unless an
; effect runs on it, clears baseColorSet and colorCycle2 and reloads its weapon graphics
; (Actor_LoadWeaponGraphicsFar). In: A = character * 2 (0/2/4; xba makes it the actor offset). Out: X = actor.
Menu_ReloadCharacterWeapon:
    xba
    .a8
    lda #$00
    rep #$30
    .a16
    .i16
    tax
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectState),x
    bne @done
    stz a:.loword(actors+Actor::baseColorSet),x
    stz a:.loword(actors+Actor::colorCycle2),x
    jsl Actor_LoadWeaponGraphicsFar
@done:
    rts

; Menu result kind 0 (item used). In: menuResultId, menuResultCharacters. Item 7: the user (menuResultCharacters
; bits 0-1, also effectActor) stops, gets effect colour set $7F and forcedAnimId = 5; the whole party stops,
; frameCounter is forced into $20-$3F, $40 effect tiles are expanded from Gfx_WeaponTiles+$2850, and event
; $0C00 + mapId is triggered (Event_TriggerFar). Any other item: Menu_StartItemEffect (X preserved). RTS.
Menu_ApplyItemResult:
    lda a:menuResultId
    .a8
    cmp #$07
    bne @otherItem
    lda a:menuResultCharacters
    and #$03
    asl a
    xba
    lda #$00
    tax
    stx z:effectActor
    jsr Actor_StopMotion
    lda #$7F
    sta a:.loword(actors+Actor::effectColorSet),x
    stz a:.loword(actors+Actor::colorCycle2),x
    lda #$05
    sta a:.loword(actors+Actor::forcedAnimId),x
    stz a:.loword(actors+Actor::frameChanged),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    stz a:.loword(actors+Actor::xSpeed)
    stz a:.loword(actors+Actor::ySpeed)
    stz a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    stz a:.loword(actors+1*.sizeof(Actor)+Actor::ySpeed)
    stz a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    stz a:.loword(actors+2*.sizeof(Actor)+Actor::ySpeed)
    lda z:frameCounter
    and #$1F
    ora #$20
    sta z:frameCounter
    jsr Actor_LoadEffectColorSet
    rep #$30
    .a16
    .i16
    lda #$0040
    sta z:expandTileCount
    lda #$0000
    sta z:expandDestOffset
    ldy #.loword(Gfx_WeaponTiles+10320)
    lda #^(Gfx_WeaponTiles+10320)
    jsl Gfx_ExpandTilesForActor
    rep #$20
    lda z:mapId
    and #$00FF
    ora #$0C00
    jsl Event_TriggerFar
    rts
@otherItem:
    phx
    jsr Menu_StartItemEffect
    plx
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Menu result kind 1 (spell chosen): unless menuResultId bit 7 is set, the character in its bits
; 0-1 starts casting (tail-jumps to Spell_StartCasting with X = that character's actor).
Menu_ApplySpellResult:
    lda a:menuResultId
    bpl @cast
    rts
@cast:
    .a8
    and #$03
    asl a
    xba
    lda #$00
    tax
    jmp Spell_StartCasting

; Starts the effect of item menuResultId on the character in menuResultTarget (bits 0-1), unless
; an effect already runs on it: clears effectKind and pendingSpellHit, item id to effectItemId, the user
; (menuResultCharacters) to pendingSpellCaster, Item_LoadEffectTiles (X = item * 16, Y = target),
; Item_BeginUseEffect, then tail-jumps to Actor_LoadEffectColorSet.
Menu_StartItemEffect:
    lda a:menuResultTarget
    .a8
    and #$03
    asl a
    xba
    lda #$00
    tay
    sep #$20
    lda a:.loword(actors+Actor::effectState),y
    beq @start
    rts
@start:
    lda #$00
    sta a:.loword(actors+Actor::effectKind),y
    sta a:.loword(actors+Actor::pendingSpellHit),y
    lda a:menuResultId
    sta a:.loword(actors+Actor::effectItemId),y
    lda a:menuResultCharacters
    and #$03
    asl a
    xba
    lda #$00
    rep #$20
    .a16
    sta a:.loword(actors+Actor::pendingSpellCaster),y
    lda a:menuResultId
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    tax
    phx
    phy
    jsr Item_LoadEffectTiles
    ply
    plx
    jsl Item_BeginUseEffect
    jmp Actor_LoadEffectColorSet
