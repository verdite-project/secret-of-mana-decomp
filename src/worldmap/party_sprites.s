; worldmap/party_sprites.s
; C0:9DFC-C0:A462  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export WorldMap_DrawPartyFlying, WorldMap_DrawFlammieOverhead, WorldMap_FlammieFramePtrs

; Scripted flight with flightMode 0 (spin down to land): advances the low byte of partyFramePtr every 4 frames
; (0, $30, $60, $90), sets its high byte to $E7 (worldPartyFramePieces) and oamIndex = 0 and draws the party members (DB = $7E).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts, 16-bit index.
WorldMap_DrawPartyFlying:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda z:frameCounter
    and #$03
    bne @draw
    lda z:partyFramePtr
    clc
    adc #$30
    cmp #$C0
    bcc @storeFrame
    lda #$00
@storeFrame:
    sta z:partyFramePtr
@draw:
    lda #$E7
    sta z:partyFramePtr+1
    stz z:oamIndex
    stz z:oamIndex+1
    jsr WorldMap_DrawPartyMembers
    plb
    rts

; Draws the party members whose slotState is 1-$7F (actor slots 0-2): one at the screen centre
; (128, 112), two at (128, 112) and (128, 144), all three by WorldMap_DrawThreePartyMembers; sets
; the large-size bits in oamHighBuffer for the sprites drawn. With slots 0 and 1 both absent,
; slot 2 is drawn without being tested. Expects oamIndex = 0, DB = $7E.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
WorldMap_DrawPartyMembers:
    lda a:.loword(actors+Actor::slotState)
    beq @no0
    bmi @no0
    lda a:.loword(actors+$200+Actor::slotState)
    beq @no1
    bmi @no1
    lda a:.loword(actors+$400+Actor::slotState)
    beq @only0And1
    bmi @only0And1
    bra @allThree
@no1:
    lda a:.loword(actors+$400+Actor::slotState)
    beq @only0
    bmi @only0
    bra @only0And2
@no0:
    lda a:.loword(actors+$200+Actor::slotState)
    beq @only2
    bmi @only2
    lda a:.loword(actors+$400+Actor::slotState)
    beq @only1
    bmi @only1
    bra @only1And2
@only0:
    .a8
    lda #$00
    bra WorldMap_DrawPartyMemberCentre
@only1:
    lda #$10
    bra WorldMap_DrawPartyMemberCentre
@only2:
    lda #$20
    bra WorldMap_DrawPartyMemberCentre
@only0And1:
    lda #$10
    xba
    lda #$00
    bra @drawPair
@only0And2:
    lda #$20
    xba
    lda #$00
    bra @drawPair
@only1And2:
    lda #$20
    xba
    lda #$10
    bra @drawPair
@allThree:
    bra WorldMap_DrawThreePartyMembers
@drawPair:
    rep #$20
    .a16
    pha
    jsr WorldMap_DrawPartyMemberCentre
    rep #$20
    pla
    xba
    and #$00FF
    clc
    adc z:partyFramePtr
    .i16
    ldx #$0080
    ldy #$0090
    jsr WorldMap_DrawPartySprite
    sep #$20
    .a8
    lda a:oamHighBuffer+1
    ora #$AA
    sta a:oamHighBuffer+1
    rts

; Draws one party sprite at (128, 112) and sets the large-size bits of sprites 0-3 in
; oamHighBuffer. In: A = character offset (0, $10, $20), added to partyFramePtr.
WorldMap_DrawPartyMemberCentre:
    rep #$20
    .a16
    and #$00FF
    clc
    adc z:partyFramePtr
    .i16
    ldx #$0080
    ldy #$0070
    jsr WorldMap_DrawPartySprite
    sep #$20
    .a8
    lda a:oamHighBuffer
    ora #$AA
    sta a:oamHighBuffer
    rts

; Draws three party sprites at (128, 112), (96, 128), (160, 128).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
WorldMap_DrawThreePartyMembers:
    rep #$20
    .a16
    lda #$0000
    jsr WorldMap_DrawPartyMemberCentre
    rep #$20
    lda z:partyFramePtr
    clc
    adc #$0010
    .i16
    ldx #$0060
    ldy #$0080
    jsr WorldMap_DrawPartySprite
    rep #$20
    lda z:partyFramePtr
    clc
    adc #$0020
    ldx #$00A0
    ldy #$0080
    jsr WorldMap_DrawPartySprite
    sep #$20
    .a8
    lda a:oamHighBuffer+1
    ora #$AA
    sta a:oamHighBuffer+1
    lda a:oamHighBuffer+2
    ora #$AA
    sta a:oamHighBuffer+2
    rts

; Draws a 4-piece party sprite at X, Y from the pieces at address A (partyFramePtr + character offset; Oam_AddPieces with drawPieceCount = 4).
; Entered with A 16-bit, X/Y 16-bit (traced); ends with jmp Oam_AddPieces.
WorldMap_DrawPartySprite:
    stx z:drawOriginX
    sty z:drawOriginY
    tax
    .a16
    lda #$0004
    sta z:drawPieceCount
    jmp Oam_AddPieces

; Draws Flammie in the overhead view: spriteBlockSkew = $FF turning left, 1 right, else 0;
; flammiePose 0/2/4/6 = straight/left/right/backward; blocks 5-2 from oamIndex 0 on even frames,
; blocks 1-0 and Oam_HideRest on odd frames.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_DrawFlammieOverhead:
    sep #$30
    .a8
    .i8
    stz z:spriteBlockSkew
    lda z:moveDirection
    and #.hibyte(JOY_DOWN)
    beq @forward
    bra @backward
@forward:
    lda z:turnDirection
    beq @straight
    bpl @turningRight
    bmi @turningLeft
@straight:
    lda #$00
    bra @storePose
@turningLeft:
    lda #$FF
    sta z:spriteBlockSkew
    lda #$02
    bra @storePose
@turningRight:
    lda #$01
    sta z:spriteBlockSkew
    lda #$04
@storePose:
    sta z:flammiePose
    lda z:frameCounter
    lsr a
    bcs @oddFrame
    lda #$00
    sta z:oamIndex
    sta z:oamIndex+1
    jsr WorldMap_DrawOverheadPart5
    jsr WorldMap_DrawOverheadPart4
    jsr WorldMap_DrawOverheadPart3
    jmp WorldMap_DrawOverheadPart2
@oddFrame:
    jsr WorldMap_DrawOverheadPart1
    jsr WorldMap_DrawOverheadPart0
    jmp Oam_HideRest
@backward:
    lda #$06
    bra @storePose

; Overhead Flammie block 0.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with brl WorldMap_DrawOverheadPartAt.
WorldMap_DrawOverheadPart0:
    rep #$20
    .a16
    lda #$E0F8
    ldx z:moveDirection
    .i8
    cpx #.hibyte(JOY_DOWN)
    bne @storeOffset
    lda #$08F8
@storeOffset:
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_OverheadFramePtrs),y
    ldy #$00
    brl WorldMap_DrawOverheadPartAt

; Overhead Flammie block 3.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawOverheadPartAt.
WorldMap_DrawOverheadPart3:
    rep #$20
    .a16
    lda #$08FC
    ldx z:moveDirection
    .i8
    cpx #.hibyte(JOY_DOWN)
    bne @storeOffset
    lda #$F0FC
@storeOffset:
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_OverheadFramePtrs+$18),y
    ldy #$03
    bra WorldMap_DrawOverheadPartAt

; Overhead Flammie block 4 (shifted by the turn).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawOverheadPartAt.
WorldMap_DrawOverheadPart4:
    rep #$20
    .a16
    lda #$0CFC
    ldx z:moveDirection
    .i8
    cpx #.hibyte(JOY_DOWN)
    bne @turnShift
    lda #$ECFC
    bra @storeOffset
@turnShift:
    ldx z:turnDirection
    beq @storeOffset
    bmi @shiftLeft
    inc a
    bra @storeOffset
@shiftLeft:
    dec a
@storeOffset:
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_OverheadFramePtrs+$20),y
    ldy #$04
    bra WorldMap_DrawOverheadPartAt

; Overhead Flammie block 1.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_PickOverheadFrame.
WorldMap_DrawOverheadPart1:
    rep #$20
    .a16
    lda #$00F0
    ldx z:moveDirection
    .i8
    cpx #.hibyte(JOY_DOWN)
    beq @storeOffset
    lda #$F0F0
    ldx z:turnDirection
    beq @storeOffset
    bmi @shiftLeft
    lda #$F0F1
    bra @storeOffset
@shiftLeft:
    lda #$F0EF
@storeOffset:
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_OverheadFramePtrs+$08),y
    ldx #$01
    sta z:spriteBlockPtr
    lda z:frameCounter
    lsr a
    lsr a
    bra WorldMap_PickOverheadFrame

; Overhead Flammie block 2 (two frames switching every 8 frames while Up/Down is held).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp WorldMap_PutSpriteBlock.
WorldMap_DrawOverheadPart2:
    rep #$20
    .a16
    lda #$FCF0
    ldx z:moveDirection
    .i8
    cpx #.hibyte(JOY_DOWN)
    bne @storeOffset
    lda #$F4F0
@storeOffset:
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_OverheadFramePtrs+$10),y
    ldx #$02
    sta z:spriteBlockPtr
    txy
    lda z:joypadHeld+1
    and #.hibyte(JOY_DOWN|JOY_UP)
    beq WorldMap_LoadOverheadFrame
    lda z:frameCounter
    lsr a
    lsr a

; Shared tail: Y = A & 2 (picks the first or second frame word), then WorldMap_LoadOverheadFrame.
WorldMap_PickOverheadFrame:
    .a16
    and #$0002
    tay

; Shared tail: A = frame word (spriteBlockPtr),y, Y = slot (from X), then
; WorldMap_DrawOverheadPartAt.
WorldMap_LoadOverheadFrame:
    lda (spriteBlockPtr),y
    txy

; Common tail: spriteBlockX += WorldMap_OverheadSwayTable[flammieAnim[Y]] (negated for a left turn
; when not moving backward) + flammieOffset[Y], spriteBlockY += $70, then jmp
; WorldMap_PutSpriteBlock. In: A (16-bit) = block data pointer, Y = slot.
WorldMap_DrawOverheadPartAt:
    sta z:spriteBlockPtr
    sep #$20
    .a8
    ldx a:flammieAnim,y
    lda a:.loword(WorldMap_OverheadSwayTable),x
    ldx z:moveDirection
    .i8
    cpx #.hibyte(JOY_DOWN)
    beq @addOffset
    ldx z:turnDirection
    beq @addOffset
    bpl @addOffset
    eor #$FF
    inc a
@addOffset:
    clc
    adc a:flammieOffset,y
    clc
    adc z:spriteBlockX
    sta z:spriteBlockX
    lda #$70
    clc
    adc z:spriteBlockY
    sta z:spriteBlockY
    clc
    jmp WorldMap_PutSpriteBlock

; Overhead Flammie block 5 (frame from flammieAnim+5 through WorldMap_OverheadPart5Frames,
; shifted 2 px by the turn).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawOverheadPartAt.
WorldMap_DrawOverheadPart5:
    rep #$20
    .a16
    ldy z:flammiePose
    lda a:.loword(WorldMap_OverheadFramePtrs+$28),y
    sta z:spriteBlockPtr
    ldx a:flammieAnim+5
    lda a:.loword(WorldMap_OverheadPart5Frames),x
    asl a
    and #$0007
    tay
    lda #$10FC
    ldx z:moveDirection
    .i8
    cpx #.hibyte(JOY_DOWN)
    bne @turnShift
    lda #$E8FC
    bra @storeOffset
@turnShift:
    ldx z:turnDirection
    beq @storeOffset
    bmi @shiftLeft
    inc a
    inc a
    bra @storeOffset
@shiftLeft:
    dec a
    dec a
@storeOffset:
    sta z:spriteBlockX
    lda (spriteBlockPtr),y
    ldy #$05
    bra WorldMap_DrawOverheadPartAt

WorldMap_OverheadPart5Frames:
    .byte $01, $01, $01, $00, $00, $00, $00, $01, $01, $01, $01, $02, $02, $02, $02, $01

WorldMap_OverheadSwayTable:
    .byte $00, $02, $03, $04, $04, $04, $03, $02, $00, $FE, $FD, $FC, $FC, $FC, $FD, $FE

WorldMap_FlammieFramePtrs:
    .addr .loword(WorldMap_FlammieFrames)
    .addr .loword(WorldMap_FlammiePart0TurnLeft)
    .addr .loword(WorldMap_FlammiePart0TurnRight)
    .addr .loword(WorldMap_FlammiePart0Backward)
    .addr .loword(WorldMap_FlammiePart1Straight)
    .addr .loword(WorldMap_FlammiePart1TurnLeft)
    .addr .loword(WorldMap_FlammiePart1TurnRight)
    .addr .loword(WorldMap_FlammiePart1Backward)
    .addr .loword(WorldMap_FlammiePart2Straight)
    .addr .loword(WorldMap_FlammiePart2TurnLeft)
    .addr .loword(WorldMap_FlammiePart2TurnRight)
    .addr .loword(WorldMap_FlammiePart2Backward)
    .addr .loword(WorldMap_FlammiePart3Straight)
    .addr .loword(WorldMap_FlammiePart3TurnLeft)
    .addr .loword(WorldMap_FlammiePart3TurnRight)
    .addr .loword(WorldMap_FlammiePart3Backward)
    .addr .loword(WorldMap_FlammiePart4Straight)
    .addr .loword(WorldMap_FlammiePart4TurnLeft)
    .addr .loword(WorldMap_FlammiePart4TurnRight)
    .addr .loword(WorldMap_FlammiePart4Backward)
    .addr .loword(WorldMap_FlammiePart5Straight)
    .addr .loword(WorldMap_FlammiePart5TurnLeft)
    .addr .loword(WorldMap_FlammiePart5TurnRight)
    .addr .loword(WorldMap_FlammiePart5Backward)

WorldMap_FlammieFrames:
    .incbin "assets/misc/flammie_blocks.bin", $0, $13

WorldMap_FlammiePart1Straight:
    .addr .loword(WorldMap_FlammiePart1StraightFrame0)
    .addr .loword(WorldMap_FlammiePart1StraightFrame1)

WorldMap_FlammiePart1StraightFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $17, $11

WorldMap_FlammiePart1StraightFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $28, $11

WorldMap_FlammiePart2Straight:
    .addr .loword(WorldMap_FlammiePart2StraightFrame0)
    .addr .loword(WorldMap_FlammiePart2StraightFrame1)

WorldMap_FlammiePart2StraightFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $3D, $19

WorldMap_FlammiePart2StraightFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $56, $19

WorldMap_FlammiePart3Straight:
    .incbin "assets/misc/flammie_blocks.bin", $6F, $9

WorldMap_FlammiePart4Straight:
    .incbin "assets/misc/flammie_blocks.bin", $78, $9

WorldMap_FlammiePart5Straight:
    .addr .loword(WorldMap_FlammiePart5StraightFrame0)
    .addr .loword(WorldMap_FlammiePart5StraightFrame1)
    .addr .loword(WorldMap_FlammiePart5StraightFrame2)

WorldMap_FlammiePart5StraightFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $87, $5

WorldMap_FlammiePart5StraightFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $8C, $3

WorldMap_FlammiePart5StraightFrame2:
    .incbin "assets/misc/flammie_blocks.bin", $8F, $5

WorldMap_FlammiePart0TurnRight:
    .incbin "assets/misc/flammie_blocks.bin", $94, $13

WorldMap_FlammiePart1TurnRight:
    .addr .loword(WorldMap_FlammiePart1TurnRightFrame0)
    .addr .loword(WorldMap_FlammiePart1TurnRightFrame0)

WorldMap_FlammiePart1TurnRightFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $AB, $11

WorldMap_FlammiePart2TurnRight:
    .addr .loword(WorldMap_FlammiePart2TurnRightFrame0)
    .addr .loword(WorldMap_FlammiePart2TurnRightFrame0)

WorldMap_FlammiePart2TurnRightFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $C0, $19

WorldMap_FlammiePart3TurnRight:
    .incbin "assets/misc/flammie_blocks.bin", $D9, $9

WorldMap_FlammiePart4TurnRight:
    .incbin "assets/misc/flammie_blocks.bin", $E2, $9

WorldMap_FlammiePart5TurnRight:
    .addr .loword(WorldMap_FlammiePart5TurnRightFrame0)
    .addr .loword(WorldMap_FlammiePart5TurnRightFrame1)
    .addr .loword(WorldMap_FlammiePart5TurnRightFrame2)

WorldMap_FlammiePart5TurnRightFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $F1, $5

WorldMap_FlammiePart5TurnRightFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $F6, $3

WorldMap_FlammiePart5TurnRightFrame2:
    .incbin "assets/misc/flammie_blocks.bin", $F9, $5

WorldMap_FlammiePart0TurnLeft:
    .incbin "assets/misc/flammie_blocks.bin", $FE, $13

WorldMap_FlammiePart1TurnLeft:
    .addr .loword(WorldMap_FlammiePart1TurnLeftFrame0)
    .addr .loword(WorldMap_FlammiePart1TurnLeftFrame0)

WorldMap_FlammiePart1TurnLeftFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $115, $11

WorldMap_FlammiePart2TurnLeft:
    .addr .loword(WorldMap_FlammiePart2TurnLeftFrame0)
    .addr .loword(WorldMap_FlammiePart2TurnLeftFrame0)

WorldMap_FlammiePart2TurnLeftFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $12A, $19

WorldMap_FlammiePart3TurnLeft:
    .incbin "assets/misc/flammie_blocks.bin", $143, $9

WorldMap_FlammiePart4TurnLeft:
    .incbin "assets/misc/flammie_blocks.bin", $14C, $9

WorldMap_FlammiePart5TurnLeft:
    .addr .loword(WorldMap_FlammiePart5TurnLeftFrame0)
    .addr .loword(WorldMap_FlammiePart5TurnLeftFrame1)
    .addr .loword(WorldMap_FlammiePart5TurnLeftFrame2)

WorldMap_FlammiePart5TurnLeftFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $15B, $5

WorldMap_FlammiePart5TurnLeftFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $160, $3

WorldMap_FlammiePart5TurnLeftFrame2:
    .incbin "assets/misc/flammie_blocks.bin", $163, $5

WorldMap_FlammiePart0Backward:
    .incbin "assets/misc/flammie_blocks.bin", $168, $13

WorldMap_FlammiePart1Backward:
    .addr .loword(WorldMap_FlammiePart1BackwardFrame0)
    .addr .loword(WorldMap_FlammiePart1BackwardFrame1)

WorldMap_FlammiePart1BackwardFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $17F, $19

WorldMap_FlammiePart1BackwardFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $198, $19

WorldMap_FlammiePart2Backward:
    .addr .loword(WorldMap_FlammiePart2BackwardFrame0)
    .addr .loword(WorldMap_FlammiePart2BackwardFrame1)

WorldMap_FlammiePart2BackwardFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $1B5, $19

WorldMap_FlammiePart2BackwardFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $1CE, $19

WorldMap_FlammiePart3Backward:
    .incbin "assets/misc/flammie_blocks.bin", $1E7, $9

WorldMap_FlammiePart4Backward:
    .incbin "assets/misc/flammie_blocks.bin", $1F0, $9

WorldMap_FlammiePart5Backward:
    .addr .loword(WorldMap_FlammiePart5BackwardFrame0)
    .addr .loword(WorldMap_FlammiePart5BackwardFrame1)
    .addr .loword(WorldMap_FlammiePart5BackwardFrame2)

WorldMap_FlammiePart5BackwardFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $1FF, $5

WorldMap_FlammiePart5BackwardFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $204, $3

WorldMap_FlammiePart5BackwardFrame2:
    .incbin "assets/misc/flammie_blocks.bin", $207, $5

WorldMap_OverheadFramePtrs:
    .addr .loword(WorldMap_OverheadFrames)
    .addr .loword(WorldMap_OverheadPart0TurnLeft)
    .addr .loword(WorldMap_OverheadPart0TurnRight)
    .addr .loword(WorldMap_OverheadPart0Backward)
    .addr .loword(WorldMap_OverheadPart1Straight)
    .addr .loword(WorldMap_OverheadPart1TurnLeft)
    .addr .loword(WorldMap_OverheadPart1TurnRight)
    .addr .loword(WorldMap_OverheadPart1Backward)
    .addr .loword(WorldMap_OverheadPart2Straight)
    .addr .loword(WorldMap_OverheadPart2TurnLeft)
    .addr .loword(WorldMap_OverheadPart2TurnRight)
    .addr .loword(WorldMap_OverheadPart2Backward)
    .addr .loword(WorldMap_OverheadPart3Straight)
    .addr .loword(WorldMap_OverheadPart3TurnLeft)
    .addr .loword(WorldMap_OverheadPart3TurnRight)
    .addr .loword(WorldMap_OverheadPart3Backward)
    .addr .loword(WorldMap_OverheadPart4Straight)
    .addr .loword(WorldMap_OverheadPart4TurnLeft)
    .addr .loword(WorldMap_OverheadPart4TurnRight)
    .addr .loword(WorldMap_OverheadPart4Backward)
    .addr .loword(WorldMap_OverheadPart5Straight)
    .addr .loword(WorldMap_OverheadPart5TurnLeft)
    .addr .loword(WorldMap_OverheadPart5TurnRight)
    .addr .loword(WorldMap_OverheadPart5Backward)

WorldMap_OverheadFrames:
    .incbin "assets/misc/overhead_blocks.bin", $0, $D

WorldMap_OverheadPart1Straight:
    .addr .loword(WorldMap_OverheadPart1StraightFrame0)
    .addr .loword(WorldMap_OverheadPart1StraightFrame1)

WorldMap_OverheadPart1StraightFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $11, $11

WorldMap_OverheadPart1StraightFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $22, $11

WorldMap_OverheadPart2Straight:
    .addr .loword(WorldMap_OverheadPart2StraightFrame0)
    .addr .loword(WorldMap_OverheadPart2StraightFrame1)

WorldMap_OverheadPart2StraightFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $37, $11

WorldMap_OverheadPart2StraightFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $48, $11

WorldMap_OverheadPart3Straight:
    .incbin "assets/misc/overhead_blocks.bin", $59, $3

WorldMap_OverheadPart4Straight:
    .incbin "assets/misc/overhead_blocks.bin", $5C, $3

WorldMap_OverheadPart5Straight:
    .addr .loword(WorldMap_OverheadPart5StraightFrame0)
    .addr .loword(WorldMap_OverheadPart5StraightFrame1)
    .addr .loword(WorldMap_OverheadPart5StraightFrame2)

WorldMap_OverheadPart5StraightFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $65, $3

WorldMap_OverheadPart5StraightFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $68, $3

WorldMap_OverheadPart5StraightFrame2:
    .incbin "assets/misc/overhead_blocks.bin", $6B, $3

WorldMap_OverheadPart0TurnRight:
    .incbin "assets/misc/overhead_blocks.bin", $6E, $D

WorldMap_OverheadPart1TurnRight:
    .addr .loword(WorldMap_OverheadPart1TurnRightFrame0)
    .addr .loword(WorldMap_OverheadPart1TurnRightFrame0)

WorldMap_OverheadPart1TurnRightFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $7F, $11

WorldMap_OverheadPart2TurnRight:
    .addr .loword(WorldMap_OverheadPart2TurnRightFrame0)
    .addr .loword(WorldMap_OverheadPart2TurnRightFrame0)

WorldMap_OverheadPart2TurnRightFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $94, $11

WorldMap_OverheadPart3TurnRight:
    .incbin "assets/misc/overhead_blocks.bin", $A5, $3

WorldMap_OverheadPart4TurnRight:
    .incbin "assets/misc/overhead_blocks.bin", $A8, $3

WorldMap_OverheadPart5TurnRight:
    .addr .loword(WorldMap_OverheadPart5TurnRightFrame0)
    .addr .loword(WorldMap_OverheadPart5TurnRightFrame1)
    .addr .loword(WorldMap_OverheadPart5TurnRightFrame2)

WorldMap_OverheadPart5TurnRightFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $B1, $3

WorldMap_OverheadPart5TurnRightFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $B4, $3

WorldMap_OverheadPart5TurnRightFrame2:
    .incbin "assets/misc/overhead_blocks.bin", $B7, $3

WorldMap_OverheadPart0TurnLeft:
    .incbin "assets/misc/overhead_blocks.bin", $BA, $D

WorldMap_OverheadPart1TurnLeft:
    .addr .loword(WorldMap_OverheadPart1TurnLeftFrame0)
    .addr .loword(WorldMap_OverheadPart1TurnLeftFrame0)

WorldMap_OverheadPart1TurnLeftFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $CB, $11

WorldMap_OverheadPart2TurnLeft:
    .addr .loword(WorldMap_OverheadPart2TurnLeftFrame0)
    .addr .loword(WorldMap_OverheadPart2TurnLeftFrame0)

WorldMap_OverheadPart2TurnLeftFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $E0, $11

WorldMap_OverheadPart3TurnLeft:
    .incbin "assets/misc/overhead_blocks.bin", $F1, $3

WorldMap_OverheadPart4TurnLeft:
    .incbin "assets/misc/overhead_blocks.bin", $F4, $3

WorldMap_OverheadPart5TurnLeft:
    .addr .loword(WorldMap_OverheadPart5TurnLeftFrame0)
    .addr .loword(WorldMap_OverheadPart5TurnLeftFrame1)
    .addr .loword(WorldMap_OverheadPart5TurnLeftFrame2)

WorldMap_OverheadPart5TurnLeftFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $FD, $3

WorldMap_OverheadPart5TurnLeftFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $100, $3

WorldMap_OverheadPart5TurnLeftFrame2:
    .incbin "assets/misc/overhead_blocks.bin", $103, $3

WorldMap_OverheadPart0Backward:
    .incbin "assets/misc/overhead_blocks.bin", $106, $D

WorldMap_OverheadPart1Backward:
    .addr .loword(WorldMap_OverheadPart1BackwardFrame0)
    .addr .loword(WorldMap_OverheadPart1BackwardFrame1)

WorldMap_OverheadPart1BackwardFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $117, $11

WorldMap_OverheadPart1BackwardFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $128, $11

WorldMap_OverheadPart2Backward:
    .addr .loword(WorldMap_OverheadPart2BackwardFrame0)
    .addr .loword(WorldMap_OverheadPart2BackwardFrame1)

WorldMap_OverheadPart2BackwardFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $13D, $11

WorldMap_OverheadPart2BackwardFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $14E, $11

WorldMap_OverheadPart3Backward:
    .incbin "assets/misc/overhead_blocks.bin", $15F, $3

WorldMap_OverheadPart4Backward:
    .incbin "assets/misc/overhead_blocks.bin", $162, $3

WorldMap_OverheadPart5Backward:
    .addr .loword(WorldMap_OverheadPart5BackwardFrame0)
    .addr .loword(WorldMap_OverheadPart5BackwardFrame1)
    .addr .loword(WorldMap_OverheadPart5BackwardFrame2)

WorldMap_OverheadPart5BackwardFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $16B, $3

WorldMap_OverheadPart5BackwardFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $16E, $3

WorldMap_OverheadPart5BackwardFrame2:
    .incbin "assets/misc/overhead_blocks.bin", $171, $3
