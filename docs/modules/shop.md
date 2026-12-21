# Module `shop`

Buying, selling and forging. A shop session runs inside the ring menu: `shop/session.s` opens it
(`Shop_OpenBuy`, `Shop_OpenSell`, `Shop_OpenForge`, reached through the ring menu's entry table
`Shop_Open*Entry`), sets it up (`Shop_Setup`, which stayed in `ringmenu/ring.s` beside the ring
helpers it calls) and loops (`Shop_MainLoop`); `shop/shop.s` holds what happens when the player
confirms an entry, the price and gold arithmetic, and the shop messages; `shop/captions.s` the
shop's part of the ring's help line (price, forge level, who can wear an item).

## Files

| File | Range | What it holds |
|---|---|---|
| `src/shop/session.s` | `C0:6617-C0:6696` | opening the ring menu as a buy, sell or forge shop, the shop's main loop, closing |
| `src/shop/shop.s` | `C0:7AB5-C0:8000` | confirm, buy, sell, forge, prices, giving and removing items, shop messages, text redraw |
| `src/shop/captions.s` | `D0:D822-D0:DA60` | the shop's caption: forge level, price, who can wear an item; between them four small lookups that entries.s calls (item count and slot, recalculation, armour defence) |

## How a shop works

- `Shop_OpenBuy/Sell/Forge` (ring menu) set `shopMode` (`SHOP_MODE_*`, `db/modules/ringmenu/consts.txt`);
  `Shop_Setup` reads the shop's list (`shopListPtr`, from `Shop_Data` at `D8:FB80`), and
  `Shop_MainLoop` reuses the ring for the item list.
- B goes to `Shop_Confirm`, which dispatches on the mode:
  - `Shop_Buy`: price (`Shop_GetPrice`, `Shop_AdjustPrice`), gold check (`Shop_CheckItemPrice`,
    `Shop_CheckGold`), `Shop_GiveItem`, then `Shop_SubtractPriceFromGold`.
  - `Shop_Sell`: 2/3 of the price (`Shop_AdjustPrice`), `Shop_RemoveSoldItem` (falls into
    `Inventory_RemoveEntry`), then `Shop_AddPriceToGold`.
  - `Shop_Forge`: the weapon (`Shop_GetForgeWeapon`) must be below level 8 and below the limit kept
    in event flags `$B8+`; the cost comes from the upgrade table.
- `Shop_AdjustPrice` doubles buying prices when the shopkeeper's type id (`shopkeeperType`) is
  `$99`.
- `Shop_AskConfirm` and `Shop_ShowMessage` print one of the nine shop messages, bank-D9 strings
  at `D9:FE20-FEF4`: `Shop_Messages` (the thank-you), `ShopMsg_NoGold`, `ShopMsg_NoRoom`, `ShopMsg_Sell`, `ShopMsg_Forge`,
  `ShopMsg_ForgeNoGold`, `ShopMsg_ForgeNoOrb`, `ShopMsg_ForgeMaxed`, `ShopMsg_Confirm`. Each is
  loaded as an immediate (`ldx #.loword(ShopMsg_...)`) by the routine that uses it, so an edit that
  moves them is followed by the build ([modding.md](../modding.md)).

## RAM

`shopMode`, `shopListPtr`, `shopkeeperType` (`ringmenu`); `spPrice` (scope `shopPrice`) and
`irEquipSlot` / `irEndOffset` (scope `inventoryRemove`) in `db/modules/shop/ram.txt`.

## Data and formats

- `Shop_Data` (`D8:FB80-FD0D`: price groups, price tables, shop lists, upgrade costs) is decoded
  by the `tables` codec ([tables.md](../formats/tables.md)).
- The messages follow `RingMenu_SettingStatusMasks` (`D9:FE12`) in `src/data/ring_menu_data.s`,
  decoded by the `misc` codec ([formats/README.md](../formats/README.md)); the strings use the text encoding of
  [text.md](../formats/text.md).
