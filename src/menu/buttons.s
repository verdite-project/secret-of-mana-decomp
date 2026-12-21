; menu/buttons.s
; C0:2B06-C0:324A
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Menu_DispatchButtons, Menu_ReadPads, WindowEdit_AdjustWithA, WindowEdit_AdjustWithX
.export WindowEdit_AdjustWithY, WindowEdit_Accept, WindowEdit_Revert, WindowEdit_NextStyle
.export WindowEdit_PrevStyle, WindowEdit_PrevPattern, WindowEdit_NextPattern, FileMenu_CursorUp
.export FileMenu_CursorDown, FileMenu_Confirm, Menu_PageToMagicLevels, Menu_PageToWeaponLevels
.export Menu_SelectOrConfirmItem, Menu_TwoColumnCursorUp, Menu_TwoColumnCursorDown
.export Menu_TwoColumnCursorLeft, Menu_TwoColumnCursorRight, SaveMenu_SelectSlot
.export SaveMenu_ConfirmSave, SaveMenu_CancelConfirm, FileSubmenu_Confirm, Status_NextCharacter
.export ActionGrid_ToggleEdit, ActionGrid_Up, ActionGrid_Down, ActionGrid_Left, ActionGrid_Right
.export ControllerEdit_Revert, ControllerEdit_Exit, ActionGrid_CancelOrExit, Menu_ExitOnPress
.export Menu_ReturnToFileSelect, ControllerEdit_PickA, ControllerEdit_PickB, ControllerEdit_PickX
.export ControllerEdit_PickY, ControllerEdit_Release, ControllerEdit_ToggleOption
.export Menu_ExitSelection, NameEntry_AddChar, NameEntry_SelectDeletes, NameEntry_YDeletes
.export NameEntry_Finish, NameEntry_CursorLeft, NameEntry_CursorRight, NameEntry_ResetRepeat

; Calls the Menu_ButtonHandlers entry of every button held on the menu controller (A, X,
; L, R, B, Y, Select, Start, Up, Down, Left, Right) for menuState, the idle handler when
; none is held, then saves the pads in menuPreviousPads. D = 0.
Menu_DispatchButtons:
    jsr Menu_GetPadOffset
    phx
    stz a:.loword(menuButtonIndex)
    .a8
    lda #$80
    and z:joypadHeld,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$40
    and z:joypadHeld,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$20
    and z:joypadHeld,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$10
    and z:joypadHeld,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$80
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$40
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$20
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$10
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$08
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$04
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$02
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    lda #$01
    and z:joypadHeld+1,x
    jsr Menu_CallButtonHandler
    inc a:.loword(menuButtonIndex)
    jsr Menu_CallIdleHandler
    plx
    lda #$06
    .i16
    ldx #$0000
@savePads:
    xba
    lda z:joypadHeld,x
    sta a:.loword(menuPreviousPads),x
    inx
    xba
    dec a
    bne @savePads
    rts

; If A (the masked button bit) is nonzero, calls Menu_ButtonHandlers[menuButtonIndex * 11
; + menuState].
Menu_CallButtonHandler:
    phx
    beq @done
    jsr Menu_ButtonHandlerIndex
    jsr (.loword(Menu_ButtonHandlers),x)
@done:
    plx
    rts

; When no button is held: calls Menu_IdleHandlers[menuState].
Menu_CallIdleHandler:
    phx
    lda z:joypadHeld,x
    ora z:joypadHeld+1,x
    bne @done
    .a8
    lda #$00
    xba
    lda f:menuState
    asl a
    tax
    jsr (.loword(Menu_IdleHandlers),x)
@done:
    plx
    rts

; Window edit: with Left held calls WindowEdit_DecreaseComponent, with Right held
; WindowEdit_IncreaseComponent and sets menuModeFlags bit 7 (change pending; not set after a
; decrease). In: Y = component, not reloaded between the two calls: a decrease that changes the
; value leaves the last slider position in Y, so with Left and Right both held the increase
; reads and writes editColourRgb + that position.
WindowEdit_AdjustColour:
    jsr Menu_GetPadOffset
    phx
    lda z:joypadHeld+1,x
    .a8
    and #.hibyte(JOY_LEFT)
    beq @checkRight
    jsl WindowEdit_DecreaseComponent
@checkRight:
    plx
    lda z:joypadHeld+1,x
    and #.hibyte(JOY_RIGHT)
    beq @done
    jsl WindowEdit_IncreaseComponent
    lda #MENU_VALUE_CHANGED
    tsb a:.loword(menuModeFlags)
@done:
    rts

; Waits until the automatic joypad read is finished (HVBJOY bit 0), then reads the pads into
; joypadHeld (Joypad_PollFar, called with X 8-bit). Out: A 8-bit, X/Y 16-bit.
Menu_ReadPads:
    lda f:HVBJOY
    .a8
    and #HVBJOY_JOYPAD_BUSY
    bne Menu_ReadPads
    sep #$10
    .i8
    jsl Joypad_PollFar
    rep #$10
    .i16
    rts

; Window edit, A held: adjust component 0.
WindowEdit_AdjustWithA:
    .i16
    ldy #$0000
    bra WindowEdit_AdjustComponent

; Window edit, X held: adjust component 2.
WindowEdit_AdjustWithX:
    .i16
    ldy #$0002
    bra WindowEdit_AdjustComponent

; Window edit, Y held: adjust component 1.
WindowEdit_AdjustWithY:
    .i16
    ldy #$0001

WindowEdit_AdjustComponent:
    jsr WindowEdit_AdjustColour
    rts

; Window edit, B/Start (high pad byte changed): Menu_StoreControllerConfig, then leave
; (menuFlags bit 0).
WindowEdit_Accept:
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    jsl Menu_StoreControllerConfig
    .a8
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
@done:
    rts

; Window edit, Select (high pad byte changed): WindowEdit_RestoreSettings; if a change is pending
; (menuModeFlags bit 7, cleared) cancel sound and WindowEdit_RedrawPreview, else leave
; (menuFlags bit 0) and Menu_StoreControllerConfig.
WindowEdit_Revert:
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    jsl WindowEdit_RestoreSettings
    .a8
    lda #MENU_VALUE_CHANGED
    bit a:.loword(menuModeFlags)
    beq @leave
    jsr Ui_PlayCancelSound
    jsl WindowEdit_RedrawPreview
    lda #MENU_VALUE_CHANGED
    trb a:.loword(menuModeFlags)
    bra @done
@leave:
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
    jsl Menu_StoreControllerConfig
@done:
    rts

; Window edit, Up without A, X or Y held: windowStyle + 1 (mod 8), WindowEdit_RedrawPreview.
WindowEdit_NextStyle:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    bit #JOY_X|JOY_A
    bne @done
    lda z:joypadHeld+1,x
    bit #.hibyte(JOY_Y)
    bne @done
    lda a:.loword(windowStyle)
    inc a
    and #$07
    sta a:.loword(windowStyle)
    jsl WindowEdit_RedrawPreview
@done:
    rts

; Window edit, Down without A, X or Y held: windowStyle - 1 (mod 8), WindowEdit_RedrawPreview.
WindowEdit_PrevStyle:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    bit #JOY_X|JOY_A
    bne @done
    lda z:joypadHeld+1,x
    bit #.hibyte(JOY_Y)
    bne @done
    lda a:.loword(windowStyle)
    dec a
    and #$07
    sta a:.loword(windowStyle)
    jsl WindowEdit_RedrawPreview
@done:
    rts

; Window edit, Left without A, X or Y held: windowPatterns[windowStyle] - 1 (mod 8),
; WindowEdit_RedrawPreview.
WindowEdit_PrevPattern:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    bit #JOY_X|JOY_A
    bne @done
    lda z:joypadHeld+1,x
    bit #.hibyte(JOY_Y)
    bne @done
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda a:.loword(windowPatterns),x
    dec a
    and #$07
    sta a:.loword(windowPatterns),x
    jsl WindowEdit_RedrawPreview
@done:
    rts

; Window edit, Right without A, X or Y held: windowPatterns[windowStyle] + 1 (mod 8),
; WindowEdit_RedrawPreview.
WindowEdit_NextPattern:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    bit #JOY_X|JOY_A
    bne @done
    lda z:joypadHeld+1,x
    bit #.hibyte(JOY_Y)
    bne @done
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda a:.loword(windowPatterns),x
    inc a
    and #$07
    sta a:.loword(windowPatterns),x
    jsl WindowEdit_RedrawPreview
@done:
    rts

; File, save and file-submenu states, Up (high pad byte changed, B/Y/Select/Start not held):
; menuCursor - 1, wrapping to menuItemCount - 1, redrawing the highlight; in the file-select
; state nothing when saveSlotStatus = $FF. Also the Select entry of state 0, which therefore
; never moves the cursor.
FileMenu_CursorUp:
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq FileMenu_CursorDone
    .a8
    and #.hibyte(JOY_START|JOY_SELECT|JOY_Y|JOY_B)
    bne FileMenu_CursorDone
    lda f:menuState
    cmp #MENU_STATE_FILE_SELECT
    bne @moveUp
    lda f:saveSlotStatus
    inc a
    beq FileMenu_CursorDone
@moveUp:
    jsl Menu_UnhighlightItem
    lda a:.loword(menuCursor)
    dec a
    cmp #$FF
    bne @storeCursor
    lda a:.loword(menuItemCount)
    dec a
@storeCursor:
    sta a:.loword(menuCursor)
    jsl Menu_HighlightItem

FileMenu_CursorDone:
    rts

; File, save and file-submenu states, Down: as FileMenu_CursorUp with menuCursor + 1, wrapping
; to 0 at menuItemCount.
FileMenu_CursorDown:
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    .a8
    and #.hibyte(JOY_START|JOY_SELECT|JOY_Y|JOY_B)
    bne FileMenu_CursorDone
    lda f:menuState
    cmp #MENU_STATE_FILE_SELECT
    bne @moveDown
    lda f:saveSlotStatus
    inc a
    beq @done
@moveDown:
    jsl Menu_UnhighlightItem
    lda a:.loword(menuCursor)
    inc a
    cmp a:.loword(menuItemCount)
    bne @storeCursor
    lda #$00
@storeCursor:
    sta a:.loword(menuCursor)
    jsl Menu_HighlightItem
@done:
    rts

; File-select state, B/Start (controller 0's high pad byte changed): confirm sound,
; FileMenu_StartOrContinue.
FileMenu_Confirm:
    lda z:joypadHeld+1
    cmp a:.loword(menuPreviousPads+1)
    beq @done
    jsr Ui_PlayConfirmSound
    jsl FileMenu_StartOrContinue
@done:
    rts

; Weapon-level page, R: to the magic-level page (not for menuCharacter 0), saving the cursor in
; savedWeaponCursor and restoring savedMagicCursor; continues in Menu_SwitchPage (confirm
; sound, hides the item cursor (menuFlags bit 6), leaves (bit 0)).
Menu_PageToMagicLevels:
    lda f:menuCharacter
    beq @done
    .a8
    lda #MENU_STATE_MAGIC_LEVELS
    sta a:.loword(menuNextState)
    lda a:.loword(menuCursor)
    sta a:.loword(savedWeaponCursor)
    lda a:.loword(savedMagicCursor)
    sta a:.loword(menuCursor)
    bra Menu_SwitchPage
@done:
    rts

; Magic-level page, L: to the weapon-level page, swapping the saved cursors the other way;
; falls through into Menu_SwitchPage.
Menu_PageToWeaponLevels:
    .a8
    lda #MENU_STATE_WEAPON_LEVELS
    sta a:.loword(menuNextState)
    lda a:.loword(menuCursor)
    sta a:.loword(savedMagicCursor)
    lda a:.loword(savedWeaponCursor)
    sta a:.loword(menuCursor)

Menu_SwitchPage:
    jsr Ui_PlayConfirmSound
    .a8
    lda #MENU_ITEM_CURSOR
    trb a:.loword(menuFlags)
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
    rts

; Level pages, B/Start (high pad byte changed): the first press sets menuModeFlags bit 3 and
; shows the item cursor (Menu_HighlightItem run with menuState = 6, confirm sound, menuFlags
; bit 6); once bit 3 is set: confirm sound, LevelsPage_ShowDetail.
Menu_SelectOrConfirmItem:
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    .a8
    lda #$08
    bit a:.loword(menuModeFlags)
    bne @confirmItem
    tsb a:.loword(menuModeFlags)
    lda #MENU_ITEM_CURSOR
    and a:.loword(menuFlags)
    bne @done
    lda a:.loword(menuState)
    pha
    lda #MENU_STATE_CONTROLLER
    sta a:.loword(menuState)
    jsl Menu_HighlightItem
    pla
    jsr Ui_PlayConfirmSound
    sta a:.loword(menuState)
    lda #MENU_ITEM_CURSOR
    tsb a:.loword(menuFlags)
    bra @done
@confirmItem:
    jsr Ui_PlayConfirmSound
    jsl LevelsPage_ShowDetail
@done:
    rts

; Level pages, Up while the item cursor is shown: menuCursor - 2; 0 wraps to menuItemCount - 1,
; 1 to menuItemCount - 2.
Menu_TwoColumnCursorUp:
    lda a:.loword(menuFlags)
    .a8
    bit #MENU_ITEM_CURSOR
    beq @done
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    jsl Menu_UnhighlightItem
    lda a:.loword(menuCursor)
    beq @wrapFromColumn0
    cmp #$01
    beq @wrapFromColumn1
    dec a
    dec a
    bra @storeCursor
@wrapFromColumn1:
    lda a:.loword(menuItemCount)
    dec a
    dec a
    bra @storeCursor
@wrapFromColumn0:
    lda a:.loword(menuItemCount)
    dec a
@storeCursor:
    sta a:.loword(menuCursor)
    jsl Menu_HighlightItem
@done:
    rts

; Level pages, Down while the item cursor is shown: menuCursor + 2; 6 wraps to 1, 7 to 0.
Menu_TwoColumnCursorDown:
    lda a:.loword(menuFlags)
    .a8
    bit #MENU_ITEM_CURSOR
    beq @done
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq Menu_TwoColumnCursorLeftDone
    jsl Menu_UnhighlightItem
    lda a:.loword(menuCursor)
    cmp #$06
    beq @wrapToColumn1
    cmp #$07
    beq @wrapToColumn0
    inc a
    inc a
    bra @storeCursor
@wrapToColumn1:
    lda #$01
    bra @storeCursor
@wrapToColumn0:
    lda #$00
@storeCursor:
    sta a:.loword(menuCursor)
    jsl Menu_HighlightItem
@done:
    rts

; Level pages, Left while the item cursor is shown (menuFlags bit 6), high pad byte changed:
; menuCursor - 1, wrapping to menuItemCount - 1.
Menu_TwoColumnCursorLeft:
    lda a:.loword(menuFlags)
    .a8
    bit #MENU_ITEM_CURSOR
    beq Menu_TwoColumnCursorLeftDone
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq Menu_TwoColumnCursorLeftDone
    jsl Menu_UnhighlightItem
    lda a:.loword(menuCursor)
    dec a
    cmp #$FF
    bne @storeCursor
    lda a:.loword(menuItemCount)
    dec a
@storeCursor:
    sta a:.loword(menuCursor)
    jsl Menu_HighlightItem

Menu_TwoColumnCursorLeftDone:
    rts

; Level pages, Right while the item cursor is shown: menuCursor + 1, wrapping to 0 at menuItemCount.
Menu_TwoColumnCursorRight:
    lda a:.loword(menuFlags)
    .a8
    bit #MENU_ITEM_CURSOR
    beq @done
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    jsl Menu_UnhighlightItem
    lda a:.loword(menuCursor)
    inc a
    cmp a:.loword(menuItemCount)
    bne @storeCursor
    lda #$00
@storeCursor:
    sta a:.loword(menuCursor)
    jsl Menu_HighlightItem
@done:
    rts

; Save state, B/Start (Menu_ComparePadHigh): menuNextState = save confirmation, leave (menuFlags
; bit 0), clears menuModeFlags bit 5, confirm sound.
SaveMenu_SelectSlot:
    jsr Menu_ComparePadHigh
    beq @done
    .a8
    lda #MENU_STATE_SAVE_CONFIRM
    sta a:.loword(menuNextState)
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
    lda #MENU_EDITING
    trb a:.loword(menuModeFlags)
    jsr Ui_PlayConfirmSound
@done:
    rts

; Save confirmation, B/Start, unless B was held the frame before: Save_WriteSlot, stores menuCursor
; in SRAM_LAST_SLOT, leaves (menuFlags bit 0, menuModeFlags bit 5 cleared), sound UI_SFX_SAVED.
SaveMenu_ConfirmSave:
    jsr Menu_GetPadOffset
    lda a:.loword(menuPreviousPads+1),x
    .a8
    bit #.hibyte(JOY_B)
    bne @done
    jsl Save_WriteSlot
    lda a:.loword(menuCursor)
    sta f:SRAM_LAST_SLOT
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
    lda #MENU_EDITING
    trb a:.loword(menuModeFlags)
    lda #UI_SFX_SAVED
    jsr Ui_PlaySoundEffect
@done:
    rts

; Save confirmation, Y/Select (Menu_ComparePadHigh): back to the save state, stores menuCursor in
; SRAM_LAST_SLOT, leaves, cancel sound.
SaveMenu_CancelConfirm:
    jsr Menu_ComparePadHigh
    beq @done
    .a8
    lda #MENU_STATE_SAVE
    sta a:.loword(menuNextState)
    lda a:.loword(menuCursor)
    sta f:SRAM_LAST_SLOT
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
    jsr Ui_PlayCancelSound
@done:
    rts

; File submenu, B/Start (Menu_ComparePadHigh): Save_LoadSlot; then FileMenu_StartOrContinue with
; menuCursor = 0 when menuModeFlags bit 2, otherwise leaves the state; bit 2 is cleared always.
FileSubmenu_Confirm:
    jsr Menu_ComparePadHigh
    beq @clearFlag
    jsl Save_LoadSlot
    lda a:.loword(menuModeFlags)
    .a8
    bit #$04
    beq @leaveState
    stz a:.loword(menuCursor)
    jsl FileMenu_StartOrContinue
    bra @clearFlag
@leaveState:
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
@clearFlag:
    lda #$04
    trb a:.loword(menuModeFlags)
    rts

; Status screen, B/Start (Menu_ComparePadHigh): the next character after menuCharacter that is
; present (Menu_NextCharacterIndex, Menu_TestCharacterPresent; two tries), then redraws the status
; state with confirm sound. Y preserved.
Status_NextCharacter:
    phy
    jsr Menu_ComparePadHigh
    beq @done
    lda f:menuCharacter
    jsl Menu_NextCharacterIndex
    tay
    jsl Menu_TestCharacterPresent
    beq @selectCharacter
    tya
    jsl Menu_NextCharacterIndex
    tay
    jsl Menu_TestCharacterPresent
    bne @done
@selectCharacter:
    tya
    sta f:menuCharacter
    .a8
    lda #MENU_STATE_STATUS
    sta a:.loword(menuNextState)
    jsr Ui_PlayConfirmSound
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
@done:
    ply
    rts

; Action grid, B/Start (Menu_ComparePadHigh): when not editing (menuModeFlags bit 5) starts editing:
; confirm sound, Menu_RaiseSpritePriority, ActionGrid_DrawCaptionEdit, sets bit 5; while editing:
; ActionGrid_Apply, leave, clears bit 5.
ActionGrid_ToggleEdit:
    jsr Menu_ComparePadHigh
    beq @done
    lda a:.loword(menuModeFlags)
    .a8
    bit #MENU_EDITING
    bne @endEdit
    jsr Ui_PlayConfirmSound
    jsr Menu_RaiseSpritePriority
    jsl ActionGrid_DrawCaptionEdit
    lda #MENU_EDITING
    tsb a:.loword(menuModeFlags)
    bra @done
@endEdit:
    jsl ActionGrid_Apply
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
    lda #MENU_EDITING
    trb a:.loword(menuModeFlags)
@done:
    rts

; Action grid, Up (Menu_ComparePadHigh), cursor sound: actionGridCell - 4 (wrapping into the previous
; column), Menu_DrawArgumentCharacter, menuFlags bit 2; while editing instead menuCursor - 1
; (wraps), ActionGrid_PlaceLevelCursor, NameEntry_DrawCursor.
ActionGrid_Up:
    jsr Menu_ComparePadHigh
    beq @done
    jsr Ui_PlayCursorSound
    lda a:.loword(menuModeFlags)
    .a8
    bit #MENU_EDITING
    bne @previousChoice
    lda a:.loword(actionGridCell)
    beq @wrapUp
    sec
    sbc #$04
    bcs @storeCell
@wrapUp:
    dec a
@storeCell:
    and #$0F
    sta a:.loword(actionGridCell)
    jsl Menu_DrawArgumentCharacter
    lda #MENU_UPLOAD_OAM
    tsb a:.loword(menuFlags)
    bra @done
@previousChoice:
    lda a:.loword(menuCursor)
    dec a
    cmp #$FF
    bne @storeChoice
    lda a:.loword(menuItemCount)
    dec a
@storeChoice:
    sta a:.loword(menuCursor)
    jsl ActionGrid_PlaceLevelCursor
    jsl NameEntry_DrawCursor
@done:
    rts

; Action grid, Down: as ActionGrid_Up with actionGridCell + 4 (wrapping into the next column) and
; menuCursor + 1.
ActionGrid_Down:
    jsr Menu_ComparePadHigh
    beq @done
    jsr Ui_PlayCursorSound
    lda a:.loword(menuModeFlags)
    .a8
    bit #MENU_EDITING
    bne @nextChoice
    lda a:.loword(actionGridCell)
    cmp #$0F
    beq @wrapDown
    clc
    adc #$04
    cmp #$10
    bcc @storeCell
@wrapDown:
    inc a
@storeCell:
    and #$0F
    sta a:.loword(actionGridCell)
    jsl Menu_DrawArgumentCharacter
    lda #MENU_UPLOAD_OAM
    tsb a:.loword(menuFlags)
    bra @done
@nextChoice:
    lda a:.loword(menuCursor)
    inc a
    cmp a:.loword(menuItemCount)
    bne @storeChoice
    lda #$00
@storeChoice:
    sta a:.loword(menuCursor)
    jsl ActionGrid_PlaceLevelCursor
    jsl NameEntry_DrawCursor
@done:
    rts

; Action grid, Left when not editing (Menu_ComparePadHigh): actionGridCell - 1 (mod 16),
; Menu_DrawArgumentCharacter, menuFlags bit 2, cursor sound.
ActionGrid_Left:
    jsr Menu_ComparePadHigh
    beq @done
    lda a:.loword(menuModeFlags)
    .a8
    bit #MENU_EDITING
    bne @done
    lda a:.loword(actionGridCell)
    dec a
    and #$0F
    sta a:.loword(actionGridCell)
    jsl Menu_DrawArgumentCharacter
    lda #MENU_UPLOAD_OAM
    tsb a:.loword(menuFlags)
    jsr Ui_PlayCursorSound
@done:
    rts

; Action grid, Right when not editing: actionGridCell + 1 (mod 16), as ActionGrid_Left.
ActionGrid_Right:
    jsr Menu_ComparePadHigh
    beq @done
    lda a:.loword(menuModeFlags)
    .a8
    bit #MENU_EDITING
    bne @done
    lda a:.loword(actionGridCell)
    inc a
    and #$0F
    sta a:.loword(actionGridCell)
    jsl Menu_DrawArgumentCharacter
    lda #MENU_UPLOAD_OAM
    tsb a:.loword(menuFlags)
    jsr Ui_PlayCursorSound
@done:
    rts

; Controller edit, Select: if a change is pending (menuModeFlags bit 7, cleared): cancel sound,
; Menu_RevertControllerConfig, ControllerEdit_BuildOrder, ControllerEdit_RedrawOption,
; ControllerEdit_CopyOrder, menuFlags bit 1; otherwise branches to Menu_ExitOnPress.
ControllerEdit_Revert:
    .a8
    lda #MENU_VALUE_CHANGED
    bit a:.loword(menuModeFlags)
    beq Menu_ExitOnPress
    trb a:.loword(menuModeFlags)
    jsr Ui_PlayCancelSound
    jsl Menu_RevertControllerConfig
    jsl ControllerEdit_BuildOrder
    jsl ControllerEdit_RedrawOption
    jsl ControllerEdit_CopyOrder
    lda #MENU_UPLOAD_TILEMAP
    tsb a:.loword(menuFlags)
    rts

; Controller edit, Start: Menu_StoreControllerConfig, then leave when Menu_ComparePadHigh
; (menuFlags bit 0, menuModeFlags bit 5 cleared).
ControllerEdit_Exit:
    jsl Menu_StoreControllerConfig
    jsr Menu_ComparePadHigh
    beq @done
    .a8
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
    lda #MENU_EDITING
    trb a:.loword(menuModeFlags)
@done:
    rts

; Action grid, Y/Select: while editing (menuModeFlags bit 5, cleared): Menu_RaiseSpritePriority,
; cancel sound, ActionGrid_DrawCaptionNormal; otherwise branches to Menu_ExitOnPress.
ActionGrid_CancelOrExit:
    .a8
    lda #MENU_EDITING
    bit a:.loword(menuModeFlags)
    beq Menu_ExitOnPress
    pha
    jsr Menu_RaiseSpritePriority
    pla
    trb a:.loword(menuModeFlags)
    jsr Ui_PlayCancelSound
    jsl ActionGrid_DrawCaptionNormal
    rts

; Leaves the state when Menu_ComparePadHigh (menuFlags bit 0, menuModeFlags bit 5 cleared). Y/Select
; of the save and status states.
Menu_ExitOnPress:
    jsr Menu_ComparePadHigh
    beq @done
    .a8
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
    lda #MENU_EDITING
    trb a:.loword(menuModeFlags)
@done:
    rts

; File submenu, Y/Select (no new-press test): menuNextState = file select, cancel sound, leave.
Menu_ReturnToFileSelect:
    .a8
    lda #MENU_STATE_FILE_SELECT
    sta a:.loword(menuNextState)
    jsr Ui_PlayCancelSound
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
    rts

; Controller edit, A as the only face button held: picks button 3 (ControllerEdit_PickButton).
ControllerEdit_PickA:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    and #JOY_X|JOY_A
    cmp #JOY_A
    bne ControllerEdit_PickDone
    lda z:joypadHeld+1,x
    and #.hibyte(JOY_Y|JOY_B)
    bne ControllerEdit_PickDone
    lda #$03
    bra ControllerEdit_PickButton

; Controller edit, B as the only face button held: picks button 2.
ControllerEdit_PickB:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    and #JOY_X|JOY_A
    bne ControllerEdit_PickDone
    lda z:joypadHeld+1,x
    and #.hibyte(JOY_Y|JOY_B)
    cmp #.hibyte(JOY_B)
    bne ControllerEdit_PickDone
    lda #$02
    bra ControllerEdit_PickButton

; Controller edit, X as the only face button held: picks button 1.
ControllerEdit_PickX:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    and #JOY_X|JOY_A
    cmp #JOY_X
    bne ControllerEdit_PickDone
    lda z:joypadHeld+1,x
    and #.hibyte(JOY_Y|JOY_B)
    bne ControllerEdit_PickDone
    lda #$01
    bra ControllerEdit_PickButton

; Controller edit, Y as the only face button held: picks button 0.
ControllerEdit_PickY:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    .a8
    and #JOY_X|JOY_A
    bne ControllerEdit_PickDone
    lda z:joypadHeld+1,x
    and #.hibyte(JOY_Y|JOY_B)
    cmp #.hibyte(JOY_Y)
    bne ControllerEdit_PickDone
    lda #$00

; Records the picked button A in controllerEditPick, and in controllerEditFirstPick when that is 4
; (none yet); while the two match: the first time sets menuModeFlags bit 6, cursor sound and
; menuCursor = A; Menu_HighlightItem, ControllerEdit_HandleDpad.
ControllerEdit_PickButton:
    pha
    xba
    lda a:.loword(controllerEditFirstPick)
    .a8
    cmp #$04
    bne @storePick
    xba
    sta a:.loword(controllerEditFirstPick)
@storePick:
    pla
    sta a:.loword(controllerEditPick)
    cmp a:.loword(controllerEditFirstPick)
    bne ControllerEdit_PickDone
    sta a:.loword(controllerEditFirstPick)
    pha
    lda #$40
    bit a:.loword(menuModeFlags)
    bne @highlight
    tsb a:.loword(menuModeFlags)
    jsr Ui_PlayCursorSound
    pla
    sta a:.loword(menuCursor)
    pha
@highlight:
    pla
    jsl Menu_HighlightItem
    jsr ControllerEdit_HandleDpad

ControllerEdit_PickDone:
    rts

; Controller edit, idle handler: when nothing is held and a face button was held the frame before:
; confirm sound, Menu_UnhighlightItem, ControllerEdit_FindConfig, ControllerEdit_BuildOrder,
; clears textLine, controllerEditFirstPick = 4, menuFlags bit 1, clears menuModeFlags bit 6.
ControllerEdit_Release:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    ora z:joypadHeld+1,x
    bne @done
    lda a:.loword(menuPreviousPads),x
    ora a:.loword(menuPreviousPads+1),x
    .a8
    and #$C0
    beq @done
    jsr Ui_PlayConfirmSound
    jsl Menu_UnhighlightItem
    jsl ControllerEdit_FindConfig
    jsl ControllerEdit_BuildOrder
    stz a:.loword(textLine)
    lda #$04
    sta a:.loword(controllerEditFirstPick)
    lda #MENU_UPLOAD_TILEMAP
    tsb a:.loword(menuFlags)
    lda #$40
    trb a:.loword(menuModeFlags)
@done:
    rts

; Controller edit, L/R (low pad byte changed): confirm sound, ControllerEdit_FlipOption, change
; pending (menuModeFlags bit 7).
ControllerEdit_ToggleOption:
    jsr Menu_GetPadOffset
    lda z:joypadHeld,x
    cmp a:.loword(menuPreviousPads),x
    beq @done
    jsr Ui_PlayConfirmSound
    jsl ControllerEdit_FlipOption
    .a8
    lda #MENU_VALUE_CHANGED
    tsb a:.loword(menuModeFlags)
@done:
    rts

; Controller edit, high pad byte changed with a face button held: Right ControllerEdit_RotateNext,
; Left ControllerEdit_RotatePrevious, each with cursor sound. On this path X is pulled twice
; whether Left is held or not, dropping the return into ControllerEdit_PickButton (harmless:
; its next instruction is rts).
ControllerEdit_HandleDpad:
    jsr Menu_GetPadOffset
    phx
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    ora z:joypadHeld,x
    .a8
    and #$C0
    beq @done
    lda z:joypadHeld+1,x
    bit #.hibyte(JOY_RIGHT)
    beq @checkLeft
    jsl ControllerEdit_RotateNext
    jsr Ui_PlayCursorSound
@checkLeft:
    plx
    lda z:joypadHeld+1,x
    cmp a:.loword(menuPreviousPads+1),x
    beq @done
    bit #.hibyte(JOY_LEFT)
    beq @done
    jsl ControllerEdit_RotatePrevious
    jsr Ui_PlayCursorSound
@done:
    plx
    rts

; Level pages, Y/Select: hides the item cursor (menuFlags bit 6), clears menuModeFlags bit 3, leaves.
Menu_ExitSelection:
    .a8
    lda #MENU_ITEM_CURSOR
    trb a:.loword(menuFlags)
    lda #$08
    trb a:.loword(menuModeFlags)
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
    rts

; Naming, B, unless B was held the frame before: with fewer than 6 characters, adds the character
; under the cursor (NameEntry_GetCharUnderCursor, carry set = none; NameEntry_PutPickedChar),
; tileColumn += 2, nameLength + 1, confirm sound.
NameEntry_AddChar:
    jsr Menu_GetPadOffset
    lda a:.loword(menuPreviousPads+1),x
    .a8
    and #.hibyte(JOY_B)
    bne NameEntry_AddCharDone
    lda a:.loword(nameLength)
    cmp #$06
    beq NameEntry_AddCharDone
    jsl NameEntry_GetCharUnderCursor
    bcs NameEntry_AddCharDone
    jsl NameEntry_PutPickedChar
    inc a:.loword(tileColumn)
    inc a:.loword(tileColumn)
    inc a:.loword(nameLength)
    jsr Ui_PlayConfirmSound

NameEntry_AddCharDone:
    rts

; Naming, Select (new press): deletes the last character.
NameEntry_SelectDeletes:
    jsr Menu_GetPadOffset
    lda a:.loword(menuPreviousPads+1),x
    .a8
    and #.hibyte(JOY_SELECT)
    bne NameEntry_DeleteDone
    bra NameEntry_DeleteChar

; Naming, Y (new press): deletes the last character.
NameEntry_YDeletes:
    jsr Menu_GetPadOffset
    lda a:.loword(menuPreviousPads+1),x
    .a8
    and #.hibyte(JOY_Y)
    bne NameEntry_DeleteDone

NameEntry_DeleteChar:
    lda a:.loword(nameLength)
    beq NameEntry_AddCharDone
    dec a:.loword(tileColumn)
    dec a:.loword(tileColumn)
    jsl NameEntry_ErasePickedChar
    dec a:.loword(nameLength)
    jsr Ui_PlayCancelSound

NameEntry_DeleteDone:
    rts

; Naming, Start, unless Start was held the frame before: with a non-empty name NameEntry_StoreName
; and NameEntry_CheckDuplicate; if that leaves nameCheckResult nonzero, sound UI_SFX_NAME_DONE and
; leave (menuFlags bit 0), otherwise (or with no characters) sound UI_SFX_ERROR.
NameEntry_Finish:
    jsr Menu_GetPadOffset
    lda a:.loword(menuPreviousPads+1),x
    .a8
    and #.hibyte(JOY_START)
    bne @done
    lda a:.loword(nameLength)
    beq @rejectName
    jsl NameEntry_StoreName
    jsl NameEntry_CheckDuplicate
    lda a:.loword(nameCheckResult)
    beq @rejectName
    lda #UI_SFX_NAME_DONE
    jsr Ui_PlaySoundEffect
    lda #MENU_LEAVE_STATE
    tsb a:.loword(menuFlags)
    bra @done
@rejectName:
    lda #UI_SFX_ERROR
    jsr Ui_PlaySoundEffect
@done:
    rts

; Naming, Left: cursor 8 pixels left (wraps from $13 to $DB).
NameEntry_CursorLeft:
    jsr Menu_StartRepeatDelay
    lda a:.loword(menuSpriteX)
    sec
    .a8
    sbc #$08
    cmp #$13
    bcs NameEntry_StoreCursor
    lda #$DB
    bra NameEntry_StoreCursor

; Naming, Right: cursor 8 pixels right (wraps).
NameEntry_CursorRight:
    jsr Menu_StartRepeatDelay
    lda a:.loword(menuSpriteX)
    clc
    .a8
    adc #$08
    cmp #$E0
    bcc NameEntry_StoreCursor
    lda #$13

; Stores the naming cursor X position A in menuSpriteX, NameEntry_DrawCursor, cursor sound unless
; Up or Down is held.
NameEntry_StoreCursor:
    sta a:.loword(menuSpriteX)
    jsl NameEntry_DrawCursor
    jsr Menu_GetPadOffset
    lda z:joypadHeld+1,x
    .a8
    and #.hibyte(JOY_DOWN|JOY_UP)
    bne @done
    jsr Ui_PlayCursorSound
@done:
    rts

; Naming, nothing held: menuPollTimer = 3 (react on the next frame).
NameEntry_ResetRepeat:
    .a8
    lda #$03
    sta a:.loword(menuPollTimer)
    rts
