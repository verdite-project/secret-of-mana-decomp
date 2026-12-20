# LZ compression (`$C1:4C30`)

Own analysis of the decompressor code and of the 22 compressed streams in the ROM.
Codec: `tools/formats/lz/somlz.py`. Command line: `tools/formats/lz/cli.py`.
Result: all 22 blobs (61,234 compressed bytes, 86,011 decompressed) are rebuilt bit-exactly.

## The decompressor

| Address | What |
|---|---|
| `C1:0014` | far entry: `JSR $4C30 / RTL` |
| `C1:4C30` | near entry (used by the reset code at `C1:4D0F`) |
| `C1:4C00` | 6-byte mask table `1F 0F 07 03 01 00`, indexed by type |
| `C1:4C06` | 42-byte copy loop, copied to the stack frame and run there |
| `C1:4CC0` | token fetch, called by the stack code with `JSL` |
| `C1:4CB4` | exit: drops the 49-byte frame and returns |

Call interface (16-bit index registers):

- `A` (16 bit) = destination bank in the high byte, source bank in the low byte
- `X` = source address, `Y` = destination address
- returns with the caller's M/X flags; `D`, `B` preserved

How it runs. The routine opens a 49-byte stack frame, points the direct page at it and
copies the 42-byte loop from `C1:4C06` to `D+8`. It then patches that copy:

- the operands of the two `MVN` instructions get the real banks (`D+$1D/$1E` = destination,
  destination for the back-reference copy; `D+$2C/$2D` = destination, source for literals),
- the stream type is added to the displacement of the `BNE` at `D+$29`, so the branch lands
  on the first, second ... sixth of five `LSR A` instructions: type `t` executes `5-t` shifts.

Control then bounces between the stack copy and `C1:4CC0` (`JSL` from the stack, `RTL` back).
`MVN` does the actual copying, one byte at a time and forwards, so a back-reference may
overlap its own output (distance smaller than length repeats a pattern).

## Stream format

```
+0  type t, 0..5
+1  not read by the game; 00 in all 22 streams
+2  decompressed size, big-endian, 16 bit
+4  tokens
```

Token, first byte `c`:

- `c < $80`: literal run. Copy the next `c+1` bytes (1..128).
- `c >= $80`: back-reference. `v = c & $7F`, `n` = next byte.
  `length = (v >> (5-t)) + 3`, `distance = ((v & ($1F >> t)) << 8 | n) + 1`.
  Copy `length` bytes starting `distance` bytes before the write position.

What the type selects: how the 7 payload bits of `v` are split between length and the high
bits of the distance.

| type | length bits | length | distance bits | distance |
|---|---|---|---|---|
| 0 | 2 | 3..6 | 13 | 1..8192 |
| 1 | 3 | 3..10 | 12 | 1..4096 |
| 2 | 4 | 3..18 | 11 | 1..2048 |
| 3 | 5 | 3..34 | 10 | 1..1024 |
| 4 | 6 | 3..66 | 9 | 1..512 |
| 5 | 7 | 3..130 | 8 | 1..256 |

A type above 5 would index past the mask table and move the branch outside the shifts; no
stream uses one.

End condition: `end = destination + size` (16-bit add). Before decoding each token the
routine compares `Y >= end` and stops when true. It has already fetched the token's first
byte at that point, so it reads one byte past the last token (harmless). A final token may
overshoot `size`; in the ROM none does, every stream ends exactly on `size`.

Limits: size is 16 bit, source and destination must each stay inside one bank (`MVN` wraps
`X`/`Y` at 64 KB). A distance that reaches before the destination start is not checked.

## How the original tool compressed

Recovered by tabulating the choices in all streams (6,663 back-references, 4,581 literal
runs) and fitting rules, then checking that the rules reproduce every byte.

1. **Longest match, nearest wins.** Every back-reference in the ROM is the longest match
   available at its position within the type's window and length limit, and among equal
   lengths always the one with the smallest distance (0 exceptions in 6,663). Overlapping
   matches are used. Minimum length 3. A match may not run past the end of the input.
2. **Two parsers.**
   - *greedy*: take the longest match at the current position whenever it is 3 or longer.
     Used by 4 streams, the ones the boot/title program loads for itself: `C7:7C00`,
     `C7:B480`, `DC:E800`, `DC:F240`. In those streams there are 232 places where waiting
     one byte would have given a longer match and the tool did not wait.
   - *lazy*: if the longest match at position+1 is strictly longer than the one at the
     current position, emit the current byte as a literal and decide again at the next
     position (so deferral can chain). Used by the other 18 streams (315 deferrals).
   Neither parser predicts the other's output, and the choice does not follow from size
   (lazy would make `C7:7C00` 27 bytes smaller). It is recorded per blob in
   `tools/formats/lz/blobs.txt`.
3. **Literal runs** are never split before 128 bytes; a run of more than 128 literals
   becomes full 128-byte tokens followed by the rest.
4. **Type choice**: the tool encodes with every type and keeps the smallest result. On a
   tie the lowest type wins (`DB:8E86`: types 1 and 2 both give 3,299 bytes, the ROM has
   type 1). The stored type is the size-optimal one for all 22 streams.
5. **End of stream**: nothing special. No terminator, no padding inside the stream.

`somlz.compress(data, lazy, t=None)` implements this. With `t=None` it picks the type as
in rule 4.

## Blobs

All found by following the code: the reset routine, four calls in the boot/title program,
one call in `CC:0928` (dead duplicate at `C9:FDA8`), and two script opcodes in bank `C2`
that take their pointer from the table at `D0:BC52`. A strict scan of the whole ROM for
valid streams (`tools/survey/lzscan.py`) finds the same 22 and no others.

| ROM | compressed | size | type | parser | destination | loader, content |
|---|---|---|---|---|---|---|
| `C7:7C00` | 14,436 | 22,227 | 1 | greedy | `7E:8000` | `C1:4D0F` at reset (and via `C1:0010` / `C1:0018`); the boot/title program, code. See `docs/boot-program.md` |
| `C7:B480` | 3,389 | 7,142 | 4 | greedy | `7E:5000` | `7E:AD9A`; initialised data of that program (task descriptors, PPU defaults, palettes, two text pages) |
| `C7:C1C0` | 821 | 1,024 | 3 | lazy | `7E:4C00`, `7E:9400` | `7E:AE0E`, and `CC:0928` during the game; 64 2bpp tiles |
| `DC:E800` | 2,095 | 3,072 | 3 | greedy | `7E:4000` | `7E:ADFD`; 192 2bpp tiles (logo pieces and letters). `7E:CDBF` sends `7E:4000-4FFF` to VRAM in one transfer, so this blob and `C7:C1C0` form one 256-tile set |
| `DC:F240` | 1,466 | 8,192 | 5 | greedy | `7E:2000` | `7E:ADEC`; 512 2bpp tiles of one picture 16 tiles wide, sent to VRAM by `7E:BA7F` |
| `DA:E598` | 3,631 | 3,947 | 1 | lazy | `7F:6000` | table entry 0 |
| `DA:C294` | 3,170 | 3,500 | 2 | lazy | `7F:6000` | entry 1 |
| `DA:CEF6` | 2,865 | 2,997 | 2 | lazy | `7F:6000` | entry 2 |
| `DA:B63A` | 1,634 | 1,996 | 3 | lazy | `7F:6000` | entry 3 |
| `DA:BC9C` | 1,528 | 1,704 | 3 | lazy | `7F:6000` | entry 4 |
| `DB:D1FA` | 1,612 | 1,870 | 3 | lazy | `7F:6000` | entry 5; no script references it |
| `DB:9B69` | 2,302 | 2,586 | 2 | lazy | `7F:6000` | entry 6 |
| `DB:8E86` | 3,299 | 3,477 | 1 | lazy | `7F:6000` | entry 7 |
| `DB:A467` | 540 | 704 | 4 | lazy | `7F:6000` | entry 9 |
| `DB:A683` | 1,822 | 1,917 | 3 | lazy | `7F:6000` | entry 10 |
| `DA:DA27` | 2,929 | 3,231 | 2 | lazy | `7F:6000` | entry 18 (entry 11 points at the same blob, unused) |
| `DB:BC2C` | 2,590 | 2,796 | 2 | lazy | `7F:6000` | entry 20 |
| `DB:C64A` | 2,992 | 3,041 | 1 | lazy | `7F:6000` | entries 23 and 38 |
| `DB:0000` | 3,044 | 4,816 | 1 | lazy | `7F:6000` | entry 26, the only user of opcode `$1E` |
| `DB:ADA1` | 1,403 | 1,615 | 3 | lazy | `7F:6000` | entry 28 |
| `DB:B31C` | 2,320 | 2,490 | 3 | lazy | `7F:6000` | entry 29 |
| `D8:77E0` | 1,346 | 1,667 | 3 | lazy | `7F:6000` | entry 36 (entry 44 is the same blob) |

The 17 table blobs are graphics that go through a second unpacker after LZ (next section),
so their decompressed form is not plain tiles.

## The `D0:BC52` table and its two loaders

Entries of 8 bytes starting at `D0:BC52` (indices 0-44 are well-formed; the scripts use
0-39), shared by several script opcodes of the bank `C2`
object engine (interpreter `C2:21B7`, opcode table `C2:21DA`, scripts in bank `C1`; the
script pointer tables are `C2:00EE` and `C2:0146`, 44 entries each, indexed by
`$0FA2 - $54`):

```
+0  source bank (low byte); high byte is $7F on the entries that are not LZ
+2  source address
+4  VRAM word address (or RAM address for opcodes $09-$11)
+6  size in bytes of the final data
```

- Opcode `$1D` -> `C2:2614`: LZ-decompress the source to `7F:6000`, then run `C2:255E`
  over `7F:6000` and write the result to VRAM (`$2118/$2119` alternating).
- Opcode `$1E` -> `C2:2660`: the same, but `C2:25D7` writes only `$2119` (high bytes).
- Opcodes `$09-$11` -> `C2:24C3` and `$12` -> `C2:2534` use the same table without LZ.

Which entries are LZ is decided by the scripts, not by the table. Parsing the scripts reached from the two pointer tables and from `C2:0052` (script `C1:61BA`)
gives the entry numbers in the blob list above.

## Tools

```
python tools/formats/lz/cli.py extract            # ROM -> assets/lz/<name>.bin (decompressed)
python tools/formats/lz/cli.py build  --build-dir build/<name>
                                                  # assets/lz/*.bin -> build/<name>/assets/lz/<name>.lz
python tools/formats/lz/cli.py verify [--build-dir build/<name>]
python tools/formats/lz/cli.py manifest           # rewrite db/assets/lz.txt
python tools/formats/lz/cli.py compress IN OUT --parser greedy|lazy [--type N]
python tools/formats/lz/cli.py decompress IN OUT [--offset HEX]
```

`verify` prints `MATCH`/`MISMATCH` per blob (round trip from the ROM, plus the built files
when present). `compress` is what a build of the boot program from source needs: assemble
at `$7E:8000`, then `compress prog.bin boot_program.lz --parser greedy`; the type is chosen
automatically and comes out as 1 for the original bytes.

`db/assets/lz.txt` claims all 22 ranges. No editable graphics form (PNG) is produced yet;
the decompressed binaries under `assets/lz/` are the editable form.

## Other decompression routines seen on the way

Not analysed further; addresses for whoever takes them.

1. **Byte-run unpacker, `C0:9A60` (runs from RAM `$0B00`).** `C0:9985` copies 64 bytes
   from `C0:9A60` to `$0B00`; the only call is `C0:9A53` (`JSR $0B00`). Caller `C0:9A06`:
   `Y` = index; word table `C6:8000` gives the source (high byte = page of the source
   address, patched into the operand of the RAM copy at `$0B01`/`$0B17`; low byte = start
   offset), bit table `C6:7FC0` (one bit per index) selects bank `C6` or `C7`. Output goes
   to WRAM through `$2180` (address set in `$2181-$2183`, bank 1), `X` = `$01FF` counts 512
   output bytes. Format: byte `< $C0` = literal; byte `>= $C0` = repeat the next byte
   `(b & $3F) + 1` times.
2. **Mask-and-history unpacker, `C2:24F1` (to RAM), `C2:255E` (to VRAM, both data
   registers), `C2:25D7` (to VRAM, `$2119` only).** Input is groups of one mask byte and up
   to 8 data bytes: for each mask bit, MSB first, 1 = take the next input byte, 0 = repeat
   the byte from two positions back. Size in bytes is rounded up to a multiple of 8.
   Sources: the `D0:BC52` table (see above; second stage of the LZ graphics, and first
   stage for the entries whose bank word has `$7F` in the high byte), and `C2:2476`, which
   walks the lists at `D0:BAC0` / `D0:BADF` with pointers from `D0:BB0C` (source bank `DB`,
   `$400` bytes each, destination `7F:7000+`).
3. **Huffman + 8x8 inverse-DCT picture decoder inside the boot/title program**, task
   `7E:968D` (see `docs/boot-program.md`). Source data starts at `D2:E536`.
   - `7E:A090` builds a Huffman tree from the table at `D2:E536`: first word, high byte =
     number of nodes minus one (`n`); then two bytes per node (child links), then one value
     byte per node. The bit stream starts at `D2:E536 + 3n` (`7E:A12E` sets up the reader).
   - `7E:A14E` reads one symbol (bits MSB first, 16 at a time). `7E:A1A7` turns symbols
     into values: `$80+k` = `k+1` zeros, otherwise a 7-bit signed value.
   - The stream begins with a palette: `7E:83AD` reads 232 values three times (one pass
     per colour component, each value a delta from the previous one).
   - Then the picture: `7E:A009` loops over 12 rows of 16 blocks of 16x16 pixels
     (256x192). `7E:9DB6` decodes a block as 4 luma and 2 chroma 8x8 blocks with a running
     DC value per component; `7E:995C` stores 64 coefficients in zig-zag order, `7E:9AA4`
     multiplies by a table at `$00:1D00` with the PPU multiplier (`$211B/$211C`),
     `7E:9AD4` is the inverse transform. `7E:9DF5`/`7E:9E3D` convert to RGB, `7E:87C9`
     maps each pixel to a palette entry, `7E:9D1E` packs 8x8 pixels into 8 bitplanes.
   - Where the stream ends in bank `D2` was not determined.
