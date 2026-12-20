# Applying the subsystem layout

The tested sequence that turns a checkout with the placeholder modules (`ui_1`, `engine_3`,
`module_e_2`, ...) into the subsystem tree of `db/layout.txt`. It is mechanical: every step either
passes or stops with a message that says what to do (table at the end). It was rehearsed on main
`ff89db3` (2026-12-20, `docs/handoff/layout2.md`).

The same tools change the layout later (split a file, move a boundary, rename one): edit
`db/layout.txt`, commit, then steps 3-7 (`relayout_text.py` has nothing to do when no module was
renamed or removed, `layoutdoc.py` runs without `--from`).

Commands run from the repository root (`python` = the project's Python; on the coordinator's
machine it is a wrapper that mangles `|` and newlines in arguments, none are used here). Use your
own build directory (`build/<name>/`, below `build/final/`).

## 0. A fresh checkout of the current main

```
git -C E:\code\som-decomp fetch origin
git -C E:\code\som-decomp worktree add -b layout/final E:\code\som-final origin/main
copy E:\code\som-decomp\baserom.sfc and E:\code\som-decomp\tools\ext\ into E:\code\som-final\
cd E:\code\som-final
```

## 1. The tools and the spec (commit A)

```
git cherry-pick <commit A of layout/apply>          # "Subsystem layout: tools, spec, docs (commit A)"
```

Commit A holds only files that survive a newer main: `tools/dis/relayout.py`,
`tools/dis/relayout_text.py`, `tools/dis/relayout_docs.txt`, `tools/dis/layoutdoc.py`,
`tools/dis/relayout_verify.py`, this file, `db/layout.txt`, and hand edits to `docs/database.md`
(section "The layout"), `CLAUDE.md` (two paragraphs) and `docs/handoff/README.md`. A conflict can
only be in `docs/database.md` or `CLAUDE.md` when main changed the same lines: keep main's text and
put the layout paragraphs back.

## 2. Build main as it is and take the snapshot

```
python tools/build.py --build-dir build/final/base --strict-assets     # MATCH (extracts the assets)
python tools/dis/trace.py > build/final/trace-before.txt                # exit 1 with seed warnings: normal
git status --short                                                      # must be empty
python tools/dis/relayout_verify.py snapshot build/final/snap --src build/final/base/src
```

The trace must not change anything on a main whose code maps are up to date; if `git status`
shows files, main was committed with a stale trace: commit that separately first ("trace") and
build again.

## 3. Check the layout against this main

```
python tools/dis/relayout.py --check
```

It must end with `label list identical (N labels)` and the summary (252 files in 20 modules on
`ff89db3`). Nothing is written.

## 4. Move the database (generated commit 1)

```
python tools/dis/relayout.py
git add -A
git commit -m "Apply the subsystem layout: move the database (tools/dis/relayout.py)"
```

## 5. Old names in the text (generated commit 2)

```
python tools/dis/relayout_text.py --from HEAD~1 [--new-docs]
git add -A
git commit -m "Apply the subsystem layout: old names in the text (tools/dis/relayout_text.py --from HEAD~1)"
```

`HEAD~1` is commit A (the last commit with the placeholder modules). The tool reads the old module
map from there and rewrites mentions of old modules and files in db/, docs/, tools/ and CLAUDE.md.
The `docs/modules/*.md` pages are hand-written (since PR #70): the tool does not write or remove
them. Only when the layout creates a module that has no page yet, add `--new-docs`: it writes a
first `docs/modules/<module>.md` for that module (cut from the old pages at `HEAD~1`) and never
overwrites an existing page; then edit the new page by hand. `--list` prints every decision and
every rewritten mention.

## 6. Trace, relocation, source, docs/layout.md (generated commit 3)

```
python tools/dis/trace.py > build/final/trace-after.txt                 # exit 1 with seed warnings: normal
python tools/dis/reloc.py
python tools/build.py --build-dir build/final/full --strict-assets --write-src   # MATCH
python tools/lint.py                                                    # 0 error(s)
python tools/dis/layoutdoc.py --from HEAD~2
git add -A
git commit -m "Apply the subsystem layout: trace, contexts, generated source, docs/layout.md"
```

The seed warnings of the two trace runs must be the same list apart from the file names (compare
the lines `seed ... leads to ...` without the `(db\...)` part; 30 on `ff89db3`).

## 7. Gates

```
python tools/build.py --build-dir build/final/rot --shift rotate        # SHIFTED BUILD OK
python tools/build.py --build-dir build/final/mod --mod                 # MOD BUILD OK ... identical to baserom.sfc
python tools/dis/relayout_verify.py compare build/final/snap --src build/final/full/src   # relayout_verify: OK
python tools/dis/relayout.py --check                                    # nothing moved
python tools/dis/relayout_text.py --from HEAD~3 --check                 # 0 file(s) would change (add --new-docs if step 5 used it)
python tools/dis/layoutdoc.py --check                                   # up to date
```

The two shifted builds may run at the same time (different build directories). `relayout_verify
compare` checks the label list (identical), the label definitions of the generated source (same
multiset), the source text in address order (identical apart from comment lines and data written as
`.incbin` before and `.byte` after: it lists them; on `ff89db3` 27 comment lines with old module
names and the 7-byte tail `C9:FFF9`), and that no placeholder module name is left outside
`docs/handoff/` and the table in `docs/layout.md`.

Then push the branch and open the PR (coordinator).

## When a step stops

| Step | Message | What to do |
|---|---|---|
| 1 | cherry-pick conflict | only `docs/database.md` / `CLAUDE.md` can conflict: keep main's text, re-add the layout paragraphs |
| 2 | build not MATCH | main itself is broken: stop |
| 3 | `db/layout.txt does not fit db/modules.txt: X starts a fixed area ... add a line` | main added a `fixed` line or a new block: add a line `X <module> <file>  # what it holds` to `db/layout.txt` (the message gives X; pick the module of the code or `data`), commit (amend commit A), rerun 3 |
| 3 | `... spans old lines with different options ... split it at X` / `... swallows the fixed area at X` / `would run to X across a bank` | the same: a layout line at X |
| 3 | `file starts that are not routine or data boundaries: X (file): reason` | main changed the code at X (a routine grew into the next file, a data range or unit now covers X): move that layout line to the nearest routine start (`python tools/show.py X`) or remove it, commit, rerun 3 |
| 3 | `db/modules/M/ has no range in db/modules.txt` | main added a module directory: give it a layout line or merge it |
| 3, 4 | `the label list changed` / `new loader errors` | a database line did not survive the move (a new file kind or line form): nothing was written; stop and fix `relayout.py` (`move_address_files`: every `*.txt` of a module directory is moved by the address in its first field, `trace.txt` / `seeds.auto.txt` / `code.txt` by the second) |
| 4 | `db/, docs/ or CLAUDE.md has uncommitted changes` | commit or stash first (never `--force` here) |
| 5 | `warning: relayout_docs.txt: no section ...` | main renamed a section that an override names: fine, but check where that section went (`--list`) and fix the override line |
| 5 | `db/modules.txt at REV has the same modules` | wrong `--from`: it must be the commit before step 4 |
| 6 | build not MATCH, or lint errors | should not happen (the label list was proven); compare `lint` with step 2's tree; stop and report |
| 7 | `SHIFTED BUILD` failure | a new file start exposed an address that is not relocatable: the report names it; move that layout line (or report to the relocation owner) |
| 7 | `relayout_verify: FAILED` with OTHER changes | the generated source differs in more than comments: stop and look at the listed lines |
| 7 | placeholder names left | a new kind of mention (`relayout_text.py` did not recognise it): fix the text by hand in a separate commit, or extend `relayout_text.py` |

To undo before pushing: `git reset --hard <commit A>` and rerun from step 4.
