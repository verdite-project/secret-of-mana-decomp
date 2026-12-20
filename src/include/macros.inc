; Shared macros.
;
; A label has the address its code runs at. The upper half of ROM banks $C0-$FF is also
; visible in banks $00-$3F, and a few long operands name the other view of a label:
;     Label | $C00000     the $C0-$FF view of a label that runs in $00-$3F
;     Label & $3FFFFF     the $00-$3F view of a label that runs in $C0-$FF
