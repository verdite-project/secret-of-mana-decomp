"""The codecs of this game for the generic tools (toolkit/snesdis/codec/registry.py, game.toml [plugins] codecs)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.append(HERE)

from snesdis.codec import registry                 # noqa: E402
import codeclabels              # noqa: E402
import edited                   # noqa: E402
from snesdis.c816 import to_off         # noqa: E402


class GameCodecs(registry.Codecs):
    names = ("anim", "event", "gfx", "lz", "maps", "misc", "setup", "sound", "tables", "vm")
    sources = ("tools/formats", "toolkit/snesdis/codec", "toolkit/snesdis/spc700")    # shared code the codecs use
    whole = ("lz", "gfx")                             # a picture or a stream per range
    labels_command = "python tools/formats/codeclabels.py write"

    def extract_command(self, codec):
        return [sys.executable, os.path.join(HERE, codec, "cli.py"), "extract"]

    def padding(self, codec):
        return 0xFF if codec == "lz" else None        # the bytes after a stream are never read

    def renames(self):
        return codeclabels.list_renames()

    def label_files(self, database):
        res, _ = codeclabels.collect()
        res, probs = codeclabels.validate(res, database)
        return {c: codeclabels.render(c, res[c]) for c in codeclabels.CODECS}, probs

    def text_labels(self, codec, rom, tree=None):
        if codec not in codeclabels.PROVIDERS:
            return {}
        src = os.path.join(tree, codec) if tree else None
        return {text: addr for (addr, _k, _n, text) in codeclabels.PROVIDERS[codec](rom, src)}

    def edited_fields(self, codec, address, data, tree):
        return codeclabels.with_codec_packages(EDITED)(codec, address, data, tree)

    def pointer_fields(self, rom):
        return codeclabels.with_codec_packages(pointer_fields)(rom)


def pointer_fields(rom):
    """The codecs that export `pointer_fields(texts) -> [(ROM address, target)]` (from the listing decoded
    from the ROM, so this is a pure function of the ROM): anim (bank $D1 scripts and tables, sprite
    piece lists in $D0/$D3/$D4); columns of other codecs that hold anim labels (the vm type table);
    the set-up object codec (action scripts, sprite scripts and frames: its extractor's `*_ptrfields`
    report)."""
    from anim import bank as animbank            # noqa: E402
    texts = list(animbank.extract(rom)[0].items())
    fields = [(a, t, "anim codec label words") for (a, t) in animbank.pointer_fields(texts)]
    # the vm codec's type table (Ai_TypeTable D0:0000, 256 x 16 bytes) writes the animation columns
    # +5 / +7 / +$B / +$D from the anim codec's labels (tools/formats/vm/ai.py ANIM_FIELDS); a value
    # that is not a label address stays a number there (types $F6-$F8) and is left raw here too
    anim_addrs = set(animbank.assemble(texts)[1].values())
    for t in range(256):
        for k in (0x5, 0x7, 0xB, 0xD):
            a = 0xD00000 + 16 * t + k
            o = to_off(a)
            v = rom[o] | (rom[o + 1] << 8)
            if (0xD10000 | v) in anim_addrs:
                fields.append((a, 0xD10000 | v, "vm type table, anim label columns"))
    # the set-up object codec (tools/formats/setup): every word its text writes from a label or a
    # routine name (`NAME@XXXX`), as reported by its extractor (`cli.py ptrfields` prints the same list)
    from setup import parts as setupparts       # noqa: E402
    _, rep = setupparts.extract(rom)
    seen = set(a for (a, _t, _w) in fields)
    for k in sorted(rep):
        if k.endswith("_ptrfields"):
            for (a, bank) in sorted(rep[k]):
                if a not in seen:
                    seen.add(a)
                    o = to_off(a)
                    v = rom[o] | (rom[o + 1] << 8)
                    fields.append((a, (bank << 16) | v, "setup codec label words"))
    # the misc codec (tools/formats/misc): `.word LABEL[+-N]` and the `.fxeffect list=LABEL` field are
    # written from labels of the codec's own texts, so those words must follow the link too
    from misc import parts as miscparts         # noqa: E402
    from misc import statements as miscstmts    # noqa: E402
    from setup.listing import Assembler, Expr   # noqa: E402
    mtexts, _ = miscparts.extract(rom)
    _img, mlabels, items = Assembler(miscstmts.FORMATS).assemble(list(mtexts.items()))
    fx_list = sum(n for (k, n, _kind) in miscstmts.FX_FIELDS[:3])          # offset of `list`
    for it in items:
        words = []
        if it.op == ".word":
            words = [(it.addr + 2 * k, arg) for k, arg in enumerate(it.args)]
        elif it.op == ".fxeffect":
            kv = dict(tok.partition("=")[::2] for tok in it.args)
            words = [(it.addr + fx_list, kv.get("list", "").strip())]
        for a, arg in words:
            e = Expr(arg.strip(), it.where)
            if e.label is None or a in seen:
                continue
            t = e.resolve(mlabels)
            if to_off(t) is None:
                continue
            seen.add(a)
            fields.append((a, t, "misc codec label words"))
    return fields


EDITED = edited.Edited()
CODECS = GameCodecs()
