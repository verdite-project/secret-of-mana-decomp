# Thin wrapper around the Python tools (docs/database.md, "Build and check").
# Use a build directory of your own: make BUILD=build/<name>

PYTHON ?= python
BUILD  ?= build/default

.PHONY: all setup build strict lint check trace-check fill-check shift-selftest unit-tests kit-verify edit-fields moved sample milestone jobs clean

all: build

setup:
	$(PYTHON) tools/setup.py

build:
	$(PYTHON) tools/build.py --build-dir $(BUILD)

# every codec range must be rebuilt from assets/ (no fallback to ROM slices)
strict:
	$(PYTHON) tools/build.py --build-dir $(BUILD) --strict-assets

lint:
	$(PYTHON) tools/lint.py

# the code map in db/ is what the tracer produces from the seeds
trace-check:
	$(PYTHON) tools/dis/trace.py --check

# db/unread_fill.txt lists exactly the fill runs the padded builds may need evidence for
fill-check:
	$(PYTHON) tools/dis/unreadfill.py --check

# the check of the moved ROMs refuses every fault it is meant to find (made-up program, no ROM)
shift-selftest:
	$(PYTHON) tools/dis/shiftcheck.py selftest

# address conversion of every cartridge mapping, and the other tests that need no ROM
unit-tests:
	$(PYTHON) -m unittest discover -s toolkit/snesdis/tests -t toolkit

# toolkit/ is the toolkit (a git submodule) at the pinned commit, unmodified
kit-verify:
	$(PYTHON) tools/kit.py verify

# the codecs know every pointer in the ranges they write (tools/formats/edited.py, used by --mod)
edit-fields:
	$(PYTHON) tools/formats/edited.py

check: kit-verify trace-check lint fill-check shift-selftest unit-tests edit-fields build

# the four moved test ROMs of docs/relocation.md (SHA-1 ba5fd971..., 3b16c2be..., c09ccb0d..., b83339ea...);
# the padded builds take their fill-run decisions from db/unread_fill.txt. Each build fails on any
# byte or symbolic field that is not proved; the last line counts the fields no build changed
moved:
	$(PYTHON) tools/build.py --build-dir $(BUILD)-rot --shift rotate -q
	$(PYTHON) tools/build.py --build-dir $(BUILD)-pad --shift pad=16,data=16 -q
	$(PYTHON) tools/build.py --build-dir $(BUILD)-datapad --shift data=16 -q
	$(PYTHON) tools/build.py --build-dir $(BUILD)-shuffle --shift shuffle=1 -q
	$(PYTHON) tools/dis/shiftcheck.py coverage $(BUILD)-rot $(BUILD)-pad $(BUILD)-datapad $(BUILD)-shuffle

# do the moved ROMs behave like the original? In the emulator (docs/emulator-harness.md; needs
# tools/emu/setup.py once). `sample`: the jobs for everyday changes, 3 to 5 minutes;
# `milestone`: 20 minutes; `jobs`: every job of all lists (about 40 minutes). What passed before with the
# same ROMs, lists and tools is not played again. WORKERS=N: emulators at once; FORCE=1: play anyway
MOVEDCHECK = $(PYTHON) tools/emu/movedcheck.py $(BUILD)-moved $(if $(WORKERS),--workers $(WORKERS)) $(if $(FORCE),--force)
PLAYED = --layout rot=rotate --layout pad=pad=16,data=16 --layout shuffle=shuffle=1

sample:
	$(MOVEDCHECK) $(PLAYED) --sample

milestone:
	$(MOVEDCHECK) $(PLAYED) --list tools/emu/joblists/milestone.txt

jobs:
	$(MOVEDCHECK) --list tools/emu/joblists/extra.jsonl --list tools/emu/joblists/selection.jsonl --list tools/emu/joblists/unexecuted.jsonl

clean:
	$(PYTHON) tools/build.py --build-dir $(BUILD) --clean -q
