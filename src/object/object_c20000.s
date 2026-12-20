; object/object_c20000.s
; C2:0000-C2:102B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Setup_RunMapObjectsFar, Setup_UpdateObjectsFar, Setup_DrawObjectFar, Setup_UploadVramFar
.export Setup_DrawAllFar, Setup_InitGameFar, Setup_RunPhase2Far, Setup_UpdateContactsFar
.export Setup_FlagNumberObjectsFar, SetupObj_TakeHitReaction, SetupObj_TakeEntityOffsetHigh
.export SetupObj_FindStruckCharacter, SetupObj_BitMasks, SetupObj_GetTargetDistanceClass
.export SetupObj_GetTargetDistance16, SetupObj_GetTargetDistance, SetupObj_GetDistanceTo
.export SetupObj_GetDirection4ToTarget, SetupObj_GetDirection8ToTarget, SetupObj_GetAngleToTarget
.export SetupObj_GetDamageLevel, SetupObj_StepWithSlide, SetupObj_CheckDefeated, SetupObj_StartDeath
.export SetupObj_DoNothing, SetupObj_DeathFade, SetupObj_DeathExplosions, SetupObj_DeathFadeWithCall
.export SetupObj_TriggerEvent, SetupObj_SpawnAtRandomWithPalette, SetupObj_SpawnAtRandomOffset
.export SetupObj_CyclePaletteRows, SetupObj_SelectFrameBankC7, SetupObj_ClearAll, Setup_ZeroByte
.export SetupObj_Allocate

; Far entry (JSL): Setup_RunMapObjects. Called from Entity_TrySpawn (with A = the entity's type, which
; Setup_RunMapObjects does not read).
Setup_RunMapObjectsFar:
    jmp Setup_RunMapObjects

; Far entry (JSL): Setup_UpdateObjects. Called from Object_AnimateOne.
Setup_UpdateObjectsFar:
    jmp Setup_UpdateObjects

; Far entry (JSL): Setup_DrawObject. Called from Object_Draw for records from slot 3 on when objectSetupMode
; bit 7 is set, with A = slot - 3.
Setup_DrawObjectFar:
    jmp Setup_DrawObject

; Far entry (JSL): Setup_UploadVram. Called from Sprite_StreamAltObject5 when the record's
; weaponTrailActive (+$61, set by Setup_FlagNumberObjects) is non-zero; it clears it first.
Setup_UploadVramFar:
    jmp Setup_UploadVram

; Far entry (JSL): Setup_DrawAll, the self-drawn objects. Called from Object_DrawAll.
Setup_DrawAllFar:
    jmp Setup_DrawAll

; Far entry (JSL): Setup_InitGame. Called from Title_RunFileSelect. In: A = the seed passed on to
; SetupRng_Seed and Stub_Combat_InitWorkArea.
Setup_InitGameFar:
    jmp Setup_InitGame

; Far entry (JSL): Setup_RunPhase2, the object's second set-up script. Called from Screen_ReloadState.
Setup_RunPhase2Far:
    jmp Setup_RunPhase2

; Far entry (JSL): Setup_UpdateContacts. Called from Party_UpdateObjectContacts.
Setup_UpdateContactsFar:
    jmp Setup_UpdateContacts

; Far entry (JSL): Setup_FlagNumberObjects. Called from RingMenu_Run and RingMenu_SelectSetting.
Setup_FlagNumberObjectsFar:
    jmp Setup_FlagNumberObjects

; Seeds the set-up random generator with A (SetupRng_Seed), sets the constants setupZero = 0 and
; setupAllOnes = $FFFF, then calls Stub_Combat_InitWorkArea with A. D = $0200, DB = $7E inside;
; preserves P, D, DB. RTL.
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

; Map entry: runs the first set-up script (Setup_Scripts); clears the upload requests, setupPendingCaster,
; setupAnimCommandActor, setupPhase2Flag, the Mode 7 matrix and paletteRowIds; then walks entityTable
; (16-byte entries, ended by type byte +13 = 0) and, for each entity of type $57-$7F whose event flag
; nibble (eventFlags[+8] & 15) lies between the high and low nibble of +9, stores the type in
; setupObjectType and runs Setup_StartScripts[type - $54]. setupPaletteBase counts the objects started.
; A is not read. D = $0200, DB = $7E inside; preserves P, D, DB. RTL.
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
; palettes, frees actor slots 7 and 8 when their updateHandler is DialogueAnchor_Update,
; and uploads the tile blocks.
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
    lda a:.loword(actors+7*.sizeof(Actor)+SetupObject::updateHandler)
    cmp #.loword(DialogueAnchor_Update)
    bne @checkSlot8
    stz a:.loword(actors+$E00+Actor::slotState)
@checkSlot8:
    lda a:.loword(actors+8*.sizeof(Actor)+SetupObject::updateHandler)
    cmp #.loword(DialogueAnchor_Update)
    bne @upload
    stz a:.loword(actors+$1000+Actor::slotState)
@upload:
    jsl Vram_UploadTileBlocks
    plb
    pld
    plp
    rtl

; Reloads every palette row listed in paletteRowIds (16 bytes, 0 = unused).
Setup_ReloadPalettes:
    ldx z:<setupZero
@nextRow:
    lda a:paletteRowIds,x
    .a16
    and #$00FF
    beq @skipRow
    phx
    jsr Setup_LoadPaletteRow
    plx
@skipRow:
    inx
    .i16
    cpx #$0010
    bne @nextRow
    rts

; Per frame: SetupObj_UpdateAll, then, once no cells wait for upload, starts the spell of the pending
; caster (Stub_Spell_BeginCast with X = setupPendingCaster; when it returns 0, clears the caster's
; effectState and calls Stub_Spell_CastFar with X = caster & $1FFF) and clears setupPendingCaster.
; D = $0200, DB = $7E inside; preserves P, D, DB. RTL.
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
    beq @done
    lda a:cellUploadCount
    and #$00FF
    bne @done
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
@done:
    plb
    pld
    plp
    rtl

; Draws one object (SetupObj_Draw). In: A = object index (slot - 3, from Object_Draw). D = $0200,
; DB = $7E inside; preserves P, D, DB. RTL.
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

; Runs every object's self-draw routine (SetupObj_DrawSelfDrawn). D = $0200, DB = $7E inside;
; preserves P, D, DB. RTL.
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

; DMA uploads for the set-up objects, DB = $00, X 8-bit: the queued frame cells (cellUploadQueue: per
; cell $40 bytes from 7F:src to the VRAM word address and $40 from src + $200 to address + $100), the BG
; frame (setupBgUploadMode bit 1: Setup_UploadMode7; else Setup_UploadBgMapRows when setupBgScreenX is
; in -$120..$9F), the BG map high bytes ($800 bytes, setupMapUploadSource -> setupMapUploadDest, when
; setupMapUploadPending) and the $800-byte graphics block 7F:6000 -> VRAM $6200 (setupGfxUploadPending,
; held while dialogueRequests bit 6). Then SetupRng_Range. Preserves P, D, DB. RTL.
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
    bne @mode7
    lda a:setupBgScreenX
    clc
    adc #$0120
    bmi @clearMode
    sec
    sbc #$01C0
    bpl @clearMode
    jsr Setup_UploadBgMapRows
    bra @clearMode
@mode7:
    jsr Setup_UploadMode7
@clearMode:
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

; Calls SetupObj_MarkCharacterContacts for each live record (slotState non-zero) of slots 3-5, with
; X = setupCurObject = the record. D = $0200, DB = $7E inside; preserves P, D, DB. RTL.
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
@nextObject:
    tya
    xba
    asl a
    clc
    adc #$E600
    tax
    stx z:<setupCurObject
    lda a:Actor::slotState,x
    and #$00FF
    beq @skipObject
    phy
    jsr SetupObj_MarkCharacterContacts
    ply
@skipObject:
    iny
    cpy #$0003
    bne @nextObject
    plb
    pld
    plp
    rtl

; Sets weaponTrailActive (+$61) to 1 in every record of slots 3-5 whose effectState is $40 and whose
; typeId is a set-up object ($57-$7F); Sprite_StreamAltObject5 takes +$61 as a request to call
; Setup_UploadVramFar. D = $0200, DB = $7E inside; preserves P, D, DB. RTL.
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
@nextRecord:
    tya
    xba
    asl a
    tax
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectState),x
    cmp #$40
    bne @skipRecord
    lda a:.loword(actors+Actor::typeId),x
    cmp #$57
    bcc @skipRecord
    cmp #$80
    bcs @skipRecord
    lda #$01
    sta a:.loword(actors+Actor::weaponTrailActive),x
@skipRecord:
    rep #$30
    .a16
    iny
    cpy #$0006
    bcc @nextRecord
    plb
    pld
    plp
    rtl

; Uploads 16 rows of the BG frame map ($40 bytes each, 7F:BC00 + row * $40) to VRAM $3800 + row * $20,
; or the blank row (Setup_BlankMapRow) for rows whose setupBgScreenY is outside -16..$EF.
; Uses setupBgUploadMode as scratch (row * $20) and adds 8 to setupBgScreenY per row. X/Y 8-bit, A 16-bit, DB = $00.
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
    bra @startDma
@blankRow:
    ldx #$01
    stx a:DMAP7
    ldx #^Setup_BlankMapRow
    stx a:A1B7
    lda #.loword(Setup_BlankMapRow)
    sta a:A1TL7
@startDma:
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

; Writes the Mode 7 matrix and centre (M7A-M7Y) from setupMode7Matrix and DMAs 16 rows of the Mode 7 map,
; low bytes only (VMAIN = 0): row n = 32 bytes from 7F:BC00 + n * $40 to VRAM n * $80. Uses setupBgUploadMode
; as scratch; VMAIN = $80 on exit. X/Y 8-bit, A 16-bit, DB = $00.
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
@nextRow:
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
    bne @nextRow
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
    bmi @taken
    lda a:SetupObject::hitReaction,x
    bit #$01
    beq @notTaken
    and #$FE
    sta a:SetupObject::hitReaction,x
@taken:
    rep #$20
    .a16
    sec
    rts
@notTaken:
    rep #$20
    clc
    rts

; Out: carry set if byte +$35 of the record (Actor: high byte of entityOffset; SetupObject: the byte
; after hitReaction) is non-zero, and the byte is cleared; carry clear otherwise. In: X = record.
; Used as an action end test (SetupObj_TestEntityOffsetHigh) and, ignoring the carry, by
; Tropicallo_TestHit, Brambler_TestHit, WallFaceEye_TestHit and LimeSlime_TestHit before
; SetupObj_TakeHitReaction. Named for the mechanism: no code sets the byte non-zero for a set-up object
; (Setup init clears $34-$35 with a 16-bit stz; the only other writes are 8-bit hitReaction updates and
; 16-bit read-modify-writes that keep it; no action script pokes $34/$35), so what it would signal is open.
SetupObj_TakeEntityOffsetHigh:
    sep #$20
    .a8
    lda a:Actor::entityOffset+1,x
    beq @notSet
    stz a:Actor::entityOffset+1,x
    rep #$20
    .a16
    sec
    rts
@notSet:
    rep #$20
    clc
    rts

; If a character's weapon box hits the current object (SetupObj_FindCharacterStrike), marks the
; object in the character's struckMask and the character in the object's pendingHits; carry set.
SetupObj_RecordCharacterStrike:
    jsr SetupObj_FindCharacterStrike
    bcc @done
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
@done:
    rts

; Out: carry set and z:$24 = the first character (0-2) whose weapon box overlaps the current
; object's hurt box at reach height, unless its guard box takes the blow.
SetupObj_FindCharacterStrike:
    ldx z:<setupCurObject
    jsr SetupObj_LoadHurtBoxes
    bcs @noHit
    stz z:<hitCharacter
@nextCharacter:
    ldy z:<hitCharacter
    jsr SetupObj_LoadCharacterWeaponBox
    bcs @missed
    lda z:<hitCharacter
    jsr SetupObj_CheckHeightReach
    bcs @missed
    jsr SetupObj_TestGuardBox
    bcs @missed
    jsr SetupObj_TestHurtBox
    bcc @missed
    ldx z:<setupCurObject
    rts
@missed:
    inc z:<hitCharacter
    lda z:<hitCharacter
    .a16
    cmp #$0003
    bcc @nextCharacter
@noHit:
    ldx z:<setupCurObject
    clc
    rts

; If the current object's weapon box hits a character (SetupObj_FindStruckCharacter), ORs the object's bit
; (SetupObj_BitMasks[setupCurIndex]) into the character's pendingHits and the character's bit into the
; object's struckMask. Out: carry set = hit; X = setupCurObject either way.
SetupObj_RecordStrikeOnCharacter:
    jsr SetupObj_FindStruckCharacter
    bcc @done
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
@done:
    rts

; Out: carry set and z:$24 = the first character (0-2) whose hurt box the current object's weapon
; box overlaps, unless the character's guard box deflects it.
SetupObj_FindStruckCharacter:
    ldx z:<setupCurObject
    jsr SetupObj_LoadWeaponBox
    bcs @noHit
    stz z:<hitCharacter
@nextCharacter:
    ldy z:<hitCharacter
    jsr SetupObj_LoadCharacterHurtBoxes
    bcs @missed
    lda z:<hitCharacter
    jsr SetupObj_CheckHeightReach
    bcs @missed
    jsr SetupObj_TestCharacterGuardBox
    bcs @missed
    jsr SetupObj_TestHurtBox
    bcc @missed
    ldx z:<setupCurObject
    rts
@missed:
    inc z:<hitCharacter
    lda z:<hitCharacter
    .a16
    cmp #$0003
    bcc @nextCharacter
@noHit:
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
    beq @noOverlap
    lda z:<hurtBoxX
    sec
    sbc z:<weaponBoxX
    bpl @dxAbs
    .a16
    eor #$FFFF
    inc a
@dxAbs:
    sta z:<boxScratch
    lda z:<hurtBoxHalfWidth
    clc
    adc z:<weaponBoxHalfWidth
    cmp z:<boxScratch
    bcc @noOverlap
    lda z:<hurtBoxY
    sec
    sbc z:<weaponBoxY
    bpl @dyAbs
    eor #$FFFF
    inc a
@dyAbs:
    sta z:<boxScratch
    lda z:<hurtBoxHalfHeight
    clc
    adc z:<weaponBoxHalfHeight
    cmp z:<boxScratch
    bcc @noOverlap
    rts
@noOverlap:
    clc
    rts

; Guard box test of the current object against character A (0-2). Out: carry set if the character's
; struckMask already has this object's bit (it struck the object before) or the weapon box touches the guard box
; ($4E-$54); a touch ORs the object's bit into the character's struckMask and plays sound 0 (Setup_PlaySfx),
; so the blow is spent. Y = the character's record on return.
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
    bne @blocked
    lda z:<guardBoxHalfWidth
    ora z:<guardBoxHalfHeight
    beq @notBlocked
    lda z:<guardBoxX
    sec
    sbc z:<weaponBoxX
    bpl @dxAbs
    eor #$FFFF
    inc a
@dxAbs:
    sta z:<boxScratch
    lda z:<guardBoxHalfWidth
    clc
    adc z:<weaponBoxHalfWidth
    cmp z:<boxScratch
    bcc @notBlocked
    lda z:<guardBoxY
    sec
    sbc z:<weaponBoxY
    bpl @dyAbs
    eor #$FFFF
    inc a
@dyAbs:
    sta z:<boxScratch
    lda z:<guardBoxHalfHeight
    clc
    adc z:<weaponBoxHalfHeight
    cmp z:<boxScratch
    bcc @notBlocked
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
@blocked:
    sec
    rts
@notBlocked:
    clc
    rts

; Out: carry set if the weapon box touches the character's guard box ($4E-$54).
SetupObj_TestCharacterGuardBox:
    clc
    lda z:<guardBoxHalfWidth
    ora z:<guardBoxHalfHeight
    beq @done
    lda z:<guardBoxX
    sec
    sbc z:<weaponBoxX
    bpl @dxAbs
    .a16
    eor #$FFFF
    inc a
@dxAbs:
    sta z:<boxScratch
    lda z:<guardBoxHalfWidth
    clc
    adc z:<weaponBoxHalfWidth
    cmp z:<boxScratch
    bcc @done
    lda z:<guardBoxY
    sec
    sbc z:<weaponBoxY
    bpl @dyAbs
    eor #$FFFF
    inc a
@dyAbs:
    sta z:<boxScratch
    lda z:<guardBoxHalfHeight
    clc
    adc z:<weaponBoxHalfHeight
    cmp z:<boxScratch
    bcc @done
    sec
@done:
    rts

; Out: carry set if the heights are out of reach (SetupObj_CompareHeights). When layerFlags bits 0-1 of the
; object and the character ORed together give 3 the result is inverted. In: z:$24 = character; X = setupCurObject.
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
    bne @normalCompare
    rep #$20
    .a16
    jsr SetupObj_CompareHeights
    bcs @inReach
    sec
    rts
@inReach:
    clc
    rts
@normalCompare:
    rep #$20
    jsr SetupObj_CompareHeights
    rts

; Out: carry set if |z:$62 - z:$64| >= $81.
SetupObj_CompareHeights:
    lda z:<hurtBoxZ
    sec
    sbc z:<weaponBoxZ
    bpl @dzAbs
    .a16
    eor #$FFFF
    inc a
@dzAbs:
    cmp #$0081
    rts

; Loads the object's hurt box to $46-$4C and guard box to $4E-$54 (centre = mapX, mapY - z/2,
; signed byte offsets) and its z to $62. Out: carry set if it has neither box. In: X = object.
SetupObj_LoadHurtBoxes:
    lda a:SetupObject::hurtBoxSize,x
    ora a:SetupObject::guardBoxSize,x
    bne @hasBox
    sec
    rts
@hasBox:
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
@hurtLoop:
    lda a:SetupObject::hurtBoxOffset,y
    sta z:<hurtBoxX,x
    bpl @hurtHighZero
    lda #$FF
    sta z:<(hurtBoxX+1),x
    bra @nextHurt
@hurtHighZero:
    stz z:<(hurtBoxX+1),x
@nextHurt:
    inx
    inx
    iny
    cpx #$0008
    bne @hurtLoop
    ldy z:<setupCurObject
    ldx #$0000
@guardLoop:
    lda a:SetupObject::guardBoxOffset,y
    sta z:<guardBoxX,x
    bpl @guardHighZero
    lda #$FF
    sta z:<(guardBoxX+1),x
    bra @nextGuard
@guardHighZero:
    stz z:<(guardBoxX+1),x
@nextGuard:
    inx
    inx
    iny
    cpx #$0008
    bne @guardLoop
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
    beq @noBox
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
@offsetLoop:
    lda a:SetupObject::weaponBoxOffset,y
    sta z:<weaponBoxX,x
    bpl @highZero
    lda #$FF
    sta z:<(weaponBoxX+1),x
    bra @nextOffset
@highZero:
    stz z:<(weaponBoxX+1),x
@nextOffset:
    inx
    inx
    iny
    cpx #$0008
    bne @offsetLoop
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
@noBox:
    sec
    rts

; Loads character Y's (0-2) hurt and guard boxes like SetupObj_LoadHurtBoxes, but centred on xPos, yPos, with
; height * 2 to $62. Out: carry set if the character's slotState is not 1 or the object's struckMask already
; has the character's bit (the object already hit it).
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
    bne @unavailable
    sep #$20
    .a8
    ldx z:<hitCharacter
    lda f:SetupObj_BitMasks,x
    ldx z:<setupCurObject
    and a:Actor::struckMask,x
    rep #$20
    .a16
    bne @unavailable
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
@hurtLoop:
    lda a:Actor::hurtBoxOffset,y
    sta z:<hurtBoxX,x
    bpl @hurtHighZero
    lda #$FF
    sta z:<(hurtBoxX+1),x
    bra @nextHurt
@hurtHighZero:
    stz z:<(hurtBoxX+1),x
@nextHurt:
    inx
    inx
    iny
    cpx #$0008
    bne @hurtLoop
    ply
    ldx #$0000
@guardLoop:
    lda a:Actor::guardBoxOffset,y
    sta z:<guardBoxX,x
    bpl @guardHighZero
    lda #$FF
    sta z:<(guardBoxX+1),x
    bra @nextGuard
@guardHighZero:
    stz z:<(guardBoxX+1),x
@nextGuard:
    inx
    inx
    iny
    cpx #$0008
    bne @guardLoop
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
@unavailable:
    sec
    rts

; Loads character Y's (0-2) weapon box to $56-$5C, centred on xPos, yPos (height * 2 to $64). Out: carry set
; if the character's slotState is not 1, its struckMask already has this object's bit (it already struck the
; object), or it has no weapon box.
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
    bne @unavailable
    sep #$20
    .a8
    ldx z:<setupCurIndex
    lda f:SetupObj_BitMasks,x
    and a:Actor::struckMask,y
    rep #$20
    .a16
    bne @unavailable
    lda a:Actor::weaponBoxSize,y
    beq @unavailable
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
@offsetLoop:
    lda a:Actor::weaponBoxOffset,y
    sta z:<weaponBoxX,x
    bpl @highZero
    lda #$FF
    sta z:<(weaponBoxX+1),x
    bra @nextOffset
@highZero:
    stz z:<(weaponBoxX+1),x
@nextOffset:
    inx
    inx
    iny
    cpx #$0008
    bne @offsetLoop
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
@unavailable:
    sec
    rts

; Out: A = (|dx| + |dy| from the current object to actor slot A) / 16 - 1, clamped 0-4; z:$99 = the
; distance; X = setupCurObject.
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
    bmi @clampLow
    cmp #$0004
    bcs @clampHigh
    rts
@clampLow:
    lda #$0000
    rts
@clampHigh:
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
    bpl @dxAbs
    .a16
    eor #$FFFF
    inc a
@dxAbs:
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sec
    sbc z:<(setupScratch+2)
    bpl @dyAbs
    eor #$FFFF
    inc a
@dyAbs:
    sta z:<(setupScratch+2)
    clc
    adc z:<setupScratch
    rts

; Out: A = the 4-way direction from the current object to actor slot A (Math_Direction4). X = setupCurObject.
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

; Out: A = the 8-way direction from the current object to actor slot A (Math_Direction8). X = setupCurObject.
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

; Out: A = the 256-step angle from the current object to actor slot A (Math_Angle256). X = setupCurObject.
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
    bpl @alive
    lda z:<setupZero
    rts
@alive:
    lda a:Actor::hp,x
    sta z:<mathOperandB
    lda a:Actor::hpMax,x
    sta z:<mathOperandA
    jsr Math_Divide16
    lda z:<mathResult
    lsr a
    cmp #$0004
    bcc @done
    lda #$0004
@done:
    rts

; Out: A = hpMax / hp of the current object (Math_Divide16 with mathOperandA = hpMax, mathOperandB = hp),
; capped at 4: 1 = more than half hp left, 2 = at most 1/2, 3 = at most 1/3, 4 = at most 1/4; 0 if dead (status bit 15).
; Bigger = more damaged. hp = 0 on a live object would leave mathResult unchanged (divide by zero).
SetupObj_GetDamageLevel:
    ldx z:<setupCurObject
    lda a:Actor::status,x
    bpl @alive
    lda z:<setupZero
    rts
@alive:
    lda a:Actor::hp,x
    sta z:<mathOperandB
    lda a:Actor::hpMax,x
    sta z:<mathOperandA
    jsr Math_Divide16
    lda z:<mathResult
    .a16
    cmp #$0004
    bcc @done
    lda #$0004
@done:
    rts

; Unreferenced. Classifies the status word of actor slot A masked with Y: bit 15 -> 0, bit 9 -> 1,
; bits 0-6 -> 2, bits 7-8 -> 3, bits 10-12 -> 4, bits 13-14 -> 5 (first match), $FFFF if none or status = 0.
; In: A = slot (low byte), Y = mask (kept in setupScratch).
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
    beq @none
    and z:<setupScratch
    sta z:<setupScratch
    bit #$8000
    beq @notDead
    lda #$0000
    rts
@notDead:
    bit #$0200
    beq @notBit9
    lda #$0001
    rts
@notBit9:
    bit #$007F
    beq @notBits0To6
    lda #$0002
    rts
@notBits0To6:
    bit #$0180
    beq @notBits7To8
    lda #$0003
    rts
@notBits7To8:
    bit #$1C00
    beq @notBits10To12
    lda #$0004
    rts
@notBits10To12:
    bit #$6000
    beq @none
    lda #$0005
    rts
@none:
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
    beq @zeroLevel
    lda #$0000
    rts
@zeroLevel:
    lda #$FFFF
    rts

; Unreferenced: returns A = $FFFF.
Unused_SetupObj_ReturnMinusOne:
    .a16
    lda #$FFFF
    rts

; Unreferenced: returns A = $FFFF (copy of Unused_SetupObj_ReturnMinusOne).
Unused_SetupObj_ReturnMinusOneB:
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
    bcs @undoX
    jsr SetupObj_TestCharacterCollision
    bcc @moveY
@undoX:
    lda a:SetupObject::mapX,x
    sec
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    lda z:<setupNoNudge
    .a16
    bit #$0001
    bne @moveY
    jsr SetupObj_NudgeVertical
@moveY:
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoY
    jsr SetupObj_TestCharacterCollision
    bcc @done
@undoY:
    lda a:SetupObject::mapY,x
    sec
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    lda z:<setupNoNudge
    bit #$0001
    bne @done
    jsr SetupObj_NudgeHorizontal
@done:
    rts

; Unreferenced. Steps the object by the 8.8 speeds (xSpeedSub/xSpeed, then ySpeedSub/ySpeed); a step that
; hits the map or a character is undone. Unlike SetupObj_StepWithSlide there is no slide: A is stored to
; setupNoNudge but not read. In: X = object.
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
    bcs @undoX
    jsr SetupObj_TestCharacterCollision
    bcc @moveY
@undoX:
    lda a:SetupObject::mapXSub,x
    sec
    sbc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
@moveY:
    lda a:SetupObject::mapYSub,x
    clc
    adc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoY
    jsr SetupObj_TestCharacterCollision
    bcc @done
@undoY:
    lda a:SetupObject::mapYSub,x
    sec
    sbc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
@done:
    rts

; State routine: when effectState is 0 and groundTile (+$4C) is 0, advances state and starts the
; death (SetupObj_StartDeath). Out: carry clear (keep the record).
SetupObj_CheckDefeated:
    ldx z:<setupCurObject
    lda a:Actor::effectState,x
    .a16
    and #$00FF
    bne @done
    lda a:Actor::groundTile,x
    bne @done
    inc a:SetupObject::state,x
    jsr SetupObj_StartDeath
@done:
    clc
    rts

; Starts the death: effectState = $20, stateTimer = 0, each palette row id in paletteRows (up to 4, ending at
; 0) set to $49 (Setup_SetPaletteRow), unpack entry $27 to RAM, Setup_RunAnimCommand with $8B00.
; In: X = object. Out: X = setupCurObject.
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
@nextRow:
    lda a:SetupObject::paletteRows,x
    and #$00FF
    beq @rowsDone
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
    bcc @nextRow
@rowsDone:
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

; State routine: cycles the palette rows (SetupObj_CyclePaletteRows) while stateTimer < $80, starting the
; death effects (SetupObj_StartDeathEffects) at 8; then, unless a controllerCharMask byte has bit 7 or
; dialogueRequests bit 5, triggers defeatEvent (when non-zero) and returns carry set (free the record);
; carry clear otherwise.
SetupObj_DeathFade:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0080
    bcs @fadeOver
    cmp #$0008
    bne @cycle
    jsr SetupObj_StartDeathEffects
@cycle:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@fadeOver:
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    bit #$0080
    bne @wait
    lda a:dialogueRequests
    bit #$0020
    bne @wait
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    beq @noEvent
    jsr SetupObj_TriggerEvent
@noEvent:
    sec
    rts
@wait:
    clc
    rts

; State routine: at stateTimer $18 triggers event $07F8 and kills the monster (Stub_Combat_KillMonster);
; below $34 cycles the palette rows (SetupObj_CyclePaletteRows) and every 4th frame spawns an explosion
; (SetupObj_SpawnAtRandomWithPalette); from $34 clears shadowSize, advances state and runs Setup_RunAnimCommand
; with $8A00. Out: carry clear.
SetupObj_DeathExplosions:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bne @checkExplosions
    lda #$07F8
    jsr SetupObj_TriggerEvent
    ldx z:<setupCurObject
    jsl Stub_Combat_KillMonster
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
@checkExplosions:
    cmp #$0034
    bcs @finished
    and #$0003
    bne @cycle
    jsr SetupObj_SpawnAtRandomWithPalette
@cycle:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@finished:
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
    bcs @fadeOver
    cmp #$0008
    bne @cycle
    lda a:SetupObject::deathRoutine,x
    beq @noDeathRoutine
    jsr SetupObj_CallVector
@noDeathRoutine:
    jsr SetupObj_StartDeathEffects
@cycle:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@fadeOver:
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    bit #$0080
    bne @wait
    lda a:dialogueRequests
    bit #$0020
    bne @wait
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    beq @noEvent
    jsr SetupObj_TriggerEvent
@noEvent:
    sec
    rts
@wait:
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
@nextController:
    lda a:controllerCharMask,x
    beq @emptyMask
    ora #$80
    sta a:controllerCharMask,x
    bra @done
@emptyMask:
    inx
    cpx #$03
    bcc @nextController
@done:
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

; Spawns an explosion (SetupExplosion_Update, object_2) at a random offset from the current object's
; mapX/mapY (x -31..+32, y -64..-1), with the object's camera bits and flags $A920. Out: X = setupCurObject.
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
    bcs @done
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
@done:
    ldx z:<setupCurObject
    rts

; Rotates each palette row of paletteRows by one colour (bgPaletteShadow, colours 2-15).
SetupObj_CyclePaletteRows:
    ldx z:<setupCurObject
@nextRow:
    lda a:SetupObject::paletteRows,x
    .a16
    and #$00FF
    beq @done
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
@shiftColor:
    lda a:bgPaletteShadow,x
    sta a:bgPaletteShadow,y
    txy
    dex
    dex
    cpy z:<setupTemp
    bne @shiftColor
    lda z:<setupScratch
    sta (<setupPalettePtr)
    plx
    inx
    bra @nextRow
@done:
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

; Allocates an object record. In: X = updateHandler, Y = flags (SETUPOBJ_UPPER_SLOT searches records 3-8
; only). Out: carry clear, X = record, A = record number, flags, handler and state fields set or cleared;
; carry set if all records are busy. The clears of setupAllocClearedWord/2 are absolute (no ,x).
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
    stz a:setupAllocClearedWord
    stz a:setupAllocClearedWord2
    pla
    clc
    rts

; Runs one frame of every busy object: loads the cell table on phase 0, skips objects not in this frame's
; phase (SETUPOBJ_EVERY_FRAME overrides). A SETUPOBJ_UPPER_SLOT object goes straight to its handler; the
; others, if their state is non-zero, are skipped during events (eventFlags+255 bit 0) or dialogue
; (dialogueRequests bit 6), and run character offsets and combat first. Carry set from the handler frees the
; record, else SetupObj_PostUpdate.
SetupObj_UpdateAll:
    stz a:setupObjectClearedWord
    sep #$20
    .a8
    lda a:fieldFramePhase
    sta a:setupFramePhase
    bne @notPhase0
    jsr SetupObj_LoadCellTable
@notPhase0:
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
    bne @inPhase
    lda a:SetupObject::flags+1,x
    eor a:setupFramePhase
    and #$0003
    bne @next
@inPhase:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_UPPER_SLOT
    bne @callHandler
    lda a:SetupObject::state,x
    beq @update
    lda f:eventFlags+255
    bit #$0001
    bne @next
    lda a:dialogueRequests
    bit #$0040
    bne @next
@update:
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
    beq @notBgFrame
    lda a:SetupObject::mapX,x
    sta a:setupBgOriginX
    lda a:SetupObject::z,x
    lsr a
    eor z:<setupAllOnes
    inc a
    clc
    adc a:SetupObject::mapY,x
    sta a:setupBgOriginY
@notBgFrame:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_ANIMATED
    beq @done
    jsr SetupObj_UpdateAnimation
@done:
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
@copyByte:
    lda [<setupWorkPtr],y
    sta f:WMDATA
    iny
    cpy #$4D
    bne @copyByte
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
@nextCharacter:
    lda z:<(setupWorkArea+10)
    sec
    sbc a:.loword(actors+Actor::xPos),y
    bmi @characterRight
    .a16
    cmp #$0080
    bcc @storeDx
    lda #$0080
@storeDx:
    sep #$20
    .a8
    sta a:SetupObject::charOffsets,x
    rep #$20
    .a16
    bra @measureY
@characterRight:
    eor #$FFFF
    inc a
    cmp #$0080
    bcc @storeDxRight
    lda #$0080
@storeDxRight:
    sep #$20
    .a8
    sta a:SetupObject::charOffsets,x
    lda #$80
    sta a:SetupObject::charOffsets+2,x
    rep #$20
    .a16
@measureY:
    lda z:<(setupWorkArea+18)
    sec
    sbc a:.loword(actors+Actor::yPos),y
    bmi @characterBelow
    cmp #$0080
    bcc @storeDy
    lda #$0080
@storeDy:
    sep #$20
    .a8
    sta a:SetupObject::charOffsets+1,x
    rep #$20
    .a16
    bra @nextOffsets
@characterBelow:
    eor #$FFFF
    inc a
    cmp #$0080
    bcc @storeDyBelow
    lda #$0080
@storeDyBelow:
    sep #$20
    .a8
    sta a:SetupObject::charOffsets+1,x
    lda #$40
    ora a:SetupObject::charOffsets+2,x
    sta a:SetupObject::charOffsets+2,x
    rep #$20
    .a16
@nextOffsets:
    txa
    clc
    adc #$0003
    tax
    tya
    clc
    adc #$0200
    tay
    cmp #$0600
    bcc @nextCharacter
    ldx z:<setupCurObject
    rts

; Records strikes both ways, then runs the combat update (Stub_Combat_UpdateActor): result 1 shows the
; number (Actor_ShowNumberFar, X = the object's actor offset), 2 starts a hit reaction. In: none (uses setupCurObject).
SetupObj_UpdateCombat:
    ldx z:<setupCurObject
    jsr SetupObj_RecordStrikeOnCharacter
    jsr SetupObj_RecordCharacterStrike
    jsl Stub_Combat_UpdateActor
    sta z:<(setupWorkArea+26)
    .a16
    and #$00FF
    beq @done
    cmp #$0001
    beq @showNumber
    cmp #$0002
    bne @done
    jsr SetupObj_StartHitReaction
    rts
@showNumber:
    stx z:<(setupWorkArea+10)
    sty z:<(setupWorkArea+18)
    lda z:<setupCurObject
    and #$1FFF
    tax
    lda z:<(setupWorkArea+10)
    jsl Actor_ShowNumberFar
@done:
    rts

; For a hit of kind 8 or 9 (high byte of z:$56): sets hitReaction bit 0 plus bits 5-7 from
; bits 4-6, and colorCycle = $C0.
SetupObj_StartHitReaction:
    lda z:<(setupWorkArea+26)
    xba
    .a16
    and #$00FF
    cmp #$0008
    beq @hitKind8or9
    cmp #$0009
    bne @done
@hitKind8or9:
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
@done:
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
    beq @notBgFrame
    jsr SetupObj_ScrollBgToObject
@notBgFrame:
    ldx z:<setupCurObject
    lda a:mapEntityMode
    bit #$0040                          ; mapEntityMode bit 6
    beq @runCommands
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_LOW_CELLS
    bne @runCommands
    rts
@runCommands:
    jsr SetupObj_RunColorCommands
    jsr SetupObj_RunActionHandler
    ldx z:<setupCurObject
    lda a:SetupObject::drawFlags,x
    bit #SETUPOBJ_DRAW_FLICKER
    beq @drawPieces
    bit #SETUPOBJ_DRAW_HIDDEN
    beq @hideThisFrame
    lda #SETUPOBJ_DRAW_HIDDEN
    eor a:SetupObject::drawFlags,x
    sta a:SetupObject::drawFlags,x
    rts
@hideThisFrame:
    lda #SETUPOBJ_DRAW_HIDDEN
    ora a:SetupObject::drawFlags,x
    sta a:SetupObject::drawFlags,x
@drawPieces:
    lda a:oamIndex
    lsr a
    lsr a
    sta z:<setupOamSlot
    lda a:oamHighBit
    sta z:<setupOamHighBitCopy
    lda #$0080
    sta z:<setupOamHighInit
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
    lda f:SetupObj_OamHighBitA,x
    sta a:oamHighBit
    tya
    sta a:oamHighIndex
    rep #$20
    .a16
    lda #$0001
    sta a:setupDrawnFlag
    rts
