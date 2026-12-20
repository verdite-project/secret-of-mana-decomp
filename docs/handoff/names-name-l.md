# Names proposed by name-l for routines outside module_e_3 / boot

Proposals only; the owner applies them when the code agrees.

## module_e_2 (name-d): `Fx_SpellKindHandlers` thunks into module_e_3

Each thunk is a `JML` to the named routine in bank `$D3`/`$DC`; the step/end handler
addresses are the immediates the start routines store into the effect record.

| Address | Proposed name | Target |
|---|---|---|
| `C1:2800` | `Fx_StartDarkForceThunk` | `D3:EA00 Fx_StartDarkForceFar` |
| `C1:2805` / `280A` | `Fx_StepDarkForceThunk` / `Fx_FreeDarkForceThunk` | `D3:ED09` / `D3:EBFF` |
| `C1:2BE8` | `Fx_StartFireballThunk` | `D3:EE5C` |
| `C1:2BED` / `2BF2` | `Fx_StepFireballThunk` / `Fx_FreeFireballThunk` | `D3:F159` / `D3:EE14` |
| `C1:2BF7` | `Fx_StartEvilGateThunk` | `DC:F927` |
| `C1:2BFC` / `2C01` | `Fx_FreeEvilGateThunk` / `Fx_StepEvilGateThunk` | `DC:FA04` / `DC:FA6A` |
| `C1:2EDD` | `Fx_StartFireBouquetThunk` | `D3:F228` |
| `C1:2EE2` / `2EE7` | `Fx_FreeFireBouquetThunk` / `Fx_StepFireBouquetThunk` | `D3:F306` / `D3:F4AF` |
| `C1:4801` | `Fx_StartLucentBeamThunk` | `D3:F831` |
| `C1:4806` / `480B` | `Fx_FreeLucentBeamThunk` / `Fx_StepLucentBeamThunk` | `D3:F97F` / `D3:FD0D` |
| `C1:4810` | `Fx_StartStreaksThunk` | `D3:FD3F` |
| `C1:4815` / `481A` | `Fx_FreeStreaksThunk` / `Fx_StepStreaksThunk` | `D3:FE39` / `D3:FFB9` |

`FxSpellEffect::flipBits` is used as a heading angle by the module_e_3 effects; the field
name may want widening.

## Trace seeds (coordinator / tools owner)

`build/name-l/trace_e3_proposed.txt` holds 12 tier-1 seeds for the module_e_3 step and end
handlers (reached only through the immediates above). Applying them promotes code in
module_e_2 too (`trace.py --check` shows module_e_2 changing), so they were not applied
from module_e_3's `trace.txt`.

## Tools owner

- An operand override naming a label in another source file does not export that label,
  so the link fails ("Unresolved external"); the handler immediates in module_e_3
  (`#$2805` and the rest, `#$3711`, `#$345A`) therefore stay numeric.
- `tools/show.py` raises `ValueError: offset 2056D3 outside the image` for the last
  routine of the boot image (`Vram_GetOwner`, `7E:D6B3-D6D3`): the end address is one past
  the image and `canon()` rejects it.
- Long operands into the boot data segment (`7E:5000-6BE5`) get engine_4's
  `effectTileBuffer+N` because that symbol covers `7E:2000-7FFF`; boot forces them raw
  through `operands.txt` (37 lines). A per-module symbol scope for the RAM image would let
  them be named.
