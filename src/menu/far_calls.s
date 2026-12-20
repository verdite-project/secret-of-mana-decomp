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

; JSL wrapper of Menu_DrawScreen (jsr, rtl); registers as Menu_DrawScreen takes them.
Menu_DrawScreenFar:
    jsr Menu_DrawScreen
    rtl

; JSL wrapper of Menu_HideAllSprites (jsr, rtl); registers as Menu_HideAllSprites takes them.
Menu_HideAllSpritesFar:
    jsr Menu_HideAllSprites
    rtl

; JSL wrapper of Menu_UploadOam (jsr, rtl); registers as Menu_UploadOam takes them.
Menu_UploadOamFar:
    jsr Menu_UploadOam
    rtl

; JSL wrapper of Menu_UploadTilemap (jsr, rtl); registers as Menu_UploadTilemap takes them.
Menu_UploadTilemapFar:
    jsr Menu_UploadTilemap
    rtl

; JSL wrapper of Menu_RenderTextLine (jsr, rtl); registers as Menu_RenderTextLine takes them.
Menu_RenderTextLineFar:
    jsr Menu_RenderTextLine
    rtl

; JSL wrapper of Menu_UploadTiles (jsr, rtl); registers as Menu_UploadTiles takes them.
Menu_UploadTilesFar:
    jsr Menu_UploadTiles
    rtl

; JSL form of Menu_RedrawLayout that first clears menuItemCount.
Menu_RedrawLayoutFar:
    stz a:.loword(menuItemCount)
    jsr Menu_RedrawLayout
    rtl

; JSL wrapper of Ui_WaitForVblank (jsr, rtl).
Ui_WaitForVblankFar:
    jsr Ui_WaitForVblank
    rtl

; JSL form of Menu_DmaVram (A = source bank).
Menu_DmaVramFar:
    jsr Menu_DmaVram
    rtl

; JSL wrapper of Ui_PlayCursorSound (jsr, rtl); registers as Ui_PlayCursorSound takes them.
Ui_PlayCursorSoundFar:
    jsr Ui_PlayCursorSound
    rtl

; JSL form of Menu_WidgetOptionPicture (Y = widget record, DB = $C7 set by the caller).
Menu_DrawOptionPictureFar:
    jsr Menu_WidgetOptionPicture
    rtl

; JSL wrapper of Menu_UploadWindowPreview (jsr, rtl); registers as Menu_UploadWindowPreview takes them.
Menu_UploadWindowPreviewFar:
    jsr Menu_UploadWindowPreview
    rtl

; JSL wrapper of Menu_WidenTiles (jsr, rtl); registers as Menu_WidenTiles takes them.
Menu_WidenTilesFar:
    jsr Menu_WidenTiles
    rtl

; JSL wrapper of Ui_PlaySoundEffect (jsr, rtl); registers as Ui_PlaySoundEffect takes them.
Ui_PlaySoundEffectFar:
    jsr Ui_PlaySoundEffect
    rtl
