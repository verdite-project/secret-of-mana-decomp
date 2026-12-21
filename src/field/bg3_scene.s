; field/bg3_scene.s
; C0:A462-C0:A5CC  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Field_UpdateBg3Scene

; BG3 picture overlay, run every field frame by Field_RunFrame; state in bg3SceneState, which
; Map_Load sets from mapChangeFlags & 3 (0 = off). While it is nonzero the pads, the AI
; (Actor_RunAiIfIdle, Actor_UpdateCombatIfActive) and Entity_SpawnScrolledIn are held. States 1-2
; scroll BG3 (bg3ScrollX) by +8 a frame and expose the picture column by column; the scroll
; wrapping to 0 moves to the next state. At scroll $C0 (24 columns shown): state 1 draws the
; column and jumps to Field_ShiftPartyAndPanCamera; state 2 ends: state 0, BG colours 1-15
; cleared in bgPaletteShadow and bgPaletteCopy, colours 2-3 from Pal_HudColours, waits for the
; NMI, BG3 scroll 0, BG3SC = $58. States 3-4 scroll by -8; reaching 0 in state 3 moves to
; state 4 with mapChangeState = MAP_STATE_FLIGHT, doorMode = 0 and Fade_Out; reaching 0 in state
; 4 ends (state 0). Every other path ends in Field_DrawBg3SceneColumn (branch, or falling
; through into it after Fade_Out).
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

; Draws the BG3 picture column that the scroll in bg3ScrollX has just exposed into the buffer
; bg3SceneColumn (7F:FF00) and sets bg3SceneVram = $5D00 + VRAM column; Field_NmiUploadHudAndTiles uploads
; $18 bytes from there, 12 tilemap words (VMAIN $81, a vertical strip), while bg3SceneState is
; nonzero: it writes only DASL7, and DASH7 is 0 there (the OAM DMA on channel 7 earlier in
; Field_Nmi leaves the count at 0, Map_UploadTilemapStrips only clears DASH7), so tile rows
; 12-17 never reach VRAM. The picture is 24 columns by 12 rows. Built: 18 tile low bytes (buffer
; bytes 0, 2 .. $22) and 12 attribute bytes (bytes 1, 3 .. $17). Tile bytes from Bg3Scene_PictureTiles
; (24 bytes a row, $20 added, >= $80 = blank tile $20): the loop runs 18 rows over the 12-row table, so
; the low bytes of rows 12-17 are read out of Bg3Scene_PictureAttrs, which follows it; attribute nibbles from
; Bg3Scene_PictureAttrs (12 bytes a row, two columns a byte) for rows 0-11 only; state 2,
; state 4 and columns >= 24 are cleared (18 zero words). In odd states also sets the BG3 V scroll
; (bg3ScrollY) from the H scroll (a rise and fall).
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
    cmp #BG3_SCENE_SCROLL_OUT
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
    sta f:bg3SceneColumn,x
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
    sta a:.loword(bg3SceneColumn),y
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
    sta a:.loword(bg3SceneColumn),y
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
