; menu/far_calls.s
; C0:2AC7-C0:2B06
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Menu_ClearTimersFar, Menu_DrawScreenFar, Menu_HideAllSpritesFar, Menu_UploadOamFar
.export Menu_UploadTilemapFar, Menu_RenderTextLineFar, Menu_UploadTilesFar, Menu_RedrawLayoutFar
.export Ui_WaitForVblankFar, Menu_DmaVramFar, Ui_PlayCursorSoundFar, Menu_DrawOptionPictureFar
.export Menu_UploadWindowPreviewFar, Menu_WidenTilesFar, Ui_PlaySoundEffectFar

; JSL wrappers (C0:2AC7-2B05) of the routines named without "Far", for bank C7.
Menu_ClearTimersFar:
    jsr Menu_ClearTimers
    rtl

Menu_DrawScreenFar:
    jsr Menu_DrawScreen
    rtl

Menu_HideAllSpritesFar:
    jsr Menu_HideAllSprites
    rtl

Menu_UploadOamFar:
    jsr Menu_UploadOam
    rtl

Menu_UploadTilemapFar:
    jsr Menu_UploadTilemap
    rtl

Menu_RenderTextLineFar:
    jsr Menu_RenderTextLine
    rtl

Menu_UploadTilesFar:
    jsr Menu_UploadTiles
    rtl

; JSL form of Menu_RedrawLayout that first clears menuItemCount.
Menu_RedrawLayoutFar:
    stz a:.loword(menuItemCount)
    jsr Menu_RedrawLayout
    rtl

Ui_WaitForVblankFar:
    jsr Ui_WaitForVblank
    rtl

; JSL form of Menu_DmaVram (A = source bank).
Menu_DmaVramFar:
    jsr Menu_DmaVram
    rtl

Ui_PlayCursorSoundFar:
    jsr Ui_PlayCursorSound
    rtl

; JSL form of Menu_WidgetOptionPicture (Y = widget record, DB = $C7 set by the caller).
Menu_DrawOptionPictureFar:
    jsr Menu_WidgetOptionPicture
    rtl

Menu_UploadWindowPreviewFar:
    jsr Menu_UploadWindowPreview
    rtl

Menu_WidenTilesFar:
    jsr Menu_WidenTiles
    rtl

Ui_PlaySoundEffectFar:
    jsr Ui_PlaySoundEffect
    rtl
