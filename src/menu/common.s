; menu/common.s
; C0:28FF-C0:2AC7
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Ui_WaitForVblank, Menu_FadeOut, Menu_FadeIn, Menu_FindCharacterController
.export WeaponLevels_FillTopStrip, Menu_DrawCharacterName, Ui_PlaySoundEffect
.export Menu_CountEventFlagsEqualOne, Save_CountSlotFlags, Menu_CursorSprites, Menu_ModeStates
.export Menu_WidgetHandlers, Menu_StateInits

; Waits for the start of the next vblank (HVBJOY bit 7).
Ui_WaitForVblank:
    lda f:HVBJOY
    .a8
    and #HVBJOY_VBLANK
    bne Ui_WaitForVblank
@waitStart:
    lda f:HVBJOY
    and #HVBJOY_VBLANK
    beq @waitStart
    rts

; Fades the screen out over 8 frames (skipped when menuModeFlags bit 4).
Menu_FadeOut:
    lda f:menuModeFlags
    .a8
    bit #MENU_SKIP_FADES
    bne @done
    lda #$0F
@fadeStep:
    pha
    jsr Ui_WaitForVblank
    pla
    sta f:INIDISP
    dec a
    dec a
    cmp #$FF
    bne @fadeStep
    lda #$00
    sta f:INIDISP
@done:
    rts

; Plays the open sound (except on the file screen) and fades the screen in.
Menu_FadeIn:
    lda a:.loword(menuState)
    beq @fadeIn
    .a8
    lda #UI_SFX_OPEN
    jsr Ui_PlaySoundEffect
@fadeIn:
    lda #$00
@fadeStep:
    pha
    jsr Ui_WaitForVblank
    pla
    sta f:INIDISP
    inc a
    inc a
    cmp #$0F
    bcc @fadeStep
    jsr Ui_WaitForVblank
    lda #INIDISP_BRIGHTNESS_MAX
    sta f:INIDISP
    rts

; menuCharacterController = the first controller (0-2) whose controllerCharMask (bits 0-6)
; equals the bit of menuCharacter (1, 2 or 4), 0 if none; clears menuCharacterControllerHigh (the word is read by ldx). DB = $7E inside.
Menu_FindCharacterController:
    phb
    .a8
    lda #$7E
    pha
    plb
    lda f:menuCharacter
    asl a
    bne @findController
    inc a
@findController:
    .i16
    ldx #$0000
    sta a:.loword(targetCharMask)
@nextController:
    lda z:controllerCharMask,x
    and #$7F
    cmp a:.loword(targetCharMask)
    beq @store
    inx
    cpx #$0003
    bne @nextController
    ldx #$0000
@store:
    txa
    sta a:.loword(menuCharacterController)
    lda #$00
    sta a:.loword(menuCharacterControllerHigh)
    plb
    rts

; From Menu_RedrawLayout: on the weapon levels screen with menuCharacter 0, fills two 10-word
; strips of menuTilemap (offset $68 and $A8, rows 1-2 from column 20) with $1414.
WeaponLevels_FillTopStrip:
    lda a:.loword(menuState)
    .a8
    cmp #MENU_STATE_WEAPON_LEVELS
    bne @done
    lda f:menuCharacter
    bne @done
    .i16
    ldx #$0068
    ldy #$0014
    lda #$14
@fillRow:
    sta a:.loword(menuTilemap),x
    sta a:.loword(menuTilemap+64),x
    inx
    dey
    bne @fillRow
@done:
    rts

; Writes the 2-byte text stream $57, menuCharacter (the character's name) to menuTextBuffer (the address of menuOam) and draws
; it with MenuText_RenderFar at VRAM $6360 (X = 2, renderRowsLeft = 1, $180 bytes, row step $C0).
; JSL, returns RTL.
Menu_DrawCharacterName:
    .a8
    lda #$57
    sta a:.loword(menuTextBuffer)
    lda f:menuCharacter
    sta a:.loword(menuTextBuffer+1)
    .i16
    ldx #$0002
    phx
    ldx #$6360
    stx a:.loword(textVramAddr)
    ldx #$0180
    stx a:.loword(uiDmaSize)
    ldx #$00C0
    stx a:.loword(textRowVramStep)
    lda #$01
    sta a:.loword(renderRowsLeft)
    plx
    jsl MenuText_RenderFar
    rtl

; Plays UI sound A: copies the 4-byte command Ui_SoundCommands[A] to soundCommand and
; calls Sound_Command. A, X and Y are not preserved.
Ui_PlaySoundEffect:
    tax
    phb
    .a8
    lda #$00
    pha
    plb
    txa
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    tax
    sep #$20
    .a8
    .i16
    ldy #$0000
    lda #$04
@copyByte:
    xba
    lda f:Ui_SoundCommands,x
    sta a:soundCommand,y
    inx
    iny
    xba
    dec a
    bne @copyByte
    plb
    jsl Sound_Command
    rts

; Out: A = how many of the event flags $90-$97 (eventFlags, DB = $7E) equal 1; Y = A. JSL,
; returns RTL.
Menu_CountEventFlagsEqualOne:
    phx
    .i16
    ldx #$0000
    ldy #$0000
@nextFlag:
    lda a:.loword(eventFlags+$90),x
    inx
    .a8
    cmp #$01
    bne @next
    iny
@next:
    cpx #$0008
    bne @nextFlag
    tya
    plx
    rtl

; Counts the event flags $90-$97 whose value is 1 in a save slot: 8 nibbles in the 4 SRAM
; bytes SRAM_SLOTS+SaveSlot::packedFlags+$48+X (flag $90 is byte $48 of packedFlags).
; In: X = slot offset, A 8-bit. Out: Y = count. Far (RTL); caller Save_CountSavedFlags.
Save_CountSlotFlags:
    .i16
    ldy #$0000
    .a8
    lda #$04
@nextByte:
    xba
    lda f:SRAM_SLOTS+SaveSlot::packedFlags+$48,x
    pha
    and #$0F
    cmp #$01
    bne @checkHighNibble
    iny
@checkHighNibble:
    pla
    and #$F0
    cmp #$10
    bne @next
    iny
@next:
    inx
    xba
    dec a
    bne @nextByte
    rtl

; UI sound commands, 4 bytes each (soundCommand + 3 operands): 0-7 sound effects
; $13 $14 $07 $A4 $0C $0D $0E $A3, 8 = play song $12.
Ui_SoundCommands:
    .byte $02, $13, $0F, $00
    .byte $02, $14, $0F, $00
    .byte $02, $07, $0F, $00
    .byte $02, $A4, $0F, $00
    .byte $02, $0C, $0F, $00
    .byte $02, $0D, $0F, $00
    .byte $02, $0E, $0F, $00
    .byte $02, $A3, $0F, $00
    .byte $01, $12, $02, $FF

; First OAM offset and sprite count of the cursor of each character (3 = editing).
Menu_CursorSprites:
    .byte $10, $08
    .byte $30, $08
    .byte $50, $10
    .byte $00, $04

; Menu mode (A of Menu_RunScreen) -> first menuState.
Menu_ModeStates:
    .byte $03, $07, $09, $04, $06, $05, $00, $01

; Widget routines of Menu_DrawLayoutWidgets, by widget number 1-9 (index (n - 1) * 2).
Menu_WidgetHandlers:
    .addr .loword(Menu_WidgetFrame)
    .addr .loword(Menu_WidgetBlockWithAttr)
    .addr .loword(Menu_WidgetControllerBlock)
    .addr .loword(Menu_WidgetBlock4x4)
    .addr .loword(Menu_WidgetMagicLevelsBlock)
    .addr .loword(Menu_WidgetWeaponLevelsBlock)
    .addr .loword(Menu_WidgetOptionPicture)
    .addr .loword(Menu_WidgetSliderTrack)
    .addr .loword(Menu_WidgetCheckerGrid)

; Set-up routine of each menuState (JSL into bank C7).
Menu_StateInits:
    .addr .loword(Menu_InitFileSelect)
    .addr .loword(Menu_InitSave)
    .addr .loword(Menu_InitFileSubmenu)
    .addr .loword(Menu_InitNaming)
    .addr .loword(Menu_InitActionGrid)
    .addr .loword(Menu_InitWindowEdit)
    .addr .loword(Menu_InitControllerEdit)
    .addr .loword(Menu_InitStatus)
    .addr .loword(Menu_InitMagicLevels)
    .addr .loword(Menu_InitWeaponLevels)
    .addr .loword(Menu_InitSaveConfirm)

; Menu_StateInits entry of state 8 (magic levels): MagicLevels_Init.
Menu_InitMagicLevels:
    jsl MagicLevels_Init
    rts

; Menu_StateInits entry of state 9 (weapon levels): WeaponLevels_Init.
Menu_InitWeaponLevels:
    jsl WeaponLevels_Init
    rts

; Menu_StateInits entry of state 7 (status): Status_Init.
Menu_InitStatus:
    jsl Status_Init
    rts

; Menu_StateInits entry of state 4 (action grid): ActionGrid_Init.
Menu_InitActionGrid:
    jsl ActionGrid_Init
    rts

; Menu_StateInits entry of state 3 (naming): NameEntry_Init.
Menu_InitNaming:
    jsl NameEntry_Init
    rts

; Menu_StateInits entry of state 0 (file select): FileMenu_Init.
Menu_InitFileSelect:
    jsl FileMenu_Init
    rts

; Menu_StateInits entry of state 2 (file submenu): FileSubmenu_Init.
Menu_InitFileSubmenu:
    jsl FileSubmenu_Init
    rts

; Menu_StateInits entry of state 1 (save): SaveMenu_Init.
Menu_InitSave:
    jsl SaveMenu_Init
    rts

; Menu_StateInits entry of state 10 (save confirmation): SaveConfirm_Init.
Menu_InitSaveConfirm:
    jsl SaveConfirm_Init
    rts

; Menu_StateInits entry of state 5 (window edit): WindowEdit_Init.
Menu_InitWindowEdit:
    jsl WindowEdit_Init
    rts

; Menu_StateInits entry of state 6 (controller edit): ControllerEdit_Init.
Menu_InitControllerEdit:
    jsl ControllerEdit_Init
    rts
