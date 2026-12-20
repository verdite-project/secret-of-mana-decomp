"""The parts of the set-up object codec, put together for the cli: file list, ranges,
extract and assemble over all parts (labels are shared between the parts)."""

from . import actions, bank, palettes
from .listing import Assembler
from .sprite import SpriteFormat

PARTS = [bank, actions, palettes]


def file_names():
    return [f for p in PARTS for f, _ in p.FILES]


def ranges():
    return [r[:5] for p in PARTS for r in p.RANGES]


def extract(rom):
    texts = {}
    rep = {}
    for p in PARTS:
        t, r = p.extract(rom)
        texts.update(t)
        for k, v in r.items():
            rep["%s: %s" % (p.__name__.split(".")[-1], k)] = v
    return texts, rep


def make_assembler():
    formats = [SpriteFormat()]
    for p in PARTS:
        for f in getattr(p, "EXTRA_FORMATS", []):
            formats.append(f())
    return Assembler(formats)


def assemble(texts):
    image, labels, _ = make_assembler().assemble(texts)
    return image, labels
