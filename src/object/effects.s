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
    lda #$0001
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
; leave keeps its old position and is not plotted); requests the upload. DB = $7F during the loop. Then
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
    sta z:<(setupTemp+2)
    asl a
    clc
    adc z:<(setupTemp+2)
    sta z:<(setupTemp+2)
    lda #$2800
    sec
    sbc z:<(setupTemp+2)
    sta z:<(setupTemp+2)
    phb
    sep #$20
    .a8
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    lda #$2000
    sta z:<setupTemp
@nextParticle:
    ldy z:<setupTemp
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
    lda z:<setupTemp
    clc
    adc #$0008
    sta z:<setupTemp
    cmp z:<(setupTemp+2)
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
    sta z:<setupTemp
@nextParticle:
    lda z:<setupZero
    jsr SetupRng_Range
    sta z:<setupScratch
    jsr Math_Cos
    sta z:<(setupScratch+2)
    lda z:<setupScratch
    jsr Math_Sin
    sta z:<(setupScratch+4)
    lda z:<setupZero
    jsr SetupRng_Range
    jsr Math_Cos
    sta z:<mathOperandA
    lda #$02C0
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    sta z:<setupScratch
    sta z:<mathOperandA
    lda z:<(setupScratch+2)
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    sta z:<(setupScratch+2)
    lda z:<setupScratch
    sta z:<mathOperandA
    lda z:<(setupScratch+4)
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    sta z:<(setupScratch+4)
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    ldy z:<setupTemp
    lda z:<setupZero
    sta a:BurstParticle::posX,y
    sta a:BurstParticle::posY,y
    lda z:<(setupScratch+2)
    sta a:BurstParticle::xSpeed,y
    lda z:<(setupScratch+4)
    sta a:BurstParticle::ySpeed,y
    plb
    lda z:<setupTemp
    clc
    adc #$0008
    sta z:<setupTemp
    cmp #$2800
    bcc @nextParticle
    rts

; Sets one pixel of the 128 x 64 canvas at 7F:6000 (8 x 8 4bpp tiles, 16 tiles per row): planes 1-3 always,
; plane 0 for odd particles, so the pixel takes colour 14 (even particle) or 15 (odd).
; In: A = x | y << 8 (whole pixels), setupTemp = particle address (bit 3 = odd), DB = $7F.
; Uses setupCallVector as the byte pointer. Returns with 16-bit A and index.
SetupBurst_PlotParticle:
    sta z:<setupScratch
    .a16
    and #$FF00
    xba
    lsr a
    lsr a
    lsr a
    xba
    asl a
    sta z:<(setupScratch+2)
    lda z:<setupScratch
    and #$00FF
    lsr a
    lsr a
    lsr a
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc z:<(setupScratch+2)
    sta z:<(setupScratch+2)
    lda z:<(setupScratch+1)
    and #$0007
    asl a
    clc
    adc z:<(setupScratch+2)
    adc #$6000
    sta z:<setupCallVector
    sep #$30
    .a8
    .i8
    lda z:<setupScratch
    and #$07
    tax
    lda f:SetupBurst_PixelMasks,x
    sta z:<(setupScratch+4)
    lda z:<setupTemp
    bit #$08
    beq @plane1
    ldy #$00
    lda z:<(setupScratch+4)
    ora (<setupCallVector),y
    sta (<setupCallVector),y
@plane1:
    ldy #$01
    lda z:<(setupScratch+4)
    ora (<setupCallVector),y
    sta (<setupCallVector),y
    ldy #$10
    lda z:<(setupScratch+4)
    ora (<setupCallVector),y
    sta (<setupCallVector),y
    ldy #$11
    lda z:<(setupScratch+4)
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
    adc #$E000
    tay
    txa
    sec
    sbc #$E600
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
    sbc #$E000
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
; In: setupCurObject = projectile (X is not read). Out: carry, 16-bit A; X = setupCurObject on a hit.
SetupObj_RegisterHitForParent:
    jsr SetupObj_FindStruckCharacter
    bcc @noHit
    ldy a:SetupObject::params,x
    sep #$20
    .a8
    ldx z:<(setupTemp+10)
    lda f:SetupObj_BitMasks,x
    and a:Actor::struckMask,y
    bne @noHit
    lda f:SetupObj_BitMasks,x
    ora a:Actor::struckMask,y
    sta a:Actor::struckMask,y
    rep #$20
    .a16
    lda z:<(setupTemp+10)
    xba
    asl a
    clc
    adc #$E000
    tay
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    sec
    sbc #$E600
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
