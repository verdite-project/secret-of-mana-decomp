; ringmenu/target.s
; D0:DA60-D0:DEFB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Target_FindCandidates, Target_Choose, RingMenu_AnimateSwap, Debug_ShowLeaderPosition

; Collects up to three targets into targetCandidates: allies (7E:E000) or enemies (7E:E600,
; menuTargeting bit 7), each through Target_CheckCandidate; targetCandidates+6 = $FFFF
; ('all' allowed, menuTargeting bit 0) or $FFFE. Out: A = targetCount (one target: no
; 'all'), 16-bit, zero flag set when there is none (the callers branch on it). Far (RTL).
Target_FindCandidates:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$FFFF
    lda a:menuTargeting
    bit #$01
    bne @storeAllFlag
    dex
@storeAllFlag:
    stx a:targetCandidates+6
    ldx #.loword(actors)
    lda a:menuTargeting
    bpl @collect
    ldx #.loword(actors+3*.sizeof(Actor))
@collect:
    rep #$20
    .a16
    stz a:targetCount
    ldy #.loword(targetCandidates)
    jsr Target_CheckCandidate
    jsr Target_CheckCandidate
    jsr Target_CheckCandidate
    lda a:targetCount
    and #$00FF
    dec a
    bne @done
    pha
    lda #$FFFE
    sta a:targetCandidates+6
    pla
@done:
    inc a
    rtl

; Stores actor X in the candidate slot Y when it is on screen (x 8-$F7, y < $D8), present (byte 0
; = 1) and fits: enemies with typeId bit 7 only with menuTargeting bit 5 and typeId $EA; allies with
; menuTargeting bit 6 only actor 0 while weaponGrades+1 bits 6-7 = 1; item 4 needs a status bit of
; $73FC, item 5 and spell $21 need status bit 15 (dead); all others must not have it (typeId $54
; and $55 always pass). Counts targetCount. X += $200, Y += 2.
Target_CheckCandidate:
    rep #$30
    .a16
    .i16
    phx
    lda #$0000
    sta a:$0000,y
    lda f:$7E0000+Actor::screenX,x
    cmp #$0008
    bcc @toReject
    cmp #$00F8
    bcs @toReject
    lda f:$7E0000+Actor::screenY,x
    cmp #$00D8
    bcs @toReject
    sep #$20
    .a8
    lda f:$7E0000+Actor::slotState,x
    dec a
    bne @toReject
    cpx #.loword(actors+3*.sizeof(Actor))
    bcc @ally
    lda a:menuTargeting
    bpl @checkMagicLock
    lda f:$7E0000+Actor::typeId,x
    bpl @checkAlive
@checkMagicLock:
    lda #$20
    bit a:menuTargeting
    beq @toReject
    lda f:$7E0000+Actor::typeId,x
    cmp #$EA
    beq @accept
@toReject:
    bra @next
@ally:
    lda #$40
    bit a:menuTargeting
    beq @checkUse
    cpx #.loword(actors)
    bne @next
    lda f:weaponGrades+1
    and #$C0
    cmp #$40
    bne @next
@checkUse:
    lda a:ringIndex
    bne @magicRing
    lda a:menuResultId
    cmp #$04
    beq @checkCurable
    cmp #$05
    bra @checkRevive
@checkCurable:
    rep #$20
    .a16
    lda f:$7E0000+Actor::status,x
    bit #$FFFF ^ (STATUS_FLINCH|STATUS_BARREL|STATUS_TRANSFORMED|STATUS_DEAD)
    beq @next
    sep #$20
    .a8
    bra @accept
@magicRing:
    dec a
    bne @checkAlive
    lda a:ringSelectedId
    cmp #$21
@checkRevive:
    bne @checkAlive
    lda f:$7E0000+Actor::status+1,x
    bpl @next
    bra @accept
@checkAlive:
    lda f:$7E0000+Actor::typeId,x
    cmp #$54
    beq @accept
    cmp #$55
    beq @accept
    lda f:$7E0000+Actor::status+1,x
    bmi @next
@accept:
    inc a:targetCount
    rep #$20
    .a16
    txa
    sta a:$0000,y
@next:
    rep #$20
    iny
    iny
    pla
    clc
    adc #.sizeof(Actor)
    tax
    rts

; Lets the player choose among targetCandidates (Left/Up and Right/Down move, B confirms,
; Y cancels and reopens the ring, RingMenu_ReopenFar). Starts on ringCharacter's slot for ally
; targeting, else the first non-empty slot; waits for B to be released first; ringModeFlags bit 5
; while choosing. Out: targetCursor = address of the chosen slot; zero flag set = confirmed (A = 0),
; clear = cancelled (A not kept). Far (RTL). Target_WaitRelease (inside) waits for the pad to be
; released, then continues the choose loop.
Target_Choose:
    jsl RingMenu_SoundConfirm
    jsl RingMenu_HideSprites
    sep #$30
    .a8
    .i8
    lda a:menuTargeting
    bmi @firstCandidate
    lda a:ringCharacter
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda a:targetCandidates,x
    php
    txa
    clc
    adc #.loword(targetCandidates)
    plp
    bne @storeCursor
@firstCandidate:
    rep #$30
    lda #.loword(targetCandidates)
    ldx a:targetCandidates
    bne @storeCursor
    lda #.loword(targetCandidates+2)
    ldx a:targetCandidates+2
    bne @storeCursor
    lda #.loword(targetCandidates+4)
@storeCursor:
    sta a:targetCursor
    sta a:ringArgX
    stz a:ringArgY
    jsr Target_MoveCursor
    sep #$20
    .a8
    lda #RING_CHOOSING_TARGET
    tsb a:ringModeFlags
    lda #$04
    tsb a:ringFlags
@frameLoop:
    jsl RingMenu_NextFrameFar
    jsr Target_DrawCursors
    rep #$20
    .a16
    lda a:ringPad
    bmi @frameLoop

Target_ChooseLoop:
    jsl RingMenu_NextFrameFar
    jsr Target_DrawCursors
    sep #$20
    .a8
    lda a:ringPad+1
    bit #.hibyte(JOY_Y)
    bne @finish
    bit #.hibyte(JOY_B)
    beq @checkMove
    lda #$00
@finish:
    pha
    lda #RING_CHOOSING_TARGET
    trb a:ringModeFlags
    pla
    rep #$20
    .a16
    bit #$0040
    beq @done
    php
    jsl RingMenu_ReopenFar
    plp
@done:
    rtl
@checkMove:
    sep #$20
    .a8
    lda a:ringPad+1
    .i16
    ldx #$FFFE
    bit #.hibyte(JOY_LEFT|JOY_UP)
    bne @move
    ldx #$0002
    bit #.hibyte(JOY_RIGHT|JOY_DOWN)
    beq Target_WaitReleaseDone
@move:
    jsl RingMenu_SoundCursor
    lda #$04
    tsb a:ringFlags
    stx a:ringArgY
    jsr Target_MoveCursor

Target_WaitRelease:
    jsl RingMenu_NextFrameFar
    jsr Target_DrawCursors
    sep #$20
    .a8
    lda a:ringPad+1
    and #.hibyte($FFFF ^ (JOY_START|JOY_SELECT|JOY_Y))
    bne Target_WaitRelease

Target_WaitReleaseDone:
    bra Target_ChooseLoop

; Moves targetCursor by ringArgY (+2 / -2) to the next non-empty slot, wrapping over the three
; candidates and the 'all' slot ($FFFE there is skipped), then falls through into Target_DrawCursors.
; When the search comes back to ringArgX it jumps into Target_WaitRelease (Target_Choose's loop)
; instead of returning, with its return address left on the stack (reached only when the slot
; at ringArgX is empty, which needs a call with no candidate at all).
Target_MoveCursor:
    rep #$30
    .a16
    .i16
    lda a:ringArgY
    clc
    adc a:targetCursor
    ldx #.loword(targetCandidates)
    cmp #.loword(targetCandidates+8)
    bcs @storeCursor
    tax
    cmp #.loword(targetCandidates)
    bcs @storeCursor
    ldx #.loword(targetCandidates+6)
@storeCursor:
    stx a:targetCursor
    lda z:$00,x
    bne @checkAllSlot
    lda a:targetCursor
    cmp a:ringArgX
    beq Target_WaitRelease
    bra Target_MoveCursor
@checkAllSlot:
    cmp #$FFFE
    beq Target_MoveCursor

; Draws the target cursor: on the chosen actor, or blinking on every candidate for 'all'.
Target_DrawCursors:
    .a16
    lda #.loword(oamBuffer+11*4)
    sta a:ringOamPtr
    jsl RingMenu_HideMarkerSprites
    ldx a:targetCursor
    lda z:$00,x
    inc a
    bne @drawOne
    lda a:targetBlink
    inc a
    cmp #$0002
    bcc @storeBlink
    lda #$0000
@storeBlink:
    sta a:targetBlink
    beq @done
    .i16
    ldx #.loword(targetCandidates)
    jsr Target_DrawCursor
    jsr Target_DrawCursor
@drawOne:
    jsr Target_DrawCursor
@done:
    rts

; Draws the cursor sprite over the actor in candidate slot X (an empty slot draws nothing; left
; of the actor near the right edge, flipped). Out: X += 2.
Target_DrawCursor:
    phx
    lda z:$00,x
    beq @next
    tax
    sep #$20
    .a8
    lda f:$7E0000+Actor::screenY,x
    sec
    sbc #$16
    sec
    sbc f:$7E0000+Actor::height,x
    xba
    .i16
    ldy #$0120
    lda f:$7E0000+Actor::screenX,x
    clc
    adc #$04
    cmp #$F0
    bcc @writeSprite
    sec
    sbc #$18
    ldy #$4120
@writeSprite:
    rep #$20
    .a16
    ldx a:ringOamPtr
    sta z:$00,x
    inx
    inx
    lda #$0001
    jsl RingMenu_GetSpriteAttrFar
    sta z:$00,x
    tya
    clc
    adc z:$00,x
    sta z:$00,x
    inx
    inx
    stx a:ringOamPtr
@next:
    plx
    inx
    inx
    rts

; Equipment swap between two characters: when a swap was done (ringResultFlags bit 5 with
; result 2) flies the two icons from one character to the other. Far (RTL).
RingMenu_AnimateSwap:
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:menuResultKind
    cmp #MENU_RESULT_EQUIPMENT
    bne @done
    lda #$20
    bit a:ringResultFlags
    beq @done
    jsr RingMenu_SetupSwapFlights
    jsl RingMenu_SoundSwapStart
@frameLoop:
    jsl RingMenu_NextFrameFar
    jsr RingMenu_StepSwapFlights
    sep #$30
    .i8
    lda a:ringRunning
    beq @frameLoop
    jsl RingMenu_WaitFrameFar
    jsl RingMenu_SoundSwapEnd
@done:
    plp
    rtl

; Sets up the two flights (swapFlightA / B): start over each character (esPickedOwner,
; esCursorOwner), x and y velocity towards the other, OAM entry of the picked entry
; (pickedCursor) and of the cursor entry; falls through into RingMenu_SetFlightSprite. ringRunning = 0.
RingMenu_SetupSwapFlights:
    rep #$30
    .a16
    .i16
    stz a:ringRunning
    sep #$20
    .a8
    ldx a:esPickedOwner
    ldy #.loword(swapFlightA)
    jsr RingMenu_SetFlightStart
    ldx a:esCursorOwner
    ldy #.loword(swapFlightB)
    jsr RingMenu_SetFlightStart
    ldx #.loword(swapFlightA)
    lda a:swapFlightB
    sta a:flightPartnerCoord
    lda a:swapFlightA
    jsr RingMenu_SetFlightVelocity
    ldx #.loword(swapFlightA+4)
    lda a:swapFlightB+1
    sta a:flightPartnerCoord
    lda a:swapFlightA+1
    jsr RingMenu_SetFlightVelocity
    rep #$30
    .a16
    ldx #.loword(swapFlightA)
    lda a:pickedCursor
    jsr RingMenu_SetFlightSprite
    ldx #.loword(swapFlightB)
    lda a:ringCursor

; OAM entry of flight X: SwapFlight::oamEntry = $0848 + 4 * A (entry index, low byte).
RingMenu_SetFlightSprite:
    .a16
    and #$00FF
    asl a
    asl a
    clc
    adc #.loword(oamBuffer+18*4)
    sta z:SwapFlight::oamEntry,x
    rts

; Velocity of a flight on one axis: X = flight (velX) or flight + 4 (velY); A = own coordinate,
; flightPartnerCoord = the partner's. Velocity = distance * 256 / $33 (8.8, signed, toward the partner),
; the partner (X + $10) gets the negative; both fraction bytes cleared. Entered with A 8-bit; P restored.
RingMenu_SetFlightVelocity:
    sep #$20
    .a8
    php
    sta a:flightOwnCoord
    .i16
    ldy #$FFFF
    sec
    sbc a:flightPartnerCoord
    bcs @divide
    lda a:flightPartnerCoord
    sec
    sbc a:flightOwnCoord
    ldy #$0001
@divide:
    rep #$20
    .a16
    xba
    and #$FF00
    phy
    tay
    php
    sep #$20
    .a8
    lda #$33
    jsl Math_Divide
    rep #$20
    .a16
    lda a:RDDIVL
    plp
    ply
    cpy #$FFFF
    bne @storeVelocity
    eor #$FFFF
    inc a
@storeVelocity:
    sta z:$04,x
    eor #$FFFF
    inc a
    sta z:$14,x
    lda #$0000
    sta z:$06,x
    sta z:$16,x
    plp
    rts

; Start of a flight over the actor at X: x = screenX - 8, y = screenY - $18, vertical speed $50.
RingMenu_SetFlightStart:
    sep #$20
    .a8
    lda f:actors+Actor::screenX,x
    sec
    sbc #$08
    sta a:SwapFlight::posX,y
    lda f:actors+Actor::screenY,x
    sec
    sbc #$18
    sta a:SwapFlight::posY,y
    lda #$00
    sta a:SwapFlight::height,y
    lda #$50
    sta a:SwapFlight::liftSpeed,y
    rts

; One frame of both flights: RingMenu_StepFlight for swapFlightA, then falls through into it for
; swapFlightB.
RingMenu_StepSwapFlights:
    rep #$30
    .a16
    .i16
    ldx #.loword(swapFlightA)
    jsr RingMenu_StepFlight
    rep #$30
    ldx #.loword(swapFlightB)

; Moves flight X one frame: liftSpeed falls by 3, height += liftSpeed / 8 (signed); posX / posY
; step by velX / velY (8.8) and the OAM entry gets (posX, posY - height; y $E8 when $F0 or more).
; When height wraps to $E8 or more (the arc is back down) the sprite is hidden (y = $E8) and
; ringRunning is incremented.
RingMenu_StepFlight:
@screenY = $01                          ; stack: -height, then posY - height
@screenYHigh = $01                      ; stack: screen Y in the high byte; ored with posX into the OAM word
    lda z:SwapFlight::oamEntry,x
    tay
    sep #$20
    .a8
    lda z:SwapFlight::liftSpeed,x
    sec
    sbc #$03
    sta z:SwapFlight::liftSpeed,x
    lsr a
    lsr a
    lsr a
    bit #$10
    beq @addLift
    ora #$E0
@addLift:
    clc
    adc z:SwapFlight::height,x
    sta z:SwapFlight::height,x
    cmp #$E8
    bcs @flightEnded
    eor #$FF
    inc a
    pha
    rep #$20
    .a16
    lda z:SwapFlight::fracY,x
    clc
    adc z:SwapFlight::velY,x
    sep #$20
    .a8
    sta z:SwapFlight::fracY,x
    xba
    clc
    adc z:SwapFlight::posY,x
    sta z:SwapFlight::posY,x
    clc
    adc @screenY,s
    sta @screenY,s
    pla
    cmp #$F0
    bcc @clampY
    lda #$E8
@clampY:
    xba
    rep #$20
    .a16
    and #$FF00
    pha
    lda z:SwapFlight::fracX,x
    clc
    adc z:SwapFlight::velX,x
    sep #$20
    .a8
    sta z:SwapFlight::fracX,x
    xba
    clc
    adc z:SwapFlight::posX,x
    sta z:SwapFlight::posX,x
    rep #$20
    .a16
    and #$00FF
    ora @screenYHigh,s
    sta a:OamEntry::posX,y
    pla
    rts
@flightEnded:
    sep #$20
    .a8
    inc a:ringRunning
    lda #$E8
    sta a:OamEntry::posY,y
    rts

; When event flag $F5 is set, shows the leader's (actor 0) xPos and yPos bits 4-11 as hex digits
; (two per coordinate): one 16x16 sprite at OAM entry 127 (x $10, y $B0, tile $150) whose four tiles
; are drawn from Gfx_DebugHexFont into VRAM $7500/$7510/$7600/$7610; waits a frame. Far (RTL).
Debug_ShowLeaderPosition:
    rep #$30
    .a16
    .i16
    lda f:eventFlags+245
    and #$00FF
    beq @done
    lda #$B010
    sta a:oamBuffer+$1FC+OamEntry::posX
    lda #$3350
    sta a:oamBuffer+$1FC+OamEntry::tile
    lda f:actors+Actor::xPos
    jsr Debug_SplitCoordinate
    sep #$30
    .a8
    .i8
    sta a:ringEntryWords
    sty a:ringEntryWords+1
    rep #$30
    .a16
    .i16
    lda f:actors+Actor::yPos
    jsr Debug_SplitCoordinate
    sep #$30
    .a8
    .i8
    sta a:ringEntryWords+2
    sty a:ringEntryWords+3
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$7500
    jsr Debug_UploadHexDigit
    lda #$7510
    jsr Debug_UploadHexDigit
    lda #$7600
    jsr Debug_UploadHexDigit
    lda #$7610
    jsr Debug_UploadHexDigit
    jsl RingMenu_WaitFrameFar
@done:
    rtl

; Uploads the hex digit of nibble ringEntryWords[X] (low nibble) to VRAM word address A: builds a
; 4bpp tile in savedIconPalettes (plane 0 = $FF, planes 1-3 = the font row: colour 15 on 1) and DMAs
; its 32 bytes by channel 5. X += 1.
Debug_UploadHexDigit:
    phx
    pha
    lda a:ringEntryWords,x
    .a16
    and #$000F
    asl a
    asl a
    asl a
    tax
    .i16
    ldy #$0000
@copyRows:
    phx
    sep #$20
    .a8
    lda f:Gfx_DebugHexFont,x
    tyx
    sta f:savedIconPalettes+1,x
    sta f:savedIconPalettes+16,x
    sta f:savedIconPalettes+17,x
    lda #$FF
    sta f:savedIconPalettes,x
    rep #$20
    .a16
    plx
    inx
    iny
    iny
    cpy #$0010
    bne @copyRows
    pla
    sep #$10
    .i8
    sta a:VMADDL
    ldx #DMAP_2REGS
    stx a:DMAP5
    ldx #<VMDATAL
    stx a:BBAD5
    lda #.loword(savedIconPalettes)
    sta a:A1TL5
    ldx #^savedIconPalettes
    stx a:A1B5
    lda #$0020
    sta a:DASL5
    ldx #DMA_CH5
    stx a:MDMAEN
    rep #$30
    .i16
    plx
    inx
    rts

; Out: Y = A >> 4, A = A with its bytes swapped.
Debug_SplitCoordinate:
    rep #$30
    .a16
    .i16
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    tay
    pla
    xba
    rts
    .byte $30, $48, $4A, $4A, $4A, $4A, $A8, $68, $EB, $60, $4A, $4A, $A8, $68, $EB
