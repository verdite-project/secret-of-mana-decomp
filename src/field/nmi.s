; field/nmi.s
; C0:C059-C0:C45D  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Field_ShiftPartyAndPanCamera, Field_Nmi, Field_Irq

; Only when lastDoor = $80FF: puts the party $400 pixels left of actor slot 0 (Party_WrapX), then
; scrolls the camera after them in 128 frames of -8 pixels (cameraStepX = $88, sign and magnitude),
; redrawing strips and sprites and waiting for the NMI each frame, with hideTimer of the three
; party actors set to 8. Jumped to by Field_UpdateBg3Scene when the scene reaches its shown
; scroll with bg3SceneState below 2.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts (8-bit A and index).
Field_ShiftPartyAndPanCamera:
    sep #$20
    .a8
    lda a:lastDoor+1
    eor #$80
    bne @return
    lda a:lastDoor
    cmp #$FF
    beq @shift
@return:
    rts
@shift:
    jsl Party_WrapX
    sep #$20
    lda #$80
    sta z:panFramesLeft
@panLoop:
    lda #$88
    sta z:cameraStepX
    stz z:cameraStepY
    jsr Camera_Move
    jsr Map_UpdateScrollRequests
    jsr Oam_BeginFrame
    jsr Object_DrawAll
    jsr Oam_HideUnused
    sep #$20
    lda #$08
    sta f:actors+Actor::hideTimer
    sta f:actors+1*.sizeof(Actor)+Actor::hideTimer
    sta f:actors+2*.sizeof(Actor)+Actor::hideTimer
    lda #NMI_REQUEST_FRAME
    sta z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    dec z:panFramesLeft
    bne @panLoop
    sep #$30
    .i8
    rts

; Field NMI (through nmiVector). INIDISP forced blank, HDMA off; BGMODE/TM from bgModeShadow/tmShadow
; when bit 2 of bgModeShadow. CGRAM DMA of 512 bytes from bgPaletteShadow on (tintedPalette with
; paletteAltSource) when dialogueRequests bit 5, when lastDoor is set and hdmaenShadow had bits 0-1
; (cleared, after Field_NmiRestoreBgPalette), or when nmiRequest & 5; OAM DMA ($220 bytes from
; oamBuffer) when nmiRequest & 9; with bit 0: frameCounter++, Map_UploadTilemapStrips,
; Field_NmiUploadHudAndTiles, Sprite_StreamTiles, Field_NmiSetScroll; then Field_NmiDialogueWindow,
; HDMAEN = hdmaenShadow, INIDISP = brightness, nmiRequest = 0. Saves and restores A, X, Y, D, DB.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rti.
Field_Nmi:
    rep #$30
    .a16
    .i16
    pha
    phx
    phy
    phd
    phb
    lda #$0000
    tcd
    sep #$20
    .a8
    pha
    plb
    lda a:RDNMI
    lda #INIDISP_BRIGHTNESS_MAX|INIDISP_FORCE_BLANK
    sta a:INIDISP
    stz a:HDMAEN
    lda z:bgModeShadow
    bit #$04
    beq @paletteChoice
    sta a:BGMODE
    lda z:tmShadow
    sta a:TM
@paletteChoice:
    lda a:dialogueRequests
    bit #DIALOGUE_REQ_WINDOW
    bne @uploadPalette
    lda a:lastDoor
    ora a:lastDoor+1
    beq @checkPaletteRequest
    lda #$03
    trb z:hdmaenShadow
    beq @checkPaletteRequest
    jsr Field_NmiRestoreBgPalette
    bra @uploadPalette
@checkPaletteRequest:
    lda z:nmiRequest
    bit #NMI_REQUEST_FRAME|NMI_REQUEST_PALETTE
    beq @checkOam
@uploadPalette:
    lda #$00
    sta a:CGADD
    ldx #bgPaletteShadow
    lda z:paletteAltSource
    beq @setPaletteSource
    ldx #.loword(tintedPalette)
@setPaletteSource:
    stx a:A1TL7
    ldx #DMAP_1REG | (<CGDATA << 8)
    stx a:DMAP7
    lda #$7E
    sta a:A1B7
    ldx #$0200
    stx a:DASL7
    lda #DMA_CH7
    sta a:MDMAEN
@checkOam:
    lda #NMI_REQUEST_FRAME|NMI_REQUEST_OAM
    bit z:nmiRequest
    beq @checkFrame
    ldx #$0000
    stx a:OAMADDL
    ldx #$0800
    stx a:A1TL7
    ldx #DMAP_1REG | (<OAMDATA << 8)
    stx a:DMAP7
    stz a:A1B7
    ldx #$0220
    stx a:DASL7
    lda #DMA_CH7
    sta a:MDMAEN
@checkFrame:
    lda #NMI_REQUEST_FRAME
    bit z:nmiRequest
    beq @dialogueWindow
    rep #$20
    .a16
    inc z:frameCounter
    jsr Map_UploadTilemapStrips
    jsr Field_NmiUploadHudAndTiles
    jsl Sprite_StreamTiles
    jsr Field_NmiSetScroll
@dialogueWindow:
    jsr Field_NmiDialogueWindow
    sep #$20
    .a8
    lda z:hdmaenShadow
    sta a:HDMAEN
    lda z:brightness
    sta a:INIDISP
    lda #$FF
    trb z:nmiRequest
    rep #$30
    .a16
    plb
    pld
    ply
    plx
    pla
    rti

; Writes the BG1-BG3 scroll registers: BG1 from bg1ScrollX/Y with bit 1 of shakeOffsetX/Y XORed into
; the low byte; BG2 from bg2ScrollX/Y, with bit 2 of shakeOffsetX/Y (as 2) XORed in when
; layer2Present; BG3 from bg3ScrollX/Y. Vertical high bytes of BG2 and BG3 are 0.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts (8-bit A).
Field_NmiSetScroll:
    sep #$20
    .a8
    lda z:shakeOffsetX
    and #$02
    eor z:bg1ScrollX
    sta a:BG1HOFS
    lda z:bg1ScrollX+1
    sta a:BG1HOFS
    lda z:shakeOffsetY
    and #$02
    eor z:bg1ScrollY
    sta a:BG1VOFS
    lda z:bg1ScrollY+1
    sta a:BG1VOFS
    lda z:layer2Present
    bne @layer2Shake
    lda z:bg2ScrollX
    sta a:BG2HOFS
    lda z:bg2ScrollX+1
    sta a:BG2HOFS
    lda z:bg2ScrollY
    bra @storeBg2V
@layer2Shake:
    lda z:shakeOffsetX
    and #$04
    lsr a
    eor z:bg2ScrollX
    sta a:BG2HOFS
    lda z:bg2ScrollX+1
    sta a:BG2HOFS
    lda z:shakeOffsetY
    and #$04
    lsr a
    eor z:bg2ScrollY
@storeBg2V:
    sta a:BG2VOFS
    stz a:BG2VOFS
    lda z:bg3ScrollX
    sta a:BG3HOFS
    lda z:bg3ScrollX+1
    sta a:BG3HOFS
    lda z:bg3ScrollY
    sta a:BG3VOFS
    stz a:BG3VOFS
    rts

; Field IRQ (through the second jml of nmiVector): at the IRQ line switches to BGMODE 9 (mode 1, BG3
; priority) and TM = $14 (BG3 and sprites), for the HUD band.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rti.
Field_Irq:
    sep #$20
    .a8
    phb
    pha
    lda #$00
    pha
    plb
    lda a:TIMEUP
    lda #$09
    sta a:BGMODE
    lda #LAYER_BG3|LAYER_OBJ
    sta a:TM
    pla
    plb
    rti

; Dialogue VRAM request (dialogueRequests bit 2: Stub_Dialogue_UploadVram); then, while the box is
; open (bit 5) on a map with lastDoor set and HDMA channels 0-1 still off, sets them up: channel 0
; writes CGADD from table 00:05DB, channel 1 writes CGDATA twice per line indirectly (table 00:05D0,
; data bank $7E) - per-line colour changes for the box - and sets hdmaenShadow bits 0-1.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Field_NmiDialogueWindow:
    sep #$20
    .a8
    lda #DIALOGUE_REQ_UPLOAD
    bit a:dialogueRequests
    beq @checkWindow
    jsl Stub_Dialogue_UploadVram
@checkWindow:
    sep #$20
    lda a:dialogueRequests
    and #DIALOGUE_REQ_WINDOW
    bne @windowOpen
@return:
    rts
@windowOpen:
    lda z:hdmaenShadow
    and #DMA_CH0|DMA_CH1
    bne @return
    rep #$20
    .a16
    lda a:lastDoor
    beq @return
    lda #$05D0
    sta a:A1TL1
    lda #$05DB
    sta a:A1TL0
    sta a:A2AL0
    lda #DMAP_1REG_TWICE|DMAP_INDIRECT | (<CGDATA << 8)
    sta a:DMAP1
    lda #DMAP_1REG | (<CGADD << 8)
    sta a:DMAP0
    sep #$20
    .a8
    stz a:A1B0
    stz a:A1B1
    lda #$7E
    sta a:DASB1
    lda #$03
    tsb z:hdmaenShadow
    rts

; NMI uploads: for each HUD record with byte 5 set, seven tile bytes (record bytes 6, 7, 0-4) to the
; VRAM low bytes at $5Bxx; with bg3SceneState, the BG3 picture column ($18 bytes from 7F:FF00, built
; by Field_DrawBg3SceneColumn) to bg3SceneVram; with tileAnimFlags bit 7 (cleared), $80 bytes from
; bank $DC tileAnimSource to tileAnimVram; with tileAnim2Count bit 7 (cleared), each pending record
; of tileAnim2Records (7F:8200, $10 bytes each): modes 2-3 two VRAM words, $0A/$0B/$0D four words
; (tileAnim2WordUploads), modes 0-1 / 6-7 $20 bytes and the other modes $40 bytes by DMA from
; bank $7F. uploadPending is not cleared here.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts (8-bit A and index).
Field_NmiUploadHudAndTiles:
    rep #$10
    .i16
    sep #$20
    .a8
    lda #$5B
    xba
    stz a:VMAIN
    lda a:hudCharacters+5
    beq @record2
    tax
    stx a:VMADDL
    lda a:hudCharacters+6
    sta a:VMDATAL
    lda a:hudCharacters+7
    sta a:VMDATAL
    lda a:hudCharacters
    sta a:VMDATAL
    lda a:hudCharacters+1
    sta a:VMDATAL
    lda a:hudCharacters+2
    sta a:VMDATAL
    lda a:hudCharacters+3
    sta a:VMDATAL
    lda a:hudCharacters+4
    sta a:VMDATAL
@record2:
    lda a:hudCharacters+21
    beq @record3
    tax
    stx a:VMADDL
    lda a:hudCharacters+22
    sta a:VMDATAL
    lda a:hudCharacters+23
    sta a:VMDATAL
    lda a:hudCharacters+16
    sta a:VMDATAL
    lda a:hudCharacters+17
    sta a:VMDATAL
    lda a:hudCharacters+18
    sta a:VMDATAL
    lda a:hudCharacters+19
    sta a:VMDATAL
    lda a:hudCharacters+20
    sta a:VMDATAL
@record3:
    lda a:hudCharacters+37
    beq @bg3Column
    tax
    stx a:VMADDL
    lda a:hudCharacters+38
    sta a:VMDATAL
    lda a:hudCharacters+39
    sta a:VMDATAL
    lda a:hudCharacters+32
    sta a:VMDATAL
    lda a:hudCharacters+33
    sta a:VMDATAL
    lda a:hudCharacters+34
    sta a:VMDATAL
    lda a:hudCharacters+35
    sta a:VMDATAL
    lda a:hudCharacters+36
    sta a:VMDATAL
@bg3Column:
    lda z:bg3SceneState
    beq @animTiles
    lda #VMAIN_STEP_32|VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    ldx #DMAP_2REGS | (<VMDATAL << 8)
    stx a:DMAP7
    lda #$7F
    sta a:A1B7
    ldx #$FF00
    stx a:A1TL7
    ldx z:bg3SceneVram
    stx a:VMADDL
    lda #$18
    sta a:DASL7
    lda #DMA_CH7
    sta a:MDMAEN
@animTiles:
    sep #$30
    .i8
    lda z:tileAnimFlags
    bpl @animList2
    and #$7F
    sta z:tileAnimFlags
    rep #$20
    .a16
    ldx #VMAIN_INCREMENT_HIGH
    stx a:VMAIN
    lda z:tileAnimSource
    beq @animList2
    sta a:A1TL7
    ldx #$DC
    stx a:A1B7
    lda z:tileAnimVram
    sta a:VMADDL
    lda #$0080
    sta a:DASL7
    lda #DMAP_2REGS | (<VMDATAL << 8)
    sta a:DMAP7
    ldx #DMA_CH7
    stx a:MDMAEN
@animList2:
    sep #$30
    .a8
    lda z:tileAnim2Count
    bmi @uploadList2
    rts
@uploadList2:
    and #$0F
    sta z:tileAnim2Count
    tay
    lda #DMAP_2REGS
    sta a:DMAP7
    lda #<VMDATAL
    sta a:BBAD7
    lda #$7F
    sta a:A1B7
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    ldx #$00
@recordLoop:
    lda f:tileAnim2Records+TileAnim2Record::uploadPending,x
    bne @uploadRecord
@nextRecord:
    txa
    clc
    adc #$10
    tax
    dey
    bne @recordLoop
    rts
@uploadRecord:
    lda f:tileAnim2Records+TileAnim2Record::mode,x
    cmp #$08
    bcs @modeAbove7
    cmp #$02
    bcc @notWordMode
    cmp #$04
    bcs @notWordMode
    ; Never runs (word modes 2 and 3): no TileAnim2 record word (C8:0682-06BF) has mode 2 or 3; they hold modes 1, 4, 6, 7, 9 and 12 only.
    rep #$20
    .a16
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::vram0,x
    sta a:VMADDL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::data0,x
    sta a:VMDATAL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::vram1,x
    sta a:VMADDL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::data1,x
    sta a:VMDATAL
    sep #$20
    .a8
    bra @nextRecord
@notWordMode:
    cmp #$04
    beq @upload64
    cmp #$05
    beq @upload64
    rep #$20
    .a16
    lda f:tileAnim2Records+TileAnim2Record::uploadVram,x
    sta a:VMADDL
    lda f:tileAnim2Records+TileAnim2Record::uploadSource,x
    sta a:A1TL7
    lda #$0020
    sta a:DASL7
    sep #$20
    .a8
    lda #DMA_CH7
    sta a:MDMAEN
    bra @nextRecord
@modeAbove7:
    cmp #$0A
    beq @fourWords
    cmp #$0B
    beq @fourWords
    cmp #$0D
    beq @fourWords
@upload64:
    rep #$20
    .a16
    lda f:tileAnim2Records+TileAnim2Record::uploadSource,x
    sta a:A1TL7
    lda f:tileAnim2Records+TileAnim2Record::uploadVram,x
    sta a:VMADDL
    lda #$0040
    sta a:DASL7
    sep #$20
    .a8
    lda #DMA_CH7
    sta a:MDMAEN
    jmp @nextRecord
@fourWords:
    ; Never runs (modes 10, 11 and 13): no TileAnim2 record word (C8:0682-06BF) has mode 10, 11 or 13; they hold modes 1, 4, 6, 7, 9 and 12 only.
    rep #$20
    .a16
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::vram0,x
    sta a:VMADDL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::data0,x
    sta a:VMDATAL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::vram1,x
    sta a:VMADDL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::data1,x
    sta a:VMDATAL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::vram2,x
    sta a:VMADDL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::data2,x
    sta a:VMDATAL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::vram3,x
    sta a:VMADDL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::data3,x
    sta a:VMDATAL
    sep #$20
    .a8
    jmp @nextRecord

; Restores BG colours 1-7 of bgPaletteShadow from bgPaletteCopy (DB = $7E inside, restored).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Field_NmiRestoreBgPalette:
    phb
    .a8
    lda #$7E
    pha
    plb
    ldx a:.loword(bgPaletteCopy+2)
    stx a:bgPaletteShadow+2
    ldx a:.loword(bgPaletteCopy+4)
    stx a:bgPaletteShadow+4
    ldx a:.loword(bgPaletteCopy+6)
    stx a:bgPaletteShadow+6
    ldx a:.loword(bgPaletteCopy+8)
    stx a:bgPaletteShadow+8
    ldx a:.loword(bgPaletteCopy+10)
    stx a:bgPaletteShadow+10
    ldx a:.loword(bgPaletteCopy+12)
    stx a:bgPaletteShadow+12
    ldx a:.loword(bgPaletteCopy+14)
    stx a:bgPaletteShadow+14
    plb
    rts
