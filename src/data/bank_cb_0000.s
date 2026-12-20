; data/bank_cb_0000.s
; CB:0000-CC:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CB"

.export Tilesets_PropertiesAndData

Tilesets_PropertiesAndData:
    .incbin "assets/maps/tilesets_CB.bin", $0, $4000
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+16512)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+18433)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+20343)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+22346)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+23687)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+25442)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+27335)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+28696)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+29834)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+31986)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+34138)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+36187)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+37541)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+38557)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+40580)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+42670)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+44743)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+46682)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+48734)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+50616)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+52494)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+54180)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+55556)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+57563)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+59407)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+61561)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+63169)
    .faraddr $3FFFFF & (Tilesets_PropertiesAndData+64562)
    .faraddr $3FFFFF & (Tilesets_Data_CC+722)
    .faraddr $3FFFFF & (Tilesets_Data_CC+2275)
    .faraddr $3FFFFF & Tilesets_Data_C8
    .faraddr $3FFFFF & (Tilesets_Data_C8+1966)
    .faraddr $3FFFFF & (Tilesets_Data_C8+3798)
    .incbin "assets/maps/tilesets_CB.bin", $4063, $BF9D
