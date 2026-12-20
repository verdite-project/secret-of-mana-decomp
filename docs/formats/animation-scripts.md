# Actor animation scripts (bank `$D1`)

Read by `Actor_UpdateAnimation` (`C0:F4CB`) once per frame for each actor, with the command
interpreter `AnimScript_Run` (`C0:F90B`) and the handlers `AnimScript_Cmd1Byte` /
`Cmd2Byte` / `Cmd3Byte` / `Cmd4Byte` in engine_6 (`C1:D5C0`, `C1:D6DC`, `C1:D52A`,
`C1:D48D`). `AnimScript_SkipCommand` (`C2:A69C`) walks over commands with the same lengths.
Own analysis from the code (name-j); field names are those of `struct Actor`.

## Finding the script

1. When the word `facing`/`animId` (`+$10/+$11`) differs from `animKey` (`+$30`), the script
   is looked up again; `animKey = $FF` forces that (`AnimScript_Restart`). Otherwise, while
   `animDelay` (`+$12`) is non-zero it is decremented and nothing else happens; else reading
   continues at `animScriptPos` (`+$16`).
2. Direction `dir = facing & $0F`: 0 up, 1 down, 2 side (facing bit 7 = side facing left,
   frames are mirrored).
3. Table: with no action (`actionKind` `+$1C` = 0) the actor's type table, the word at type
   record `+5` (`+$75` in the actor, bank `$D1`). During an action, `attackAnimTable` (`+$65`,
   set from the attack record by `Actor_LoadAttackRecord`), or the type table again when
   `animId` bit 7 is set (index `animId & $7F`).
4. Entry `(anim * 3 + dir) * 2` of the table is the script start (bank `$D1`); it goes to
   `animScriptStart` (`+$18`) and reading starts there.

## Script bytes

A byte `< $80` starts a **frame entry** (2 bytes); a byte `>= $80` is a **command**.

### Frame entry: `b0 b1`

| Bits of `b0` | Meaning |
|---|---|
| 0-2 | delay: values 0-3 are the frames to wait (`animDelay`); values 4-7 set `shadowSize` = value & 3 and delay 0 |
| 5 | horizontal flip (toggled again when facing left) |
| 4-6 via `frameFlags` | `frameFlags = b0 << 1`: bit 6 h-flip, bit 7 v-flip, bits 4-5 placement mode used by `Object_DrawSprite` |

`b1` is the frame number: an index into the actor's frame list (`animListPtr`, `+$2A`),
replaced by `animStep` (`+$40`) while `animStepActive` (`+$41`) is set (event op
`Event_OpSetAnimStep`). The frame list word: high byte * 2 = offset in the frame pointer
table (type record `+2`, bank `frameBank`: `$D2` for types `>= $80`, else `$D3`), low byte
bits 6-7 = `frameFlip`. The frame record goes to `Sprite_ParseFrame` (`C0:F645`). After a
frame entry the script stops for this frame; `frameChanged` (`+$0C`) is counted up.

### Commands

Length is fixed by the command byte: `$80-$AF` 1 byte, `$B0-$EF` 2, `$F0-$F7` 3,
`$F8-$FE` 4 (`$FB-$FE` are 1 byte in `AnimScript_Run`; see below), `$FF` 1.

| Cmd | Len | Effect |
|---|---|---|
| `$FF` | 1 | End. If a sub-script is running (`animCallActive` `+$5D`) return to `animReturnPos`. With no action: restart lookup (loops the animation, AI may run: `Actor_RunAiIfIdle`). With an action: attack actions clear `attackLevel` and set `attackRecoveryTimer = 50 + (100 - agility) / 2` unless a weapon trail runs; action `$30` during an event restarts from `animScriptStart`; otherwise the action ends (`actionKind`, `animId`, `animStepActive`, `scriptedActionPending`, speeds cleared) |
| `$FE` | 1 | Hold here while `status & $7B` (stays on this byte) |
| `$FD` | 1 | Effect hook: `effectState` 0 continue; `$20` start the spell effect (`Spell_StartEffect`) and stop; other values hold |
| `$FC` | 1 | Hold while `effectState` bit 6 or `status & 3` |
| `$FB` | 1 | Start the weapon trail (`WeaponTrail_Start`), continue |
| `$80` | 1 | Palette effect flag (set-up objects) or restore the type colours |
| `$81` | 1 | Colours from the attack record |
| `$82`, `$83` | 1 | Reload `baseColorSet` |
| `$84`, `$85` | 1 | Shake: `displayFlags` bits 0-1, `shakeTimer = 16` |
| `$86` / `$87` | 1 | `displayFlags` bit 6 / bit 5 |
| `$88` | 1 | Clear the high nibble of `displayFlags` |
| `$89` | 1 | Remove the actor (`slotState = 0`, `+$43 = 0`) |
| `$8A` / `$8B` / `$8C` | 1 | `+$49` = 0 / `$E0` / `$60` |
| `$8D` | 1 | Palette cycle with `baseColorSet` |
| `$8E` | 1 | nothing |
| `$8F-$AA` | 1 | Speeds from `animSpeedTable` (`7E:C700 + (cmd - $8F) * 4`: x, y, z; x mirrored by facing; `$80` = keep) |
| `$AB-$AF` | 1 | Frame skip `+$36 / +$37 = cmd - $AB` |
| `$B0` | 2 | Palette cycle set (`colorCycle` in object mode, else a colour set) |
| `$B1` | 2 | `baseColorSet = op` |
| `$B2`, `$B3` | 2 | Load colour set `op` |
| `$B4` | 2 | `colorCycle` range (two nibbles) |
| `$B5` | 2 | Screen effect: `effectCounter = op`, `$1058 = brightness`, `screenEffects \|= 4` |
| `$B6` / `$B7` | 2 | Fade out / in: `fadeTarget` 0 / `$0F`, `fadeDelay = fadeDelayReload = op`, `screenEffects \|= 1` |
| `$B9` | 2 | `colorCycle2` delay = `op << 4` |
| `$BA` | 2 | `colorCycle2` range |
| `$BC` | 2 | `+$49 = op` |
| `$C0-$C7` | 2 | Start `colorCycle2` from colour set `op` (D1:F600 records), flags from the low bits |
| `$C8-$CF` | 2 | Start `colorCycle` |
| `$D0` | 2 | x / y speed from the two nibbles (x mirrored) |
| `$D1` / `$D2` / `$D3` | 2 | `ySpeed` / `xSpeed` (mirrored) / `zSpeed = op` (sign + magnitude) |
| `$D4` | 2 | Make the actor at `+$5E` copy this position and start action `op` (`actionKind = $40`) if its `effectState` is 0 or `$40` |
| `$B8`, `$BB`, `$BD-$BF`, `$D5-$EF` | 2 | nothing |
| `$F0` | 3 | x / y / z speeds from nibbles of the two operands |
| `$F1` | 3 | Call sub-script at the word operand (`animCallActive = 1`, `animReturnPos` = next byte) |
| `$F2-$F7` | 3 | Colour math: TS = `tsShadow & $F8`, CGADSUB = `(op2 & $80) \| cgadsubShadow`, COLDATA = `op1`, `colourMathTimer = (op2 & $7F) + 1`, `screenEffects \|= $10` |
| `$F8` | 4 | x, y, z speeds |
| `$F9` | 4 | Sound effect `op1`, volume `op2`, panned by `screenX` |
| `$FA` | 4 | nothing |

Only `$80-$AF` reach `AnimScript_Cmd1Byte` (engine_6's comment gives a wider range).

## Where the data is

- Type records `D0:0000 + 16 * type` (256 types): `+2` frame pointer table, `+5` animation
  table, `+$B` / `+$D` further tables (not traced here).
- Attack records `D0:1000 + 12 * n` give `attackAnimTable`.
- A heuristic scan (`build/name-j/animscan.py`, not committed: it reads the ROM) of the 77
  distinct type tables and every script they reach, following `$F1` calls, finds tables
  in `D1:37CC-3EB6`, `D1:49B6-5510`, `D1:5AE4-5B3E` and 1,154 scripts mostly in
  `D1:5C00-62C9`, `D1:8071-85C6` and `D1:9800-CD28`, with small groups in `D1:D25E-EFF8`.
  Table lengths are guessed (a table ends where the lowest script it points at starts),
  so these ranges are a starting point for a codec, not final; the attack-record tables
  and type record `+$B` / `+$D` are not included.
- Not animation scripts: `D1:0000-07FF` (four tables read by `C1:E40E`), `D1:F5B0-F5FF`
  (VRAM bytes), `D1:F600-` 10-byte colour sets (`Actor_LoadColorSet`, `colorCycle2`).
