; ringmenu/entries.s
; D0:CEDF-D0:D822
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export RingMenu_SoundCursor, RingMenu_SoundRefuse, RingMenu_SoundConfirm, RingMenu_SoundRotate
.export RingMenu_SoundSwitchRing, RingMenu_SoundSwitchRingBack, RingMenu_SoundPaid
.export RingMenu_SoundSwapStart, RingMenu_SoundSwapEnd, RingMenu_SoundAccept, RingMenu_LoadEntries
.export Magic_FindSpiritOfSlot1, Magic_FindSpiritOfSlot2, RingMenu_GetEntryItemId
.export RingMenu_SetEntryOwnerFar, RingMenu_ClearEntryFlags, RingMenu_UpdateHelpText
.export RingMenu_OpenTextWindow, RingMenu_ShowGold, RingMenu_CloseTextWindow, RingMenu_PrintText
.export RingMenu_WaitDialogue, Math_Divide, RingMenu_AppendDigit

; Plays sound effect A (sound command 2, operands A, $0F, 0), then PLP / PLA / RTL: the
; tail of RingMenu_SoundCursor and its nine siblings, which push A and P first.
; M/X: the closing pla runs with the caller's widths restored by plp (runtime: every combination).
RingMenu_PlaySound:
    sep #$20
    .a8
    sta a:soundOperands
    lda #SOUND_CMD_PLAY_SFX
    sta a:soundCommand
    lda #$0F
    sta a:soundOperands+1
    stz a:soundOperands+2
    jsl Sound_Command
    plp
    pla
    rtl

; Sound $0C (cursor). Far; preserves A and P.
RingMenu_SoundCursor:
    pha
    php
    sep #$20
    .a8
    lda #$0C
    bra RingMenu_PlaySound

; Sound $0D (refused / cancel). Far; preserves A and P.
; M/X: pha/php run with the caller's widths (runtime: 16- and 8-bit A); RingMenu_PlaySound undoes them.
RingMenu_SoundRefuse:
    pha
    php
    sep #$20
    .a8
    lda #$0D
    bra RingMenu_PlaySound

; Sound $0E (confirm). Far; preserves A and P.
; M/X: pha/php run with the caller's widths (runtime: 16- and 8-bit A); RingMenu_PlaySound undoes them.
RingMenu_SoundConfirm:
    pha
    php
    sep #$20
    .a8
    lda #$0E
    bra RingMenu_PlaySound

; Sound $29, played at the end of each rotation step. Far.
RingMenu_SoundRotate:
    pha
    php
    sep #$20
    .a8
    lda #$29
    bra RingMenu_PlaySound

; Sound $2A, ring switch. Far.
; M/X: pha/php run with the caller's widths (runtime: 16- and 8-bit A); RingMenu_PlaySound undoes them.
RingMenu_SoundSwitchRing:
    pha
    php
    sep #$20
    .a8
    lda #$2A
    bra RingMenu_PlaySound

; Sound $2B, ring switch while ringAnimState is 3 (RingMenu_PlaySwitchSound). Far; preserves A and P.
RingMenu_SoundSwitchRingBack:
    pha
    php
    sep #$20
    .a8
    lda #$2B
    bra RingMenu_PlaySound

; Sound $2C, paid in a shop. Far.
RingMenu_SoundPaid:
    pha
    php
    sep #$20
    .a8
    lda #$2C
    bra RingMenu_PlaySound

; Sound $4B, start of the equipment swap animation. Far.
RingMenu_SoundSwapStart:
    pha
    php
    sep #$20
    .a8
    lda #$4B
    bra RingMenu_PlaySound

; Sound $28, end of the equipment swap animation. Far.
RingMenu_SoundSwapEnd:
    pha
    php
    sep #$20
    .a8
    lda #$28
    bra RingMenu_PlaySound

; Sound $A3, a target given to the character's AI (settings ring entry 1). Far.
RingMenu_SoundAccept:
    pha
    php
    sep #$20
    .a8
    lda #$A3
    bra RingMenu_PlaySound

; Loads the entries of the current ring into ringEntryWords: ringFirstEntry and ringCursor = 0;
; shopMode 1 (buy) from the shop list, else per ring. Far (RTL).
RingMenu_LoadEntries:
    rep #$30
    .a16
    .i16
    stz a:ringFirstEntry
    sep #$20
    .a8
    stz a:ringCursor
    lda a:shopMode
    cmp #SHOP_MODE_BUY
    beq @shopEntries
    jsr RingMenu_LoadRingEntries
    rtl
@shopEntries:
    jsr RingMenu_LoadShopEntries
    rtl

; Buy shop entries: for each id of the shop list in bank D8 (at shopListPtr; at most 12, $FF
; ends) the word RingMenu_Entries[id - 1], then $FFFF; flags cleared first. Tail-jumps to
; RingMenu_RotateToCursor.
RingMenu_LoadShopEntries:
    rep #$30
    .a16
    .i16
    jsr RingMenu_ClearEntryFlags
    ldx a:shopListPtr
    ldy #.loword(ringEntryWords)
@nextId:
    txa
    sec
    sbc a:shopListPtr
    cmp #$000C
    beq @endList
    lda f:^Shop_Data << 16,x
    inx
    and #$00FF
    cmp #$00FF
    beq @endList
    phx
    dec a
    asl a
    tax
    lda f:RingMenu_Entries,x
    sta a:$0000,y
    iny
    iny
    plx
    bra @nextId
@endList:
    lda #$FFFF
    sta a:$0000,y
    jmp RingMenu_RotateToCursor

; Ring entries: ringEntryGroup = RingMenu_EntryGroupOffsets[ringIndex], the ring's list
; (RingMenu_CollectEntries), $FFFF end, disabled entries marked, rotated to the cursor.
RingMenu_LoadRingEntries:
    sep #$30
    .a8
    .i8
    lda a:ringIndex
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda f:RingMenu_EntryGroupOffsets,x
    sta a:ringEntryGroup
    ldy #.loword(ringEntryWords)
    jsr RingMenu_CollectEntries
    rep #$30
    lda #$FFFF
    sta a:$0000,y
    jsl RingMenu_DisableEntriesFar
    jmp RingMenu_RotateToCursor

; Builds the entry list of the ring at Y (ringEntryWords) through RingMenu_EntryLoaders, or the
; spell list of a spirit (ringModeFlags bit 7), after clearing the flags. The sell shop (shopMode 2)
; lists nothing on rings 1-3 (returns at once, A 8-bit). Out: Y = past the last entry word.
RingMenu_CollectEntries:
    sep #$20
    .a8
    lda a:shopMode
    cmp #SHOP_MODE_SELL
    bne @collect
    lda a:ringIndex
    beq @collect
    cmp #RING_HEAD
    bcs @collect
    rts
@collect:
    jsr RingMenu_ClearEntryFlags
    rep #$30
    .a16
    .i16
    lda a:ringModeFlags
    bit #RING_SPIRIT_SPELLS
    bne RingMenu_LoadSpellEntries
    lda a:ringIndex
    and #$00FF
    asl a
    tax
    jmp (.loword(RingMenu_EntryLoaders),x)

; Entry loaders per ring: items, spirits, settings, weapons, armour x3.
RingMenu_EntryLoaders:
    .addr .loword(RingMenu_LoadItemEntries)
    .addr .loword(RingMenu_LoadSpiritEntries)
    .addr .loword(RingMenu_LoadSettingEntries)
    .addr .loword(RingMenu_LoadWeaponEntries)
    .addr .loword(RingMenu_LoadArmorEntries)
    .addr .loword(RingMenu_LoadArmorEntries)
    .addr .loword(RingMenu_LoadArmorEntries)

; Spell list of the spirit under the cursor (inside RingMenu_CollectEntries): known-spell bits
; from Magic_FindSpiritOfSlot1 (ringCharacter 1) or Magic_FindSpiritOfSlot2, ringFirstEntry from
; spellCursors (bits 4-7 / 0-3), slSpellId = spirit * 6 (+3 for odd ringCharacter; spirit 7 as 6),
; ringEntryGroup = RingMenu_SpiritSpellGroups[spirit], then three RingMenu_AddSpellEntry.
RingMenu_LoadSpellEntries:
@spellId = $01                          ; stack: spirit * 2, then spirit * 6 (+ 3 for character 1): first spell id
    lda a:ringCharacter
    .a16
    and #$00FF
    dec a
    bne @character2
    jsl Magic_FindSpiritOfSlot1
    pha
    lda a:spellCursors,x
    and #$00F0
    lsr a
    lsr a
    lsr a
    lsr a
    bra @storeFirst
@character2:
    jsl Magic_FindSpiritOfSlot2
    pha
    lda a:spellCursors,x
    and #$000F
@storeFirst:
    sta a:ringFirstEntry
    .i16
    cpx #$0007
    bne @spellBase
    dex
@spellBase:
    txa
    asl a
    pha
    asl a
    clc
    adc @spellId,s
    sta @spellId,s
    lda a:ringCharacter
    bit #$0001
    beq @storeSpellId
    lda @spellId,s
    inc a
    inc a
    inc a
    sta @spellId,s
@storeSpellId:
    pla
    sta a:slSpellId
    txa
    asl a
    tax
    lda f:RingMenu_SpiritSpellGroups,x
    sta a:ringEntryGroup
    pla
    ldx #$0000
    jsr RingMenu_AddSpellEntry
    jsr RingMenu_AddSpellEntry

; Adds spell entry X / 2 of the group (X / 2 + 3 when ringCharacter is 1) when bit 0 of A is set:
; entry word from bank D8 at ringEntryGroup + X with bit 7 cleared, that bit moved to
; ringEntryFlags bit 15 (no colour cycling); bit 14 (disabled) when RingMenu_CheckSpellCost
; returns carry clear for spell slSpellId. Out: A >> 1 (next bit), X += 2, slSpellId + 1,
; Y += 2 when an entry was added.
RingMenu_AddSpellEntry:
    pha
    phx
    .a16
    and #$0001
    beq @nextBit
    lda a:ringCharacter
    and #$00FF
    dec a
    bne @addEntry
    txa
    clc
    adc #$0006
    tax
@addEntry:
    txa
    clc
    adc a:ringEntryGroup
    tax
    lda f:^RingMenu_Entries << 16,x
    and #$FF7F
    sta a:$0000,y
    sep #$20
    .a8
    lda f:^RingMenu_Entries << 16,x
    and #$80
    sta a:.loword(ringEntryFlags-ringEntryWords+1),y
    lda a:slSpellId
    jsl RingMenu_GetSpellMenuInfo
    rep #$30
    .a16
    .i16
    jsl RingMenu_CheckSpellCost
    bcs @nextEntry
    rep #$30
    lda a:.loword(ringEntryFlags-ringEntryWords),y
    ora #$4000
    sta a:.loword(ringEntryFlags-ringEntryWords),y
@nextEntry:
    rep #$30
    iny
    iny
@nextBit:
    inc a:slSpellId
    plx
    inx
    inx
    pla
    lsr a
    rts

; Spirit at the magic cursor of character 1: the n-th spirit, n = min(ringCursors+1 + 1, 7), whose
; byte at actor 1 + $1C8 + spirit has bits 3-5 set (does not end if fewer). Out: X = spirit,
; A = that byte >> 3 (returned 16-bit; the high byte is the caller's, not cleared). Far (RTL).
Magic_FindSpiritOfSlot1:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$0000
    lda a:ringCursors+1
    inc a
    cmp #$07
    bcc @nextSpirit
    lda #$07
@nextSpirit:
    pha
@skipUnknown:
    lda f:actors+.sizeof(Actor)+$1C8,x
    inx
    and #$38
    beq @skipUnknown
    pla
    dec a
    bne @nextSpirit
    dex
    lda f:actors+.sizeof(Actor)+$1C8,x
    lsr a
    lsr a
    lsr a
    rep #$20
    .a16
    rtl

; As Magic_FindSpiritOfSlot1 for character 2: n = ringCursors+2 + 1 (not capped), bits 0-2 of the
; byte at actor 2 + $1C8 + spirit. Out: X = spirit, A = the whole byte (returned 16-bit; the
; high byte is the caller's, not cleared). Far (RTL).
Magic_FindSpiritOfSlot2:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$0000
    lda a:ringCursors+2
    inc a
@nextSpirit:
    pha
@skipUnknown:
    lda f:actors+2*.sizeof(Actor)+$1C8,x
    inx
    and #$07
    beq @skipUnknown
    pla
    dec a
    bne @nextSpirit
    dex
    lda f:actors+2*.sizeof(Actor)+$1C8,x
    rep #$20
    .a16
    rtl

; Item ring: one entry (RingMenu_AddEntry, A = id) per inventoryItems slot (12) whose id (low 5
; bits, $FF = empty) is below $0D; ringFirstEntry = ringCursors. RingMenu_LoadItemEntriesDone (the
; rts) is also the empty exit of RingMenu_LoadSpiritEntries.
RingMenu_LoadItemEntries:
    .i16
    ldx #$0000
    .a16
    lda #$000C
@nextSlot:
    pha
    lda f:inventoryItems,x
    and #$00FF
    cmp #$00FF
    beq @skipSlot
    and #$001F
    cmp #$000D
    bcs @skipSlot
    jsr RingMenu_AddEntry
@skipSlot:
    inx
    pla
    dec a
    bne @nextSlot
    lda a:ringCursors
    and #$00FF
    sta a:ringFirstEntry

RingMenu_LoadItemEntriesDone:
    rts

; Magic ring of character 1 or 2 (nothing for character 0): one entry per spirit (7) whose
; byte at actor + $1C8 is non-zero (character 1's seventh reads the eighth byte); the entry word
; is group entry = spirit, except that character 1's seventh takes group entry 7.
; ringFirstEntry = ringCursors+1 (character 1) or ringCursors+2.
RingMenu_LoadSpiritEntries:
@spiritIndex = $01                      ; stack: X - 1
    lda a:ringCharacter
    .a16
    and #$00FF
    ora #$0000
    beq RingMenu_LoadItemEntriesDone
    .i16
    ldx #$0000
    lda #$0007
@nextSpirit:
    pha
    sep #$20
    .a8
    lda a:ringCharacter
    dec a
    bne @character2
    lda f:actors+.sizeof(Actor)+$1C8,x
    cpx #$0006
    bne @checkKnown
    lda f:actors+.sizeof(Actor)+$1C9,x
    bra @checkKnown
@character2:
    lda f:actors+2*.sizeof(Actor)+$1C8,x
@checkKnown:
    inx
    rep #$20
    .a16
    and #$00FF
    beq @next
    phx
    txa
    dec a
    pha
    asl a
    clc
    adc a:ringEntryGroup
    tax
    lda @spiritIndex,s
    cmp #$0006
    bcc @storeEntry
    inx
    inx
    lda a:ringCharacter
    and #$00FF
    cmp #$0002
    bne @storeEntry
    lda @spiritIndex,s
    cmp #$0006
    bne @storeEntry
    dex
    dex
@storeEntry:
    lda f:RingMenu_EntryGroupOffsets,x
    sta a:$0000,y
    iny
    iny
    plx
    plx
@next:
    pla
    dec a
    bne @nextSpirit
    lda a:ringCursors+1
    tax
    lda a:ringCharacter
    and #$00FF
    cmp #$0001
    beq @storeCursor
    lda a:ringCursors+2
    tax
@storeCursor:
    txa
    and #$00FF
    sta a:ringFirstEntry
    rts

; Settings ring: the 7 fixed entries of the group; ringFirstEntry = ringCursors+3.
RingMenu_LoadSettingEntries:
    lda a:ringEntryGroup
    tax
    .a16
    lda #$0007
@copyLoop:
    pha
    lda f:RingMenu_EntryGroupOffsets,x
    sta a:$0000,y
    iny
    iny
    inx
    inx
    pla
    dec a
    bne @copyLoop
    lda a:ringCursors+3
    and #$00FF
    sta a:ringFirstEntry
    rts

; Weapon ring: one entry per owned weapon type (weaponGrades), with its owner. Sets
; equipSlotPtr = $63 and inventoryEntry = $54 (read by RingMenu_SetEntryOwner).
RingMenu_LoadWeaponEntries:
    .a16
    lda #$0063
    sta a:equipSlotPtr
    .i16
    ldx #$0054
    stx a:inventoryEntry
    lda #$0008
@nextType:
    pha
    lda f:inventoryHead-$24,x
    and #$00FF
    cmp #$00FF
    beq @skipType
    jsl RingMenu_GetEntryItemId
    jsr RingMenu_SetEntryOwner
    jsr RingMenu_AddEntry
@skipType:
    inx
    pla
    dec a
    bne @nextType
    rts

; Item id of an inventory byte A & $3F; on the weapon ring the weapon record
; (X - $54) * 9 + grade. Far (RTL); preserves X.
RingMenu_GetEntryItemId:
@itemId = $01                           ; stack: A & $3F; on the weapon ring + weapon type * 9
@weaponTypeTimes9 = $01                 ; stack: X - $54 (the weapon type), then * 9
    php
    rep #$30
    .a16
    .i16
    and #$003F
    phx
    pha
    lda a:ringIndex
    and #$00FF
    cmp #RING_WEAPONS
    bne @done
    pla
    pha
    txa
    sec
    sbc #$0054
    sep #$20
    .a8
    pha
    asl a
    asl a
    asl a
    clc
    adc @weaponTypeTimes9,s
    sta @weaponTypeTimes9,s
    pla
    rep #$20
    .a16
    and #$00FF
    clc
    adc @itemId,s
    sta @itemId,s
@done:
    pla
    plx
    plp
    rtl

; Armour rings: for each of the 11 bytes of the ring's inventory list (RingMenu_GetInventoryList;
; $FF = empty) an entry = armour index - first index of the ring, with its owner
; (RingMenu_SetEntryOwner). Keeps the list offset in inventoryEntry, the slot in equipSlotPtr and
; the first index in armorRingFirstIndex (the cell of shopListPtr).
RingMenu_LoadArmorEntries:
    rep #$30
    .a16
    .i16
    phy
    jsl RingMenu_GetInventoryList
    stx a:inventoryEntry
    sty a:equipSlotPtr
    sta a:armorRingFirstIndex
    ply
    lda #$000B
@nextPiece:
    pha
    lda f:inventoryHead-$24,x
    and #$00FF
    cmp #$00FF
    beq @skipPiece
    and #$003F
    jsr RingMenu_SetEntryOwner
    sec
    sbc a:armorRingFirstIndex
    jsr RingMenu_AddEntry
@skipPiece:
    inx
    pla
    dec a
    bne @nextPiece
    rts

; Appends entry A (16-bit) of ringEntryGroup to the list at Y (Y += 2). X preserved.
RingMenu_AddEntry:
    phx
    asl a
    clc
    adc a:ringEntryGroup
    tax
    lda f:RingMenu_EntryGroupOffsets,x
    sta a:$0000,y
    iny
    iny
    plx
    rts

; JSL form of RingMenu_SetEntryOwner.
RingMenu_SetEntryOwnerFar:
    jsr RingMenu_SetEntryOwner
    rtl

; ringEntryFlags of the entry of inventory byte X (on the weapon ring: the count of owned types
; before X): owner = byte bits 6-7 >> 6 (character + 1, 0 = none). The entry worn by ringCharacter
; becomes ringFirstEntry unless ringModeFlags bit 1; with bit 1 the index is taken relative to
; ringFirstEntry (negative wraps by ringEntryCount - 1). Preserves A, X, Y, P.
RingMenu_SetEntryOwner:
@entryAddress = $02                     ; stack: X at entry: offset of the inventory byte
    php
    rep #$30
    .a16
    .i16
    phy
    pha
    phx
    txa
    sec
    sbc a:inventoryEntry
    asl a
    tay
    sep #$20
    .a8
    lda f:inventoryHead-$24,x
    pha
    tyx
    lda a:ringIndex
    cmp #RING_WEAPONS
    bne @readOwner
    ldx a:inventoryEntry
    ldy #$0000
@countOwned:
    rep #$20
    .a16
    txa
    cmp @entryAddress,s
    beq @haveIndex
    sep #$20
    .a8
    lda f:inventoryHead-$24,x
    inx
    cmp #$FF
    beq @countOwned
    iny
    bra @countOwned
@haveIndex:
    rep #$30
    .a16
    tya
    asl a
    tax
@readOwner:
    sep #$20
    .a8
    pla
    ldy #$0000
    and #$C0
    beq @checkRelative
    rep #$20
    .a16
    and #$00C0
    asl a
    asl a
    xba
    tay
    sep #$20
    .a8
    dec a
    cmp a:ringCharacter
    bne @checkRelative
    lda #RING_SELECTION_DONE
    bit a:ringModeFlags
    bne @checkRelative
    rep #$30
    .a16
    txa
    lsr a
    sta a:ringFirstEntry
    bra @storeFlags
@checkRelative:
    sep #$20
    .a8
    lda #RING_SELECTION_DONE
    bit a:ringModeFlags
    beq @storeFlags
    txa
    lsr a
    sec
    sbc a:ringFirstEntry
    bpl @storeIndex
    clc
    adc a:ringEntryCount
    dec a
@storeIndex:
    rep #$30
    .a16
    and #$00FF
    asl a
    tax
@storeFlags:
    rep #$30
    tya
    sta a:ringEntryFlags,x
    plx
    pla
    ply
    plp
    rts

; Clears the 16 ringEntryFlags. Returns A/X 16-bit, X = $20.
RingMenu_ClearEntryFlags:
    rep #$30
    .a16
    .i16
    lda #$0000
    tax
@clearLoop:
    sta a:ringEntryFlags,x
    inx
    inx
    cpx #$0020
    bcc @clearLoop
    rts

; Rotates the entry list (words and flags) so that ringFirstEntry comes first (forge, shopMode 3:
; ringSubIndex); field armour rings (ringIndex 4-6, shopMode 0) get RingMenu_DiscardEntryWord
; appended before the $FFFF end.
RingMenu_RotateToCursor:
    sep #$20
    .a8
    lda a:shopMode
    cmp #SHOP_MODE_FORGE
    bne @checkFirst
    lda a:ringSubIndex
    rep #$30
    .a16
    .i16
    and #$00FF
    sta a:ringFirstEntry
@checkFirst:
    rep #$30
    lda a:ringFirstEntry
    beq @checkDiscard
    lda a:ringFirstEntry
@rotateLoop:
    pha
    ldx #$0000
    lda a:ringEntryWords,x
    pha
    lda a:ringEntryFlags,x
    pha
@shiftLoop:
    lda a:ringEntryWords+2,x
    cmp #$FFFF
    beq @moveFirstToEnd
    sta a:ringEntryWords,x
    lda a:ringEntryFlags+2,x
    sta a:ringEntryFlags,x
    inx
    inx
    bra @shiftLoop
@moveFirstToEnd:
    pla
    sta a:ringEntryFlags,x
    pla
    sta a:ringEntryWords,x
    pla
    dec a
    bne @rotateLoop
@checkDiscard:
    lda a:ringIndex
    and #$00FF
    cmp #RING_HEAD
    bcc @done
    lda a:shopMode
    and #$00FF
    bne @done
    ldx #$0000
@findEnd:
    lda a:ringEntryWords,x
    cmp #$FFFF
    beq @addDiscard
    inx
    inx
    bra @findEnd
@addDiscard:
    sta a:ringEntryWords+2,x
    lda f:RingMenu_DiscardEntryWord
    sta a:ringEntryWords,x
    lda #$FFFF
    sta a:ringEntryWords+2,x
@done:
    rts

; Per frame: when ringFlags bit 2 asks for it (cleared here; skipped with ringModeFlags bit 4),
; builds the help line ringHelpText (line break, clear, name code of the selected entry, details)
; and starts printing it in the one-line window; while dialogueRequests bit 0 is set it keeps
; the line updating. Far (RTL); preserves X, Y, P.
RingMenu_UpdateHelpText:
    phx
    phy
    php
    sep #$20
    .a8
    lda #$04
    bit a:ringFlags
    beq @checkDialogue
    trb a:ringFlags
    lda a:ringModeFlags
    bit #$10
    bne @checkDialogue
    rep #$30
    .a16
    .i16
    lda #$527F
    sta a:ringHelpText
    lda #$0055
    sta a:ringHelpText+2
    stz a:ringHelpText+4
    jsl RingMenu_GetSelectedIndex
    sep #$20
    .a8
    sta a:ringHelpText+3
    jsr RingMenu_SetNameCode
    jsr RingMenu_AppendDetails
    rep #$30
    .a16
    ldx #.loword(ringHelpText)
    lda #$0000
    jsr RingMenu_SetTextStream
    bra @printLine
@checkDialogue:
    sep #$20
    .a8
    lda #DIALOGUE_REQ_STREAM
    bit a:dialogueRequests
    beq @done
@printLine:
    sep #$20
    stz a:dialogueUpdating
    jsl Jump_Dialogue_UpdateSingleLine
@done:
    plp
    ply
    plx
    rtl

; Name code of the help line (ringHelpText+2 code, +3 index): while choosing a target
; (ringModeFlags bit 5) $57 + character for a party member, $54 + typeId for a monster (code
; $54 $56 for typeId $EA), $55 $9C for "all"; in the buy shop the shop item; otherwise per ring
; the string of the item / spirit or spell / setting / weapon / armour (RingMenu_NameSources);
; an empty slot gives $9B, or no name (code 0) in a shop. The monster's typeId is stored as a
; word, so its level byte lands in ringHelpText+4 (below $50 it ends the text).
RingMenu_SetNameCode:
    sep #$20
    .a8
    lda a:ringModeFlags
    bit #RING_CHOOSING_TARGET
    beq @checkShop
    rep #$30
    .a16
    .i16
    ldx a:targetCursor
    lda z:$00,x
    cmp #$FFFF
    bne @checkCharacter
    lda #$9C55
    sta a:ringHelpText+2
    rts
@checkCharacter:
    cmp #.loword(actors+3*.sizeof(Actor))
    bcs @monster
    ldx #$0057
    stx a:ringHelpText+2
    xba
    lsr a
    and #$0003
    bra @toStore
@monster:
    ldx #$0054
    stx a:ringHelpText+2
    tax
    lda f:$7E0000+Actor::typeId,x
    and #$00FF
    cmp #$00EA
    bne @monsterName
    lda #$5654
    sta a:ringHelpText+2
    stz a:ringHelpText+4
    rts
@monsterName:
    lda f:$7E0000+Actor::typeId,x
@toStore:
    jmp @storeIndex
@checkShop:
    sep #$20
    .a8
    lda a:shopMode
    dec a
    bne @perRing
    rep #$30
    .a16
    lda a:ringHelpText+3
    and #$00FF
    clc
    adc a:shopListPtr
    tax
    lda f:^Shop_Data << 16,x
    sep #$20
    .a8
    cmp #$BA
    bcs @itemCode
    clc
    adc #$CD
    bra @toStoreShop
@itemCode:
    sec
    sbc #$32
@toStoreShop:
    jmp @storeIndex
@perRing:
    rep #$30
    .a16
    lda a:ringIndex
    and #$00FF
    asl a
    clc
    adc #.loword(RingMenu_NameSources)
    tax
    sep #$20
    .a8
    stx a:ncSourcePtr
    lda a:ringIndex
    dec a
    beq @magicRing
    dec a
    beq @addSourceBase
    dec a
    bne @inventoryRing
    jmp @weaponRing
@inventoryRing:
    lda f:RingMenu_NameSources & $FF0000,x
    sep #$30
    .i8
    clc
    adc a:ringHelpText+3
    ldx a:ringIndex
    beq @readEntry
    sec
    sbc a:ringHelpText+3
    jsr RingMenu_GetListPosition
@readEntry:
    tax
    lda f:inventoryHead-$24,x
    cmp #$FE
    bcc @itemIndex
    cmp #$FF
    bne @noneName
    lda a:shopMode
    beq @noneName
    stz a:ringHelpText+2
    rts
@noneName:
    lda #$9B
    bra @storeIndex
@itemIndex:
    and #$3F
    ldy a:ringIndex
    bne @storeIndexByte
    and #$1F
@storeIndexByte:
    sep #$20
    sta a:ringHelpText+3
@addSourceBase:
    rep #$10
    .i16
    ldx a:ncSourcePtr
    lda f:0+(RingMenu_NameSources & $FF0000)+1,x
    clc
    adc a:ringHelpText+3
@storeIndex:
    sta a:ringHelpText+3
    rep #$30
    .a16
    rts
@magicRing:
    rep #$20
    lda #$0056
    sta a:ringHelpText+2
    lda a:ringModeFlags
    and #RING_SPIRIT_SPELLS
    bne @spellName
    lda a:ringCharacter
    and #$0001
    beq @character2Spirit
    jsl Magic_FindSpiritOfSlot1
    bra @spiritName
@character2Spirit:
    jsl Magic_FindSpiritOfSlot2
@spiritName:
    txa
    sep #$20
    .a8
    clc
    adc #$2A
    bra @storeIndex
@spellName:
    rep #$20
    .a16
    jsl RingMenu_GetSelectedSpell
    bra @storeIndex
@weaponRing:
    lda f:RingMenu_NameSources & $FF0000,x
    sep #$30
    .a8
    .i8
    tax
    ldy a:ringHelpText+3
@findWeapon:
    lda f:inventoryHead-$24,x
    inx
    cmp #$FF
    beq @findWeapon
    dey
    bpl @findWeapon
    and #$3F
    dex
    jsl RingMenu_GetEntryItemId
    bra @storeIndexByte

; Adds the list position of the entry at the cursor to A: RingMenu_GetSelectedIndex in the sell
; shop, else ringCursor + ringFirstEntry with wrap (past the end: + 1 - ringEntryCount, and
; ringEntryCount - 1 when that lands on ringFirstEntry). Leaves A/X/Y 8-bit.
; Followed by the RingMenu_NameSources table and RingMenu_WaitDialogueThenOpen (waits a frame and
; falls into RingMenu_OpenTextWindow).
RingMenu_GetListPosition:
@listPosition = $01                     ; stack: A at entry; + the selected or cursor position
    sep #$30
    .a8
    .i8
    pha
    lda a:shopMode
    cmp #SHOP_MODE_SELL
    bne @cursorPosition
    jsl RingMenu_GetSelectedIndex
    bra @addToA
@cursorPosition:
    lda a:ringCursor
    clc
    adc a:ringFirstEntry
    tax
    inc a
    cmp a:ringEntryCount
    bcc @addPosition
    sec
    sbc a:ringEntryCount
    tax
    cmp a:ringFirstEntry
    bne @addPosition
    ldx a:ringEntryCount
    dex
@addPosition:
    txa
@addToA:
    clc
    adc @listPosition,s
    sta @listPosition,s
    pla
    rts

; Per ring: offset of its inventory list in 7E:CC00 and the string base of its names.
RingMenu_NameSources:
    .byte $48, $88
    .byte $00, $00
    .byte $00, $94
    .byte $54, $00
    .byte $24, $48
    .byte $30, $48
    .byte $3C, $48

RingMenu_WaitDialogueThenOpen:
    jsl RingMenu_WaitFrameFar

; Opens the one-line text window (RingMenu_WindowCodes [open]): in a shop at once; in the field
; menu after the dialogue engine is idle (loops through RingMenu_WaitDialogueThenOpen), or not
; at all when dialogueRequestLog bit 5 (then sets ringModeFlags bit 0). Far (RTL).
RingMenu_OpenTextWindow:
    sep #$20
    .a8
    lda a:shopMode
    bne @openWindow
    lda a:dialogueRequests
    bit #DIALOGUE_REQ_STREAM
    bne RingMenu_WaitDialogueThenOpen
    lda a:dialogueRequestLog
    bit #DIALOGUE_REQ_WINDOW
    beq @openWindow
    lda #RING_TEXT_OFF
    tsb a:ringModeFlags
    bra RingMenu_TextReturn
@openWindow:
    rep #$30
    .a16
    .i16
    ldx #.loword(RingMenu_WindowCodes)
    bra RingMenu_PrintBankD0

; Shows the gold window ([gold]). Far.
RingMenu_ShowGold:
    rep #$30
    .a16
    .i16
    ldx #.loword(RingMenu_WindowCodes+4)
    bra RingMenu_PrintBankD0

; Closes the text window ([close]) unless it was never opened (ringModeFlags bit 0). Far.
; RingMenu_PrintBankD0 (at the end): A = $D0, falls into RingMenu_PrintText.
RingMenu_CloseTextWindow:
    sep #$20
    .a8
    lda #RING_TEXT_OFF
    bit a:ringModeFlags
    bne RingMenu_TextReturn
    rep #$30
    .a16
    .i16
    jsl RingMenu_WaitFrameFar
    ldx #.loword(RingMenu_WindowCodes+2)

RingMenu_PrintBankD0:
    .a16
    lda #$00D0

; Prints text at A:X through the dialogue engine (one line), then falls into RingMenu_WaitDialogue
; to wait until it is done. Far (RTL).
RingMenu_PrintText:
    jsr RingMenu_SetTextStream
    sep #$20
    .a8
    stz a:dialogueUpdating
    jsl Jump_Dialogue_UpdateSingleLine

; Waits frames until the dialogue engine releases the stream (dialogueRequests bit 0). Far.
RingMenu_WaitDialogue:
    jsl RingMenu_WaitFrameFar
    sep #$20
    .a8
    lda #DIALOGUE_REQ_STREAM
    bit a:dialogueRequests
    bne RingMenu_WaitDialogue

RingMenu_TextReturn:
    rep #$20
    .a16
    rtl

; Three tiny texts: [open], [close], [gold], each followed by 0.
RingMenu_WindowCodes:
    .byte $50, $00
    .byte $51, $00
    .byte $5F, $00

; Points textStreamPtr at A:X (resetting the dialogue engine first when it is busy).
RingMenu_SetTextStream:
    rep #$10
    .i16
    sep #$20
    .a8
    pha
    phx
    lda #DIALOGUE_REQ_STREAM
    bit a:dialogueRequests
    beq @setStream
    jsl Jump_Dialogue_ResetState
@setStream:
    plx
    pla
    sta a:textStreamPtr+2
    stx a:textStreamPtr
    rep #$20
    .a16
    rts

; Details after the name: shops -> Shop_AppendPrice (tail jump); in the field per ring
; (RingMenu_DetailHandlers) unless a target is being chosen (ringModeFlags bit 5) or the name is
; the empty one ($9B).
RingMenu_AppendDetails:
    sep #$30
    .a8
    .i8
    lda a:shopMode
    beq @fieldDetails
    jmp Shop_AppendPrice
@fieldDetails:
    lda #RING_CHOOSING_TARGET
    bit a:ringModeFlags
    bne @done
    lda a:ringHelpText+3
    cmp #$9B
    bne @callHandler
@done:
    rts
@callHandler:
    lda a:ringIndex
    asl a
    tax
    rep #$30
    .a16
    .i16
    jmp (.loword(RingMenu_DetailHandlers),x)

RingMenu_DetailHandlers:
    .addr .loword(RingMenu_AppendItemCount)
    .addr .loword(RingMenu_AppendSpellCost)
    .addr .loword(RingMenu_AppendNothing)
    .addr .loword(RingMenu_AppendWeaponAttack)
    .addr .loword(RingMenu_AppendArmorDefense)
    .addr .loword(RingMenu_AppendArmorDefense)
    .addr .loword(RingMenu_AppendArmorDefense)

; Item count after the name: code $59 $1A, the 'x' character and one digit (Inventory_GetItemCount),
; then the end; not for items 6-9 (id low 5 bits). The end (0) is stored at ringHelpText+9;
; +8, after the digit, keeps what the last help line left there.
RingMenu_AppendItemCount:
    jsl RingMenu_GetSelectedIndex
    rep #$30
    .a16
    .i16
    and #$00FF
    jsr Inventory_GetItemSlot
    and #$001F
    cmp #$0006
    bcc @appendCount
    cmp #$000A
    bcc @done
@appendCount:
    lda #$1A59
    sta a:ringHelpText+4
    ldx #.loword(ringHelpText+6)
    lda #$00CD
    sta z:$00,x
    jsl RingMenu_GetSelectedIndex
    rep #$20
    and #$00FF
    jsr Inventory_GetItemCount
    pha
    lda #$0010
    tsb a:ringFlags
    pla
    and #$000F
    sep #$20
    .a8
    ldx #.loword(ringHelpText+7)
    jsr RingMenu_AppendDigit
    lda #$00
    sta z:$01,x
@done:
    rts

; Magic ring details: in a spell list first the cost (menuSpellCost); then the MP mark and the
; caster's mp '/' mpMax (actor 1 when ringCharacter is odd, else actor 2) and the end. Falls through
; into RingMenu_AppendNothing (rts). In a spell list the line fills ringHelpText and the second
; byte of the closing word is written to 7E:19E0, one past it.
RingMenu_AppendSpellCost:
    rep #$30
    .a16
    .i16
    lda #$1559
    sta a:ringHelpText+4
    ldx #.loword(ringHelpText+6)
    lda a:ringModeFlags
    and #RING_SPIRIT_SPELLS
    beq @appendMp
    rep #$20
    lda #$1359
    sta a:ringHelpText+4
    lda a:menuSpellCost
    and #$00FF
    jsr RingMenu_AppendSmallNumber
@appendMp:
    rep #$20
    lda #$AAA7
    sta z:$00,x
    inx
    inx
    lda a:ringCharacter
    and #$0001
    beq @character2
    lda f:actors+.sizeof(Actor)+Actor::mp
    jsr RingMenu_AppendNumberAndSeparator
    lda f:actors+.sizeof(Actor)+Actor::mpMax
    bra @appendMax
@character2:
    lda f:actors+2*.sizeof(Actor)+Actor::mp
    jsr RingMenu_AppendNumberAndSeparator
    lda f:actors+2*.sizeof(Actor)+Actor::mpMax
@appendMax:
    jsr RingMenu_AppendNumberAndEnd

; Detail handler of the settings ring: nothing (rts); also the end of RingMenu_AppendSpellCost.
RingMenu_AppendNothing:
    rts

; Weapon ring: attackPower now, arrow, attackPower with the weapon under the cursor (the weapon
; byte is swapped in for RingMenu_RecalculateCharacter and put back; tail-jumps to a final recalculation).
RingMenu_AppendWeaponAttack:
    jsr RingMenu_RecalculateCharacter
    rep #$30
    .a16
    .i16
    lda #$1559
    sta a:ringHelpText+4
    ldx a:ringCharOffset
    lda f:actors+Actor::weapon,x
    pha
    lda f:actors+Actor::attackPower,x
    ldx #.loword(ringHelpText+6)
    jsr RingMenu_AppendNumberAndSeparator
    phx
    jsl RingMenu_GetSelectedIndex
    sep #$30
    .a8
    .i8
    tay
    ldx #$54
@findWeapon:
    lda f:inventoryHead-$24,x
    inx
    cmp #$FF
    beq @findWeapon
    dey
    bpl @findWeapon
    dex
    rep #$10
    .i16
    jsl RingMenu_GetEntryItemId
    ldx a:ringCharOffset
    sep #$20
    sta f:actors+Actor::weapon,x
    jsr RingMenu_RecalculateCharacter
    rep #$20
    .a16
    ldx a:ringCharOffset
    lda f:actors+Actor::attackPower,x
    plx
    jsr RingMenu_AppendNumberAndEnd
    pla
    ldx a:ringCharOffset
    sep #$20
    .a8
    sta f:actors+Actor::weapon,x
    jmp RingMenu_RecalculateCharacter

; Armour rings: defence of the worn piece, arrow, defence of the piece under the cursor, or three
; $BF characters when Equip_CanCharacterUse says ringCharacter cannot wear it; ends through
; RingMenu_AppendNumberAndEnd / RingMenu_AppendEnd (bra).
RingMenu_AppendArmorDefense:
    jsl RingMenu_GetInventoryList
    rep #$30
    .a16
    .i16
    tya
    clc
    adc a:ringCharOffset
    sta a:adArmorIndex
    stx a:adSavedX
    lda #$1559
    sta a:ringHelpText+4
    ldx a:adArmorIndex
    lda f:actors+Actor::armor-$60,x
    jsr Armor_GetDefense
    ldx #.loword(ringHelpText+6)
    jsr RingMenu_AppendNumberAndSeparator
    rep #$30
    phx
    lda #$0000
    jsr RingMenu_GetListPosition
    rep #$30
    and #$00FF
    clc
    adc a:adSavedX
    tax
    lda f:inventoryHead-$24,x
    phx
    php
    ldy a:ringCharacter
    jsl Equip_CanCharacterUse
    plp
    plx
    and #$0001
    beq @cannotWear
    lda f:inventoryHead-$24,x
    jsr Armor_GetDefense
    plx
    bra RingMenu_AppendNumberAndEnd
@cannotWear:
    plx
    rep #$30
    lda #$BFBF
    sta z:$00,x
    sta z:$02,x
    inx
    inx
    inx
    bra RingMenu_AppendEnd

; Appends number A (low byte, RingMenu_AppendSmallNumber), then '/' ($C1) on the magic ring or the
; arrow ($D0, followed by a 0 byte) elsewhere. In/Out: X = text pointer.
; RingMenu_PutCharAndEnd (inside): stores word A at X, X += 1.
RingMenu_AppendNumberAndSeparator:
    rep #$20
    .a16
    and #$00FF
    jsr RingMenu_AppendSmallNumber
    sep #$20
    .a8
    lda a:ringIndex
    cmp #RING_MAGIC
    bne @arrow
    lda #$C1
    sta z:$00,x
    inx
    rep #$20
    .a16
    rts
@arrow:
    rep #$20
    lda #$00D0

RingMenu_PutCharAndEnd:
    sta z:$00,x
    inx
    rts

; Appends number A (low byte) and the end of text (0). RingMenu_AppendEnd (inside): the end only.
RingMenu_AppendNumberAndEnd:
    rep #$20
    .a16
    and #$00FF
    jsr RingMenu_AppendSmallNumber

RingMenu_AppendEnd:
    rep #$20
    .a16
    lda #$0000
    bra RingMenu_PutCharAndEnd

; Appends A in decimal at X: on the magic ring (ringIndex 1) two digits with the leading zero
; kept (0-99), elsewhere three places with leading zeros as blanks ($80) (0-999). Sets ringFlags bit 4.
RingMenu_AppendSmallNumber:
    tay
    sep #$20
    .a8
    lda #$10
    tsb a:ringFlags
    lda a:ringIndex
    cmp #RING_MAGIC
    beq @tens
    lda #$10
    trb a:ringFlags
    lda #$64
    jsr RingMenu_AppendQuotientDigit
@tens:
    sep #$20
    lda #$0A
    jsr RingMenu_AppendQuotientDigit
    lda #$10
    tsb a:ringFlags
    lda a:RDMPYL
    bra RingMenu_AppendDigit

; Hardware division: Out: A (8-bit) = Y / A, Y = remainder. In: A (8-bit) = divisor, Y 16-bit
; dividend. Far (RTL).
Math_Divide:
    sep #$20
    .a8
    sty a:WRDIVL
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    ldy a:RDMPYL
    rtl

; Math_Divide, then appends the quotient digit.
RingMenu_AppendQuotientDigit:
    jsl Math_Divide

; Appends digit A at X: tile $B5 + digit; while ringFlags bit 4 is clear a 0 becomes a blank ($80)
; and the first non-zero digit sets bit 4; a value with bit 7 set is stored as it is. X += 1. Leaves A 8-bit.
RingMenu_AppendDigit:
@digit = $01                            ; stack: A at entry; $80 (a blank) for a leading zero
    sep #$20
    .a8
    pha
    lda #$10
    bit a:ringFlags
    bne @putDigit
    lda @digit,s
    bne @firstDigit
    lda #$80
    sta @digit,s
    bra @putDigit
@firstDigit:
    lda #$10
    tsb a:ringFlags
@putDigit:
    pla
    bit #$80
    bne @store
    clc
    adc #$B5
@store:
    sta z:$00,x
    inx
    rts
