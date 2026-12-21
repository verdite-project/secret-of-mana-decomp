; boot/alt_scene.s
; 7E:B949-7E:BB67
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

; Main of task record 7E:601E (started by AltSeq_Init): builds the scene and animates
; it for ever (AltScene_Run does not return).
AltScene_TaskMain:
@scene = $01                            ; AltScene record
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    jsr AltScene_Create
    stx z:@scene
    ldx z:@scene
    jsr AltScene_Run
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rtl

; Exit routine of task 7E:601E: does nothing. RTL.
AltScene_TaskExit:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    plb
    plp
    pld
    rtl

; Loads the background (AltScene_LoadBackground), allocates the 24-byte scene record
; (+0 nine sprite objects, +$12 frame, +$14 frames to wait, +$16 palette) and creates
; its 9 sprite objects with the palette from 7E:5180 at the positions in
; altSceneSpritePos (y + $86, x + $60). Out: X = record. A is not loaded for Spr_Alloc: the
; type is 9 for the first object and the low byte of the previous object's address after.
AltScene_Create:
@spritesLeft = $01
@scene = $03                            ; AltScene record (Mem_AllocFilled)
@palette = $05                          ; Pal_Upload result
@positionIndex = $07                    ; into the table at 7E:6028, 2 bytes per sprite
@spriteSlot = $09                       ; scene + 2 * sprite: the AltScene::sprites entry
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$000A
    tcd
    tcs
    sep #$20
    .a8
    jsr AltScene_LoadBackground
    ldx #$0018
    lda #$00
    jsr Mem_AllocFilled
    stx z:@scene
    lda #$08
    jsr Pal_Alloc
    phx
    lda #$7E
    xba
    lda #$1E
    ldy #$5180
    jsr Pal_Load
    plx
    jsr Pal_Upload
    ldx z:@scene
    sta a:AltScene::palette,x
    sta z:@palette
    lda #$09
    sta z:@spritesLeft
    stz z:@positionIndex
    stz z:@positionIndex+1
@spriteLoop:
    stx z:@spriteSlot
    jsr Spr_Alloc
    lda z:@palette
    sta a:SprObject::palette,x
    stz a:SprObject::yPos+1,x
    txy
    ldx z:@positionIndex
    lda f:altSceneSpritePos,x
    inx
    clc
    adc #$86
    sta a:SprObject::yPos,y
    lda f:altSceneSpritePos,x
    rep #$20
    .a16
    and #$00FF
    inx
    clc
    adc #$0060
    sta a:SprObject::xPos,y
    stx z:@positionIndex
    ldx z:@spriteSlot
    tya
    sta a:AltScene::sprites,x
    inx
    inx
    sep #$20
    .a8
    dec z:@spritesLeft
    bne @spriteLoop
    ldx z:@scene
    rep #$20
    .a16
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; In: X = scene record. Endless: AltScene_Animate, then wait +$14 frames.
AltScene_Run:
@scene = $01                            ; X at entry
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    stx z:@scene
@frameLoop:
    ldx z:@scene
    jsr AltScene_Animate
    ldx z:@scene
    ldy a:AltScene::waitFrames,x
    tyx
    jsr Task_WaitMessage
    bra @frameLoop
@unreachedExit:
    pla
    pla
    plp
    pld
    rts

; Steps the scene's frame 0-3; after the last it goes back to 0 and picks a wait of 8
; (one time in 4) or 16 frames. Object n gets tile altSceneFrameTiles[frame] + n.
AltScene_Animate:
@spritesLeft = $01
@scene = $03                            ; X at entry
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:@scene
    lda a:AltScene::frame,x
    inc a
    cmp #$0004
    bcc @storeFrame
    lda #$0004
    jsr Rng_Below
    tax
    beq @storeWait
    lda #$0008
@storeWait:
    clc
    adc #$0008
    ldx z:@scene
    sta a:AltScene::waitFrames,x
    lda #$0000
@storeFrame:
    sta a:AltScene::frame,x
    tax
    lda #$0009
    sta z:@spritesLeft
    lda f:altSceneFrameTiles,x
    and #$00FF
    ldx z:@scene
@spriteLoop:
    ldy a:AltScene::sprites,x
    sta a:SprObject::tile,y
    phx
    pha
    tyx
    jsr Spr_Update
    pla
    plx
    inc a
    inx
    inx
    dec z:@spritesLeft
    bne @spriteLoop
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Background of the alternative scene: a BG3 2bpp tile area of $200 tiles filled from
; 7E:2000-3FFF, colours 1-3 of a BG palette from 7E:5150, and a 64x32 BG3 tilemap whose
; first 14 rows count up 16 tiles per row (left half; the right half the same tiles + $100),
; the rest $210F; uploads it and queues BG3VOFS = $FFC8, BG3HOFS = 0.
AltScene_LoadBackground:
@rowsLeft = $01
@tilemap = $03                          ; Tmap_Alloc buffer
@tileEntry = $05                        ; next tilemap word: attribute | tile number
@tileVram = $07                         ; Tile_AllocArea
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    lda #$0049
    ldx #$0200
    jsr Tile_AllocArea
    stx z:@tileVram
    lda #$0001
    jsr Dma_AllocRequest
    lda z:@tileVram
    sta a:DmaRequest::dest,x
    lda #$2000
    sta a:DmaRequest::source,x
    lda #$1000
    sta a:DmaRequest::byteCount,x
    sep #$20
    .a8
    lda #$7E
    sta a:DmaRequest::source+2,x
    rep #$20
    .a16
    jsr Dma_Submit
    lda #$0001
    jsr Dma_AllocRequest
    lda z:@tileVram
    clc
    adc #$0800
    sta a:DmaRequest::dest,x
    lda #$3000
    sta a:DmaRequest::source,x
    lda #$1000
    sta a:DmaRequest::byteCount,x
    sep #$20
    .a8
    lda #$7E
    sta a:DmaRequest::source+2,x
    jsr Dma_Submit
    lda #$00
    jsr Pal_Alloc
    phx
    lda #$7E
    xba
    lda #$12
    ldy #$5150
    jsr Pal_Load
    plx
    jsr Pal_Upload
    asl a
    asl a
    ora #$20
    xba
    lda #$00
    rep #$20
    .a16
    sta z:@tileEntry
    lda #$0019
    jsr Tmap_Alloc
    stx z:@tilemap
    lda #$000E
    sta z:@rowsLeft
@rowLoop:
    ldy #$0010
    lda z:@tileEntry
@tileLoop:
    sta a:$0000,x
    eor #$0100
    sta a:$0020,x
    eor #$0100
    inx
    inx
    inc a
    dey
    bne @tileLoop
    sta z:@tileEntry
    clc
    txa
    adc #$0020
    tax
    dec z:@rowsLeft
    bne @rowLoop
    ldy #$0640
    lda #$210F
@fillLoop:
    sta a:$0000,x
    inx
    inx
    dey
    bne @fillLoop
    ldx z:@tilemap
    jsr Tmap_Upload
    lda #<BG3VOFS
    jsr Ppu_BeginWrite
    lda #$FFC8
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #<BG3HOFS
    jsr Ppu_BeginWrite
    lda #$0000
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts
