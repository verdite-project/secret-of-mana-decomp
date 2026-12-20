# Names proposed by name-i for routines outside engine_4 / engine_5

| Address | Proposed name | Evidence |
|---|---|---|
| `C0:F4CB` | `Actor_UpdateAnimation` | per-actor update; calls `Actor_UpdateCombatIfActive` (`C0:F509`) and the animation command interpreter `C0:F90B` |
| `C0:E9F4` | `Actor_ReloadWeaponTiles` | reloads 64 weapon/effect tiles from bank `$D4` and the base colour set; called for refresh flag bit 2 |
| `C0:EA19` | (same family as `C0:E9F4`) | second tile reload path |
| `C0:E88A` | `Spell_DrawMissileSprites` | draws missiles via `Spell_GetMissileSprite` / `Spell_GetTripleSprite` and `C0:E640` |
| `C0:EE8C` | — | calls `Actor_SteerAroundObstacle` after 6 blocked frames (`$2D`) |
| `C0:D74F` | — | calls `Map_TestActorStep` |
| `C2:0009`, `C2:0015` | — | object_1 stubs used in the `$5C` bit 7 mode (contacts, streaming) |

Entry points other modules asked about: `C1:8000` = event trigger (A = id; orb ids,
`$05xx`); `C1:8009 -> C1:C583` = expand packed tiles with a colour set; `C1:80BA` =
`Actor_RunCombatUpdate` (handles `Combat_UpdateActor` codes 0-4); `AI_ACTION_CAST` ends in
`Spell_StartCasting` (`C1:88C7`).

## Actor fields seen but left unnamed (evidence too thin)

`$0A` sidestep timer; `$11` action/animation id (code 2 stores id | `$80`); `$1C` action mode
(`$40` = reaction, bit 7 = attacking); `$2D` blocked-frame counter; `$29/$3A/$3B` push flags;
`$4E`, `$50-$58` contact bits / distances per character; `$C0/$C2`, `$C8/$CA` weapon and
hurt box pointers; `$68` weapon kind for tile cutting; `$100` palette cycle (bit 7 restore,
bit 3 cycling); `$104` bit 7 reload colour set; `$110-$13F` missile records (union);
`$121-$135` state saved during the on-target effect. `$5C` (direct page) bit 7: an
alternate mode in which objects use byte `$01` = 1/2 and the alternate stream table.
`$52` (direct page) blocks the combat update.

## For engine_6

`Actor_LoadPaletteById` appears to take the palette id in `z:$0C`, not in A: `C1:C9F1` and
`C1:CA28` set `$0C` before reaching it.

## For the tools owner

- `Party_TestObjectContact` (`C1:CE62`): after `jsr C1:D12C` at `C1:CF5E` and `C1:CFCD`,
  and after `jsr C1:D107` at `C1:CFC0`, the bytes are emitted as data
  (`.byte $D0,$02,$80,$6D` at `CF61`, `.byte $D0,$20,$F0,$0B` at `CFC3`, an incbin at
  `CFD0-CFE4`). They are code (bne/bra/beq); `D107`/`D12C` pop the return address only on
  one path (`phx/pla/pla`), so the tracer treats them as not returning.
- `C1:CB12` is shown as unreached although `C1:8003` (jsl callers) is `jmp $CB12` in the
  mirror bank.
- An `X=` context does not bind `a:$E391`-style absolute operands of fixed actors other
  than slot 0 (`actors+$200+Actor::status+1`); not overridden here.
