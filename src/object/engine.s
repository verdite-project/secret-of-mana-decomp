; object/engine.s
; C2:0000-C2:0501
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Setup_RunMapObjectsFar, Setup_UpdateObjectsFar, Setup_DrawObjectFar, Setup_UploadVramFar
.export Setup_DrawAllFar, Setup_InitGameFar, Setup_RunPhase2Far, Setup_UpdateContactsFar
.export Setup_FlagNumberObjectsFar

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

; Far entry (JSL): Setup_UploadVram. Called from Sprite_StreamAltObject (objects 3-5) unless the record's
; effectState is negative: as the whole stream when effectState is 0 or weaponTrailActive (+$61) is clear, and
; before the effect tiles when +$61 (set by Setup_FlagNumberObjects) is non-zero; it clears it first.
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
    lda a:.loword(entityTable+EntityRecord::typeId),y
    beq @done
    cmp #$57
    bcc @skipEntity
    cmp #$80
    bcs @skipEntity
    sta z:<entityObjectType
    lda a:.loword(entityTable+EntityRecord::flagIndex),y
    tax
    lda a:.loword(eventFlags),x
    and #$0F
    sta z:<entityFlagValue
    lda a:.loword(entityTable+EntityRecord::flagRange),y
    and #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:<entityFlagMin
    lda z:<entityFlagValue
    cmp z:<entityFlagMin
    bcc @skipEntity
    lda a:.loword(entityTable+EntityRecord::flagRange),y
    and #$0F
    cmp z:<entityFlagValue
    bcc @skipEntity
    lda z:<entityObjectType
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
; effectState (a word store: +$61 too) and calls Stub_Spell_CastFar with X = caster & $1FFF) and clears setupPendingCaster.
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

; Draws one object (SetupObj_Draw). In: X = record offset from actors (A = slot - 3 from Object_Draw is not
; read). D = $0200,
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
; cell $40 bytes from 7F:src to the VRAM word address and $40 from src + $200 to address + $100), the
; BG frame (setupBgUploadMode bit 1: Setup_UploadMode7; else Setup_UploadBgMapRows when setupBgScreenX
; is in -$120..$9F), the BG map high bytes ($800 bytes, setupMapUploadSource -> setupMapUploadDest,
; when setupMapUploadPending) and the $800-byte graphics block setupGfxBuffer -> VRAM $6200
; (setupGfxUploadPending, held while dialogueRequests bit 6). Then SetupRng_Range. Preserves P, D, DB.
; RTL.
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
    ldx #DMAP_2REGS
    stx a:DMAP6
    stx a:DMAP7
    ldx #<VMDATAL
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
    ldx #DMA_CH6
    stx a:MDMAEN
    clc
    adc #$0100
    sta a:VMADDL
    ldx #DMA_CH7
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
    ldx #DMAP_1REG
    stx a:DMAP7
    ldx #<VMDATAH
    stx a:BBAD7
    ldx #$7F
    stx a:A1B7
    lda #$0800
    sta a:DASL7
    lda a:setupMapUploadSource
    sta a:A1TL7
    lda a:setupMapUploadDest
    sta a:VMADDL
    ldx #DMA_CH7
    stx a:MDMAEN
    ldx #$00
    stx a:setupMapUploadPending
@gfxBlock:
    ldx a:setupGfxUploadPending
    beq @done
    lda a:dialogueRequests
    bit #DIALOGUE_REQ_TILEMAP
    bne @done
    ldx #DMAP_2REGS
    stx a:DMAP7
    ldx #<VMDATAL
    stx a:BBAD7
    ldx #^setupGfxBuffer
    stx a:A1B7
    lda #$0800
    sta a:DASL7
    lda #.loword(setupGfxBuffer)
    sta a:A1TL7
    lda #$6200
    sta a:VMADDL
    ldx #DMA_CH7
    stx a:MDMAEN
    ldx #$00
    stx a:setupGfxUploadPending
@done:
    ldx #DMAP_2REGS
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
    adc #.loword(actors+3*.sizeof(Actor))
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

; Sets weaponTrailActive to 1 in every record of slots 3-5 whose effectState is $40 and whose
; typeId is a set-up object ($57-$7F); Sprite_StreamAltObject takes +$61 as a request to stream the
; record's effect tiles once after Setup_UploadVramFar. D = $0200, DB = $7E inside; preserves P, D, DB. RTL.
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
    cmp #EFFECT_NUMBER
    bne @skipRecord
    lda a:.loword(actors+Actor::typeId),x
    cmp #AI_TYPE_FIRST_BOSS
    bcc @skipRecord
    cmp #AI_TYPE_FIRST_CHARACTER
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
    ldx #<VMDATAL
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
    ldx #DMAP_2REGS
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
    ldx #DMAP_2REGS
    stx a:DMAP7
    ldx #^Setup_BlankMapRow
    stx a:A1B7
    lda #.loword(Setup_BlankMapRow)
    sta a:A1TL7
@startDma:
    ldx #DMA_CH7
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
    ldx #<VMDATAL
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
    ldx #DMAP_1REG
    stx a:DMAP7
    ldx #$7F
    stx a:A1B7
    lda a:setupBgUploadMode
    lsr a
    clc
    adc #$BC00
    sta a:A1TL7
    ldx #DMA_CH7
    stx a:MDMAEN
    iny
    cpy #$10
    bne @nextRow
    ldx #VMAIN_INCREMENT_HIGH
    stx a:VMAIN
    rts

Setup_BlankMapRow:
    .word $0300, $0300, $0300, $0300, $0300, $0300, $0300, $0300
    .word $0300, $0300, $0300, $0300, $0300, $0300, $0300, $0300
    .word $0300, $0300, $0300, $0300, $0300, $0300, $0300, $0300
    .word $0300, $0300, $0300, $0300, $0300, $0300, $0300, $0300
