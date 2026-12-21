"""gameenv.py -- the game profile for the emulator tools (docs/game-profile.md).

    from gameenv import P, M, ROOT, ROM

P = the profile, M = the cartridge mapping (addresses <-> file offsets), ROOT = the game's
directory, where build/emu/ is, ROM = the path of its ROM. tools/dis goes to the end of the module
path: both directories have a tracer.py, and the emulator tools mean their own.
"""
import os
import sys

_DIS = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "dis")
if _DIS not in sys.path:
    sys.path.append(_DIS)

import gameprofile              # noqa: E402
from mapping import M           # noqa: E402,F401

P = gameprofile.current()
ROOT = P.root
ROM = P.rom_path
