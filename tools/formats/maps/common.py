"""Shared helpers for the map codecs: ROM access and address conversion."""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
ROM_PATH = os.path.join(ROOT, "baserom.sfc")
ASSETS = os.path.join(os.environ.get("SOM_ASSETS") or os.path.join(ROOT, "assets"), "maps")


def read_rom():
    with open(ROM_PATH, "rb") as f:
        return f.read()


def off(addr):
    """SNES address (canonical bank C0-FF) -> file offset."""
    return ((addr >> 16) & 0x3F) << 16 | (addr & 0xFFFF)


def snes(offset):
    """File offset -> SNES address in the canonical bank."""
    return 0xC00000 | offset


def fa(addr):
    return "%02X:%04X" % (addr >> 16, addr & 0xFFFF)


def word(rom, addr):
    o = off(addr)
    return rom[o] | rom[o + 1] << 8
