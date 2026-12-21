# The game profile

`game.toml` holds what the tools must be told about the game. Everything else under `tools/` that is
not named in it works for any cartridge the address map below covers. The directory of `game.toml` is
the game root: `db/`, `src/`, `assets/`, `build/` and the ROM are there. The tools look for it beside
the `tools/` directory; the environment variable `GAME_PROFILE` (a file, or a directory with a
`game.toml`) names another one, so one copy of the tools can work on several games.

The tools need Python 3.11 or newer (`tomllib`).

| section | key | meaning |
|---|---|---|
| `[rom]` | `name` | short name (letters, digits, `_`): the outputs are `<name>.sfc`, `.map`, `.labels` and `src/<name>.cfg` |
| | `title` | full title (default: the name) |
| | `file` | the ROM image, relative to the game root (default `baserom.sfc`) |
| | `sha1`, `size` | the image must have this size, and a build must give this SHA-1 |
| | `map` | `hirom`, `lorom` or `exhirom` |
| | `canonical` | first canonical bank: `0xC0` (or `0x40`) for `hirom`, `0x80` (or `0x00`) for `lorom` |
| | `header_check` | `false` accepts a header whose map mode is wrong (default `true`) |
| `[names]` | `env` | prefix of the environment variables below (default: the name in capitals) |
| | `data_module` | the module that holds data only (default `data`) |
| `[run]` | `mirrors` | first banks of other views in which code may run (`0x00`, `0x80`), tried in this order |
| `[sram]` | `size`, `bank` | save RAM in bytes, and its first bank when it is not `$30` (`$70` for `lorom`) |
| `[pointers]` | `ffff_is_end` | a `$FFFF` word in a pointer table is an end marker, not a pointer (default `false`) |
| | `bank_without_base` | tables may hold a bank byte without the bits of the first canonical bank, which the code adds (default `false`) |

Environment variables, with the prefix of the profile (`SOM_DB` for `env = "SOM"`): `_DB` another
database, `_ROMREAD` another record of ROM reads, `_COV_MERGED_DIR` another place for merged coverage,
`_MAX_OBJECTS` files per link, and `_ASSETS`, `_MOD`, which the build sets for the codec steps.

## Addresses

`tools/dis/mapping.py` is the only place that turns a CPU address into a file offset or back. The
database writes every ROM address in its canonical bank:

| map | ROM the CPU sees | canonical |
|---|---|---|
| `hirom` | `$40-$7D`, `$C0-$FF` whole banks; `$00-$3F`, `$80-$BF` at `8000-FFFF` | `$C0` + offset / 64 KB |
| `lorom` | `$00-$7D`, `$80-$FF` at `8000-FFFF` | `$80` + offset / 32 KB, addresses `8000-FFFF` |
| `exhirom` | `$C0-$FF` and `$80-$BF:8000` the first 4 MB, `$40-$7D` and `$00-$3F:8000` the rest | `$C0` + n, and `$40` + n from 4 MB on |

* A ROM whose size is not a power of two repeats its last part, as the cartridge does: with 3 MB,
  banks `$F0-$FF` show the third megabyte again.
* Save RAM: `hirom` and `exhirom` `$20-$3F`, `$A0-$BF` at `6000-7FFF`; `lorom` `$70-$7D`, `$F0-$FF` at
  `0000-7FFF`.
* The lower halves of LoROM banks `$40-$6F` and `$C0-$EF` differ between boards and are taken as not ROM.
* Refused, with a message that says why: an image with a 512-byte copier header, a cartridge with a
  coprocessor (DSP, SuperFX, SA-1, S-DD1, SPC7110, ...), a header that names another map than the
  profile, and a size that is not a whole number of 32 KB.

`python -m unittest discover -s tools/tests` (part of `make check`) tests the conversion at the
boundaries of every map with made-up ROMs.
