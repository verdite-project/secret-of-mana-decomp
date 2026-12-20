# Names proposed by name-a for routines outside engine_6 / sound

Seen while naming `engine_6` and `sound`. Proposals only; the owner applies them when the
code agrees.

| Address | Proposed name | Evidence |
|---|---|---|
| `C0:F90B` | `AnimScript_Run` (or `_Step`) | animation-script interpreter: command `< $B0` -> `C1:D5C0`, `< $F0` -> `C1:D6DC`, `< $F8` -> `C1:D52A`, `$F8-$FA` -> `C1:D48D`, `$FB-$FF` handled inline |
| `C1:CA6C` | `Actor_StopMotion` | called by `Event_StartActorAction` before it sets a new action; clears the motion of actor X |
| `C2:B053` | `Party_StopIfIdle` | `Event_OpHoldParty` takes control only when it returns carry clear |
| `C2:C757` | `Object_CheckFlagCondition` (maps.md: `Entity_TestFlagRange`) | `Event_RefreshObject` removes the object when it fails; `eventFlags[byte 0]` against the two nibbles of byte 1 -> carry |
| `C0:E00C` | `Object_Remove` | called by `Event_RefreshObject` for objects whose condition fails |
| `C2:C806` | `Palette_SaveForFade` | called around fades from the event ops |
| `C1:CB38` | `Menu_CallAndApply` | `jsl C0:0015` (menu), then `Menu_ApplyResult` |
| `C1:CB2A`, `C1:CB30` | animation command entries | call `AnimScript_ExecCmd1Byte` / `AnimScript_ExecCmd2Byte` directly |
| `C1:80BA` | (unclear) | `jsl C0:002D` then dispatch on the result; case 3 is `Hud_RedrawNumbers`; called with A = `$FF` by the restore op |
| `C0:0048`, `C0:004B`, `C0:004E` | `Shop_OpenBuy`, `Shop_OpenSell`, `Shop_OpenForge` (vectors) | reached only from event ops `$2E`, `$0E`, `$0F` between `Event_BeginShopMenu`/`Event_EndShopMenu` |
| `C0:BC01` | `Map_RequestLoad` (as maps.md) | end of the door path of `Event_Trigger` |
| `7E:D560` | already `Title_SoundTaskMain` | sole caller of `Sound_Init` |

## RAM names that differ from other hand-offs

| Address | Here | Elsewhere | Why |
|---|---|---|---|
| `$D0` | `eventState` | maps.md `eventRunning` | holds 0 / 1 / `$FF` / `$80+n` wait states, not a flag |
| `$D1-$D3` | `eventScriptPtr` | maps.md `eventPointer` | same thing; kept event.md's spelling |
| `$D4` | `eventTriggerActor` | maps.md `triggerObject` | |
| `$0108` | `returnDoor` | maps.md `entryDoor` | event ops SaveMap / ClearSavedMap / WarpSavedMap store, clear and warp to it |
| `$0600/$0700` | `bgPaletteShadow` / `spritePaletteShadow` | (taken from maps.md) | |
| `$FF`, `$010E` | `mapChangeState`, `lastDoor` | (taken from maps.md) | |
