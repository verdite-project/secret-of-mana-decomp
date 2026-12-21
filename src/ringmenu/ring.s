; ringmenu/ring.s
; C0:6ADE-C0:73DB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export RingMenu_PickShownCharacter, RingMenu_GetDrivenMask, RingMenu_SaveCursor
.export RingMenu_GetSelectedIndex, RingMenu_Animate, RingMenu_Rebuild, RingMenu_SetOwnerMarker
.export RingMenu_GetSpriteAttrFar, RingMenu_GetPaletteIndexFar, RingMenu_ConfirmSelection
.export RingMenu_Refuse, RingMenu_CancelSelection, RingMenu_CheckSpellCost

; When the shown character (X) is not the owner (Y), shows ringLastCharacter or the next
; one if free (RingMenu_TestFreeCharacter), else the mask at RingMenu_CharacterMasks +
; ringLastCharacter + 2 unchecked. In: X, Y = characters 0-2. Out: ringCharacter.
RingMenu_PickShownCharacter:
    sep #$30
    .a8
    .i8
    txa
    sta a:shownCharacter
    tya
    cmp a:shownCharacter
    bne @showOther
    rts
@showOther:
    lda a:ringLastCharacter
    tax
    jsr RingMenu_TestFreeCharacter
    bne @storeCharacter
    inx
    jsr RingMenu_TestFreeCharacter
    bne @storeCharacter
    lda f:RingMenu_CharacterMasks+1,x
@storeCharacter:
    lsr a
    sta a:ringCharacter
    rts

; Out: A = controllerCharMask 0 | 1 | 2 (characters some controller drives). A 8-bit.
RingMenu_GetDrivenMask:
    lda z:controllerCharMask
    ora z:controllerCharMask+1
    ora z:controllerCharMask+2
    rts

; Tests character RingMenu_CharacterMasks[X]: Out: A = its bit (non-zero) when no controller
; drives it, its actor byte 0 is 1 and it is not dead (status bit 15, read back through
; charDeadBit+1); else A = 0.
RingMenu_TestFreeCharacter:
    jsr RingMenu_GetDrivenMask
    .a8
    eor #$FF
    and f:RingMenu_CharacterMasks,x
    beq @notFree
    pha
    phx
    rep #$30
    .a16
    .i16
    and #$0006
    xba
    clc
    adc #.loword(actors)
    tax
    lda f:$7E0000+Actor::slotState,x
    tay
    lda f:$7E0000+Actor::status,x
    and #STATUS_DEAD
    sta a:charDeadBit
    sep #$30
    .a8
    .i8
    plx
    pla
    cpy #$01
    bne @notFree
    ldy a:charDeadBit+1
    cpy #$00
    bne @notFree
    ora #$00
    rts
@notFree:
    lda #$00
    rts

; Character bits 1, 2, 4, then 1, 2, 4 again (index 0-5, wraps the character order).
RingMenu_CharacterMasks:
    .byte $01, $02, $04, $01, $02, $04

; Remembers the menu position: ringLastRing[ringCharacter] = ringIndex and, for rings 0-2,
; ringCursors[ring] = ringSelectedIndex (the magic ring per character; in a spell list
; the spell index goes into spellCursors[spirit]); both skipped on the equipment rings
; (ringModeFlags bit 3). ringLastCharacter = ringCharacter unless it is the owner. Far
; (RTL), called with JSL from this bank.
RingMenu_SaveCursor:
@cursorBits = $01                       ; stack: ringSelectedIndex & 3, shifted into the spell slot's two bits of spellCursors
    rep #$30
    .a16
    .i16
    lda a:ringCharacter
    and #$00FF
    clc
    adc #.loword(ringLastRing)
    tax
    sep #$20
    .a8
    lda #$08
    bit a:ringModeFlags
    beq @saveRing
    jmp @checkOwner
@saveRing:
    lda a:ringIndex
    sta z:$00,x
    jsl RingMenu_GetSelectedIndex
    lda a:ringIndex
    cmp #RING_WEAPONS
    bcs @checkOwner
    ldx #.loword(ringCursors)
    ora #$00
    beq @storeRingCursor
    ldx #.loword(ringCursors+3)
    dec a
    bne @storeRingCursor
    lda a:ringCharacter
    cmp #$01
    bne @character2
    ldx #.loword(ringCursors+1)
    lda a:ringModeFlags
    bpl @storeRingCursor
    rep #$20
    .a16
    jsl Magic_FindSpiritOfSlot1
    sep #$20
    .a8
    lda a:ringSelectedIndex
    and #$03
    asl a
    asl a
    asl a
    asl a
    pha
    lda a:spellCursors,x
    and #$03
    bra @storeSpellCursor
@character2:
    ldx #.loword(ringCursors+2)
    lda a:ringModeFlags
    bpl @storeRingCursor
    rep #$20
    .a16
    jsl Magic_FindSpiritOfSlot2
    sep #$20
    .a8
    lda a:ringSelectedIndex
    and #$03
    pha
    lda a:spellCursors,x
    and #$30
@storeSpellCursor:
    ora @cursorBits,s
    sta a:spellCursors,x
    pla
    bra @checkOwner
@storeRingCursor:
    lda a:ringSelectedIndex
    sta z:$00,x
@checkOwner:
    sep #$20
    lda a:ringCharacter
    cmp a:ringOwnerCharacter
    beq @done
    sta a:ringLastCharacter
@done:
    rep #$20
    .a16
    rtl

; Out: A = ringSelectedIndex = (ringCursor + ringFirstEntry) mod ringEntryCount. Far (RTL).
RingMenu_GetSelectedIndex:
    sep #$20
    .a8
    lda a:ringCursor
    clc
    adc a:ringFirstEntry
    cmp a:ringEntryCount
    bcc @store
    sec
    sbc a:ringEntryCount
@store:
    sta a:ringSelectedIndex
    rtl

; One frame of the ring animation: runs the handler of ringAnimState from
; RingMenu_AnimationStates with A = ringRadius. Sets ringEntriesHidden / ringStepActive to 1
; first (the drawing clears them).
RingMenu_Animate:
    sep #$30
    .a8
    .i8
    lda #$01
    sta a:ringEntriesHidden
    sta a:ringStepActive
    lda a:ringAnimState
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda a:ringRadius
    jmp (.loword(RingMenu_AnimationStates),x)

; Handlers of ringAnimState: 0 idle, 1 open, 2 fly out, 3 fly in, 4 shrink, 5 fly in, 6 fly out.
RingMenu_AnimationStates:
    .addr .loword(RingMenu_StateIdle)
    .addr .loword(RingMenu_StateOpen)
    .addr .loword(RingMenu_StateFlyOut)
    .addr .loword(RingMenu_StateFlyIn)
    .addr .loword(RingMenu_StateShrink)
    .addr .loword(RingMenu_StateFlyIn)
    .addr .loword(RingMenu_StateFlyOut)

; State 4: radius - 10 per frame down to $10, then RingMenu_EndAnimationState.
RingMenu_StateShrink:
    .a16
    cmp #$0010
    bcc RingMenu_StateDone
    clc
    adc #$FFF6
    bra RingMenu_SetRadiusAndDraw

; State 1: radius + 10 per frame up to $24, then the ring settles (idle).
RingMenu_StateOpen:
    .a16
    cmp #$0024
    bcs RingMenu_SettleRing
    clc
    adc #$000A
    bra RingMenu_SetRadiusAndDraw

; States 2 and 6: radius + 10 per frame up to $FE, then RingMenu_EndAnimationState.
RingMenu_StateFlyOut:
    .a16
    cmp #$00FE
    bcs RingMenu_StateDone
    clc
    adc #$000A
    bra RingMenu_SetRadiusAndDraw

; States 3 and 5: radius - 10 per frame down to $24, then the ring settles (idle).
RingMenu_StateFlyIn:
    .a16
    cmp #$0024
    bcc RingMenu_SettleRing
    clc
    adc #$FFF6

; ringRadius = A, then draws the ring (RingMenu_StateIdle).
RingMenu_SetRadiusAndDraw:
    sta a:ringRadius
    bra RingMenu_StateIdle

; Animation finished: jumps to RingMenu_EndAnimationState.
RingMenu_StateDone:
    jmp RingMenu_EndAnimationState

; Ring settled: state 0, direction 0, radius $24, Left/Right dropped from ringPad, help line
; redraw requested (ringFlags bit 2), no rotation; falls into RingMenu_StateIdle.
RingMenu_SettleRing:
    stz a:ringAnimState
    stz a:ringAnimDir
    .a16
    lda #$0024
    sta a:ringRadius
    sep #$20
    .a8
    lda a:ringPad+1
    and #.hibyte($FFFF ^ (JOY_RIGHT|JOY_LEFT))
    sta a:ringPad+1
    lda #$04
    tsb a:ringFlags
    stz a:ringRotateDir

; State 0 (and the drawing of every state): copies centre and radius to the polar inputs,
; ringTurnSpeed $12, ringOamPtr = oamBuffer + $48; places the cursor sprites (oamBuffer +
; $38) above the ring centre (below it in the buy shop; hidden while animating), shortens
; the last rotation step so the turn stops on an entry, draws the entries and jumps to
; RingMenu_EndAnimationState; while ringRepeatDelay runs it goes to
; RingMenu_DrawWithRepeatDelay instead.
RingMenu_StateIdle:
    rep #$30
    .a16
    .i16
    lda a:ringCentreY
    sta a:polarY
    lda a:ringRadius
    sta a:polarRadius
    lda #$0012
    sta a:ringTurnSpeed
    lda #.loword(oamBuffer+$48)
    sta a:ringOamPtr
    sep #$20
    .a8
    ldx #.loword(oamBuffer+$38)
    lda a:ringAnimState
    bne @cursorHidden
    lda a:shopMode
    dec a
    bne @cursorAbove
    lda a:ringCentreY
    clc
    adc a:polarRadius
    bra @setCursorY
@cursorAbove:
    lda a:ringCentreY
    sec
    sbc a:polarRadius
@setCursorY:
    sec
    sbc #$08
    sta z:OamBuffer::entries+OamEntry::posY,x
    sta z:OamBuffer::entries+$4+OamEntry::posY,x
    clc
    adc #$10
    bra @setLowerY
@cursorHidden:
    lda #$E8
    sta z:OamBuffer::entries+OamEntry::posY,x
    sta z:OamBuffer::entries+$4+OamEntry::posY,x
@setLowerY:
    sta z:OamBuffer::entries+$8+OamEntry::posY,x
    sta z:OamBuffer::entries+$C+OamEntry::posY,x
    sep #$30
    .i8
    lda a:ringAnimState
    bne @drawAll
    lda a:ringRotateDir
    beq @drawAll
    lda a:ringPad+1
    and #.hibyte(JOY_RIGHT|JOY_LEFT)
    bne @drawAll
    jsr RingMenu_GetNeighbourIndex
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$18C0
    tax
    sep #$20
    .a8
    lda a:ringRotateDir
    bmi @turnForward
    rep #$20
    .a16
    lda z:RingEntrySprite::angle,x
    sec
    sbc #$0012
    and #$FC00
    beq @drawAll
    lda z:RingEntrySprite::angle,x
    bra @setTurnSpeed
@turnForward:
    rep #$20
    lda z:RingEntrySprite::angle,x
    clc
    adc #$0012
    cmp #$0400
    bcc @drawAll
    lda #$0400
    sec
    sbc z:RingEntrySprite::angle,x
@setTurnSpeed:
    sta a:ringTurnSpeed
    sep #$20
    .a8
    lda a:ringRepeatDelay
    bne RingMenu_DrawWithRepeatDelay
@drawAll:
    jsr RingMenu_DrawEntries
    jmp RingMenu_EndAnimationState

; Draws all ringEntryCount entries (RingMenu_DrawEntry on each ringEntrySprites record).
RingMenu_DrawEntries:
    rep #$30
    .a16
    .i16
    ldx #$18C0
    lda a:ringEntryCount
    and #$00FF
@nextEntry:
    pha
    phx
    jsr RingMenu_DrawEntry
    pla
    clc
    adc #$0010
    tax
    pla
    dec a
    bne @nextEntry
    rts

; Out: A = index of the entry next to the cursor in the direction of ringRotateDir (wraps).
RingMenu_GetNeighbourIndex:
    sep #$30
    .a8
    .i8
    ldx a:ringCursor
    dex
    lda a:ringRotateDir
    bmi @checkWrap
    inx
    inx
@checkWrap:
    txa
    cpx a:ringEntryCount
    bcc @done
    php
    lda #$00
    plp
    bpl @done
    lda a:ringEntryCount
    dec a
@done:
    rts

; Draws the ring and holds the next rotation step for ringRepeatDelay frames while
; Left/Right stays held.
RingMenu_DrawWithRepeatDelay:
    rep #$20
    .a16
    jsr RingMenu_DrawEntries
@holdDelay:
    sep #$20
    .a8
    lda a:ringRepeatDelay
    beq @done
    dec a:ringRepeatDelay
    jsr RingMenu_NextFrame
    sep #$20
    lda a:ringPad+1
    bit #.hibyte(JOY_RIGHT|JOY_LEFT)
    bne @holdDelay
    stz a:ringRepeatDelay
@done:
    rts

; Moves and draws one entry. In: X = its RingEntrySprite. Turns its angle by ringTurnSpeed
; (by ringRotateDir, or by the animation direction); when the turn reaches an entry
; position updates ringCursor and plays the rotate sound. Converts angle and radius to a
; screen position (RingMenu_PolarToScreen; the buy ring is drawn turned by $200), hides
; it when off screen; an entry with state bit 7 blinks (entryBlinkTimer: hidden on counts
; 5-9, count 9 resets it; tile + timer). Writes its OAM entry at ringOamPtr and, outside the
; buy shop, its owner marker 5 pixels down-right (hidden with the entry or at X >= $FB).
RingMenu_DrawEntry:
@angle = $01                            ; stack: RingEntrySprite::angle; + $0200 on the buy ring
    sep #$20
    .a8
    lda a:ringAnimState
    beq @checkRotate
    cmp #RING_STATE_FLY_IN
    bcs @turnForward
    bra @turnBackward
@checkRotate:
    lda a:ringRotateDir
    beq @place
    bmi @turnForward
@turnBackward:
    rep #$20
    .a16
    lda z:RingEntrySprite::angle,x
    tay
    sec
    sbc a:ringTurnSpeed
    bra @storeAngle
@turnForward:
    rep #$20
    lda z:RingEntrySprite::angle,x
    tay
    clc
    adc a:ringTurnSpeed
@storeAngle:
    pha
    and #$03FF
    sta z:RingEntrySprite::angle,x
    beq @stepFinished
    pla
    and #$FC00
    beq @place
    tya
    cmp #$0000
    beq @place
    bra @moveCursor
@stepFinished:
    pla
    sep #$20
    .a8
    stz a:ringStepActive
@moveCursor:
    sep #$20
    lda a:ringRotateDir
    clc
    adc a:ringCursor
    stz a:ringCursor
    cmp a:ringEntryCount
    bcc @storeCursor
    bpl @checkSound
    lda a:ringEntryCount
    dec a
@storeCursor:
    sta a:ringCursor
@checkSound:
    sep #$20
    lda a:ringAnimState
    bne @place
    rep #$20
    .a16
    jsl RingMenu_SoundRotate
@place:
    rep #$30
    .i16
    phx
    lda a:ringCentreX
    sta a:polarX
    lda z:RingEntrySprite::angle,x
    pha
    lda a:shopMode
    and #$00FF
    dec a
    bne @setAngle
    lda @angle,s
    clc
    adc #$0200
    sta @angle,s
@setAngle:
    pla
    sta a:polarAngle
    jsl RingMenu_PolarToScreen
    plx
    sta z:RingEntrySprite::screenY,x
    sty z:RingEntrySprite::screenX,x
    jsr RingMenu_IsOffScreen
    bcc @visible
    lda #$00E8
    sta z:RingEntrySprite::screenY,x
    bra @checkBlink
@visible:
    stz a:ringEntriesHidden
@checkBlink:
    ldy a:ringOamPtr
    sep #$20
    .a8
    lda z:RingEntrySprite::state,x
    bpl @writeOam
    inc a:entryBlinkTimer
    lda a:entryBlinkTimer
    cmp #$05
    bcc @writeOam
    cmp #$09
    bcc @hideBlink
    stz a:entryBlinkTimer
@hideBlink:
    lda #$E8
    sta z:RingEntrySprite::screenY,x
@writeOam:
    lda z:RingEntrySprite::screenY,x
    xba
    lda z:RingEntrySprite::screenX,x
    rep #$20
    .a16
    sta a:OamEntry::posX,y
    iny
    iny
    lda a:entryBlinkTimer
    beq @plainTile
    lda z:RingEntrySprite::state,x
    bpl @plainTile
    lda z:RingEntrySprite::tileAttr,x
    clc
    adc a:entryBlinkTimer
    bra @storeTile
@plainTile:
    lda z:RingEntrySprite::tileAttr,x
@storeTile:
    sta a:OamEntry::tile-OamEntry::tile,y
    iny
    iny
    sty a:ringOamPtr
    lda z:RingEntrySprite::markerOam,x
    beq @done
    tay
    sep #$20
    .a8
    lda a:shopMode
    dec a
    beq @done
    lda z:RingEntrySprite::screenY,x
    cmp #$E8
    beq @hideMarker
    xba
    lda z:RingEntrySprite::screenX,x
    rep #$20
    .a16
    clc
    adc #$0505
    sta a:OamEntry::posX,y
    lda z:RingEntrySprite::screenX,x
    cmp #$00FB
    bcc @done
@hideMarker:
    sep #$20
    .a8
    lda #$E8
    sta a:OamEntry::posY,y
@done:
    rep #$30
    .a16
    rts

; Out: carry set when the entry's screenX >= $100 or screenY >= $E8.
RingMenu_IsOffScreen:
    lda z:RingEntrySprite::screenX,x
    .a16
    cmp #$0100
    bcs @offScreen
    lda z:RingEntrySprite::screenY,x
    cmp #$00E8
    bcs @offScreen
    clc
    rts
@offScreen:
    sec
    rts

; When every entry left the screen (ringEntriesHidden): saves the cursor; state 3 then does
; nothing more; state 6 hides the sprites, sets state 0 and jumps to RingMenu_WaitFrame (no
; palette animation); state 5 goes on only at radius $24; otherwise the state becomes its
; RingMenu_NextAnimationState entry and RingMenu_SwitchRing runs. Then animates the icon
; palettes.
RingMenu_EndAnimationState:
    lda a:ringEntriesHidden
    beq @done
    jsl RingMenu_SaveCursor
    lda a:ringAnimState
    rep #$10
    .i16
    .a16
    cmp #RING_STATE_FLY_IN
    beq @done
    tay
    clc
    adc #.loword(RingMenu_NextAnimationState)
    tax
    lda f:RingMenu_NextAnimationState & $FF0000,x
    and #$00FF
    tax
    lda a:ringRadius
    cpy #$0005
    bne @checkExit
    cmp #$0024
    beq @nextState
    bra @done
@checkExit:
    cpy #$0006
    bne @nextState
    jsl RingMenu_HideSprites
    stz a:ringAnimState
    jmp RingMenu_WaitFrame
@nextState:
    stx a:ringAnimState
    jsr RingMenu_SwitchRing
@done:
    jsl RingMenu_AnimatePalettes
    rts

; Next ringAnimState after states 0-6.
RingMenu_NextAnimationState:
    .byte $00, $02, $01, $04, $03, $00, $00

; ringIndex += ringAnimDir: rings 0-3 wrap; the equipment rings (ringModeFlags bit 3) are
; 4-6; the sell shop cycles rings 0, 4, 5, 6; for character 0 a backward step onto ring 1
; (the magic ring) lands on ring 0 instead.
RingMenu_StepRingIndex:
    sep #$30
    .a8
    .i8
    lda #$08
    bit a:ringModeFlags
    beq @checkSellShop
    lda a:ringAnimDir
    ldx #$06
    clc
    adc a:ringIndex
    cmp #$04
    bcc @store
    tax
    cmp #$07
    bcc @store
    ldx #$04
    bra @store
@checkSellShop:
    lda a:shopMode
    cmp #SHOP_MODE_SELL
    bne @normalRings
@nextSellRing:
    lda a:ringIndex
    ldx #$06
    clc
    adc a:ringAnimDir
    bmi @storeSellRing
    tax
    cmp #$07
    bcc @storeSellRing
    ldx #RING_ITEMS
@storeSellRing:
    stx a:ringIndex
    cpx #$00
    beq @store
    cpx #$04
    bcc @nextSellRing
    bra @store
@normalRings:
    lda a:ringIndex
    ldx #$03
    clc
    adc a:ringAnimDir
    bmi @checkCharacter0
    tax
    cmp #$04
    bcc @checkCharacter0
    ldx #$00
@checkCharacter0:
    lda a:ringCharacter
    bne @store
    cpx #$01
    bne @store
    lda a:ringAnimDir
    bpl @store
    ldx #$00
@store:
    txa
    sta a:ringIndex
    rep #$20
    .a16
    rts

; Plays the ring-switch sound (RingMenu_SoundSwitchRingBack in state 3, else
; RingMenu_SoundSwitchRing).
RingMenu_PlaySwitchSound:
    sep #$20
    .a8
    lda a:ringAnimState
    cmp #RING_STATE_FLY_IN
    bne @forward
    jsl RingMenu_SoundSwitchRingBack
    bra @done
@forward:
    jsl RingMenu_SoundSwitchRing
@done:
    rts

; Sound, then RingMenu_Layout of the current ring.
RingMenu_Rebuild:
    jsr RingMenu_PlaySwitchSound
    bra RingMenu_Layout

; Sound, then the next ring in ringAnimDir that is not empty, then RingMenu_Layout.
RingMenu_SwitchRing:
    jsr RingMenu_PlaySwitchSound

; Entry: RingMenu_StepRingIndex, then falls into RingMenu_Layout (which comes back here while
; the ring is empty).
RingMenu_SwitchToNonEmptyRing:
    jsr RingMenu_StepRingIndex

; Lays a ring out: hides the sprites, loads its entries (RingMenu_LoadEntries), centre and
; count (RingMenu_MeasureRing), uploads icons and palettes, radius 0 for state 1 (else $E8)
; and start angle $48 (else -$168), owner marker and cursor sprites, and one
; ringEntrySprites record per entry (tile, palette: three icons per palette row, angle
; from the angle table + ringRotation).
RingMenu_Layout:
@tileNumber = $01                       ; stack: icon tile number (+ $E0)
    sep #$20
    .a8
    stz a:ringRepeatDelay
    stz a:ringRotateDir
    jsr RingMenu_SetCharacterRecord
    jsl RingMenu_HideSprites
    jsl RingMenu_LoadEntries
    jsr RingMenu_MeasureRing
    beq RingMenu_SwitchToNonEmptyRing
    jsr RingMenu_UploadIconsAndPalettes
    rep #$30
    .a16
    .i16
    ldx #$0000
    ldy #$0048
    lda a:ringAnimState
    cmp #RING_STATE_GROW
    beq @setRadius
    ldx #$00E8
    ldy #$FE98
@setRadius:
    stx a:ringRadius
    sty a:ringRotation
    stz a:entryBlinkTimer
    jsl RingMenu_HideMarkerSprites
    ldx #.loword(oamBuffer+$2C)
    lda #$0001
    jsr RingMenu_GetSpriteAttr
    clc
    adc #$010A
    sta z:OamBuffer::entries+OamEntry::tile,x
    lda #$0002
    jsr RingMenu_GetSpriteAttr
    clc
    adc #$010C
    sta z:OamBuffer::entries+$4+OamEntry::tile,x
    lda #$0003
    jsr RingMenu_GetSpriteAttr
    clc
    adc #$010E
    sta z:OamBuffer::entries+$8+OamEntry::tile,x
    ldx #.loword(oamBuffer+$38)
    lda a:ringCentreX
    and #$00FF
    ora #$E800
    sec
    sbc #$0008
    sta z:OamBuffer::entries+OamEntry::posX,x
    sta z:OamBuffer::entries+$8+OamEntry::posX,x
    clc
    adc #$0010
    sta z:OamBuffer::entries+$4+OamEntry::posX,x
    sta z:OamBuffer::entries+$C+OamEntry::posX,x
    lda a:ringCharacter
    and #$00FF
    inc a
    jsr RingMenu_GetSpriteAttr
    clc
    adc #$0108
    sta z:OamBuffer::entries+OamEntry::tile,x
    ora #$4000
    sta z:OamBuffer::entries+$4+OamEntry::tile,x
    ora #$8000
    sta z:OamBuffer::entries+$C+OamEntry::tile,x
    and #$BFFF
    sta z:OamBuffer::entries+$8+OamEntry::tile,x
    ldx #.loword(ringEntrySprites)
    ldy #$0000
    lda a:ringEntryCount
    and #$00FF
@nextEntry:
    pha
    stz z:RingEntrySprite::state,x
    stz z:RingEntrySprite::screenX,x
    lda #$00E8
    sta z:RingEntrySprite::screenY,x
    jsr RingMenu_SetOwnerMarker
    tya
    asl a
    cpy #$0008
    bcc @tileBase
    clc
    adc #$0010
@tileBase:
    clc
    adc #$00E0
    pha
    lda a:ringFlags
    and #$0001
    beq @addPaletteBank
    lda #$0800
@addPaletteBank:
    clc
    adc @tileNumber,s
    ora #$3000
    cpy #$0003
    jsr RingMenu_NextPaletteIfCarry
    cpy #$0006
    jsr RingMenu_NextPaletteIfCarry
    cpy #$0009
    jsr RingMenu_NextPaletteIfCarry
    sta z:RingEntrySprite::tileAttr,x
    lda a:rlEntryFlags
    bpl @setAngle
    lda z:RingEntrySprite::state,x
    ora #$8000
    sta z:RingEntrySprite::state,x
@setAngle:
    pla
    tya
    asl a
    clc
    adc a:ringAngleTable
    phx
    tax
    lda f:^RingMenu_Angles << 16,x
    plx
    clc
    adc a:ringRotation
    and #$03FF
    sta z:RingEntrySprite::angle,x
    txa
    clc
    adc #$0010
    tax
    iny
    pla
    dec a
    beq RingMenu_GetSpriteAttrDone
    jmp @nextEntry

; A + $200 (next palette in the OAM attribute word) when carry is set.
RingMenu_NextPaletteIfCarry:
    bcc @done
    clc
    .a16
    adc #$0200
@done:
    rts

; Owner marker of entry Y: copies ringEntryFlags[Y] to rlEntryFlags; when its owner (bits 0-1)
; names a character whose actor slotState is 1, markerOam = that character's marker OAM
; entry (oamBuffer + $2C + 4 * (owner - 1)), else 0. In: X = RingEntrySprite record.
RingMenu_SetOwnerMarker:
@ownerTimes2 = $01                      ; stack: (owner - 1) * 2; its high byte is the owner's actor offset
    rep #$30
    .a16
    .i16
    stz z:RingEntrySprite::markerOam,x
    phx
    tya
    asl a
    tax
    lda a:ringEntryFlags,x
    sta a:rlEntryFlags
    and #$0003
    plx
    ora #$0000
    beq @done
    dec a
    asl a
    pha
    xba
    phx
    tax
    lda f:actors+Actor::slotState,x
    plx
    and #$00FF
    dec a
    beq @ownerPresent
    lda #$0000
    bra @storeMarker
@ownerPresent:
    lda @ownerTimes2,s
    asl a
    clc
    adc #$082C
@storeMarker:
    sta z:RingEntrySprite::markerOam,x
    pla
@done:
    rts

; JSL form of RingMenu_GetSpriteAttr.
RingMenu_GetSpriteAttrFar:
    jsr RingMenu_GetSpriteAttr
    rtl

; JSL form of RingMenu_GetPaletteIndex.
RingMenu_GetPaletteIndexFar:
    jsr RingMenu_GetPaletteIndex
    rtl

; Out: A = (palette index of A) << 9 | $3000 (OAM attribute word, priority 3).
RingMenu_GetSpriteAttr:
    jsr RingMenu_GetPaletteIndex
    xba
    asl a
    .a16
    ora #$3000

; Shared RTS (end of RingMenu_Layout's entry loop).
RingMenu_GetSpriteAttrDone:
    rts

; Out: A = A + 4, or A unchanged when ringFlags bit 0 is set; 0-7, A 16-bit.
RingMenu_GetPaletteIndex:
@paletteIndex = $01                     ; stack: A at entry; + 4 when ringFlags bit 0 is clear
    sep #$20
    .a8
    pha
    lda a:ringFlags
    and #$01
    beq @addFour
    lda #$00
    bra @addIndex
@addFour:
    lda #$04
@addIndex:
    clc
    adc @paletteIndex,s
    sta @paletteIndex,s
    pla
    rep #$20
    .a16
    and #$0007
    rts

; Measures the ring: centre from ringCharacter's actor (screenX - 8, screenY - $15 / - $12;
; buy shop: the shopkeeper ringArgX, y - $31, and ringCharRecord = its actor + $180; sell /
; forge: y - 8), then RingMenu_CountEntries.
RingMenu_MeasureRing:
    rep #$30
    .a16
    .i16
    ldy #$FFEB
    lda a:ringCharacter
    and #$000F
    xba
    asl a
    tax
    cpx #$0400
    bcc @setCentre
    ldy #$FFEE
@setCentre:
    jsr RingMenu_SetCentre
    lda a:shopMode
    and #$00FF
    beq RingMenu_CountEntries
    dec a
    beq RingMenu_CentreOnShopkeeper
    ldy #$FFF8
    jsr RingMenu_SetCentre
    bra RingMenu_CountEntries

; ringCentreX = screenX - 8 and ringCentreY = screenY + Y of the actor at X (actor offset).
RingMenu_SetCentre:
@offsetY = $01                          ; stack: Y at entry: added to the actor's screen Y
    lda f:actors+Actor::screenX,x
    sec
    .a16
    sbc #$0008
    sta a:ringCentreX
    phy
    lda f:actors+Actor::screenY,x
    clc
    adc @offsetY,s
    sta a:ringCentreY
    ply
    rts

; Buy shop: ringCharRecord = actor ringArgX + $180, centre on that actor (y - $31), then falls
; into RingMenu_CountEntries.
RingMenu_CentreOnShopkeeper:
    ldx a:ringArgX
    txa
    clc
    .a16
    adc #.loword(actors+Actor::typeId)
    sta a:ringCharRecord
    .i16
    ldy #$FFCF
    jsr RingMenu_SetCentre

; ringEntryCount from the $FFFF end of ringEntryWords, ringAngleTable = RingMenu_Angles[count -
; 1], ringCharOffset = ringCharacter * $200. Out: zero flag set when the ring is empty (first
; word $FFFF, or the first entry is RingMenu_DiscardEntryWord).
RingMenu_CountEntries:
    .i16
    ldx #$0000
@countEntries:
    lda a:ringEntryWords,x
    .a16
    cmp #$FFFF
    beq @storeCount
    inx
    inx
    bra @countEntries
@storeCount:
    txa
    lsr a
    sep #$20
    .a8
    sta a:ringEntryCount
    rep #$20
    .a16
    and #$00FF
    dec a
    asl a
    tax
    lda f:RingMenu_Angles,x
    sta a:ringAngleTable
    lda a:ringCharacter
    and #$00FF
    asl a
    xba
    and #$0600
    sta a:ringCharOffset
    lda a:ringEntryWords
    sec
    sbc #$FFFF
    beq @done
    lda a:ringEntryWords
    sec
    sbc f:RingMenu_DiscardEntryWord
@done:
    rts

; Selection with B: clears ringModeFlags bit 1 and ringResultFlags bits 4-7; shops go to
; Shop_Confirm; a disabled entry (ringEntryFlags $4000) goes to RingMenu_RefuseEquip; on
; rings 3-6 the confirm sound plays and the first press only picks the entry (ringModeFlags
; bit 6, pickedCursor / pickedOwner). Else ringRunning = 0, menuResultKind = ring (rings
; 0-3 only) and jumps through RingMenu_SelectHandlers.
RingMenu_ConfirmSelection:
    sep #$30
    .a8
    .i8
    lda #$02
    trb a:ringModeFlags
    lda #$F0
    trb a:ringResultFlags
    lda a:shopMode
    beq @checkDisabled
    jmp Shop_Confirm
@checkDisabled:
    sep #$30
    lda a:ringCursor
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda a:ringEntryFlags,x
    and #$4000
    bne @disabled
    sep #$20
    .a8
    lda a:ringIndex
    cmp #RING_WEAPONS
    bcc @dispatch
    jsl RingMenu_SoundConfirm
    lda #$40
    bit a:ringModeFlags
    bne @dispatch
    tsb a:ringModeFlags
    lda a:ringCursor
    sta a:pickedCursor
    jsr RingMenu_MarkSelectedEntry
    sta a:pickedOwner
    rts
@disabled:
    jmp RingMenu_RefuseEquip
@dispatch:
    sep #$30
    .i8
    stz a:ringRunning
    lda a:ringIndex
    cmp #RING_HEAD
    bcs @callHandler
    sta a:menuResultKind
@callHandler:
    asl a
    tax
    rep #$30
    .a16
    .i16
    jmp (.loword(RingMenu_SelectHandlers),x)

; Handlers per ring for RingMenu_ConfirmSelection: item, spell, setting, weapon, armour x3.
RingMenu_SelectHandlers:
    .addr .loword(RingMenu_UseItem)
    .addr .loword(RingMenu_CastSpell)
    .addr .loword(RingMenu_SelectSetting)
    .addr .loword(RingMenu_SelectWeapon)
    .addr .loword(RingMenu_SelectEquipment)
    .addr .loword(RingMenu_SelectEquipment)
    .addr .loword(RingMenu_SelectEquipment)

; Uses the item under the cursor (ringCursors entry of the item ring): menuResultCharacters =
; ringCharacter, menuResultId = item. Items 6 and 7 go to RingMenu_UseFieldItem; others pick a
; target (Target_FindCandidates: none -> RingMenu_Refuse; Target_Choose: cancel ->
; RingMenu_CancelSelection), apply the effect (Stub_Item_ApplyEffect with A = item, X =
; target actor) and take one from the stack (items 8 and 9 stay).
RingMenu_UseItem:
    sep #$30
    .a8
    .i8
    lda a:ringCharacter
    sta a:menuResultCharacters
    ldx a:ringCursors
    lda f:inventoryItems,x
    and #$1F
    sta a:menuResultId
    cmp #$06
    beq RingMenu_UseFieldItem
    cmp #$07
    beq RingMenu_UseFieldItem
    sep #$30
    lda #$00
    sta a:menuTargeting
    jsl Target_FindCandidates
    beq RingMenu_Refuse
    jsl Target_Choose
    bne RingMenu_CancelSelection
    jsl RingMenu_SoundConfirm
    jsr RingMenu_GetTargetResult
    rep #$30
    .a16
    .i16
    ldx a:targetCursor
    lda z:$00,x
    and #$0E00
    tax
    lda a:menuResultId
    jsl Stub_Item_ApplyEffect
    sep #$30
    .a8
    .i8
    lda a:menuResultId
    cmp #$08
    beq @done
    cmp #$09
    beq @done
    ldx a:ringCursors
    lda #$FF
    jsl Inventory_AdjustItemCount
@done:
    rts

; Refuse sound, then RingMenu_CancelSelection.
RingMenu_Refuse:
    jsl RingMenu_SoundRefuse

; ringResultFlags bit 4 (refused) and RingMenu_ResetResult.
RingMenu_CancelSelection:
    sep #$20
    .a8
    lda #$10
    tsb a:ringResultFlags
    jmp RingMenu_ResetResult

; Items 6 and 7: allowed only with mapHeaderByte4 bit 6 / 7 set (confirm sound, return);
; else prints the item's message (pointer table at EventScripts_High+2946, bank CA) and
; branches to RingMenu_Refuse.
RingMenu_UseFieldItem:
    sep #$30
    .a8
    .i8
    ldx a:menuResultId
    lda #$80
    cpx #$07
    beq @checkAllowed
    lsr a
    cpx #$06
    beq @checkAllowed
    bra @allowed
@checkAllowed:
    bit a:mapHeaderByte4
    beq @notAllowed
@allowed:
    jsl RingMenu_SoundConfirm
    rts
@notAllowed:
    lda a:menuResultId
    clc
    adc #$38
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda f:EventScripts_High+2946,x
    tax
    lda #$00CA
    jsl RingMenu_PrintText
    bra RingMenu_Refuse

; Casts the spell under the cursor: RingMenu_SaveCursor, spell id from the spirit and index
; (RingMenu_GetSelectedSpell, also to ringHelpText+3), MP check (RingMenu_CheckSpellCost;
; fails: refuse sound, result reset), target choice (none: refuse sound, wait for B
; released; none or cancel -> RingMenu_CancelSelection); then menuResultId = ringCharacter,
; RingMenu_WriteSpellCast and Stub_Spell_BeginCast with X = caster actor.
RingMenu_CastSpell:
    jsl RingMenu_SaveCursor
    jsl RingMenu_GetSelectedSpell
    sep #$20
    .a8
    sta a:ringHelpText+3
    rep #$30
    .a16
    .i16
    jsl RingMenu_CheckSpellCost
    bcs @chooseTarget
    jsl RingMenu_SoundRefuse
    jmp RingMenu_ResetResult
@chooseTarget:
    sep #$20
    .a8
    sta a:castMpLeftUnread
    stx a:castMpFieldUnread
    jsl Target_FindCandidates
    beq @noTarget
    jsl Target_Choose
    beq @cast
    jmp RingMenu_CancelSelection
@noTarget:
    jsl RingMenu_SoundRefuse
@waitRelease:
    rep #$20
    .a16
    jsr RingMenu_NextFrame
    jsr RingMenu_Animate
    lda a:ringPad
    and #JOY_B
    bne @waitRelease
    jmp RingMenu_CancelSelection
@cast:
    jsl RingMenu_SoundConfirm
    sep #$20
    .a8
    lda a:ringCharacter
    sta a:menuResultId
    jsr RingMenu_GetTargetResult
    jsr RingMenu_WriteSpellCast
    rep #$30
    .a16
    lda a:ringCharacter
    and #$0003
    xba
    asl a
    tax
    jsl Stub_Spell_BeginCast
    rts

; Writes the cast into the caster's actor (ringCharRecord - $10 = actor + $170): spellId,
; spellSpirit, spellTargetCount and spellTargets (slot + 1 of one target, or of every
; candidate in targetCandidates, enemies + 3).
RingMenu_WriteSpellCast:
    rep #$30
    .a16
    .i16
    lda a:ringCharRecord
    clc
    adc #$FFF0
    tax
    sep #$20
    .a8
    lda a:ringSelectedId
    sta f:$7E0000+Actor::spellId-Actor::spellId,x
    lda a:ringSubIndex
    sta f:$7E0000+Actor::spellSpirit-Actor::spellId,x
    lda #$00
    sta f:$7E0000+Actor::spellTargets-Actor::spellId,x
    sta f:$7E0000+Actor::spellTargets+1-Actor::spellId,x
    sta f:$7E0000+Actor::spellTargets+2-Actor::spellId,x
    sta a:castTargetCount
    phx
    ldx a:targetCursor
    lda z:$01,x
    plx
    cmp #$FF
    beq @allTargets
    and #$0E
    lsr a
    inc a
    sta f:$7E0000+Actor::spellTargets-Actor::spellId,x
    lda #$01
    sta f:$7E0000+Actor::spellTargetCount-Actor::spellId,x
    rts
@allTargets:
    ldy #$0000
    lda a:menuTargeting
    bpl @firstTarget
    iny
    iny
    iny
@firstTarget:
    tya
    phx
    inc a
    ldy a:targetCandidates
    cpy #$0000
    beq @secondTarget
    sta f:$7E0000+Actor::spellTargets-Actor::spellId,x
    inc a:castTargetCount
    inx
@secondTarget:
    inc a
    ldy a:targetCandidates+2
    cpy #$0000
    beq @thirdTarget
    sta f:$7E0000+Actor::spellTargets-Actor::spellId,x
    inc a:castTargetCount
    inx
@thirdTarget:
    inc a
    ldy a:targetCandidates+4
    cpy #$0000
    beq @storeCount
    sta f:$7E0000+Actor::spellTargets-Actor::spellId,x
    inc a:castTargetCount
@storeCount:
    plx
    lda a:castTargetCount
    sta f:$7E0000+Actor::spellTargetCount-Actor::spellId,x
    rts

; Out: carry set when the caster may cast: its effectState is 0 or $40 and the mp of the
; casting character (actor 1 for character 1, else actor 2) >= menuSpellCost. Far (RTL).
RingMenu_CheckSpellCost:
    rep #$30
    .a16
    .i16
    lda a:ringCharRecord
    clc
    adc #.loword(Actor::effectState-Actor::typeId)
    tax
    sep #$20
    .a8
    lda f:$7E0000+Actor::effectState-Actor::effectState,x
    beq @checkMp
    cmp #$40
    bne @cannotCast
@checkMp:
    ldx #$0186
    lda a:ringCharacter
    and #$01
    bne @compareMp
    ldx #$0386
@compareMp:
    lda f:actors+.sizeof(Actor),x
    sec
    sbc a:menuSpellCost
    bcs @done
@cannotCast:
    clc
@done:
    rtl
