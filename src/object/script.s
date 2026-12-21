; object/script.s
; C2:21B7-C2:272D
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Setup_RunScript, Setup_UnpackSetListToRam, Setup_UnpackEntryToRam
.export Setup_UnpackEntryToVramHigh, Setup_LoadPaletteRow, Setup_SetPaletteRow, Setup_CopyPaletteRow

; Runs the set-up script at C1:A until the $FF byte; each opcode goes through Setup_Dispatch.
; In: A = script address, 16-bit A/X/Y. Format: docs/formats/object-scripts.md.
Setup_RunScript:
    sta z:<setupScriptPtr
    .a16
    lda #$00C1
    sta z:<(setupScriptPtr+2)
@nextOpcode:
    sep #$30
    .a8
    .i8
    lda [<setupScriptPtr]
    cmp #$FF
    beq @done
    rep #$30
    .a16
    .i16
    inc z:<setupScriptPtr
    jsr Setup_Dispatch
    bra @nextOpcode
@done:
    rep #$30
    rts

; Jumps to the handler for opcode A (Setup_OpcodeHandlers); setupScriptPtr points past it.
Setup_Dispatch:
    .a16
    and #$00FF
    asl a
    tax
    jmp (.loword(Setup_OpcodeHandlers),x)

; 31 handler addresses for opcodes $00-$1E (20 distinct handlers).
Setup_OpcodeHandlers:
    .addr .loword(Setup_OpLoadPalette)
    .addr .loword(Setup_OpLoadPalette)
    .addr .loword(Setup_OpNop)
    .addr .loword(Setup_OpNop)
    .addr .loword(Setup_OpSpawn)
    .addr .loword(Setup_OpNopAlt)
    .addr .loword(Setup_OpNopAlt)
    .addr .loword(Setup_OpClearObjects)
    .addr .loword(Setup_OpSound)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackVram)
    .addr .loword(Setup_OpPoke)
    .addr .loword(Setup_OpSkipWord)
    .addr .loword(Setup_OpSkipWordAlt)
    .addr .loword(Setup_OpSpawnMain)
    .addr .loword(Setup_OpClearBgMap)
    .addr .loword(Setup_OpClearUpperObjects)
    .addr .loword(Setup_OpSpawnMainRecord)
    .addr .loword(Setup_OpUnpackVramHigh)
    .addr .loword(Setup_OpClearVram)
    .addr .loword(Setup_OpRun)
    .addr .loword(Setup_OpUnpackLzVram)
    .addr .loword(Setup_OpUnpackLzVramHigh)

; Opcode (id word, row word): loads palette id into palette row (Setup_LoadPaletteRow).
Setup_OpLoadPalette:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tay
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tax
    tya
    jmp Setup_LoadPaletteRow

; Opcode with no operands that does nothing.
Setup_OpNop:
    rts

; Opcode (flags word, handler word): SetupObj_Allocate.
Setup_OpSpawn:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tay
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tax
    jmp SetupObj_Allocate

; A second do-nothing opcode.
Setup_OpNopAlt:
    rts

; Opcode: clears all object records (SetupObj_ClearAll).
Setup_OpClearObjects:
    jmp SetupObj_ClearAll

; Opcode (word): sound command (Setup_PlaySong).
Setup_OpSound:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_PlaySong

; Opcode (word): unpacks graphics entry n to RAM (Setup_UnpackEntryToRam).
Setup_OpUnpackRam:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackEntryToRam

; Opcode (word): unpacks graphics entry n to VRAM (Setup_UnpackEntryToVram).
Setup_OpUnpackVram:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackEntryToVram

; Opcode (address word, value word): stores the value at 7E:address.
Setup_OpPoke:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    sta z:<setupScriptArg
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    sta (<setupScriptArg)
    rts

; Opcode (word): reads and ignores the word.
Setup_OpSkipWord:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_DoNothing

; A second opcode that reads and ignores a word.
Setup_OpSkipWordAlt:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_DoNothing

; Opcode (flags word, handler word): allocates the map entity's main object and initialises it
; (Setup_InitMainObject); a failed allocation is not checked.
Setup_OpSpawnMain:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tay
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tax
    jsr SetupObj_Allocate
    jsr Setup_InitMainObject
    rts

; Initialises the main object X from its map entity (setupEntityOffset): position from entity
; bytes 10/11 * 16, defeatEvent from bytes 14-15, spawnParam, alive, monster stats for
; setupObjectType (Stub_Stats_InitActor), its palettes; then a map collision test.
Setup_InitMainObject:
    stx z:<setupCurObject
    ldy a:setupEntityOffset
    lda a:.loword(entityTable+EntityRecord::tileX),y
    .a16
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:SetupObject::mapX,x
    lda a:.loword(entityTable+EntityRecord::tileY),y
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:SetupObject::mapY,x
    lda a:.loword(entityTable+EntityRecord::event),y
    and #$0FFF
    sta a:SetupObject::defeatEvent,x
    lda a:setupSpawnParam
    sta a:SetupObject::spawnParam,x
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    stz a:SetupObject::mapXSub,x
    stz a:SetupObject::mapYSub,x
    stz a:SetupObject::groundOffset,x
    lda a:SetupObject::mapY,x
    sta a:Actor::screenY,x
    stz a:SetupObject::hitReaction,x
    lda #$3000
    sta a:Actor::framePieces+2,x
    stz a:Actor::effectState,x
    sep #$20
    .a8
    stz a:Actor::height+1,x
    stz a:Actor::colorCycle2Delay,x
    stz a:Actor::typeRecord+4,x
    lda #FACING_DOWN
    sta a:Actor::facing,x
    rep #$20
    .a16
    lda a:setupObjectType
    jsl Stub_Stats_InitActor
    lda a:setupObjectType
    ldx z:<setupCurObject
    jsr Setup_LoadPaletteList
    ldx z:<setupCurObject
    jsr SetupObj_TestMapCollision
    rts

; Loads the palette list Setup_PaletteLists[type - $54] ((row, id) byte pairs to $FF): row +
; setupPaletteBase goes to the object's paletteRows. In: A = object type, X = object.
Setup_LoadPaletteList:
    sec
    .a16
    sbc #$0054
    asl a
    tax
    lda #$C100
    sta z:<(setupScriptArg+1)
    lda f:Setup_PaletteLists,x
    sta z:<setupScriptArg
    ldx z:<setupCurObject
    lda a:setupPaletteBase
    sta a:SetupObject::paletteBase,x
    sta z:<paletteRowBase
@nextPair:
    lda [<setupScriptArg]
    inc z:<setupScriptArg
    and #$00FF
    cmp #$00FF
    beq @done
    sep #$20
    .a8
    clc
    adc z:<paletteRowBase
    sta a:SetupObject::paletteRows,x
    rep #$20
    .a16
    inx
    phx
    tax
    lda [<setupScriptArg]
    inc z:<setupScriptArg
    and #$00FF
    jsr Setup_LoadPaletteRow
    plx
    bra @nextPair
@done:
    rts

; Opcode: fills the frame map 7F:BC00 with $0300 words and BG2 map VRAM $3800 ($800 words).
Setup_OpClearBgMap:
    .a16
    lda #$BC00
    sta f:WMADDL
    sep #$20
    .a8
    lda #$01
    sta f:WMADDH
    .i16
    ldx #$0000
@fillMap:
    lda #$00
    sta f:WMDATA
    lda #$03
    sta f:WMDATA
    inx
    cpx #$0200
    bne @fillMap
    rep #$20
    .a16
    lda #$3800
    sta f:VMADDL
    ldx #$0000
    lda #$0300
@fillVram:
    sta f:VMDATAL
    inx
    cpx #$0800
    bne @fillVram
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Opcode: clears records 3-8 and all piece lists (7E:EC00-FC7F), then 7E:0E60-105F (setupObjectBusy of every
; record, and the cell tables after it), by fixed-source WRAM DMA of Setup_ZeroByte.
Setup_OpClearUpperObjects:
    .a16
    lda #.loword(actors+6*.sizeof(Actor))
    sta f:WMADDL
    lda #.loword(Setup_ZeroByte)
    sta f:A1TL7
    lda #$1080
    sta f:DASL7
    sep #$20
    .a8
    lda #$00
    sta f:WMADDH
    lda #DMAP_1REG|DMAP_FIXED
    sta f:DMAP7
    lda #<WMDATA
    sta f:BBAD7
    lda #^Setup_ZeroByte
    sta f:A1B7
    lda #DMA_CH7
    sta f:MDMAEN
    rep #$20
    .a16
    lda #$0E60
    sta f:WMADDL
    lda #$0200
    sta f:DASL7
    sep #$20
    .a8
    lda #DMA_CH7
    sta f:MDMAEN
    rep #$20
    .a16
    rts

; Opcode (record word): spawns the main object from an object record (SetupObj_SpawnFromRecord, object),
; then Setup_InitMainObject.
Setup_OpSpawnMainRecord:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jsr SetupObj_SpawnFromRecord
    jsr Setup_InitMainObject
    rts

; Opcode (word): unpacks graphics entry n to the VRAM high bytes.
Setup_OpUnpackVramHigh:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackEntryToVramHigh

; Opcode: clears the frame map 7F:BC00-BFFF and the first half of VRAM (word addresses $0000-$3FFF, $8000
; bytes) by fixed-source DMA of Setup_ZeroByte.
Setup_OpClearVram:
    .a16
    lda #$BC00
    sta f:WMADDL
    lda #.loword(Setup_ZeroByte)
    sta f:A1TL7
    lda #$0400
    sta f:DASL7
    sep #$20
    .a8
    lda #$01
    sta f:WMADDH
    lda #DMAP_1REG|DMAP_FIXED
    sta f:DMAP7
    lda #<WMDATA
    sta f:BBAD7
    lda #^Setup_ZeroByte
    sta f:A1B7
    lda #DMA_CH7
    sta f:MDMAEN
    rep #$20
    .a16
    lda #$0000
    sta f:VMADDL
    lda #.loword(Setup_ZeroByte)
    sta f:A1TL7
    lda #$8000
    sta f:DASL7
    sep #$20
    .a8
    lda #DMAP_2REGS|DMAP_FIXED
    sta f:DMAP7
    lda #<VMDATAL
    sta f:BBAD7
    lda #^Setup_ZeroByte
    sta f:A1B7
    lda #DMA_CH7
    sta f:MDMAEN
    rep #$20
    .a16
    rts

; Opcode (address word): jumps to C2:address, which returns to the interpreter.
Setup_OpRun:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    sta z:<setupScriptArg
    jmp (setupScriptArg)

; Opcode (word): LZ-decompresses graphics entry n to setupGfxBuffer, then unpacks it to VRAM.
Setup_OpUnpackLzVram:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackLzEntryToVram

; Opcode (word): as Setup_OpUnpackLzVram, to the VRAM high bytes.
Setup_OpUnpackLzVramHigh:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackLzEntryToVramHigh

; Unpacks graphics set A: SetupGfx_Sets[A] * 4 selects a list of up to 4 entry bytes at D0:BADF
; (ending at $FF); entry n gives a source word at D0:BB0C + 2n in bank DB, unpacked ($400 bytes) to
; setupGfxBuffer + $1000 + $400 * k for list position k (MaskHist_UnpackToRam). Called by
; SetupObj_SpawnProjectile (object). X and Y are not kept.
Setup_UnpackSetListToRam:
    tax
    lda f:SetupGfx_Sets,x
    .a16
    and #$00FF
    asl a
    asl a
    sta z:<setListEntry
@nextEntry:
    ldx z:<setListEntry
    lda f:SetupGfx_Sets+31,x
    and #$00FF
    cmp #$00FF
    beq @done
    asl a
    tax
    lda f:SetupGfx_Sets+76,x
    sta z:<setupSrcPtr
    lda #$0400
    sta z:<unpackSize
    lda z:<setListEntry
    and #$0003
    xba
    asl a
    asl a
    clc
    adc #$7000
    sta z:<setupDestPtr
    sep #$20
    .a8
    lda #$DB
    sta z:<(setupSrcPtr+2)
    lda #$7F
    sta z:<(setupDestPtr+2)
    rep #$20
    .a16
    stz z:<unpackLastByte
    stz z:<unpackPrevByte
    jsr MaskHist_UnpackToRam
    inc z:<setListEntry
    bra @nextEntry
@done:
    rts

; Unpacks graphics entry A (8-byte records in SetupGfx_Entries: source bank, dest bank, source, dest, size)
; to RAM with the mask-and-history scheme (MaskHist_UnpackToRam). Out: X = 0, Y's high byte cleared.
Setup_UnpackEntryToRam:
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    lda f:SetupGfx_Entries,x
    sta z:<(setupSrcPtr+2)
    lda f:SetupGfx_Entries+1,x
    sta z:<(setupDestPtr+2)
    rep #$20
    .a16
    lda f:SetupGfx_Entries+2,x
    sta z:<setupSrcPtr
    lda f:SetupGfx_Entries+4,x
    sta z:<setupDestPtr
    lda f:SetupGfx_Entries+6,x
    sta z:<unpackSize
    stz z:<unpackLastByte
    stz z:<unpackPrevByte
    jsr MaskHist_UnpackToRam
    rts

; Mask-and-history unpacker to RAM: per mask byte (MSB first) a set bit reads a literal, a
; clear bit repeats the byte two back. In: setupSrcPtr, setupDestPtr, unpackSize = size; skips
; 7F:4000-5FFF. 16-bit A, uses 8-bit X/Y internally (X = 0 and Y's high byte cleared on return). The size is rounded up to whole groups of 8 bytes, and
; every store is 16-bit, so one byte after the last one written is overwritten too.
MaskHist_UnpackToRam:
    sep #$10
    .i8
    clc
    lda z:<unpackSize
    .a16
    adc #$0007
    lsr a
    lsr a
    lsr a
    sta z:<unpackSize
@nextMask:
    lda [<setupSrcPtr]
    xba
    sta z:<unpackMask
    inc z:<setupSrcPtr
    ldx #$08
@nextBit:
    asl z:<unpackMask
    bcc @repeatHistory
    lda [<setupSrcPtr]
    inc z:<setupSrcPtr
    bra @storeByte
@repeatHistory:
    lda z:<unpackPrevByte
@storeByte:
    ldy z:<unpackLastByte
    sty z:<unpackPrevByte
    sta z:<unpackLastByte
    sta [<setupDestPtr]
    inc z:<setupDestPtr
    dex
    bne @nextBit
    lda z:<setupDestPtr
    cmp #$4000
    bne @countGroup
    clc
    adc #$2000
    sta z:<setupDestPtr
@countGroup:
    dec z:<unpackSize
    bne @nextMask
    rep #$10
    .i16
    rts

; Unpacks graphics entry A to VRAM (dest word = VRAM address).
Setup_UnpackEntryToVram:
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    lda f:SetupGfx_Entries,x
    sta z:<(setupSrcPtr+2)
    rep #$20
    .a16
    lda f:SetupGfx_Entries+2,x
    sta z:<setupSrcPtr
    lda f:SetupGfx_Entries+4,x
    sta f:VMADDL
    lda f:SetupGfx_Entries+6,x
    sta z:<unpackSize
    stz z:<unpackLastByte
    stz z:<unpackPrevByte
    jsr MaskHist_UnpackToVram
    rts

; Mask-and-history unpacker to VRAM, alternating low and high bytes (VMDATAL first, then VMDATAH). Sets DB = $00
; for the register stores and restores it. In: setupSrcPtr, unpackSize = size; VMADD already set.
MaskHist_UnpackToVram:
    sep #$10
    .i8
    phb
    ldx #$00
    phx
    plb
    stz z:<vramHighToggle
    clc
    lda z:<unpackSize
    .a16
    adc #$0007
    lsr a
    lsr a
    lsr a
    sta z:<unpackSize
@nextMask:
    lda [<setupSrcPtr]
    xba
    sta z:<unpackMask
    inc z:<setupSrcPtr
    ldx #$08
@nextBit:
    asl z:<unpackMask
    bcc @repeatHistory
    lda [<setupSrcPtr]
    inc z:<setupSrcPtr
    bra @storeByte
@repeatHistory:
    lda z:<unpackPrevByte
@storeByte:
    ldy z:<unpackLastByte
    sty z:<unpackPrevByte
    sta z:<unpackLastByte
    lda z:<vramHighToggle
    eor #$0001
    sta z:<vramHighToggle
    beq @highByte
    ldy z:<unpackLastByte
    sty a:VMDATAL
    bra @countBit
@highByte:
    ldy z:<unpackLastByte
    sty a:VMDATAH
@countBit:
    dex
    bne @nextBit
    dec z:<unpackSize
    bne @nextMask
    plb
    rep #$10
    .i16
    rts

; Unpacks graphics entry A to the VRAM high bytes only.
Setup_UnpackEntryToVramHigh:
    asl a
    asl a
    asl a
    tax
    lda f:SetupGfx_Entries+4,x
    sta f:VMADDL
    lda f:SetupGfx_Entries+2,x
    sta z:<setupSrcPtr
    lda f:SetupGfx_Entries+6,x
    sta z:<unpackSize
    stz z:<unpackLastByte
    stz z:<unpackPrevByte
    sep #$20
    .a8
    lda f:SetupGfx_Entries,x
    sta z:<(setupSrcPtr+2)
    rep #$20
    .a16
    jsr MaskHist_UnpackToVramHigh
    rts

; Mask-and-history unpacker writing only VMDATAH. Sets DB = $00 for the register stores and restores it.
MaskHist_UnpackToVramHigh:
    sep #$10
    .i8
    phb
    ldx #$00
    phx
    plb
    clc
    lda z:<unpackSize
    .a16
    adc #$0007
    lsr a
    lsr a
    lsr a
    sta z:<unpackSize
@nextMask:
    lda [<setupSrcPtr]
    xba
    sta z:<unpackMask
    inc z:<setupSrcPtr
    ldx #$08
@nextBit:
    asl z:<unpackMask
    bcc @repeatHistory
    lda [<setupSrcPtr]
    inc z:<setupSrcPtr
    bra @storeByte
@repeatHistory:
    lda z:<unpackPrevByte
@storeByte:
    ldy z:<unpackLastByte
    sty z:<unpackPrevByte
    sta z:<unpackLastByte
    ldy z:<unpackLastByte
    sty a:VMDATAH
    dex
    bne @nextBit
    dec z:<unpackSize
    bne @nextMask
    plb
    rep #$10
    .i16
    rts

; LZ-decompresses entry A to setupGfxBuffer (Lz_DecompressFar), then MaskHist_UnpackToVram.
Setup_UnpackLzEntryToVram:
    asl a
    asl a
    asl a
    tax
    lda f:SetupGfx_Entries,x
    sta z:<gfxEntrySourceBank
    sta z:<lzBankPair
    lda f:SetupGfx_Entries+2,x
    sta z:<gfxEntrySource
    lda f:SetupGfx_Entries+4,x
    sta z:<gfxEntryVramAddr
    lda f:SetupGfx_Entries+6,x
    sta z:<gfxEntrySize
    .i16
    ldy #.loword(setupGfxBuffer)
    ldx z:<gfxEntrySource
    .a16
    lda #$007F
    sta z:<(lzBankPair+1)
    lda z:<lzBankPair
    jsl Lz_DecompressFar
    sep #$20
    .a8
    lda #$7F
    sta z:<(setupSrcPtr+2)
    rep #$20
    .a16
    lda #.loword(setupGfxBuffer)
    sta z:<setupSrcPtr
    lda z:<gfxEntryVramAddr
    sta f:VMADDL
    lda z:<gfxEntrySize
    sta z:<unpackSize
    stz z:<unpackLastByte
    stz z:<unpackPrevByte
    jmp MaskHist_UnpackToVram

; LZ-decompresses entry A to setupGfxBuffer, then MaskHist_UnpackToVramHigh.
Setup_UnpackLzEntryToVramHigh:
    asl a
    asl a
    asl a
    tax
    lda f:SetupGfx_Entries,x
    sta z:<gfxEntrySourceBank
    sta z:<lzBankPair
    lda f:SetupGfx_Entries+2,x
    sta z:<gfxEntrySource
    lda f:SetupGfx_Entries+4,x
    sta z:<gfxEntryVramAddr
    lda f:SetupGfx_Entries+6,x
    sta z:<gfxEntrySize
    .i16
    ldy #.loword(setupGfxBuffer)
    ldx z:<gfxEntrySource
    .a16
    lda #$007F
    sta z:<(lzBankPair+1)
    lda z:<lzBankPair
    jsl Lz_DecompressFar
    sep #$20
    .a8
    lda #$7F
    sta z:<(setupSrcPtr+2)
    rep #$20
    .a16
    lda #.loword(setupGfxBuffer)
    sta z:<setupSrcPtr
    lda z:<gfxEntryVramAddr
    sta f:VMADDL
    lda z:<gfxEntrySize
    sta z:<unpackSize
    stz z:<unpackLastByte
    stz z:<unpackPrevByte
    jmp MaskHist_UnpackToVramHigh

; Loads palette id A (address from SetupGfx_PaletteAddrs, 32 bytes in bank C2) into palette row X & $0F of
; bgPaletteShadow by WRAM DMA and records it in paletteRowIds.
Setup_LoadPaletteRow:
    sep #$20
    .a8
    sta a:paletteRowIds,x
    rep #$20
    .a16
    tay
    txa
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #.loword(bgPaletteShadow)
    sta f:WMADDL
    tya
    asl a
    tax
    lda f:SetupGfx_PaletteAddrs,x
    sta f:A1TL7
    lda #$0020
    sta f:DASL7
    sep #$20
    .a8
    lda #$00
    sta f:WMADDH
    lda #DMAP_1REG
    sta f:DMAP7
    lda #<WMDATA
    sta f:BBAD7
    lda #$C2
    sta f:A1B7
    lda #DMA_CH7
    sta f:MDMAEN
    rep #$20
    .a16
    rts

; Records palette id A for row X in paletteRowIds, then falls into Setup_CopyPaletteRow.
Setup_SetPaletteRow:
    sep #$20
    .a8
    sta a:paletteRowIds,x
    rep #$20
    .a16

; Copies palette id A into palette row X of bgPaletteShadow by CPU loop.
Setup_CopyPaletteRow:
    tay
    txa
    .a16
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #.loword(bgPaletteShadow)
    sta z:<setupSrcPtr
    lda #$C200
    sta z:<(paletteCopySource+1)
    tya
    asl a
    tax
    lda f:SetupGfx_PaletteAddrs,x
    sta z:<paletteCopySource
    .i16
    ldy #$0000
@copyColor:
    lda [<paletteCopySource],y
    sta (<setupSrcPtr),y
    iny
    iny
    cpy #$0020
    bcc @copyColor
    rts

; Empty routine (RTS); target of the skip-word opcodes.
Setup_DoNothing:
    rts
