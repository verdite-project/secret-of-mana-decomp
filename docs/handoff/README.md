# Hand-offs

These files are historical records. Most were written when the code was split into placeholder
modules (`ui_1`, `engine_4`, `module_e_2`, ...) and name those modules and their source files
(`engine/engine_c0d1fe.s`, ...); they are left as they were written. The source is now organised by
subsystem: `docs/layout.md` lists every directory and file, and its table "Old module names" says
where the ranges of each placeholder module are now. The old `docs/modules/<old>.md` files were cut
into `docs/modules/<module>.md` of the new modules (`tools/dis/relayout_text.py`); the originals are
in git history, in the commit before the layout was applied.
