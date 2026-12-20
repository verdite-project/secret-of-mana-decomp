# Thin wrapper around the Python tools (docs/database.md, "Build and check").
# Each agent builds in its own directory: make BUILD=build/<agent>

PYTHON ?= python
BUILD  ?= build/default

.PHONY: all setup build strict lint check trace-check clean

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

check: trace-check lint build

clean:
	$(PYTHON) tools/build.py --build-dir $(BUILD) --clean -q
