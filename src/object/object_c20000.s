; object/object_c20000.s
; C2:0000-C2:102B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Setup_RunMapObjectsFar, Setup_UpdateObjectsFar, Setup_DrawObjectFar, Setup_UploadVramFar
.export Setup_DrawAllFar, Setup_InitGameFar, Setup_RunPhase2Far, Setup_UpdateContactsFar
.export Setup_FlagNumberObjectsFar, SetupObj_TakeHitReaction, sub_C2051C
.export SetupObj_FindStruckCharacter, SetupObj_BitMasks, SetupObj_GetTargetDistanceClass
.export SetupObj_GetTargetDistance16, SetupObj_GetTargetDistance, SetupObj_GetDistanceTo
.export SetupObj_GetDirection4ToTarget, SetupObj_GetDirection8ToTarget, SetupObj_GetAngleToTarget
.export SetupObj_GetDamageLevel, SetupObj_StepWithSlide, SetupObj_CheckDefeated, SetupObj_StartDeath
.export SetupObj_DoNothing, SetupObj_DeathFade, SetupObj_DeathExplosions, SetupObj_DeathFadeWithCall
.export SetupObj_TriggerEvent, SetupObj_SpawnAtRandomWithPalette, SetupObj_SpawnAtRandomOffset
.export SetupObj_CyclePaletteRows, SetupObj_SelectFrameBankC7, SetupObj_ClearAll, SetupObj_Allocate

; Far entry (JSL): Setup_RunMapObjects. Called by the map loader (C0) when a map is entered.
Setup_RunMapObjectsFar:
    jmp Setup_RunMapObjects

; Far entry (JSL): Setup_UpdateObjects, once per frame from the field loop (engine_7).
Setup_UpdateObjectsFar:
    jmp Setup_UpdateObjects

; Far entry (JSL): Setup_DrawObject, from the sprite pass (engine_3) when objectSetupMode bit 7.
Setup_DrawObjectFar:
    jmp Setup_DrawObject

; Far entry (JSL): Setup_UploadVram, from the NMI handler when objectSetupMode bit 7 (name-i).
Setup_UploadVramFar:
    jmp Setup_UploadVram

; Far entry (JSL): Setup_DrawAll, the self-drawn objects ($8C) after the sprite pass.
Setup_DrawAllFar:
    jmp Setup_DrawAll

; Far entry (JSL): Setup_InitGame. In: A = the seed passed on to C2:3057 and C0:0045.
Setup_InitGameFar:
    jmp Setup_InitGame

; Far entry (JSL): Setup_RunPhase2, the object's second set-up script (name-e, C2:019E caller).
Setup_RunPhase2Far:
    jmp Setup_RunPhase2

; Far entry (JSL): Setup_UpdateContacts, from the frame code when objectSetupMode bit 7.
Setup_UpdateContactsFar:
    jmp Setup_UpdateContacts

; Far entry (JSL): Setup_FlagNumberObjects, called when a field ring closes (module_c_1).
Setup_FlagNumberObjectsFar:
    jmp Setup_FlagNumberObjects

; Sets the constants setupZero = 0 and setupAllOnes = $FFFF, copies the 55-byte table with
; C2:3057 and calls C0:0045 (combat work area) with A. Far: preserves P, D, DB.
Setup_InitGame:
    php
    phd
    phb
    pha
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    pla
    pha
    jsr SetupRng_Seed
    stz z:<setupZero
    lda #$FFFF
    sta z:<setupAllOnes
    pla
    jsl Stub_Combat_InitWorkArea
    plb
    pld
    plp
    rtl

; Map entry: runs set-up script $61BA, clears the upload requests, the Mode 7 matrix and
; paletteRowIds, then walks entityTable (16-byte entries) and, for each entity of type $57-$7F
; whose event flag nibble lies in its +9 range, stores the type in setupObjectType and runs
; Setup_StartScripts[type - $54]. setupPaletteBase counts the objects started.
Setup_RunMapObjects:
    php
    phd
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    lda #.loword(Setup_Scripts)
    jsr Setup_RunScript
    stz a:setupBgUploadMode
    stz a:setupMapUploadPending
    stz a:setupGfxUploadPending
    stz a:setupPendingCaster
    stz a:setupAnimCommandActor
    stz a:setupMode7Matrix
    stz a:setupMode7Matrix+2
    stz a:setupMode7Matrix+4
    stz a:setupMode7Matrix+6
    stz a:setupMode7Matrix+8
    stz a:setupMode7Matrix+10
    stz a:setupPaletteBase
    stz a:setupPhase2Flag
    ldy z:<setupZero
    lda z:<setupZero
@clearPaletteIds:
    sta a:paletteRowIds,y
    iny
    iny
    cpy #$0010
    bne @clearPaletteIds
    ldy z:<setupZero
@nextEntity:
    sty a:setupEntityOffset
    lda z:<setupZero
    sep #$20
    .a8
    lda a:.loword(entityTable+13),y
    beq @done
    cmp #$57
    bcc @skipEntity
    cmp #$80
    bcs @skipEntity
    sta z:<(setupTemp+4)
    lda a:.loword(entityTable+8),y
    tax
    lda a:.loword(eventFlags),x
    and #$0F
    sta z:<setupTemp
    lda a:.loword(entityTable+9),y
    and #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:<(setupTemp+2)
    lda z:<setupTemp
    cmp z:<(setupTemp+2)
    bcc @skipEntity
    lda a:.loword(entityTable+9),y
    and #$0F
    cmp z:<setupTemp
    bcc @skipEntity
    lda z:<(setupTemp+4)
    rep #$20
    .a16
    sta a:setupObjectType
    sec
    sbc #$0054
    asl a
    tax
    lda f:Setup_StartScripts,x
    phy
    jsr Setup_RunScript
    ply
    inc a:setupPaletteBase
@skipEntity:
    rep #$20
    tya
    clc
    adc #$0010
    tay
    bra @nextEntity
@done:
    plb
    pld
    plp
    rtl

Setup_StartScripts:
    .addr .loword(Setup_Scripts+181)
    .addr .loword(Setup_Scripts+312)
    .addr .loword(Setup_Scripts+312)
    .addr .loword(Setup_Scripts+17)
    .addr .loword(Setup_Scripts+396)
    .addr .loword(Setup_Scripts+181)
    .addr .loword(Setup_Scripts+147)
    .addr .loword(Setup_Scripts+278)
    .addr .loword(Setup_Scripts+53)
    .addr .loword(Setup_Scripts+456)
    .addr .loword(Setup_Scripts+342)
    .addr .loword(Setup_Scripts+327)
    .addr .loword(Setup_Scripts+490)
    .addr .loword(Setup_Scripts+426)
    .addr .loword(Setup_Scripts+556)
    .addr .loword(Setup_Scripts+37)
    .addr .loword(Setup_Scripts+512)
    .addr .loword(Setup_Scripts+87)
    .addr .loword(Setup_Scripts+164)
    .addr .loword(Setup_Scripts+181)
    .addr .loword(Setup_Scripts+216)
    .addr .loword(Setup_Scripts+601)
    .addr .loword(Setup_Scripts+631)
    .addr .loword(Setup_Scripts+295)
    .addr .loword(Setup_Scripts+251)
    .addr .loword(Setup_Scripts+70)
    .addr .loword(Setup_Scripts+252)
    .addr .loword(Setup_Scripts+703)
    .addr .loword(Setup_Scripts+117)
    .addr .loword(Setup_Scripts+312)
    .addr .loword(Setup_Scripts+534)
    .addr .loword(Setup_Scripts+733)
    .addr .loword(Setup_Scripts+360)
    .addr .loword(Setup_Scripts+756)
    .addr .loword(Setup_Scripts+473)
    .addr .loword(Setup_Scripts+779)
    .addr .loword(Setup_Scripts+578)
    .addr .loword(Setup_Scripts+802)
    .addr .loword(Setup_Scripts+312)
    .addr .loword(Setup_Scripts+616)
    .addr .loword(Setup_Scripts+667)
    .addr .loword(Setup_Scripts+378)
    .addr .loword(Setup_Scripts+826)
    .addr .loword(Setup_Scripts+827)

Setup_Phase2Scripts:
    .addr .loword(Setup_Scripts+196)
    .addr .loword(Setup_Scripts+320)
    .addr .loword(Setup_Scripts+320)
    .addr .loword(Setup_Scripts+25)
    .addr .loword(Setup_Scripts+412)
    .addr .loword(Setup_Scripts+196)
    .addr .loword(Setup_Scripts+155)
    .addr .loword(Setup_Scripts+286)
    .addr .loword(Setup_Scripts+63)
    .addr .loword(Setup_Scripts+464)
    .addr .loword(Setup_Scripts+350)
    .addr .loword(Setup_Scripts+335)
    .addr .loword(Setup_Scripts+498)
    .addr .loword(Setup_Scripts+442)
    .addr .loword(Setup_Scripts+569)
    .addr .loword(Setup_Scripts+45)
    .addr .loword(Setup_Scripts+520)
    .addr .loword(Setup_Scripts+105)
    .addr .loword(Setup_Scripts+172)
    .addr .loword(Setup_Scripts+196)
    .addr .loword(Setup_Scripts+231)
    .addr .loword(Setup_Scripts+609)
    .addr .loword(Setup_Scripts+646)
    .addr .loword(Setup_Scripts+303)
    .addr .loword(Setup_Scripts+251)
    .addr .loword(Setup_Scripts+80)
    .addr .loword(Setup_Scripts+266)
    .addr .loword(Setup_Scripts+716)
    .addr .loword(Setup_Scripts+135)
    .addr .loword(Setup_Scripts+320)
    .addr .loword(Setup_Scripts+542)
    .addr .loword(Setup_Scripts+742)
    .addr .loword(Setup_Scripts+368)
    .addr .loword(Setup_Scripts+765)
    .addr .loword(Setup_Scripts+481)
    .addr .loword(Setup_Scripts+788)
    .addr .loword(Setup_Scripts+591)
    .addr .loword(Setup_Scripts+806)
    .addr .loword(Setup_Scripts+320)
    .addr .loword(Setup_Scripts+624)
    .addr .loword(Setup_Scripts+682)
    .addr .loword(Setup_Scripts+386)
    .addr .loword(Setup_Scripts+826)
    .addr .loword(Setup_Scripts+837)

; Sets setupPhase2Flag and runs Setup_Phase2Scripts[setupObjectType - $54], reloads the
; palettes, frees records 10/11 whose updateHandler is $3D34, and uploads the tile blocks.
Setup_RunPhase2:
    php
    phd
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    lda z:<setupAllOnes
    sta a:setupPhase2Flag
    lda a:setupObjectType
    sec
    sbc #$0054
    asl a
    tax
    lda f:Setup_Phase2Scripts,x
    jsr Setup_RunScript
    jsr Setup_ReloadPalettes
    lda a:.loword(actors+3726)
    cmp #$3D34
    bne @loc_C201D0
    stz a:.loword(actors+$E00+Actor::slotState)
@loc_C201D0:
    lda a:.loword(actors+4238)
    cmp #$3D34
    bne @loc_C201DB
    stz a:.loword(actors+$1000+Actor::slotState)
@loc_C201DB:
    jsl Vram_UploadTileBlocks
    plb
    pld
    plp
    rtl

; Reloads every palette row listed in paletteRowIds (16 bytes, 0 = unused).
Setup_ReloadPalettes:
    ldx z:<setupZero
@loc_C201E5:
    lda a:paletteRowIds,x
    .a16
    and #$00FF
    beq @loc_C201F2
    phx
    jsr Setup_LoadPaletteRow
    plx
@loc_C201F2:
    inx
    .i16
    cpx #$0010
    bne @loc_C201E5
    rts

; Per frame: SetupObj_UpdateAll, then, once no cells wait for upload, starts the spell of the
; pending caster (Stub_Spell_BeginCast; Stub_Spell_CastFar when it returns 0) and clears setupPendingCaster.
Setup_UpdateObjects:
    php
    phd
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    jsr SetupObj_UpdateAll
    lda a:setupPendingCaster
    beq @loc_C20236
    lda a:cellUploadCount
    and #$00FF
    bne @loc_C20236
    ldx a:setupPendingCaster
    jsl Stub_Spell_BeginCast
    and #$00FF
    bne @clearCaster
    lda a:setupPendingCaster
    tax
    stz a:Actor::effectState,x
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@clearCaster:
    stz a:setupPendingCaster
@loc_C20236:
    plb
    pld
    plp
    rtl

; Draws the current object (SetupObj_Draw). Far: preserves P, D, DB.
Setup_DrawObject:
    php
    phd
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    jsr SetupObj_Draw
    plb
    pld
    plp
    rtl

; Runs every object's self-draw routine (SetupObj_DrawSelfDrawn). Far: preserves P, D, DB.
Setup_DrawAll:
    php
    phd
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    jsr SetupObj_DrawSelfDrawn
    plb
    pld
    plp
    rtl

; NMI-time uploads, DB = $00: the queued frame cells (cellUploadQueue, 2 x $40 bytes each from
; bank $7F), the BG frame (Setup_UploadBgMapRows or Setup_UploadMode7 by setupBgUploadMode),
; the BG map high bytes (setupMapUploadPending) and the $800-byte graphics block 7F:6000 ->
; VRAM $6200 (setupGfxUploadPending, held while dialogueRequests bit 6). Then C2:300B.
Setup_UploadVram:
    php
    phd
    phb
    rep #$20
    .a16
    sep #$10
    .i8
    lda #$0200
    tcd
    ldx #$00
    phx
    plb
    ldx z:<cellUploadCount
    beq @bgMap
    ldx #$01
    stx a:DMAP6
    stx a:DMAP7
    ldx #$18
    stx a:BBAD6
    stx a:BBAD7
    ldx #$7F
    stx a:A1B6
    stx a:A1B7
    ldy #$00
@nextCell:
    tya
    asl a
    asl a
    tax
    lda #$0040
    sta a:DASL6
    sta a:DASL7
    lda f:$7E0000+cellUploadQueue,x
    sta a:A1TL6
    clc
    adc #$0200
    sta a:A1TL7
    lda f:$7E0000+cellUploadQueue+2,x
    sta a:VMADDL
    ldx #$40
    stx a:MDMAEN
    clc
    adc #$0100
    sta a:VMADDL
    ldx #$80
    stx a:MDMAEN
    iny
    cpy z:<cellUploadCount
    bne @nextCell
@bgMap:
    lda a:setupBgUploadMode
    beq @mapHighBytes
    bit #$0002
    bne @loc_C202E9
    lda a:setupBgScreenX
    clc
    adc #$0120
    bmi @loc_C202EC
    sec
    sbc #$01C0
    bpl @loc_C202EC
    jsr Setup_UploadBgMapRows
    bra @loc_C202EC
@loc_C202E9:
    jsr Setup_UploadMode7
@loc_C202EC:
    stz a:setupBgUploadMode
@mapHighBytes:
    ldx a:setupMapUploadPending
    beq @gfxBlock
    ldx #$00
    stx a:DMAP7
    ldx #$19
    stx a:BBAD7
    ldx #$7F
    stx a:A1B7
    lda #$0800
    sta a:DASL7
    lda a:setupMapUploadSource
    sta a:A1TL7
    lda a:setupMapUploadDest
    sta a:VMADDL
    ldx #$80
    stx a:MDMAEN
    ldx #$00
    stx a:setupMapUploadPending
@gfxBlock:
    ldx a:setupGfxUploadPending
    beq @done
    lda a:dialogueRequests
    bit #$0040
    bne @done
    ldx #$01
    stx a:DMAP7
    ldx #$18
    stx a:BBAD7
    ldx #$7F
    stx a:A1B7
    lda #$0800
    sta a:DASL7
    lda #$6000
    sta a:A1TL7
    lda #$6200
    sta a:VMADDL
    ldx #$80
    stx a:MDMAEN
    ldx #$00
    stx a:setupGfxUploadPending
@done:
    ldx #$01
    stx a:DMAP7
    jsr SetupRng_Range
    plb
    pld
    plp
    rtl

; Calls SetupObj_MarkCharacterContacts for each live object record among records 3-5 (slots
; 0-2 relative to E600).
Setup_UpdateContacts:
    php
    phd
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    ldy #$0000
@loc_C20375:
    tya
    xba
    asl a
    clc
    adc #$E600
    tax
    stx z:<setupCurObject
    lda a:Actor::slotState,x
    and #$00FF
    beq @loc_C2038C
    phy
    jsr SetupObj_MarkCharacterContacts
    ply
@loc_C2038C:
    iny
    cpy #$0003
    bne @loc_C20375
    plb
    pld
    plp
    rtl

; Sets byte +$61 to 1 in every record 3-5 whose +$60 is $40 and whose type byte +$180 is a set-up
; object ($57-$7F).
Setup_FlagNumberObjects:
    php
    phd
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    ldy #$0003
@loc_C203A8:
    tya
    xba
    asl a
    tax
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectState),x
    cmp #$40
    bne @loc_C203C5
    lda a:.loword(actors+Actor::typeId),x
    cmp #$57
    bcc @loc_C203C5
    cmp #$80
    bcs @loc_C203C5
    lda #$01
    sta a:.loword(actors+Actor::weaponTrailActive),x
@loc_C203C5:
    rep #$30
    .a16
    iny
    cpy #$0006
    bcc @loc_C203A8
    plb
    pld
    plp
    rtl

; Uploads 16 rows of the BG2 frame map ($40 bytes each) from 7F:BC00 to VRAM $3800, or the blank
; row for rows outside the screen. 8-bit X/Y, DB = $00.
Setup_UploadBgMapRows:
    .i8
    ldx #$18
    stx a:BBAD7
    ldy #$00
@nextRow:
    .a16
    lda #$0040
    sta a:DASL7
    tya
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:setupBgUploadMode
    clc
    adc #$3800
    sta a:VMADDL
    lda a:setupBgScreenY
    clc
    adc #$0010
    bmi @blankRow
    sec
    sbc #$0100
    bpl @blankRow
    ldx #$01
    stx a:DMAP7
    ldx #$7F
    stx a:A1B7
    lda a:setupBgUploadMode
    asl a
    clc
    adc #$BC00
    sta a:A1TL7
    bra @loc_C20424
@blankRow:
    ldx #$01
    stx a:DMAP7
    ldx #^Setup_BlankMapRow
    stx a:A1B7
    lda #.loword(Setup_BlankMapRow)
    sta a:A1TL7
@loc_C20424:
    ldx #$80
    stx a:MDMAEN
    lda a:setupBgScreenY
    clc
    adc #$0008
    sta a:setupBgScreenY
    iny
    cpy #$10
    bne @nextRow
    rts

; Writes the Mode 7 matrix from setupMode7Matrix and DMAs 16 rows of the Mode 7 map (low bytes,
; VMAIN = 0) from 7F:BC00. 8-bit X/Y, DB = $00.
Setup_UploadMode7:
    ldx a:setupMode7Matrix
    stx a:M7A
    ldx a:setupMode7Matrix+1
    stx a:M7A
    ldx a:setupMode7Matrix+2
    stx a:M7B
    ldx a:setupMode7Matrix+3
    stx a:M7B
    ldx a:setupMode7Matrix+4
    stx a:M7C
    ldx a:setupMode7Matrix+5
    stx a:M7C
    ldx a:setupMode7Matrix+6
    stx a:M7D
    ldx a:setupMode7Matrix+7
    stx a:M7D
    ldx a:setupMode7Matrix+8
    stx a:M7X
    ldx a:setupMode7Matrix+9
    stx a:M7X
    ldx a:setupMode7Matrix+10
    stx a:M7Y
    ldx a:setupMode7Matrix+11
    stx a:M7Y
    .i8
    ldx #$00
    stx a:VMAIN
    ldx #$18
    stx a:BBAD7
    ldy #$00
@loc_C2048D:
    .a16
    lda #$0020
    sta a:DASL7
    tya
    xba
    lsr a
    sta a:setupBgUploadMode
    sta a:VMADDL
    ldx #$00
    stx a:DMAP7
    ldx #$7F
    stx a:A1B7
    lda a:setupBgUploadMode
    lsr a
    clc
    adc #$BC00
    sta a:A1TL7
    ldx #$80
    stx a:MDMAEN
    iny
    cpy #$10
    bne @loc_C2048D
    ldx #$80
    stx a:VMAIN
    rts

Setup_BlankMapRow:
    .word $0300, $0300, $0300, $0300, $0300, $0300, $0300, $0300
    .word $0300, $0300, $0300, $0300, $0300, $0300, $0300, $0300
    .word $0300, $0300, $0300, $0300, $0300, $0300, $0300, $0300
    .word $0300, $0300, $0300, $0300, $0300, $0300, $0300, $0300

; Out: carry set if the object is dead (status bit 15) or a pending hit reaction (hitReaction
; bit 0) was taken now (the bit is cleared). In: X = object.
SetupObj_TakeHitReaction:
    sep #$20
    .a8
    lda a:Actor::status+1,x
    bmi @loc_C20514
    lda a:SetupObject::hitReaction,x
    bit #$01
    beq @loc_C20518
    and #$FE
    sta a:SetupObject::hitReaction,x
@loc_C20514:
    rep #$20
    .a16
    sec
    rts
@loc_C20518:
    rep #$20
    clc
    rts

; Out: carry set if Actor byte +$35 (high byte of entityOffset) is non-zero, and the byte is cleared; carry clear
; otherwise. In: X = record. No writer of the byte was found in the generated source (an entityOffset word store
; sets it). The carry is used only by the action end test C2:36B8; Tropicallo_TestHit, Brambler_TestHit,
; WallFaceEye_TestHit and LimeSlime_TestHit call it only to clear the byte (they ignore the carry and call
; SetupObj_TakeHitReaction next). Left automatic: what sets the byte is not known (review-c).
sub_C2051C:
    sep #$20
    .a8
    lda a:Actor::entityOffset+1,x
    beq @loc_C2052A
    stz a:Actor::entityOffset+1,x
    rep #$20
    .a16
    sec
    rts
@loc_C2052A:
    rep #$20
    clc
    rts

; If a character's weapon box hits the current object (SetupObj_FindCharacterStrike), marks the
; object in the character's struckMask and the character in the object's pendingHits; carry set.
SetupObj_RecordCharacterStrike:
    jsr SetupObj_FindCharacterStrike
    bcc @loc_C2055D
    ldx z:<setupCurIndex
    lda z:<hitCharacter
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:Actor::struckMask,y
    sta a:Actor::struckMask,y
    ldx z:<hitCharacter
    ldy z:<setupCurObject
    lda f:SetupObj_BitMasks,x
    ora a:Actor::pendingHits,y
    sta a:Actor::pendingHits,y
    rep #$20
    .a16
    ldx z:<setupCurObject
    sec
@loc_C2055D:
    rts

; Out: carry set and z:$24 = the first character (0-2) whose weapon box overlaps the current
; object's hurt box at reach height, unless its guard box takes the blow.
SetupObj_FindCharacterStrike:
    ldx z:<setupCurObject
    jsr SetupObj_LoadHurtBoxes
    bcs @loc_C2058B
    stz z:<hitCharacter
@nextCharacter:
    ldy z:<hitCharacter
    jsr SetupObj_LoadCharacterWeaponBox
    bcs @loc_C20582
    lda z:<hitCharacter
    jsr SetupObj_CheckHeightReach
    bcs @loc_C20582
    jsr SetupObj_TestGuardBox
    bcs @loc_C20582
    jsr SetupObj_TestHurtBox
    bcc @loc_C20582
    ldx z:<setupCurObject
    rts
@loc_C20582:
    inc z:<hitCharacter
    lda z:<hitCharacter
    .a16
    cmp #$0003
    bcc @nextCharacter
@loc_C2058B:
    ldx z:<setupCurObject
    clc
    rts

; If the current object's weapon box hits a character (SetupObj_FindStruckCharacter), marks the
; character in pendingHits/struckMask; carry set.
SetupObj_RecordStrikeOnCharacter:
    jsr SetupObj_FindStruckCharacter
    bcc @loc_C205BE
    ldx z:<setupCurIndex
    lda z:<hitCharacter
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:Actor::pendingHits,y
    sta a:Actor::pendingHits,y
    ldx z:<hitCharacter
    ldy z:<setupCurObject
    lda f:SetupObj_BitMasks,x
    ora a:Actor::struckMask,y
    sta a:Actor::struckMask,y
    rep #$20
    .a16
    ldx z:<setupCurObject
    sec
@loc_C205BE:
    rts

; Out: carry set and z:$24 = the first character (0-2) whose hurt box the current object's weapon
; box overlaps, unless the character's guard box deflects it.
SetupObj_FindStruckCharacter:
    ldx z:<setupCurObject
    jsr SetupObj_LoadWeaponBox
    bcs @loc_C205EC
    stz z:<hitCharacter
@nextCharacter:
    ldy z:<hitCharacter
    jsr SetupObj_LoadCharacterHurtBoxes
    bcs @loc_C205E3
    lda z:<hitCharacter
    jsr SetupObj_CheckHeightReach
    bcs @loc_C205E3
    jsr SetupObj_TestCharacterGuardBox
    bcs @loc_C205E3
    jsr SetupObj_TestHurtBox
    bcc @loc_C205E3
    ldx z:<setupCurObject
    rts
@loc_C205E3:
    inc z:<hitCharacter
    lda z:<hitCharacter
    .a16
    cmp #$0003
    bcc @nextCharacter
@loc_C205EC:
    ldx z:<setupCurObject
    clc
    rts

SetupObj_BitMasks:
    .byte $01, $02, $04, $08, $10, $20, $40, $80

; Out: carry set if weapon box ($56/$58 centre, $5A/$5C half sizes) overlaps hurt box ($46/$48,
; $4A/$4C); a zero-sized hurt box never overlaps.
SetupObj_TestHurtBox:
    lda z:<hurtBoxHalfWidth
    ora z:<hurtBoxHalfHeight
    beq @loc_C2062B
    lda z:<hurtBoxX
    sec
    sbc z:<weaponBoxX
    bpl @loc_C20609
    .a16
    eor #$FFFF
    inc a
@loc_C20609:
    sta z:<boxScratch
    lda z:<hurtBoxHalfWidth
    clc
    adc z:<weaponBoxHalfWidth
    cmp z:<boxScratch
    bcc @loc_C2062B
    lda z:<hurtBoxY
    sec
    sbc z:<weaponBoxY
    bpl @loc_C2061F
    eor #$FFFF
    inc a
@loc_C2061F:
    sta z:<boxScratch
    lda z:<hurtBoxHalfHeight
    clc
    adc z:<weaponBoxHalfHeight
    cmp z:<boxScratch
    bcc @loc_C2062B
    rts
@loc_C2062B:
    clc
    rts

; Guard box test of the object against character A. Out: carry set if the character already
; struck this object (struckMask bit) or the weapon box touches the guard box ($4E-$54); the
; touch marks the object in struckMask and plays sound 0, so the blow is spent.
SetupObj_TestGuardBox:
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    ldx z:<setupCurIndex
    lda f:SetupObj_BitMasks,x
    and a:Actor::struckMask,y
    rep #$20
    .a16
    bne @loc_C2068C
    lda z:<guardBoxHalfWidth
    ora z:<guardBoxHalfHeight
    beq @loc_C2068E
    lda z:<guardBoxX
    sec
    sbc z:<weaponBoxX
    bpl @loc_C20654
    eor #$FFFF
    inc a
@loc_C20654:
    sta z:<boxScratch
    lda z:<guardBoxHalfWidth
    clc
    adc z:<weaponBoxHalfWidth
    cmp z:<boxScratch
    bcc @loc_C2068E
    lda z:<guardBoxY
    sec
    sbc z:<weaponBoxY
    bpl @loc_C2066A
    eor #$FFFF
    inc a
@loc_C2066A:
    sta z:<boxScratch
    lda z:<guardBoxHalfHeight
    clc
    adc z:<weaponBoxHalfHeight
    cmp z:<boxScratch
    bcc @loc_C2068E
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:Actor::struckMask,y
    sta a:Actor::struckMask,y
    rep #$20
    .a16
    lda #$0000
    .i16
    ldx #$0000
    jsr Setup_PlaySfx
@loc_C2068C:
    sec
    rts
@loc_C2068E:
    clc
    rts

; Out: carry set if the weapon box touches the character's guard box ($4E-$54).
SetupObj_TestCharacterGuardBox:
    clc
    lda z:<guardBoxHalfWidth
    ora z:<guardBoxHalfHeight
    beq @loc_C206C4
    lda z:<guardBoxX
    sec
    sbc z:<weaponBoxX
    bpl @loc_C206A2
    .a16
    eor #$FFFF
    inc a
@loc_C206A2:
    sta z:<boxScratch
    lda z:<guardBoxHalfWidth
    clc
    adc z:<weaponBoxHalfWidth
    cmp z:<boxScratch
    bcc @loc_C206C4
    lda z:<guardBoxY
    sec
    sbc z:<weaponBoxY
    bpl @loc_C206B8
    eor #$FFFF
    inc a
@loc_C206B8:
    sta z:<boxScratch
    lda z:<guardBoxHalfHeight
    clc
    adc z:<weaponBoxHalfHeight
    cmp z:<boxScratch
    bcc @loc_C206C4
    sec
@loc_C206C4:
    rts

; Out: carry set if the heights are out of reach. When both records have layerFlags bits 0-1 = 3
; the result is inverted. In: z:$24 = character.
SetupObj_CheckHeightReach:
    ldx z:<setupCurObject
    lda z:<hitCharacter
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    lda a:Actor::layerFlags,y
    ora a:Actor::layerFlags,x
    and #$03
    cmp #$03
    bne @loc_C206E9
    rep #$20
    .a16
    jsr SetupObj_CompareHeights
    bcs @loc_C206E7
    sec
    rts
@loc_C206E7:
    clc
    rts
@loc_C206E9:
    rep #$20
    jsr SetupObj_CompareHeights
    rts

; Out: carry set if |z:$62 - z:$64| >= $81.
SetupObj_CompareHeights:
    lda z:<hurtBoxZ
    sec
    sbc z:<weaponBoxZ
    bpl @loc_C206FA
    .a16
    eor #$FFFF
    inc a
@loc_C206FA:
    cmp #$0081
    rts

; Loads the object's hurt box to $46-$4C and guard box to $4E-$54 (centre = mapX, mapY - z/2,
; signed byte offsets) and its z to $62. Out: carry set if it has neither box. In: X = object.
SetupObj_LoadHurtBoxes:
    lda a:SetupObject::hurtBoxSize,x
    ora a:SetupObject::guardBoxSize,x
    bne @loc_C20708
    sec
    rts
@loc_C20708:
    lda a:SetupObject::mapX,x
    sta z:<boxScratch
    lda a:SetupObject::z,x
    lsr a
    .a16
    eor #$FFFF
    inc a
    clc
    adc a:SetupObject::mapY,x
    sta z:<(boxScratch+2)
    lda a:SetupObject::z,x
    sta z:<hurtBoxZ
    txy
    sep #$20
    .a8
    .i16
    ldx #$0000
@loc_C20726:
    lda a:SetupObject::hurtBoxOffset,y
    sta z:<hurtBoxX,x
    bpl @loc_C20733
    lda #$FF
    sta z:<(hurtBoxX+1),x
    bra @loc_C20735
@loc_C20733:
    stz z:<(hurtBoxX+1),x
@loc_C20735:
    inx
    inx
    iny
    cpx #$0008
    bne @loc_C20726
    ldy z:<setupCurObject
    ldx #$0000
@loc_C20742:
    lda a:SetupObject::guardBoxOffset,y
    sta z:<guardBoxX,x
    bpl @loc_C2074F
    lda #$FF
    sta z:<(guardBoxX+1),x
    bra @loc_C20751
@loc_C2074F:
    stz z:<(guardBoxX+1),x
@loc_C20751:
    inx
    inx
    iny
    cpx #$0008
    bne @loc_C20742
    rep #$20
    .a16
    lda z:<boxScratch
    clc
    adc z:<hurtBoxX
    sta z:<hurtBoxX
    lda z:<(boxScratch+2)
    clc
    adc z:<hurtBoxY
    sta z:<hurtBoxY
    lda z:<boxScratch
    clc
    adc z:<guardBoxX
    sta z:<guardBoxX
    lda z:<(boxScratch+2)
    clc
    adc z:<guardBoxY
    sta z:<guardBoxY
    clc
    rts

; Loads the object's weapon box to $56-$5C and its z to $64. Out: carry set if it has none.
SetupObj_LoadWeaponBox:
    lda a:SetupObject::weaponBoxSize,x
    beq @loc_C207C5
    lda a:SetupObject::mapX,x
    sta z:<boxScratch
    lda a:SetupObject::z,x
    lsr a
    .a16
    eor #$FFFF
    inc a
    clc
    adc a:SetupObject::mapY,x
    sta z:<(boxScratch+2)
    lda a:SetupObject::z,x
    sta z:<weaponBoxZ
    txy
    sep #$20
    .a8
    .i16
    ldx #$0000
@loc_C2079C:
    lda a:SetupObject::weaponBoxOffset,y
    sta z:<weaponBoxX,x
    bpl @loc_C207A9
    lda #$FF
    sta z:<(weaponBoxX+1),x
    bra @loc_C207AB
@loc_C207A9:
    stz z:<(weaponBoxX+1),x
@loc_C207AB:
    inx
    inx
    iny
    cpx #$0008
    bne @loc_C2079C
    rep #$20
    .a16
    lda z:<boxScratch
    clc
    adc z:<weaponBoxX
    sta z:<weaponBoxX
    lda z:<(boxScratch+2)
    clc
    adc z:<weaponBoxY
    sta z:<weaponBoxY
    clc
    rts
@loc_C207C5:
    sec
    rts

; Loads character Y's hurt and guard boxes (as SetupObj_LoadHurtBoxes, height * 2 to $62). Out:
; carry set if the character is not alive (slotState != 1) or already struck the object.
SetupObj_LoadCharacterHurtBoxes:
    tya
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:Actor::slotState,y
    and #$00FF
    cmp #$0001
    bne @loc_C20853
    sep #$20
    .a8
    ldx z:<hitCharacter
    lda f:SetupObj_BitMasks,x
    ldx z:<setupCurObject
    and a:Actor::struckMask,x
    rep #$20
    .a16
    bne @loc_C20853
    lda a:Actor::xPos,y
    sta z:<boxScratch
    lda a:Actor::yPos,y
    sta z:<(boxScratch+2)
    lda a:Actor::height,y
    asl a
    sta z:<hurtBoxZ
    phy
    sep #$20
    .a8
    .i16
    ldx #$0000
@loc_C20801:
    lda a:Actor::hurtBoxOffset,y
    sta z:<hurtBoxX,x
    bpl @loc_C2080E
    lda #$FF
    sta z:<(hurtBoxX+1),x
    bra @loc_C20810
@loc_C2080E:
    stz z:<(hurtBoxX+1),x
@loc_C20810:
    inx
    inx
    iny
    cpx #$0008
    bne @loc_C20801
    ply
    ldx #$0000
@loc_C2081C:
    lda a:Actor::guardBoxOffset,y
    sta z:<guardBoxX,x
    bpl @loc_C20829
    lda #$FF
    sta z:<(guardBoxX+1),x
    bra @loc_C2082B
@loc_C20829:
    stz z:<(guardBoxX+1),x
@loc_C2082B:
    inx
    inx
    iny
    cpx #$0008
    bne @loc_C2081C
    rep #$20
    .a16
    lda z:<boxScratch
    clc
    adc z:<hurtBoxX
    sta z:<hurtBoxX
    lda z:<(boxScratch+2)
    clc
    adc z:<hurtBoxY
    sta z:<hurtBoxY
    lda z:<boxScratch
    clc
    adc z:<guardBoxX
    sta z:<guardBoxX
    lda z:<(boxScratch+2)
    clc
    adc z:<guardBoxY
    sta z:<guardBoxY
    clc
    rts
@loc_C20853:
    sec
    rts

; Loads character Y's weapon box to $56-$5C (height * 2 to $64). Out: carry set if the character
; is not alive, is already marked as struck by this object, or has no weapon box.
SetupObj_LoadCharacterWeaponBox:
    tya
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:Actor::slotState,y
    and #$00FF
    cmp #$0001
    bne @loc_C208BA
    sep #$20
    .a8
    ldx z:<setupCurIndex
    lda f:SetupObj_BitMasks,x
    and a:Actor::struckMask,y
    rep #$20
    .a16
    bne @loc_C208BA
    lda a:Actor::weaponBoxSize,y
    beq @loc_C208BA
    lda a:Actor::xPos,y
    sta z:<boxScratch
    lda a:Actor::yPos,y
    sta z:<(boxScratch+2)
    lda a:Actor::height,y
    asl a
    sta z:<weaponBoxZ
    sep #$20
    .a8
    .i16
    ldx #$0000
@loc_C20891:
    lda a:Actor::weaponBoxOffset,y
    sta z:<weaponBoxX,x
    bpl @loc_C2089E
    lda #$FF
    sta z:<(weaponBoxX+1),x
    bra @loc_C208A0
@loc_C2089E:
    stz z:<(weaponBoxX+1),x
@loc_C208A0:
    inx
    inx
    iny
    cpx #$0008
    bne @loc_C20891
    rep #$20
    .a16
    lda z:<boxScratch
    clc
    adc z:<weaponBoxX
    sta z:<weaponBoxX
    lda z:<(boxScratch+2)
    clc
    adc z:<weaponBoxY
    sta z:<weaponBoxY
    clc
    rts
@loc_C208BA:
    sec
    rts

; Out: A = (distance to actor A) / 16 - 1, clamped 0-4; z:$99 = the distance.
SetupObj_GetTargetDistanceClass:
    jsr SetupObj_GetTargetDistance
    sta z:<(setupScratch+4)
    lsr a
    lsr a
    lsr a
    lsr a
    sec
    .a16
    sbc #$0001
    bmi @loc_C208D1
    cmp #$0004
    bcs @loc_C208D5
    rts
@loc_C208D1:
    lda #$0000
    rts
@loc_C208D5:
    lda #$0004
    rts

; Out: A = (distance to actor A) / 16; z:$99 = the distance.
SetupObj_GetTargetDistance16:
    jsr SetupObj_GetTargetDistance
    sta z:<(setupScratch+4)
    lsr a
    lsr a
    lsr a
    lsr a
    rts

; Out: A = |dx| + |dy| from the current object to actor slot A (low byte).
SetupObj_GetTargetDistance:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    jsr SetupObj_GetDistanceTo
    rts

; Out: A = |dx| + |dy| from the current object to actor X; z:$95 = |dx|, z:$97 = |dy|.
SetupObj_GetDistanceTo:
    lda a:Actor::xPos,x
    sta z:<setupScratch
    lda a:Actor::yPos,x
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sec
    sbc z:<setupScratch
    bpl @loc_C20909
    .a16
    eor #$FFFF
    inc a
@loc_C20909:
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sec
    sbc z:<(setupScratch+2)
    bpl @loc_C20917
    eor #$FFFF
    inc a
@loc_C20917:
    sta z:<(setupScratch+2)
    clc
    adc z:<setupScratch
    rts

; Out: A = the 4-way direction from the current object to actor slot A (C2:2E2A).
SetupObj_GetDirection4ToTarget:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::xPos,x
    sta z:<mathOperandA
    lda a:Actor::yPos,x
    sta z:<mathOperandB
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sta z:<mathResult
    lda a:SetupObject::mapY,x
    sta z:<mathRemainder
    jsr Math_Direction4
    rts

; Out: A = the 8-way direction from the current object to actor slot A (C2:2E50).
SetupObj_GetDirection8ToTarget:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::xPos,x
    sta z:<mathOperandA
    lda a:Actor::yPos,x
    sta z:<mathOperandB
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sta z:<mathResult
    lda a:SetupObject::mapY,x
    sta z:<mathRemainder
    jsr Math_Direction8
    rts

; Out: A = the 256-step angle from the current object to actor slot A (C2:2E77).
SetupObj_GetAngleToTarget:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::xPos,x
    sta z:<mathOperandA
    lda a:Actor::yPos,x
    sta z:<mathOperandB
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sta z:<mathResult
    lda a:SetupObject::mapY,x
    sta z:<mathRemainder
    jsr Math_Angle256
    rts

; Unreferenced. A = hpMax / hp of actor slot A (Math_Divide16), halved and capped at 4: 0 above half hp,
; 1 at half or less, 2 at a quarter, ... 4 at an eighth; 0 if dead (status bit 15). In: A = slot (low byte).
SetupObj_GetSlotDamageLevelHalved:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::status,x
    bpl @loc_C2099B
    lda z:<setupZero
    rts
@loc_C2099B:
    lda a:Actor::hp,x
    sta z:<mathOperandB
    lda a:Actor::hpMax,x
    sta z:<mathOperandA
    jsr Math_Divide16
    lda z:<mathResult
    lsr a
    cmp #$0004
    bcc @loc_C209B3
    lda #$0004
@loc_C209B3:
    rts

; Out: A = hpMax / hp of the current object (Math_Divide16 with mathOperandA = hpMax, mathOperandB = hp),
; capped at 4: 1 = more than half hp left, 2 = at most 1/2, 3 = at most 1/3, 4 = at most 1/4; 0 if dead (status bit 15).
; Bigger = more damaged. hp = 0 on a live object would leave mathResult unchanged (divide by zero).
SetupObj_GetDamageLevel:
    ldx z:<setupCurObject
    lda a:Actor::status,x
    bpl @loc_C209BE
    lda z:<setupZero
    rts
@loc_C209BE:
    lda a:Actor::hp,x
    sta z:<mathOperandB
    lda a:Actor::hpMax,x
    sta z:<mathOperandA
    jsr Math_Divide16
    lda z:<mathResult
    .a16
    cmp #$0004
    bcc @loc_C209D5
    lda #$0004
@loc_C209D5:
    rts

; Unreferenced. Classifies the status word of actor slot A masked with Y: bit 15 -> 0, bit 9 -> 1,
; bits 0-6 -> 2, bits 7-8 -> 3, bits 10-12 -> 4, bits 13-14 -> 5 (first match), $FFFF if none or status = 0.
; In: A = slot (low byte), Y = mask (kept in ram_7E0295).
SetupObj_ClassifySlotStatus:
    sty z:<setupScratch
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::status,x
    beq @loc_C20A21
    and z:<setupScratch
    sta z:<setupScratch
    bit #$8000
    beq @loc_C209F4
    lda #$0000
    rts
@loc_C209F4:
    bit #$0200
    beq @loc_C209FD
    lda #$0001
    rts
@loc_C209FD:
    bit #$007F
    beq @loc_C20A06
    lda #$0002
    rts
@loc_C20A06:
    bit #$0180
    beq @loc_C20A0F
    lda #$0003
    rts
@loc_C20A0F:
    bit #$1C00
    beq @loc_C20A18
    lda #$0004
    rts
@loc_C20A18:
    bit #$6000
    beq @loc_C20A21
    lda #$0005
    rts
@loc_C20A21:
    lda #$FFFF
    rts

; Unreferenced. A = 0 if actor slot A has a non-zero attackLevel, else $FFFF. In: A = slot (low byte).
SetupObj_TestSlotAttackLevel:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::attackLevel,x
    and #$00FF
    beq @loc_C20A3B
    lda #$0000
    rts
@loc_C20A3B:
    lda #$FFFF
    rts

; Unreferenced: returns A = $FFFF (one of two identical stubs, C2:0A43). Left automatic: nothing to name.
sub_C20A3F:
    .a16
    lda #$FFFF
    rts

; Unreferenced: returns A = $FFFF (copy of C2:0A3F). Left automatic.
sub_C20A43:
    .a16
    lda #$FFFF
    rts

; Steps the object by xSpeed then ySpeed; a step that hits the map or a character is undone,
; and unless A bit 0 is set the object is nudged along the other axis to slide round corners.
; In: X = object, A = flags (bit 0 = no slide).
SetupObj_StepWithSlide:
    sta z:<setupNoNudge
    lda a:SetupObject::mapX,x
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C20A5D
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C20A71
@loc_C20A5D:
    lda a:SetupObject::mapX,x
    sec
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    lda z:<setupNoNudge
    .a16
    bit #$0001
    bne @loc_C20A71
    jsr SetupObj_NudgeVertical
@loc_C20A71:
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C20A85
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C20A99
@loc_C20A85:
    lda a:SetupObject::mapY,x
    sec
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    lda z:<setupNoNudge
    bit #$0001
    bne @loc_C20A99
    jsr SetupObj_NudgeHorizontal
@loc_C20A99:
    rts

; Unreferenced. Steps the object by the 8.8 speeds (xSpeedSub/xSpeed, then ySpeedSub/ySpeed); a step that hits
; the map or a character is undone. Unlike SetupObj_StepWithSlide there is no slide: A is stored to ram_7E02C3
; but not read. In: X = object.
SetupObj_StepSubpixel:
    sta z:<setupNoNudge
    lda a:SetupObject::mapXSub,x
    clc
    adc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C20AB9
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C20ACC
@loc_C20AB9:
    lda a:SetupObject::mapXSub,x
    sec
    sbc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
@loc_C20ACC:
    lda a:SetupObject::mapYSub,x
    clc
    adc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C20AE9
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C20AFC
@loc_C20AE9:
    lda a:SetupObject::mapYSub,x
    sec
    sbc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
@loc_C20AFC:
    rts

; State routine: when effectState is 0 and groundTile (+$4C) is 0, advances state and starts the
; death (SetupObj_StartDeath). Out: carry clear (keep the record).
SetupObj_CheckDefeated:
    ldx z:<setupCurObject
    lda a:Actor::effectState,x
    .a16
    and #$00FF
    bne @loc_C20B12
    lda a:Actor::groundTile,x
    bne @loc_C20B12
    inc a:SetupObject::state,x
    jsr SetupObj_StartDeath
@loc_C20B12:
    clc
    rts

; Starts the death: effectState = $20, stateTimer = 0, palette rows of paletteRows set to $49,
; unpack entry $27 to RAM, Setup_RunAnimCommand with $8B00. In: X = object.
SetupObj_StartDeath:
    sep #$20
    .a8
    lda #$20
    sta a:Actor::effectState,x
    rep #$20
    .a16
    stz a:SetupObject::stateTimer,x
    .i16
    ldy #$0000
@loc_C20B23:
    lda a:SetupObject::paletteRows,x
    and #$00FF
    beq @loc_C20B3D
    phx
    phy
    tax
    lda #$0049
    jsr Setup_SetPaletteRow
    ply
    plx
    inx
    iny
    cpy #$0004
    bcc @loc_C20B23
@loc_C20B3D:
    lda #$0027
    jsr Setup_UnpackEntryToRam
    lda #$8B00
    jsr Setup_RunAnimCommand
    jsr SetupObj_DoNothing
    ldx z:<setupCurObject
    rts

; Empty routine (RTS), used as a do-nothing entry in state tables.
SetupObj_DoNothing:
    rts

; State routine: cycles the palette rows for $80 frames (C2:3A9A at frame 8); then, unless a
; controller is busy (bit 7) or dialogueRequests bit 5, triggers defeatEvent and returns carry
; set (free the record).
SetupObj_DeathFade:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0080
    bcs @loc_C20B67
    cmp #$0008
    bne @loc_C20B62
    jsr SetupObj_StartDeathEffects
@loc_C20B62:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@loc_C20B67:
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    bit #$0080
    bne @loc_C20B89
    lda a:dialogueRequests
    bit #$0020
    bne @loc_C20B89
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    beq @loc_C20B87
    jsr SetupObj_TriggerEvent
@loc_C20B87:
    sec
    rts
@loc_C20B89:
    clc
    rts

; State routine: at frame $18 triggers event $07F8 and kills the monster (Stub_Combat_KillMonster); every 4th
; frame below $34 spawns an explosion; then advances state and runs Setup_RunAnimCommand with $8A00.
SetupObj_DeathExplosions:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bne @loc_C20BA6
    lda #$07F8
    jsr SetupObj_TriggerEvent
    ldx z:<setupCurObject
    jsl Stub_Combat_KillMonster
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
@loc_C20BA6:
    cmp #$0034
    bcs @loc_C20BB8
    and #$0003
    bne @loc_C20BB3
    jsr SetupObj_SpawnAtRandomWithPalette
@loc_C20BB3:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@loc_C20BB8:
    stz a:SetupObject::shadowSize,x
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    lda #$8A00
    jsr Setup_RunAnimCommand
    clc
    rts

; Calls the routine at A (JMP (setupCallVector)); it returns to our caller.
SetupObj_CallVector:
    sta z:<setupCallVector
    jmp (setupCallVector)

; SetupObj_DeathFade that also calls deathRoutine (if set) at frame 8.
SetupObj_DeathFadeWithCall:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0080
    bcs @loc_C20BED
    cmp #$0008
    bne @loc_C20BE8
    lda a:SetupObject::deathRoutine,x
    beq @loc_C20BE5
    jsr SetupObj_CallVector
@loc_C20BE5:
    jsr SetupObj_StartDeathEffects
@loc_C20BE8:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@loc_C20BED:
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    bit #$0080
    bne @loc_C20C0F
    lda a:dialogueRequests
    bit #$0020
    bne @loc_C20C0F
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    beq @loc_C20C0D
    jsr SetupObj_TriggerEvent
@loc_C20C0D:
    sec
    rts
@loc_C20C0F:
    clc
    rts

; Marks the controller busy and triggers event A (Stub_Event_TriggerFarResetDP).
SetupObj_TriggerEvent:
    pha
    jsr SetupObj_MarkControllerBusy
    pla
    jsl Stub_Event_TriggerFarResetDP
    rts

; Sets bit 7 of the first non-zero controllerCharMask byte. Returns with 16-bit A/X/Y.
SetupObj_MarkControllerBusy:
    sep #$30
    .a8
    .i8
    ldx #$00
@loc_C20C1F:
    lda a:controllerCharMask,x
    beq @loc_C20C2B
    ora #$80
    sta a:controllerCharMask,x
    bra @loc_C20C30
@loc_C20C2B:
    inx
    cpx #$03
    bcc @loc_C20C1F
@loc_C20C30:
    rep #$30
    .a16
    .i16
    rts

; Sets palette row $0F to $48, then falls into SetupObj_SpawnAtRandomOffset.
SetupObj_SpawnAtRandomWithPalette:
    .a16
    lda #$0048
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow

; Spawns object $3197 (an explosion, object_2) at a random offset (-32..+31, -64..-1) from the
; current object, with the object's camera bits and flags $A920.
SetupObj_SpawnAtRandomOffset:
    .a16
    lda #$0040
    jsr SetupRng_Range
    sta z:<(setupScratch+4)
    lda #$0040
    jsr SetupRng_Range
    sta z:<(setupScratch+6)
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+2)
    lda a:SetupObject::flags,x
    and #SETUPOBJ_CAMERA_MASK
    ora #$A920
    tay
    .i16
    ldx #.loword(SetupExplosion_Update)
    jsr SetupObj_Allocate
    bcs @loc_C20C86
    lda z:<(setupScratch+4)
    sec
    sbc #$0020
    eor #$FFFF
    inc a
    clc
    adc z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+6)
    sec
    sbc #$0040
    clc
    adc z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
@loc_C20C86:
    ldx z:<setupCurObject
    rts

; Rotates each palette row of paletteRows by one colour (bgPaletteShadow, colours 2-15).
SetupObj_CyclePaletteRows:
    ldx z:<setupCurObject
@loc_C20C8B:
    lda a:SetupObject::paletteRows,x
    .a16
    and #$00FF
    beq @loc_C20CDD
    phx
    xba
    lsr a
    lsr a
    lsr a
    sta z:<setupTemp
    clc
    adc #$001E
    adc #$0600
    sta z:<setupCallVector
    lda z:<setupTemp
    clc
    adc #$0004
    adc #$0600
    sta z:<setupPalettePtr
    lda (<setupCallVector)
    sta z:<setupScratch
    lda z:<setupTemp
    clc
    adc #$001C
    tax
    lda z:<setupTemp
    clc
    adc #$001E
    tay
    lda z:<setupTemp
    clc
    adc #$0004
    sta z:<setupTemp
@loc_C20CC8:
    lda a:bgPaletteShadow,x
    sta a:bgPaletteShadow,y
    txy
    dex
    dex
    cpy z:<setupTemp
    bne @loc_C20CC8
    lda z:<setupScratch
    sta (<setupPalettePtr)
    plx
    inx
    bra @loc_C20C8B
@loc_C20CDD:
    ldx z:<setupCurObject
    rts

; Sets the frame bank (framePtr+2) to $C7. In: X = object.
SetupObj_SelectFrameBankC7:
    sep #$20
    .a8
    lda #$C7
    sta a:SetupObject::framePtr+2,x
    rep #$20
    .a16
    rts

; Clears the object records 7E:E600-F7FF, 7E:0800-0A1F and 7E:0E60-105F by fixed-source WRAM
; DMA of Setup_ZeroByte.
SetupObj_ClearAll:
    .a16
    lda #$E600
    sta f:WMADDL
    lda #.loword(Setup_ZeroByte)
    sta f:A1TL7
    lda #$1200
    sta f:DASL7
    sep #$20
    .a8
    lda #$00
    sta f:WMADDH
    lda #$08
    sta f:DMAP7
    lda #$80
    sta f:BBAD7
    lda #^Setup_ZeroByte
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    lda #$0800
    sta f:WMADDL
    lda #$0220
    sta f:DASL7
    sep #$20
    .a8
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    lda #$0E60
    sta f:WMADDL
    lda #$0200
    sta f:DASL7
    sep #$20
    .a8
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    rts

Setup_ZeroByte:
    .byte $00

; Allocates an object record. In: X = updateHandler, Y = flags (SETUPOBJ_UPPER_SLOT searches
; records 3-8 only). Out: carry clear, X = record, the record's state cleared; carry set if
; all records are busy. Note: the original clears 7E:0018/001A (no ,x), not paletteRows.
SetupObj_Allocate:
    stx z:<(setupWorkArea+42)
    sty z:<(setupWorkArea+44)
    sep #$20
    .a8
    .i16
    ldx #$0000
    lda z:<(setupWorkArea+45)
    bit #$20
    beq @findFree
    ldx #$0003
@findFree:
    lda a:setupObjectBusy,x
    beq @found
    inx
    cpx #$0009
    bne @findFree
    rep #$20
    .a16
    sec
    rts
@found:
    .a8
    lda #$01
    sta a:setupObjectBusy,x
    rep #$20
    .a16
    txa
    pha
    xba
    asl a
    clc
    adc #$E600
    tax
    lda z:<(setupWorkArea+44)
    sta a:SetupObject::flags,x
    lda z:<(setupWorkArea+42)
    stz a:Actor::pendingHits,x
    sta a:SetupObject::updateHandler,x
    stz a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::frameCounter,x
    stz a:SetupObject::actionHandler,x
    stz a:SetupObject::drawFlags,x
    stz a:SetupObject::centerYOffset,x
    stz a:SetupObject::paletteBase,x
    stz a:SetupObject::pieceXOffset,x
    stz a:ram_7E0018
    stz a:ram_7E001A
    pla
    clc
    rts

; Runs one frame of every busy object: loads the cell table on phase 0, skips objects not in this
; frame's phase (SETUPOBJ_EVERY_FRAME overrides), and objects with a state during events or
; dialogue; then character offsets, combat, and the handler (SetupObj_CallHandler). Carry set
; from the handler frees the record, else SetupObj_PostUpdate.
SetupObj_UpdateAll:
    stz a:tileStreamList+617
    sep #$20
    .a8
    lda a:fieldFramePhase
    sta a:setupFramePhase
    bne @loc_C20DC2
    jsr SetupObj_LoadCellTable
@loc_C20DC2:
    stz z:<cellUploadCount
    .i16
    ldx #$0000
@nextObject:
    lda a:setupObjectBusy,x
    beq @skip
    phx
    rep #$20
    .a16
    txa
    sta z:<setupCurIndex
    xba
    asl a
    clc
    adc #$E600
    tax
    stx z:<setupCurObject
    lda z:<setupCurIndex
    xba
    lsr a
    clc
    adc #$F800
    sta z:<setupCurPieces
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_EVERY_FRAME
    bne @loc_C20DF8
    lda a:SetupObject::flags+1,x
    eor a:setupFramePhase
    and #$0003
    bne @next
@loc_C20DF8:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_UPPER_SLOT
    bne @callHandler
    lda a:SetupObject::state,x
    beq @loc_C20E16
    lda f:eventFlags+255
    bit #$0001
    bne @next
    lda a:dialogueRequests
    bit #$0040
    bne @next
@loc_C20E16:
    jsr SetupObj_MeasureCharacterOffsets
    jsr SetupObj_UpdateCombat
    ldx z:<setupCurObject
@callHandler:
    jsr SetupObj_CallHandler
@handlerReturned:
    ldx z:<setupCurObject               ; JMP ($0276) handlers return here by RTS: carry set = free the record
    bcc @keepRecord
    stz a:Actor::slotState,x
    stz a:SetupObject::selfDraw,x
    plx
    sep #$20
    .a8
    stz a:setupObjectBusy,x
    bra @skip
@keepRecord:
    jsr SetupObj_PostUpdate
@next:
    plx
    sep #$20
@skip:
    inx
    cpx #$0009
    bne @nextObject
    rep #$20
    .a16
    rts

; After the handler: a SETUPOBJ_BG_FRAME object sets the BG origin to its position; an
; SETUPOBJ_ANIMATED object steps its sprite script. In: X = object.
SetupObj_PostUpdate:
    lda a:SetupObject::flags,x
    .a16
    bit #SETUPOBJ_BG_FRAME
    beq @loc_C20E5E
    lda a:SetupObject::mapX,x
    sta a:setupBgOriginX
    lda a:SetupObject::z,x
    lsr a
    eor z:<setupAllOnes
    inc a
    clc
    adc a:SetupObject::mapY,x
    sta a:setupBgOriginY
@loc_C20E5E:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_ANIMATED
    beq @loc_C20E69
    jsr SetupObj_UpdateAnimation
@loc_C20E69:
    rts

; Copies 77 bytes of the cell table from C1:(setupCellTableSource) to cellSlotTiles and resets
; the low/high cell cursors (0, $30). 8-bit A on entry.
SetupObj_LoadCellTable:
    .a8
    lda #$C1
    sta z:<(setupWorkPtr+2)
    lda #$00
    sta f:WMADDH
    rep #$20
    .a16
    lda #$0F55
    sta f:WMADDL
    lda z:<setupCellTableSource
    sta z:<setupWorkPtr
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C20E85:
    lda [<setupWorkPtr],y
    sta f:WMDATA
    iny
    cpy #$4D
    bne @loc_C20E85
    stz a:cellLowNext
    lda #$30
    sta a:cellHighNext
    rep #$10
    .i16
    rts

; Stores, for each character 0-2, |dx| and |dy| (max $80) from the object in charOffsets; byte
; +2 of each triple has bit 7 if the character is right of it, bit 6 if below.
SetupObj_MeasureCharacterOffsets:
    stz a:SetupObject::charOffsets+2,x
    stz a:SetupObject::charOffsets+5,x
    lda a:SetupObject::mapX,x
    sta z:<(setupWorkArea+10)
    lda a:SetupObject::mapY,x
    sta z:<(setupWorkArea+18)
    .i16
    ldy #$0000
@loc_C20EAE:
    lda z:<(setupWorkArea+10)
    sec
    sbc a:.loword(actors+Actor::xPos),y
    bmi @loc_C20EC7
    .a16
    cmp #$0080
    bcc @loc_C20EBE
    lda #$0080
@loc_C20EBE:
    sep #$20
    .a8
    sta a:SetupObject::charOffsets,x
    rep #$20
    .a16
    bra @loc_C20EDF
@loc_C20EC7:
    eor #$FFFF
    inc a
    cmp #$0080
    bcc @loc_C20ED3
    lda #$0080
@loc_C20ED3:
    sep #$20
    .a8
    sta a:SetupObject::charOffsets,x
    lda #$80
    sta a:SetupObject::charOffsets+2,x
    rep #$20
    .a16
@loc_C20EDF:
    lda z:<(setupWorkArea+18)
    sec
    sbc a:.loword(actors+Actor::yPos),y
    bmi @loc_C20EF8
    cmp #$0080
    bcc @loc_C20EEF
    lda #$0080
@loc_C20EEF:
    sep #$20
    .a8
    sta a:SetupObject::charOffsets+1,x
    rep #$20
    .a16
    bra @loc_C20F13
@loc_C20EF8:
    eor #$FFFF
    inc a
    cmp #$0080
    bcc @loc_C20F04
    lda #$0080
@loc_C20F04:
    sep #$20
    .a8
    sta a:SetupObject::charOffsets+1,x
    lda #$40
    ora a:SetupObject::charOffsets+2,x
    sta a:SetupObject::charOffsets+2,x
    rep #$20
    .a16
@loc_C20F13:
    txa
    clc
    adc #$0003
    tax
    tya
    clc
    adc #$0200
    tay
    cmp #$0600
    bcc @loc_C20EAE
    ldx z:<setupCurObject
    rts

; Records strikes both ways, then runs the combat update (C0:002D): result 1 shows the damage
; number (Actor_ShowNumberFar), 2 starts a hit reaction.
SetupObj_UpdateCombat:
    ldx z:<setupCurObject
    jsr SetupObj_RecordStrikeOnCharacter
    jsr SetupObj_RecordCharacterStrike
    jsl Stub_Combat_UpdateActor
    sta z:<(setupWorkArea+26)
    .a16
    and #$00FF
    beq @loc_C20F58
    cmp #$0001
    beq @loc_C20F48
    cmp #$0002
    bne @loc_C20F58
    jsr SetupObj_StartHitReaction
    rts
@loc_C20F48:
    stx z:<(setupWorkArea+10)
    sty z:<(setupWorkArea+18)
    lda z:<setupCurObject
    and #$1FFF
    tax
    lda z:<(setupWorkArea+10)
    jsl Actor_ShowNumberFar
@loc_C20F58:
    rts

; For a hit of kind 8 or 9 (high byte of z:$56): sets hitReaction bit 0 plus bits 5-7 from
; bits 4-6, and colorCycle = $C0.
SetupObj_StartHitReaction:
    lda z:<(setupWorkArea+26)
    xba
    .a16
    and #$00FF
    cmp #$0008
    beq @loc_C20F69
    cmp #$0009
    bne @loc_C20F82
@loc_C20F69:
    sep #$20
    .a8
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    and #$70
    asl a
    ora #$01
    ora a:SetupObject::hitReaction,x
    sta a:SetupObject::hitReaction,x
    lda #$C0
    sta a:Actor::colorCycle,x
    rep #$20
    .a16
@loc_C20F82:
    rts

; Calls the object's updateHandler through JMP (setupWorkPtr) after counting stateTimer and
; frameCounter. The handler returns by RTS to SetupObj_UpdateAll with carry set to free the
; record. In: X = object, 16-bit A/X/Y.
SetupObj_CallHandler:
    inc a:SetupObject::stateTimer,x
    inc a:SetupObject::frameCounter,x
    lda a:SetupObject::updateHandler,x
    sta z:<setupWorkPtr
    jmp (setupWorkPtr)

; Draws one object. In: X = record offset from 7E:E000. Sets the current object, scrolls the BG
; for a SETUPOBJ_BG_FRAME object, skips non-LOW_CELLS objects while mapEntityMode bit 6, runs
; the colour commands and the action handler, handles flicker (SETUPOBJ_DRAW_FLICKER: every
; other frame hidden), then emits the sprite pieces at oamIndex and sets setupDrawnFlag.
SetupObj_Draw:
    txa
    sta z:<setupCurIndex
    clc
    .a16
    adc #$E000
    sta z:<setupCurObject
    tax
    sec
    sbc #$E600
    lsr a
    lsr a
    clc
    adc #$F800
    sta z:<setupCurPieces
    lda a:SetupObject::flags,x
    sta z:<setupCurFlags
    bit #SETUPOBJ_BG_FRAME
    beq @loc_C20FB4
    jsr SetupObj_ScrollBgToObject
@loc_C20FB4:
    ldx z:<setupCurObject
    lda a:mapEntityMode
    bit #SETUPOBJ_HFLIP
    beq @loc_C20FC7
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_LOW_CELLS
    bne @loc_C20FC7
    rts
@loc_C20FC7:
    jsr SetupObj_RunColorCommands
    jsr SetupObj_RunActionHandler
    ldx z:<setupCurObject
    lda a:SetupObject::drawFlags,x
    bit #SETUPOBJ_DRAW_FLICKER
    beq @loc_C20FEF
    bit #SETUPOBJ_DRAW_HIDDEN
    beq @loc_C20FE6
    lda #SETUPOBJ_DRAW_HIDDEN
    eor a:SetupObject::drawFlags,x
    sta a:SetupObject::drawFlags,x
    rts
@loc_C20FE6:
    lda #SETUPOBJ_DRAW_HIDDEN
    ora a:SetupObject::drawFlags,x
    sta a:SetupObject::drawFlags,x
@loc_C20FEF:
    lda a:oamIndex
    lsr a
    lsr a
    sta z:<setupOamSlot
    lda a:oamHighBit
    sta z:<ram_7E0281
    lda #$0080
    sta z:<ram_7E0283
    jsr SetupObj_DrawPieces
    lda z:<setupOamSlot
    asl a
    asl a
    sta a:oamIndex
    lda z:<setupOamSlot
    and #$0003
    tax
    lda z:<setupOamSlot
    lsr a
    lsr a
    tay
    sep #$20
    .a8
    lda f:Math_SineQuarterBytes+333,x
    sta a:oamHighBit
    tya
    sta a:oamHighIndex
    rep #$20
    .a16
    lda #$0001
    sta a:setupDrawnFlag
    rts
