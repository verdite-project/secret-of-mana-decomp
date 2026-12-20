# verify-a: header check of bosses, object, ai

Agent verify-a checked every routine header in three modules against the code, routine by routine. It
also checked the inline comments in those listings. The full log is `build/verify-a/progress.tsv`, one
row per routine, with columns:

- address;
- routine;
- verdict: R = right, E = had a false statement, I = missing a needed In/Out, W = wording only;
- note: what was wrong, and the instruction that decides it.

The only files edited were `db/modules/{bosses,object,ai}/comments.txt`.

## Result

The final build with `--strict-assets` printed MATCH. `tools/lint.py` reports 0 errors and 0 warnings.

| module | routines in module | checked | E (false statement) | I (missing In/Out) | W (wording only) | R |
|---|---|---|---|---|---|---|
| bosses | 486 | 486 | 10 | 0 | 15 | 461 |
| object | 402 | 402 | 9 | 0 | 16 | 377 |
| ai | 323 | 323 | 5 | 0 | 8 | 310 |
| **total** | 1,211 | 1,211 | 24 (2.0 %) | 0 | 39 | 1,148 |

The checked lists were compared with `tools/show.py --list <module>`. Nothing is missing and there are no
duplicates.

Most W edits replace a raw number with the name the listing now shows:

- struct fields: `framePieces+2`, `Actor::layerFlags`, `attackRecoveryTimer`, `statBlock`, `forcedAnimId`;
- constants: `COMBAT_FLAG_WALL`, `REACTION_RELEASED`;
- data labels: `Dragon_IdleListNN`.

Two other kinds of W edit:

- **Palette task argument.** The A of `SetupObj_SpawnPaletteTask` was called "mode $xx" in four headers. It
  is the step count: it becomes `PaletteTask::stepsLeft`, which `PaletteFade_StepRow` decrements. These
  now read "$xx steps".
- **A callee name that does not exist.** `WallFaceCaster_CureWall` named "Spell_BeginCastFar".

## The fifteen worst corrections

1. **SetupObj_SpawnProjectile (C2:33BE).** The Out said X = the new projectile and carry clear on success.
   In fact carry is set either way: SetupObj_Allocate sets it on failure, and Setup_CopyPaletteRow's last
   `cpy #$20` sets it on success. On exit X = paletteId * 2, not the projectile.
2. **SetupObj_FindNearestCharacter / SetupObj_FindFarthestCharacter (C2:3224, C2:325A).** The headers said
   X = setupCurObject on exit. When slot 2 is skipped, the last `tax` leaves X = 7E:E400. Ties go to the
   later slot.
3. **Ai_TakeBranch (C1:0245).** The header said "1xxxxxxx = +0..127". The code sends 11xxxxxx backward
   (`bit #$40`, -64..-1), so 10xxxxxx is +0..63.
4. **Setup_DrawObject (C2:023A).** The header said "In: A = object index". The callee indexes by X
   (`txa` at 0F91), and A is unused.
5. **GreatViper_ReleaseTarget (C2:7A29).** The header said "unless self is dead (status bit 7)". The test is
   an 8-bit `lda Actor::status,x / bmi`, which reads the low byte's bit 7: STATUS_CONFUSED, not STATUS_DEAD.
6. **GreatViperSegment_FaceLeader / GreatViperTail_FaceLeader (C2:78AA, C2:78DC).** The headers said "the
   direction 0-3 to the leader (Math_Direction4)". The code reads `mathQuadrant`, which is not Math_Direction4's
   result A. The point passed as "from" is the leader and the operand points are self, so the value is the
   quadrant of self as seen from the leader.
7. **JabberHead_TakeCommand (C2:5E9D).** The Out said Y = head. When a command is taken, Y = setupCurPieces
   + $15, left by JabberHead_CloseMouth's `tay`, and X = 2 * command.
8. **Ai_OpJchargeLevel (C1:2226).** The header said "aiChargeLevel indexed by the actor's slot". The index
   is (Y & $0600) >> 9, so slots 4 and 5 read entries 0 and 1.
9. **Ai_ReverseActionDirection (C1:24D7).** The header treated action $40 as a turn. Only $C1 is a move;
   $40 plays an animation and its animation byte is flipped too. Each direction pair is flipped only when
   it is non-zero.
10. **SetupObj_MeasureCharacterOffsets (C2:0E9B).** The header said all three flag bytes are cleared. Only
    +2 and +5 are cleared with `stz`. Character 2's byte (+8) keeps stale bits.
11. **ColorRotateTask_Rotate (C2:4173).** The header said "every 2nd frame". After the `stz`, the
    `cmp #1 / bne` passes on every handler call, because SetupObj_CallHandler increments stateTimer first.
12. **Ai_SetCounter0 / Ai_SetCounter2 (C1:0197, C1:01C7).** The headers said "A is preserved". `and #$0F`
    runs before the `pha`/`pla`, so A out = A & 15.
13. **SetupObj_EmitPieces (C2:1FB5).** The header gave screenY - z/2. `eor #$FFFF` without `inc` gives
    screenY - z/2 - 1.
14. **Math_Direction8 (C2:2E50).** The header said "beyond 2:1" counts as straight. The SplitQuadrant3
    halving makes exactly 2:1 straight as well.
15. **GreatViperSegment_StartBurst (C2:7886).** The header said "five frames later state 7". Both Follow
    states enter at state 6 (`lda #6 / sta state`), so state 7 follows after one frame.

Other E corrections:

- **SpringBeak_TestLanded (C2:69F7).** The header said "at or below $81". With `cmp #$81 / bcs`, $81 is
  still in the air.
- **ManaBeast_FlyAcross (C2:91A4).** The header said "x < $28". It is x <= $28.
- **SetupObj_DoNothing (C2:0B4F).** The header said it is an entry in state tables. It has three JSR callers
  and no table reference.
- **SetupBurst_Step (C2:3B2A).** The header said a particle that would leave keeps its position. posX is
  stored before the y test.
- **Brambler_FindTarget (C2:4BEC).** It has the same X slip as item 2.
- **LimeSlime_DeathBurstUnused (C2:8829).** The header called it "a copy of ManaBeast_DeathBurst". It ends
  at $30 rather than $34, and does only state + 1: no scale reset and no palette fades.

## Names I think are wrong

None proven.

## Routines left open

None.

## Quirks in the original code (not header errors; noted, not changed)

- **Using X right after SetupObj_FindNearestCharacter.** The routine can leave X = 7E:E400, and these
  callers store `sta BossObject::targetSlot,x` straight away:
  - Kilroy, Kettle Kin and Gigas ChooseIdleList;
  - Dragon_ChooseIdleSnow, Dragon_ChooseIdleRed and Dragon_ChooseIdleBlue (C2:8B42, C2:8B88, C2:8BD0).

  The store then hits the actor at 7E:E400 when slot 2 was skipped.
- **JabberHead_Wither.** It does `stz command,x` after JabberHead_TakeCommand, with X = 2 * command.
- **GreatViper_ReleaseTarget.** It reads STATUS_CONFUSED where STATUS_DEAD was probably meant (item 5).

## What I did not check

- **Set-up type numbers.** Headers name set-up types: $58 / $61 in WallFace_Update, $6A / $7C in
  LimeSlime_Update, $7F in the Mana Beast routines. These were not checked against the set-up scripts. The
  same goes for "record 11" in Dragon_Init and Dragon_OnDeath.
- **Spell names.** Names taken from assets/tables/spells.tsv (Revivifier, Cure Water, Wall and others) were
  not re-checked against the table.
- **SetupObj_SetSpellTargets.** The ManaBeast_Cast* headers describe its spell-word encoding ("high byte 2 =
  set-up objects, bit 0 clear = self"). That encoding was not re-derived.
- **Callee headers outside my modules.** I checked them only where a statement in my headers depended on
  them: Math_Direction4/8, SetupObj_SpawnPaletteTask / PaletteTask, SetupRng_Range,
  SetupObj_FindNearestCharacter.
- **Data tables.** Their contents (list, animation and offset tables) were not checked. Only how the code
  indexes them was checked.

## Note on the working tree

Some of these edits are already committed in shared history. My earlier edits to object/comments.txt,
ai/comments.txt and bosses/comments.txt (up to about C2:5329) were included in commit c5cdb28. That commit
was made by another agent from the shared working tree.

The rest of the bosses edits, from C2:5E9D on, are uncommitted in `db/modules/bosses/comments.txt`.
