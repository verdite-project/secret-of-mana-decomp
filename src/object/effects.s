; object/effects.s
; C2:3ADB-C2:3D48
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export SetupBurst_Update, SetupCanvas_Update, SetupObj_MarkHitOnTarget
.export SetupObj_RegisterHitForParent, DialogueAnchor_Update

; Handler of the death burst: SetupBurst_States[state].
SetupBurst_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupBurst_States),x)

; States of the death burst.
SetupBurst_States:
    .addr .loword(SetupBurst_Start)
    .addr .loword(SetupBurst_Step)

; Burst state 0: colours 14/15 of sprite row 7 = red / white, colorCycle = $EFB4, paletteRows = row 15,
; slotState 1, screenY $07FF, sprite script 1, 256 particles (SetupBurst_InitParticles), requests the
; canvas upload (setupGfxUploadPending), sound effect $15. Carry clear.
SetupBurst_Start:
    .a16
    lda #$001F
    sta a:spritePaletteShadow+252
    lda #$7FFF
    sta a:spritePaletteShadow+254
    ldx z:<setupCurObject
    lda #$EFB4
    sta a:Actor::colorCycle,x
    lda #$000F
    sta a:SetupObject::paletteRows,x
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$07FF
    sta a:Actor::screenY,x
    lda #$0001
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
    jsr SetupBurst_InitParticles
    lda #$0001
    sta a:setupGfxUploadPending
    lda #$0015
    .i16
    ldx #$000F
    jsr Setup_PlaySfx
    clc
    rts

; Burst state 1, 75 frames: moves the particles (fewer each frame: 256 - 3 * stateTimer) by their speeds
; and plots those that stay inside the 128 x 64 canvas (SetupBurst_PlotParticle; a particle that would
; leave is not plotted and does not move, except that a new x already stored stays when only y would
; leave); requests the upload. DB = $7F during the loop. Then
; frees itself (carry set).
SetupBurst_Step:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$004B
    bcc @running
    sec
    rts
@running:
    asl a
    asl a
    asl a
    sta z:<particleEnd
    asl a
    clc
    adc z:<particleEnd
    sta z:<particleEnd
    lda #.loword(burstParticles+$800)
    sec
    sbc z:<particleEnd
    sta z:<particleEnd
    phb
    sep #$20
    .a8
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    lda #$2000
    sta z:<particlePtr
@nextParticle:
    ldy z:<particlePtr
    lda a:BurstParticle::xSpeed,y
    clc
    adc a:BurstParticle::posX,y
    cmp #$8000
    bcs @skipParticle
    sta a:BurstParticle::posX,y
    lda a:BurstParticle::ySpeed,y
    clc
    adc a:BurstParticle::posY,y
    cmp #$4000
    bcs @skipParticle
    sta a:BurstParticle::posY,y
    sep #$20
    .a8
    lda a:BurstParticle::posX+1,y
    rep #$20
    .a16
    jsr SetupBurst_PlotParticle
@skipParticle:
    lda z:<particlePtr
    clc
    adc #$0008
    sta z:<particlePtr
    cmp z:<particleEnd
    bcc @nextParticle
    plb
    ldx z:<setupCurObject
    lda #$0001
    sta a:setupGfxUploadPending
    clc
    rts

; Fills burstParticles: 256 entries at the canvas origin (0, 0), speed = (cos a, sin a) * r with a random
; a of 0-$FF (a quarter turn of Math_Cos / Math_Sin's 1024 steps, so both speeds are >= 0) and
; r = cos(random 0-$FF) * $2C0 / 256 (Math_Multiply16, 8.8). DB = $7F around the stores.
SetupBurst_InitParticles:
    .a16
    lda #$2000
    sta z:<particlePtr
@nextParticle:
    lda z:<setupZero
    jsr SetupRng_Range
    sta z:<burstAngle
    jsr Math_Cos
    sta z:<burstSpeedX
    lda z:<burstAngle
    jsr Math_Sin
    sta z:<burstSpeedY
    lda z:<setupZero
    jsr SetupRng_Range
    jsr Math_Cos
    sta z:<mathOperandA
    lda #$02C0
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    sta z:<burstRadius
    sta z:<mathOperandA
    lda z:<burstSpeedX
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    sta z:<burstSpeedX
    lda z:<burstRadius
    sta z:<mathOperandA
    lda z:<burstSpeedY
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    sta z:<burstSpeedY
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    ldy z:<particlePtr
    lda z:<setupZero
    sta a:BurstParticle::posX,y
    sta a:BurstParticle::posY,y
    lda z:<burstSpeedX
    sta a:BurstParticle::xSpeed,y
    lda z:<burstSpeedY
    sta a:BurstParticle::ySpeed,y
    plb
    lda z:<particlePtr
    clc
    adc #$0008
    sta z:<particlePtr
    cmp #.loword(burstParticles+$800)
    bcc @nextParticle
    rts

; Sets one pixel of the 128 x 64 canvas at setupGfxBuffer (8 x 8 4bpp tiles, 16 tiles per row):
; planes 1-3 always, plane 0 for odd particles, so the pixel takes colour 14 (even particle) or 15
; (odd). In: A = x | y << 8 (whole pixels), particlePtr = particle address (bit 3 = odd), DB = $7F.
; Uses setupCallVector as the byte pointer. Returns with 16-bit A and index.
SetupBurst_PlotParticle:
    sta z:<pixelXY
    .a16
    and #$FF00
    xba
    lsr a
    lsr a
    lsr a
    xba
    asl a
    sta z:<canvasTileOffset
    lda z:<pixelXY
    and #$00FF
    lsr a
    lsr a
    lsr a
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc z:<canvasTileOffset
    sta z:<canvasTileOffset
    lda z:<(pixelXY+1)
    and #$0007
    asl a
    clc
    adc z:<canvasTileOffset
    adc #.loword(setupGfxBuffer)
    sta z:<setupCallVector
    sep #$30
    .a8
    .i8
    lda z:<pixelXY
    and #$07
    tax
    lda f:SetupBurst_PixelMasks,x
    sta z:<pixelMask
    lda z:<particlePtr
    bit #$08
    beq @plane1
    ldy #$00
    lda z:<pixelMask
    ora (<setupCallVector),y
    sta (<setupCallVector),y
@plane1:
    ldy #$01
    lda z:<pixelMask
    ora (<setupCallVector),y
    sta (<setupCallVector),y
    ldy #$10
    lda z:<pixelMask
    ora (<setupCallVector),y
    sta (<setupCallVector),y
    ldy #$11
    lda z:<pixelMask
    ora (<setupCallVector),y
    sta (<setupCallVector),y
    rep #$30
    .a16
    .i16
    rts

; Bit of each pixel 0-7 in a tile row.
SetupBurst_PixelMasks:
    .byte $80, $40, $20, $10, $08, $04, $02, $01

; Handler of the canvas clearer spawned with the death burst: SetupCanvas_States[state].
SetupCanvas_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupCanvas_States),x)

; States of the canvas clearer.
SetupCanvas_States:
    .addr .loword(SetupCanvas_Start)
    .addr .loword(SetupCanvas_Clear)

; Canvas state 0: state + 1; falls through into SetupCanvas_Clear (state 1).
SetupCanvas_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x

; Canvas state 1: for 84 frames clears setupGfxBuffer ($2000 bytes in bank $7F) every frame; then frees itself.
SetupCanvas_Clear:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0054
    bcs @finished
    phb
    sep #$20
    .a8
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    .i16
    ldx #$1FFE
@clearLoop:
    stz a:.loword(setupGfxBuffer),x
    dex
    dex
    bpl @clearLoop
    plb
    clc
    rts
@finished:
    sec
    rts

; Marks a contact between self and its target (targetSlot): self's bit (record index) in the target's
; pendingHits, the target's bit in self's struckMask. In: X = self. Out: X = setupCurObject. Called from
; action scripts (op $10) of Aegagropilon, Spikey Tiger, Biting Lizard, Vampire and Great Viper.
SetupObj_MarkHitOnTarget:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #.loword(actors)
    tay
    txa
    sec
    sbc #.loword(actors+3*.sizeof(Actor))
    lsr a
    xba
    tax
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:Actor::pendingHits,y
    sta a:Actor::pendingHits,y
    rep #$20
    .a16
    ldx z:<setupCurObject
    tya
    sec
    sbc #.loword(actors)
    lsr a
    xba
    tax
    ldy z:<setupCurObject
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:Actor::struckMask,y
    sta a:Actor::struckMask,y
    rep #$20
    .a16
    ldx z:<setupCurObject
    rts

; For a projectile: when SetupObj_FindStruckCharacter finds a character not yet in the parent's (params+0)
; struckMask, records the hit for the parent (its struckMask, the character's pendingHits). Carry set then.
; In: setupCurObject = projectile (X is not read). Out: carry, 16-bit A; X = setupCurObject on a hit and
; when no character is struck, but X = hitCharacter (0-2) when the character was already in struckMask.
SetupObj_RegisterHitForParent:
    jsr SetupObj_FindStruckCharacter
    bcc @noHit
    ldy a:SetupObject::params,x
    sep #$20
    .a8
    ldx z:<hitCharacter
    lda f:SetupObj_BitMasks,x
    and a:Actor::struckMask,y
    bne @noHit
    lda f:SetupObj_BitMasks,x
    ora a:Actor::struckMask,y
    sta a:Actor::struckMask,y
    rep #$20
    .a16
    lda z:<hitCharacter
    xba
    asl a
    clc
    adc #.loword(actors)
    tay
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    sec
    sbc #.loword(actors+3*.sizeof(Actor))
    lsr a
    xba
    tax
    lda f:SetupObj_BitMasks,x
    sep #$20
    .a8
    ora a:Actor::pendingHits,y
    sta a:Actor::pendingHits,y
    rep #$20
    .a16
    ldx z:<setupCurObject
    sec
    rts
@noHit:
    rep #$20
    clc
    rts

; Handler that keeps a dialogue window bound to its record: state 0 calls Jump_Dialogue_BindWindowObjectFar
; once, then Jump_Ui_NoOp (an RTL) every frame. Never frees itself; Setup_RunPhase2 clears these records.
DialogueAnchor_Update:
    lda a:SetupObject::state,x
    bne @bound
    inc a:SetupObject::state,x
    jsl Jump_Dialogue_BindWindowObjectFar
    clc
    rts
@bound:
    jsl Jump_Ui_NoOp
    clc
    rts
