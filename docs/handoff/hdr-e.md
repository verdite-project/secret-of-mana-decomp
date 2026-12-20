# hdr-e: header review of module_e_1 and object_1

Every routine header in both modules checked against the code (show.py listings, callers and
callees checked in the other routine).

## Counts

| module | routines checked | ok | completed (fix) | false statement | written from nothing |
|---|---|---|---|---|---|
| module_e_1 (C1:0000-C1:2257) | 313 / 313 | 289 | 14 | 10 | 0 |
| object_1 (C2:0000-C2:27F2) | 195 / 195 | 124 | 54 | 17 | 0 |

27 headers had a false statement (5.3 %); 95 headers changed in all (19 %).

## Ten worst false statements

1. C2:23F0 Setup_OpClearVram: "all of VRAM ($8000 words)"; the DMA is $8000 bytes, the first half (words $0000-$3FFF).
2. C2:238A Setup_OpClearUpperObjects: "records 7-11"; it clears records 3-8 and every piece list (7E:EC00-FC7F).
3. C1:1F37 Ai_OpAct43: action $43 "retypes the actor"; it clones the actor and the clone gets the type.
4. C2:07C7 / C2:0855 strike boxes: struckMask direction backwards in both (who struck whom).
5. C1:1FEB Ai_GetObjectOperand: "7E:CA80 + $100 * c"; the code adds c (docs/formats/ai-scripts.md has the same error: not mine, see below).
6. C2:17A9 SetupObj_TestCharacterOverlap: "sets bit 4+Y"; it ORs Y * $10, so character 0 sets nothing.
7. C2:1C37 SetupObj_BuildFrame: BG frames are flagged by bit 7 of the frame's second byte, not of the count byte.
8. C1:0755 / C1:079D Ai_FindMonsterInColumn/Row: "slots 3-5"; they scan from actors+6.
9. C1:1673 Ai_OpToggleWeapon: "ORs into weaponType"; the low 7 bits are replaced.
10. C2:18D6 / C2:1906 ObjAnim_SetLinkedAnimStep/Speed: moveTimer is 5 * the byte, not the byte.

Others: C1:02B7 (call depth), C1:0404 (clamp, see renames), C1:0526/054A (A on failure), C1:21DD
("or" for "and"), C2:0000/0009 (callers), C2:019E (records 10/11 for slots 7/8), C2:06C5 (OR of
layerFlags, not both = 3), C2:0C3C (x range -31..+32), C2:11C7 (palette id 1, not row 1),
C2:1E80 (size bit 13, not bit 4), C2:21DA (20 distinct handlers, not 23), C2:2476 (caller).

## Renames

- module_e_1 locals C1:0471 verticalMajor <-> C1:0480 horizontalMajor swapped: at C1:046B |dy| <= |dx| falls through to C1:0471, which sets mask 3 (horizontal major).
- object_1 local C2:01D0 checkRecord11 -> checkSlot8 (it tests actor slot 8's updateHandler).
- RAM placeholders in object_1/ram.txt (write-only, honest names):
  - 7E:0018 setupAllocClearedWord, 7E:001A setupAllocClearedWord2: cleared by SetupObj_Allocate with absolute (not ,x) stores; no reader found.
  - 7E:0281 setupOamHighBitCopy (oamHighBit copied by SetupObj_Draw / SetupObj_DrawSelfDrawn), 7E:0283 setupOamHighInit (set to $80 by the same two); SetupObj_DrawPieces and its callees never read either.

## Other fixes

- object_1 operands.txt:
  - C2:01C5/01C8/01D0/01D3: slots 7/8 + DialogueAnchor_Update (audit §7).
  - C2:0FB9: SETUPOBJ_HFLIP -> $0040, because the operand is mapEntityMode bit 6, not a sprite flag (eol comment added).
  - C2:1289/12D5/174F/178F: Math_SineQuarterBytes+298 -> SetupObj_BodyBoxes+1.
  - C2:15E3: Math_SineQuarterBytes+262 -> SetupObj_MapBoxSizes+1.
  - C2:19D5/19F7, 2391/23B3, 23F7/2419, 242E/244A: raw $0D52/$C2 -> .loword/^Setup_ZeroByte.
- Raw addresses of named routines and tables replaced by names in about 25 headers.
- History narration dropped from C2:1A1E.
- Traps added:
  - ObjAnim_SpawnChild, ObjAnim_SpawnChildWithFlags and Setup_OpSpawnMain do not check SetupObj_Allocate's carry (with no free record they write at X = 9).
  - SetupObj_TestMapCollision returns carry set off the map.
  - SetupObj_Allocate also returns A = record number.

## Audit §7/§8

Applied after checking: C2:019E/C2:01D0 (slots 7 and 8, DialogueAnchor_Update). No other §7/§8
item is in these modules.

## For other owners (not edited)

- docs/formats/ai-scripts.md says object selector $83-$FF is 7E:CA80 + $100 * c; the code (C1:1FEB) adds c.
- RAM placeholders outside my modules:
  - Actor $14E, cleared by Ai_Start/Ai_Restart (module_e_2);
  - 7E:8422 and 7E:0099 (module_e_3/engine).
  These belong to hdr-d.
- Unnamed record fields written by Setup_InitMainObject: a:$0092,x = $3000 and a:$0046,x (byte). Not in struct SetupObject or Actor; left raw.
- C1:00E9 old copy of Ai_GetCounter1: the header at C1:00F0 says what is known; trace files untouched.

## Not checked

- The opcode number was not added to module_e_1 handler headers that give only the mnemonic. Every number that was present was verified against the table.
- Tables embedded in routines were checked only where a header makes a claim about them.

Build: `python tools/build.py --build-dir build/hdr-e/full --strict-assets` MATCH; `python tools/lint.py` 0 errors.
