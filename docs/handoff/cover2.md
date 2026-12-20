# Hand-off from the `cover2` agent: second coverage round

Second round of runtime coverage after the `cover` agent (`docs/handoff/coverage.md`), aimed
at what the first round missed: boss fights, spell effects, monster AI, Flammie flight, and
odds and ends. Same harness (`docs/emulator-harness.md`), same two coverage sets (legit /
forced). All long lists stay in `build/emu/coverage/` (gitignored); this file has prose and
summary tables only.

## Result

Measured with `python tools/emu/coverage.py report` against the database code map as it was at
15:10 on 2026-12-20 (old module names; the database had not been re-partitioned). The
merged files in `build/emu/coverage/` were rebuilt from every per-run file
(`coverage.py merge`) at the end and replaced once; the state before is kept in
`build/emu/coverage/c2/pre_cover2_backup/`, the before/after reports in
`build/emu/coverage/c2/base/` and `c2/final/`.

| | Before | After |
|---|---|---|
| legit set: executed addresses / trace rows | 74,009 / 37,096 M | 76,335 / 39,455 M |
| forced set: executed addresses / trace rows | 47,229 / 6,620 M | 66,103 / 25,931 M |
| database code bytes executed, legit | 137,542 of 190,890 (72.1%) | 142,505 (74.7%) |
| database code bytes executed, legit + forced | 141,513 (74.1%) | 169,300 (88.7%) |
| tier 2 bytes confirmed (legit / legit+forced) | 6,177 / 6,219 of 13,570 | 6,177 / 10,758 |
| tier 3 bytes confirmed | 2,394 / 2,472 of 6,620 | 2,394 / 5,003 |
| tier 2/3 ranges with no executed byte | 176 ranges, 7,872 bytes | 102 ranges, 2,780 bytes |

Per module (percent of database code bytes executed; t2/t3 = bytes executed in legit+forced):

| Module | Code bytes | Legit before | Legit after | L+F before | L+F after | t2 | t3 |
|---|---|---|---|---|---|---|---|
| `ui_1` | 12,658 | 96.2 | 96.8 | 96.4 | 97.2 | 93 -> 93 | 0 |
| `module_b_1` | 9,556 | 80.0 | 80.1 | 87.4 | 90.9 | 35 -> 35 | 0 |
| `module_c_1` | 6,798 | 85.7 | 85.8 | 92.5 | 93.0 | 0 | 0 |
| `engine_1` | 7,770 | 76.9 | 85.8 | 76.9 | 85.8 | 0 | 0 |
| `engine_2` | 11,347 | 68.7 | 90.7 | 71.4 | 94.5 | 0 | 0 |
| `engine_3` | 11,044 | 91.7 | 91.9 | 91.9 | 92.6 | 0 | 0 |
| `module_e_1` | 8,680 | 52.5 | 52.5 | 52.6 | 52.8 | 0 | 0 |
| `module_e_2` | 10,198 | 21.3 | 21.3 | 21.3 | 85.4 | 0 -> 1,094 | 0 -> 150 |
| `engine_4` | 10,594 | 85.3 | 85.3 | 87.8 | 88.4 | 0 | 0 |
| `engine_5` | 10,905 | 93.2 | 93.2 | 93.2 | 93.6 | 0 | 0 |
| `engine_6` | 10,870 | 81.6 | 86.9 | 82.1 | 88.4 | 0 | 0 |
| `object_1` | 9,829 | 82.0 | 82.0 | 84.0 | 92.6 | 138 -> 210 | 0 |
| `object_2` | 9,838 | 67.5 | 67.5 | 67.5 | 93.8 | 3,519 -> 5,118 | 48 -> 136 |
| `object_3` | 9,983 | 51.1 | 51.1 | 51.1 | 90.8 | 661 -> 2,232 | 1,510 -> 3,215 |
| `object_4` | 9,701 | 49.5 | 49.5 | 52.4 | 81.5 | 1,773 -> 1,976 | 914 -> 1,502 |
| `engine_7` | 11,117 | 79.3 | 84.3 | 79.5 | 84.7 | 0 | 0 |
| `sound` | 1,699 | 92.9 | 92.9 | 92.9 | 92.9 | 0 | 0 |
| `module_h` | 1,770 | 99.4 | 99.4 | 99.4 | 99.4 | 0 | 0 |
| `ui_2` | 8,283 | 85.7 | 91.7 | 85.9 | 91.9 | 0 | 0 |
| `module_b_2` | 4,328 | 63.4 | 63.4 | 76.0 | 82.0 | 0 | 0 |
| `misc` | 1,374 | 54.4 | 54.4 | 54.4 | 54.4 | 0 | 0 |
| `module_e_3` | 6,246 | 15.2 | 15.2 | 15.2 | 95.4 | 0 | 0 |
| `module_c_2` | 6,302 | 78.0 | 78.0 | 94.8 | 94.8 | 0 | 0 |
| **all** | 190,890 | 72.1 | 74.7 | 74.1 | 88.7 | 6,219 -> 10,758 | 2,472 -> 5,003 |

The legit gains (engine_1/2/7, ui_2, engine_6) are the Flammie flight, the globe and flat-map
screens, landing, and the save/naming jobs. Everything in bosses, spell effects and the Fx
engine was reached only from forced states: no legit run casts at level 8 or fights a boss
with a surviving party.

## Why the first round's spell batches did not play spell effects

Two separate causes, both fixed:

1. **The batches were stopped, not failed.** `spells1` (13 of 128 results) and `spells2`
   (103 of 256) have no `failed.txt`; their logs end with `STOP file: finishing`. The
   remaining jobs were simply never run.
2. **No spell was ever cast at level 8, and only level 8 plays the Fx effects.** The Fx engine
   (`Fx_RunSpellEffect`, the D3/DC effect code of `module_e_3`) runs from
   `Spell_HitAllTargets` only when the missile kind of the spell's effect block is `>= 8`. In
   the spell records (`D0:2AA0`, block `+1`) that is true for seven spells and only in blocks 5
   and 6, i.e. cast level 8 (single / several targets): `$0C` Fireball (kind `$0C`), `$0D`
   and `$1F` (kind `$0D`, the target bursts), `$10` Fire Bouquet, `$24` Evil Gate, `$25` Dark
   Force, `$28` Lucent Beam (kind `$0E`). `partyF` pokes every magic level to 8 but leaves
   magicExp (`Actor +$1D8..$1DF`) at 0, and `Spell_SetCastLevel` drops a character or boss
   at level 8 to 7 unless `(random >> 1) + 1 < magicExp`: with magicExp 0 that never holds,
   so every cast in `spells1`/`spells2` was level 7. `mkcover2.py` pokes magicExp `$FF`
   (`MAGIC8`) for the girl and the sprite.
3. Secondary: the old `cast` profile waited fixed times (40-60 frames per menu step, because
   `$1807` stays set until the next key press, so it is not "rotation active"), rotated the
   ring the long way, and dropped the target choice: the target cursor (`ringModeFlags`
   bit 5) runs after `ringRunning` has dropped to 0, so its "menu closed" test fired first and
   the spell was never confirmed. About 2 casts per 3,000 frames happened. `profiles2.cast2`
   polls the ring every frame, rotates the short way (Right steps the index down), confirms
   the target while bit 5 is set, then waits until no party member has an effect running:
   one cast per ~400 frames, 37-47 of 48 menu sequences complete per job.

## Recipes (all in `tools/emu/mkcover2.py`, profiles in `tools/emu/profiles2.py`)

| Batch | Set | Recipe |
|---|---|---|
| `bosses2`, `bosses3`, `bosses3b` (+ `bosses2r` reruns) | forced | one job per (boss type `$57-$7F`, map entity that places it; 41 targets): the entity's event flag (`7E:CF00 + flag`) poked into its `[min, max]` range, `partyF` + `MAGIC8`, warp through a door record into the map, `fight` profile (walks to the nearest monster actor and attacks, charged attacks, 6% spell casts); party hp / MP rewritten every frame (`repoke`); `monster_hp` cuts every live monster's hp to 60/30/10/0 % of hpMax at 1,500/3,000/4,500/5,600 frames (`bosses3*`: 50/20/5/0 % at 3,000/6,000/8,000/9,000) so phases and death sequences run |
| `spells3` | forced | `cast2` (every character 1-2 x spirit entry x spell entry through the ring menu, seeded order) in six boss/monster maps at magic level 8 with `MAGIC8`, and at level 4 in three |
| `rare2` | forced | 100 casts of the sprite's ring entry (6, 0) (Evil Gate; `Fx_StartStreaks` is 1 in 64 of Evil Gate) and 4 rounds of the girl's entries 1 and 6 (Lucent Beam) |
| `monsters2` | forced | 25 maps chosen greedily to place every monster type `< $57`, entity flags poked into range, 2 doors each, 4,000 frames of `fight` |
| `weapons2` | forced | `weapons` profile: each weapon-ring entry equipped on all three characters in turn, 700 frames of `fight` with 60% charged attacks each; plus 2 jobs of `items` (item ring entry by entry) |
| `flight2` | legit | `party3w` uses the Flammie Drum (item ring entry 7, given by `give_item`) in the first area, then `fly` (long direction holds, face buttons, L/R, Start -> globe / flat map -> L/R -> B) for 6,000 frames, 12 seeds; and spot-2 triggers `$D00-$D1E` (every second one): the scripted auto flight to a landing map |
| `misc2` | legit | save over an occupied slot (`party3w_saved`), naming screens (events `$040` / `$041`) with blind input (delete paths), and two "game over" jobs (`party3w` warped into boss maps with no input) |

### Batches run

All on at most 6 emulators (two or three batches at once), 13:48-15:06.

| Batch | Set | Jobs | Results | Failed | Crashed (left out) | Wall | What it reached |
|---|---|---|---|---|---|---|---|
| `spells3` | forced | 9 | 9 | 0 | 0 | 16 min | Fx engine and the D3/DC effect code: forced-set addresses 47,229 -> 62,155 |
| `bosses2` | forced | 82 | 82 | 0 | (2 chunks of 6 jobs) | 49 min | 41 boss targets x 2 seeds; with `spells3`, legit+forced 74.1% -> 82.2% at mid-run |
| `bosses2r` | forced | 12 | 12 | 0 | 2 | 21 min | the 12 jobs of the two polluted `bosses2` chunks again, one chunk per job |
| `monsters2` | forced | 50 | 50 | 0 | 0 | 26 min | 25 maps covering every monster type `< $57`, 2 doors each |
| `weapons2` | forced | 6 | 6 | 0 | 0 | 5 min | weapon ring entries + charged attacks; item ring |
| `rare2` | forced | 2 | 2 | 0 | 0 | 13 min | 52 Evil Gates cast (of 100 menu sequences) -> `Fx_StartStreaks` ran; Lucent Beam ran |
| `bosses3`, `bosses3b` | forced | 41 | 41 | 0 | 1 | 28 + 18 min | second boss round, slower hp cuts, other door / flag value |
| `flight2` | legit | 28 | 28 | 0 | 0 | 10 min | Flammie flight, globe, flat map, auto flight to 16 spots |
| `flight3` | legit | 6 | 6 | 0 | 0 | 8 min | flight with long B holds: `WorldMap_TryLand` and landing |
| `misc2` | legit | 6 | 6 | 0 | 0 | 8 min | save over an occupied slot, naming screens, two game-over runs |

"Crashed": the job's program counter ended up spinning at `$00:FFFF` (see finding (d)). Their
coverage chunks (5 files: `bosses2_k003_c001/c002`, `bosses2r_k001_c004/c011`,
`bosses3_k002_c003`) were moved to `build/emu/coverage/quarantine/` and are not in either
merged set; `build/cover2/polluted.py` finds such chunks (an executed address in
`$00:FF00-FFFF`, or a misaligned start in the far-entry table at `C2:0000-003F`).

## Findings

**(a) Code-map errors: none.** In the final merge, 79,417 ROM instruction starts were
executed; 0 are on bytes the database does not mark as code and 0 start inside a database
instruction. During the round two such findings appeared (`C0:FFFF-C1:0002` "executed, not
code", and `C2:0007` / `C2:0008` "inside a database instruction") and both came from the
crashed runs, not from the code map; with their chunks quarantined they are gone.

**(b) Tier 2/3 code never executed after this round: 102 ranges, 2,780 bytes** (list with
references: `build/emu/coverage/c2/final/t23_never.txt`, `t23_never_refs.tsv`). By kind:

| Group | Ranges / bytes | Examples | Judgement |
|---|---|---|---|
| Already marked unused / padding | 30 / ~1,000 | `CreditsDup_Update` (`C9:FD80-FFDA`, 603 bytes, t3, no references: a second copy of the credits routine), `Unused_OldCopy_Ai_*` (`C1:0085-00F8`, `C1:275A-27CB`), `Unused_Ai_OpJnotSlotOrDist1-8` (`C1:1945-19F0`, 172), `Unused_Fx_CopyBytesLong`, `Unused_Fx_DimRingMenuPalette`, `Unused_Hud_ClearForAiAllies`, `Unused_Spell_RunEffectOverMenu`, `Unused_Sound_RebaseSrcPtr`, `unreachedRts`/`unreachedRtl`/`unreachedIndex16` bytes | dead code that decodes cleanly; nothing reaches it, nothing here contradicts it being code |
| Far-entry stubs and their targets with no caller | 18 / ~250 | `Stub_Combat_NoOpB/C` -> `Combat_NoOpEntryB/G`, `Stub_Gfx_ExpandTilesForActor`, `Stub_Map_DrawScreenFarResetDP` -> `Map_DrawScreenFarResetDP` -> `Map_DrawScreenFar`, `Stub_Actor_StartActionAnim` -> `Actor_StartActionAnim`, `Icons_ExpandTileEntry` -> `Icons_ExpandTileFar` -> `Icons_ExpandTile` (`D0:CA10-CA6D`, 94), `RingMenu_DimPaletteEntry/Far`, `Fade_OutFastFar`, `Fade_In`, `Screen_StartMosaic`, `Hud_DrawNumbersFar`, `Hud_LoadIconTilesFar` | real code (jump-table entries and the routines behind them, consistent widths), unused by this game build |
| Fx engine helpers with no static reference | 14 / ~380 | `Fx_FreeDmaQueue` (`C1:284B-2893`), `Fx_FreeSprites`, `Fx_FreePalettePool`, `Fx_GetPaletteSlotIndex`, `Fx_WriteRegisterTable` (66), `Fx_FreeRegisterWrite`, `Fx_BitMask` | plausible library code of the Fx engine never called (every Fx effect, including the rare Streaks, ran without them) |
| AI helpers with no static reference | 5 / ~60 | `Ai_Advance3`, `Ai_SkipBranchAt3`, `Ai_TakeBranchAt3`, `Ai_IsActiveMonster` | plausible helpers of unused opcodes |
| Set-up object helpers / maths, no static reference | 9 / ~570 | `SetupObj_ClassifySlotStatus` (113), `SetupObj_StepSubpixel` (99), `SetupObj_GetSlotDamageLevelHalved`, `SetupObj_FindStunnedCharacter`, `Math_MultiplySigned8`, `Math_MultiplySigned8Ppu` (135), `Math_DivideSigned8` -> `Math_Divide8`, `Setup_SendSoundCommand` | decode cleanly in the module's 16-bit convention; could be reached through an action-script code pointer not yet typed, otherwise unused helpers. Not data-like (no width conflicts, sensible prologues) |
| **Reached from data tables, just not reached by play** | 9 / ~250 | `MechRiderShot_Start/Home/WaitEnd/Update` (`C2:7456-74F8`, state table `MechRiderShot_States` + `MechRider_SpawnShot`, which itself never ran), `DarkLich_ChooseHitList` (`C2:6EBA`, record word at `C2:E838`), `DarkLichPart_WaitParentDeath`/`_End` (state table `C2:6FA8`), `Tropicallo_SpawnBlink` -> `TropicalloBlink_Update`, `ManaBeast_ChooseSpellByBuffs` (t3) | real code: referenced from object records / state tables that exist in the data; the triggering attack (Mech Rider's shot, Dark Lich being hit, Tropicallo's blink, the Mana Beast's buff check) did not happen in the runs |

None of the never-executed tier 2/3 ranges looks like data misread as code.

**(c) M/X differences with a length-dependent immediate: none.** The final report lists
1,818 instructions seen with an M/X state the database does not give them (1,556 before),
306 of them never in the database state (331 before); for none of them does the instruction
length depend on the differing flag. The new ones are in the newly reached code and are of
the kinds the first round described (interrupt entries, shared helpers entered in several
states).

**(d) Crashes in forced boss runs (not code-map errors).** Three jobs ran away:
`bosses2r_t72_m0ED_f0` (Mech Rider, third fight, map `0ED`, no flag poke; at frame 1,312,
before any hp cut), `bosses2r_t66_m077_f4` and `bosses3_t66_m077_f0` (type `$66`, map `077`;
frames 6,296 and 4,700). Path, from the coverage of the polluted chunks:
`ScriptedObj_Update` (`C2:34D8`, tier 2) takes `SetupObject::state`, doubles it and jumps
through `JMP (ScriptedObj_States,X)` at `C2:3501`; a state beyond the table's end read the
word `$0007` -> `C2:0007` (the middle of the far-entry `JMP` at `C2:0006`), `C2:0008` `COP`,
and the CPU ended up executing `$FF` bytes at `$00:FFFF` for the rest of the job. So a scripted
boss object reached a state number with no entry (states 0-6 are in the table; `extraStates`
covers higher ones only when set). This happened only in forced states (party kept alive,
boss maps entered out of story order); whether the retail game can reach it is open. Worth a
look by whoever owns the action scripts / `ScriptedObj_States`.

## Tooling changes (`tools/emu/`)

| File | Change |
|---|---|
| `coverage.py` | `SOM_COV_MERGED_DIR` environment variable: the merged sets (`merged*.cov.tsv` / `.romread.tsv` / `.cdl`) live there instead of `build/emu/coverage/` (per-run files stay where they were). The temporary merge files are now written next to the merged file with the process id in the name (two batch drivers merging into the same set no longer share one temporary name) |
| `batch.py` | worker cap 3 -> 6 (the brief allowed 6 emulators) |
| `jobs.py` | job fields `repoke` (WRAM writes every frame after the action fired), `late_pokes` (once, N frames after), `monster_hp` (set every live monster actor's hp to a percentage of hpMax at given frames); registers the `profiles2` profiles; result field `casts` (cast2 log: character, spirit entry, spell entry, menu completed, spellId at cast start or -1); crash guard: a job whose program counter is in `$00:FF00-FFFF` at a frame end stops there and its result gets `"crash": "frame:PC"` |
| `profiles2.py` (new) | profiles `cast2`, `fight`, `items`, `weapons`, `fly`, `drum` |
| `mkcover2.py` (new) | job lists `bosses`, `spells`, `monsters`, `weapons`, `flight`, `list-bosses` |
| `probe.py` (new) | runs one job untraced (about 3 times faster than traced) and says from the emulator's code/data log which routines ran; screenshots, WRAM watch |
| `unexec.py` (new) | database routines by never-executed bytes; `--ranges` lists tier-2/3 ranges never executed |

## What was not done

- **Monster AI (`module_e_1`) did not move** (52.5% -> 52.8%) although every monster type was
  fought. Most of what is left are opcode handlers no script uses: the AI codec doc says 147
  of the 256 opcodes do not occur in the scripts, and e.g. `jnfind special`, `jnotslot`,
  `jnfind party, vline/hline`, `act_c0` and `op_F6` occur 0 times in `assets/vm/ai/scripts.ais`;
  `act_44_all` (`Ai_OpCastSpellOnGroup`, 159 bytes) and `jonscreen` occur once each. The
  remaining 47% of the module is therefore largely unreachable from the game's data, not
  missed by play. A per-handler "used by data" list was not built.
- **Spells on several targets ("all") were not cast**: `cast2` confirms the default target;
  `Spell_SetupSpreadMissiles` (197 bytes), `Spell_SteerMissilesStep` (271) and
  `Spell_RotateMissiles` (92) are probably that path and never ran. Spell levels other than
  8 and 4 (and the first round's 7) were not cast.
- **Bosses not fully reached**: the Mana Beast's death (`ManaBeast_FinalZoom`, `_DeathBurst`,
  `_StartDeath`, `_TriggerDefeatEvent`; the fight runs but cutting hp did not bring the death
  sequence), Mech Rider's shot (`MechRider_SpawnShot`, `MechRiderShot_*`), Wall Face pushing
  the party (`WallFace_PushCharacters`) and Doom's Wall's shot (`DoomsWall_FireShot`), the
  pull / drop projectiles (`ProjectilePull_*`, `ProjectileDrop_Start`), Aegagropilon's
  swallow (`Aegagropilon_SwallowTarget` / `_ReleaseTarget`), Mantis's homing shot
  (`Mantis_SpawnHomingShot`, `HomingShot_*`), Tropicallo's blink. Their action lists depend on
  conditions (party position, status, phase) the `fight` profile did not create.
- **World map**: `WorldMap_ProjectPoint` (430 bytes) and `WorldMap_OrbitStep` (the roaming
  sprite and the scripted orbit) never ran; cannon travel was not tried (no recipe found in
  the time).
- **Ending**: not run beyond the first round's staff roll job; `CreditsDup_Update` is
  unreferenced.
- Treasure traps (5 of 6 `Treasure_Trap*`), shop refusals (`Shop_RefuseForgeMaxed`,
  `_RefuseForgeNoGold`, `_RefuseNoRoom`), name-entry delete paths, the save-confirm summary
  were not checked one by one after `misc2`.
- Coverage of the `$7E` RAM programs and the per-batch "maps reached" summary (`reach.py`)
  were not redone for the new batches; `docs/handoff/coverage.md` was not regenerated (it is
  the first agent's document; `python tools/emu/coverage.py report --handoff ...` would
  rewrite it from the new merged files).
- `selftest.py` was not rerun after the `jobs.py` / `coverage.py` changes; every new batch
  ran through the changed code, and the old job kinds (no new fields) take the same path as
  before apart from the crash guard, which only stops a run whose PC is in `$00:FF00-FFFF`.
