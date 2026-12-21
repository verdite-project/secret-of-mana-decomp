# Module `shop`

Buying, selling and forging. A shop session runs inside the ring menu: the ring menu code in
`ringmenu/main.s` opens it (`Shop_OpenBuy`, `Shop_OpenSell`, `Shop_OpenForge`), sets it up
(`Shop_Setup`) and loops (`Shop_MainLoop`); this module holds what happens when the player
confirms an entry, the price and gold arithmetic, and the shop messages.

## Files

| File | Range | What it holds |
|---|---|---|
| `src/shop/shop.s` | `C0:7AB5-C0:8000` | confirm, buy, sell, forge, prices, giving and removing items, shop messages, text redraw |

## How a shop works

- `Shop_OpenBuy/Sell/Forge` (ring menu) set `shopMode` (`SHOP_MODE_*`, `db/modules/ringmenu/consts.txt`);
  `Shop_Setup` reads the shop's list (`shopListPtr`, from `Shop_Data` at `D8:FB80`), and
  `Shop_MainLoop` reuses the ring for the item list.
- B goes to `Shop_Confirm`, which dispatches on the mode:
  - `Shop_Buy`: price (`Shop_GetPrice`, `Shop_AdjustPrice`), gold check (`Shop_CheckGold`),
    `Shop_SubtractPriceFromGold`, `Shop_GiveItem`.
  - `Shop_Sell`: 2/3 of the price (`Shop_AddPriceToGold`), `Shop_RemoveSoldItem`, `Inventory_RemoveEntry`.
  - `Shop_Forge`: the weapon (`Shop_GetForgeWeapon`) must be below level 8 and below the limit kept
    in event flags `$B8+`; the cost comes from the upgrade table.
- `Shop_AdjustPrice` doubles buying prices when the shopkeeper's type id (`shopkeeperType`) is
  `$99`.
- `Shop_AskConfirm` and `Shop_ShowMessage` print one of the eight shop messages, bank-D9 strings
  at `D9:FE20-FF07`: `ShopMsg_NoGold`, `ShopMsg_NoRoom`, `ShopMsg_Sell`, `ShopMsg_Forge`,
  `ShopMsg_ForgeNoGold`, `ShopMsg_ForgeNoOrb`, `ShopMsg_ForgeMaxed`, `ShopMsg_Confirm`. Each is
  loaded as an immediate (`ldx #.loword(ShopMsg_...)`) by the routine that uses it, so an edit that
  moves them is followed by the build ([modding.md](../modding.md)).

## RAM

`shopMode`, `shopListPtr`, `shopkeeperType` (`ringmenu`); `spPrice` (scope `shopPrice`) and
`irListOffset` / `irEndOffset` (scope `inventoryRemove`) in `db/modules/shop/ram.txt`.

## Data and formats

- `Shop_Data` (`D8:FB80-FD0D`: price groups, price tables, shop lists, upgrade costs) is decoded
  by the `tables` codec ([tables.md](../formats/tables.md)).
- The messages lie inside the range of `RingMenu_SettingStatusMasks` (`D9:FE12`), decoded by the
  `misc` codec ([formats/README.md](../formats/README.md)); the strings use the text encoding of
  [text.md](../formats/text.md).
