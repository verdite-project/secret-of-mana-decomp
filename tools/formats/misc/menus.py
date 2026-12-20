"""Window and menu screen tables in bank C7 (data5): window geometry and styles, the letter-pair
table of the line builder, menu layouts (label text, widget lists, tile lists), menu tile blocks.

Readers and formats: docs/formats/menus.md.  No game data here: addresses, kinds, names and the
routines that read them.
"""

from misc.layout import TablePart

# menus_v2.txt (codecnames): the items of the runs carry names (itemnames.py) instead of <table>_XXXX labels
WINDOWS = TablePart("menus_v2.txt", "Window and menu screen tables in bank C7 (tools/formats/misc/menus.py).  Format: docs/formats/menus.md.", [
    (0xC77129, 0xC77313, "window_tables", "Window_Tables",
     "window geometry by windowKind (Window_LoadGeometry C0:0D8B), colour sets and edge tiles by windowStyle (Window_LoadColours, Window_OpenDrawEdges, Window_OpenGrowHeight, SpriteWindow_DrawBorderTiles, WindowEdit_DrawPreview), letter pairs (Text_BuildLine C0:16B8)"),
    (0xC774EA, 0xC7784C, "menu_layouts", "Menu_Layouts",
     "menu layouts (Menu_DrawScreen C0:21DB): tile lists, widget lists, tile blocks of the widgets, the file-menu strip and empty-slot word, the layout records by menuState"),
], {
    0xC77129: [
        (0xC77129, 0xC77135, "w", 3, "Window_UnusedWords", "two rows of 3 words in the shape of the geometry tables below; no reader, no coverage read"),
        (0xC77135, 0xC7713B, "b", 2, "Window_OpenPosition", "by windowKind 0-2: top row, left column of the open window (Window_LoadGeometry, returned in B / A)"),
        (0xC7713B, 0xC77141, "b", 2, "Window_ClosePosition", "by windowKind: top row, left column used when the code is [close]"),
        (0xC77141, 0xC77147, "b", 2, "Window_Origin", "by windowKind: windowOriginRow, windowOriginColumn"),
        (0xC77147, 0xC7714D, "b", 2, "Window_Size", "by windowKind: windowHeight, windowWidth (also loopRows / loopColumns)"),
        (0xC7714D, 0xC77153, "b", 2, "Window_TextSize", "by windowKind: windowTextRows, windowTextColumns"),
        (0xC77153, 0xC77159, "w", 3, "Window_TilemapSize", "by windowKind: dialogueTilemapSize (replaced by $0500 for the gold window, kind 2)"),
        (0xC77159, 0xC77161, "b", 8, "Window_StyleColoursB", "by windowStyle 0-7: colour set (* 6 bytes) loaded into palette entries 5-7 and 9-11 (Window_LoadColours, SpriteWindow_LoadColours, WindowEdit_LoadPreviewColours)"),
        (0xC77161, 0xC77169, "b", 8, "Window_StyleColoursA", "by windowStyle: colour set loaded into entries 1-3; its colour D2:DB82 + 6n also goes to windowColours (Window_InitColourTable)"),
        (0xC77169, 0xC77259, "b", 30, "Window_EdgeTiles", "by windowStyle, 30 bytes: 15 (tile, attribute) pairs of the left half of the top edge; the right half is mirrored (attribute ^ $40), the bottom row flipped (^ $80) (Window_OpenDrawEdges, SpriteWindow_DrawBorderTiles, WindowEdit_DrawPreview)"),
        (0xC77259, 0xC77299, "b", 8, "Window_SideTiles", "by windowStyle, 8 bytes: 4 (tile, attribute) pairs of the side columns, selected by uiTemp (Window_OpenGrowHeight, WindowEdit_DrawPreview)"),
        (0xC77299, 0xC77313, "tp", 1, "Text_PairTable", "61 letter pairs: text bytes $60+n and $C3+n (n = $10-$3C) expand to entry n (Text_BuildLine C0:1719); no USA text uses them"),
    ],
    0xC774EA: [
        (0xC774EA, 0xC77566, "mtiles", 0, "Menu_TileLists", "tile lists (third word of a layout record; Menu_DrawLayoutTiles C0:23CF): 1x2 tiles (tile, position), .end, runs (count, first tile, position; tile += 4 per step), .end; the first list doubles as the empty label text of layouts 7 and 10"),
        (0xC77566, 0xC776AF, "mwidgets", 0, "Menu_WidgetLists", "widget lists (second word; Menu_DrawLayoutWidgets C0:2443, handlers Menu_WidgetHandlers C0:2A68): 1 frame (height, width), 2 block C7:77C7 + attribute, 3 controller block C7:7703 / C7:7765, 4 block C7:76AF, 5 block C7:76E3, 6 block C7:76D1, 7 block C7:76F5, 8 block C7:77D1, 9 checker grid"),
        (0xC776AF, 0xC777E5, "mblocks", 0, "Menu_TileBlocks", "tile blocks of the widgets (Menu_DrawTileBlock C0:272B): width, height, rows of tilemap words"),
        (0xC777E5, 0xC77805, "w", 4, "Menu_FileTileStrip", "4 rows of 4 tilemap words copied to the menu tilemap (Menu_CopyTileStrip C0:205A)"),
        (0xC77805, 0xC7780A, "tx", 0, "Menu_EmptySlotWord", "5 characters shown for an empty save slot, no terminator (FileMenu_PutSlotName C7:5AAB)"),
        (0xC7780A, 0xC7784C, "p", 3, "Menu_LayoutRecords", "11 layout records by menuState (menuLayoutPtr = C7:780A + 6 * state): label text (event codec table menu_labels, or the empty list above), widget list, tile list"),
    ],
})

PARTS = [WINDOWS]
