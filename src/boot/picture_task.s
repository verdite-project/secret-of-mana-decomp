; boot/picture_task.s
; 7E:964B-7E:991C
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Title_InitTilemapAndPalettes, Pic_CopyTilemapRows

; Picture task set-up: output tile area and tilemap (Pic_InitOutput), Huffman tree
; memory, colour lookup (Pic_InitColours) and the quantisation table.
Pic_BeginDecode:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Pic_InitOutput
    jsr Huff_AllocTree
    jsr Pic_InitColours
    jsr Pic_CopyQuantTable
    plp
    pld
    rts

; Picture task clean-up, the reverse of Pic_BeginDecode.
Pic_EndDecode:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Pic_EndQuantTable
    jsr Pic_FreeColours
    jsr Huff_FreeTree
    jsr Pic_FreeOutput
    plp
    pld
    rts

; Exit routine of the picture task (record 7E:5F12): waits one frame, Pic_EndDecode. RTL.
Pic_TaskExit:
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
    ldx #$0001
    jsr Task_WaitMessage
    jsr Pic_EndDecode
    plb
    plp
    pld
    rtl

; Main of the picture task: builds the Huffman tree from Gfx_TitlePictureStream, opens the
; bit stream after it (state at X = $80), reads the 232-colour palette, builds the
; nearest-colour lookup and uploads the palette, tells its creator (message type 2) and
; waits for the reply, decodes the picture (Pic_Decode), reports again (type 4), waits for
; the reply and cleans up. RTL.
Pic_TaskMain:
@leafCount = $01                        ; node count + 1 (high byte of the stream's first word + 1)
@parentTaskId = $03                     ; read as a word; only the low byte counts
@streamHeader = $04                     ; first word of the stream (Huff_BuildTree); not read back
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0005
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    jsr Task_GetParentId
    sta z:@parentTaskId
    jsr Pic_BeginDecode
    ldx #.loword(Gfx_TitlePictureStream)
    lda #^Gfx_TitlePictureStream
    jsr Huff_BuildTree
    sta z:@streamHeader
    xba
    and #$00FF
    inc a
    sta z:@leafCount
    asl a
    clc
    adc z:@leafCount
    clc
    adc #.loword(Gfx_TitlePictureStream)
    tay
    lda #^Gfx_TitlePictureStream
    ldx #$0080
    jsr Huff_InitStream
    ldy #$00E8
    jsr Pic_ReadPalette
    jsr Pic_BuildLookup
    jsr Pic_UploadPalette
    jsr Msg_Alloc
    lda #$0002
    sta a:MsgRecord::payload,x
    lda z:@parentTaskId
    jsr Msg_Send
    jsr Msg_Receive
    jsr Msg_Free
    lda z:@parentTaskId
    ldx #$0080
    jsr Pic_Decode
    jsr Msg_Alloc
    lda #$0004
    sta a:MsgRecord::payload,x
    lda z:@parentTaskId
    jsr Msg_Send
    jsr Msg_Receive
    jsr Msg_Free
    jsr Pic_EndDecode
    plb
    tsc
    clc
    adc #$0005
    tcs
    plp
    pld
    rtl

; In: X = tilemap. Copies $C0 bytes from 7E:5000 into the tilemap, allocates 8
; palettes and loads the last one from 7E:5140. Called by Title_LoadGraphics.
Title_InitTilemapAndPalettes:
@palettesLeft = $01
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
    ldy #$00C0
    phy
    lda #$7E
    pha
    ldy #$5000
    phy
    lda #$7F
    pha
    phx
    jsr Util_CopyFar
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    sep #$20
    .a8
    lda #$08
    sta z:@palettesLeft
@paletteLoop:
    lda #$08
    jsr Pal_Alloc
    dec z:@palettesLeft
    bne @paletteLoop
    phx
    lda #$7E
    ldy #$5140
    xba
    lda #$87
    jsr Pal_Load
    plx
    jsr Pal_Upload
    plb
    pla
    pla
    plp
    pld
    rts

; In: X = address in bank $7F. Copies the $100 bytes at 7E:50C0 there (the bottom rows of
; the picture's tilemap).
Pic_CopyTilemapRows:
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
    ldy #$0100
    phy
    lda #$7E
    pha
    ldy #$50C0
    phy
    lda #$7F
    pha
    phx
    jsr Util_CopyFar
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    sep #$20
    .a8
    plb
    pla
    pla
    plp
    pld
    rts

; Positions the group's 9 sprite objects: frame (z:$01) selects a 9-entry list of 2-byte
; pieces at 7E:5F26 (6-bit y/x offsets plus flip bits, XORed with z:$00) added to the
; group's y (z:$07) and x (z:$0A). Runs on the Flyer task's direct page (Task_SetDirectPage).
Flyer_PlaceObjects:
    php
    rep #$20
    .a16
    lda z:$01
    and #$00FF
    asl a
    tax
    lda f:$7E5F26,x
    tay
    .i16
    ldx #$0000
    lda #$0009
    sta z:$20
@pieceLoop:
    stx z:$22
    lda z:$0C,x
    tyx
    tay
    lda f:$7E5F26,x
    and #$003F
    clc
    adc z:$07
    sta a:SprObject::yPos,y
    sep #$20
    .a8
    lda f:$7E5F26,x
    inx
    eor f:$7E5F26,x
    eor z:$00
    and #$C0
    sta a:SprObject::flags,y
    rep #$20
    .a16
    lda f:$7E5F26,x
    inx
    and #$003F
    clc
    adc z:$0A
    sta a:SprObject::xPos,y
    phx
    tyx
    jsr Spr_Update
    ply
    ldx z:$22
    inx
    inx
    dec z:$20
    bne @pieceLoop
    plp
    rts

; Frees the group's 9 sprite objects (z:$0C-$1D of the Flyer task's direct page).
Flyer_FreeObjects:
    php
    sep #$20
    .a8
    .i16
    ldy #$0000
    lda #$09
    sta z:$01
@freeLoop:
    phy
    ldx z:$0C,y
    jsr Spr_Free
    ply
    iny
    iny
    dec z:$01
    bne @freeLoop
    plp
    rts

; Creates the 9 sprite objects of a group (type 1, palette 7, tiles $F2-$F0 then $BF-$BA)
; and starts it right of the screen (x $100, y $20-$5F) with a random velocity: y -0.5..0,
; x -4..-2 pixels per frame (8.8 fixed point in z:$02-$03 and z:$04-$05). D = task page.
Flyer_Init:
    php
    sep #$20
    .a8
    .i16
    ldy #$0012
    lda #$09
    sta z:$20
    lda #$F3
    sta z:$22
@objectLoop:
    phy
    lda #$01
    jsr Spr_Alloc
    lda z:$22
    dec a
    sta a:SprObject::tile,x
    cmp #$F0
    bne @storeTile
    lda #$C0
@storeTile:
    sta z:$22
    lda #$07
    sta a:SprObject::palette,x
    ply
    dey
    dey
    stx z:$0C,y
    dec z:$20
    bne @objectLoop
    stz z:$06
    stz z:$09
    stz z:$00
    stz z:$01
    lda #$80
    jsr Rng_Below
    ora #$80
    sta z:$02
    lda #$FF
    sta z:$03
    lda #$00
    jsr Rng_Below
    sta z:$04
    lda #$02
    jsr Rng_Below
    clc
    adc #$FC
    sta z:$05
    lda #$40
    jsr Rng_Below
    rep #$20
    .a16
    and #$00FF
    clc
    adc #$0020
    sta z:$07
    lda #$0100
    sta z:$0A
    plp
    rts

; Places the group, then moves it by its velocity: y (24-bit at z:$06-$08) += z:$02-$03,
; x (z:$09-$0B) += z:$04-$05, both sign-extended. D = the Flyer task's page.
Flyer_Move:
    php
    sep #$20
    .a8
    jsr Flyer_PlaceObjects
    lda z:$02
    clc
    adc z:$06
    sta z:$06
    lda z:$03
    adc z:$07
    sta z:$07
    lda z:$03
    and #$80
    beq @addYPosHigh
    lda #$FF
@addYPosHigh:
    adc z:$08
    sta z:$08
    lda z:$04
    clc
    adc z:$09
    sta z:$09
    lda z:$05
    adc z:$0A
    sta z:$0A
    lda z:$05
    and #$80
    beq @addXPosHigh
    lda #$FF
@addXPosHigh:
    adc z:$0B
    sta z:$0B
    plp
    rts

; Main of task record 7E:5F1C (ten at a time from Title_StartFlyers): on its own direct page,
; waits a random 0-255 frames, creates a 9-piece sprite group and moves it every other
; frame, stepping its frame 0-9 every 4 moves, until it is past the left edge (x < -$28);
; then frees it and sends its creator a message. RTL.
Flyer_TaskMain:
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
    rep #$20
    .a16
    jsr Task_SetDirectPage
    lda #$0000
    jsr Rng_Below
    tax
    jsr Task_WaitMessage
    jsr Flyer_Init
    stz z:$1E
@moveLoop:
    jsr Flyer_Move
    ldx #$0002
    jsr Task_WaitMessage
    lda z:$1E
    inc a
    sta z:$1E
    and #$0003
    bne @checkAbove
    sep #$20
    .a8
    lda z:$01
    inc a
    cmp #$0A
    bcc @storeFrame
    lda #$00
@storeFrame:
    sta z:$01
    rep #$20
    .a16
@checkAbove:
    lda z:$0A
    clc
    adc #$0028
    and #$8000
    beq @moveLoop
    jsr Flyer_FreeObjects
    jsr Task_GetParentId
    pha
    jsr Msg_Alloc
    pla
    jsr Msg_Send
    plb
    plp
    pld
    rtl

; Exit routine of task 7E:5F1C: frees the sprite group. RTL.
Flyer_TaskExit:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Task_SetDirectPage
    jsr Flyer_FreeObjects
    plp
    pld
    rtl
