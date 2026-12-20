; Secret of Mana (USA) sound driver: the SPC700 program the game uploads to ARAM $0200.
;
; Assemble with  python tools/spc700/asm.py src/sound/spc/driver.s -o build/<name>/driver.bin
; (tools/formats/sound/cli.py build does it and adds the length word the loader expects).
; docs/formats/sound.md describes the memory map, the command protocol and the sequence
; format.

.include "spc700.inc"
.include "ram.inc"

.org $0200

.include "main.s"
.include "sequence.s"
.include "commands.s"
.include "channel.s"
.include "host.s"
.include "echo.s"
.include "tables.s"
