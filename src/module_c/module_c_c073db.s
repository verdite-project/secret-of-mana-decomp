; module_c/module_c_c073db.s
; C0:73DB-C0:8000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export RingMenu_SelectSetting, RingMenu_SelectWeapon, RingMenu_SelectEquipment
.export RingMenu_RefuseEquip, RingMenu_GetTargetResult, Inventory_AdjustItemCount
.export RingMenu_ClearHighlight, RingMenu_HideMarkerSprites, RingMenu_MarkSelectedEntry
.export Equip_CanCharacterUse, Armor_GetEquipFlags, Shop_Confirm, Shop_GetForgeWeapon
.export Shop_AdjustPrice

; Settings ring: entry 0 enters the equipment rings (when Inventory_HasEntries finds
; armour), entry 1 picks an enemy target and stores it in the character's aiTargetA (then
; Ai_CallReactionFar with A = 0), entries 2-6 open Menu_RunScreen with mode = entry - 1
; (status, item pages, action grid, controller edit, window edit; menuResultKind $C0);
; that path reloads S from ringSavedStack and leaves RingMenu_Run directly.
RingMenu_SelectSetting:
    sep #$20
    .a8
    .i16
    ldx #$19FD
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
    beq @loc_C07450
    jsl RingMenu_SoundConfirm
    jsl RingMenu_HideSprites
    jsr RingMenu_ResetResult
    sep #$20
    .a8
    lda #$08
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
    beq @loc_C07450
    jsl Target_Choose
    beq @loc_C07453
    jmp RingMenu_CancelSelection
@loc_C07450:
    jmp RingMenu_Refuse
@loc_C07453:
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
    lda #$01C0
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
; picked entry] (classes from RingMenu_ClassifyOwner).
RingMenu_SelectEquipment:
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
    adc #$E180
    clc
    adc $01,s
    sta a:equipSlotPtr
    pla
    stx a:ringTemp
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
    adc $01,s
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
    bne @loc_C074E1
    lda #$00
    cpy a:ringCharacter
    beq @loc_C074E1
    inc a
@loc_C074E1:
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
    ora $01,s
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
    cmp #$03
    beq RingMenu_CancelEquip
    lda a:ringCharacter
    jsr Inventory_ClearOwnedEntry
    ldx a:equipSlotPtr
    lda a:ringArgY
    jsr Equip_SetSlotItem

RingMenu_FinishEquip:
    jsr RingMenu_ApplyEquipChange
    sep #$20
    .a8
    lda #$42
    trb a:ringModeFlags
    rts

; Refuse sound, then RingMenu_CancelEquip.
RingMenu_RefuseEquip:
    jsl RingMenu_SoundRefuse

; Ends the pick without a change (highlight cleared, result reset).
RingMenu_CancelEquip:
    jsr RingMenu_ClearHighlight
    jmp RingMenu_EndEquipAndReset

; menuResultCharacters = ringCharacter (unless no result kind) and Equip_ApplyWeaponType.
RingMenu_RecordEquipChange:
    lda a:menuResultKind
    bmi RingMenu_ApplyEquipChange
    lda a:ringCharacter
    sta a:menuResultCharacters
    jsr Equip_ApplyWeaponType
    bra RingMenu_ApplyEquipChange

; Discards the inventory entry (Inventory_RemoveEntry) unless the piece in equipSlotPtr
; is unremovable.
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
    bne @loc_C075D0
    lda a:pickedCursor
    jsr RingMenu_GetInventoryEntry
@loc_C075D0:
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
; refreshes the ring, menuResultCharacters = character bit.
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
    bne @loc_C075FE
    inc a
@loc_C075FE:
    sta a:menuResultCharacters

RingMenu_EndEquipAction:
    sep #$20
    .a8
    lda a:menuResultKind
    cmp #$02
    beq loc_C0760D

RingMenu_EndEquipAndReset:
    jsr RingMenu_ResetResult

loc_C0760D:
    sep #$20
    .a8
    lda #$40
    trb a:ringModeFlags
    lda #$02
    tsb a:ringModeFlags
    rts

; Refreshes the ring after an equipment change: help line, highlight and markers cleared,
; owners re-read (RingMenu_RefreshOwners), one frame drawn.
RingMenu_RefreshAfterEquip:
    sep #$20
    .a8
    lda #$04
    tsb a:ringFlags
    lda #$02
    tsb a:ringModeFlags
    jsr RingMenu_ClearHighlight
    jsr RingMenu_ClearMarkers
    jsr RingMenu_RefreshOwners
    jsr RingMenu_WaitFrame
    jmp RingMenu_Animate

; inventoryEntry = list offset of entry A (A + ringFirstEntry, wrapped; on the weapon ring
; counts owned weapon types). In: ringTemp = list start.
RingMenu_GetInventoryEntry:
    sep #$20
    .a8
    rep #$10
    .i16
    phx
    clc
    adc a:ringFirstEntry
    tax
    cmp a:ringEntryCount
    bcc @loc_C07651
    sec
    sbc a:ringEntryCount
    tax
    lda a:ringIndex
    cmp #$04
    bcc @loc_C07651
    inx
@loc_C07651:
    lda a:ringIndex
    cmp #$03
    bne @loc_C0767C
    phx
    sep #$10
    .i8
    txy
    rep #$10
    .i16
    ldx a:equipListEntry
@loc_C07661:
    lda f:inventoryHead-$24,x
    inx
    cmp #$FF
    beq @loc_C07661
    dey
    bpl @loc_C07661
    dex
    rep #$20
    .a16
    txa
    sec
    sbc a:ringTemp
    sta $01,s
    sep #$20
    .a8
    plx
    bra @loc_C0768A
@loc_C0767C:
    cmp #$04
    bcc @loc_C0768A
    txa
    inc a
    cmp a:ringEntryCount
    bne @loc_C0768A
    ldx #$0000
@loc_C0768A:
    txa
    rep #$30
    .a16
    and #$00FF
    clc
    adc a:ringTemp
    sta a:inventoryEntry
    plx
    rts

; Copies byte 0 (weapon type) of the weapon record of the item in slot X to actor
; weaponType and clears attackElement and saberHits (a saber ends when weapons change).
Equip_ApplyWeaponType:
    jsr Equip_GetSlotItem
    rep #$30
    .a16
    .i16
    asl a
    asl a
    pha
    asl a
    clc
    adc $01,s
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

; Finds the inventory entry worn by character A in the list of the ring (ringArgX ..
; 11 entries, 8 on the weapon ring); clears its owner bits when ringTemp is non-zero.
; Out: X = offset of the entry.
Inventory_FindOwnedEntry:
    php
    sep #$30
    .a8
    .i8
    bra loc_C076D5

; As Inventory_FindOwnedEntry with ringTemp = 1 (always clears the owner).
Inventory_ClearOwnedEntry:
    php
    sep #$30
    .a8
    .i8
    stz a:ringTemp
    inc a:ringTemp

loc_C076D5:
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
    cmp #$03
    bne @loc_C076EF
    ldy #$08
@loc_C076EF:
    lda f:inventoryHead-$24,x
    cmp #$FF
    beq @loc_C076FD
    and #$C0
    cmp $01,s
    beq @loc_C07703
@loc_C076FD:
    inx
    dey
    bne @loc_C076EF
    bra @loc_C07712
@loc_C07703:
    lda a:ringTemp
    beq @loc_C07712
    lda f:inventoryHead-$24,x
    and #$3F
    sta f:inventoryHead-$24,x
@loc_C07712:
    pla
    plp
    rts

; Other's then other's: the same entry twice takes it from its owner (the own entry of
; ringCharacter becomes the pick and the two are swapped).
RingMenu_SwapWithOwnEntry:
    sep #$30
    .a8
    .i8
    lda a:pickedCursor
    cmp a:ringCursor
    bne loc_C0777D
    ldy a:ringEntryCount
    ldx #$00
    lda a:ringCharacter
    inc a
@loc_C07728:
    cmp a:ringEntryFlags,x
    beq loc_C07735
    inx
    inx
    dey
    bne @loc_C07728

loc_C07732:
    jmp RingMenu_CancelEquip

loc_C07735:
    txa
    lsr a
    sta a:pickedCursor

; Swaps the pieces of two characters (picked entry and entry under the cursor): exchanges
; the items in their slots and the owner bits, then animates the swap. Weapons are not
; swapped while either character has actor byte $1C set.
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
    stz a:ringTemp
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
    cmp #$02
    bne loc_C0777F
    lda f:actors+Actor::actionKind,x
    bne loc_C0777D
    ldx a:esPickedOwner
    lda f:actors+Actor::actionKind,x
    beq loc_C0777F

loc_C0777D:
    bra loc_C07732

loc_C0777F:
    rep #$30
    .a16
    .i16
    inc a:ringTemp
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
    bne @loc_C077D2
    inc a
@loc_C077D2:
    sta a:menuResultCharacters
    lda a:esCursorOwner+1
    bne @loc_C077DB
    inc a
@loc_C077DB:
    ora a:menuResultCharacters
    sta a:menuResultCharacters
    jsr RingMenu_RefreshAfterEquip
    jmp RingMenu_EndEquipAction

; Writes owner bits (character of A + 1) into the inventory byte at Y unless the item is 21.
Inventory_SetOwner:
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
    bne @loc_C07801
    lda a:ringIndex
    cmp #$03
    bne @loc_C0781B
@loc_C07801:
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
    ora $01,s
    sta $01,s
    pla
    sta f:inventoryHead-$24,x
@loc_C0781B:
    rep #$30
    .a16
    rts

; Stores item A in the slot of the character of X; an item the character cannot use is
; replaced by 21; then copies the weapon type and recalculates the character.
Equip_StoreForCharacter:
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
    bne @loc_C0783E
    sep #$20
    .a8
    lda a:ringIndex
    cmp #$03
    beq @loc_C0783E
    rep #$30
    .a16
    lda #$0015
    sta $01,s
@loc_C0783E:
    rep #$30
    pla
    plx
    sep #$20
    .a8
    and #$7F
    jsr Equip_SetSlotItem
    phx
    lda a:ringIndex
    cmp #$03
    bne @loc_C0785B
    rep #$20
    .a16
    txa
    ora #$E180
    tax
    jsr Equip_ApplyWeaponType
@loc_C0785B:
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
    beq @loc_C07897
    and #$0E00
    xba
    lsr a
    sep #$20
    .a8
    sta a:menuResultTarget
    rep #$20
    .a16
    rts
@loc_C07897:
    sep #$20
    .a8
    lda #$00
    ldx a:targetCandidates
    beq @loc_C078A2
    ora #$01
@loc_C078A2:
    ldx a:targetCandidates+2
    beq @loc_C078A9
    ora #$02
@loc_C078A9:
    ldx a:targetCandidates+4
    beq @loc_C078B0
    ora #$04
@loc_C078B0:
    ora #$20
    tax
    lda a:menuTargeting
    bpl @loc_C078BD
    txa
    and #$07
    ora #$40
@loc_C078BD:
    sta a:menuResultTarget
    rep #$20
    .a16
    rts

; Changes an item count. In: X = slot in inventoryItems, A bit 7 set = minus one, else
; plus one. A slot whose count reaches 0 is removed (the list moves up, $FF at the end,
; ringCursors item cursor adjusted). Far (RTL); preserves P.
Inventory_AdjustItemCount:
    php
    sep #$30
    .a8
    .i8
    ldy #$20
    ora #$00
    bpl @loc_C078CE
    ldy #$E0
@loc_C078CE:
    phy
    lda f:inventoryItems,x
    tay
    clc
    adc $01,s
    and #$E0
    sta $01,s
    tya
    and #$1F
    ora $01,s
    sta f:inventoryItems,x
    and #$E0
    bne @loc_C07905
@removeSlot:
    cpx #$0B
    bcs @loc_C078F7
    lda f:inventoryItems+1,x
    sta f:inventoryItems,x
    inx
    bra @removeSlot
@loc_C078F7:
    lda #$FF
    sta f:inventoryItems,x
    dec a:ringCursors
    bpl @loc_C07905
    stz a:ringCursors
@loc_C07905:
    ply
    plp
    rtl

; Clears the highlight (bit 7 of state) of all 12 entry records.
RingMenu_ClearHighlight:
    rep #$30
    .a16
    .i16
    ldx #$0000
@loc_C0790D:
    lda a:ringEntrySprites,x
    and #$FF7F
    sta a:ringEntrySprites,x
    txa
    clc
    adc #$0010
    tax
    cpx #$00C0
    bcc @loc_C0790D
    rts

; Clears the first two entry records and hides the marker sprites.
RingMenu_ClearMarkers:
    rep #$30
    .a16
    .i16
    ldx #$0000
@loc_C07927:
    lda #$0000
    sta a:ringEntrySprites,x
    txa
    clc
    adc #$0010
    tax
    cpx #$001C
    bcc @loc_C07927
    jsl RingMenu_HideMarkerSprites
    rts

; Hides OAM entries 11-13 (the owner markers): x 0, y $E8. Far (RTL), A 16-bit.
RingMenu_HideMarkerSprites:
    .a16
    lda #$E800
    sta a:oamBuffer+44
    sta a:oamBuffer+48
    sta a:oamBuffer+52
    rtl

; Highlights the entry at ringCursor. Out: A = owner - 1 from ringEntryFlags, $FE for the
; discard entry (RingMenu_Entries last word).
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
    cmp f:data_D8FF16
    bne @loc_C0796F
    ldy #$FE
@loc_C0796F:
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
    cpy #$0003
    beq @loc_C07999
    dec a
@loc_C07999:
    pha
    lda f:inventoryHead-$24,x
    jsl RingMenu_SetEntryOwnerFar
    inx
    pla
    dec a
    bne @loc_C07999
    ldx #$18C0
    ldy #$0000
    lda a:ringEntryCount
    and #$00FF
@loc_C079B3:
    pha
    jsr RingMenu_SetOwnerMarker
    txa
    clc
    adc #$0010
    tax
    pla
    iny
    dec a
    bne @loc_C079B3
    pla
    sta a:equipSlotPtr
    rts

; Out: A = 1 when character Y may use item A (armour: wearer bits of Armor_GetEquipFlags;
; weapon ring: status bits $C700 of the character's actor clear), else 0. Far (RTL).
Equip_CanCharacterUse:
    sep #$30
    .a8
    .i8
    ldx a:ringIndex
    cpx #$03
    beq @loc_C079E3
    jsl Armor_GetEquipFlags
    dey
    bmi @loc_C079DC
    asl a
    dey
    bmi @loc_C079DC
    asl a
@loc_C079DC:
    bit #$40
    bne @loc_C079F6
@loc_C079E0:
    lda #$00
    rtl
@loc_C079E3:
    rep #$30
    .a16
    .i16
    lda a:equipSlotPtr
    and #$FE00
    tax
    sep #$20
    .a8
    lda f:$7E0000+Actor::status+1,x
    and #$C7
    bne @loc_C079E0
@loc_C079F6:
    lda #$01
    rtl

; Out: minus flag = armour byte 0 bit 7 of item A; when set the piece cannot be taken
; off or discarded (RingMenu_Discard, RingMenu_UnequipAndDiscard).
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
    adc $01,s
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
    ora $01,s
    tax
    pla
    txa
    plp
    rtl

; Recalculates character X's stats (Stats_Recalculate via C0:0036) and caps aiChargeLevel
; of the character at its weaponLevel. In: X = character * $200.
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
    bcc @loc_C07A51
    lda f:actors+Actor::weaponLevel,x
    sta a:.loword(aiChargeLevel),y
@loc_C07A51:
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
    bne @loc_C07A71
    lda f:actors+Actor::armor-$60,x
    cmp #$F1
    bcc @loc_C07A75
    lda f:actors+Actor::weapon-$63,x
    bra @loc_C07A75
@loc_C07A71:
    lda f:actors+Actor::armor-$60,x
@loc_C07A75:
    rep #$20
    .a16
    and #$00FF
    plp
    plx
    rts

; Writes item A into equipment slot X (as Equip_GetSlotItem; attackRecord below $F1 is
; written together with weapon). Preserves X, P.
Equip_SetSlotItem:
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
    bne @loc_C07AA9
    lda f:actors+Actor::armor-$60,x
    cmp #$F1
    bcc @loc_C07A9D
    lda $01,s
    sta f:actors+Actor::weapon-$63,x
    bra @loc_C07AAF
@loc_C07A9D:
    lda $01,s
    sta f:actors+Actor::armor-$60,x
    sta f:actors+Actor::weapon-$63,x
    bra @loc_C07AAF
@loc_C07AA9:
    lda $01,s
    sta f:actors+Actor::armor-$60,x
@loc_C07AAF:
    rep #$30
    .a16
    pla
    plp
    plx
    rts

; Shop selection with B: confirm sound, ringResultFlags bit 6, then the handler of
; shopMode (Shop_ConfirmHandlers: buy, sell, forge).
Shop_Confirm:
    jsl RingMenu_SoundConfirm
    sep #$30
    .a8
    .i8
    lda #$40
    tsb a:ringResultFlags
    lda a:shopMode
    dec a
    asl a
    tax
    rep #$30
    .a16
    .i16
    jmp (.loword(Shop_ConfirmHandlers),x)

Shop_ConfirmHandlers:
    .addr .loword(Shop_Buy)
    .addr .loword(Shop_Sell)
    .addr .loword(Shop_Forge)

; Buy: asks for confirmation, checks the price against gold ("not enough"), adds the
; item ("can't carry any more"), pays, plays the paid sound and says "Thank you".
Shop_Buy:
    jsr Shop_AskConfirm
    bne loc_C07B0C
    rep #$30
    .a16
    .i16
    lda a:ringCursor
    and #$00FF
    clc
    adc a:shopListPtr
    tax
    lda f:$D80000,x
    jsr Shop_CheckItemPrice
    cpx #$0000
    bne Shop_RefuseNoGold
    jsr Shop_GiveItem
    bne Shop_RefuseNoRoom
    jsr Gold_SubtractPrice

Shop_FinishDeal:
    jsr Shop_PlayPaidSound
    .i16
    ldx #$FE20
    jmp Shop_ShowMessage

; Paid: sound $2C and the gold window shown twice (RingMenu_ShowGold).
Shop_PlayPaidSound:
    jsl RingMenu_SoundPaid
    jsl RingMenu_ShowGold
    jsl RingMenu_ShowGold

loc_C07B0C:
    rts

Shop_RefuseNoGold:
    .i16
    ldx #$FE2D
    bra Shop_RefuseWithMessage

Shop_RefuseNoRoom:
    .i16
    ldx #$FE49
    bra Shop_RefuseWithMessage

; Sell: asks for confirmation, prices the selected inventory entry (Shop_GetPrice of the
; shop id: armour + $7B, item + $BA; $FFFF = "not interested"), removes it, adds the
; gold, and closes the shop when nothing is left to sell.
Shop_Sell:
    jsr Shop_AskConfirm
    bne loc_C07B0C
    jsl RingMenu_GetInventoryList
    rep #$30
    .a16
    .i16
    cpx #$0054
    bne @loc_C07B2A
    ldx #$0048
@loc_C07B2A:
    stx a:ringArgY
    sty a:irListOffset
    phx
    jsl RingMenu_GetSelectedIndex
    rep #$20
    and #$00FF
    clc
    adc $01,s
    plx
    tax
    stx a:ringArgX
    sep #$20
    .a8
    lda f:inventoryHead-$24,x
    and #$3F
    clc
    adc #$7B
    cpx #$0048
    bcc @loc_C07B5B
    lda f:inventoryHead-$24,x
    and #$1F
    clc
    adc #$BA
@loc_C07B5B:
    rep #$30
    .a16
    jsr Shop_GetPrice
    cmp #$FFFF
    beq @loc_C07B7A
    jsr Shop_RemoveSoldItem
    bne @loc_C07B7A
    jsr Gold_AddPrice
    jsl Inventory_HasEntries
    beq @loc_C07B76
    jmp Shop_FinishDeal
@loc_C07B76:
    stz a:ringRunning
    rts
@loc_C07B7A:
    ldx #$FE65

Shop_RefuseWithMessage:
    jsl RingMenu_SoundRefuse

; Tail jump to Shop_ShowMessage.
Shop_ShowMessageNear:
    jmp Shop_ShowMessage

Shop_RefuseForgeNoGold:
    .i16
    ldx #$FE96
    bra Shop_RefuseWithMessage

Shop_RefuseForgeNoOrb:
    rep #$30
    .a16
    .i16
    ldx #$FEB5
    bra Shop_RefuseWithMessage

Shop_RefuseForgeMaxed:
    .i16
    ldx #$FED1
    bra Shop_RefuseWithMessage

; Forge: the weapon under the cursor must be below level 8 ("forged to its best") and
; below its limit in event flags $B8+ ("need more Energy Orb"); the cost from the upgrade
; table (D8:[FB82] + 2 * level) must be affordable. Raises the level (event flags $B0+)
; and the grade in weaponGrades, refits the owner's weapon, pays, "Let's forge it".
Shop_Forge:
    jsr Shop_AskConfirm
    beq @loc_C07B9B
    rts
@loc_C07B9B:
    rep #$30
    .a16
    .i16
    jsl Shop_GetForgeWeapon
    sep #$20
    .a8
    rep #$10
    lda f:eventFlags+176,x
    cmp #$08
    bcs Shop_RefuseForgeMaxed
    cmp f:eventFlags+184,x
    bcs Shop_RefuseForgeNoOrb
    rep #$30
    .a16
    lda a:menuTargeting
    and #$00FF
    asl a
    clc
    adc f:Shop_Data+2
    tax
    lda f:$D80000,x
    sta a:spPrice
    jsr Shop_CheckGold
    cpx #$0000
    bne Shop_RefuseForgeNoGold
    sep #$30
    .a8
    .i8
    ldx a:menuSpellCost
    lda f:eventFlags+176,x
    inc a
    sta f:eventFlags+176,x
    lda #MENU_RESULT_EQUIPMENT
    sta a:menuResultKind
    lda a:ringCharacter
    sta a:menuResultCharacters
    rep #$10
    .i16
    ldx a:ringArgX
    lda f:inventoryHead-$24,x
    inc a
    sta f:inventoryHead-$24,x
    bit #$C0
    beq @loc_C07C28
    rep #$20
    .a16
    and #$00C0
    pha
    txa
    sec
    sbc #$0054
    tay
    jsl Inventory_GetWeaponId
    sta a:ringSelectedId
    pla
    asl a
    asl a
    sec
    sbc #$0100
    and #$0300
    asl a
    tax
    sep #$20
    .a8
    lda a:ringSelectedId
    sta f:actors+Actor::weapon,x
    jsl Stub_Stats_Recalculate
@loc_C07C28:
    jsr Gold_SubtractPrice
    jsr Shop_PlayPaidSound
    sep #$20
    lda #$80
    tsb a:ringResultFlags
    rep #$30
    .a16
    ldx #$FE7E
    jsr Shop_ShowMessage
    jsl RingMenu_GetSelectedIndex
    sep #$20
    .a8
    sta a:ringSubIndex
    jsr RingMenu_LeaveSpellListAndReopen
    jmp RingMenu_AnimateUntilIdle

; For the forge: inventoryEntry-style offset of the n-th owned weapon type (n = cursor) in
; ringArgX, menuTargeting = its grade, menuSpellCost = its type. Far (RTL).
Shop_GetForgeWeapon:
    jsl RingMenu_GetSelectedIndex
    rep #$30
    .a16
    .i16
    and #$00FF
    tay
    ldx #$0054
    sep #$20
    .a8
@loc_C07C5B:
    lda f:inventoryHead-$24,x
    inx
    cmp #$FF
    beq @loc_C07C5B
    dey
    bpl @loc_C07C5B
    dex
    stx a:ringArgX
    sep #$30
    .i8
    and #$3F
    sta a:menuTargeting
    txa
    sec
    sbc #$54
    tax
    stx a:menuSpellCost
    rtl

; Shop_GetPrice of item A, then Shop_CheckGold. Out: X = 1 when gold is short.
Shop_CheckItemPrice:
    rep #$30
    .a16
    .i16
    pha
    jsr Shop_GetPrice
    jsr Shop_CheckGold
    pla
    rts

; Out: X = 1 when the 24-bit gold is below the price on the stack (A), else 0.
Shop_CheckGold:
    rep #$30
    .a16
    .i16
    pha
    ldx #$0000
    lda f:gold
    sec
    sbc $01,s
    bcs @loc_C07CA1
    sep #$20
    .a8
    lda f:gold+2
    dec a
    cmp #$FF
    bne @loc_C07CA1
    inx
@loc_C07CA1:
    rep #$30
    .a16
    pla
    rts

; Price of a shop item id (A, 8-bit significant): the price group of D8:FB84 whose first
; id <= A, then the word of its price table; adjusted by Shop_AdjustPrice. Out: A.
Shop_GetPrice:
    rep #$30
    .a16
    .i16
    and #$00FF
    ldx #.loword(Shop_Data+4)
@loc_C07CAD:
    cmp f:$D80000,x
    bcs @loc_C07CBB
    inx
    inx
    inx
    inx
    inx
    inx
    bra @loc_C07CAD
@loc_C07CBB:
    sec
    sbc f:$D80000,x
    asl a
    pha
    lda f:$D80004,x
    clc
    adc $01,s
    tax
    pla
    lda f:$D80000,x
    jsl Shop_AdjustPrice
    rts

; Adjusts a price A ($FFFF kept): buying doubles it when shopkeeperType is $99; selling
; gives price / 3 * 2. Out: A and 7E:1822. Far (RTL).
Shop_AdjustPrice:
    sta a:spPrice
    tay
    .a16
    cmp #$FFFF
    beq @loc_C07D07
    sep #$20
    .a8
    lda a:shopMode
    dec a
    bne @loc_C07CF3
    lda #$99
    cmp a:shopkeeperType
    bne @loc_C07D07
    rep #$20
    .a16
    asl a:spPrice
    bra @loc_C07D07
@loc_C07CF3:
    sep #$20
    .a8
    dec a
    bne @loc_C07D07
    lda #$03
    jsl Math_Divide
    rep #$20
    .a16
    lda a:RDDIVL
    asl a
    sta a:spPrice
@loc_C07D07:
    rep #$20
    lda a:spPrice
    rtl

; gold -= 7E:1822 (24-bit, no check).
Gold_SubtractPrice:
    rep #$30
    .a16
    .i16
    lda a:spPrice
    pha
    ldx #$0000
    lda f:gold
    sec
    sbc $01,s
    php
    sta f:gold
    plp
    bcs @loc_C07D30
    sep #$20
    .a8
    lda f:gold+2
    dec a
    sta f:gold+2
@loc_C07D30:
    rep #$30
    .a16
    pla
    rts

; gold += 7E:1822, clamped to 9,999,999.
Gold_AddPrice:
    rep #$30
    .a16
    .i16
    lda a:spPrice
    pha
    ldx #$0000
    lda f:gold
    clc
    adc $01,s
    php
    sta f:gold
    plp
    bcc @loc_C07D57
    sep #$20
    .a8
    lda f:gold+2
    inc a
    sta f:gold+2
@loc_C07D57:
    sep #$20
    lda f:gold+2
    cmp #$98
    bcc @loc_C07D7F
    bne @loc_C07D6E
    rep #$20
    .a16
    lda f:gold
    cmp #$967F
    bcc @loc_C07D7F
@loc_C07D6E:
    sep #$20
    .a8
    lda #$98
    sta f:gold+2
    rep #$20
    .a16
    lda #$967F
    sta f:gold
@loc_C07D7F:
    rep #$30
    pla
    rts

; Converts shop id A (armour $7B+, items $BA+) to an inventory item and adds it
; (Inventory_AddItem). Out: A = event flag $0F (0 = stored), flag cleared.
Shop_GiveItem:
    rep #$30
    .a16
    .i16
    and #$00FF
    sec
    sbc #$007B
    cmp #$003F
    bcc @loc_C07D99
    sec
    sbc #$003F
    clc
    adc #$0040
@loc_C07D99:
    jsl Stub_Inventory_AddItem
    sep #$20
    .a8
    lda f:eventFlags+15
    pha
    lda #$00
    sta f:eventFlags+15
    pla
    rep #$20
    .a16
    and #$00FF
    rts

; Removes one of the sold entry inventoryEntry: an item stack loses one (removed at 0);
; worn armour is replaced by 21 on its owner first. Out: A = 0.
Shop_RemoveSoldItem:
    rep #$30
    .a16
    .i16
    ldy #$000B
    ldx a:ringArgX
    lda f:inventoryHead-$24,x
    cpx #$0048
    bcc @loc_C07DD4
    sep #$20
    .a8
    sec
    sbc #$20
    sta f:inventoryHead-$24,x
    and #$F0
    bne Inventory_ReturnZero
    ldy #$000C
    bra @loc_C07E01
@loc_C07DD4:
    sep #$20
    bit #$C0
    beq @loc_C07E01
    sec
    sbc #$40
    rep #$20
    .a16
    phx
    phy
    and #$00C0
    asl a
    asl a
    asl a
    clc
    adc a:irListOffset
    tax
    sep #$20
    .a8
    lda #$15
    sta f:actors+Actor::armor-$60,x
    rep #$20
    .a16
    txa
    and #$0600
    tax
    jsl Stub_Stats_Recalculate
    ply
    plx
@loc_C07E01:
    sep #$20
    .a8
    lda #$40
    trb a:ringResultFlags
    rep #$30
    .a16
    tya
    clc
    adc a:ringArgY
    sta a:irEndOffset

; Removes the inventory byte at X by moving the following ones up to 7E:1851, $FF last.
Inventory_RemoveEntry:
    sep #$20
    .a8
    inx
    lda f:inventoryHead-$24,x
    cpx a:irEndOffset
    beq @loc_C07E24
    sta f:inventoryHead-$25,x
    bra Inventory_RemoveEntry
@loc_C07E24:
    lda #$FF
    sta f:inventoryHead-$25,x

Inventory_ReturnZero:
    rep #$20
    .a16
    lda #$0000
    rts

; Asks "Okay?" and waits: B returns with the zero flag set (yes), Y with it clear (no).
Shop_AskConfirm:
    sep #$20
    .a8
    lda #$40
    tsb a:ringModeFlags
    jsr RingMenu_MarkSelectedEntry
    sep #$20
    lda #$80
    tsb a:ringResultFlags
    rep #$30
    .a16
    .i16
    ldx #$FEEC
    jsr Shop_ShowMessageNear
    sep #$20
    .a8
    lda #$80
    trb a:ringResultFlags
@loc_C07E50:
    sep #$20
    lda a:ringPad+1
    cmp #$80
    beq @loc_C07E70
    cmp #$40
    beq @loc_C07E62
    jsr Shop_NextFrame
    bra @loc_C07E50
@loc_C07E62:
    sep #$20
    lda #$02
    tsb a:ringModeFlags
    jsr RingMenu_RequestTextRedraw
    sep #$20
    lda #$01
@loc_C07E70:
    php
    jsr RingMenu_ClearHighlight
    jsr Shop_NextFrame
    sep #$20
    lda #$40
    trb a:ringModeFlags
    plp
    rts

; One frame (RingMenu_NextFrame, the ring animation while a pick is pending). Out: A = ringPad.
Shop_NextFrame:
    jsr RingMenu_NextFrame
    sep #$20
    .a8
    lda #$40
    bit a:ringModeFlags
    beq @loc_C07E8F
    jsr RingMenu_Animate
@loc_C07E8F:
    rep #$20
    .a16
    lda a:ringPad
    rts

; Shows message X (bank D9) in the one-line window and waits for the buttons to be
; released and pressed again; then redraws the help line unless ringResultFlags bit 7.
Shop_ShowMessage:
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda #$01
    bit a:dialogueRequests
    beq @loc_C07EA6
    phx
    jsl Jump_Dialogue_ResetState
    plx
@loc_C07EA6:
    lda #$D9
    sta a:textStreamPtr+2
    stx a:textStreamPtr
    jsl Jump_Dialogue_UpdateSingleLine
    jsl RingMenu_WaitDialogue
@loc_C07EB6:
    rep #$30
    .a16
    jsl RingMenu_WaitDialogue
    jsr Shop_NextFrame
    bit #$CFC0
    bne @loc_C07EB6
@loc_C07EC4:
    jsr Shop_NextFrame
    bit #$CFC0
    beq @loc_C07EC4
    sep #$20
    .a8
    lda #$80
    bit a:ringResultFlags
    bne loc_C07EDE

; Requests a help line redraw (ringFlags bit 2) and waits for the dialogue engine.
RingMenu_RequestTextRedraw:
    .a8
    lda #$04
    tsb a:ringFlags
    jsl RingMenu_WaitDialogue

loc_C07EDE:
    rts
    ; C0:7EDF-8000: unreachable leftovers (fragments of Shop_RemoveSoldItem / Shop_ShowMessage).
    .incbin "rom/C07EDF.bin"
