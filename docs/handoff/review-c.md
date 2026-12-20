# Review: review-c (module_e_1, module_e_2, module_e_3, object_1 ... object_4)

Independent review of the names in the seven modules, 2026-12-20. Static reading only; no
emulator was run. Checks at hand-back: `python tools/build.py --build-dir build/review-c`
prints **MATCH**, and `python tools/lint.py` prints **0 error(s), 0 warning(s)** for the
whole tree. Earlier in the session lint showed one error in another agent's file
(`db/assets/misc.txt:13`, an asset overlap); it was gone by hand-back.

## How far the review went (stated plainly)

- **Step 1** (cross-module items) and **step 2** (names flagged as uncertain): all done; each
  item is below.
- **Step 3** (every routine): I read the name and header of every named routine in all seven
  modules (about 1,350). I read the body for anything that makes a specific claim, about 120
  routines: every flagged name, every routine I renamed, and samples of each family (hit
  boxes, maths, scripted objects, AI search and `jnot` handlers, colour steps, effect start
  routines). Families that follow one systematic pattern got only a sample read: the AI opcode
  handlers (`Ai_Op*`, `Ai_Find*`), the `ActionOp_*`, `ObjAnim_*`, `Setup_Op*` and `Math_*`.
  Local `@loc_` labels were not reviewed.
- **Step 4**: notes only (below); no tool changes.

## Tally per module

"Confirmed" means the name and header agree with the code as far as I read it: header
checked for all of them, body read for the subset described above.

| Module | Routines | Confirmed | Renamed | Newly named (were automatic) | Header corrected / added | Could not decide |
|---|---|---|---|---|---|---|
| object_1 | 196 | 186 | 2 | 4 | 13 | 1 (`sub_C2051C`) |
| object_2 | 227 | 213 | 8 | 0 | 9 (+ 6 lines `phaseOffset` -> `mode`) | 5 name groups (below) |
| object_3 | 235 | 229 | 0 | 0 | 0 | 2 name groups |
| object_4 | 239 | 208 | 27 | 0 | 17 (10 were missing) | 3 name groups |
| module_e_1 | 316 | 298 | 0 | 1 | 12 (dead copies, stray RTS) | 0 |
| module_e_2 | 179 | 155 | 1 | 20 | 33 (18 far wrappers had none) | 0 |
| module_e_3 | 73 | 73 | 0 | 0 | 1 | 0 |

Still automatic, now each with a reason in its header: object_1 `051C` (writer of the byte
unknown), `0A3F` / `0A43` (`$FFFF` stubs); object_2 `36B8`, `3E26`, `4411`, `4535`; object_3:
lone RTS bytes, `60AD`; object_4 `9FF8`; module_e_1 `0085-00F0` (stale copies of the flow
helpers), `1945-19C6` (dead inverted handlers), `2123` / `2139` / `214C` (stray RTS); module_e_2
`2728-27B4` (stale copies), `286C`, `3113`, `31E4`, `3312`, `331F`, `479D`.

## Renames (old -> new, reason)

### object_1
- `ObjAnim_SetLinkedByte` -> `ObjAnim_SetLinkedReaction`: the command writes `Actor::reaction`
  (`C2:185F`).
- `ObjAnim_RunAnimScriptCommand` -> `ObjAnim_RunActorAnimCommand`: it calls `Setup_RunAnimCommand`
  (an engine_3 animation command on actor `setupAnimCommandActor`). The header called that "the
  third interpreter", which is `ScriptedObj_RunAction`.
- Were automatic: `C2:0989` `SetupObj_GetSlotDamageLevelHalved`, `C2:09D6`
  `SetupObj_ClassifySlotStatus`, `C2:0A25` `SetupObj_TestSlotAttackLevel`, `C2:0A9A`
  `SetupObj_StepSubpixel` (all unreferenced, but their behaviour is clear).

### object_2
- `Tropicallo_ThrowLimb/MoveLimb/RaiseLimb/SwingLimb/OrbitLimb/PullLimbBack/MoveLimbFast/WaitLimb`
  -> `Tropicallo_ExtendPieces / MovePiecesOut / RaisePieces / CirclePiecesThenCast / CirclePieces /
  PullPiecesBack / MovePiecesFast / WaitForPieces`. Nothing shows that pieces 3-4 of the frame
  are a limb: the code only moves those two pieces. A web search did not settle it either
  (logged in `docs/sources.md`). The new names say what the code does.
- Struct field `BossObject::phaseOffset` -> `BossObject::mode`: Kilroy and Minotaur use it as a
  half-HP list offset, and the object_3 bosses use it for list sets, flag bits and an angle.
  object_3's private `BossVars::mode` was merged into it (the struct was removed and 51 overrides
  rewritten).

### object_4
- `WallFace_CastOnPart` -> `WallFace_ReviveEye`: spell `$21` is REVIVIFIER in the spell table
  (`assets/tables/spells.tsv`), cast on the dead eye. This confirms name-p's inference.
- `WallFaceCaster_CastSpell8/6/19/8Doom` -> `..._CastEnergyAbsorb / CastFreeze / CastThunderbolt /
  CastEnergyAbsorbDoom`, and `WallFaceCaster_CastOnWall` -> `WallFaceCaster_CureWall` (spell `$0B` =
  CURE WATER): the spell ids come from the code and the names from the spell table.
- `WallFaceCaster_Shot23/Shot10/Shot16` -> `WallFaceCaster_FireShot17 / FireShot0A / FireShot10`: the
  old numbers were decimal forms of the hex kinds the headers cite. The kinds have no names.
- `ManaBeast_Spell0..6` -> `ManaBeast_CastWallOnSelf / CastDefenderOnSelf / CastLunarBoostOnSelf /
  CastSpeedUpOnSelf / CastLucidBarrierOnSelf / CastDispelMagic / CastLucentBeam`: from the spell
  words (`$0222`, `$0205`, `$021C`, `$0204`, `$0229`, `$0026`, `$0028`); a high byte of 2 means
  "itself" (`SetupObj_SetSpellTargets`). `ManaBeast_ChooseSpellWall` -> `ManaBeast_ChooseAttackSpell`
  (Dispel Magic when the target has Wall, else Lucent Beam one time in three).
  `ManaBeast_CastSpellIndex` -> `ManaBeast_CastSpellByIndex`. Headers were added for all 10.
- `ProjectileRainbow_*` (4 labels) -> `ProjectileColorCycle_*`; "rainbow" was a visual guess, and
  the code rotates a colour row.
- `ProjectileTouch_*` (5 labels) -> `ProjectileNoCellTiles_*`; "touch" was a guess, and the one
  difference from `Projectile_Start` is that `SETUPOBJ_CELL_TILES` is cleared.

### module_e_2
- `Fx_FacingToFlipBits` -> `Fx_FacingToHeading`, and field `FxSpellEffect::flipBits` ->
  `FxSpellEffect::heading`. Facing 0/1/2/3 -> `$C0/$40/$00/$80`, and `Fx_RunSpellEffect` offsets
  the origin $14 pixels along it (bit 6 = y axis, bit 7 = negative). That is a 256-step angle, and
  Fireball and Lucent Beam add `$40` / `$C0` to it.
- Named name-l's 19 thunks: `Fx_Start/Step/Free{DarkForce,Fireball,EvilGate,FireBouquet,LucentBeam,Streaks}Thunk`,
  plus `C1:2C06` `Fx_StartTargetBurstsThunk`. Each is `JSL target / RTS`, and the step/end
  addresses are the immediates the start routines store. `C1:4810` is unreferenced (the Evil Gate
  start calls `Fx_StartStreaksFar` directly).
- `C1:3007` -> `Fx_ExpandEffectTiles` (calls `Gfx_ExpandTilesWithColorSet` with DB = `$D4`, D = 0,
  X - `$2000`).

### module_e_1
- `C1:057E` -> `Ai_IsActiveMonster` (unreferenced: active on screen and typeId < `$80`).

## Comment corrections of substance

- object_1 `SetupObj_GetDamageLevel`: the header said hp / hpMax. The code computes
  hpMax / hp (`Math_Divide16`, A = hpMax, B = hp), capped at 4, so 1 = above half HP and 4 = at
  most a quarter. hp = 0 on a live object would leave `mathResult` stale.
- object_1 `sub_C2051C`: the four `*_TestHit` callers discard its carry (they call
  `SetupObj_TakeHitReaction` next). Only the end test `C2:36B8` uses the carry.
- object_1 `SetupObj_CheckDefeated`: the field is `groundTile` `+$4C`, not `+$48`. Two headers
  (`0B14`, `0B8B`) now name `Setup_RunAnimCommand` instead of `C2:3963`.
- object_2 `SetupObj_SpawnProjectile`: its parameter stores now use `Projectile::parent / target /
  targetSlot / kind / paletteId` (they were BossObject names), and the header says so.
- object_4 Mana Beast `ChooseSpell*` headers: spell indexes now named.
- module_e_2: headers were added for the 18 far wrappers `C1:2E7C-2ED9`. The four operands at
  `C1:338F/3498` (record `+$2C`, printed as `hdmaenShadow`) and `C1:35A9/35B3` (record `+$22`,
  printed as `tsShadow`) are forced back to numbers.
- module_e_3: the 28 handler immediates (`#$2805` ... and `#$3711` / `#$345A`), plus 2 in
  module_e_2 (`C1:2C78/2C7E`), are now `.loword(label)`. Cross-file overrides link now; the old
  module doc said they could not.

## Step 1 items, one by one

| Item | Result |
|---|---|
| `sub_C2051C` / `C2:36B8` | **kept automatic**. The byte is Actor `+$35`, the high byte of `entityOffset`. No writer is visible in the generated source except entityOffset word stores. Header rewritten (see above) |
| `SetupObj_GetDamageLevel` header | corrected |
| unreferenced `0989-0A9A` | 4 named, 2 `$FFFF` stubs left automatic with headers |
| raw `$62` / `$A7` in object_1 | `C2:0DA0` -> `SetupObject::centerYOffset`, `C2:0BB8` -> `SetupObject::shadowSize`. Both had printed as wrong RAM names (`ram_7E0062`, `column2Vram+1`) |
| `BossObject::phaseOffset` | renamed `mode`, BossVars merged |
| `SetupObj_SpawnProjectile` params | Projectile fields applied |
| `setupWorkA/B` (7E:0358/035C) | kept generic. Added `7E:035A setupWorkC` (Dragon hover base, 8.8 with setupWorkA; `Dragon_Init`, `Dragon_Hover`) and fixed the notes: for the dragon `$035C` is the hover phase |
| Actor `$0A`, `$29`, `$46`, `$47`, `$74`, `$92` | appended to `db/global/structs.txt`: **`$0A 1 moveTimer`** (counted down at `C0:EB82` / `C0:FBEF`; at 0 the speeds, animId and scriptedActionPending are cleared; set by the ObjAnim linked-speed commands, the Wall Face push (5 frames), door walks) and **`$29 1 moveOverride`** (bits 0/1 zero the x/y motion that frame, bits 2/3 take it from `+$3A/+$3B`, cleared except bit 7 by `Actor_ApplyGroundEffects`; set by `SetupObj_SetCharacterBlockBits` and the collision code at `C1:D017`). `$74` is already `Actor::typeRecord+4`; overrides in object_2/4 now use it. `$46`, `$47`, `$92` left numeric (only "cleared/set at spawn" is known); object_1's wrong names there (`joypadHeld+4/5`, `tileAnimSource`) were replaced by numbers |
| C1 thunks / `flipBits` | done (above) |
| 12 trace seeds for module_e_3 | **applied** in `db/modules/module_e_3/trace.txt`. First checked in a db copy: the code map changes only in module_e_2/e_3 (tier promotions and range merges), and the generated module_e source is identical apart from comments. Then `trace.py --module module_e_2`, `--module module_e_3`, `reloc.py` and the build. I ran the two per-module retraces rather than a full `trace.py` (same result, it touches no other module's code.txt). `reloc.py` also rewrote `engine_4/operands.auto.txt` and `data/data.auto.txt`; that comes from other agents' recent db changes (`Gfx_CasterTiles`, a `D0:BB0C` table length), not from these seeds |

## Step 2: uncertain names, decisions

| Name(s) | Decision | Evidence |
|---|---|---|
| `MechRider_ChooseAttackFirst/Second/Third` | **confirmed** | monster levels of types `$60` / `$64` / `$72` are 23 / 37 / 58 (`assets/tables/monsters.tsv`), the order spawnParam 0/1/2 |
| `BitingLizard_*` vs Tonpole | **confirmed** (named after one of three types sharing record 5) | `BitingLizard_LoadLizardStats` = `Stats_InitMonster $7A` |
| `Jabberwocky_*` (shared with Hydra) | confirmed | set-up scripts `$5C` / `$6D` spawn `C2:56DB`; hpThreshold divisor 2 / 6 by spawnParam |
| `Brambler_*` | **confirmed** for the creature (`Brambler_Start` = `Stats_InitMonster $67`, Brambler in the monster table); "vine" kept as the word for its segment chain | |
| `WallFace_CastOnPart` / caster spells | renamed with spell names (above) | spell table |
| `Tropicallo_*Limb*` | renamed to behaviour (above) | |
| `ProjectileRainbow_` / `ProjectileTouch_` | renamed to behaviour; `ProjectileFlash_` and `ProjectileAllEffect_` kept (they say what the code does) | |
| `GreatViperTail_*` | kept | the last two pieces of the segment chain run their own state table |
| `GreatViper_ReleaseTarget(Quiet)` | kept | reaction `$0E`, flinchTimer 1, displayFlags bit 7 cleared, the same pattern as the other grab/release pairs |
| `*Unused` (object_4) | kept | no static reference; copies of live routines |
| `MantisProp_*` | kept | a static object at a fixed map point that changes script on an event flag: "prop" claims no identity |
| `SetupObj_FindStunnedCharacter` | kept | status mask `$0012` = bit 1 (in STATUS_FLINCH) and STATUS_UNCONSCIOUS |
| **Could not decide**: `SetupObj_FadeToGlowPalettes`, `SetupObj_EndAfterGlow`, `DarkLich_FadeRowsToGlow/Normal/Zero`, `DarkLich_BlendLayer2` | kept, unverified | "glow" is the only visual word. The code is palette fades to fixed ids; with no view of the palettes there is nothing better to call them |
| **Could not decide**: `WallFaceOverlay_*`, `DragonLowPart_*`, `DragonOverlay_*`, `LimeSlimeFlash_*`, `TropicalloBlink_*` (reached only from the unreferenced `C2:4535`), `SetupShadow_*`, `SetupBurst_*`, `BlinkTask_*`, `ColorRotateTask_*` | kept | the names describe placement or effect, not identity; the graphics were not viewed |
| **Could not decide**: Mana Beast state names | kept | flow matches name-p's table where I sampled it (states 0, 1, 4, 11, 18, 19); late states not read in full |

## Needs applying elsewhere (files I do not own)

- `docs/formats/setup-sprites.md` lines 64 and 72: `ObjAnim_SetLinkedByte` ->
  `ObjAnim_SetLinkedReaction`, `ObjAnim_RunAnimScriptCommand` -> `ObjAnim_RunActorAnimCommand`.
- C0 stub `C0:001B` is still `sub_C0001B`. It is called by Mana Beast, Wall Face and Tropicallo
  spell casts; name-m proposed `Spell_BeginCastFar`, and the code here agrees.
- New global Actor fields `moveTimer` (`$0A`) and `moveOverride` (`$29`): engine_2/3/4/5 files
  show these as `actors+10` / `actors+41` today and will pick the names up automatically. The
  engine_3 comments (`C0:D2E0`, `C0:D47A`) and engine_2 comments (`C0:B9B6`...) say "+$29 forced-move
  bits" and "+$0A walk timer"; review-a may want to reword them.

## Shared symbols that should move to db/global

- `setupWorkA/B/C` (object_3 ram.txt; used by object_2, object_3, object_4).
- module_e_2's `tmShadow`, `tsShadow`, `cgadsubShadow`, `bgModeShadow` (written by the main game too;
  name-d's proposal stands).
- `aiChargeLevel` (module_e_1; also used by module_c and ui_2).
- `STATUS_*` (module_b_1) are used by object and AI comments; global would let overrides use them.

## Step 4: struct binding (notes, no tool change)

- object_1 has **no** `X=` struct context at all, so every `abs,x` record operand needs a
  hand override. Where one was missing, the generator printed a bank-0 RAM name of the same
  number: `C2:0BB8` `column2Vram+1` (really `shadowSize`), `C2:22DC` `tileAnimSource` (`+$92`),
  `C2:22E4/7` `joypadHeld+4/5` (`+$46/$47`), `C2:1336/9` `bgModeShadow` (`+$29`). All are fixed by
  overrides now. A context like object_4's (`X=SetupObject Y=SetupObject`) would not have helped
  either, because SetupObject does not fall back to Actor (name-p's observation, confirmed:
  object_4 needed numeric overrides for `$0092`, `$0046`, `$0047`).
- module_e_2 has about 230 indexed operands printed as `ram_7E00xx,x/y` (record offsets of the
  burst, palette-layer and register-node records that have no struct). They are not wrong names,
  but they are not relocatable meaningfully either. Two were wrong names (`tsShadow`,
  `hdmaenShadow`) and are forced to numbers now. Structs for those records would fix the rest.
- The object_1 hit-box code uses the `scope=setupObj` maths scratch names (`mathResult`,
  `mathRemainder`) for box coordinates (`C2:12B4...`): one direct-page word with two meanings
  under one scope.
- `Ai_GetObjectOperand` returns object + offset, and the AI `v*` opcodes then read
  `$0180,x`, printed `Actor::typeId,x`. The offset is relative to `$180` (the stats block), so the
  field name there is the base of the block, not typeId. The header says so; a scoped override
  or a plain `$0180` would read better.

## Files changed

`db/modules/{object_1,object_2,object_3,object_4,module_e_1,module_e_2,module_e_3}/` (labels,
comments, operands, structs, ram, trace as above), `db/modules/module_e_{2,3}/code.txt` (by
`trace.py`), the `*.auto.txt` files rewritten by `reloc.py`, `db/global/structs.txt` (2 Actor
fields appended), `docs/modules/{object_1,object_2,object_3,object_4,module_e_2,module_e_3}.md`,
`docs/sources.md` (one entry), this file. Scratch: `build/review-c/` (`ed.py`, `dump.py`, a db copy
and a second build dir `build/review-c-e3/` used for the seed check). Nothing committed or pushed.
