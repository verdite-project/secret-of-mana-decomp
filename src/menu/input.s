; menu/input.s
; C0:324A-C0:3800
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Menu_StartRepeatDelay, Menu_ComparePadHigh, Menu_GetPadOffset, Menu_ButtonHandlerIndex
.export Menu_ButtonHandlers, Menu_IdleHandlers, Menu_HelpTextPointers, Menu_StatusTextPointers

; If no direction was held before: menuPollTimer = $F2 (auto-repeat delay).
Menu_StartRepeatDelay:
    jsr Menu_GetPadOffset
    lda a:.loword(menuPreviousPads+1),x
    .a8
    and #.hibyte(JOY_RIGHT|JOY_LEFT|JOY_DOWN|JOY_UP)
    bne @done
    lda #$F2
    sta a:.loword(menuPollTimer)
@done:
    rts

; Out: X = 2 * menuController (pad offset); Z set when the pad's high byte equals its value at the
; previous dispatch (menuPreviousPads+1). A 8-bit, high byte cleared.
Menu_ComparePadHigh:
    .a8
    lda #$00
    xba
    lda f:menuController
    asl a
    tax
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    rts

; X = 2 * menuController. A preserved.
Menu_GetPadOffset:
    pha
    .a8
    lda #$00
    xba
    lda f:menuController
    asl a
    tax
    pla
    rts

; X = 2 * (menuButtonIndex * 11 + menuState).
Menu_ButtonHandlerIndex:
    .a8
    lda #$00
    xba
    lda a:.loword(menuButtonIndex)
    sta a:.loword(mulPartial)
    asl a
    asl a
    asl a
    clc
    adc a:.loword(mulPartial)
    adc a:.loword(mulPartial)
    adc a:.loword(mulPartial)
    adc f:menuState
    rep #$20
    .a16
    asl a
    tax
    sep #$20
    .a8
    rts

; Empty handler (RTS).
Menu_IgnoreButton:
    rts

; Button x state matrix: 12 buttons (A X L R B Y Select Start Up Down Left Right) of 11
; states; entry = button * 11 + state.
Menu_ButtonHandlers:
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(WindowEdit_AdjustWithA)
    .addr .loword(ControllerEdit_PickA)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(WindowEdit_AdjustWithX)
    .addr .loword(ControllerEdit_PickX)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(ControllerEdit_ToggleOption)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_PageToWeaponLevels)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(ControllerEdit_ToggleOption)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_PageToMagicLevels)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(FileMenu_Confirm)
    .addr .loword(SaveMenu_SelectSlot)
    .addr .loword(FileSubmenu_Confirm)
    .addr .loword(NameEntry_AddChar)
    .addr .loword(ActionGrid_ToggleEdit)
    .addr .loword(WindowEdit_Accept)
    .addr .loword(ControllerEdit_PickB)
    .addr .loword(Status_NextCharacter)
    .addr .loword(Menu_SelectOrConfirmItem)
    .addr .loword(Menu_SelectOrConfirmItem)
    .addr .loword(SaveMenu_ConfirmSave)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_ExitOnPress)
    .addr .loword(Menu_ReturnToFileSelect)
    .addr .loword(NameEntry_YDeletes)
    .addr .loword(ActionGrid_CancelOrExit)
    .addr .loword(WindowEdit_AdjustWithY)
    .addr .loword(ControllerEdit_PickY)
    .addr .loword(Menu_ExitOnPress)
    .addr .loword(Menu_ExitSelection)
    .addr .loword(Menu_ExitSelection)
    .addr .loword(SaveMenu_CancelConfirm)
    .addr .loword(FileMenu_CursorUp)
    .addr .loword(Menu_ExitOnPress)
    .addr .loword(Menu_ReturnToFileSelect)
    .addr .loword(NameEntry_SelectDeletes)
    .addr .loword(ActionGrid_CancelOrExit)
    .addr .loword(WindowEdit_Revert)
    .addr .loword(ControllerEdit_Revert)
    .addr .loword(Menu_ExitOnPress)
    .addr .loword(Menu_ExitSelection)
    .addr .loword(Menu_ExitSelection)
    .addr .loword(SaveMenu_CancelConfirm)
    .addr .loword(FileMenu_Confirm)
    .addr .loword(SaveMenu_SelectSlot)
    .addr .loword(FileSubmenu_Confirm)
    .addr .loword(NameEntry_Finish)
    .addr .loword(ActionGrid_ToggleEdit)
    .addr .loword(WindowEdit_Accept)
    .addr .loword(ControllerEdit_Exit)
    .addr .loword(Status_NextCharacter)
    .addr .loword(Menu_SelectOrConfirmItem)
    .addr .loword(Menu_SelectOrConfirmItem)
    .addr .loword(SaveMenu_ConfirmSave)
    .addr .loword(FileMenu_CursorUp)
    .addr .loword(FileMenu_CursorUp)
    .addr .loword(FileMenu_CursorUp)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(ActionGrid_Up)
    .addr .loword(WindowEdit_NextStyle)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_TwoColumnCursorUp)
    .addr .loword(Menu_TwoColumnCursorUp)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(FileMenu_CursorDown)
    .addr .loword(FileMenu_CursorDown)
    .addr .loword(FileMenu_CursorDown)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(ActionGrid_Down)
    .addr .loword(WindowEdit_PrevStyle)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_TwoColumnCursorDown)
    .addr .loword(Menu_TwoColumnCursorDown)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(NameEntry_CursorLeft)
    .addr .loword(ActionGrid_Left)
    .addr .loword(WindowEdit_PrevPattern)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_TwoColumnCursorLeft)
    .addr .loword(Menu_TwoColumnCursorLeft)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(NameEntry_CursorRight)
    .addr .loword(ActionGrid_Right)
    .addr .loword(WindowEdit_NextPattern)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_TwoColumnCursorRight)
    .addr .loword(Menu_TwoColumnCursorRight)
    .addr .loword(Menu_IgnoreButton)

; Handler of each state when no button is held.
Menu_IdleHandlers:
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(NameEntry_ResetRepeat)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(ControllerEdit_Release)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)
    .addr .loword(Menu_IgnoreButton)

; 24-bit pointers to the help texts (title_help) and the status texts.
Menu_HelpTextPointers:
    .faraddr Text_TitleHelp
    .faraddr Text_TitleHelp+157
    .faraddr Text_TitleHelp+265
    .faraddr Text_TitleHelp+403
    .faraddr Text_TitleHelp+560
    .faraddr Text_StatusScreen
    .faraddr Text_StatusScreen+136
    .faraddr Text_StatusScreen+275
    .faraddr Text_StatusScreen+476

; 16-bit pointers into the status text (bank C7).
Menu_StatusTextPointers:
    .addr .loword(Text_StatusScreen+578)
    .addr .loword(Text_StatusScreen+590)
    .addr .loword(Text_StatusScreen+599)
    .addr .loword(Text_StatusScreen+608)
    .addr .loword(Text_StatusScreen+617)
    .addr .loword(Text_StatusScreen+629)
    .addr .loword(Text_StatusScreen+639)
    .addr .loword(Text_StatusScreen+646)
    .addr .loword(Text_StatusScreen+656)
    .addr .loword(Text_StatusScreen+662)
    .addr .loword(Text_StatusScreen+672)
    .addr .loword(Text_StatusScreen+679)
    .addr .loword(Text_StatusScreen+688)
    .addr .loword(Text_StatusScreen+699)
    .addr .loword(Text_StatusScreen+711)
    .addr .loword(Text_StatusScreen+719)

; Help text streams 0-4 of Menu_HelpTextPointers: file screen, save confirmation, window edit, naming, action grid.
Text_TitleHelp:
    .incbin "assets/event/title_help.bin"

; No code or table refers to this block.
Unused_OldStatusNames:
    .incbin "assets/misc/old_status_names.bin"
    .incbin "rom/C037AD.bin"
