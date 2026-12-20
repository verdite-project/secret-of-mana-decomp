# loc-b: local labels in object_1..4 and module_e_1..3

Scope: `db/modules/<module>/labels.txt` and `comments.txt` of object_1, object_2, object_3,
object_4, module_e_1, module_e_2 and module_e_3. No tool, generated file, `src/` or other hand-written
file was edited.

Checks:
- `python tools/build.py --build-dir build/loc-b` prints MATCH (SHA-1 8133041a…). It was run after
  each module.
- `python tools/lint.py` ends `lint: 0 error(s), 0 warning(s)`.
- In the generated source in build/loc-b/src/object/ and src/module_e/, `@loc_` now occurs 0 times.

## Method

Each routine that held an `@loc_` target was read in full. Each name comes from what happens at
the target or why control gets there, using the field and constant names the routine already has:
`@notFound` and `@invalidTarget` in the AI target handlers, `@testOverflowLeft` in the signed
screen tests, `@frameSkipFree` in the Fx register-write lists, `@yIsMax` in the drift damping. A
small script listed the targets for each routine and wrote the lines. A checker refused a name that
was used twice in one scope (the scope runs from one global label, entries included, to the next),
or that was a numbered generic name. All new locals sit in one block at the end of each labels.txt,
between the markers `# --- local labels: branch targets inside routines (loc-b)` and
`# --- end of local labels (loc-b)`.

No numbered generic names were used. Two families repeat by design: `@loop1`/`@loop2`, which
already existed, and the paired `persist…`/`frame…` names for the two register-write lists.

## Per module

| module     | automatic locals before | after | named | left automatic |
|------------|------------------------:|------:|------:|---------------:|
| object_1   | 298 | 0 | 298 | 0 |
| object_2   | 248 | 0 | 248 | 0 |
| object_3   | 248 | 0 | 248 | 0 |
| object_4   | 201 | 0 | 201 | 0 |
| module_e_1 | 117 | 0 | 117 | 0 |
| module_e_2 | 169 | 0 | 169 | 0 |
| module_e_3 |  87 | 0 |  87 | 0 |
| total      | 1,368 | 0 | 1,368 | 0 |

Every automatic local got a name, so none are left automatic.

## Entries promoted

Two locals were really targets reached from across a global label, so they became `entry` labels:
- **C2:49AE `Tropicallo_TestHitDone`** (object_2): the RTS that Tropicallo_TestHit branches to
  across the entry Tropicallo_StartKnockback. It follows the `<Routine>Done` precedent.
- **C2:27DC `SetupObj_PaletteTaskRunAltState`** (object_1): the dispatch reached after the state
  table SetupObj_PaletteTaskStatesAlt. The table sits between this code and its routine, so the
  label has to be global.

## Automatic global labels

Three automatic routine labels were named:
- **C2:4535 sub_C24535 → `Tropicallo_SpawnBlink`** (object_2). It allocates the child
  TropicalloBlink_Update. I rewrote its header to say this, and that no reference to it was found.
- **C1:3113 sub_C13113 → `Fx_PickSetupObjPalettes`** (module_e_2). It handles a target of set-up
  object type `$57-$7F` (the range from docs/modules/object_1.md), keeping the slots named by the
  object's `paletteRows`.
- **C1:31E4 sub_C131E4 → `Fx_PickActorPalettes`** (module_e_2). It handles any other target: frees
  slots by mask with Fx_FreePalettesByMask and keeps one slot per target.

For both module_e_2 routines the "not fully traced" header comments were rewritten, and the
Fx_CapturePalettes header now names them.

These stay automatic, each for the reason given (nothing calls them, or there is nothing to name):
- **object_1:**
  - sub_C2051C: a byte writer whose purpose is unknown (as review-c also left it).
  - sub_C20A3F, sub_C20A43: unreferenced `lda #$FFFF` stubs.
  - sub_C22389: an unreferenced RTS.
- **object_2:**
  - sub_C236B8: a wrapper around the unknown sub_C2051C.
  - sub_C23E26, sub_C24411: stray unreferenced RTS.
- **object_3:**
  - sub_C252EF, sub_C263AA, sub_C265DB, sub_C267AC, sub_C26BAC, sub_C27271: lone unreferenced RTS.
  - sub_C265D9: an unreferenced CLC/RTS.
  - sub_C260AD: an unreferenced list lookup at DC:E292; no table points at it.
- **object_4:**
  - sub_C29FF8: an unreferenced 6-byte tail (`sta struckMask,y` / `rep` / `rts`).
- **module_e_1:**
  - sub_C10085 … sub_C100F0 (8): stale unreferenced copies of the flow helpers, in C1:003C-00FF.
  - sub_C11945, sub_C11970, sub_C1199B, sub_C119C6: shaped like handlers, but no opcode table entry
    uses them.
  - sub_C12123, sub_C12139, sub_C1214C: lone RTS.
- **module_e_2:**
  - sub_C12728 … sub_C127B4 (8): unreferenced stale copies of the Ai_Random / highest-bit / commit
    code.
  - sub_C1286C: an unreferenced fragment.
  - sub_C13312, sub_C1331F: unreferenced JSL wrappers.
  - sub_C1479D: an unreferenced copy loop that works in its caller's frame.
- **module_e_3:** none.

## Header comments corrected

- **object_4, Dragon_TestTurn (C2:8BF7):** the header said side = 1 when the target is right of the
  dragon. The code computes `mapX - target.xPos >= 0 → 1`, which means the target is left of the
  dragon (or at the same x). The header now says that.
- **object_2, C2:4535:** rewritten for the new name (above).
- **module_e_2, C1:3113, C1:31E4 and C1:3297:** rewritten (above).

## Routine names that look wrong

None found. While reading I noticed two no-op branches from the original code; they are not bugs
in the disassembly:
- VampireShot_Home at C2:6DE1: a `bcs` to the next instruction.
- GreatViperTail_PassSignal at C2:7A24: a `bne` to the next instruction.

## Not done

- **Names that could be sharper:** a few arm names are positional because the arms are positional
  in the code. These are `@kind0`…`@kind6` (the spell-kind arms of Fx_BeginSpellEffect) and
  `@facing0`…`@facing2` (Fx_FacingToHeading). Someone who knows the kind ids could rename them.
- **Changes in the tree that are not mine:** git shows `operands.auto.txt` changes in module_e_2
  and module_e_3 (`data_DCF8xx` → `Fx_EffectData+n`). They come from data labels renamed in
  another pass, and the tools regenerated the files. No `.auto.txt` file was edited by hand.
- **Commits:** nothing was committed or pushed.
