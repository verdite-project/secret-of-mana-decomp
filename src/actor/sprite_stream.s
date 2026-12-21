; actor/sprite_stream.s
; C1:950D-C1:A185  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Sprite_StreamTiles

; Field NMI part: streams this frame's sprite tiles to VRAM with DMA channels 4-7 (D = $4300, mode
; $1801, VMAIN $80). fieldFramePhase (0-4) picks the handler: objects (three groups), characters
; or character effects, from the 9-object table when mapEntityMode is 0, else the 3-object table
; (alternate table while objectSetupMode bit 7). Every handler restores D and returns with RTL.
Sprite_StreamTiles:
    rep #$20
    .a16
    sep #$10
    .i8
    phd
    lda #$4300
    tcd
    ldx #$00
    stx z:<DASH4
    stx z:<DASH5
    stx z:<DASH6
    stx z:<DASH7
    lda #DMAP_2REGS | (<VMDATAL << 8)
    sta z:<DMAP4
    sta z:<DMAP5
    sta z:<DMAP6
    sta z:<DMAP7
    ldx #VMAIN_INCREMENT_HIGH
    stx a:VMAIN
    lda a:fieldFramePhase
    asl a
    tax
    ldy a:mapEntityMode
    bne @threeObjects
    jmp (.loword(Sprite_StreamHandlers9Objects),x)
@threeObjects:
    ldy a:objectSetupMode
    bpl @normalThree
    jmp (.loword(Sprite_StreamHandlers3ObjectsAlt),x)
@normalThree:
    jmp (.loword(Sprite_StreamHandlers3Objects),x)

; Handlers for 3-object maps.
Sprite_StreamHandlers3Objects:
    .addr .loword(Sprite_StreamObject3Tiles)
    .addr .loword(Sprite_StreamObject4Tiles)
    .addr .loword(Sprite_StreamObject5Tiles)
    .addr .loword(Sprite_StreamCharacterTiles)
    .addr .loword(Sprite_StreamCharacterEffectTiles)

; Handlers for 3-object maps, alternate mode (objectSetupMode bit 7).
Sprite_StreamHandlers3ObjectsAlt:
    .addr .loword(Sprite_StreamAltObject3)
    .addr .loword(Sprite_StreamAltObject4)
    .addr .loword(Sprite_StreamAltObject5)
    .addr .loword(Sprite_StreamCharacterTiles)
    .addr .loword(Sprite_StreamCharacterEffectTiles)

; Handlers for 9-object maps.
Sprite_StreamHandlers9Objects:
    .addr .loword(Sprite_StreamObjects3To5Tiles)
    .addr .loword(Sprite_StreamObjects6To8Tiles)
    .addr .loword(Sprite_StreamObjects9To11Tiles)
    .addr .loword(Sprite_StreamCharacterTiles)
    .addr .loword(Sprite_StreamCharacterEffectTiles)

; Alternate mode, object 3: X = $0600, bra Sprite_StreamAltObject.
Sprite_StreamAltObject3:
    rep #$10
    .i16
    ldx #$0600
    bra Sprite_StreamAltObject

; Alternate mode, object 4: X = $0800, bra Sprite_StreamAltObject.
Sprite_StreamAltObject4:
    rep #$10
    .i16
    ldx #$0800
    bra Sprite_StreamAltObject

; Alternate mode, object 5: X = $0A00, falls into Sprite_StreamAltObject.
Sprite_StreamAltObject5:
    rep #$10
    .i16
    ldx #$0A00

; Alternate-mode body for object X: effectState 0 (or positive with weaponTrailActive clear) ->
; restores D and Setup_UploadVramFar, RTL. Negative effectState -> that object's
; Sprite_StreamObjectNEffectTiles (brl). Positive with weaponTrailActive set -> clears it, runs
; Setup_UploadVramFar, then the effect tiles.
Sprite_StreamAltObject:
    sep #$20
    .a8
    lda f:actors+Actor::effectState,x
    beq @upload
    bmi @streamEffect
    lda f:actors+Actor::weaponTrailActive,x
    beq @upload
    lda #$00
    sta f:actors+Actor::weaponTrailActive,x
    phx
    jsl Setup_UploadVramFar
    plx
@streamEffect:
    .i16
    cpx #3*.sizeof(Actor)
    beq @object3
    cpx #$0800
    beq @object4
    rep #$20
    .a16
    sep #$10
    .i8
    brl Sprite_StreamObject5EffectTiles
@object4:
    rep #$20
    sep #$10
    brl Sprite_StreamObject4EffectTiles
@object3:
    rep #$20
    sep #$10
    brl Sprite_StreamObject3EffectTiles
@upload:
    pld
    rep #$30
    .i16
    jsl Setup_UploadVramFar
    rtl

; Streams the characters' frame tiles and character 0's effect tiles from tileStreamList (each
; DMA pair: 4 tiles of $20 bytes to a row and the row below, i.e. two 16x16 pieces; the A1B stores
; also set DASL = $20). Characters 0-2: framePieceCount pieces (up to 4) at VRAM $7C00/$7C80/$7E00
; from bank tileBank. Character 0 effect: effectPieceCount pieces (up to 10) at $7440-$7640 from bank
; $7E. When the low byte of trailRestream (raised by WeaponTrail_Start) is set, it is cleared and the
; fifth pair (pieces 9-10, where WeaponTrail_LoadTiles puts the trail's tile words) is streamed, whatever the piece count; with a count of 0 the channel banks are not set first (TAX with 8-bit X tests only that byte; X = 4 is unused).
; Restores D. RTL.
Sprite_StreamCharacterTiles:
    lda f:actors+Actor::framePieceCount
    tax
    bne @streamChar0
    brl @testChar1
@streamChar0:
    .a16
    lda #$7C00
    sta a:VMADDL
    lda a:tileStreamList
    sta z:<A1TL4
    lda a:tileStreamList+2
    sta z:<A1TL5
    lda a:tileStreamList+8
    sta z:<A1TL6
    lda a:tileStreamList+10
    sta z:<A1TL7
    lda f:actors+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7D00
    sta a:VMADDL
    lda a:tileStreamList+4
    sta z:<A1TL4
    lda a:tileStreamList+6
    sta z:<A1TL5
    lda a:tileStreamList+12
    sta z:<A1TL6
    lda a:tileStreamList+14
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @testChar1
    dex
    beq @testChar1
    lda #$7C40
    sta a:VMADDL
    lda a:tileStreamList+16
    sta z:<A1TL4
    lda a:tileStreamList+18
    sta z:<A1TL5
    lda a:tileStreamList+24
    sta z:<A1TL6
    lda a:tileStreamList+26
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7D40
    sta a:VMADDL
    lda a:tileStreamList+20
    sta z:<A1TL4
    lda a:tileStreamList+22
    sta z:<A1TL5
    lda a:tileStreamList+28
    sta z:<A1TL6
    lda a:tileStreamList+30
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@testChar1:
    lda f:actors+1*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @streamChar1
    brl @testChar2
@streamChar1:
    lda #$7C80
    sta a:VMADDL
    lda a:tileStreamList+32
    sta z:<A1TL4
    lda a:tileStreamList+34
    sta z:<A1TL5
    lda a:tileStreamList+40
    sta z:<A1TL6
    lda a:tileStreamList+42
    sta z:<A1TL7
    lda f:actors+1*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7D80
    sta a:VMADDL
    lda a:tileStreamList+36
    sta z:<A1TL4
    lda a:tileStreamList+38
    sta z:<A1TL5
    lda a:tileStreamList+44
    sta z:<A1TL6
    lda a:tileStreamList+46
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @testChar2
    dex
    beq @testChar2
    lda #$7CC0
    sta a:VMADDL
    lda a:tileStreamList+48
    sta z:<A1TL4
    lda a:tileStreamList+50
    sta z:<A1TL5
    lda a:tileStreamList+56
    sta z:<A1TL6
    lda a:tileStreamList+58
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7DC0
    sta a:VMADDL
    lda a:tileStreamList+52
    sta z:<A1TL4
    lda a:tileStreamList+54
    sta z:<A1TL5
    lda a:tileStreamList+60
    sta z:<A1TL6
    lda a:tileStreamList+62
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@testChar2:
    lda f:actors+2*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @streamChar2
    brl @character0Effect
@streamChar2:
    lda #$7E00
    sta a:VMADDL
    lda a:tileStreamList+64
    sta z:<A1TL4
    lda a:tileStreamList+66
    sta z:<A1TL5
    lda a:tileStreamList+72
    sta z:<A1TL6
    lda a:tileStreamList+74
    sta z:<A1TL7
    lda f:actors+2*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7F00
    sta a:VMADDL
    lda a:tileStreamList+68
    sta z:<A1TL4
    lda a:tileStreamList+70
    sta z:<A1TL5
    lda a:tileStreamList+76
    sta z:<A1TL6
    lda a:tileStreamList+78
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @character0Effect
    dex
    beq @character0Effect
    lda #$7E40
    sta a:VMADDL
    lda a:tileStreamList+80
    sta z:<A1TL4
    lda a:tileStreamList+82
    sta z:<A1TL5
    lda a:tileStreamList+88
    sta z:<A1TL6
    lda a:tileStreamList+90
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7F40
    sta a:VMADDL
    lda a:tileStreamList+84
    sta z:<A1TL4
    lda a:tileStreamList+86
    sta z:<A1TL5
    lda a:tileStreamList+92
    sta z:<A1TL6
    lda a:tileStreamList+94
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@character0Effect:
    lda f:actors+Actor::effectPieceCount
    tax
    bne @streamChar0Effect
    brl @extraTiles
@streamChar0Effect:
    lda #$7440
    sta a:VMADDL
    lda a:tileStreamList+96
    sta z:<A1TL4
    lda a:tileStreamList+98
    sta z:<A1TL5
    lda a:tileStreamList+104
    sta z:<A1TL6
    lda a:tileStreamList+106
    sta z:<A1TL7
    lda #$207E
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7540
    sta a:VMADDL
    lda a:tileStreamList+100
    sta z:<A1TL4
    lda a:tileStreamList+102
    sta z:<A1TL5
    lda a:tileStreamList+108
    sta z:<A1TL6
    lda a:tileStreamList+110
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces3To4
@toExtra2:
    brl @extraTiles
@pieces3To4:
    dex
    beq @toExtra2
    lda #$7480
    sta a:VMADDL
    lda a:tileStreamList+112
    sta z:<A1TL4
    lda a:tileStreamList+114
    sta z:<A1TL5
    lda a:tileStreamList+120
    sta z:<A1TL6
    lda a:tileStreamList+122
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7580
    sta a:VMADDL
    lda a:tileStreamList+116
    sta z:<A1TL4
    lda a:tileStreamList+118
    sta z:<A1TL5
    lda a:tileStreamList+124
    sta z:<A1TL6
    lda a:tileStreamList+126
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces5To6
@toExtra4:
    brl @extraTiles
@pieces5To6:
    dex
    beq @toExtra4
    lda #$74C0
    sta a:VMADDL
    lda a:tileStreamList+128
    sta z:<A1TL4
    lda a:tileStreamList+130
    sta z:<A1TL5
    lda a:tileStreamList+136
    sta z:<A1TL6
    lda a:tileStreamList+138
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$75C0
    sta a:VMADDL
    lda a:tileStreamList+132
    sta z:<A1TL4
    lda a:tileStreamList+134
    sta z:<A1TL5
    lda a:tileStreamList+140
    sta z:<A1TL6
    lda a:tileStreamList+142
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces7To8
@toExtra6:
    brl @extraTiles
@pieces7To8:
    dex
    beq @toExtra6
    lda #$7600
    sta a:VMADDL
    lda a:tileStreamList+144
    sta z:<A1TL4
    lda a:tileStreamList+146
    sta z:<A1TL5
    lda a:tileStreamList+152
    sta z:<A1TL6
    lda a:tileStreamList+154
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7700
    sta a:VMADDL
    lda a:tileStreamList+148
    sta z:<A1TL4
    lda a:tileStreamList+150
    sta z:<A1TL5
    lda a:tileStreamList+156
    sta z:<A1TL6
    lda a:tileStreamList+158
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @extraTiles
    dex
    beq @extraTiles
@lastPiecePair:
    lda #$7640
    sta a:VMADDL
    lda a:tileStreamList+160
    sta z:<A1TL4
    lda a:tileStreamList+162
    sta z:<A1TL5
    lda a:tileStreamList+168
    sta z:<A1TL6
    lda a:tileStreamList+170
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7740
    sta a:VMADDL
    lda a:tileStreamList+164
    sta z:<A1TL4
    lda a:tileStreamList+166
    sta z:<A1TL5
    lda a:tileStreamList+172
    sta z:<A1TL6
    lda a:tileStreamList+174
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@extraTiles:
    lda f:actors+Actor::trailRestream
    tax
    beq @done
    and #$FF00
    sta f:actors+Actor::trailRestream
    ldx #$04
    brl @lastPiecePair
@done:
    pld
    rtl

; Streams character 1's and 2's effect tiles (effectPieceCount pieces, up to 10 each, from bank
; $7E) to VRAM $7680-$7880 and $78C0-$7AC0 (rows below at +$100), each re-streaming its last pair
; once when the low byte of its trailRestream is set (then cleared). Restores D. RTL.
Sprite_StreamCharacterEffectTiles:
    lda f:actors+1*.sizeof(Actor)+Actor::effectPieceCount
    tax
    bne @streamChar1Effect
    brl @char1Extra
@streamChar1Effect:
    .a16
    lda #$7680
    sta a:VMADDL
    lda a:tileStreamList+176
    sta z:<A1TL4
    lda a:tileStreamList+178
    sta z:<A1TL5
    lda a:tileStreamList+184
    sta z:<A1TL6
    lda a:tileStreamList+186
    sta z:<A1TL7
    lda #$207E
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7780
    sta a:VMADDL
    lda a:tileStreamList+180
    sta z:<A1TL4
    lda a:tileStreamList+182
    sta z:<A1TL5
    lda a:tileStreamList+188
    sta z:<A1TL6
    lda a:tileStreamList+190
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @char1Pieces3To4
@char1ToExtra2:
    brl @char1Extra
@char1Pieces3To4:
    dex
    beq @char1ToExtra2
    lda #$76C0
    sta a:VMADDL
    lda a:tileStreamList+192
    sta z:<A1TL4
    lda a:tileStreamList+194
    sta z:<A1TL5
    lda a:tileStreamList+200
    sta z:<A1TL6
    lda a:tileStreamList+202
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$77C0
    sta a:VMADDL
    lda a:tileStreamList+196
    sta z:<A1TL4
    lda a:tileStreamList+198
    sta z:<A1TL5
    lda a:tileStreamList+204
    sta z:<A1TL6
    lda a:tileStreamList+206
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @char1Pieces5To6
@char1ToExtra4:
    brl @char1Extra
@char1Pieces5To6:
    dex
    beq @char1ToExtra4
    lda #$7800
    sta a:VMADDL
    lda a:tileStreamList+208
    sta z:<A1TL4
    lda a:tileStreamList+210
    sta z:<A1TL5
    lda a:tileStreamList+216
    sta z:<A1TL6
    lda a:tileStreamList+218
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7900
    sta a:VMADDL
    lda a:tileStreamList+212
    sta z:<A1TL4
    lda a:tileStreamList+214
    sta z:<A1TL5
    lda a:tileStreamList+220
    sta z:<A1TL6
    lda a:tileStreamList+222
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @char1Pieces7To8
@char1ToExtra6:
    brl @char1Extra
@char1Pieces7To8:
    dex
    beq @char1ToExtra6
    lda #$7840
    sta a:VMADDL
    lda a:tileStreamList+224
    sta z:<A1TL4
    lda a:tileStreamList+226
    sta z:<A1TL5
    lda a:tileStreamList+232
    sta z:<A1TL6
    lda a:tileStreamList+234
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7940
    sta a:VMADDL
    lda a:tileStreamList+228
    sta z:<A1TL4
    lda a:tileStreamList+230
    sta z:<A1TL5
    lda a:tileStreamList+236
    sta z:<A1TL6
    lda a:tileStreamList+238
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @char1Extra
    dex
    beq @char1Extra
@char1LastPair:
    lda #$7880
    sta a:VMADDL
    lda a:tileStreamList+240
    sta z:<A1TL4
    lda a:tileStreamList+242
    sta z:<A1TL5
    lda a:tileStreamList+248
    sta z:<A1TL6
    lda a:tileStreamList+250
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7980
    sta a:VMADDL
    lda a:tileStreamList+244
    sta z:<A1TL4
    lda a:tileStreamList+246
    sta z:<A1TL5
    lda a:tileStreamList+252
    sta z:<A1TL6
    lda a:tileStreamList+254
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@char1Extra:
    lda f:actors+$200+Actor::trailRestream
    tax
    beq @testChar2Effect
    and #$FF00
    sta f:actors+$200+Actor::trailRestream
    ldx #$04
    brl @char1LastPair
@testChar2Effect:
    lda f:actors+2*.sizeof(Actor)+Actor::effectPieceCount
    tax
    bne @streamChar2Effect
    brl @char2Extra
@streamChar2Effect:
    lda #$78C0
    sta a:VMADDL
    lda a:tileStreamList+256
    sta z:<A1TL4
    lda a:tileStreamList+258
    sta z:<A1TL5
    lda a:tileStreamList+264
    sta z:<A1TL6
    lda a:tileStreamList+266
    sta z:<A1TL7
    lda #$207E
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$79C0
    sta a:VMADDL
    lda a:tileStreamList+260
    sta z:<A1TL4
    lda a:tileStreamList+262
    sta z:<A1TL5
    lda a:tileStreamList+268
    sta z:<A1TL6
    lda a:tileStreamList+270
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @char2Pieces3To4
@char2ToExtra2:
    brl @char2Extra
@char2Pieces3To4:
    dex
    beq @char2ToExtra2
    lda #$7A00
    sta a:VMADDL
    lda a:tileStreamList+272
    sta z:<A1TL4
    lda a:tileStreamList+274
    sta z:<A1TL5
    lda a:tileStreamList+280
    sta z:<A1TL6
    lda a:tileStreamList+282
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7B00
    sta a:VMADDL
    lda a:tileStreamList+276
    sta z:<A1TL4
    lda a:tileStreamList+278
    sta z:<A1TL5
    lda a:tileStreamList+284
    sta z:<A1TL6
    lda a:tileStreamList+286
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @char2Pieces5To6
@char2ToExtra4:
    brl @char2Extra
@char2Pieces5To6:
    dex
    beq @char2ToExtra4
    lda #$7A40
    sta a:VMADDL
    lda a:tileStreamList+288
    sta z:<A1TL4
    lda a:tileStreamList+290
    sta z:<A1TL5
    lda a:tileStreamList+296
    sta z:<A1TL6
    lda a:tileStreamList+298
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7B40
    sta a:VMADDL
    lda a:tileStreamList+292
    sta z:<A1TL4
    lda a:tileStreamList+294
    sta z:<A1TL5
    lda a:tileStreamList+300
    sta z:<A1TL6
    lda a:tileStreamList+302
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @char2Pieces7To8
@char2ToExtra6:
    brl @char2Extra
@char2Pieces7To8:
    dex
    beq @char2ToExtra6
    lda #$7A80
    sta a:VMADDL
    lda a:tileStreamList+304
    sta z:<A1TL4
    lda a:tileStreamList+306
    sta z:<A1TL5
    lda a:tileStreamList+312
    sta z:<A1TL6
    lda a:tileStreamList+314
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7B80
    sta a:VMADDL
    lda a:tileStreamList+308
    sta z:<A1TL4
    lda a:tileStreamList+310
    sta z:<A1TL5
    lda a:tileStreamList+316
    sta z:<A1TL6
    lda a:tileStreamList+318
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @char2Extra
    dex
    beq @char2Extra
@char2LastPair:
    lda #$7AC0
    sta a:VMADDL
    lda a:tileStreamList+320
    sta z:<A1TL4
    lda a:tileStreamList+322
    sta z:<A1TL5
    lda a:tileStreamList+328
    sta z:<A1TL6
    lda a:tileStreamList+330
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$7BC0
    sta a:VMADDL
    lda a:tileStreamList+324
    sta z:<A1TL4
    lda a:tileStreamList+326
    sta z:<A1TL5
    lda a:tileStreamList+332
    sta z:<A1TL6
    lda a:tileStreamList+334
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@char2Extra:
    lda f:actors+$400+Actor::trailRestream
    tax
    beq @done
    and #$FF00
    sta f:actors+$400+Actor::trailRestream
    ldx #$04
    brl @char2LastPair
@done:
    pld
    rtl

; Streams object 3's (slot 3) frame tiles from tileStreamList: framePieceCount pieces (up to 12, two
; 16x16 pieces per DMA pair, bank tileBank) to VRAM $6400-$6640 (rows below at +$100), then falls
; into Sprite_StreamObject3EffectTiles. D = $4300 on entry (Sprite_StreamTiles).
Sprite_StreamObject3Tiles:
    lda f:actors+3*.sizeof(Actor)+Actor::framePieceCount
    tax
    bne @stream
    brl Sprite_StreamObject3EffectTiles
@stream:
    .a16
    lda #$6400
    sta a:VMADDL
    lda a:tileStreamList+608
    sta z:<A1TL4
    lda a:tileStreamList+610
    sta z:<A1TL5
    lda a:tileStreamList+616
    sta z:<A1TL6
    lda a:tileStreamList+618
    sta z:<A1TL7
    lda f:actors+3*.sizeof(Actor)+Actor::tileBank
    and #$00FF
    ora #$2000
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6500
    sta a:VMADDL
    lda a:tileStreamList+612
    sta z:<A1TL4
    lda a:tileStreamList+614
    sta z:<A1TL5
    lda a:tileStreamList+620
    sta z:<A1TL6
    lda a:tileStreamList+622
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces3To4
@toEffect2:
    brl Sprite_StreamObject3EffectTiles
@pieces3To4:
    dex
    beq @toEffect2
    lda #$6440
    sta a:VMADDL
    lda a:tileStreamList+624
    sta z:<A1TL4
    lda a:tileStreamList+626
    sta z:<A1TL5
    lda a:tileStreamList+632
    sta z:<A1TL6
    lda a:tileStreamList+634
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6540
    sta a:VMADDL
    lda a:tileStreamList+628
    sta z:<A1TL4
    lda a:tileStreamList+630
    sta z:<A1TL5
    lda a:tileStreamList+636
    sta z:<A1TL6
    lda a:tileStreamList+638
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces5To6
@toEffect4:
    brl Sprite_StreamObject3EffectTiles
@pieces5To6:
    dex
    beq @toEffect4
    lda #$6480
    sta a:VMADDL
    lda a:tileStreamList+640
    sta z:<A1TL4
    lda a:tileStreamList+642
    sta z:<A1TL5
    lda a:tileStreamList+648
    sta z:<A1TL6
    lda a:tileStreamList+650
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6580
    sta a:VMADDL
    lda a:tileStreamList+644
    sta z:<A1TL4
    lda a:tileStreamList+646
    sta z:<A1TL5
    lda a:tileStreamList+652
    sta z:<A1TL6
    lda a:tileStreamList+654
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces7To8
@toEffect6:
    brl Sprite_StreamObject3EffectTiles
@pieces7To8:
    dex
    beq @toEffect6
    lda #$64C0
    sta a:VMADDL
    lda a:tileStreamList+656
    sta z:<A1TL4
    lda a:tileStreamList+658
    sta z:<A1TL5
    lda a:tileStreamList+664
    sta z:<A1TL6
    lda a:tileStreamList+666
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$65C0
    sta a:VMADDL
    lda a:tileStreamList+660
    sta z:<A1TL4
    lda a:tileStreamList+662
    sta z:<A1TL5
    lda a:tileStreamList+668
    sta z:<A1TL6
    lda a:tileStreamList+670
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces9To10
@toEffect8:
    brl Sprite_StreamObject3EffectTiles
@pieces9To10:
    dex
    beq @toEffect8
    lda #$6600
    sta a:VMADDL
    lda a:tileStreamList+672
    sta z:<A1TL4
    lda a:tileStreamList+674
    sta z:<A1TL5
    lda a:tileStreamList+680
    sta z:<A1TL6
    lda a:tileStreamList+682
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6700
    sta a:VMADDL
    lda a:tileStreamList+676
    sta z:<A1TL4
    lda a:tileStreamList+678
    sta z:<A1TL5
    lda a:tileStreamList+684
    sta z:<A1TL6
    lda a:tileStreamList+686
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces11To12
@toEffect10:
    brl Sprite_StreamObject3EffectTiles
@pieces11To12:
    dex
    beq @toEffect10
    lda #$6640
    sta a:VMADDL
    lda a:tileStreamList+688
    sta z:<A1TL4
    lda a:tileStreamList+690
    sta z:<A1TL5
    lda a:tileStreamList+696
    sta z:<A1TL6
    lda a:tileStreamList+698
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6740
    sta a:VMADDL
    lda a:tileStreamList+692
    sta z:<A1TL4
    lda a:tileStreamList+694
    sta z:<A1TL5
    lda a:tileStreamList+700
    sta z:<A1TL6
    lda a:tileStreamList+702
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN

; Object 3's effect tiles: effectPieceCount pieces (up to 10, bank $7E) to VRAM $6C80-$6E80; the
; last pair once more when the low byte of its trailRestream is set (then cleared). Restores D. RTL.
; Also reached by brl from Sprite_StreamAltObject.
Sprite_StreamObject3EffectTiles:
    lda f:actors+3*.sizeof(Actor)+Actor::effectPieceCount
    tax
    bne @stream
    brl @extraTiles
@stream:
    .a16
    lda #$6C80
    sta a:VMADDL
    lda a:tileStreamList+352
    sta z:<A1TL4
    lda a:tileStreamList+354
    sta z:<A1TL5
    lda a:tileStreamList+360
    sta z:<A1TL6
    lda a:tileStreamList+362
    sta z:<A1TL7
    lda #$207E
    sta z:<A1B4
    sta z:<A1B5
    sta z:<A1B6
    sta z:<A1B7
    .i8
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6D80
    sta a:VMADDL
    lda a:tileStreamList+356
    sta z:<A1TL4
    lda a:tileStreamList+358
    sta z:<A1TL5
    lda a:tileStreamList+364
    sta z:<A1TL6
    lda a:tileStreamList+366
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces3To4
@toExtra2:
    brl @extraTiles
@pieces3To4:
    dex
    beq @toExtra2
    lda #$6CC0
    sta a:VMADDL
    lda a:tileStreamList+368
    sta z:<A1TL4
    lda a:tileStreamList+370
    sta z:<A1TL5
    lda a:tileStreamList+376
    sta z:<A1TL6
    lda a:tileStreamList+378
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6DC0
    sta a:VMADDL
    lda a:tileStreamList+372
    sta z:<A1TL4
    lda a:tileStreamList+374
    sta z:<A1TL5
    lda a:tileStreamList+380
    sta z:<A1TL6
    lda a:tileStreamList+382
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces5To6
@toExtra4:
    brl @extraTiles
@pieces5To6:
    dex
    beq @toExtra4
    lda #$6E00
    sta a:VMADDL
    lda a:tileStreamList+384
    sta z:<A1TL4
    lda a:tileStreamList+386
    sta z:<A1TL5
    lda a:tileStreamList+392
    sta z:<A1TL6
    lda a:tileStreamList+394
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6F00
    sta a:VMADDL
    lda a:tileStreamList+388
    sta z:<A1TL4
    lda a:tileStreamList+390
    sta z:<A1TL5
    lda a:tileStreamList+396
    sta z:<A1TL6
    lda a:tileStreamList+398
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    bne @pieces7To8
@toExtra6:
    brl @extraTiles
@pieces7To8:
    dex
    beq @toExtra6
    lda #$6E40
    sta a:VMADDL
    lda a:tileStreamList+400
    sta z:<A1TL4
    lda a:tileStreamList+402
    sta z:<A1TL5
    lda a:tileStreamList+408
    sta z:<A1TL6
    lda a:tileStreamList+410
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6F40
    sta a:VMADDL
    lda a:tileStreamList+404
    sta z:<A1TL4
    lda a:tileStreamList+406
    sta z:<A1TL5
    lda a:tileStreamList+412
    sta z:<A1TL6
    lda a:tileStreamList+414
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    dex
    beq @extraTiles
    dex
    beq @extraTiles
@lastPiecePair:
    lda #$6E80
    sta a:VMADDL
    lda a:tileStreamList+416
    sta z:<A1TL4
    lda a:tileStreamList+418
    sta z:<A1TL5
    lda a:tileStreamList+424
    sta z:<A1TL6
    lda a:tileStreamList+426
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
    lda #$6F80
    sta a:VMADDL
    lda a:tileStreamList+420
    sta z:<A1TL4
    lda a:tileStreamList+422
    sta z:<A1TL5
    lda a:tileStreamList+428
    sta z:<A1TL6
    lda a:tileStreamList+430
    sta z:<A1TL7
    ldy #$20
    sty z:<DASL4
    sty z:<DASL5
    sty z:<DASL6
    sty z:<DASL7
    ldy #DMA_CH4|DMA_CH5|DMA_CH6|DMA_CH7
    sty a:MDMAEN
@extraTiles:
    lda f:actors+$600+Actor::trailRestream
    tax
    beq @done
    and #$FF00
    sta f:actors+$600+Actor::trailRestream
    ldx #$04
    brl @lastPiecePair
@done:
    pld
    rtl
