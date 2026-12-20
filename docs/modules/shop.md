# Module `shop`

Buying, selling and the forge.

Files (ranges and contents: `docs/layout.md`):

- `src/shop/shop.s` (`C0:7AB5-C0:8000`): confirm, buy, sell, prices, giving items, shop messages, text redraw

## Shops

`Shop_OpenBuy/Sell/Forge` set `shopMode` (`SHOP_MODE_*`), `Shop_Setup` reads the shop list
(`shopListPtr` from `Shop_Data`), and `Shop_MainLoop` reuses the ring. B goes to `Shop_Confirm`:
`Shop_Buy` (price, gold, `Shop_GiveItem`), `Shop_Sell` (2/3 of the price, `Shop_RemoveSoldItem`),
`Shop_Forge` (level < 8 and below the limit in event flags `$B8+`, cost from the upgrade table).
Messages are bank-D9 strings at `D9:FE20-FF07` ("Thank you", "not enough", "can't carry any
more", "not interested", "Let's forge it", "need more Energy Orb", "forged to its best", "Okay?").
Buying prices double when the shopkeeper's typeId is `$99` (`Shop_AdjustPrice`).
