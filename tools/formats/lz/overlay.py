"""The packings of the programs that run from RAM (toolkit/snesdis/build/overlays.py): the boot program is an LZ
stream of the game's format (docs/formats/lz.md)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.append(HERE)
import somlz                    # noqa: E402


class Lz:
    fill = 0xFF

    @staticmethod
    def unpack(data, off):
        out, used, _type = somlz.decompress(data, off)
        return out, used

    @staticmethod
    def pack(data):
        return somlz.compress(data, False)


PACKINGS = {"lz": Lz}
