; worldmap/flammie.s
; C0:9A91-C0:9DFC  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export WorldMap_DrawFlammie, WorldMap_PutSpriteBlock, WorldMap_InitFlammieSprite
.export WorldMap_SetFlammiePoseNow, WorldMap_SelectFlammiePose, Oam_HideRest

; DMA of the OAM buffer ($0800, 544 bytes) to OAM.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Oam_UploadAll:
    sep #$10
    .i8
    rep #$20
    .a16
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #DMAP_1REG | (<OAMDATA << 8)
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0220
    sta a:DASL7
    ldx #DMA_CH7
    stx a:MDMAEN
    rts

; Draws Flammie. Scripted flight that is not an arrival: flying to a target (flightMode bit 0)
; draws nothing; otherwise jmp WorldMap_DrawPartyFlying. flightFrozen: hides every sprite
; (oamIndex = 0, Oam_HideRest). Else a turn change reselects the pose, or the animation steps;
; overhead view -> jmp WorldMap_DrawFlammieOverhead; perspective view: flammiePose 0/2/4/6 =
; straight/left/right/backward, six sprite blocks split over two frames (forward: blocks 5-2
; from oamIndex 0 on even frames, blocks 1-0 and Oam_HideRest on odd ones; backward the other
; way round), so the OAM is only complete over two frames.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_DrawFlammie:
    sep #$30
    .a8
    .i8
    lda z:autoFlightActive
    beq @notScripted
    lda z:flightMode
    bit #$06
    bne @notScripted
    lsr a
    bcs @return
    jmp WorldMap_DrawPartyFlying
@return:
    rts
@hidden:
    stz z:oamIndex
    brl Oam_HideRest
@notScripted:
    lda z:flightFrozen
    bne @hidden
    ldx z:turnDirection
    cpx z:shownTurnDirection
    beq @animate
    stx z:shownTurnDirection
    jsr WorldMap_SelectFlammiePose
    bra @pickView
@animate:
    jsr WorldMap_AnimateFlammie
@pickView:
    lda z:flightView
    bpl @perspective
    jmp WorldMap_DrawFlammieOverhead
@perspective:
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
    lda #$02
    bra @storePose
@turningRight:
    lda #$04
@storePose:
    sta z:flammiePose
    lda z:frameCounter
    lsr a
    bcs @oddFrame
    lda #$00
    sta z:oamIndex
    sta z:oamIndex+1
    jsr WorldMap_DrawFlammiePart5
    jsr WorldMap_DrawFlammiePart4
    jsr WorldMap_DrawFlammiePart3
    jmp WorldMap_DrawFlammiePart2
@oddFrame:
    jsr WorldMap_DrawFlammiePart1
    jsr WorldMap_DrawFlammiePart0
    jmp Oam_HideRest
@backward:
    lda #$06
    sta z:flammiePose
    lda z:frameCounter
    lsr a
    bcc @backEvenFrame
    lda #$00
    sta z:oamIndex
    sta z:oamIndex+1
    jsr WorldMap_DrawFlammiePart0
    jmp WorldMap_DrawFlammiePart1
@backEvenFrame:
    jsr WorldMap_DrawFlammiePart2
    jsr WorldMap_DrawFlammiePart3
    jsr WorldMap_DrawFlammiePart4
    jsr WorldMap_DrawFlammiePart5
    jmp Oam_HideRest

; Flammie sprite block 0 (animation slot 0 of flammieAnim). In: flammiePose = pose offset.
WorldMap_DrawFlammiePart0:
    rep #$20
    .a16
    lda #$F0F4
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_FlammieFramePtrs),y
    .i8
    ldy #$00
    bra WorldMap_DrawFlammiePartAt

; Flammie sprite block 3.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawFlammiePartAt.
WorldMap_DrawFlammiePart3:
    rep #$20
    .a16
    lda #$F8F8
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_FlammieFramePtrs+$18),y
    .i8
    ldy #$03
    bra WorldMap_DrawFlammiePartAt

; Flammie sprite block 4.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawFlammiePartAt.
WorldMap_DrawFlammiePart4:
    rep #$20
    .a16
    lda #$F8F8
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_FlammieFramePtrs+$20),y
    .i8
    ldy #$04
    bra WorldMap_DrawFlammiePartAt

; Flammie sprite block 1 (two frames, switching every 8 frames).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_PickFlammieFrame.
WorldMap_DrawFlammiePart1:
    rep #$20
    .a16
    lda #$F6F0
    ldx z:moveDirection
    .i8
    cpx #.hibyte(JOY_DOWN)
    bne @storeOffset
    lda #$F0F0
@storeOffset:
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_FlammieFramePtrs+$08),y
    ldx #$01
    sta z:spriteBlockPtr
    lda z:frameCounter
    lsr a
    lsr a
    bra WorldMap_PickFlammieFrame

; Flammie sprite block 2 (two frames switching every 8 frames while Up/Down is held, else the
; second: Y = X = 2).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp WorldMap_PutSpriteBlock.
WorldMap_DrawFlammiePart2:
    rep #$20
    .a16
    lda #$F0F0
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_FlammieFramePtrs+$10),y
    .i8
    ldx #$02
    sta z:spriteBlockPtr
    txy
    lda z:joypadHeld+1
    and #.hibyte(JOY_DOWN|JOY_UP)
    beq WorldMap_LoadFlammieFrame
    lda z:frameCounter
    lsr a
    lsr a

; Shared tail: Y = A & 2 (picks the first or second frame word), then WorldMap_LoadFlammieFrame.
WorldMap_PickFlammieFrame:
    .a16
    and #$0002
    tay

; Shared tail: A = frame word (spriteBlockPtr),y, Y = slot (from X), then
; WorldMap_DrawFlammiePartAt.
WorldMap_LoadFlammieFrame:
    lda (spriteBlockPtr),y
    txy

; Common tail: spriteBlockY += WorldMap_FlammieBobTable[flammieAnim[Y]] + $50 - roamerContact,
; spriteBlockX += flammieOffset[Y] (halved around $80 when moving backward), spriteBlockSkew = 0,
; then jmp WorldMap_PutSpriteBlock. In: A (16-bit) = block data pointer, Y = slot,
; spriteBlockX/Y = the block's offset.
WorldMap_DrawFlammiePartAt:
    sta z:spriteBlockPtr
    sep #$20
    .a8
    ldx a:flammieAnim,y
    lda a:.loword(WorldMap_FlammieBobTable),x
    clc
    adc #$50
    sec
    sbc z:roamerContact
    clc
    adc z:spriteBlockY
    sta z:spriteBlockY
    lda a:flammieOffset,y
    ldx z:moveDirection
    .i8
    cpx #.hibyte(JOY_DOWN)
    bne @addOffset
    sec
    sbc #$80
    cmp #$80
    ror a
    clc
    adc #$80
@addOffset:
    clc
    adc z:spriteBlockX
    sta z:spriteBlockX
    stz z:spriteBlockSkew
    jmp WorldMap_PutSpriteBlock

; Flammie sprite block 5 (frame chosen by flammieAnim+5 through WorldMap_FlammiePart5Frames).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawFlammiePartAt.
WorldMap_DrawFlammiePart5:
    rep #$20
    .a16
    ldy z:flammiePose
    lda a:.loword(WorldMap_FlammieFramePtrs+$28),y
    sta z:spriteBlockPtr
    ldx a:flammieAnim+5
    lda a:.loword(WorldMap_FlammiePart5Frames),x
    asl a
    and #$0007
    tay
    lda #$F4FC
    .i8
    cpy #$00
    beq @storeOffset
    lda #$FCFC
    cpy #$02
    beq @storeOffset
    lda #$FCFC
@storeOffset:
    sta z:spriteBlockX
    lda (spriteBlockPtr),y
    ldy #$05
    bra WorldMap_DrawFlammiePartAt

WorldMap_FlammiePart5Frames:
    .byte $02, $01, $01, $01, $00, $00, $00, $00, $00, $01, $01, $01, $02, $02, $02, $02

; Writes a block of 8x8 sprites to oamBuffer at oamIndex. In: spriteBlockPtr = block data (first
; byte: width in the low nibble, rows in the high nibble; then 2-byte tile/attribute words),
; spriteBlockX/Y = x/y of the top left. A block of width 4 is skewed: it starts
; 2 * spriteBlockSkew higher and each column moves down by spriteBlockSkew (twice from the second
; column to the third).
; Out: oamIndex advanced.
WorldMap_PutSpriteBlock:
    sep #$30
    .a8
    .i8
    stz z:spriteBlockSkewStep
    ldy #$00
    lda z:spriteBlockX
    sta z:spriteBlockRowX
    lda z:spriteBlockY
    sta z:spriteBlockRowY
    lda (spriteBlockPtr),y
    pha
    and #$0F
    sta z:spriteBlockWidth
    sta z:spriteBlockColumnsLeft
    cmp #$04
    bne @rowCount
    lda z:spriteBlockSkew
    sta z:spriteBlockSkewStep
    asl a
    eor #$FF
    sec
    adc z:spriteBlockY
    sta z:spriteBlockY
    sta z:spriteBlockRowY
@rowCount:
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:spriteBlockRowsLeft
    iny
    ldx z:oamIndex
@spriteLoop:
    rep #$20
    .a16
    lda z:spriteBlockX
    sta a:oamBuffer+OamEntry::posX,x
    lda (spriteBlockPtr),y
    sta a:oamBuffer+OamEntry::tile,x
    inx
    inx
    inx
    inx
    sep #$20
    .a8
    iny
    iny
    lda z:spriteBlockX
    clc
    adc #$08
    sta z:spriteBlockX
    lda z:spriteBlockSkewStep
    beq @nextColumn
    clc
    adc z:spriteBlockY
    sta z:spriteBlockY
    lda z:spriteBlockColumnsLeft
    cmp #$03
    bne @nextColumn
    lda z:spriteBlockSkewStep
    clc
    adc z:spriteBlockY
    sta z:spriteBlockY
@nextColumn:
    dec z:spriteBlockColumnsLeft
    bne @spriteLoop
    lda z:spriteBlockRowX
    sta z:spriteBlockX
    lda z:spriteBlockWidth
    sta z:spriteBlockColumnsLeft
    lda z:spriteBlockRowY
    clc
    adc #$08
    sta z:spriteBlockRowY
    sta z:spriteBlockY
    dec z:spriteBlockRowsLeft
    bne @spriteLoop
    stx z:oamIndex
    rts

; Hides all 128 sprites (x/y word $E0FF), clears 64 bytes at oamHighBuffer (the 32-byte high table
; and the 32 bytes after it), uploads OAM, oamIndex = 0, then jmp WorldMap_SetFlammiePoseNow.
; Entered with A 8-bit, X/Y 8-bit (traced).
Oam_ClearAndUpload:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$E0FF
@hideLoop:
    sta a:oamBuffer+OamEntry::posX,x
    inx
    inx
    inx
    inx
    cpx #$0200
    bcc @hideLoop
    sep #$30
    .a8
    .i8
    ldx #$3F
    lda #$00
@clearHighLoop:
    sta a:oamHighBuffer,x
    dex
    bpl @clearHighLoop
    jsr Oam_UploadAll
    sep #$20
    lda #$00
    sta z:oamIndex
    sta z:oamIndex+1
    jmp WorldMap_SetFlammiePoseNow

WorldMap_FlammieBobTable:
    .byte $00, $04, $06, $08, $09, $08, $06, $04, $00, $FC, $FA, $F8, $F7, $F8, $FA, $FC

WorldMap_FlammieAnimStart:
    .byte $00, $09, $0A, $0B, $0C, $0D

; Sprite set-up: Oam_ClearAndUpload, flammieAnim = WorldMap_FlammieAnimStart (6 bytes),
; turnDirection = shownTurnDirection = 0.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_InitFlammieSprite:
    jsr Oam_ClearAndUpload
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$00
@copyLoop:
    lda a:.loword(WorldMap_FlammieAnimStart),x
    sta a:flammieAnim,x
    inx
    inx
    cpx #$06
    bcc @copyLoop
    lda #$0000
    sta z:turnDirection
    rts

; Moves the six sprite block offsets (flammieOffset) 2 px a step toward the pose's targets
; (flammieTarget); when frameCounter's low byte is a multiple of 4 (Up/Down held) or 6 (not), advances the
; animation: flammieAnim[0] + 1, flammieAnim[1-5] - 1 (each mod 16).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_AnimateFlammie:
    sep #$30
    .a8
    .i8
    lda z:frameCounter
    sta a:WRDIVL
    stz a:WRDIVH
    ldx #$04
    lda z:joypadHeld+1
    and #.hibyte(JOY_DOWN|JOY_UP)
    bne @setDelay
    ldx #$06
@setDelay:
    stx a:WRDIVB
    ldx #$05
@blockLoop:
    lda a:flammieOffset,x
    cmp a:flammieTarget,x
    beq @nextBlock
    bcc @increase
    sbc #$02
    cmp a:flammieTarget,x
    bcs @storeOffset
    lda a:flammieTarget,x
    bra @storeOffset
@increase:
    adc #$02
    cmp a:flammieTarget,x
    bcc @storeOffset
    lda a:flammieTarget,x
@storeOffset:
    sta a:flammieOffset,x
@nextBlock:
    dex
    bpl @blockLoop
    lda a:RDMPYL
    beq @advanceAnim
    rts
@advanceAnim:
    lda a:flammieAnim
    inc a
    and #$0F
    sta a:flammieAnim
    ldx #$05
@animLoop:
    lda a:flammieAnim,x
    dec a
    and #$0F
    sta a:flammieAnim,x
    dex
    bne @animLoop
    rts

; Selects the pose and puts the blocks there at once.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_SetFlammiePoseNow:
    jsr WorldMap_SelectFlammiePose
    sep #$30
    .a8
    .i8
    ldx #$05
@copyLoop:
    lda a:flammieTarget,x
    sta a:flammieOffset,x
    dex
    bpl @copyLoop
    rts

; Selects the pose targets (flammieTarget, 6 bytes) from WorldMap_FlammiePoseTable by view and
; shownTurnDirection (straight, left, right; moving backward swaps left and right); in the
; overhead view the blocks (flammieOffset) are set at once too.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_SelectFlammiePose:
    sep #$30
    .a8
    .i8
    ldx z:shownTurnDirection
    cpx #$00
    beq @straight
    lda z:moveDirection
    and #.hibyte(JOY_DOWN)
    cmp #.hibyte(JOY_DOWN)
    txa
    bcc @testSide
    eor #$FE
@testSide:
    bmi @turnLeft
    bra @turnRight
@straight:
    sep #$30
    ldx #$05
    lda z:flightView
    bpl @copyPose
    ldx #$17
@copyPose:
    ldy #$05
@copyLoop:
    lda a:.loword(WorldMap_FlammiePoseTable),x
    sta a:flammieTarget,y
    bit z:flightView
    bpl @nextBlock
    sta a:flammieOffset,y
@nextBlock:
    dex
    dey
    bpl @copyLoop
    rts
@turnRight:
    sep #$30
    ldx #$0B
    lda z:flightView
    bpl @copyPose
    ldx #$1D
    bra @copyPose
@turnLeft:
    sep #$30
    ldx #$11
    lda z:flightView
    bpl @copyPose
    ldx #$23
    bra @copyPose

WorldMap_FlammiePoseTable:
    .byte $80, $80, $80, $80, $80, $80
    .byte $8C, $80, $7C, $7A, $78, $76
    .byte $74, $80, $84, $86, $88, $8A
    .byte $80, $80, $80, $80, $80, $80
    .byte $82, $81, $80, $80, $81, $82
    .byte $7E, $7F, $80, $80, $7F, $7E

; Hides the sprites from oamIndex up to sprite 63 (x/y word $E0FF; the 8-bit index stops at
; byte $100 of oamBuffer, so sprites 64-127 are not touched).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Oam_HideRest:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx z:oamIndex
@hideLoop:
    lda #$E0FF
    sta a:oamBuffer+OamEntry::posX,x
    inx
    inx
    inx
    inx
    bne @hideLoop
    rts
