"""Parts of the misc codec (small engine tables), in the interface tools/formats/setup/cli.py uses."""

from setup.listing import Assembler, ListingError, fa

from . import leftovers, menus, screens, tables, statements

PARTS = [tables] + screens.PARTS + menus.PARTS + leftovers.PARTS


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
    image, labels, _ = Assembler(statements.FORMATS).assemble(texts)
    spans = sorted((s, e) for s, e, *_ in ranges())
    import bisect
    starts = [s for s, _ in spans]
    for a in sorted(image):
        k = bisect.bisect_right(starts, a) - 1
        if k < 0 or a >= spans[k][1]:
            raise ListingError("data assembled at %s lies outside every range of the codec (a table "
                               "grew past the end of its range)" % fa(a))
    return image, labels
