; ringmenu/select.s
; C0:73DB-C0:7AB5
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export RingMenu_SelectSetting, RingMenu_SelectWeapon, RingMenu_SelectEquipment
.export RingMenu_RefuseEquip, RingMenu_GetTargetResult, Inventory_AdjustItemCount
.export RingMenu_ClearHighlight, RingMenu_HideMarkerSprites, RingMenu_MarkSelectedEntry
.export Equip_CanCharacterUse, Armor_GetEquipFlags

; Settings ring (entry = the ringCursors+3 cursor): first stores ringController /
; ringCharacter / ringFlags in menuController / menuCharacter / the next byte. Entry 0 enters
; the equipment rings (ringModeFlags bit 3, RING_HEAD) when Inventory_HasEntries finds armour,
; else RingMenu_Refuse; entry 1 picks an enemy target, stores it in the character's aiTargetA,
; calls Ai_CallReactionFar with A = 0 and sets menuResultKind $C0 / id 1; entries 2-6 open
; Stub_Menu_RunScreen with mode = entry - 1 (status, level pages, action grid, controller
; edit, window edit; menuResultKind $C0); that path reloads S from ringSavedStack and leaves
; RingMenu_Run directly through RingMenu_ReturnFar.
RingMenu_SelectSetting:
    sep #$20
    .a8
    .i16
    ldx #menuController
    lda a:ringController
    sta z:$00,x
    lda a:ringCharacter
    sta z:$01,x
    lda a:ringFlags
    sta z:$02,x
    lda #MENU_RESULT_SCREEN
    sta a:menuResultKind
    lda a:ringCursors+3
    beq @equipment
    dec a
    beq @control
    jsl RingMenu_SoundConfirm
    pha
    jsl Jump_Dialogue_ResetState
    pla
    jsl Stub_Menu_RunScreen
    jsl Setup_FlagNumberObjectsFar
    rep #$20
    .a16
    lda a:ringSavedStack
    tcs
    jmp RingMenu_ReturnFar
@equipment:
    jsl Inventory_HasEntries
    beq @refuse
    jsl RingMenu_SoundConfirm
    jsl RingMenu_HideSprites
    jsr RingMenu_ResetResult
    sep #$20
    .a8
    lda #RING_EQUIPMENT
    tsb a:ringModeFlags
    lda #RING_HEAD
    sta a:ringIndex
    rts
@control:
    sep #$30
    .i8
    lda #MENU_RESULT_NONE
    sta a:menuResultKind
    lda #$80
    sta a:menuTargeting
    jsl Target_FindCandidates
    beq @refuse
    jsl Target_Choose
    beq @setTarget
    jmp RingMenu_CancelSelection
@refuse:
    jmp RingMenu_Refuse
@setTarget:
    jsl RingMenu_SoundAccept
    rep #$30
    .a16
    .i16
    jsr RingMenu_GetTargetResult
    rep #$10
    sep #$20
    .a8
    lda a:menuResultTarget
    ldx a:ringCharRecord
    sta f:$7E0000+Actor::aiTargetA-Actor::typeId,x
    rep #$30
    .a16
    txa
    and #$0600
    tax
    lda #$0000
    jsl Ai_CallReactionFar
    lda #MENU_RESULT_SCREEN+$100
    sta a:menuResultKind
    rts

; Weapon ring: confirm sound, menuResultKind 2, then RingMenu_SelectEquipment.
RingMenu_SelectWeapon:
    jsl RingMenu_SoundConfirm
    sep #$20
    .a8
    lda #MENU_RESULT_EQUIPMENT
    sta a:menuResultKind

; Second press on an equipment ring: equipSlotPtr = actor + $1E0-$1E3 of the character,
; then the action of RingMenu_EquipActions[class of this entry * 4 + class of the
; picked entry] (classes from RingMenu_ClassifyOwner). Keeps X / Y / A of
; RingMenu_GetInventoryList in equipListEntry and inventoryListStart / equipListSlot / ringArgY
; and sets inventoryEntry for the entry under the cursor before the action runs.
RingMenu_SelectEquipment:
@pickedClass = $01                      ; stack: RingMenu_ClassifyOwner of pickedOwner
@slotOffset = $01                       ; stack: Y at entry: offset of the equipment slot in the actor record
    jsl RingMenu_GetInventoryList
    rep #$30
    .a16
    .i16
    stx a:equipListEntry
    sty a:equipListSlot
    sta a:ringArgY
    phy
    lda a:ringCharacter
    and #$0003
    xba
    asl a
    clc
    adc #.loword(actors+Actor::typeId)
    clc
    adc @slotOffset,s
    sta a:equipSlotPtr
    pla
    stx a:inventoryListStart
    lda a:ringCursor
    jsr RingMenu_GetInventoryEntry
    sep #$30
    .a8
    .i8
    lda a:pickedOwner
    jsr RingMenu_ClassifyOwner
    pha
    jsr RingMenu_MarkSelectedEntry
    jsr RingMenu_ClassifyOwner
    asl a
    asl a
    clc
    adc @pickedClass,s
    ply
    asl a
    tax
    rep #$30
    .a16
    .i16
    jmp (.loword(RingMenu_EquipActions),x)

; Owner class of an entry. In: A = owner - 1 ($FE discard entry, $FF nobody). Out: A = 0
; discard, 1 free, 2 worn by ringCharacter, 3 worn by another character.
RingMenu_ClassifyOwner:
    sep #$30
    .a8
    .i8
    tay
    bit #$80
    bne @done
    lda #$00
    cpy a:ringCharacter
    beq @done
    inc a
@done:
    inc a
    inc a
    rts

; RingMenu_SelectEquipment actions, index = class(second) * 4 + class(first); classes
; 0 discard, 1 free, 2 own, 3 other's.
RingMenu_EquipActions:
    .addr .loword(RingMenu_CancelEquip)
    .addr .loword(RingMenu_Discard)
    .addr .loword(RingMenu_UnequipAndDiscard)
    .addr .loword(RingMenu_CancelEquip)
    .addr .loword(RingMenu_Discard)
    .addr .loword(RingMenu_EquipPickAgain)
    .addr .loword(RingMenu_EquipPicked)
    .addr .loword(RingMenu_CancelEquip)
    .addr .loword(RingMenu_UnequipAndDiscard)
    .addr .loword(RingMenu_EquipFirstPick)
    .addr .loword(RingMenu_Unequip)
    .addr .loword(RingMenu_SwapBetweenCharacters)
    .addr .loword(RingMenu_CancelEquip)
    .addr .loword(RingMenu_CancelEquip)
    .addr .loword(RingMenu_SwapBetweenCharacters)
    .addr .loword(RingMenu_SwapWithOwnEntry)

; Free then free: the same entry twice equips it, another entry becomes the new pick.
RingMenu_EquipPickAgain:
    sep #$20
    .a8
    lda a:ringCursor
    cmp a:pickedCursor
    beq RingMenu_EquipPicked
    sta a:pickedCursor
    jsr RingMenu_ClearHighlight
    jsr RingMenu_MarkSelectedEntry
    sep #$20
    sta a:pickedOwner
    jmp RingMenu_CancelSelection

; Picked free, then own: equips the picked entry.
RingMenu_EquipFirstPick:
    rep #$30
    .a16
    .i16
    lda a:pickedCursor
    jsr RingMenu_GetInventoryEntry

; Equips the inventory entry inventoryEntry on ringCharacter when Equip_CanCharacterUse
; allows it: frees the character's previous piece, marks the new one, writes the item
; into equipSlotPtr and records the change.
RingMenu_EquipPicked:
@ownerBits = $01                        ; stack: Inventory_ClearOwnedEntry: owner bits ored into the picked entry
    rep #$30
    .a16
    .i16
    ldx a:inventoryEntry
    lda f:inventoryHead-$24,x
    and #$003F
    ldy a:ringCharacter
    jsl Equip_CanCharacterUse
    beq RingMenu_CancelEquip
    rep #$30
    lda a:ringCharacter
    jsr Inventory_ClearOwnedEntry
    sep #$20
    .a8
    pha
    ldx a:inventoryEntry
    lda f:inventoryHead-$24,x
    ora @ownerBits,s
    sta f:inventoryHead-$24,x
    jsl RingMenu_GetEntryItemId
    ldx a:equipSlotPtr
    jsr Equip_SetSlotItem
    pla
    bra RingMenu_RecordEquipChange

; Discard after own (or own after discard): unequips the piece unless Armor_IsUnremovable,
; discards it (RingMenu_Discard), then RingMenu_Unequip.
RingMenu_UnequipAndDiscard:
    rep #$30
    .a16
    .i16
    ldx a:equipSlotPtr
    jsr Equip_GetSlotItem
    jsr Armor_IsUnremovable
    bne RingMenu_CancelEquip
    jsr RingMenu_Discard

; Takes ringCharacter's armour off: frees its entry and writes the "none" armour of the
; ring (0 / 21 / 42) into equipSlotPtr. Weapons cannot be taken off.
RingMenu_Unequip:
    sep #$20
    .a8
    lda a:ringIndex
    cmp #RING_WEAPONS
    beq RingMenu_CancelEquip
    lda a:ringCharacter
    jsr Inventory_ClearOwnedEntry
    ldx a:equipSlotPtr
    lda a:ringArgY
    jsr Equip_SetSlotItem

; RingMenu_ApplyEquipChange, then clears ringModeFlags bits 1 and 6; RTS.
RingMenu_FinishEquip:
    jsr RingMenu_ApplyEquipChange
    sep #$20
    .a8
    lda #RING_SELECTION_DONE|RING_ENTRY_PICKED
    trb a:ringModeFlags
    rts

; Refuse sound, then RingMenu_CancelEquip.
RingMenu_RefuseEquip:
    jsl RingMenu_SoundRefuse

; Ends the pick without a change (highlight cleared, result reset).
RingMenu_CancelEquip:
    jsr RingMenu_ClearHighlight
    jmp RingMenu_EndEquipAndReset

; menuResultCharacters = ringCharacter (unless no result kind) and Equip_ApplyWeaponType; then
; RingMenu_ApplyEquipChange.
RingMenu_RecordEquipChange:
    lda a:menuResultKind
    bmi RingMenu_ApplyEquipChange
    lda a:ringCharacter
    sta a:menuResultCharacters
    jsr Equip_ApplyWeaponType
    bra RingMenu_ApplyEquipChange

; Discards the inventory entry under the cursor, or the picked one when the cursor is on the
; discard entry (Inventory_RemoveEntry), unless the piece the character wears in equipSlotPtr
; is unremovable (the worn piece is tested, not the entry removed). Ends through
; RingMenu_FinishEquip.
; M/X: @removeEntry is reached with 8-bit A/X from the bne at C0:75C8 and 16-bit A/X after RingMenu_GetInventoryEntry (C0:75CD; runtime: only this one), so X is loaded as a byte or a word.
RingMenu_Discard:
    rep #$30
    .a16
    .i16
    ldx a:equipSlotPtr
    jsr Equip_GetSlotItem
    jsr Armor_IsUnremovable
    bne RingMenu_CancelEquip
    sep #$20
    .a8
    lda a:ringCursor
    jsr RingMenu_GetInventoryEntry
    jsr RingMenu_MarkSelectedEntry
    cmp #$FE
    bne @removeEntry
    lda a:pickedCursor
    jsr RingMenu_GetInventoryEntry
@removeEntry:
    ldx a:inventoryEntry
    rep #$20
    .a16
    lda a:equipListEntry
    clc
    adc #$000B
    sta a:irEndOffset
    jsr Inventory_RemoveEntry
    bra RingMenu_FinishEquip

; After an equipment change: recalculates the character's stats (Equip_RecalculateStats),
; refreshes the ring, menuResultCharacters = character bit; falls into
; RingMenu_EndEquipAction.
RingMenu_ApplyEquipChange:
    rep #$30
    .a16
    .i16
    lda a:ringCharacter
    asl a
    xba
    and #$FF00
    tax
    jsr Equip_RecalculateStats
    jsr RingMenu_RefreshAfterEquip
    sep #$20
    .a8
    lda a:ringCharacter
    asl a
    bne @storeCharacters
    inc a
@storeCharacters:
    sta a:menuResultCharacters

; Unless menuResultKind is MENU_RESULT_EQUIPMENT resets the result; then clears the pick
; (ringModeFlags bit 6) and sets bit 1 (selection finished).
RingMenu_EndEquipAction:
    sep #$20
    .a8
    lda a:menuResultKind
    cmp #MENU_RESULT_EQUIPMENT
    beq RingMenu_EndEquipClearPick

; RingMenu_ResetResult, then RingMenu_EndEquipClearPick.
RingMenu_EndEquipAndReset:
    jsr RingMenu_ResetResult

; Clears ringModeFlags bit 6 (pick) and sets bit 1 (selection finished).
RingMenu_EndEquipClearPick:
    sep #$20
    .a8
    lda #RING_ENTRY_PICKED
    trb a:ringModeFlags
    lda #RING_SELECTION_DONE
    tsb a:ringModeFlags
    rts

; Refreshes the ring after an equipment change: help line, highlight and markers cleared,
; owners re-read (RingMenu_RefreshOwners), one frame drawn.
RingMenu_RefreshAfterEquip:
    sep #$20
    .a8
    lda #$04
    tsb a:ringFlags
    lda #RING_SELECTION_DONE
    tsb a:ringModeFlags
    jsr RingMenu_ClearHighlight
    jsr RingMenu_ClearMarkers
    jsr RingMenu_RefreshOwners
    jsr RingMenu_WaitFrame
    jmp RingMenu_Animate

; inventoryEntry = list offset of entry A (A + ringFirstEntry, wrapped; on the weapon ring
; counts owned weapon types; on the armour rings the wrap leaves out the last ring position,
; the discard entry, which itself gives the list start). In: A 8-bit, inventoryListStart = list
; start. Preserves X; returns A and index 16-bit.
RingMenu_GetInventoryEntry:
@entryOffset = $01                      ; stack: X, then the owned entry's offset from inventoryListStart (pulled into X)
    sep #$20
    .a8
    rep #$10
    .i16
    phx
    clc
    adc a:ringFirstEntry
    tax
    cmp a:ringEntryCount
    bcc @checkWeaponRing
    sec
    sbc a:ringEntryCount
    tax
    lda a:ringIndex
    cmp #RING_HEAD
    bcc @checkWeaponRing
    inx
@checkWeaponRing:
    lda a:ringIndex
    cmp #RING_WEAPONS
    bne @checkEquipRing
    phx
    sep #$10
    .i8
    txy
    rep #$10
    .i16
    ldx a:equipListEntry
@countOwned:
    lda f:inventoryHead-$24,x
    inx
    cmp #$FF
    beq @countOwned
    dey
    bpl @countOwned
    dex
    rep #$20
    .a16
    txa
    sec
    sbc a:inventoryListStart
    sta @entryOffset,s
    sep #$20
    .a8
    plx
    bra @storeEntry
@checkEquipRing:
    cmp #RING_HEAD
    bcc @storeEntry
    txa
    inc a
    cmp a:ringEntryCount
    bne @storeEntry
    ldx #$0000
@storeEntry:
    txa
    rep #$30
    .a16
    and #$00FF
    clc
    adc a:inventoryListStart
    sta a:inventoryEntry
    plx
    rts

; Stores the byte Stats_Weapons + 4 * item (item = Equip_GetSlotItem of slot X) in the actor's
; weaponType and clears attackElement and saberHits (a saber ends when weapons change).
; The code builds item * 12, the offset of the 12-byte weapon record, and then loses it: the
; PLA that drops the pushed item * 4 reloads A with it, so the byte read is byte 0 of the
; record only for items divisible by 3. Both callers go on to Equip_RecalculateStats, where
; Stats_Recalculate writes weaponType again. In: X = address of the weapon slot
; (Actor::attackRecord). Returns A 8-bit.
Equip_ApplyWeaponType:
@itemTimes4 = $01                       ; stack: item * 4: added to item * 8, then pulled back into A, which replaces the item * 12 sum (the offset of the 12-byte record)
    jsr Equip_GetSlotItem
    rep #$30
    .a16
    .i16
    asl a
    asl a
    pha
    asl a
    clc
    adc @itemTimes4,s
    pla
    phx
    tax
    sep #$20
    .a8
    lda f:Stats_Weapons,x
    plx
    sta f:$7E0000+Actor::weaponType-Actor::attackRecord,x
    rep #$30
    .a16
    txa
    and #$FF80
    tax
    sep #$20
    .a8
    lda #$00
    sta f:$7E0000+Actor::attackElement-Actor::typeId,x
    sta f:$7E0000+Actor::saberHits-Actor::typeId,x
    rts

; Finds the inventory entry worn by character A in the ring's list (from equipListEntry, 11
; entries, 8 on the weapon ring); clears its owner bits when clearOwnerBits is non-zero.
; Out: X = offset of the entry (past the list when none), A = (A + 1) << 6 (the owner bits).
; Preserves P.
Inventory_FindOwnedEntry:
    php
    sep #$30
    .a8
    .i8
    bra Inventory_FindOwnedEntryBody

; As Inventory_FindOwnedEntry with clearOwnerBits = 1 (always clears the owner).
Inventory_ClearOwnedEntry:
    php
    sep #$30
    .a8
    .i8
    stz a:clearOwnerBits
    inc a:clearOwnerBits

; Shared body of Inventory_FindOwnedEntry / Inventory_ClearOwnedEntry (P already pushed).
Inventory_FindOwnedEntryBody:
@ownerBits = $01                        ; stack: owner (bits 7-6) of the entry to clear
    inc a
    rep #$20
    .a16
    xba
    lsr a
    lsr a
    and #$00C0
    sep #$20
    .a8
    pha
    ldx a:equipListEntry
    .i8
    ldy #$0B
    lda a:ringIndex
    cmp #RING_WEAPONS
    bne @nextEntry
    ldy #$08
@nextEntry:
    lda f:inventoryHead-$24,x
    cmp #$FF
    beq @next
    and #$C0
    cmp @ownerBits,s
    beq @found
@next:
    inx
    dey
    bne @nextEntry
    bra @done
@found:
    lda a:clearOwnerBits
    beq @done
    lda f:inventoryHead-$24,x
    and #$3F
    sta f:inventoryHead-$24,x
@done:
    pla
    plp
    rts

; Other's then other's: the same entry twice takes it from its owner: ringCharacter's own entry
; becomes the pick and falls into RingMenu_SwapBetweenCharacters; another entry, or no own
; entry, cancels (RingMenu_CancelEquip).
RingMenu_SwapWithOwnEntry:
    sep #$30
    .a8
    .i8
    lda a:pickedCursor
    cmp a:ringCursor
    bne RingMenu_SwapBlocked
    ldy a:ringEntryCount
    ldx #$00
    lda a:ringCharacter
    inc a
@findOwnEntry:
    cmp a:ringEntryFlags,x
    beq RingMenu_SwapPickOwnEntry
    inx
    inx
    dey
    bne @findOwnEntry

; Cancels the swap: jumps to RingMenu_CancelEquip.
RingMenu_SwapCancel:
    jmp RingMenu_CancelEquip

; pickedCursor = the own entry found, then falls into RingMenu_SwapBetweenCharacters.
RingMenu_SwapPickOwnEntry:
    txa
    lsr a
    sta a:pickedCursor

; Swaps the pieces of two characters (picked entry and entry under the cursor): sets
; ringResultFlags bit 5, exchanges the items in their slots (Equip_StoreForCharacter) and
; the owner bits, menuResultCharacters = both character bits, refreshes the ring and ends
; through RingMenu_EndEquipAction. Weapons are not swapped while either character has a
; non-zero actionKind.
RingMenu_SwapBetweenCharacters:
    sep #$20
    .a8
    lda #$20
    tsb a:ringResultFlags
    jsl RingMenu_GetInventoryList
    rep #$30
    .a16
    .i16
    sty a:esSlotOffset
    stz a:clearOwnerBits
    lda a:pickedCursor
    jsr RingMenu_FindOwnerEntry
    stx a:esPickedOwner
    sty a:esPickedEntry
    lda a:ringCursor
    jsr RingMenu_FindOwnerEntry
    stx a:esCursorOwner
    sty a:esCursorEntry
    sep #$20
    .a8
    lda a:menuResultKind
    cmp #MENU_RESULT_EQUIPMENT
    bne RingMenu_SwapExchange
    lda f:actors+Actor::actionKind,x
    bne RingMenu_SwapBlocked
    ldx a:esPickedOwner
    lda f:actors+Actor::actionKind,x
    beq RingMenu_SwapExchange

; Swap refused: branches to RingMenu_SwapCancel.
RingMenu_SwapBlocked:
    bra RingMenu_SwapCancel

; The exchange itself (owner bits cleared first, clearOwnerBits = 1).
RingMenu_SwapExchange:
    rep #$30
    .a16
    .i16
    inc a:clearOwnerBits
    lda a:pickedCursor
    jsr RingMenu_FindOwnerEntry
    lda a:ringCursor
    jsr RingMenu_FindOwnerEntry
    lda a:esPickedOwner
    clc
    adc a:esSlotOffset
    tax
    jsr Equip_GetSlotItem
    pha
    phx
    lda a:esCursorOwner
    clc
    adc a:esSlotOffset
    tax
    jsr Equip_GetSlotItem
    plx
    jsr Equip_StoreForCharacter
    lda a:esCursorOwner
    clc
    adc a:esSlotOffset
    tax
    pla
    jsr Equip_StoreForCharacter
    lda a:esPickedOwner
    ldy a:esCursorEntry
    jsr Inventory_SetOwner
    lda a:esCursorOwner
    ldy a:esPickedEntry
    jsr Inventory_SetOwner
    sep #$20
    .a8
    lda a:esPickedOwner+1
    bne @storePickedBit
    inc a
@storePickedBit:
    sta a:menuResultCharacters
    lda a:esCursorOwner+1
    bne @addCursorBit
    inc a
@addCursorBit:
    ora a:menuResultCharacters
    sta a:menuResultCharacters
    jsr RingMenu_RefreshAfterEquip
    jmp RingMenu_EndEquipAction

; Writes owner bits (character of A + 1) into the inventory byte at Y unless the item now in
; that character's slot (A + esSlotOffset) is 21 on an armour ring (the weapon ring always
; writes them). In: A = owner's actor offset, Y = inventory entry offset.
Inventory_SetOwner:
@entryByte = $01                        ; stack: inventory byte; the owner bits are ored in
    rep #$30
    .a16
    .i16
    pha
    clc
    adc a:esSlotOffset
    tax
    sep #$20
    .a8
    jsr Equip_GetSlotItem
    tyx
    ply
    cmp #$15
    bne @writeOwner
    lda a:ringIndex
    cmp #RING_WEAPONS
    bne @done
@writeOwner:
    lda f:inventoryHead-$24,x
    pha
    rep #$20
    .a16
    tya
    lsr a
    clc
    adc #$0100
    lsr a
    lsr a
    sep #$20
    .a8
    ora @entryByte,s
    sta @entryByte,s
    pla
    sta f:inventoryHead-$24,x
@done:
    rep #$30
    .a16
    rts

; Stores item A in the slot X (actor offset + slot) of that character; on the armour rings an
; item the character cannot use is replaced by 21 whatever the ring; then the weapon type
; (weapon ring) and Equip_RecalculateStats.
Equip_StoreForCharacter:
@itemId = $01                           ; stack: A at entry; $15 when the character cannot use it (not on the weapon ring)
    rep #$30
    .a16
    .i16
    phx
    pha
    pha
    txa
    lsr a
    xba
    tay
    pla
    jsl Equip_CanCharacterUse
    bne @storeItem
    sep #$20
    .a8
    lda a:ringIndex
    cmp #RING_WEAPONS
    beq @storeItem
    rep #$30
    .a16
    lda #$0015
    sta @itemId,s
@storeItem:
    rep #$30
    pla
    plx
    sep #$20
    .a8
    and #$7F
    jsr Equip_SetSlotItem
    phx
    lda a:ringIndex
    cmp #RING_WEAPONS
    bne @recalculate
    rep #$20
    .a16
    txa
    ora #$E180
    tax
    jsr Equip_ApplyWeaponType
@recalculate:
    rep #$30
    pla
    and #$0600
    tax
    jsr Equip_RecalculateStats
    rts

; For ring entry A: X = owner character * $200, Y = offset of its inventory entry.
RingMenu_FindOwnerEntry:
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    tax
    lda a:ringEntryFlags,x
    and #$000F
    dec a
    pha
    jsr Inventory_FindOwnedEntry
    txy
    pla
    xba
    asl a
    tax
    rts

; menuResultTarget: the slot of the chosen target (its actor & $0E00 >> 9), or for 'all'
; $20 + bits 0-2 for the candidates present (bits 0-2 + $40 for enemies).
RingMenu_GetTargetResult:
    rep #$30
    .a16
    .i16
    ldx a:targetCursor
    lda z:$00,x
    cmp #$FFFF
    beq @allTargets
    and #$0E00
    xba
    lsr a
    sep #$20
    .a8
    sta a:menuResultTarget
    rep #$20
    .a16
    rts
@allTargets:
    sep #$20
    .a8
    lda #$00
    ldx a:targetCandidates
    beq @checkSecond
    ora #$01
@checkSecond:
    ldx a:targetCandidates+2
    beq @checkThird
    ora #$02
@checkThird:
    ldx a:targetCandidates+4
    beq @markAll
    ora #$04
@markAll:
    ora #$20
    tax
    lda a:menuTargeting
    bpl @store
    txa
    and #$07
    ora #$40
@store:
    sta a:menuResultTarget
    rep #$20
    .a16
    rts

; Changes an item count. In: X = slot in inventoryItems, A bit 7 set = minus one, else
; plus one. A slot whose count reaches 0 is removed (the list moves up, $FF at the end,
; ringCursors item cursor adjusted). Far (RTL); preserves P.
Inventory_AdjustItemCount:
@countBits = $01                        ; stack: $20 (+1) or $E0 (-1) in bits 7-5, then the new count in bits 7-5
    php
    sep #$30
    .a8
    .i8
    ldy #$20
    ora #$00
    bpl @adjustCount
    ldy #$E0
@adjustCount:
    phy
    lda f:inventoryItems,x
    tay
    clc
    adc @countBits,s
    and #$E0
    sta @countBits,s
    tya
    and #$1F
    ora @countBits,s
    sta f:inventoryItems,x
    and #$E0
    bne @done
@removeSlot:
    cpx #$0B
    bcs @clearLast
    lda f:inventoryItems+1,x
    sta f:inventoryItems,x
    inx
    bra @removeSlot
@clearLast:
    lda #$FF
    sta f:inventoryItems,x
    dec a:ringCursors
    bpl @done
    stz a:ringCursors
@done:
    ply
    plp
    rtl

; Clears the highlight (bit 7 of state) of all 12 entry records.
RingMenu_ClearHighlight:
    rep #$30
    .a16
    .i16
    ldx #$0000
@clearEntry:
    lda a:ringEntrySprites,x
    and #$FF7F
    sta a:ringEntrySprites,x
    txa
    clc
    adc #$0010
    tax
    cpx #$00C0
    bcc @clearEntry
    rts

; Clears the state words of the first two entry records and hides the marker sprites.
RingMenu_ClearMarkers:
    rep #$30
    .a16
    .i16
    ldx #$0000
@clearRecord:
    lda #$0000
    sta a:ringEntrySprites,x
    txa
    clc
    adc #$0010
    tax
    cpx #$001C
    bcc @clearRecord
    jsl RingMenu_HideMarkerSprites
    rts

; Hides OAM entries 11-13 (the owner markers): x 0, y $E8. Far (RTL), A 16-bit.
RingMenu_HideMarkerSprites:
    .a16
    lda #$E800
    sta a:oamBuffer+$2C+OamEntry::posX
    sta a:oamBuffer+$30+OamEntry::posX
    sta a:oamBuffer+$34+OamEntry::posX
    rtl

; Highlights the entry at ringCursor (state bit 7). Out: A = owner - 1 from ringEntryFlags,
; $FE for the discard entry (low byte of the entry word equal to that of
; RingMenu_DiscardEntryWord). A and index 8-bit on return.
RingMenu_MarkSelectedEntry:
    sep #$30
    .a8
    .i8
    lda a:ringCursor
    asl a
    pha
    asl a
    asl a
    asl a
    tax
    lda a:ringEntrySprites,x
    ora #$80
    sta a:ringEntrySprites,x
    pla
    tax
    lda a:ringEntryFlags,x
    dec a
    tay
    lda a:ringEntryWords,x
    cmp f:RingMenu_DiscardEntryWord
    bne @done
    ldy #$FE
@done:
    tya
    rts

; Re-reads the owners of the ring's inventory entries into ringEntryFlags and the owner
; markers of every entry.
RingMenu_RefreshOwners:
    rep #$30
    .a16
    .i16
    lda a:equipSlotPtr
    pha
    lda a:equipListEntry
    sta a:inventoryEntry
    lda a:equipListSlot
    sta a:equipSlotPtr
    ldx a:inventoryEntry
    lda a:ringIndex
    and #$00FF
    tay
    lda a:ringEntryCount
    and #$00FF
    cpy #RING_WEAPONS
    beq @nextOwner
    dec a
@nextOwner:
    pha
    lda f:inventoryHead-$24,x
    jsl RingMenu_SetEntryOwnerFar
    inx
    pla
    dec a
    bne @nextOwner
    ldx #.loword(ringEntrySprites)
    ldy #$0000
    lda a:ringEntryCount
    and #$00FF
@nextMarker:
    pha
    jsr RingMenu_SetOwnerMarker
    txa
    clc
    adc #$0010
    tax
    pla
    iny
    dec a
    bne @nextMarker
    pla
    sta a:equipSlotPtr
    rts

; Out: A = 1 when character Y may use item A (armour: wearer bits of Armor_GetEquipFlags;
; weapon ring: status bits $C700 clear in the actor equipSlotPtr points into, whatever A and Y
; are), else 0. Far (RTL).
Equip_CanCharacterUse:
    sep #$30
    .a8
    .i8
    ldx a:ringIndex
    cpx #RING_WEAPONS
    beq @weaponRing
    jsl Armor_GetEquipFlags
    dey
    bmi @testWearer
    asl a
    dey
    bmi @testWearer
    asl a
@testWearer:
    bit #$40
    bne @canUse
@cannotUse:
    lda #$00
    rtl
@weaponRing:
    rep #$30
    .a16
    .i16
    lda a:equipSlotPtr
    and #$FE00
    tax
    sep #$20
    .a8
    lda f:$7E0000+Actor::status+1,x
    and #.hibyte($FFFF ^ (STATUS_TRANSFORMED|STATUS_MOOGLE|STATUS_POISONED))
    bne @cannotUse
@canUse:
    lda #$01
    rtl

; Out: zero flag clear when armour byte 0 bit 7 of item A is set (BIT immediate; N is not
; affected): the piece cannot be taken off or discarded (RingMenu_Discard,
; RingMenu_UnequipAndDiscard).
Armor_IsUnremovable:
    sep #$30
    .a8
    .i8
    jsl Armor_GetEquipFlags
    bit #$80
    rts

; Out: A = (armour byte 0 & $80) | (byte 5 & $E0) >> 1 for armour A & $3F: bit 7 the
; byte-0 flag, bits 6-4 which of characters 0-2 can wear it. Far (RTL); preserves P.
Armor_GetEquipFlags:
@armorTimes2 = $01                      ; stack: armour * 2: + armour * 8 is the Stats_Armor record offset (10 bytes each)
@usableBit = $01                        ; stack: bit 7 of the armour's first stat byte
    php
    rep #$30
    .a16
    .i16
    and #$003F
    asl a
    pha
    asl a
    asl a
    clc
    adc @armorTimes2,s
    tax
    pla
    sep #$20
    .a8
    lda f:Stats_Armor,x
    and #$80
    pha
    lda f:Stats_Armor+5,x
    and #$E0
    lsr a
    ora @usableBit,s
    tax
    pla
    txa
    plp
    rtl

; Recalculates character X's stats (Stub_Stats_Recalculate, DB = $7E) and caps aiChargeLevel
; of the character at its weaponLevel. In: X = character * $200. Preserves P, DB.
Equip_RecalculateStats:
    php
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    phx
    jsl Stub_Stats_Recalculate
    plx
    txa
    xba
    lsr a
    and #$0003
    tay
    sep #$20
    .a8
    lda a:.loword(aiChargeLevel),y
    cmp f:actors+Actor::weaponLevel,x
    bcc @done
    lda f:actors+Actor::weaponLevel,x
    sta a:.loword(aiChargeLevel),y
@done:
    plb
    plp
    rts

; Out: A = item in equipment slot X (actor + $1E0-$1E3); slot $1E3 reads weapon
; instead when attackRecord >= $F1. Preserves X, P.
Equip_GetSlotItem:
    phx
    php
    rep #$30
    .a16
    .i16
    txa
    and #$067F
    tax
    sep #$20
    .a8
    cmp #$63
    bne @readArmor
    lda f:actors+Actor::armor-$60,x
    cmp #$F1
    bcc @done
    lda f:actors+Actor::weapon-$63,x
    bra @done
@readArmor:
    lda f:actors+Actor::armor-$60,x
@done:
    rep #$20
    .a16
    and #$00FF
    plp
    plx
    rts

; Writes item A into equipment slot X (as Equip_GetSlotItem; attackRecord below $F1 is
; written together with weapon). Preserves X, P.
Equip_SetSlotItem:
@itemId = $01                           ; stack: A at entry (low byte)
    phx
    php
    rep #$30
    .a16
    .i16
    pha
    txa
    and #$067F
    tax
    sep #$20
    .a8
    cmp #$63
    bne @writeArmor
    lda f:actors+Actor::armor-$60,x
    cmp #$F1
    bcc @writeBoth
    lda @itemId,s
    sta f:actors+Actor::weapon-$63,x
    bra @done
@writeBoth:
    lda @itemId,s
    sta f:actors+Actor::armor-$60,x
    sta f:actors+Actor::weapon-$63,x
    bra @done
@writeArmor:
    lda @itemId,s
    sta f:actors+Actor::armor-$60,x
@done:
    rep #$30
    .a16
    pla
    plp
    plx
    rts
