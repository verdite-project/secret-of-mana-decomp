"""Parts of the misc codec (small engine tables), in the interface tools/formats/setup/cli.py uses."""

from setup.listing import Assembler

from . import screens, tables

PARTS = [tables] + screens.PARTS


def file_names():
    return [f for p in PARTS for f, _ in p.FILES]


def ranges():
    return [r[:5] for p in PARTS for r in p.RANGES]


def extract(rom):
    texts, rep = {}, {}
    for p in PARTS:
        t, r = p.extract(rom)
        texts.update(t)
        rep.update(r)
    return texts, rep


def assemble(texts):
    image, labels, _ = Assembler([]).assemble(texts)
    return image, labels
