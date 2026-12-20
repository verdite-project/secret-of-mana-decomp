# ctx-b: struct contexts, scratch names and override pruning (module_e_1..3, object_1..4)

Scope: the hand-written db files of module_e_1, module_e_2, module_e_3, object_1, object_2, object_3 and
object_4. No tool, generated file, `src/` or other module was edited. Nothing was added to
db/global/structs.txt or db/global/ram.txt. The final state builds MATCH (SHA-1 8133041a…) in build/ctx-b,
and `python tools/lint.py` ends `lint: 0 error(s), 0 warning(s)`.

## Counts

Placeholder uses are automatic `ram_7Exxxx` / `ram_7Fxxxx` names in the generated source.

| module     | placeholders before (uses/distinct) | after | override lines before | after |
|------------|-------------------------------------|-------|-----------------------|-------|
| module_e_1 | 11 / 3                              | 0 / 0 | 701                   | 231   |
| module_e_2 | 232 / 36                            | 6 / 5 | 232                   | 98    |
| module_e_3 | 9 / 3                               | 0 / 0 | 440                   | 109   |
| object_1   | 355 / 43                            | 7 / 5 | 478                   | 61    |
| object_2   | 411 / 43                            | 4 / 2 | 798                   | 102   |
| object_3   | 270 / 23                            | 0 / 0 | 1011                  | 105   |
| object_4   | 179 / 15                            | 0 / 0 | 545                   | 248   |
| **total**  | 1467                                | 17    | 4205                  | 954   |

- **How placeholders were counted:** one per instruction. Counting with `grep -o` over build/ctx-b/src gives module_e 252/39 → 6/5 and object 1217/76 → 13/9; that grep counts every match on a line.
- **How override lines were counted:** non-comment lines in operands.txt.
- **module_e_2 additions:** its "after" figure includes about 80 overrides I added myself. These are nested slot expressions, `FxRegWrite::nextFree`, and numeric `$0000`-style operands for pointer walks. object_2 likewise gained 12 numeric overrides for the Brambler vine pointer walk.
- **Pruning rule:** an override was removed only when the generated operand text is identical without it. Each prune pass was checked with a before/after diff of every instruction's text in the seven modules, and every pass showed 0 changed lines.

## How the bindings were made

- **Generated segments.** I generated `X=` / `Y=` segment lines for object_1..4, module_e_1 and module_e_3 with a scratch script. For each straight-line segment it scored the candidate structs against the existing hand overrides.
  - A segment is bound only when the struct reproduces the overridden text.
  - A segment is rejected if binding it would change any operand that has no override.
  - A segment containing a direct-page indexed operand (dx/dy) is never bound; see the limits below.
- **Line counts.** This added 117 lines (object_1), 205 (object_2), 307 (object_3), 151 (object_4), 183 (module_e_1) and 88 (module_e_3). Each is under a `# ctx-b:` header.
- **module_e_2.** These are about 90 hand-written lines. Each register load is traced:
  - effect records: `X=FxSpellEffect`, `X=FxEffectSlot`;
  - bursts: `X=FxTargetBurst`, `X=FxBurstHalf`, `X=FxPosition`;
  - palette layers: `X/Y=FxPaletteLayer`, `X=FxPalette`;
  - register writes: `X=FxRegShadows`, `X=FxRegWrite`;
  - DMA: `X=FxDma`;
  - OAM: `X=OamEntry`;
  - a few `X=Actor` / `X=SetupObject` ranges.
- **module_e_3.** It also has FxPaletteLayer and FxRegWrite bindings.
- **Burst particles.** object_2 binds `Y=BurstParticle` at C2:3B59-3B7C and C2:3BEF-3BFF, where Y = $2000 + 8n and DB = $7F.

## SetupObject / Actor overlap

I did not duplicate fields. The generator has no struct inclusion, and the shared structs are append-only, so copying the Actor fields into SetupObject would add a second name for the same bytes in a struct other modules read.

Instead, each segment binds the struct that most of its operands use. Actor fields read through a set-up record keep their hand `Actor::` overrides, and these make up most of the overrides left in object_1..4 (about 400).

A cleaner fix needs a tool change, either struct inclusion or a fallback struct per context. That is proposed below, not done.

## Structs declared (module_e_2/structs.txt, object_2/structs.txt)

**module_e_2:**
- `FxPaletteLayer` ($28): palettes, stepKinds, paletteTimer, paletteInterval, paletteFrame, colourSelect, frameColours, colourTimer, colourInterval, pulseStep, colourMath, rotateTimer.
- `FxPalette` ($20): colour0, colours.
- `FxRegWrite` (4): register / nextFree (overlapping at $00), next, value.
- `FxRegShadows` ($60): inidisp, cgwsel, cgadsub, coldata.
- `FxTargetBurst` ($3A): sprites, posY, posX, frame, sprites2, posY2, posX2, frame2, originY, originX, phase, burstsLeft.
- `FxBurstHalf` ($1A): sprites, posY, posX, frame.
- `OamEntry` (4): posX, posY, tile, attr.

**object_2:**
- `BurstParticle` (8): posX, posY, xSpeed, ySpeed (entries of burstParticles at 7F:2000).

No fields were added to `Actor` or `SetupObject`.

## RAM symbols added

**module_e_2:**
- `irqVector` 7E:0104 (4): the IRQ JML trampoline. The native IRQ vector points at it.
- `fxDmaSpareBlock` 7E:8218.

**object_1, unscoped scratch blocks:**
- `setupTemp` 7E:021A ($0E)
- `setupWorkArea` 7E:023C ($3A)
- `setupScratch` 7E:0295 ($1C)

**object_1, scope setupObj:**
- `setupCallVectorBank` 7E:020E: the bank byte after setupCallVector, set to $C2 by ScriptedObj_Update.
- `setupPalettePtr` 7E:020F: the pointer used through `STA ($020F)` in SetupObj_CyclePaletteRows.
- `setupNoNudge` 7E:02C3: bit 0 set means a blocked step is undone without nudging round the corner.

**object_1, scope setupHitBox (C2:052E-08BC):**
- hitCharacter
- hurtBoxX/Y/HalfWidth/HalfHeight
- guardBoxX/Y/HalfWidth/HalfHeight
- weaponBoxX/Y/HalfWidth/HalfHeight
- boxScratch
- hurtBoxZ, weaponBoxZ

**object_1, scope setupBodyBox (C2:125B-133F, C2:1723-17E4):**
- bodyBoxX, bodyBoxHalfWidth, blockBits, bodyBoxY, bodyBoxHalfHeight, boxDistance
- charBoxX, charBoxHalfWidth, charSpeed, charBoxY, charBoxHalfHeight
- bodyContactActor

**object_2:**
- `setupPieceLists` 7E:F800 ($480): the 9 piece lists of $80 bytes. setupCurPieces points into it.
- The six maths names (mathOperandA/B, mathResult, mathRemainder, mathQuadrant, mathSector) moved from scope setupObj to a new scope **setupMath**. Their names are unchanged.
- The setupMath scope is applied by context lines to the Math_* routines and to routines that call them directly and use DP $46-$6D: 64 routines across object_1..4.
- This separates the maths and hit-box meanings of the same addresses, which the review-c note flagged.

**object_3:**
- `bossTemp` 7E:0200 ($0C): scratch of the Jabberwocky, JabberHead and Hexas handlers. It is unscoped because some of these routines sit in the setupMath scope. Its only other known reference, C1:3F60/3F67, is overridden.

## Tool limits hit

1. **One scope per range, globally unique names.**
   - A routine in scope setupMath loses every setupObj-scoped name, and the same symbol cannot be declared in both scopes.
   - Example: bossTemp first declared `scope=setupObj`. `JabberHead_PickSwayTarget` is also in `scope=setupMath`, so it still printed `sta z:<ram_7E0200`.
   - Workaround: declare the symbol unscoped when no other module touches the address.
2. **dx/dy operands are struct-bound under an X/Y context.**
   - Example: with `X=PaletteTask` over C2:2834, `sta $95,x` printed as `PaletteTask::state+1` although it is a direct-page variable.
   - Workaround: segments containing dx/dy were left unbound.
3. **No nested array-of-struct expressions.**
   - Example: under X=FxSpellEffect, `lda $001A,x` (slot 3's arg) prints `FxSpellEffect::slots+26`.
   - Workaround: hand overrides of the form `FxSpellEffect::slots+3*.sizeof(FxEffectSlot)+FxEffectSlot::arg`.
4. **Equal-offset overlapping fields: the first one listed always wins.**
   - Example: `FxRegWrite::register` / `nextFree` both sit at $00, so the 16-bit free-list accesses need `FxRegWrite::nextFree` overrides.
5. **Field names `x` / `y` are silently ignored.**
   - Example: `$00 2 x` in BurstParticle left `lda $0000,y` as `ram_7F0000`, with no lint warning. Renamed to posX/posY. Lint could reject register names as field names.
6. **Pointer walks** (Y = an absolute pointer from a record word) have no symbol.
   - Examples: Brambler `lda $0000,y`, the effect DMA lists, and the OAM high table.
   - Workaround: numeric overrides (`C2:4CA8 $0000`) so they no longer show a wrong bank-0 name.

## What remains and why

**module_e_2 (6 uses):**
- `ram_7E014E,y` at C1:2607 / C1:268A: Actor $014E is only ever cleared, so its meaning is unknown.
- `ram_7E0099` at C1:3A13 (long read): one reference, unclear.
- `ram_7E8422` at C1:3DB5: written once, never read.
- `ram_7E0009/000A,x` at C1:3E59/3E5D: FxSpriteGroup bytes $09/$0A, written at init and never read.

None of these has enough evidence for a name.

**object_1 (7 uses):**
- `ram_7E0281` / `ram_7E0283`, in SetupObj_Draw and DrawSelfDrawn: written (oamHighBit copy, $0080) but never read anywhere.
- `ram_7E0018` / `ram_7E001A`, abs, in SetupObj_Allocate: bank-0 words in engine territory, left to the owner of that RAM.
- `ram_7E0000,x` at C2:0E25: a pointer walk; a numeric override would be the fix.

**object_2 (4 uses):**
- `ram_7E007A/007B,x` in Tropicallo_CirclePiecesThenCast and Tropicallo_Idle: SetupObject bytes $7A/$7B. BossObject names $7A `currentAction`, but Tropicallo uses them to save a piece position, so binding BossObject would print a wrong name.

**Overrides still in place:**
- `Actor::` fields on set-up records (above).
- Nested slot expressions and numeric pointer-walk operands.
- module_e_1's AI-opcode operands (about 230). These were not reworked; the reviewer's note that the `v*` opcodes print `Actor::typeId` for the base of the stats block at $180 still stands. That needs either a stats-block struct bound through the AI VM's own operand path, or a change to how those opcode operands are generated.
- object_4's remaining 248, mostly Actor fields through set-up records and constants.

## Proposed renames and tool changes (not done)

**Renames:**
- `BossObject::currentAction` → nothing yet. Tropicallo's reuse of $7A/$7B should be confirmed first.
- `setupWorkArea` could be split further once each user is understood.

**Tool changes:**
- Struct inclusion, or a fallback struct per context, for the SetupObject/Actor overlap.
- Do not struct-bind dx/dy operands, or only under an explicit flag.
- Lint: reject `x` / `y` / `a` as field names.
- Allow a symbol to be visible in more than one scope.
