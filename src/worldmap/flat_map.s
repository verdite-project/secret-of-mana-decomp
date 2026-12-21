; worldmap/flat_map.s
; C0:ABB3-C0:B03F  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export FlatMap_Show

; World overview, flat map (BGMODE 3), from Globe_Run: blank, pushes the 3 NMI vector bytes,
; FlatMap_InitPpu, marker sprites, the unpacker, globeViewX/Y = flight position / 8, installs
; FlatMap_Nmi, flatBrightness = 0 with target 15, waits for a vblank edge, NMITIMEN = $81,
; FlatMap_Build; shows the lower half when globeViewY >= $180; then jmp FlatMap_Run.
; Entered with A 8-bit, X/Y 8-bit (traced).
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
    jsl WorldMap_InitMarkerSprites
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
    lda #NMITIMEN_JOYPAD|NMITIMEN_NMI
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

; Flat map NMI: frameCounter's low byte + 1 (8-bit inc); a fade step (FlatMap_NmiFade) when flatNmiWait & flatFadeEnable
; is nonzero with bit 7 clear; then flatNmiWait = 0. Saves A and DB; DB = 0 inside.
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

; NMI part: flatBrightness one step towards flatFadeTarget, written to INIDISP.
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

; Flat map main loop: per frame waits for the NMI (flatNmiWait = 1), FlatMap_UploadMarkerOam,
; FlatMap_HandleInput. L (A = 1): restores the saved NMI vector bytes and jumps to Globe_Show;
; B (A = 0): restores them and returns with rts to the caller of Globe_Show.
; Entered with A 8-bit, X/Y 8-bit (traced).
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

; Flat map input (WorldMap_PollLeaderPads). L: carry set, A = 1; B: carry set, A = 0. Otherwise carry
; clear, after Left/Right moving globeViewX by 4 and Up/Down globeViewY by 4 (& $1FC), switching
; to the lower half (FlatMap_ShowLowerHalf) going up past 0 or down to $180, and to the upper half
; going down past $1FC or up to $80 (at $180 and $80 only when the other half is shown; the
; wraps past 0 / $1FC switch without that test).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
FlatMap_HandleInput:
    jsr WorldMap_PollLeaderPads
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
    and #.hibyte(JOY_RIGHT|JOY_LEFT)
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
    and #.hibyte(JOY_DOWN|JOY_UP)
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

; PPU set-up for the flat map: BGMODE 3 (256-colour BG1), BG1SC $78, BG12NBA 0, CGWSEL 1, TM $11,
; BG1 scroll 0; clears direct page $01-$CE and VRAM ($F000 bytes from the zero word
; vramClearWord); tilemap at $7800 = tile numbers 0-$3BF then 0-$3F; splits each Globe_Gradient
; colour byte into flatMapBits012 / flatMapBits345 / flatMapBits67 (192 entries and a 0); colour
; $F1 white, $F2 red ($001F), colour 0 black.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
FlatMap_InitPpu:
    sep #$30
    .a8
    .i8
    lda #VMAIN_INCREMENT_HIGH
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
    lda #CGWSEL_DIRECT_COLOUR
    sta a:CGWSEL
    lda #LAYER_BG1|LAYER_OBJ
    sta a:TM
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    stz a:A1B7
    rep #$20
    .a16
    stz z:vramClearWord
    stz a:VMADDL
    stz a:A1TL7
    lda #DMAP_2REGS|DMAP_FIXED | (<VMDATAL << 8)
    sta a:DMAP7
    lda #$F000
    sta a:DASL7
    sep #$20
    .a8
    lda #DMA_CH7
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

; Shows the lower half of the map: flatLowerHalf = 1, then FlatMap_UploadHalf from 7F:2000.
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

; Shows the upper half of the map: flatLowerHalf = 0, then FlatMap_UploadHalf from 7F:1000.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
FlatMap_ShowUpperHalf:
    sep #$20
    .a8
    stz z:flatLowerHalf
    rep #$20
    .a16
    lda #$1000

; Entry: sets flatNmiWait = $80 and waits for the NMI to clear it (bit 7 also skips the fade
; step), then DMAs $1000 bytes from 7F:A to VRAM $0000 (channel 7) and sets BG1VOFS =
; flatLowerHalf * 32. In: A (16-bit) = source address in bank $7F.
FlatMap_UploadHalf:
    sta a:A1TL7
    .a16
    lda #DMAP_2REGS | (<VMDATAL << 8)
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
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    stz a:VMADDL
    stz a:VMADDH
    lda #DMA_CH7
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

; Renders map rows 0-$1DF of the flat map: 30 block rows (flatBlockRowsLeft), each 16 world map
; rows unpacked into flatRowBuffer (WorldMap_UnpackRowAt) and then drawn by
; FlatMap_RenderBlockRow; flatRowVramBase = $10 so the first lands at VRAM $0000.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
FlatMap_RenderAll:
    rep #$20
    .a16
    lda #$001E
    sta z:flatBlockRowsLeft
    lda #$0010
    sta z:flatRowVramBase
    stz z:flatRowsUnpacked

; Entry of FlatMap_RenderAll with flatBlockRowsLeft / flatRowVramBase / flatRowsUnpacked already
; set: VMAIN $80, DMA channel 7 to VMDATA from bank $7F (FlatMap_RenderBlockRow sets source and
; size of each upload), then the row loop.
FlatMap_RenderRows:
    sep #$20
    .a8
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    lda #$7F
    sta a:A1B7
    rep #$20
    .a16
    lda #DMAP_2REGS | (<VMDATAL << 8)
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

; Renders one block row (8 pixel rows of 256) of the flat map from the 16 unpacked map rows in
; flatRowBuffer: each pixel averages a 2 x 2 group of map cells (the colour split into
; flatMapBits012 / 345 / 67, summed, divided by 4) and is rotated into 8bpp tile bitplanes at
; 7F:0000; after every 4 tiles waits for the NMI (FlatMap_WaitNmi) and DMAs those $100 bytes to
; VRAM at (flatRowsUnpacked - flatRowVramBase) * 64 onwards. DB = $7F inside.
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
    lda #DMA_CH7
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

; Sets flatNmiWait = 1 and waits for the NMI to clear it (with flatFadeEnable a fade step runs).
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts, 8-bit A.
FlatMap_WaitNmi:
    sep #$20
    .a8
    lda #$01
    sta z:flatNmiWait
@wait:
    bit z:flatNmiWait
    bne @wait
    rts

; Builds the flat map: renders map rows $1E0-$1FF into VRAM words $0000-$07FF
; (FlatMap_RenderTopRows) and copies them to 7F:2000 (FlatMap_SaveVram), clears that VRAM
; (FlatMap_ClearVram, which also enables the fade), renders rows 0-$1DF (FlatMap_RenderAll), then
; falls through into FlatMap_SaveVram with A = $1000 (VRAM words $0000-$07FF to 7F:1000).
; FlatMap_UploadHalf later puts one of the two copies back.
; Entered with A 8-bit, X/Y 8-bit (traced).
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

; Copies VRAM words $0000-$07FF ($1000 bytes, read through VMDATALREAD/HREAD by DMA channel 7) to
; 7F:A, after waiting for the NMI (flatNmiWait = $80). In: A (16-bit) = destination address.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts, 8-bit A.
FlatMap_SaveVram:
    sta a:A1TL7
    .a16
    lda #DMAP_2REGS|DMAP_B_TO_A | (<VMDATALREAD << 8)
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
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    lda a:VMDATAHREAD
    lda a:CGDATAREAD
    lda #DMA_CH7
    sta a:MDMAEN
    rts

; Renders the two block rows of map rows $1E0-$1FF (flatRowVramBase $1F0, so they land at VRAM
; $0000) through FlatMap_RenderRows.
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

; Waits for the NMI (flatNmiWait = $80), clears VRAM words $0000-$07FF by DMA from the zero word
; vramClearWord, and sets flatFadeEnable = $FF (the NMI fade steps from then on).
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
    lda #DMAP_2REGS|DMAP_FIXED | (<VMDATAL << 8)
    sta a:DMAP7
    lda #$1000
    sta a:DASL7
    sep #$20
    .a8
    stz a:A1B7
    lda #DMA_CH7
    sta a:MDMAEN
    lda #$FF
    sta z:flatFadeEnable
    rts
