; engine/engine_c0a462.s
; C0:A462-C0:B4FE  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Globe_Show, Field_RunMainLoop, Character_ReleaseCharge, Actor_StartAttackFar
.export Actor_StartSwingFar, Character_StartSwing, Party_ClearBarrelStatus, Character_ChargeAttackA8
.export Character_ChargeAttack

; BG3 picture overlay, run every field frame by Field_RunFrame; state in bg3SceneState ($52),
; which Map_Load sets from mapChangeFlags & 3 (0 = off). While it is nonzero the pads, the
; AI (C0:F8B3, C1:8089) and C0:DFD4 are held. States 1-2 scroll BG3 ($3E, BG3HOFS) by +8 a
; frame and expose the picture column by column (Field_DrawBg3SceneColumn); the scroll
; wrapping to 0 moves to the next state. At scroll $C0 (24 columns shown): state 1 runs
; Field_ShiftPartyAndPanCamera (only when lastDoor = $80FF); state 2 ends: state 0, BG
; palette colours 1-15 cleared and colours 2-3 from D2:7E00, BG3 scroll 0, BG3SC = $58.
; States 3-4 scroll by -8; reaching 0 in state 3 sets mapChangeState = $80 (to the world
; map), doorMode = 0 and Fade_Out; reaching 0 in state 4 ends (state 0).
; In: nothing (sets 8-bit A and index). D = 0, DB = 0. Out: A, X, Y changed.
Field_UpdateBg3Scene:
    sep #$30
    .a8
    .i8
    lda z:bg3SceneState
    bne @active
@done:
    rts
@active:
    bmi @done
    cmp #BG3_SCENE_SCROLL_OUT
    bcs @scrollOut
    lda z:bg3ScrollX
    clc
    adc #$08
    sta z:bg3ScrollX
    beq @scrollWrapped
    cmp #BG3_SCENE_SHOWN_SCROLL
    bne Field_DrawBg3SceneColumn
    lda z:bg3SceneState
    cmp #$02
    bcs @endScene
    jsr Field_DrawBg3SceneColumn
    jmp Field_ShiftPartyAndPanCamera
@scrollWrapped:
    inc z:bg3SceneState
    bra Field_DrawBg3SceneColumn
@endScene:
    stz z:bg3SceneState
    ldx #$1D
    lda #$00
@clearColours:
    sta a:bgPaletteShadow+2,x
    sta f:bgPaletteCopy+2,x
    dex
    bpl @clearColours
    ldx #$03
@copyColours:
    lda f:Pal_HudColours,x
    sta a:bgPaletteShadow+4,x
    sta f:bgPaletteCopy+4,x
    dex
    bpl @copyColours
    stz z:bg3ScrollX
    stz z:bg3ScrollY
    lda #NMI_REQUEST_WAIT
    sta z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    lda #$58
    sta a:BG3SC
    stz a:BG3HOFS
    stz a:BG3HOFS
    stz a:BG3VOFS
    stz a:BG3VOFS
    rts
@scrollOut:
    lda z:bg3ScrollX
    sec
    sbc #$08
    sta z:bg3ScrollX
    bne Field_DrawBg3SceneColumn
    lda z:bg3SceneState
    inc a
    sta z:bg3SceneState
    cmp #$05
    bcc @toWorldMap
    lda #$00
    sta z:bg3SceneState
    rts
@toWorldMap:
    lda #MAP_STATE_FLIGHT
    sta z:mapChangeState
    lda #$00
    sta z:doorMode
    jsr Fade_Out
    sep #$30

; Draws the BG3 picture column that the scroll in $3E has just exposed into 7F:FF00 and
; sets $74 = VRAM address $5D00 + column; Field_NmiUploadHudAndTiles uploads 18 tilemap
; words from there (VMAIN $81, a vertical strip) while bg3SceneState is nonzero. Picture
; columns are 24 wide: tile bytes from C6:7400 (24 bytes a row, $20 added, >= $80 = blank
; tile $20), attribute nibbles from C6:7520 (12 bytes a row); columns >= 24 are cleared.
; In odd states also sets the BG3 V scroll ($40) from the H scroll (a rise and fall).
; In: 8-bit A and index, D = 0. Uses $00-$04; DB saved and restored.
Field_DrawBg3SceneColumn:
    lda z:bg3SceneState
    lsr a
    bcc @noVScroll
    lda z:bg3ScrollX
    bpl @absScroll
    .a8
    eor #$FF
@absScroll:
    eor #$7F
    lsr a
    lsr a
    lsr a
    sta z:bg3ScrollY
@noVScroll:
    lda z:bg3SceneState
    cmp #$03
    bcs @scrollingOut
    lda z:bg3ScrollX
    lsr a
    lsr a
    lsr a
    tax
    clc
    adc #$1F
    and #$1F
    tay
    lda z:bg3SceneState
    cmp #$02
    beq @clearColumn
    .i8
    cpx #$18
    bcs @clearColumn
    bcc @attributeSet0
@scrollingOut:
    lda z:bg3ScrollX
    lsr a
    lsr a
    lsr a
    tay
    eor #$1F
    tax
    lda z:bg3SceneState
    cmp #$04
    beq @clearColumn
    cpx #$18
    bcc @attributeSet4
@clearColumn:
    rep #$20
    .a16
    lda #$0000
    tax
@clearLoop:
    sta f:stampTable,x
    inx
    inx
    cpx #$24
    bcc @clearLoop
    rep #$20
    tya
    clc
    adc #$5D00
    sta z:bg3SceneVram
    sep #$20
    .a8
    rts
@attributeSet4:
    lda #$04
    bra @drawColumn
@attributeSet0:
    lda #$00
@drawColumn:
    sta z:sceneAttrFlip
    rep #$20
    .a16
    tya
    clc
    adc #$5D00
    sta z:bg3SceneVram
    stx z:scenePictureColumn
    rep #$10
    .i16
    ldy #$0000
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
@tileLoop:
    lda f:Bg3Scene_PictureTiles,x
    bpl @tileNotBlank
    lda #$20
    bra @storeTile
@tileNotBlank:
    clc
    adc #$20
@storeTile:
    sta a:.loword(stampTable),y
    iny
    iny
    rep #$20
    .a16
    txa
    clc
    adc #$0018
    tax
    sep #$20
    .a8
    cpy #$0024
    bcc @tileLoop
    sep #$10
    .i8
    stz z:sceneOddColumn
    lda z:scenePictureColumn
    lsr a
    ror z:sceneOddColumn
    tax
    ldy #$01
@attributeLoop:
    lda f:Bg3Scene_PictureAttrs,x
    bit z:sceneOddColumn
    bpl @lowNibble
    lsr a
    lsr a
    lsr a
    lsr a
@lowNibble:
    and #$0F
    eor z:sceneAttrFlip
    sta z:sceneAttrNibble
    and #$03
    sta z:sceneAttrLowBits
    lda z:sceneAttrNibble
    and #$0C
    ora #$02
    asl a
    asl a
    ora z:sceneAttrLowBits
    asl a
    sec
    rol a
    sta a:.loword(stampTable),y
    txa
    clc
    adc #$0C
    tax
    iny
    iny
    cpy #$18
    bcc @attributeLoop
    plb
    rts

; World overview, globe view (Start during flight). Forces blank, Globe_InitPpu
; (BGMODE 7), installs Globe_Nmi in place of the world-map NMI (the old vector
; is kept on the stack), draws the map and runs Globe_Run.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp Globe_Run.
Globe_Show:
    jsr Screen_ForceBlank
    sep #$30
    .a8
    .i8
    lda a:nmiVector
    pha
    lda a:nmiVector+1
    pha
    lda a:nmiVector+2
    pha
    jsr Globe_InitPpu
    jsl Map_InitMarkerSprites
    jsr WorldMap_InstallUnpacker
    jsr Globe_BuildRowTables
    rep #$20
    .a16
    sep #$10
    lda z:flightX
    lsr a
    lsr a
    lsr a
    sta z:globeViewX
    lda z:flightY
    lsr a
    lsr a
    lsr a
    sta z:globeViewY
    stz z:globeRedrawing
    jsr Globe_InstallNmi
    rep #$20
    lda #$0001
    stz z:globeUploadPart
    sta z:globeFadeCounter
    sep #$20
    .a8
    jsr Globe_ClearMap
    jsr Globe_DrawMap
    jmp Globe_Run

; Clears the globe map buffer and recomputes the rotation matrix (Globe_CalcMatrix).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp Globe_CalcMatrix.
Globe_ClearMap:
    sep #$30
    .a8
    .i8
    inc z:globeRedrawing
    sep #$30
    lda #$01
    stz a:WMADDL
    stz a:WMADDM
    sta a:WMADDH
    ldx #$40
    ldy #$00
    lda #$C0
@fillLoop:
    sta a:WMDATA
    iny
    bne @fillLoop
    dex
    bne @fillLoop
    jmp Globe_CalcMatrix

; Copies the jml at Globe_NmiTrampoline to nmiVector ($0100).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Globe_InstallNmi:
    sep #$30
    .a8
    .i8
    ldx #$03
@copyLoop:
    lda a:.loword(Globe_NmiTrampoline),x
    sta a:nmiVector,x
    dex
    bpl @copyLoop
    rts

; Data: jml Globe_Nmi, copied to $0100 by Globe_InstallNmi; never executed here.
Globe_NmiTrampoline:
    .byte $5C
    .faraddr Globe_Nmi

; Globe NMI: Mode 7 matrix, fade, map upload, then C2:A801.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rti.
Globe_Nmi:
    rep #$30
    .a16
    .i16
    pha
    phx
    phy
    phd
    phb
    sep #$30
    .a8
    .i8
    lda f:RDNMI
    lda #$00
    pha
    plb
    rep #$20
    .a16
    lda #$0000
    tcd
    lda z:frameCounter
    inc a
    sta z:frameCounter
    jsl Globe_UploadMarkerOam
    sep #$20
    .a8
    lda z:globeMapUploaded
    beq @notFading
    lda z:globeFadeCounter
    beq @notFading
    jsr Globe_NmiFade
    bra @setMatrix
@notFading:
    lda z:globeUploadPart
    beq @setMatrix
    tay
    inc a
    and #$03
    sta z:globeUploadPart
    jsr Globe_NmiUploadMap
@setMatrix:
    jsr Globe_NmiSetMatrix
    rep #$30
    .a16
    .i16
    plb
    pld
    ply
    plx
    pla
    rti

; NMI part: writes M7A-M7D and the centre from the values of Globe_CalcMatrix.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Globe_NmiSetMatrix:
    sep #$30
    .a8
    .i8
    lda z:globeUploadPart
    beq @checkReady
@return:
    rts
@checkReady:
    lda z:globeMapUploaded
    beq @return
    lda z:globeRedrawing
    bne @return
    stz z:globeTurnPending
    lda z:m7Cos
    sta a:M7A
    lda z:m7Cos+1
    sta a:M7A
    lda z:m7Cos
    sta a:M7D
    lda z:m7Cos+1
    sta a:M7D
    lda z:m7Sin
    sta a:M7B
    lda z:m7Sin+1
    sta a:M7B
    lda z:m7Sin
    eor #$FF
    clc
    adc #$01
    sta a:M7C
    lda z:m7Sin+1
    eor #$FF
    adc #$00
    sta a:M7C
    rts

; NMI part: steps the INIDISP brightness towards the target (fade in / out).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Globe_NmiFade:
    tax
    bmi @countUpToZero
    inc a
    .a8
    and #$3F
    sta z:globeFadeCounter
    bra @setBrightness
@countUpToZero:
    inc a
    sta z:globeFadeCounter
    bne @setBrightness
    rts
@setBrightness:
    txa
    cmp #$80
    bcc @testRange
    eor #$FF
@testRange:
    cmp #$40
    bcs @done
    lsr a
    lsr a
    sta a:INIDISP
@done:
    rts

; NMI part: DMA of the rebuilt globe rows to VRAM.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Globe_NmiUploadMap:
    stz a:VMAIN
    .a8
    lda #$7F
    sta a:A1B7
    rep #$20
    .a16
    lda #$1800
    sta a:DMAP7
    lda #$1556
    sta a:DASL7
    dey
    bne @notPart1
    lda #$0000
    bra @startDma
@notPart1:
    dey
    bne @lastPart
    lda #$1555
    bra @startDma
@lastPart:
    lda #$2AAA
    .i8
    ldx #$00
    stx a:HDMAEN
    ldx #$01
    stx z:globeMapUploaded
@startDma:
    sta a:A1TL7
    sta a:VMADDL
    ldx #$80
    stx a:MDMAEN
    rts

; Globe main loop: input, matrix, wait for NMI; L/R switches to FlatMap_Show, B
; returns to the flight with the saved NMI vector.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Globe_Run:
    sep #$20
    .a8
@waitNmiFlag:
    lda a:RDNMI
    bpl @waitNmiFlag
@clearNmiFlag:
    lda a:RDNMI
    bmi @clearNmiFlag
    lda #$81
    sta a:NMITIMEN
@frameLoop:
    rep #$20
    .a16
    sep #$30
    .a8
    .i8
@waitUploads:
    lda z:globeUploadPart
    bne @waitUploads
    lda z:globeFadeCounter
    bne @waitUploads
@inputLoop:
    jsr Globe_HandleInput
    bcs @leave
    sep #$20
    cmp #$01
    bcs @redraw
    lda #$01
    bit z:frameCounter
    beq @waitFrameOdd
@waitFrameEven:
    bit z:frameCounter
    bne @waitFrameEven
    bra @inputLoop
@waitFrameOdd:
    bit z:frameCounter
    beq @waitFrameOdd
    bra @inputLoop
@redraw:
    jsr Globe_DrawMap
    bra @frameLoop
@leave:
    sep #$20
    cmp #$01
    bcc @backToFlight
    sep #$20
    pla
    sta a:nmiVector+2
    pla
    sta a:nmiVector+1
    pla
    sta a:nmiVector
    jmp FlatMap_Show
@backToFlight:
    sep #$20
    pla
    sta a:nmiVector+2
    pla
    sta a:nmiVector+1
    pla
    sta a:nmiVector
    rts

Globe_ArcsinTable:
    .byte $00, $02, $04, $06, $08, $0A, $0C, $0E, $10, $11, $14, $16, $17, $1A, $1B, $1D
    .byte $20, $21, $23, $26, $27, $29, $2C, $2D, $2F, $32, $34, $35, $38, $3A, $3C, $3E
    .byte $40, $43, $45, $47, $4A, $4C, $4E, $50, $53, $56, $58, $5B, $5D, $60, $62, $65
    .byte $68, $6B, $6E, $71, $74, $78, $7B, $7F, $82, $87, $8B, $90, $95, $9A, $A2, $AB

; Globe input: reads the pad and updates the globe angle used by Globe_CalcMatrix.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Globe_HandleInput:
    jsr Joy_PollForLeader
    sep #$30
    .a8
    .i8
    lda #$10
    trb z:controllerNewButtons
    beq @testExit
    lda #$01
    sec
    rts
@testExit:
    lda #$08
    trb z:controllerNewButtons
    beq @turn
    lda #$00
    sec
    rts
@turn:
    lda z:joypadHeld+1
    and #$03
    beq @move
    lda z:globeTurnPending
    bne @move
    inc z:globeTurnPending
    jsr WorldMap_Turn
    jsr Globe_CalcMatrix
@move:
    sep #$30
    lda z:joypadHeld+1
    and #$0C
    bne @moving
    clc
    rts
@moving:
    ldx #$0B
    stx z:speedDivisor
    jsr WorldMap_CalcVelocity
    sep #$30
    lda z:joypadHeld+1
    and #$04
    rep #$20
    .a16
    beq @moveBack
    lda z:globeViewY
    clc
    adc z:velocityY
    sta z:globeViewY
    lda z:globeViewX
    clc
    adc z:velocityX
    sta z:globeViewX
    bra @done
@moveBack:
    lda z:globeViewY
    sec
    sbc z:velocityY
    sta z:globeViewY
    lda z:globeViewX
    sec
    sbc z:velocityX
    sta z:globeViewX
@done:
    lda #$0001
    clc
    rts

; PPU set-up for the globe: BGMODE 7, Mode 7 tile data, palette, DMA channel 4
; parameters from C0:A92A.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Globe_InitPpu:
    sep #$30
    .a8
    .i8
    ldy #$06
    stz a:M7A
    sty a:M7A
    ldy #$08
    stz a:M7B
    stz a:M7B
    stz a:M7C
    stz a:M7C
    stz a:M7D
    sty a:M7D
    lda #$80
    sta a:M7SEL
    lda #$01
    sta a:CGWSEL
    lda #$11
    sta a:TM
    lda #$80
    sta a:VMAIN
    stz a:VMADDL
    stz a:VMADDH
    lda #$00
    tay
    ldx #$CE
@clearDp:
    sta z:lowDirectPage,x
    dex
    bne @clearDp
@tileRowLoop:
    ldy #$40
    lda f:Globe_Gradient,x
@tileLoop:
    sta a:VMDATAH
    dey
    bne @tileLoop
    inc a
    inx
    cpx #$C0
    bcc @tileRowLoop
    ldy #$40
@blankTiles:
    stz a:VMDATAH
    dey
    bne @blankTiles
    lda #$F1
    sta a:CGADD
    lda #$FF
    sta a:CGDATA
    sta a:CGDATA
    stz a:CGADD
    stz a:CGDATA
    stz a:CGDATA
    sep #$20
    lda #$02
    stz a:M7X
    sta a:M7X
    stz a:M7Y
    sta a:M7Y
    lda #$07
    sta a:BGMODE
    lda #$00
    sta a:CGADSUB
    ldx #$80
    ldy #$90
    lda #$01
    stx a:BG1HOFS
    sta a:BG1HOFS
    sty a:BG1VOFS
    sta a:BG1VOFS
    rep #$20
    .a16
    ldx #$00
    ldy #$7E
@scaleLoop:
    lda a:.loword(Globe_RowScaleTable),x
    asl a
    asl a
    asl a
    sta a:globeRowScales+128,x
    sta a:globeRowScales,y
    dey
    dey
    inx
    inx
    cpx #$80
    bcc @scaleLoop
    ldx #$00
@colourLoop:
    lda a:.loword(Globe_ColourHdmaTable),x
    sta a:globeColourHdma,x
    lda a:.loword(Globe_ColourValues),x
    sta a:globeColourValues,x
    inx
    cpx #$30
    bcc @colourLoop
    ldx #$00
@dmaParamLoop:
    lda a:.loword(Globe_ColourHdmaParams),x
    sta a:DMAP4,x
    inx
    inx
    cpx #$08
    bcc @dmaParamLoop
    sep #$20
    .a8
    lda #$B0
    sta a:CGADD
    stz a:CGDATA
    lda #$70
    sta a:CGDATA
    rts

Globe_ColourHdmaParams:
    .byte $40, $32, $80, $10, $00, $00, $00, $00

Globe_ColourHdmaTable:
    .byte $24, $00, $12, $90, $00, $12, $77, $20, $12, $90, $10, $12, $00

Globe_ColourValues:
    .byte $EC, $EC, $EB, $EB, $EA, $EA, $E9, $E9, $E8, $E7, $E6, $E5, $E4, $E3, $E2, $E1
    .byte $E1, $E2, $E3, $E4, $E5, $E6, $E7, $E8, $E9, $E9, $EA, $EA, $EB, $EB, $EC, $EC
    .byte $E0, $00

Globe_RowScaleTable:
    .word $0100, $0100, $0100, $0100, $0101, $0101, $0101, $0102
    .word $0102, $0103, $0103, $0104, $0105, $0106, $0106, $0108
    .word $0109, $010A, $010B, $010C, $010E, $010F, $0111, $0112
    .word $0114, $0116, $0118, $011A, $011D, $011F, $0122, $0125
    .word $0128, $012B, $012E, $0132, $0136, $013A, $013F, $0143
    .word $0149, $014E, $0154, $015A, $0161, $0169, $0171, $0179
    .word $0184, $018F, $019B, $01A8, $01B9, $01CB, $01DF, $01F7
    .word $0213, $0236, $025F, $0298, $02E5, $0350, $0411, $05BF

; Rotation / scale matrix of the globe from the current angle.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Globe_CalcMatrix:
    rep #$30
    .a16
    .i16
    lda z:flightHeading
    jsr WorldMap_LookupSinCos
    jsr WorldMap_SetQuadrantSigns
    sep #$30
    .a8
    .i8
    sep #$30
    stz z:matrixUnitTerm
    stz z:matrixUnitTerm+1
    lda #$00
    xba
    lda #$FF
    jsr WorldMap_SetRotationMatrix
    rep #$20
    .a16
    lda z:m7Cos
    asl a
    ror z:m7Cos
    asl a
    sec
    sbc z:m7Cos
    sta z:m7Cos
    lda z:m7Sin
    asl a
    ror z:m7Sin
    asl a
    sec
    sbc z:m7Sin
    sta z:m7Sin
    rts

; Draws the visible part of the world map onto the globe.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Globe_DrawMap:
    rep #$20
    .a16
    stz z:globeDrawRow
    stz z:ram_7E0012
    sep #$20
    .a8
    lda #$01
    sta a:WMADDH
@rowLoop:
    sep #$30
    .i8
    lda z:globeDrawRow
    bpl @absRow
    eor #$FE
@absRow:
    pha
    eor #$7E
    lsr a
    tax
    lda a:.loword(Globe_ArcsinTable),x
    rep #$20
    .a16
    and #$00FF
    ldx z:globeDrawRow
    bmi @addViewY
    eor #$FFFF
    inc a
@addViewY:
    clc
    adc z:globeViewY
    and #$01FF
    rep #$30
    .i16
    tay
    lda #$0B00
    tcd
    lda #$FE00
    sta a:WMADDL
    jsr WorldMap_UnpackRowAt
    sep #$30
    .a8
    .i8
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    plx
    lda a:.loword(globeRowTables),x
    sta z:globeDrawColumns
    lda a:.loword(globeRowHalfWidths),x
    sta z:globeDrawHalfWidth
    lda z:globeDrawRow
    xba
    lsr a
    lsr a
    adc #$0040
    sec
    sbc z:globeDrawHalfWidth
    sta f:WMADDL
    sep #$20
    .a8
    lda #$01
    sta f:WMADDH
    rep #$20
    .a16
    lda z:globeDrawHalfWidth
    asl a
    sta z:globeDrawWidth
    tay
    dey
    dey
    rep #$10
    .i16
@leftHalf:
    lda z:globeViewX
    sec
    sbc (globeDrawColumns),y
    and #$01FF
    tax
    sep #$20
    .a8
    lda a:.loword(globeRowCells),x
    sta f:WMDATA
    rep #$20
    .a16
    dey
    dey
    bpl @leftHalf
    iny
    iny
@rightHalf:
    lda (globeDrawColumns),y
    clc
    adc z:globeViewX
    and #$01FF
    tax
    sep #$20
    .a8
    lda a:.loword(globeRowCells),x
    sta f:WMDATA
    rep #$20
    .a16
    iny
    iny
    cpy z:globeDrawWidth
    bcc @rightHalf
    sep #$30
    .a8
    .i8
    lda #$00
    pha
    plb
    inc z:globeDrawRow
    inc z:globeDrawRow
    beq @done
    jmp @rowLoop
@done:
    inc z:globeUploadPart
    stz z:globeRedrawing
    rts

; Builds the per-row lookup tables used by Globe_DrawMap.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Globe_BuildRowTables:
    sep #$10
    .i8
    rep #$20
    .a16
    stz z:ram_7E0004
    lda #$5100
    sta z:globeColumnTablePtr
@rowLoop:
    sep #$30
    .a8
    lda z:globeRow
    eor #$7E
    lsr a
    tax
    lda a:.loword(Globe_ArcsinSineIndex),x
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    eor #$01FE
    tax
    lda a:.loword(SineQuarterTable),x
    sta z:cosValue
    sep #$30
    .a8
    .i8
    lda z:cosValue+1
    beq @smallWidth
    lda #$40
    bra @storeHalfWidth
@smallWidth:
    lda z:cosValue
    lsr a
    lsr a
@storeHalfWidth:
    sta z:globeRowHalfWidth
    ldx z:globeRow
    stz z:ram_7E0006
    ldy #$00
    rep #$20
    .a16
    lda z:globeColumnTablePtr
    sta f:globeRowTables,x
    lda z:globeRowHalfWidth
    and #$00FF
    sta f:globeRowHalfWidths,x
    lda z:globeColumnTablePtr
    sta a:WMADDL
    ldx #$01
    stx a:WMADDH
@columnLoop:
    rep #$20
    tya
    xba
    lsr a
    lsr a
    sta a:WRDIVL
    ldx z:globeRowHalfWidth
    stx a:WRDIVB
    sep #$20
    .a8
    iny
    cpy z:globeRowHalfWidth
    bcs @lastColumn
    nop
    nop
    nop
    nop
    ldx a:RDDIVL
    lda a:.loword(Globe_ArcsinTable),x
    sta a:WMDATA
    stz a:WMDATA
    bra @columnLoop
@lastColumn:
    ldx #$3F
    lda a:.loword(Globe_ArcsinTable),x
    sta a:WMDATA
    stz a:WMDATA
    rep #$20
    .a16
    lda z:globeRowHalfWidth
    and #$00FF
    asl a
    clc
    adc z:globeColumnTablePtr
    sta z:globeColumnTablePtr
    sep #$20
    .a8
    inc z:globeRow
    inc z:globeRow
    bmi @done
    jmp @rowLoop
@done:
    rts

Globe_ArcsinSineIndex:
    .byte $00, $03, $06, $08, $0B, $0D, $10, $12, $15, $17, $1A, $1D, $1F, $22, $24, $27
    .byte $2A, $2C, $2F, $32, $34, $37, $3A, $3C, $3F, $42, $45, $47, $4A, $4D, $50, $53
    .byte $56, $59, $5C, $5F, $62, $65, $68, $6B, $6F, $72, $75, $79, $7C, $80, $83, $87
    .byte $8B, $8F, $93, $97, $9B, $A0, $A4, $A9, $AE, $B4, $B9, $C0, $C7, $CE, $D8, $E4

; World overview, flat map (BGMODE 3). Same shape as Globe_Show: blank, PPU set-up,
; FlatMap_Nmi installed, map rendered to VRAM, FlatMap_Run.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp FlatMap_Run.
FlatMap_Show:
    jsr Screen_ForceBlank
    sep #$30
    .a8
    .i8
    lda a:nmiVector
    pha
    lda a:nmiVector+1
    pha
    lda a:nmiVector+2
    pha
    jsr FlatMap_InitPpu
    jsl Map_InitMarkerSprites
    jsr WorldMap_InstallUnpacker
    rep #$20
    .a16
    sep #$10
    lda z:flightX
    lsr a
    lsr a
    lsr a
    sta z:globeViewX
    lda z:flightY
    lsr a
    lsr a
    lsr a
    sta z:globeViewY
    stz z:globeRedrawing
    jsr FlatMap_InstallNmi
    rep #$20
    lda #$0F00
    sta z:flatBrightness
    stz z:flatNmiWait
    sep #$20
    .a8
@waitNmiFlag:
    lda a:RDNMI
    bpl @waitNmiFlag
@clearNmiFlag:
    lda a:RDNMI
    bmi @clearNmiFlag
    lda #$81
    sta a:NMITIMEN
    jsr FlatMap_Build
    rep #$20
    .a16
    lda z:globeViewY
    and #$01FE
    cmp #$0180
    bcc @run
    jsr FlatMap_ShowLowerHalf
@run:
    jmp FlatMap_Run

; Copies the jml at FlatMap_NmiTrampoline to nmiVector ($0100).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
FlatMap_InstallNmi:
    sep #$30
    .a8
    .i8
    ldx #$03
@copyLoop:
    lda a:.loword(FlatMap_NmiTrampoline),x
    sta a:nmiVector,x
    dex
    bpl @copyLoop
    rts

; Data: jml FlatMap_Nmi, copied to $0100 by FlatMap_InstallNmi.
FlatMap_NmiTrampoline:
    .byte $5C
    .faraddr FlatMap_Nmi

; Flat map NMI: fade step and the half-screen scroll.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rti.
FlatMap_Nmi:
    sep #$20
    .a8
    pha
    phb
    lda #$00
    pha
    plb
    lda a:RDNMI
    inc a:frameCounter
    lda a:flatNmiWait
    and a:flatFadeEnable
    beq @clearWait
    bmi @clearWait
    jsr FlatMap_NmiFade
@clearWait:
    lda #$00
    sta a:flatNmiWait
    plb
    pla
    rti

; NMI part: brightness step towards the target.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
FlatMap_NmiFade:
    lda a:flatBrightness
    cmp a:flatFadeTarget
    beq @setBrightness
    bcs @stepDown
    inc a
    bra @storeLevel
@stepDown:
    dec a
@storeLevel:
    sta a:flatBrightness
@setBrightness:
    sta a:INIDISP
    rts

; Flat map main loop; L/R switches to Globe_Show, B returns to the flight.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
FlatMap_Run:
    sep #$30
    .a8
    .i8
    lda #$01
    sta z:flatNmiWait
@waitNmi:
    bit z:flatNmiWait
    bne @waitNmi
    jsl FlatMap_UploadMarkerOam
    jsr FlatMap_HandleInput
    bcc FlatMap_Run
    cmp #$00
    beq @backToFlight
    sep #$20
    pla
    sta a:nmiVector+2
    pla
    sta a:nmiVector+1
    pla
    sta a:nmiVector
    jmp Globe_Show
@backToFlight:
    sep #$20
    pla
    sta a:nmiVector+2
    pla
    sta a:nmiVector+1
    pla
    sta a:nmiVector
    rts

; Flat map input: chooses between the upper and the lower half of the map.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
FlatMap_HandleInput:
    jsr Joy_PollForLeader
    sep #$30
    .a8
    .i8
    lda #$20
    trb z:controllerNewButtons
    beq @testExit
    lda #$01
    sec
    rts
@testExit:
    lda #$08
    trb z:controllerNewButtons
    beq @scrollX
    lda #$00
    sec
    rts
@scrollX:
    lda z:joypadHeld+1
    and #$03
    beq @scrollY
    lsr a
    rep #$20
    .a16
    bcc @scrollLeft
    lda z:globeViewX
    clc
    adc #$0004
    bra @storeX
@scrollLeft:
    lda z:globeViewX
    sec
    sbc #$0004
@storeX:
    and #$01FC
    sta z:globeViewX
@scrollY:
    sep #$30
    .a8
    lda z:joypadHeld+1
    and #$0C
    bne @verticalHeld
    clc
    rts
@verticalHeld:
    bit #$04
    rep #$20
    .a16
    bne @scrollDown
    lda z:globeViewY
    sec
    sbc #$0004
    and #$01FC
    sta z:globeViewY
    cmp #$01FC
    beq @showLower
    cmp #$0080
    bne @done
    lda z:flatLowerHalf
    lsr a
    bcc @done
@showUpper:
    jsr FlatMap_ShowUpperHalf
@done:
    clc
    rts
@scrollDown:
    lda z:globeViewY
    clc
    adc #$0004
    and #$01FC
    sta z:globeViewY
    beq @showUpper
    cmp #$0180
    bne @return
    lda z:flatLowerHalf
    lsr a
    bcs @done
@showLower:
    jsr FlatMap_ShowLowerHalf
@return:
    clc
    rts

; PPU set-up for the flat map: BGMODE 3 (256-colour BG1).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
FlatMap_InitPpu:
    sep #$30
    .a8
    .i8
    lda #$80
    sta a:VMAIN
    tay
    ldx #$CE
@clearDp:
    stz z:lowDirectPage,x
    dex
    bne @clearDp
    stz a:BG1HOFS
    stz a:BG1HOFS
    stz a:BG1VOFS
    stz a:BG1VOFS
    lda #$03
    sta a:BGMODE
    stz a:CGADSUB
    lda #$78
    sta a:BG1SC
    stz a:BG12NBA
    lda #$01
    sta a:CGWSEL
    lda #$11
    sta a:TM
    lda #$80
    sta a:VMAIN
    stz a:A1B7
    rep #$20
    .a16
    stz z:vramClearWord
    stz a:VMADDL
    stz a:A1TL7
    lda #$1809
    sta a:DMAP7
    lda #$F000
    sta a:DASL7
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
    rep #$30
    .a16
    .i16
    lda #$7800
    sta a:VMADDL
    ldx #$0000
@tilemapLoop:
    stx a:VMDATAL
    inx
    cpx #$03C0
    bcc @tilemapLoop
    ldx #$0000
@tilemapTail:
    stx a:VMDATAL
    inx
    cpx #$0040
    bcc @tilemapTail
    sep #$30
    .a8
    .i8
    ldx #$00
@splitColours:
    lda f:Globe_Gradient,x
    pha
    and #$07
    sta f:flatMapBits012,x
    pla
    pha
    and #$38
    sta f:flatMapBits345,x
    pla
    and #$C0
    lsr a
    lsr a
    sta f:flatMapBits67,x
    inx
    cpx #$C0
    bne @splitColours
    lda #$00
    sta f:flatMapBits012,x
    sta f:flatMapBits345,x
    sta f:flatMapBits67,x
    lda #$F1
    sta a:CGADD
    lda #$FF
    sta a:CGDATA
    sta a:CGDATA
    lda #$1F
    sta a:CGDATA
    stz a:CGDATA
    stz a:CGADD
    stz a:CGDATA
    stz a:CGDATA
    rts

; Scrolls to the lower half of the map.
; Entered with A 16-bit, X/Y 16-bit (traced); ends with bra FlatMap_UploadHalf.
FlatMap_ShowLowerHalf:
    sep #$20
    .a8
    lda #$01
    sta z:flatLowerHalf
    rep #$20
    .a16
    lda #$2000
    bra FlatMap_UploadHalf

; Scrolls to the upper half of the map.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
FlatMap_ShowUpperHalf:
    sep #$20
    .a8
    stz z:flatLowerHalf
    rep #$20
    .a16
    lda #$1000

; Entry: DMA of $1000 bytes from 7F:A to VRAM (channel 7) at the next NMI ($0E = $80
; requests it). In: A = source address in bank $7F (16-bit A).
FlatMap_UploadHalf:
    sta a:A1TL7
    .a16
    lda #$1801
    sta a:DMAP7
    lda #$1000
    sta a:DASL7
    sep #$20
    .a8
    lda #$7F
    sta a:A1B7
    lda #$80
    sta z:flatNmiWait
@waitNmi:
    bit z:flatNmiWait
    bne @waitNmi
    lda #$80
    sta a:VMAIN
    stz a:VMADDL
    stz a:VMADDH
    lda #$80
    sta a:MDMAEN
    lda z:flatLowerHalf
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:BG1VOFS
    stz a:BG1VOFS
    rts

; Renders the whole flat map into VRAM, a block row at a time.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
FlatMap_RenderAll:
    rep #$20
    .a16
    lda #$001E
    sta z:flatBlockRowsLeft
    lda #$0010
    sta z:flatRowVramBase
    stz z:flatRowsUnpacked

; Entry of FlatMap_RenderAll with the block row counter already set: renders the
; rows and uploads each through channel 7 from 7F:0040.
FlatMap_RenderRows:
    sep #$20
    .a8
    lda #$80
    sta a:VMAIN
    lda #$7F
    sta a:A1B7
    rep #$20
    .a16
    lda #$1801
    sta a:DMAP7
    lda #$0040
    sta a:A1TL7
@rowLoop:
    sep #$20
    .a8
    lda #$01
    sta a:WMADDH
    rep #$30
    .a16
    .i16
    lda z:flatRowsUnpacked
    tay
    and #$000F
    xba
    asl a
    clc
    adc #$E000
    sta a:WMADDL
    phb
    rep #$30
    lda #$0B00
    tcd
    jsr WorldMap_UnpackRowAt
    plb
    rep #$30
    lda z:flatRowsUnpacked
    inc a
    sta z:flatRowsUnpacked
    and #$000F
    bne @rowLoop
    jsr FlatMap_RenderBlockRow
    sep #$20
    .a8
    dec z:flatBlockRowsLeft
    bne @rowLoop
    rts

; Renders one row of 8x8 blocks of the flat map from the world map rows.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts.
FlatMap_RenderBlockRow:
    rep #$20
    .a16
    lda z:flatRowsUnpacked
    sec
    sbc z:flatRowVramBase
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:VMADDL
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$10
    .i16
    ldy #$0000
@pixelLoop:
    sep #$20
    lda #$00
    xba
    lda a:.loword(flatRowBuffer),y
    tax
    lda a:.loword(flatMapBits012),x
    sta z:flatBits012Sum
    lda a:.loword(flatMapBits345),x
    sta z:flatBits345Sum
    lda a:.loword(flatMapBits67),x
    sta z:flatBits67Sum
    lda a:.loword(flatRowBuffer+1),y
    tax
    lda a:.loword(flatMapBits012),x
    clc
    adc z:flatBits012Sum
    sta z:flatBits012Sum
    lda a:.loword(flatMapBits345),x
    clc
    adc z:flatBits345Sum
    sta z:flatBits345Sum
    lda a:.loword(flatMapBits67),x
    clc
    adc z:flatBits67Sum
    sta z:flatBits67Sum
    lda a:.loword(flatRowBuffer+512),y
    tax
    lda a:.loword(flatMapBits012),x
    clc
    adc z:flatBits012Sum
    sta z:flatBits012Sum
    lda a:.loword(flatMapBits345),x
    clc
    adc z:flatBits345Sum
    sta z:flatBits345Sum
    lda a:.loword(flatMapBits67),x
    clc
    adc z:flatBits67Sum
    sta z:flatBits67Sum
    lda a:.loword(flatRowBuffer+513),y
    tax
    lda a:.loword(flatMapBits012),x
    clc
    adc z:flatBits012Sum
    lsr a
    lsr a
    sta z:flatPixelColour
    lda a:.loword(flatMapBits345),x
    clc
    adc z:flatBits345Sum
    lsr a
    lsr a
    and #$38
    ora z:flatPixelColour
    sta z:flatPixelColour
    lda a:.loword(flatMapBits67),x
    clc
    adc z:flatBits67Sum
    and #$C0
    ora z:flatPixelColour
    sta z:flatPixelColour
    rep #$20
    .a16
    tya
    and #$0030
    asl a
    asl a
    sta z:flatTileRowOffset
    tya
    xba
    lsr a
    and #$000E
    ora z:flatTileRowOffset
    tax
    sep #$20
    .a8
    lda z:flatPixelColour
    lsr a
    rol a:$0000,x
    lsr a
    rol a:$0001,x
    lsr a
    rol a:$0010,x
    lsr a
    rol a:$0011,x
    lsr a
    rol a:$0020,x
    lsr a
    rol a:$0021,x
    lsr a
    rol a:$0030,x
    lsr a
    rol a:$0031,x
    rep #$20
    .a16
    tya
    clc
    adc #$0400
    cmp #$2000
    bcs @nextColumn
    tay
    brl @pixelLoop
@nextColumn:
    and #$03FF
    inc a
    inc a
    tay
    and #$003F
    bne @testDone
    jsr FlatMap_WaitNmi
    rep #$20
    lda #$0100
    sta f:DASL7
    lda #$0000
    sta f:A1TL7
    sep #$20
    .a8
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
@testDone:
    cpy #$0200
    bcs @done
    brl @pixelLoop
@done:
    plb
    rts

; Requests an NMI and waits for it.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts.
FlatMap_WaitNmi:
    sep #$20
    .a8
    lda #NMI_REQUEST_FRAME
    sta z:flatNmiWait
@wait:
    bit z:flatNmiWait
    bne @wait
    rts

; Builds the flat map: saves VRAM it overwrites, clears it, renders the rows.
; Entered with A 8-bit, X/Y 8-bit (traced); falls through into the next routine.
FlatMap_Build:
    jsr FlatMap_RenderTopRows
    rep #$20
    .a16
    lda #$2000
    jsr FlatMap_SaveVram
    jsr FlatMap_ClearVram
    jsr FlatMap_RenderAll
    rep #$20
    lda #$1000

; Saves the VRAM area used by the flat map so the flight can be restored.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts.
FlatMap_SaveVram:
    sta a:A1TL7
    .a16
    lda #$3981
    sta a:DMAP7
    lda #$1000
    sta a:DASL7
    sep #$20
    .a8
    lda #$7F
    sta a:A1B7
    lda #$80
    sta z:flatNmiWait
@waitNmi:
    bit z:flatNmiWait
    bne @waitNmi
    stz a:VMADDL
    stz a:VMADDH
    lda #$80
    sta a:VMAIN
    lda a:VMDATAHREAD
    lda a:CGDATAREAD
    lda #$80
    sta a:MDMAEN
    rts

; Renders the first block rows (shown while the rest is built).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with brl FlatMap_RenderRows.
FlatMap_RenderTopRows:
    rep #$20
    .a16
    lda #$0002
    sta z:flatBlockRowsLeft
    lda #$01F0
    sta z:flatRowVramBase
    lda #$01E0
    sta z:flatRowsUnpacked
    brl FlatMap_RenderRows

; Clears the VRAM area used by the flat map.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
FlatMap_ClearVram:
    sep #$20
    .a8
    lda #$80
    sta z:flatNmiWait
    sta a:VMAIN
@waitNmi:
    bit z:flatNmiWait
    bne @waitNmi
    rep #$20
    .a16
    stz z:vramClearWord
    stz a:VMADDL
    stz a:A1TL7
    lda #$1809
    sta a:DMAP7
    lda #$1000
    sta a:DASL7
    sep #$20
    .a8
    stz a:A1B7
    lda #$80
    sta a:MDMAEN
    lda #$FF
    sta z:flatFadeEnable
    rts

; Field main loop (entered with jmp; never returns). S = $01FF, sei,
; Screen_ForceBlank, Field_ClearDirectPage, Map_Load, C0:E9F8, Trigger_SetupForMap;
; waits for vblank, NMITIMEN = $B1 (NMI + V/H IRQ + auto pad read), then per frame:
; Field_RunFrame, nmiRequest bit 0 and wait for Field_Nmi to clear it, then
; fieldFramePhase = (fieldFramePhase + 1) mod 5.
; Entered with A 8-bit, X/Y 16-bit (traced); ends with bra @frameLoop.
Field_RunMainLoop:
    rep #$10
    .i16
    ldx #$01FF
    txs
    sei
    jsr Screen_ForceBlank
    jsr Field_ClearDirectPage
    jsr Map_Load
    jsr Party_LoadWeaponGraphics
    jsr Trigger_SetupForMap
    sep #$30
    .a8
    .i8
@waitVblank:
    bit a:RDNMI
    bpl @waitVblank
    bit a:RDNMI
    lda #NMITIMEN_GAME
    sta a:NMITIMEN
    lda #NMI_REQUEST_WAIT
    sta z:nmiRequest
@waitFirstNmi:
    bit z:nmiRequest
    bne @waitFirstNmi
    stz z:fieldFramePhase
    stz z:ram_7E0057
@frameLoop:
    jsr Field_RunFrame
    sep #$20
    lda #NMI_REQUEST_FRAME
    tsb z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    lda z:fieldFramePhase
    inc a
    sta z:fieldFramePhase
    cmp #FIELD_PHASE_COUNT
    bcc @nextFrame
    lda #$00
    sta z:fieldFramePhase
@nextFrame:
    bra @frameLoop

; One field frame, in this order: Dialogue_RunFrame; Event_UpdateFar (while eventState is
; nonzero, only in FIELD_PHASE_EVENT); Oam_BeginFrame; Field_UpdateBg3Scene;
; Screen_UpdateEffects; Layer_AutoScroll; Joy_Poll; Field_ApplyPads; Field_MoveActors;
; Field_UpdateMapChange (may leave the loop); Map_UpdateScrollRequests; TileAnim_Update;
; TileAnim2_Update; PaletteAnim_Update; Party_UpdateFrame; Field_RunPhaseTask;
; Object_DrawAll; Oam_HideUnused. D = 0, DB = 0.
; Entered with A 8-bit, X/Y 16-bit (traced); ends with brl Oam_HideUnused.
Field_RunFrame:
    jsl Dialogue_RunFrame
    sep #$20
    .a8
    lda z:eventState
    beq @noEvent
    lda z:fieldFramePhase
    cmp #FIELD_PHASE_EVENT
    bne @noEvent
    jsl Event_UpdateFar
@noEvent:
    jsr Oam_BeginFrame
    jsr Field_UpdateBg3Scene
    jsr Screen_UpdateEffects
    jsr Layer_AutoScroll
    jsr Joy_Poll
    jsr Field_ApplyPads
    jsr Field_MoveActors
    jsr Field_UpdateMapChange
    jsr Map_UpdateScrollRequests
    jsl TileAnim_Update
    jsl TileAnim2_Update
    jsl PaletteAnim_Update
    jsr Party_UpdateFrame
    jsr Field_RunPhaseTask
    jsr Object_DrawAll
    brl Oam_HideUnused

; Spreads the slower jobs over the FIELD_PHASE_COUNT phases by fieldFramePhase:
; 0 Field_AnimateObjectsGroup1 + Object_SortDrawLists; 1 Field_EndSpellHold +
; Field_AnimateObjectsGroup2; 2 Field_AnimateObjectsGroup3 + Field_HandleMenuButtons;
; 3 Field_AnimateParty; 4 Palette_StepTint (only while paletteAltSource is set) +
; Party_BuildWeaponPiecesSlots12. Each tail is a jmp. D = 0.
; Entered with A 16-bit, X/Y 16-bit (traced); sets 8-bit A.
Field_RunPhaseTask:
    sep #$20
    .a8
    lda z:fieldFramePhase
    beq @animateGroup1
    dec a
    beq @endSpellHold
    dec a
    beq @animateGroup3
    dec a
    beq @animateParty
    lda z:paletteAltSource
    beq @weaponPieces
    jsl Palette_StepTint
@weaponPieces:
    jmp Party_BuildWeaponPiecesSlots12
@animateParty:
    jmp Field_AnimateParty
@animateGroup1:
    jsr Field_AnimateObjectsGroup1
    jmp Object_SortDrawLists
@endSpellHold:
    jsr Field_EndSpellHold
    jmp Field_AnimateObjectsGroup2
@animateGroup3:
    jsr Field_AnimateObjectsGroup3
    jmp Field_HandleMenuButtons

; Phase 1 task: ends the spell hold. partyScriptControl bit 6 is set by the spell code (C1:8BD0,
; (effect kind 8); it is cleared here once no active object (slots 0-5 when
; mapEntityMode bit 7 is set, else slots 0-2) has effectState >= $C0.
; In: D = 0. Out: A 8-bit, X 16-bit changed.
Field_EndSpellHold:
    sep #$20
    .a8
    bit z:partyScriptControl
    bvs @holding
@return:
    rts
@holding:
    rep #$10
    .i16
    ldx #$0A00
    bit z:mapEntityMode
    bmi @slotLoop
    ldx #$0400
@slotLoop:
    lda f:actors+Actor::slotState,x
    beq @nextSlot
    bmi @nextSlot
    lda f:actors+Actor::effectState,x
    cmp #$C0
    bcs @return
@nextSlot:
    rep #$20
    .a16
    txa
    sec
    sbc #$0200
    tax
    sep #$20
    .a8
    bpl @slotLoop
    lda #$40
    trb z:partyScriptControl
    rts

; Menu buttons of each controller, run in phase 2: opens the ring menu
; (Field_OpenRingMenu) or changes the controller's character (Controller_ToggleCharacter).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Field_HandleMenuButtons:
    sep #$30
    .a8
    .i8
    lda f:eventFlags
    bne @debugCombo
    rts
@debugCombo:
    lda z:eventState
    bne @testBlocked
    lda #$10
    trb z:controllerNewButtons
    beq @testBlocked
    eor z:joypadHeld
    eor #$A0
    bne @testBlocked
    inc z:debugComboCount
@testBlocked:
    lda z:screenEffects
    asl a
    asl a
    ora z:mapChangeFlags
    and #$04
    ora z:partyScriptControl
    ora z:mapChangeState
    ora z:eventState
    ora z:bg3SceneState
    beq @controller1
    rts
@controller1:
    ldx #$00
    bit z:joypadHeld+1
    bpl @pad1Menus
    lda #$F7
    trb z:controllerNewButtons
    bra @pad1TestToggle
@pad1Menus:
    lda z:controllerCharMask
    beq @pad1TestToggle
    lda #$04
    trb z:controllerNewButtons
    beq @pad1TestNext
    brl @openRingMenu
@pad1TestNext:
    lda #$40
    trb z:controllerNewButtons
    beq @pad1TestSwitch
    brl @nextCharacterMenu
@pad1TestSwitch:
    lda #$02
    trb z:controllerNewButtons
    beq @pad1TestToggle
    ldy #$00
    brl Controller_SwitchCharacter
@pad1TestToggle:
    lda #$01
    trb z:controllerNewButtons
    beq @controller2
    brl Controller_ToggleCharacter
@controller2:
    ldx #$01
    bit z:joypadHeld+3
    bpl @pad2Menus
    lda #$F7
    trb z:controllerNewButtons+1
    bra @pad2TestToggle
@pad2Menus:
    lda z:controllerCharMask+1
    beq @pad2TestToggle
    lda #$04
    trb z:controllerNewButtons+1
    beq @pad2TestNext
    brl @openRingMenu
@pad2TestNext:
    lda #$40
    trb z:controllerNewButtons+1
    beq @pad2TestSwitch
    brl @nextCharacterMenu
@pad2TestSwitch:
    lda #$02
    trb z:controllerNewButtons+1
    beq @pad2TestToggle
    ldy #$01
    brl Controller_SwitchCharacter
@pad2TestToggle:
    lda #$01
    trb z:controllerNewButtons+1
    beq @controller3
    brl Controller_ToggleCharacter
@controller3:
    ldx #$02
    bit z:joypadHeld+5
    bpl @pad3Menus
    lda #$F7
    trb z:controllerNewButtons+2
    bra @pad3TestToggle
@pad3Menus:
    lda z:controllerCharMask+2
    beq @pad3TestToggle
    lda #$04
    trb z:controllerNewButtons+2
    beq @pad3TestNext
    brl @openRingMenu
@pad3TestNext:
    lda #$40
    trb z:controllerNewButtons+2
    beq @pad3TestSwitch
    brl @nextCharacterMenu
@pad3TestSwitch:
    lda #$02
    trb z:controllerNewButtons+2
    beq @pad3TestToggle
    ldy #$02
    brl Controller_SwitchCharacter
@pad3TestToggle:
    lda #$01
    trb z:controllerNewButtons+2
    beq @done
    brl Controller_ToggleCharacter
@done:
    rts
@openRingMenu:
    lda z:controllerCharMask,x
    and #$06
    xba
    lda #$00
    rep #$30
    .a16
    .i16
    tax
    tay
@toRingMenu:
    brl Field_OpenRingMenu
@nextCharacterMenu:
    jsl Field_SelectNextCharacter
    bcc @toRingMenu
    rts

; Attack button not held for the character with bit A (1, 2, 4): with a charge level
; (attackLevel) falls into Actor_StartAttack ($00 = 0) to release the charged attack;
; otherwise, when the actor is idle (actionKind 0) and chargeGauge is nonzero, clears the
; gauge and the HUD record (Hud_ClearCharacterRecord). Nothing while effectState = $40.
; In: A = character bit, 8-bit A. Out: X = actor offset, index 16-bit.
Character_ReleaseCharge:
    rep #$10
    .i16
    .a8
    and #$06
    xba
    lda #$00
    tax
    lda f:actors+Actor::effectState,x
    cmp #$40
    beq @return
    lda f:actors+Actor::attackLevel,x
    bne @release
    lda f:actors+Actor::actionKind,x
    bne @return
    lda f:actors+Actor::chargeGauge,x
    beq @return
    lda #$00
    sta f:actors+Actor::chargeGauge,x
    brl Hud_ClearCharacterRecord
@return:
    rts
@release:
    stz z:useAiTarget

; Starts a charged attack for actor X when it is idle (effectState, weaponTrailActive, actionKind all zero):
; animKey = $FF, actionKind = $80, +$36 = +$1D = 0, speeds 0, animId from C1:E40E
; (carry = bit 7 of $00 shifted out), then Actor_SetPaletteCycleOn.
; In: X = actor offset (16-bit index), 8-bit A, useAiTarget = $FF from the AI / 0 from the pad
; (Character_ReleaseCharge). DB = 0.
Actor_StartAttack:
    lda f:actors+Actor::effectState,x
    ora f:actors+Actor::weaponTrailActive,x
    ora f:actors+Actor::actionKind,x
    beq @start
    rts
@start:
    .a8
    lda #$FF
    sta f:actors+Actor::animKey,x
    lda #ACTION_CHARGED_ATTACK
    sta f:actors+Actor::actionKind,x
    lda #$00
    sta f:actors+54,x
    sta f:actors+29,x
    sta f:actors+Actor::xSpeed,x
    sta f:actors+Actor::ySpeed,x
    asl z:useAiTarget
    jsl AttackAnim_Choose
    sep #$20
    sta f:actors+Actor::animId,x
    jsr Actor_SetPaletteCycleOn
    rts

; Far entry (jml from Ai_RunAndApplyAction for AI_ACTION_ATTACK): useAiTarget = $FF, DB = 0, then
; Actor_StartAttack. In: X = actor. Returns with rtl.
Actor_StartAttackFar:
    .a8
    lda #$FF
    sta z:useAiTarget
    phb
    lda #$00
    pha
    plb
    jsr Actor_StartAttack
    plb
    rtl

; Far entry (jml from Ai_RunAndApplyAction for AI actions 3 and 6): DB = 0, then
; Actor_StartSwing. In: X = actor. Returns with rtl.
Actor_StartSwingFar:
    phb
    .a8
    lda #$00
    pha
    plb
    jsr Actor_StartSwing
    plb
    rtl

; Uncharged attack for the character with bit A (1, 2, 4): X = actor offset, then
; Actor_StartSwing. Entered with brl from Field_TryTalk when nothing to talk to was found.
; In: 8-bit A. Sets 16-bit index.
Character_StartSwing:
    rep #$10
    .i16
    .a8
    and #$06
    xba
    lda #$00
    tax

; Starts an uncharged attack (actionKind $20) for actor X when actionKind and weaponTrailActive are
; 0: animKey = $FF, +$36 = 0, speeds 0, animId from C1:E40E (status STATUS_PYGMY:
; alternates with frameCounter instead), Actor_SetPaletteCycleOn; then chargeGauge = 1
; (the gauge starts filling), or, when attackRecoveryTimer is set, Hud_ClearCharacterRecord.
; In: X = actor offset, 8-bit A, 16-bit index, DB = 0.
Actor_StartSwing:
    lda f:actors+Actor::actionKind,x
    ora f:actors+Actor::weaponTrailActive,x
    beq @start
    rts
@start:
    .a8
    lda #$FF
    sta f:actors+Actor::animKey,x
    lda #ACTION_SWING
    sta f:actors+Actor::actionKind,x
    lda #$00
    sta f:actors+54,x
    sta f:actors+Actor::xSpeed,x
    sta f:actors+Actor::ySpeed,x
    lda f:actors+Actor::status+1,x
    bit #$02
    beq @chooseAnim
    lda z:frameCounter
    lsr a
    and #$01
    bra @storeAnim
@chooseAnim:
    clc
    jsl AttackAnim_Choose
    sep #$20
@storeAnim:
    sta f:actors+Actor::animId,x
    jsr Actor_SetPaletteCycleOn
    lda f:actors+Actor::attackRecoveryTimer,x
    bne Hud_ClearCharacterRecord
    lda #$01
    sta f:actors+Actor::chargeGauge,x
    rts

; Resets the HUD record of the character in X (hudCharacters + 16 * n).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Hud_ClearCharacterRecord:
    rep #$20
    .a16
    txa
    xba
    asl a
    asl a
    asl a
    tay
    lda #$2817
    sta a:hudCharacters+6,y
    lda #$0000
    sta a:hudCharacters,y
    sta a:hudCharacters+2,y
    sta a:hudCharacters+3,y
    sep #$20
    .a8
    rts

; Character_SetPaletteCycle with carry set and DB = $7E (the attack palette effect).
; In: X = actor. Preserves DB.
Actor_SetPaletteCycleOn:
    phb
    .a8
    lda #$7E
    pha
    plb
    sec
    jsl Character_SetPaletteCycle
    plb
    rts

; C2:AFD0 with DB = $7E: for each character whose status has STATUS_BARREL (and not
; STATUS_DEAD, STATUS_ENGULFED, STATUS_SPACED_OUT) clears it, cancels a running action
; other than $20 and reloads the weapon graphics. Called by Field_TryTalk first.
; Preserves DB; X changed.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Party_ClearBarrelStatus:
    phb
    .a8
    lda #$7E
    pha
    plb
    jsl Party_ClearBarrelStatusFar
    plb
    rts

; Character_ChargeAttack, then 8-bit A. Used by Field_HandleActionButtons for a
; character without a controller whose +$85 is set (the AI asked for a charge).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Character_ChargeAttackA8:
    jsr Character_ChargeAttack
    sep #$20
    .a8
    rts

; Fills the charge gauge of the character with bit A (1, 2, 4) while the attack button is
; held (or the AI asked, +$85). The highest level is weaponLevel for a controlled
; character, aiChargeLevel for an AI one (0: nothing, +$85 cleared). Nothing while
; STATUS_PYGMY, actionKind, weaponTrailActive or attackRecoveryTimer is set. Every other frame (+$1F) chargeGauge
; low byte steps 0-$2C; past $2C the level (high byte) goes up with sound $A8, at the
; highest level the gauge stays full ($00 = 1); sound $A7 every 4 steps (controlled
; characters only, Field_QueueControlledActorSound). attackLevel = level. Updates the
; HUD gauge bytes (hudCharacters + 16 * n) and the two gauge palette colours (BG colours
; 6-7 of the HUD row, or bgPaletteCopy while the dialogue path is active), flashing with
; frameCounter when full. In: A = character bit, 8-bit A. Out: 16-bit A and index.
Character_ChargeAttack:
    rep #$10
    .i16
    ldx #$0000
    txy
    lsr a
    bcs @haveActor
    ldx #$0200
    ldy #$0010
    lsr a
    bcs @haveActor
    ldx #$0400
    ldy #$0020
@haveActor:
    lda f:actors+Actor::controllerMask,x
    beq @aiCharacter
    .a8
    lda #$00
    sta f:actors+133,x
    lda f:actors+Actor::weaponLevel,x
    beq @done
    bne @canCharge
@aiCharacter:
    cpx #$0000
    bne @aiSecond
    lda f:aiChargeLevel
    beq @noCharge
    bne @canCharge
@aiSecond:
    cpx #$0200
    bne @aiThird
    lda f:aiChargeLevel+1
    beq @noCharge
    bne @canCharge
@aiThird:
    lda f:aiChargeLevel+2
    bne @canCharge
@noCharge:
    sta f:actors+133,x
@done:
    rts
@canCharge:
    sta z:chargeMaxLevel
    lda f:actors+Actor::status+1,x
    and #$02
    ora f:actors+Actor::actionKind,x
    ora f:actors+Actor::weaponTrailActive,x
    ora f:actors+Actor::attackRecoveryTimer,x
    bne @done
    lda f:actors+31,x
    dec a
    sta f:actors+31,x
    bmi @step
@drawGauge:
    brl @setPalette
@step:
    stz z:chargeFull
    lda #$01
    sta f:actors+31,x
    lda z:chargeMaxLevel
    xba
    lda #CHARGE_GAUGE_MAX
    rep #$20
    .a16
    cmp f:actors+Actor::chargeGauge,x
    beq @drawGauge
@stepLoop:
    lda f:actors+Actor::chargeGauge,x
    xba
    sta z:chargeLevel
    sta z:chargeLevelBefore
    xba
    sep #$20
    .a8
    inc a
    cmp #CHARGE_GAUGE_MAX+1
    bcc @storeGauge
    lda #SFX_CHARGE_LEVEL
    jsr Field_QueueControlledActorSound
    lda #$00
    xba
    inc a
    sta z:chargeLevel
    cmp z:chargeMaxLevel
    xba
    bcc @storeGauge
    lda #CHARGE_GAUGE_MAX
    inc z:chargeFull
@storeGauge:
    rep #$20
    .a16
    sta f:actors+Actor::chargeGauge,x
    sep #$20
    .a8
    and #$03
    cmp #$01
    bne @noTick
    lda #SFX_CHARGE_TICK
    jsr Field_QueueControlledActorSound
@noTick:
    lda z:chargeSteps
    sta a:WRDIVL
    stz a:WRDIVH
    lda #$09
    sta a:WRDIVB
    lda #$00
    xba
    sta f:actors+Actor::attackLevel,x
    lda z:chargeLevel
    clc
    adc #$18
    sta a:hudCharacters+6,y
    lda f:actors+Actor::weaponLevel,x
    clc
    adc #$28
    sta a:hudCharacters+7,y
    tya
    clc
    adc a:RDDIVL
    phy
    tay
    lda z:chargeLevelBefore
    asl a
    asl a
    asl a
    clc
    adc z:chargeLevelBefore
    adc #$38
    adc a:RDMPYL
    sta a:hudCharacters,y
    xba
    lda z:bgModeShadow
    bit #$04
    bne @hudDone
    bit #$02
    beq @hudDone
    cpx #$0000
    beq @hudDone
    lda #$48
    cpx #$0200
    beq @addRowOffset
    lda #$90
@addRowOffset:
    clc
    adc a:hudCharacters,y
    sta a:hudCharacters,y
@hudDone:
    ply
    xba
    cmp #$40
    bne @stepped
    lda z:chargeMaxLevel
    xba
    lda #CHARGE_GAUGE_MAX
    rep #$20
    .a16
    cmp f:actors+Actor::chargeGauge,x
    beq @stepped
    brl @stepLoop
@stepped:
    sep #$20
    .a8
    lda z:chargeFull
    beq @notFull
    rep #$20
    .a16
    lda f:Pal_HudColours+40
    sta a:hudCharacters+8,y
    sta a:hudCharacters+10,y
    lda f:Pal_HudColours+42
    sta a:hudCharacters+12,y
    sta a:hudCharacters+14,y
    bra @setPalette
@notFull:
    lda z:chargeLevel
    asl a
    asl a
    lsr z:chargeLevel
    rep #$20
    and #$003F
    tax
    bcc @oddStep
    lda f:Pal_HudColours+4,x
    sta a:hudCharacters+8,y
    lda f:Pal_HudColours+6,x
    sta a:hudCharacters+12,y
    lda f:Pal_HudColours,x
    sta a:hudCharacters+10,y
    sta a:hudCharacters+14,y
    bra @setPalette
@oddStep:
    lda f:Pal_HudColours+4,x
    sta a:hudCharacters+10,y
    lda f:Pal_HudColours+6,x
    sta a:hudCharacters+14,y
    lda #$0000
    cpx #$0000
    beq @storeColours
    lda f:Pal_HudColours,x
@storeColours:
    sta a:hudCharacters+8,y
    sta a:hudCharacters+12,y
@setPalette:
    rep #$20
    tya
    lsr a
    tax
    lda z:frameCounter
    lsr a
    bcc @evenFrame
    iny
    iny
    iny
    iny
@evenFrame:
    lda f:dialogueRequests
    and #$0020
    bne @dialoguePalette
    lda a:hudCharacters+8,y
    sta a:bgPaletteShadow+12,x
    lda a:hudCharacters+10,y
    sta a:bgPaletteShadow+14,x
    rts
@dialoguePalette:
    lda a:hudCharacters+8,y
    sta f:bgPaletteCopy+12,x
    lda a:hudCharacters+10,y
    sta f:bgPaletteCopy+14,x
    rts
