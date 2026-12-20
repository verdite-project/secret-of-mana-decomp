# ctx2-b: second struct-context pass (module_e_1..3, object_1..4)

Scope: the hand-written db files of module_e_1, module_e_2, module_e_3, object_1, object_2,
object_3 and object_4, plus their docs/modules/*.md. No tool, generated file, `src/`, global file
or other module was edited.

Checks:
- `python tools/dis/reloc.py` changed nothing.
- `python tools/build.py --build-dir build/ctx2-b` prints MATCH (SHA-1 8133041a…).
- `python tools/lint.py` ends `lint: 0 error(s), 0 warning(s)`.

## How it was checked

A scratch helper (build/ctx2-b/t.py) loads the generator in process and writes the text of every
instruction in the seven modules. Every batch was diffed against the listing from before the pass.

- **Pruning:** an override was removed only when the instruction's text with and without it is
  identical.
- **Context lines:** a candidate line was accepted only when no instruction without an override
  changed text and at least one override became redundant.
- **Result:** the final listing differs from the starting one in 13 instructions. All 13 are
  intended new names (below). Every other change was override → context and left the text
  identical.

## Counts

Override lines are non-comment lines in operands.txt. Placeholders are `ram_7Exxxx` uses, one per
instruction.

| module     | overrides before | after | context lines before | after | placeholders before | after |
|------------|------------------|-------|----------------------|-------|---------------------|-------|
| module_e_1 | 231              | 231   | 186                  | 186   | 0                   | 0     |
| module_e_2 | 96               | 29    | 126                  | 158   | 6                   | 6     |
| module_e_3 | 109              | 69    | 97                   | 110   | 0                   | 0     |
| object_1   | 61               | 44    | 143                  | 144   | 6                   | 6     |
| object_2   | 102              | 17    | 245                  | 263   | 4                   | 0     |
| object_3   | 105              | 17    | 322                  | 344   | 0                   | 0     |
| object_4   | 244              | 11    | 163                  | 270   | 0                   | 0     |
| **total**  | **948**          | **418** | 1282               | 1475  | **16**              | **12** |

ctx-b's 954 / 17 had already dropped to 948 / 16 before this pass started.

## What was done

1. **SetupObject / Actor and the other overlays.**
   - Every `X=`/`Y=` line in object_1..4 was tried with fallback structs appended, without
     reordering, so existing fields keep winning. About 80 existing lines changed, for example
     `SetupObject` → `SetupObject|Actor`, `BossObject` → `BossObject|SetupObject|Actor`,
     `Projectile` → `Projectile|SetupObject`, `Actor` → `Actor|SetupObject`.
   - New segment lines go from one load of the index register to the next. A REP/SEP that leaves
     the X flag alone does not end a segment. Each new line binds the per-object struct with the
     set-up fallbacks, for example `X=ManaBeast|SetupObject|Actor`, `X=WallFaceCaster|SetupObject|Actor`,
     `X=Jabberwocky|…`, `X=JabberHead|…`, `X=LimeSlime*|…`, `X=DragonPart|…`, `X=Projectile|…`,
     `X=BossObject|…`.
   - These new lines sit under `# ctx2-b:` headers at the end of each context.txt.
   - Two ctx-b lines that the new lines made dead were removed (object_3 C2:57A3, object_1 C2:2005).
   - 6 lines ended up as `SetupObject|Actor|BossObject` or `SetupObject|BossObject`. BossObject is
     last there because putting it first would rename other operands.
2. **Pointer walks.**
   - The numeric overrides of module_e_2 (58) and object_2's Brambler vine walk (12) became
     `X=ptr`/`Y=ptr` ranges. Each range is the whole routine where that changes nothing else, and
     narrower otherwise.
   - Where a range covered a ROM-label operand (lint error), it was split around that instruction.
   - The Actor `$0092`/`$0046`/`$0047` stores (object_1/2/4) are now
     `X=SetupObject|Actor|ptr` (or `Actor|ptr`) over the few instructions involved.
   - **Kept as overrides, on purpose:** places where the register holds a record and the number
     was chosen over an existing field. A ptr range there would say the wrong thing about the
     register:
     - module_e_1 `$0000,x` compared with 1 (Ai_IsActiveOnScreen, Ai_IsValidOther, the 8 jnotSlotDist
       handlers; Actor::slotState would print);
     - `$01ED,y` (Actor::attackRecoveryTimer would print);
     - `$0060,y` (effectState; the code compares it with `$E0`);
     - object_4 `$00B4,y` on the Viper leader (C2:79C9/79D1; SetupObject::params+4 would print).
3. **7E:F500.**
   - It is the Jabberwocky neck history, `$200 * headIndex + 4 * historyIndex + $40 * joint`. New
     routine-local RAM name `jabberNeckHistory` (object_3/ram.txt, `in=JabberHead_Start,JabberHead_FollowNeck,JabberHead_BuildPieces`).
   - The 9 operands that printed `actors+$1400+Actor::colorCycle…` / `actors+$1500` now print
     `jabberNeckHistory[+n]`.
   - object_3's `X=offset` line at C2:5A2A was dropped because it is no longer needed.
   - Headers and docs were updated to the new name.
   - **C2:0EB1/0EE2** (`actors+Actor::xPos,y`) are correct: Y = character slot × $200 in
     SetupObj_MeasureCharacterOffsets.
4. **dx/dy segments.** The new segment lines include dx/dy instructions. Under D=$0200 those keep
   their RAM names, so this needed no special handling. No segment under D=$0000 qualified.
5. **Unions.**
   - **BossObject view `tropicallo`:** `$7A 1 savedPiece4X`, `$7B 1 savedPiece3X`.
     - Confirmed from the code: Tropicallo runs its own state table (Tropicallo_States) and never
       runs action lists.
     - Tropicallo_Idle saves the offsetX of pieces 4 and 3 of its piece list (setupPieceLists+17/+13)
       there. Tropicallo_CirclePiecesThenCast restores them.
     - Selected at C2:47F8-4801 and C2:4AB1-4ABD. This clears object_2's 4 placeholders.
   - **`FxRegWrite:freeList`:** now also selected at C1:44CB, C1:4504-450D, C1:4655 and
     C1:4691-469C (4 `nextFree` overrides gone). C1:44D2 stays `register`: it stores the register
     byte, with next = 0, into a node it has just taken.
6. **module_e_1 AI operands.**
   - The `v*` handlers already use `X=Actor:stats`. 13 operands print `statBlock`.
   - The other 231 overrides are constants and immediates (`AI_DIST_*`, `AI_DIR_*`, `AI_ACTION_*`,
     `.sizeof(Actor)`, `.loword(actors)`, squared distances, status masks) plus the deliberate
     numbers above. No context rule applies to an immediate, so they stay.
7. **Placeholders (12 left).** None can be named from the code:
   - module_e_2 C1:2607/268A `ram_7E014E,y`: Actor $14E, only ever cleared.
   - module_e_2 C1:3A13 `ram_7E0099`: written once by Map_LoadHeader (8 when header byte 5 & $C0 = $40)
     and read by the shop opcodes and Fx_BeginSpellEffect. This is engine RAM; the owner should name it.
   - module_e_2 C1:3DB5 `ram_7E8422`: written, never read.
   - module_e_2 C1:3E59/3E5D: FxSpriteGroup bytes $09/$0A, written, never read.
   - object_1 C2:0DA9/0DAC `ram_7E0018/001A` (abs): bank-0 words. The engine uses them for
     Party_FollowLeader and is still unnamed; left to that owner.
   - object_1 C2:0FF9/0FFE/1349/134E `ram_7E0281/0283`: written, never read.
8. **Stale names fixed.**
   - `Stub_Stats_InitMonster` → `Stub_Stats_InitActor`: object_1 C2:2293, object_3 C2:6292,
     object_4 C2:7ED5, object_2.md.
   - `Stats_InitMonster` → `Stats_InitActor`: object_1 structs header, object_1.md, object_2 C2:4B27.
   - `Stub_Stats_LoadSpecialAttack` → `Stub_Stats_LoadAttackRecord`: object_2 C2:3940, object_4
     C2:82C0 and C2:86E4, object_2.md:63.
   - object_4 C2:7ABD "C0:006F, Combat_KillMonsterFar" → `Stub_Combat_KillMonster`.
   - Raw stub addresses replaced by names:
     - `C0:006F` in object_1 C2:0B8B and object_3 C2:5FF1 / C2:72C1;
     - `C0:001B` in object_1 C2:01F9, object_4 C2:9445 / C2:7DB5, module_e_1 C1:1E16, object_2.md;
     - the stub list in object_1.md.
   - **Not changed:** the brief's "object_1 `Stub_Spell_CastFar` → `Stub_Spell_BeginCast`" is not
     a stale name. C2:01F9 calls both, `jsl Stub_Spell_BeginCast` (C0:001B) and, when that
     returns 0, `jsl Stub_Spell_CastFar` (C1:800F, engine_4). Only the address `C0:001B` beside it
     was replaced.
   - object_2.md now gives scope `setupMath` for the maths scratch (was `setupObj`).
   - Docs that said record fields come from operands.txt were updated: module_e_1.md, object_2.md,
     object_4.md, module_e_3.md, and the object_1 / object_4 struct headers.
   - A scan of `Word_Word`, `Struct::field` and backticked camelCase tokens against every label,
     RAM, struct, field, constant and register name finds nothing undefined except wildcards
     (`AI_DIST_*`, `Ai_Find<Group><Test>`, `Math_Direction*`) and two deliberate "was …" notes
     (`ObjAnim_RunAnimScriptCommand`, `BossVars::mode` / `phaseOffset` / `flipBits`).

## What remains and why (418 overrides)

- **Constants, label bytes and handler immediates:** most of module_e_1 (≈215), object_1 (≈44),
  module_e_2 (≈23), module_e_3 (≈28). This is the intended use of operands.txt.
- **Nested slot expressions**
  (`FxSpellEffect::slots+n*.sizeof(FxEffectSlot)+FxEffectSlot::arg`, ≈45 in module_e_3, 3 in
  module_e_2), plus `FxSpellEffect::slots+FxEffectSlot::target` read through a pointer. There is
  no context rule for an array of structs inside a struct.
- **Same byte, different struct order:**
  - `BossObject::targetSlot` vs `SetupObject::linkedSlot` ($A9; object_2 ×9, object_3 ×2, object_4 ×1);
  - `WallFace*::targetAngle` vs `BossObject::targetDir` ($AB; object_4 ×8);
  - `BossObject::thinkDelay`, `mode`;
  - `SetupObject::params` vs `BossObject::actionList`.
  The segments around these use the other struct first, so a list cannot fix them without
  renaming neighbours.
- **The deliberate numbers listed in item 2.**

## Proposals (not done; not my files or renames)

- `BossObject::targetSlot` and `SetupObject::linkedSlot` are the same byte with the same use:
  object_3's Jabberwocky code uses linkedSlot as its target slot. Keep one name and make the other
  a view, or drop it.
- `Actor::attackRecoveryTimer` covers $1ED. module_e_1's AI opcodes read `$01ED` as a separate flag
  ("unless field $01ED is set"). The field's size, or a separate `$1ED` field, should be checked by
  the Actor owner.
- 7E:0099 (map header flag, 8 when header byte 5 & $C0 = $40) and 7E:0018/001A (Party_FollowLeader)
  need names from the engine owner.

## Tool notes

No generator problem found. Two things worth knowing:

- **A `ptr` range over a label operand is a lint error, but the text is unchanged.** The generator
  ignores ptr there and prints the label anyway. So a before/after text diff does not catch it;
  only lint does.
- **Struct fallback lists only append.** To make `BossObject|SetupObject|Actor` win where
  `SetupObject` has a field at the same offset, the list has to be reordered. Reordering usually
  renames neighbouring operands. Per-instruction lines would work, but they only move an override
  into context.txt.
