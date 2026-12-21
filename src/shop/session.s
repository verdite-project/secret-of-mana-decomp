; shop/session.s
; C0:6617-C0:6696
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Shop_OpenBuy, Shop_OpenSell, Shop_OpenForge

; Buy shop. Far (through Stub_Shop_OpenBuy). In: A -> ringPaletteArg, X = shopkeeper actor, Y = shop id.
; Sets shopMode 1, Shop_Setup, opens the ring and runs Shop_MainLoop, then falls into
; Shop_Close: ringLastRing (4 bytes) back from savedLastRings, then RingMenu_Close.
Shop_OpenBuy:
    php
    phb
    phd
    jsr RingMenu_BeginSession
    sep #$20
    .a8
    lda #SHOP_MODE_BUY
    sta a:shopMode

; Shop_Setup, then falls into Shop_Open.
Shop_SetupAndOpen:
    jsr Shop_Setup

; Opens the ring screen and runs Shop_MainLoop, then falls into Shop_Close.
Shop_Open:
    jsr RingMenu_OpenScreen
    jsr Shop_MainLoop

; ringLastRing (4 bytes) back from savedLastRings, then jumps to RingMenu_Close.
Shop_Close:
    rep #$30
    .a16
    .i16
    lda a:savedLastRings
    sta a:ringLastRing
    lda a:savedLastRings+2
    sta a:ringLastRing+2
    jmp RingMenu_Close

; Sell shop (through Stub_Shop_OpenSell). As Shop_OpenBuy with shopMode 2; when
; Inventory_HasEntries finds nothing to sell it goes straight to Shop_Close (ringLastRing
; reloaded from savedLastRings, RingMenu_Close).
Shop_OpenSell:
    php
    phb
    phd
    jsr RingMenu_BeginSession
    jsl Inventory_HasEntries
    beq Shop_Close
    sep #$20
    .a8
    lda #SHOP_MODE_SELL
    sta a:shopMode
    bra Shop_SetupAndOpen

; Weapon forge (through Stub_Shop_OpenForge). As Shop_OpenBuy with shopMode 3 and
; ringSubIndex 0, starting on the weapon ring (RING_WEAPONS).
Shop_OpenForge:
    php
    phb
    phd
    jsr RingMenu_BeginSession
    sep #$20
    .a8
    lda #SHOP_MODE_FORGE
    sta a:shopMode
    stz a:ringSubIndex
    jsr Shop_Setup
    sep #$20
    lda #RING_WEAPONS
    sta a:ringIndex
    bra Shop_Open

; Main loop of a shop: one frame, then while idle the switch-ring input (sell only), rotate
; input and button handler, until ringRunning is 0; then jumps to RingMenu_EndLoop.
Shop_MainLoop:
    jsr RingMenu_NextFrame
    jsr RingMenu_Animate
    sep #$30
    .a8
    .i8
    lda a:ringAnimState
    bne @checkRunning
    lda a:shopMode
    cmp #SHOP_MODE_SELL
    bne @rotateInput
    jsr RingMenu_HandleSwitchInput
@rotateInput:
    jsr RingMenu_HandleRotateInput
    jsr RingMenu_HandleButtons
@checkRunning:
    rep #$30
    .a16
    .i16
    lda a:ringRunning
    bne Shop_MainLoop
    jmp RingMenu_EndLoop
