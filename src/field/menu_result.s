; field/menu_result.s
; C1:DB6B-C1:DC8F  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Field_ApplyMenuResult

; Applies the result of the ring menu (Field_RunRingMenu) from menuResultKind: 0 item
; (Field_ApplyItemResult), 1 spell (Field_ApplySpellResult), 2 equipment (Field_ReloadCharacterWeapon
; for each character in menuResultCharacters), $C0 clears dialogueRequests and restores the screen
; (Screen_RestoreAfterMenu); other negative values and 3+ do nothing. RTS.
Field_ApplyMenuResult:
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
    bra Field_ApplyItemResult
@notItem:
    cmp #$01
    bne @notSpell
    brl Field_ApplySpellResult
@notSpell:
    cmp #$02
    beq @equipment
    rts
@equipment:
    lda a:menuResultCharacters
    lsr a
    bcc @testCharacter1
    lda #$00
    jsr Field_ReloadCharacterWeapon
@testCharacter1:
    sep #$20
    lda a:menuResultCharacters
    and #$02
    beq @testCharacter2
    jsr Field_ReloadCharacterWeapon
@testCharacter2:
    sep #$20
    lda a:menuResultCharacters
    and #$04
    bne Field_ReloadCharacterWeapon
    rts

; Menu result kind 2 (equipment changed), once per character in menuResultCharacters: unless an
; effect runs on it, clears baseColorSet and colorCycle2 and reloads its weapon graphics
; (Actor_LoadWeaponGraphicsFar). In: A = character * 2 (0/2/4; xba makes it the actor offset). Out: X = actor.
Field_ReloadCharacterWeapon:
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
; $0C00 + mapId is triggered (Event_TriggerFar). Any other item: Field_StartItemEffect (X preserved). RTS.
Field_ApplyItemResult:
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
    jsr Field_StartItemEffect
    plx
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Menu result kind 1 (spell chosen): unless menuResultCaster (menuResultId) bit 7 is set, the character in its bits
; 0-1 starts casting (tail-jumps to Spell_StartCasting with X = that character's actor).
Field_ApplySpellResult:
    lda a:menuResultCaster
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
Field_StartItemEffect:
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
