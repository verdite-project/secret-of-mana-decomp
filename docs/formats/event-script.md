# Event scripts

Everything a map trigger, an NPC or a cut-scene does is a byte-code script run by the
event VM in bank `$C1`. Dialogue is part of the same byte stream: any byte `$50` or
above hands the stream to the text engine (see [text.md](text.md)), which gives it
back at the first byte below `$50`.

Codec: `tools/formats/event/` (`cli.py extract | build | verify`). Decoded scripts are
game content and live only in the gitignored `assets/event/`.

All addresses below are from the USA ROM. Handler addresses are in bank `$C1`
(the code runs in the mirror bank `$01`).

## Where the data is

Two blocks, same layout: a table of 16-bit pointers, then the scripts. A pointer is an
offset from the start of the bank. Table slot *n* of the first block belongs to event
`$000 + n`, of the second block to event `$400 + n`.

| Block | ROM range | Pointer table | Events | Contents after the table |
|---|---|---|---|---|
| `c9` | `$C9:0000-$C9:FD7F` (64,896 bytes) | 1,024 entries, `$C9:0000-07FF` | `$000-$3FF` | scripts `$C9:0800-F2D6`; unreferenced bytes `$C9:F2D7-FD7F` |
| `ca` | `$CA:0000-$CA:B57B` (46,460 bytes) | 1,537 entries, `$CA:0000-0C01` | `$400-$A00` | scripts `$CA:0C02-B573`; 8 unreferenced bytes `$CA:B574-B57B` |

Facts about the tables (measured, the encoder does not depend on them):

- In both tables the pointers are strictly increasing, so the scripts are stored in
  event-id order, no two events share a start and every script byte between the first
  and the last pointer belongs to exactly one table slot. Many slots hold a one-byte
  script (`end`).
- The VM can only start events `$000-$7FF` (the id is masked with `$07FF`). Slots
  `$800-$A00` of the `ca` table are a **string table**: spell, weapon, armour, item and
  monster names, menu captions, weapon and spell descriptions, place names and two
  system messages. Each is text followed by `$00`. The text engine reaches them with
  the sub-string codes `$54-$56` and the menu code reads the same table.
- `$C9:F2D7-FD7B` is a second copy of the ending script (event `$4FD`) whose text is
  not in the USA character encoding (a leftover of an earlier build), followed by four
  stray bytes. No pointer leads there. `$C9:FD80-FFDA` is code (a duplicate of the
  staff-roll routine at `$CC:0900`) and is not part of the block.
- `$CA:B574-B57B` is the tail of an older, longer version of the last string.
- After the `ca` block, `$CA:B57C-FF6F` holds sprite frame definitions (records of a
  16-bit piece count followed by 4-byte pieces: x offset, y offset, tile, attributes);
  `$CA:FF70-FFFF` is `$FF` padding. The first record's count word appears to have been
  overwritten by the end of the string table.

## Starting an event

`Event_Trigger` (`$C1:E77B`, far entries `$C1:E753` and `$C1:E76D`) takes a 16-bit id in A:

| Id | Action |
|---|---|
| `$0000-$07FF` | start event script (ignored while a script is running, unless reached from `jump`/`call`): pointer from `$C9:0000` (ids below `$400`) or `$CA:0000`, bank into `$D3`, state `$D0` = 1 |
| `$0800-$0BFF` | map change through entrance record `id & $3FF` (4-byte records at `$C8:3000`); stores the entrance number in `$010E` |
| `$0C00-$0CFF` | reads a 2-byte record from `$C6:7A80` (two coordinates, each multiplied by 16 into `$FA`/`$FC`), sets `$E8` = 4 |
| `$0D00-$0D7F` | reads a 4-byte record from `$C6:7C80` (two coordinates as above, a word into `$0110`) and calls `$00:BC01` |
| `$0D80-$0EFF` | nothing |

`Event_Update` (`$C1:E8D3`, far entry `$C1:E8C7`) runs once per frame. It does nothing
while a map change is pending (`$FF`), while `$E2` bit 0 or `$52` is set, or while `$E8`
bit 2 is set. If the state byte `$D0` has bit 7 set it runs the wait handler
`($E902,X)`; otherwise it fetches the word at `[$D1]` into `$04/$05` (opcode and first
operand) and dispatches through `($E922,X)`, with every opcode from `$50` up sent to
the text entry (table slot `$50`).

A handler either falls back into the dispatcher, so the next instruction runs in the
same frame (*cont* below), or returns, so the script resumes next frame (*yield*), or
puts the VM into a wait state (*wait*).

There is one level of `call`: the return address is a single 24-bit slot (`$D6-$D8`).
A `call` inside a called event overwrites it.

### VM state

| Address | Size | Meaning |
|---|---|---|
| `$D0` | 1 | state: 0 idle, 1 running, `$FF` call in progress, `$80+n` waiting (handler *n* of the table at `$01:E902`) |
| `$D1-$D3` | 3 | script pointer (24-bit) |
| `$D4-$D5` | 2 | actor offset (`$0000/$0200/$0400`) of the character that triggered the event |
| `$D6-$D8` | 3 | return address of `call` |
| `$D9-$DB` | 3 | one byte per controller; non-zero = controller in use, bit 7 = it triggered the running event (cleared by `end`) |
| `$3A-$3B` | 2 | actor offset of the other party of the event (the object that was talked to or touched); cleared by `end` |
| `$04-$05` | 2 | scratch: current opcode and its first operand |
| `$48` | 1 | text engine busy (set when text starts, cleared by `$C2:C786` when the text engine has let go) |
| `$4E` | 1 | set to `$80` by `gather_party`, cleared by the party code at `$C0:F025` when the party has been gathered |
| `$4F` | 1 | frame counter of `wait` |
| `$F1` | 1 | bit 7: the whole party is under script control (`hold_party`) |
| `$0108` | 2 | entrance remembered by `save_map` |
| `$010E` | 2 | entrance used by the last map change |
| `eventFlags` (`$7E:CF00-CFFF`) | 256 | event flags, one byte each; the scripts use the low nibble (0-15) |
| `$7E:CC6A-CC6C` | 3 | gold |
| `$7E:E000+` | `$200` each | actor records; `$0000/$0200/$0400` are the three characters, `$0600-$1600` map objects |

Wait states (`$D0` = `$80+n`, table at `$01:E902`):

| n | Handler | Resumes when |
|---|---|---|
| 0 | `$F2E9` | `$4E` is zero |
| 1 | `$F2F5` | `$48` is zero; the script pointer is then reloaded from the text stream pointer `$1D01-$1D03` |
| 2 | `$F310` | `$4F` has counted down to zero |
| 3 | `$F31C` | the triggering player's controller reports a new button press (`$CC,x` and `$FC`) |
| 4 | `$F341` | immediately |
| 5 | `$F348` | no active actor has a scripted move pending (actor byte `$42` zero for all) |
| 6 | `$F37B` | `$E2` bit 3 is clear |
| 7-15 | `$F389` | immediately |

## Actor operands

Several instructions name an actor with one byte:

| Value | Actor |
|---|---|
| `$00` | the character that triggered the event (`$D4`) |
| `$01-$7F` | actor slot *value - 1*: 1-3 are the three characters, 4 and up the map objects |
| `$80-$FF` | the other party of the event (`$3A`) |

(`op_3A` has no `$80` case: any non-zero value is a slot number.)

## Opcodes

*Len* is the instruction length in bytes. Operand names: `ee` event id low byte (the low
3 bits of the opcode are the high bits), `mm` entrance id low byte (low 2 bits of the
opcode are the high bits), `ff` flag number, `aa` actor operand, `vv`/`ww` values.

| Opcode | Len | Source form | Handler | Flow | Effect |
|---|---|---|---|---|---|
| `00` | 1 | `end` | `E9C4` | stop | state 0; clears `$F1`, `$4E`, `$3A`, the controller press bytes and bit 7 of `$D9-$DB` |
| `01` | 1 | `yield` | `E9E7` | yield | nothing; also used as a filler byte after a one-byte instruction guarded by `if` |
| `02` | 1 | `return` | `E9EC` | cont | script pointer = `$D6-$D8` |
| `03` | 1 | `gather_party` | `E9FB` | wait 0 | stops the two characters other than the triggering one and waits until the party code has brought them together (`$4E`) |
| `04`, `05` | 1 | `op_04`, `op_05` | `EA26` | yield | both toggle bit 7 of actor byte `$0E` of all three characters |
| `06` | 1 | `hold_party` | `EA43` | yield | sets `$F1` bit 7; repeats every frame until no character is busy (`$02:B053`), which then zeroes their motion |
| `07` | 1 | `release_party` | `EA4E` | yield | clears `$F1` bit 7 |
| `08` | 1 | `wait_moves` | `EA59` | wait 5 | waits for all scripted moves and poses to finish |
| `09` | 1 | `refresh_objects` | `EA62` | yield | removes every map object whose appearance condition (a flag and a value range in its map record) is no longer true |
| `0A` | 1 | `op_0A` | `EA99` | yield | `$00:CAFF` with carry set (a 16-step screen transition; used after flag changes that alter the map) |
| `0B` | 1 | `save_map` | `EAA3` | yield | `$0108` = `$010E` |
| `0C` | 1 | `clear_saved_map` | `EAAD` | yield | `$0108` = 0 |
| `0D` | 1 | `warp_saved_map` | `EAB4` | yield | map change through entrance `$0108` |
| `0E` | 1 | `shop_sell` | `EAC1` | yield | selling menu (`$C0:004E` entry family) |
| `0F` | 1 | `shop_forge` | `EAD6` | yield | weapon forging menu |
| `10-17 ee` | 2 | `jump $EEE` | `EAF0` | cont | continue with event `$EEE` (`$000-$7FF`) |
| `18-1B mm` | 2 | `warp $MMM` | `EB07` | yield | map change through entrance `$MMM` (`Event_Trigger` id `$800 + MMM`) |
| `1C vv` | 2 | `op_1C $VV` | `EB19` | stop | `Event_Trigger` id `$C00 + VV`, then `end` |
| `1D vv` | 2 | `op_1D $VV` | `EB2F` | yield | bit 6 of the operand goes to bit 0 of `$E3`; `Event_Trigger` id `$D00 + (VV & $3F)` |
| `1E vv` | 2 | `give_item $VV` | `EB50` | cont | gives an item (`$C0:0051` with A = operand, X = `$D4`). Judging by the scripts, `$40+n` is item *n* and `$80+n` weapon *n*, in string-table order |
| `1F vv` | 2 | `op_1F $VV` | `EB63` | varies | system functions, see below |
| `20-27 ee` | 2 | `call $EEE` | `EBF2` | cont | return address = next instruction, continue with event `$EEE` |
| `28 00` | 2 | `wait_button` | `EC1A` | wait 3 | waits for a button press of the triggering player |
| `28 vv` | 2 | `wait N` | `EC1A` | wait 2 | waits *N* frames (1-255) |
| `29 ff` | 2 | `inc_flag $FF` | `EC46` | cont | low nibble of the flag + 1, stops at 15. Flag `$00` at value 0 is special: the first execution arms `$ED` bit 7 instead, the next one sets the flag to 1 and redraws |
| `2A ff` | 2 | `dec_flag $FF` | `EC7F` | cont | low nibble of the flag - 1, stops at 0 |
| `2B vv` | 2 | `party_add $VV` | `ECA0` | yield | activates character slot `VV & $0F` at the position of the `$3A` actor |
| `2C vv` | 2 | `party_remove $VV` | `ED01` | yield | deactivates character slot `VV & $0F` and frees its controller |
| `2D vv [ww ww]` | 2 or 4 | `op_2D $VV[, $WWWW]` | `ED35` | varies | screen and palette functions, see below; the word is present for sub-ops `$05`, `$06` and `$80-$8F` |
| `2E vv` | 2 | `shop_buy $VV` | `EDD2` | yield | buying menu of shop *VV* |
| `2F vv` | 2 | `restore $VV` | `EDEF` | cont | bits 0-5 pick the target (0 triggering character, 1-3 character slot, 4 and up all three); bits 6-7 pick what: `00` word `$184` copied to `$182`, `80` byte `$187` copied to `$186`, `40` `$01:80BA` with A = `$FF` |
| `30 ff vv` | 3 | `set_flag $FF, V` | `EE8C` | yield | low nibble of the flag = *V* (the handler ORs *V* in unmasked; the scripts only use 0-15) |
| `31 aa vv` | 3 | `op_31 $AA, $VV` | `EEA9` | cont | stops the actor, then actor bytes `$1C` = `$40`, `$11` = *VV*, `$30` = `$FF`, `$42` = 1 (so `wait_moves` waits for it) |
| `32 aa vv` | 3 | `walk $AA, D, N` / `face $AA, D` | `EEEA` | cont | scripted move: direction *D* = bits 6-7, count *N* = bits 0-5. Count 0 only turns the actor. Direction 0-3 sets actor byte `$10` to `$00/$01/$02/$82` and the velocity bytes `$07` = `$82`, `$07` = `$02`, `$06` = `$02`, `$06` = `$82` |
| `33 ww ww` | 3 | `op_33 $WWWW` | `EFB8` | cont | `$0600` = word (first entry of the palette buffer) |
| `34 aa vv` | 3 | `op_34 $AA, $VV` | `EFD1` | cont | as `op_31` but actor byte `$1C` = `$30` and `$42` = 0 |
| `35` | 1 | `op_35` | `EFDF` | yield | waits for vertical blank, then `$C1:E339` (a VRAM update per character, skipped while flag `$00` is zero) |
| `36 ww ww` | 3 | `add_gold $WWWW` | `EFE7` | yield | gold + word (`$C0:39CF`) |
| `37 ww ww` | 3 | `sub_gold $WWWW` | `EFE7` | yield | gold - word; if there is not enough, nothing is taken and flag `$0F` is set to 1 |
| `38 vv` | 2+2 | `if trigger() == V:` | `EFFA` | cont | true if the triggering character is slot *V* (0-2) |
| `39 aa oo vv` | 4 | `set_byte $AA, $OO, $VV` | `F010` | yield | actor byte `$100 + OO` = *VV* |
| `3A aa ww ww` | 4 | `op_3A $AA, $WWWW` | `F04B` | yield | actor word `$40` = word |
| `3B vv` | 2+2 | `if op_3B($VV):` | `F06F` | cont | tests one of the controller bytes `$D9-$DB`: high nibble 1, 2, 3 picks `$D9`, `$DA`, `$DB`; high nibble 0 picks `$DB` (and never returns if `$D9` or `$DA` has bit 7 set). Low nibble is a bit mask (3 is replaced by 4): true if byte AND mask is non-zero; with mask 0, true if the byte is zero |
| `3C vv` | 2+2 | `if player_count() == V:` | `F0C6` | cont | true if *V* of `$D9`, `$DA`, `$DB` are non-zero, counted up to the first zero |
| `3D`, `3E`, `3F` | 1 | `op_3D`, `op_3E`, `op_3F` | `F0E9-F0EB` | hang | handler is a bare `RTS`: the pointer never moves |
| `40 v1 v2 v3 v4` | 5 | `sound $V1, $V2, $V3, $V4` | `F0EC` | yield | `$1E00-$1E03` = operands, then the sound command entry `$C3:0004` (*V1* `$01` starts a song, `$02` a sound effect) |
| `41 v1 v2 ww ww` | 5 | `op_41 $V1, $V2, $WWWW` | `F10E` | yield | `$00` = *V1*, `$01` = *V2*, `$12` = the word rotated; `$00:CAFF` with carry clear |
| `42 ff lh` | 3+2 | `if flag($FF) in L..H:` | `F140` | cont | true if *L* <= flag byte <= *H* (*L* high nibble, *H* low nibble of the operand) |
| `43 vv ff` | 3 | `op_43 $VV, $FF` | `F16F` | cont or hang | combines the low nibble of flag *FF* with *VV* (bit 4 or bit 5: OR, bit 6: XOR), writes it back if bit 7 is set; continues if the result is non-zero, otherwise repeats next frame |
| `44-47` | 1 | `op_44` ... `op_47` | `F1CB-F1CE` | hang | bare `RTS` |
| `48 vv f1 f2` | 4 | `op_48 $VV, $F1, $F2` | `F1CF` | cont or hang | as `op_43` with the low nibble of flag *F2* in place of the low nibble of *VV*, applied to flag *F1* |
| `49 aa oo vv` | 4+2 | `if byte($AA, $OO) >= $VV:` | `F1F1` | cont | compares actor byte `$100 + OO` with *VV* |
| `4A aa oo vv` | 4+2 | `if byte($AA, $OO) <= $VV:` | `F1F1` | cont | |
| `4B aa oo vv` | 4+2 | `if byte($AA, $OO) & $VV:` | `F1F1` | cont | true if the AND is non-zero |
| `4C aa oo vv` | 4+2 | `if byte($AA, $OO) \| $VV:` | `F1F1` | cont | true if the OR is non-zero |
| `4D aa oo vv` | 4+2 | `if byte($AA, $OO) != $VV:` | `F1F1` | cont | |
| `4E aa oo vv` | 4+2 | `if byte($AA, $OO) == $VV:` | `F1F1` | cont | |
| `4F` | 1 | `op_4F` | `F279` | hang | bare `RTS` |
| `50-FF` | - | `text "..."`, `credits "..."` | `F27A` | wait 1 | copies the script pointer to the text stream pointer `$1D01-$1D03`, sets `$48`; the text engine consumes bytes until it meets one below `$50` |

Opcodes not used by any script in the USA ROM: `0B`, `0C`, `0D`, `33`, `3A`, `3B`, `3C`,
`3D-3F`, `41`, `43-48`, `4C`, `4D`, `4F`.

### Conditionals

The seven conditional opcodes (`38`, `3B`, `3C`, `42`, `49-4E`) all end the same way: if
the test is true the script continues with the next instruction, if it is false the VM
adds 2 to the script pointer first. There are no other branches: no offsets, no labels
inside a script. Longer conditional code is done by guarding a `jump` or `call`.

The guarded two bytes are a single two-byte instruction in almost every case (`jump`,
`call`, `inc_flag`, `shop_buy`, `warp`, `restore`). The other pattern in the ROM is a
one-byte instruction plus a `yield` filler (`return; yield`).

### `op_1F` sub-functions

| Operand | Effect |
|---|---|
| `$00-$02` | naming screen for character 0-2 (`$C0:000F`), then the screen is set up again (`$C1:FF3A`) |
| `$03`, `$04` | `$FA`/`$FC` = `$0D80`, `$E3` = `$02` / `$84`, `$00:BC01`, then `end` |
| `$05` | nothing |
| `$06` | save screen (`$C0:000C` with the current entrance number), then screen set-up |
| `$07` | jumps to the reset entry `$00:8004` |
| `$08-$0B` | `$C0:005A` (walks the characters' weapon slots; the scripts call it right after giving a weapon) |
| `$0C` | `$C0:0066` with A = `$D4`, X = `$3A` |
| `$10` | `$C0:0072` with A = `$D4` |
| other | `$C0:0075` |

### `op_2D` sub-functions

| Operand | Len | Effect |
|---|---|---|
| `$00` | 2 | `$1057` = 0, `$1058` = `$E6`, sets `$E2` bit 2 |
| `$01` | 2 | `$1057` = 1 |
| `$02`, `$03`, `$04` | 2 | `$49` = `$E0`, `$60`, `$00` |
| `$05 ww ww` | 4 | starts a palette fade toward colour *WWWW*: saves the 512-byte palette buffer `bgPaletteShadow` to `tintedPalette`, `$2A` = `$20`, `$010C` = colour; yields |
| `$06 ww ww` | 4 | the same with `$2A` = `$60` |
| `$07` | 2 | if a fade is set up (`$2A` non-zero) sets its bit 7 and yields |
| `$08` | 2 | sets `$E2` bit 3 and waits until it is clear again (wait 6) |
| `$80-$8F ww ww` | 4 | as `$05` with `$2A` = the low nibble |
| other | 2 | nothing |

## Text inside scripts

A byte of `$50` or more where an opcode is expected starts text. The text engine then
owns the stream: control codes `$50-$5F`, characters, line breaks. The first byte below
`$50` that is not an operand of a control code ends the text and is the next opcode.
Text needs no terminator, and instructions can sit between pieces of text
(`text "..."`, `wait 48`, `text "..."` is a typical dialogue with timed pauses).

A choice menu is text ending in the `[choose]` code followed by one two-byte slot per
outcome: first the slot taken when the player cancels (two zero bytes there mean the
menu cannot be cancelled), then one slot per `[option]`. The text engine sets the stream
pointer to the chosen slot and the VM executes it, so a slot is normally a `jump`.

`$7D` where text is expected starts a staff-roll block, used only by the ending
(event `$4FD`): plain ASCII, `$7F` line break, `$7C nn` column, `$7E` terminator
(`$CC:0900`).

## Script source language

`cli.py extract` writes one directory per block: `block.cfg` and source files holding
64 events each (`000.evs`, `040.evs`, ...), plus `tail.evs` for the unreferenced bytes.
`block.cfg` lists the files in ROM order:

```
block c9
bank $C9
size $FD80          # bytes available; a shorter build is zero-padded, a longer one is an error
first_id $000
entries 1024        # pointer-table slots
file 000.evs
file 040.evs
...
```

A source file is a list of lines. `#` starts a comment. Numbers are decimal or `$hex`.

```
event $123:                         # label: table slot $123 points here
    hold_party
    text "[open]Stranger:Nice weather.\n"
    text " Seen my hat?"
    wait_button
    text "[clear]([options][option 3]Yes[option 9]No )[choose]"
    jump $124                       # cancel
    jump $125                       # option 1
    jump $124                       # option 2

event $124:
    if flag($42) in 0..3: call $130
    if byte($00, $81) >= $05: return; yield
    walk $04, 2, 16
    face $04, 0
    wait_moves
    set_flag $42, 4
    text "[close]"
    end
```

- `event $NNN:` places a label. The pointer table is built from the labels; every slot
  of the block needs exactly one. Several labels may stand at the same place and a
  label may stand anywhere, so overlapping or shared scripts can be written. Scripts
  are emitted in file order, and a script that does not end in `end`, `jump` or
  `return` runs into the next one.
- An instruction is a mnemonic and comma-separated operands, as in the opcode table.
  `wait_button` is `wait 0`. `face A, D` is `walk A, D, 0`.
- `if CONDITION: STATEMENT` or `if CONDITION: STATEMENT; STATEMENT` guards exactly two
  bytes; the assembler checks the size. `if CONDITION:` with nothing after the colon
  emits only the test (for data where the two skipped bytes are not whole
  instructions).
- `text "..."` emits text-mode bytes; the notation is in [text.md](text.md). The
  decoder writes one `text` line per display line; consecutive lines are simply
  concatenated.
- `credits "..."` emits `$7D`, the ASCII text and `$7E`. `\n` is `$7F`, `[col N]` is `$7C N`.
- `raw 12 34 ...` emits bytes (hex) untouched.

The decoder adds `# cancel` / `# option N` comments to the slots after `[choose]`.

Round trip: `python tools/formats/event/cli.py verify` decodes both blocks, assembles
the result and compares it with the ROM, pointer tables included. Editing: change the
files under `assets/event/`, run `build`; all pointers are regenerated, so scripts may
grow or shrink as long as the block fits its `size`. Deleting the lines of `tail.evs`
frees 2,729 bytes in block `c9`.
