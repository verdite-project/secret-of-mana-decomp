; fx/streaks.s
; D3:FD3F-D4:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D3"

.export Fx_StartStreaksFar, Fx_FreeStreaksFar, Fx_StepStreaksFar

; Far wrapper of Fx_StartStreaks (from Fx_StartEvilGate, and the unreferenced
; Fx_StartStreaksThunk).
Fx_StartStreaksFar:
    jsr Fx_StartStreaks
    rtl

; Starts the streaks effect, which Fx_StartEvilGate runs instead of its own one time
; in 64: loads Fx_StreakEffect into slot 3 with the palette layer, frameLimit = 0 (65536
; frames), resets fxStreakOffset to 1 and gives each of the first targetCount slots a streaks
; record with Fx_StepStreaksThunk / Fx_FreeStreaksThunk. In: Y = FxSpellEffect.
Fx_StartStreaks:
@targetsLeft = $01
@spellEffect = $02                      ; Y at entry
@effectSlot = $04
@paletteLayer = $07                     ; from Fx_LoadEffectFar
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$0001
    sta a:.loword(fxStreakOffset)
    sty z:@spellEffect
    .i16
    ldx #.loword(Fx_StreakEffect)
    jsl Fx_LoadEffectFar
    stx z:@paletteLayer
    txa
    ldx z:@spellEffect
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::arg,x
    lda #$0000
    sta a:FxSpellEffect::frameLimit,x
    lda #.loword(Fx_StepPaletteLayer)
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::stepHandler,x
    lda #.loword(Fx_EndPaletteLayer)
    sta a:FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::endHandler,x
    sep #$20
    .a8
    lda a:FxSpellEffect::targetCount,x
    sta z:@targetsLeft
@nextTarget:
    stx z:@effectSlot
    lda a:FxEffectSlot::target,x
    ldx z:@paletteLayer
    jsr Fx_AllocStreaks
    rep #$20
    .a16
    txa
    ldx z:@effectSlot
    sta a:FxEffectSlot::arg,x
    lda #.loword(Fx_StepStreaksThunk)
    sta a:FxEffectSlot::stepHandler,x
    lda #.loword(Fx_FreeStreaksThunk)
    sta a:FxEffectSlot::endHandler,x
    clc
    txa
    adc #$0008
    tax
    sep #$20
    .a8
    dec z:@targetsLeft
    bne @nextTarget
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

; Allocates a streaks record ($14A bytes zeroed): target position, 20 streak sprites (palette =
; colourSelect bits 4-6; every streak frame $FFFF = not in use), 20 streaks to spawn, the
; first next frame. In: A low byte = target slot, X = loaded effect. Out: X = FxStreaks.
Fx_AllocStreaks:
@streaksLeft = $01
@target = $03                           ; A low byte at entry
@streaks = $04
@enteredA = $06                         ; stack: A at entry, the copy the prologue pushed
@spritePalette = $06                    ; colourSelect bits 4-6; high byte cleared for the word store
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0005
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    sta z:@target
    lda a:FxPaletteLayer::colourSelect,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:@spritePalette
    ldx #$014A
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:@streaks
    clc
    rep #$20
    .a16
    txa
    adc #$0140
    tax
    sep #$20
    .a8
    lda z:@target
    jsl Fx_GetActorPositionFar
    ldx z:@streaks
    stz z:@spritePalette+1
    rep #$20
    .a16
    lda #$0014
    sta z:@streaksLeft
@nextStreak:
    phx
    lda #$000F
    jsl Fx_AllocSpriteFar
    lda z:@spritePalette
    sta a:FxSprite::palette,x
    txa
    plx
    sta a:FxStreak::sprite,x
    lda #$FFFF
    sta a:FxStreak::frame,x
    clc
    txa
    adc #$0010
    tax
    dec z:@streaksLeft
    bne @nextStreak
    ldx z:@streaks
    lda #$0001
    sta a:FxStreaks::spawnTimer,x
    lda #$0014
    sta a:FxStreaks::spawnsLeft,x
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

; Far wrapper of Fx_FreeStreaks (reached through Fx_FreeStreaksThunk).
Fx_FreeStreaksFar:
    jsr Fx_FreeStreaks
    rtl

; End handler of the streaks: frees the 20 sprites and the record. In: X = FxStreaks.
Fx_FreeStreaks:
@streaksLeft = $01
@streaks = $03                          ; X at entry
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:@streaks
    txy
    lda #$0014
    sta z:@streaksLeft
@nextStreak:
    ldx a:FxStreak::sprite,y
    phy
    jsl Fx_FreeSpriteFar
    pla
    clc
    adc #$0010
    tay
    dec z:@streaksLeft
    bne @nextStreak
    ldx z:@streaks
    jsl Fx_FreeFar
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Moves the streaks left by their velocity and animates them (frames 0-3 of Fx_StreakFrames,
; 4 frames each); a streak whose x passes -8 is retired (frame $FFFF, not drawn again).
; In: X = first FxStreak. Out: A = number of streaks drawn (16-bit, high byte 0). X is not kept.
Fx_MoveStreaks:
@streaksLeft = $01
@streaksDrawn = $03                     ; returned in A
@returnA = $04                          ; stack: the epilogue's PLA pulls it into A
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stz z:@streaksDrawn
    lda #$0014
    sta z:@streaksLeft
@nextStreak:
    lda a:FxStreak::frame,x
    inc a
    beq @skip
    dec a:FxStreak::frameTimer,x
    bne @draw
    cmp #$0004
    bcc @storeFrame
    lda #$0000
@storeFrame:
    sta a:FxStreak::frame,x
    lda #$0004
    sta a:FxStreak::frameTimer,x
@draw:
    lda a:FxStreak::frame,x
    asl a
    and #$00FF
    clc
    adc #.loword(Fx_StreakFrames)
    sec
    sbc #.loword(Fx_EffectData)
    txy
    phx
    tax
    lda a:FxStreak::posY,y
    pha
    sep #$20
    .a8
    lda a:FxStreak::velXFraction,y
    clc
    adc a:FxStreak::posXFraction,y
    sta a:FxStreak::posXFraction,y
    rep #$20
    .a16
    lda a:FxStreak::posX,y
    adc a:FxStreak::velX,y
    pha
    sta a:FxStreak::posX,y
    clc
    adc #$0008
    bpl @visible
    lda #$FFFF
    sta a:FxStreak::frame,y
    bra @restore
@visible:
    inc z:@streaksDrawn
    jsl Fx_SetSpriteFromFrameFar
@restore:
    ply
    ply
    plx
@skip:
    clc
    txa
    adc #$0010
    tax
    dec z:@streaksLeft
    bne @nextStreak
    lda z:@streaksDrawn
    sep #$20
    .a8
    sta @returnA,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Spawns the next streak (nextStreak + 1, ring of 20; nothing while that streak is still in
; use) at x = $110 (right of the screen), y = target y - 32 .. +31 at random, velocity -2 plus a
; random fraction (moving left 1-2 pixels); the next spawn follows in 4-35 frames. The last
; streak starts fxStreakOffset further right with no fraction, spawning stops, and
; fxStreakOffset is multiplied by 16 for the next target. In: X = FxStreaks.
Fx_SpawnStreak:
@streaks = $01                          ; X at entry
@streak = $03                           ; the FxStreak being spawned
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:@streaks
    lda a:FxStreaks::nextStreak,x
    inc a
    cmp #$0014
    bcc @storeNext
    lda #$0000
@storeNext:
    sta a:FxStreaks::nextStreak,x
    sep #$20
    .a8
    xba
    lda #$10
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    clc
    adc z:@streaks
    tay
    lda a:FxStreak::frame,y
    inc a
    bne @return
    sta a:FxStreak::frame,y
    lda #$0110
    sta a:FxStreak::posX,y
    lda #$0001
    sta a:FxStreak::frameTimer,y
    sty z:@streak
    sep #$20
    .a8
    lda #$00
    jsl Fx_RandomBelowFar
    ldy z:@streak
    sta a:FxStreak::velXFraction,y
    lda #$01
    jsl Fx_RandomBelowFar
    rep #$20
    .a16
    ldy z:@streak
    clc
    adc #$0001
    eor #$FFFF
    sta a:FxStreak::velX,y
    lda #$0040
    jsl Fx_RandomBelowFar
    sec
    sbc #$0020
    ldx z:@streaks
    ldy z:@streak
    clc
    adc a:FxStreaks::targetY,x
    sta a:FxStreak::posY,y
    lda #$0020
    jsl Fx_RandomBelowFar
    clc
    adc #$0004
    ldx z:@streaks
    sta a:FxStreaks::spawnTimer,x
    dec a:FxStreaks::spawnsLeft,x
    bne @return
    stz a:FxStreaks::spawnTimer,x
    ldy z:@streak
    lda a:.loword(fxStreakOffset)
    clc
    adc #$0110
    sta a:FxStreak::posX,y
    lda a:.loword(fxStreakOffset)
    asl a
    asl a
    asl a
    asl a
    sta a:.loword(fxStreakOffset)
    lda #$0000
    sta a:FxStreak::velXFraction,y
@return:
    ldx z:@streaks
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Far wrapper of Fx_StepStreaks (reached through Fx_StepStreaksThunk).
Fx_StepStreaksFar:
    jsr Fx_StepStreaks
    rtl

; Step handler of the streaks: spawns when the timer runs out and moves them.
; In: X = FxStreaks. Out: A = $FFFF while streaks are drawn or left to spawn, else 0.
; No frame.
Fx_StepStreaks:
    phd
    php
    rep #$20
    .a16
    dec a:FxStreaks::spawnTimer,x
    bne @move
    lda #$0001
    sta a:FxStreaks::spawnTimer,x
    jsr Fx_SpawnStreak
@move:
    phx
    jsr Fx_MoveStreaks
    plx
    clc
    adc a:FxStreaks::spawnsLeft,x
    beq @return
    lda #$FFFF
@return:
    plp
    pld
    rts
