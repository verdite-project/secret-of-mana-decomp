"""Names of the items inside the misc codec's list/block runs (menu lists and blocks, shop
messages, world map sprite blocks), address in the original layout -> name.

The items of a run (kinds `mtiles`, `mwidgets`, `mblocks`, `blocks`, `tz` with columns 1)
are labelled in the text with these names; an item without an entry gets `<table>_<address>`.
Each name comes from the code or table that reaches the item (codecnames hand-off):

- shop messages: the module_c_1 routine that loads the message address (`ldx #`) before
  Shop_ShowMessage / Shop_ShowMessageNear;
- menu tile and widget lists: the layout record that names them (Menu_LayoutRecords, record
  = menuState, MENU_STATE_* in db/modules/ui_1/consts.txt; first record wins);
- menu tile blocks: the widget handler that loads the block (`ldy #`);
- world map sprite blocks and frame lists: the entry of WorldMap_FlammieFramePtrs C0:A082 /
  WorldMap_OverheadFramePtrs C0:A2BE that points at them.  Entry = part * 4 + flammiePose / 2
  (the part drawers read the table at +8 * part, indexed by flammiePose: 0 straight, 2 turning
  left, 4 turning right, 6 flying backwards); `FrameN` = word N of that entry's frame list.

Texts written before these names existed carry `<table>_<address>` labels; codeclabels.py
translates them through this table (the address in the label is the original one).
"""

ITEM_NAMES = {
    # shop messages (Shop_Messages D9:FE20, leftovers.txt)
    0xD9FE2D: "ShopMsg_NoGold",            # Shop_RefuseNoGold
    0xD9FE49: "ShopMsg_NoRoom",            # Shop_RefuseNoRoom
    0xD9FE65: "ShopMsg_Sell",              # Shop_Sell
    0xD9FE7E: "ShopMsg_Forge",             # Shop_Forge
    0xD9FE96: "ShopMsg_ForgeNoGold",       # Shop_RefuseForgeNoGold
    0xD9FEB5: "ShopMsg_ForgeNoOrb",        # Shop_RefuseForgeNoOrb
    0xD9FED1: "ShopMsg_ForgeMaxed",        # Shop_RefuseForgeMaxed
    0xD9FEEC: "ShopMsg_Confirm",           # Shop_AskConfirm
    # menu tile lists (third word of a layout record; Menu_TileLists C7:74EA = layouts 7, 10)
    0xC774EC: "Menu_NamingTiles",          # layout 3
    0xC774F2: "Menu_FileSelectTiles",      # layout 0
    0xC774FC: "Menu_SaveTiles",            # layouts 1, 2
    0xC77506: "Menu_WindowEditTiles",      # layout 5
    0xC77522: "Menu_ControllerTiles",      # layout 6
    0xC77538: "Menu_ActionGridTiles",      # layout 4
    0xC7754A: "Menu_MagicLevelsTiles",     # layout 8
    0xC77558: "Menu_WeaponLevelsTiles",    # layout 9
    # menu widget lists (second word; Menu_WidgetLists C7:7566 = layout 0)
    0xC7757E: "Menu_SaveWidgets",          # layouts 1, 2
    0xC7759B: "Menu_NamingWidgets",        # layout 3
    0xC775AB: "Menu_WindowEditWidgets",    # layout 5
    0xC775D1: "Menu_ControllerWidgets",    # layout 6
    0xC77606: "Menu_ActionGridWidgets",    # layout 4
    0xC77619: "Menu_WeaponLevelsWidgets",  # layout 9
    0xC7764A: "Menu_MagicLevelsWidgets",   # layout 8
    0xC7767B: "Menu_StatusWidgets",        # layout 7
    0xC77690: "Menu_SaveConfirmWidgets",   # layout 10
    # menu tile blocks (Menu_TileBlocks C7:76AF = Menu_WidgetBlock4x4's block)
    0xC776D1: "Menu_WeaponLevelsBlock",    # Menu_WidgetWeaponLevelsBlock
    0xC776E3: "Menu_MagicLevelsBlock",     # Menu_WidgetMagicLevelsBlock
    0xC776F5: "Menu_OptionPictureBlock",   # Menu_WidgetOptionPicture
    0xC77703: "Menu_ControllerBlock",      # Menu_WidgetControllerBlock
    0xC77765: "Menu_ControllerModeBlock",  # Menu_WidgetControllerBlock, controllerConfig bits 0-1 set
    0xC777C7: "Menu_AttrBlock",            # Menu_WidgetBlockWithAttr (record's attribute or'ed in)
    0xC777D1: "Menu_SliderTrackBlock",     # Menu_WidgetSliderTrack
    # Flammie sprite blocks and frame lists (WorldMap_FlammieFrames C0:A0B2 = part 0 straight)
    0xC0A0C5: "WorldMap_FlammiePart1Straight",
    0xC0A0C9: "WorldMap_FlammiePart1StraightFrame0",
    0xC0A0DA: "WorldMap_FlammiePart1StraightFrame1",
    0xC0A0EB: "WorldMap_FlammiePart2Straight",
    0xC0A0EF: "WorldMap_FlammiePart2StraightFrame0",
    0xC0A108: "WorldMap_FlammiePart2StraightFrame1",
    0xC0A121: "WorldMap_FlammiePart3Straight",
    0xC0A12A: "WorldMap_FlammiePart4Straight",
    0xC0A133: "WorldMap_FlammiePart5Straight",
    0xC0A139: "WorldMap_FlammiePart5StraightFrame0",
    0xC0A13E: "WorldMap_FlammiePart5StraightFrame1",
    0xC0A141: "WorldMap_FlammiePart5StraightFrame2",
    0xC0A146: "WorldMap_FlammiePart0TurnRight",
    0xC0A159: "WorldMap_FlammiePart1TurnRight",
    0xC0A15D: "WorldMap_FlammiePart1TurnRightFrame0",
    0xC0A16E: "WorldMap_FlammiePart2TurnRight",
    0xC0A172: "WorldMap_FlammiePart2TurnRightFrame0",
    0xC0A18B: "WorldMap_FlammiePart3TurnRight",
    0xC0A194: "WorldMap_FlammiePart4TurnRight",
    0xC0A19D: "WorldMap_FlammiePart5TurnRight",
    0xC0A1A3: "WorldMap_FlammiePart5TurnRightFrame0",
    0xC0A1A8: "WorldMap_FlammiePart5TurnRightFrame1",
    0xC0A1AB: "WorldMap_FlammiePart5TurnRightFrame2",
    0xC0A1B0: "WorldMap_FlammiePart0TurnLeft",
    0xC0A1C3: "WorldMap_FlammiePart1TurnLeft",
    0xC0A1C7: "WorldMap_FlammiePart1TurnLeftFrame0",
    0xC0A1D8: "WorldMap_FlammiePart2TurnLeft",
    0xC0A1DC: "WorldMap_FlammiePart2TurnLeftFrame0",
    0xC0A1F5: "WorldMap_FlammiePart3TurnLeft",
    0xC0A1FE: "WorldMap_FlammiePart4TurnLeft",
    0xC0A207: "WorldMap_FlammiePart5TurnLeft",
    0xC0A20D: "WorldMap_FlammiePart5TurnLeftFrame0",
    0xC0A212: "WorldMap_FlammiePart5TurnLeftFrame1",
    0xC0A215: "WorldMap_FlammiePart5TurnLeftFrame2",
    0xC0A21A: "WorldMap_FlammiePart0Backward",
    0xC0A22D: "WorldMap_FlammiePart1Backward",
    0xC0A231: "WorldMap_FlammiePart1BackwardFrame0",
    0xC0A24A: "WorldMap_FlammiePart1BackwardFrame1",
    0xC0A263: "WorldMap_FlammiePart2Backward",
    0xC0A267: "WorldMap_FlammiePart2BackwardFrame0",
    0xC0A280: "WorldMap_FlammiePart2BackwardFrame1",
    0xC0A299: "WorldMap_FlammiePart3Backward",
    0xC0A2A2: "WorldMap_FlammiePart4Backward",
    0xC0A2AB: "WorldMap_FlammiePart5Backward",
    0xC0A2B1: "WorldMap_FlammiePart5BackwardFrame0",
    0xC0A2B6: "WorldMap_FlammiePart5BackwardFrame1",
    0xC0A2B9: "WorldMap_FlammiePart5BackwardFrame2",
    # overhead view (WorldMap_OverheadFrames C0:A2EE = part 0 straight)
    0xC0A2FB: "WorldMap_OverheadPart1Straight",
    0xC0A2FF: "WorldMap_OverheadPart1StraightFrame0",
    0xC0A310: "WorldMap_OverheadPart1StraightFrame1",
    0xC0A321: "WorldMap_OverheadPart2Straight",
    0xC0A325: "WorldMap_OverheadPart2StraightFrame0",
    0xC0A336: "WorldMap_OverheadPart2StraightFrame1",
    0xC0A347: "WorldMap_OverheadPart3Straight",
    0xC0A34A: "WorldMap_OverheadPart4Straight",
    0xC0A34D: "WorldMap_OverheadPart5Straight",
    0xC0A353: "WorldMap_OverheadPart5StraightFrame0",
    0xC0A356: "WorldMap_OverheadPart5StraightFrame1",
    0xC0A359: "WorldMap_OverheadPart5StraightFrame2",
    0xC0A35C: "WorldMap_OverheadPart0TurnRight",
    0xC0A369: "WorldMap_OverheadPart1TurnRight",
    0xC0A36D: "WorldMap_OverheadPart1TurnRightFrame0",
    0xC0A37E: "WorldMap_OverheadPart2TurnRight",
    0xC0A382: "WorldMap_OverheadPart2TurnRightFrame0",
    0xC0A393: "WorldMap_OverheadPart3TurnRight",
    0xC0A396: "WorldMap_OverheadPart4TurnRight",
    0xC0A399: "WorldMap_OverheadPart5TurnRight",
    0xC0A39F: "WorldMap_OverheadPart5TurnRightFrame0",
    0xC0A3A2: "WorldMap_OverheadPart5TurnRightFrame1",
    0xC0A3A5: "WorldMap_OverheadPart5TurnRightFrame2",
    0xC0A3A8: "WorldMap_OverheadPart0TurnLeft",
    0xC0A3B5: "WorldMap_OverheadPart1TurnLeft",
    0xC0A3B9: "WorldMap_OverheadPart1TurnLeftFrame0",
    0xC0A3CA: "WorldMap_OverheadPart2TurnLeft",
    0xC0A3CE: "WorldMap_OverheadPart2TurnLeftFrame0",
    0xC0A3DF: "WorldMap_OverheadPart3TurnLeft",
    0xC0A3E2: "WorldMap_OverheadPart4TurnLeft",
    0xC0A3E5: "WorldMap_OverheadPart5TurnLeft",
    0xC0A3EB: "WorldMap_OverheadPart5TurnLeftFrame0",
    0xC0A3EE: "WorldMap_OverheadPart5TurnLeftFrame1",
    0xC0A3F1: "WorldMap_OverheadPart5TurnLeftFrame2",
    0xC0A3F4: "WorldMap_OverheadPart0Backward",
    0xC0A401: "WorldMap_OverheadPart1Backward",
    0xC0A405: "WorldMap_OverheadPart1BackwardFrame0",
    0xC0A416: "WorldMap_OverheadPart1BackwardFrame1",
    0xC0A427: "WorldMap_OverheadPart2Backward",
    0xC0A42B: "WorldMap_OverheadPart2BackwardFrame0",
    0xC0A43C: "WorldMap_OverheadPart2BackwardFrame1",
    0xC0A44D: "WorldMap_OverheadPart3Backward",
    0xC0A450: "WorldMap_OverheadPart4Backward",
    0xC0A453: "WorldMap_OverheadPart5Backward",
    0xC0A459: "WorldMap_OverheadPart5BackwardFrame0",
    0xC0A45C: "WorldMap_OverheadPart5BackwardFrame1",
    0xC0A45F: "WorldMap_OverheadPart5BackwardFrame2",
}


def item_label(table, addr):
    """Text label of the item at addr (original layout) of the run labelled table."""
    return ITEM_NAMES.get(addr) or "%s_%04X" % (table, addr & 0xFFFF)
