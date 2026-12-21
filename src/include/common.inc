; Included at the top of every source file. Read once per object file: tools/build.py may
; assemble several consecutive source files as one object (ld65 takes at most 255 input files).
.ifndef SOM_COMMON_INC
SOM_COMMON_INC = 1
.p816
.autoimport +
.include "macros.inc"
.include "hardware.inc"
.include "constants.inc"
.include "structs.inc"
.include "ram.inc"
.endif
