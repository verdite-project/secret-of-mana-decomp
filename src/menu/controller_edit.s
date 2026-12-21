; menu/controller_edit.s
; C7:6DAB-C7:7001
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export ControllerEdit_Init, ControllerEdit_BuildOrder, ControllerEdit_RedrawOption
.export ControllerEdit_RotateNext, ControllerEdit_RotatePrevious, ControllerEdit_FindConfig
.export ControllerEdit_CopyOrder, ControllerEdit_FlipOption, Menu_StoreControllerConfig
.export Menu_RevertControllerConfig, Menu_BackupControllerConfig

; Set-up of the controller-edit screen (state 6): help text 7, backs up controllerConfig,
; draws the screen, builds the button order, mirrors the option picture when set;
; menuCursor = 0, textLine = 0, menuPreviousPads cleared, no button picked
; (controllerEditFirstPick = 4), menuModeFlags bit 7 cleared. JSL.
ControllerEdit_Init:
    .a8
    lda #$07
    sta a:.loword(menuHelpText)
    jsl Menu_BackupControllerConfig
    jsl Menu_DrawScreenFar
    jsl Menu_HideAllSpritesFar
    jsl Menu_UploadOamFar
    jsl Menu_LoadHighlightColours
    jsl ControllerEdit_BuildOrder
    jsl ControllerEdit_CopyOrder
    ldx a:.loword(menuCharacterController)
    lda a:.loword(controllerConfigEdit),x
    and #$03
    beq @upload
    jsl ControllerEdit_SwapOptionTiles
@upload:
    jsl Menu_UploadTilemapFar
    stz a:.loword(menuCursor)
    stz a:.loword(textLine)
    jsl Menu_ClearTimersFar
    .i16
    ldx #$0006
@clearState:
    stz a:.loword(menuState),x
    dex
    bne @clearState
    lda #$04
    sta a:.loword(controllerEditFirstPick)
    lda #MENU_VALUE_CHANGED
    trb a:.loword(menuModeFlags)
    rtl

; Builds controllerButtonOrder from the config of menuCharacterController (identity order,
; then the swaps of bits 2-7) and draws the buttons. JSL.
ControllerEdit_BuildOrder:
    .a8
    lda #$03
    .i16
    ldx #$0004
@identityOrder:
    sta a:.loword(controllerButtonOrder-1),x
    dec a
    dex
    bne @identityOrder
    ldx a:.loword(menuCharacterController)
    lda a:.loword(controllerConfigEdit),x
    lsr a
    lsr a
    jsr ControllerEdit_ApplySwaps
    jsr ControllerEdit_DrawButtons
    rtl

; Redraws the option picture (widget at Menu_ControllerWidgets+1) and mirrors it when the
; option is set. JSL.
ControllerEdit_RedrawOption:
    stz a:.loword(menuBlockAttr)
    phb
    .a8
    lda #$C7
    pha
    plb
    .i16
    ldy #.loword(Menu_ControllerWidgets+1)
    jsl Menu_DrawOptionPictureFar
    plb
    ldx a:.loword(menuCharacterController)
    lda a:.loword(controllerConfigEdit),x
    and #$03
    beq @done
    jsl ControllerEdit_SwapOptionTiles
@done:
    rtl

; Draws the 4 button pictures (ControllerEdit_ButtonTiles by controllerButtonOrder) into
; their frames (menuFrameList + $42), keeping the palette bits.
ControllerEdit_DrawButtons:
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(buttonListIndex)
@nextButton:
    lda a:.loword(buttonListIndex)
    asl a
    asl a
    tax
    lda a:.loword(menuFrameList),x
    clc
    adc #$0042
    pha
    lda a:.loword(buttonListIndex)
    tax
    lda a:.loword(controllerButtonOrder),x
    and #$00FF
    asl a
    tax
    lda f:ControllerEdit_ButtonTiles,x
    .i16
    ldy #$0007
    plx
    pha
    lda a:.loword(menuTilemap),x
    and #$1C00
    sta a:.loword(keptTileAttr)
    pla
    ora a:.loword(keptTileAttr)
@putTile:
    sta a:.loword(menuTilemap),x
    inc a
    inc a
    sta a:.loword(menuTilemap+64),x
    inc a
    inc a
    inx
    inx
    dey
    bne @putTile
    inc a:.loword(buttonListIndex)
    lda #$0004
    cmp a:.loword(buttonListIndex)
    bne @nextButton
    sep #$20
    .a8
    rts

; Changes the button at menuCursor to the next picture. JSL.
ControllerEdit_RotateNext:
    .a8
    lda #$01
    bra ControllerEdit_Rotate

; Changes the button at menuCursor to the previous picture. JSL.
ControllerEdit_RotatePrevious:
    .a8
    lda #$FF

; In: A = step ($01 next, $FF previous). Steps the picture at menuCursor in controllerButtonOrder +0; in the
; edited order (+4, first re-copied from the pre-edit copy at +8) the position that showed the new picture
; gets the old one; redraws, change pending (menuFlags bit 1, menuModeFlags bit 7).
ControllerEdit_Rotate:
    sta a:.loword(uiLoopCount)
    .i16
    ldx #$0004
@copyOrder:
    lda a:.loword(controllerButtonOrder+7),x
    sta a:.loword(controllerButtonOrder+3),x
    dex
    bne @copyOrder
    .a8
    lda #$00
    xba
    lda a:.loword(menuCursor)
    tax
    lda a:.loword(controllerButtonOrder),x
    clc
    adc a:.loword(uiLoopCount)
    and #$03
    sta a:.loword(controllerButtonOrder),x
    pha
    txy
    ldx #$FFFF
@findPicture:
    inx
    cmp a:.loword(controllerButtonOrder+4),x
    bne @findPicture
    lda a:.loword(controllerButtonOrder+4),y
    sta a:.loword(controllerButtonOrder+4),x
    pla
    sta a:.loword(controllerButtonOrder+4),y
    jsr ControllerEdit_DrawButtons
    lda #MENU_UPLOAD_TILEMAP
    tsb a:.loword(menuFlags)
    lda #MENU_VALUE_CHANGED
    tsb a:.loword(menuModeFlags)
    rtl

; Finds the swap mask (ControllerEdit_SwapMasks, 24 tries) whose order equals the edited
; order (controllerButtonOrder+4) and stores it in the working config, keeping the option
; bits; when none matches, the last mask stays. JSL (ControllerEdit_Release).
ControllerEdit_FindConfig:
    .i16
    ldx #$0000
    stx a:.loword(swapMaskIndex)
    .a8
    lda #$18
    sta a:.loword(configTriesLeft)
@tryNext:
    lda a:.loword(configTriesLeft)
    beq @done
    ldx a:.loword(swapMaskIndex)
    lda f:ControllerEdit_SwapMasks,x
    sta a:.loword(swapMaskBits)
    inx
    stx a:.loword(swapMaskIndex)
    ldx a:.loword(menuCharacterController)
    lda a:.loword(controllerConfigEdit),x
    and #$03
    ora a:.loword(swapMaskBits)
    sta a:.loword(controllerConfigEdit),x
    jsl ControllerEdit_BuildOrder
    jsr ControllerEdit_CompareOrders
    php
    dec a:.loword(configTriesLeft)
    plp
    bne @tryNext
    jsl ControllerEdit_CopyOrder
@done:
    rtl

; Compares controllerButtonOrder +0-3 (the order built from the config) with the edited order at +4.
; Out: Z set when equal. A 8-bit, X 16-bit.
ControllerEdit_CompareOrders:
    .a8
    lda #$04
    .i16
    ldx #$0000
@compareByte:
    xba
    lda a:.loword(controllerButtonOrder),x
    cmp a:.loword(controllerButtonOrder+4),x
    bne @done
    inx
    xba
    dec a
    bne @compareByte
@done:
    rts

; Copies controllerButtonOrder to +4 and +8. JSL.
ControllerEdit_CopyOrder:
    .i16
    ldx #$0004
@copyByte:
    lda a:.loword(controllerButtonOrder-1),x
    sta a:.loword(controllerButtonOrder+3),x
    sta a:.loword(controllerButtonOrder+7),x
    dex
    bne @copyByte
    rtl

; Applies to controllerButtonOrder the swaps (ControllerEdit_SwapPairs) selected by bits
; 0-6 of A.
ControllerEdit_ApplySwaps:
    xba
    .i16
    ldy #$0000
    .a8
    lda #$00
    xba
@nextSwap:
    lsr a
    bcc @next
    pha
    phy
    tya
    asl a
    tax
    lda f:ControllerEdit_SwapPairs,x
    tay
    lda f:ControllerEdit_SwapPairs+1,x
    tax
    lda a:.loword(controllerButtonOrder),x
    pha
    lda a:.loword(controllerButtonOrder),y
    sta a:.loword(controllerButtonOrder),x
    pla
    sta a:.loword(controllerButtonOrder),y
    ply
    pla
@next:
    iny
    cpy #$0007
    bne @nextSwap
    rts

; Flips the option bits of the working config, then falls through into
; ControllerEdit_SwapOptionTiles to mirror the option picture. JSL.
ControllerEdit_FlipOption:
    ldx a:.loword(menuCharacterController)
    .a8
    lda #$03
    eor a:.loword(controllerConfigEdit),x
    sta a:.loword(controllerConfigEdit),x

; Mirrors the option picture: swaps the tilemap words at $6C/$B0, $6E/$AE and $70/$AC,
; flipping each (eor $C000), and requests the tilemap upload (menuFlags bit 1). JSL.
ControllerEdit_SwapOptionTiles:
    .i16
    ldx #$006C
    ldy #$00B0
    rep #$20
    .a16
    lda #$0003
    sta a:.loword(tileColumnsLeft)
@swapWord:
    lda a:.loword(menuTilemap),x
    pha
    lda a:.loword(menuTilemap),y
    eor #$C000
    sta a:.loword(menuTilemap),x
    pla
    eor #$C000
    sta a:.loword(menuTilemap),y
    inx
    inx
    dey
    dey
    dec a:.loword(tileColumnsLeft)
    bne @swapWord
    sep #$20
    .a8
    lda #MENU_UPLOAD_TILEMAP
    tsb a:.loword(menuFlags)
    rtl

; Stores controllerConfigEdit into controllerConfig and controllerConfigCopy. JSL.
Menu_StoreControllerConfig:
    .i16
    ldx #$0003
@storeConfig:
    lda a:.loword(controllerConfigEdit-1),x
    sta z:controllerConfig-1,x
    sta f:controllerConfigCopy-1,x
    dex
    bne @storeConfig
    rtl

; Restores controllerConfig from controllerConfigSaved, then falls through into
; Menu_BackupControllerConfig. JSL.
Menu_RevertControllerConfig:
    .i16
    ldx #$0003
@restoreConfig:
    lda a:.loword(controllerConfigSaved-1),x
    sta z:controllerConfig-1,x
    dex
    bne @restoreConfig

; Backs up controllerConfig to controllerConfigEdit and controllerConfigSaved and keeps
; only its option bits while the menu runs (default button layout). JSL.
Menu_BackupControllerConfig:
    .i16
    ldx #$0003
@backupConfig:
    lda z:controllerConfig-1,x
    sta a:.loword(controllerConfigEdit-1),x
    sta a:.loword(controllerConfigSaved-1),x
    .a8
    and #$03
    sta z:controllerConfig-1,x
    dex
    bne @backupConfig
    rtl

; Position pairs swapped by bits 0-5 of the swap mask.
ControllerEdit_SwapPairs:
    .byte $00, $03
    .byte $01, $02
    .byte $01, $03
    .byte $00, $02
    .byte $00, $01
    .byte $02, $03

; First tile of each of the 4 button pictures.
ControllerEdit_ButtonTiles:
    .word $2094, $20B0, $20CC, $20E8

; Swap masks tried by ControllerEdit_FindConfig.
ControllerEdit_SwapMasks:
    .byte $00, $80, $08, $88, $90, $10, $40, $C0
    .byte $60, $E0, $38, $44, $48, $C8, $20, $A0
    .byte $30, $4C, $1C, $50, $84, $04, $70, $0C
