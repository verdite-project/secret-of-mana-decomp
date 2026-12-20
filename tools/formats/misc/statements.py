"""Statements of the misc codec beyond .byte / .word / .fill (tools/formats/setup/listing.py).

Text (dialogue character set, tools/formats/event/text.py; docs/formats/text.md):

    .text "STRING"          the bytes of STRING in the dialogue notation, no terminator
    .textz "STRING"         the same followed by $00 (the end of a string for the line builder)

Menu screens (readers in bank C0, docs/formats/menus.md):

    .tile T, R, C           a 1x2 tile of a layout tile list: tile byte T at row R, column C of
                            the menu tilemap (position word = R * 64 + C * 2)
    .run N, T, R, C         a run of N 1x2 tiles starting with T (T, T+4, ... ; Menu_DrawLayoutTiles)
    .widget K, R, C[, ...]  a widget record: kind byte K (bits 0-4 handler 1-9, bit 6 record the
                            frame, bit 7 frame without interior), its position, then for kind 1
                            the height and width, for kind 2 the attribute byte
    .end                    $00: the end of a tile list part or a widget list

Effect (Fx) data in bank DC (docs/formats/effects.md):

    .vblock V, S, N[, save] a VRAM block of an effect: N tiles to VRAM tile V (word address
                            $7000 + 16 * V) from tile S of the expanded tiles, or cleared when S
                            is `clear` ($FF); `save` sets bit 7 (Fx_QueueVramBlocks)
    .piece T, Y, X[, hflip][, vflip]
                            a sprite piece of an effect frame: tile T (0-63), offset Y, X
                            (multiples of 4, -32..28) from the effect position (Fx_SetSpriteFromFrame)
    .piece hide[, B]        a hidden piece: $FF, then B (default $FF)
    .fxeffect KEY=V, ...    an effect definition, 16 bytes (Fx_LoadEffect); keys in FX_FIELDS

No game data here: statement names and field layouts only.
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from event import text as T  # noqa: E402
from setup.listing import Expr, Format, ListingError, byte_val, num, word_bytes  # noqa: E402


# --- text ---------------------------------------------------------------------------------

def decode_text(data):
    """bytes -> string notation (control codes with operands, [$XX] for anything that is not a
    character); the inverse of T.encode_string for every byte string."""
    out = []
    i = 0
    while i < len(data):
        b = data[i]
        if b < 0x50:
            out.append("[$%02X]" % b)
            i += 1
            continue
        n = min(T.token_length(data, i), len(data) - i)
        out.append(T.decode_tokens(data[i:i + n]))
        i += n
    s = "".join(out)
    if T.encode_string(s) != bytes(data):
        raise ValueError("text notation does not round trip for %s" % bytes(data).hex())
    return s


def _string_arg(it):
    if len(it.args) != 1:
        raise ListingError("%s: %s takes one quoted string" % (it.where, it.op))
    a = it.args[0]
    if len(a) < 2 or a[0] != '"' or a[-1] != '"':
        raise ListingError("%s: %s: expected a quoted string" % (it.where, it.op))
    try:
        return T.encode_string(a[1:-1])
    except T.TextError as e:
        raise ListingError("%s: %s" % (it.where, e))


class TextFormat(Format):
    STATEMENTS = {".text", ".textz"}

    def group(self, items):
        for it in items:
            if it.op in self.STATEMENTS:
                it.aux = _string_arg(it) + (b"\x00" if it.op == ".textz" else b"")

    def size(self, it):
        return len(it.aux)

    def encode(self, it, labels):
        return it.aux


# --- menu layouts -------------------------------------------------------------------------

WIDGET_EXTRA = {1: 2, 2: 1}       # operand bytes after the position word, by handler number


def menu_pos(r, c, where):
    if not (0 <= r < 32 and 0 <= c < 32):
        raise ListingError("%s: menu tilemap position %d, %d out of range (32 x 32)" % (where, r, c))
    return r * 64 + c * 2


class MenuFormat(Format):
    STATEMENTS = {".tile", ".run", ".widget", ".end"}

    def size(self, it):
        n = len(it.args)
        if it.op == ".end":
            if n:
                raise ListingError("%s: .end takes no operands" % it.where)
            return 1
        if it.op == ".tile":
            if n != 3:
                raise ListingError("%s: .tile T, R, C" % it.where)
            return 3
        if it.op == ".run":
            if n != 4:
                raise ListingError("%s: .run N, T, R, C" % it.where)
            return 4
        k = num(it.args[0], it.where, 0, 255) if n else 0
        extra = WIDGET_EXTRA.get(k & 0x1F, 0)
        if n != 3 + extra or not 1 <= k & 0x1F <= 9:
            raise ListingError("%s: .widget K, R, C takes %d more operand(s) for kind %d (kinds 1-9)"
                               % (it.where, extra, k & 0x1F))
        return 3 + extra

    def encode(self, it, labels):
        w = it.where
        if it.op == ".end":
            return b"\x00"
        a = [num(x, w) for x in it.args]
        if it.op == ".tile":
            return bytes([byte_val(a[0], w, False)]) + word_bytes(menu_pos(a[1], a[2], w), w)
        if it.op == ".run":
            if not 1 <= a[0] <= 255:
                raise ListingError("%s: run length %d (1-255)" % (w, a[0]))
            return bytes([a[0], byte_val(a[1], w, False)]) + word_bytes(menu_pos(a[2], a[3], w), w)
        return (bytes([a[0]]) + word_bytes(menu_pos(a[1], a[2], w), w)
                + bytes(byte_val(v, w, False) for v in a[3:]))


# --- effect (Fx) data ---------------------------------------------------------------------

# (key, size, kind): kind 'b' byte, 'w' word, 'l' word that may be a label (address in bank DC)
FX_FIELDS = [
    ("tiles", 1, "b"),          # +0  tiles expanded for the effect (record size = tiles * 32)
    ("source", 2, "w"),         # +1  address in bank D4 of the packed tiles (Fx_ExpandEffectTiles)
    ("blocks", 1, "b"),         # +3  number of VRAM blocks
    ("list", 2, "l"),           # +4  the VRAM block list (bank DC)
    ("steps", 1, "b"),          # +6  FxPaletteLayer::stepKinds
    ("palInterval", 1, "b"),    # +7  FxPaletteLayer::paletteInterval
    ("frameColours", 2, "w"),   # +8  address in bank D1 of the palette frames
    ("colInterval", 1, "b"),    # +A  FxPaletteLayer::colourInterval
    ("colourMath", 1, "b"),     # +B  FxPaletteLayer::colourMath
    ("colours", 2, "w"),        # +C  address in bank C8 of extra colours for each target, 0 = none
    ("sound", 2, "w"),          # +E  Fx_PlayEffectSound argument
]
FX_SIZE = sum(f[1] for f in FX_FIELDS)


def piece_text(b0, b1):
    if b0 == 0xFF:
        return "hide" if b1 == 0xFF else "hide, $%02X" % b1
    s = "%d, %d, %d" % (b0 & 0x3F, (b1 >> 4) * 4 - 32, (b1 & 15) * 4 - 32)
    if b0 & 0x40:
        s += ", hflip"
    if b0 & 0x80:
        s += ", vflip"
    return s


class FxFormat(Format):
    STATEMENTS = {".vblock", ".piece", ".fxeffect"}

    def size(self, it):
        if it.op == ".fxeffect":
            return FX_SIZE
        return 3 if it.op == ".vblock" else 2

    def encode(self, it, labels):
        w = it.where
        a = it.args
        if it.op == ".vblock":
            if len(a) not in (3, 4) or (len(a) == 4 and a[3] != "save"):
                raise ListingError("%s: .vblock V, S|clear, N[, save]" % w)
            src = 0xFF if a[1] == "clear" else num(a[1], w, 0, 0xFE)
            n = num(a[2], w, 0, 0x7F)
            return bytes([num(a[0], w, 0, 255), src, n | (0x80 if len(a) == 4 else 0)])
        if it.op == ".piece":
            if a and a[0] == "hide":
                if len(a) > 2:
                    raise ListingError("%s: .piece hide[, B]" % w)
                return bytes([0xFF, num(a[1], w, 0, 255) if len(a) == 2 else 0xFF])
            if len(a) < 3 or any(f not in ("hflip", "vflip") for f in a[3:]):
                raise ListingError("%s: .piece T, Y, X[, hflip][, vflip]" % w)
            t, y, x = num(a[0], w, 0, 63), num(a[1], w, -32, 28), num(a[2], w, -32, 28)
            if y % 4 or x % 4:
                raise ListingError("%s: piece offsets are multiples of 4" % w)
            b0 = t | (0x40 if "hflip" in a[3:] else 0) | (0x80 if "vflip" in a[3:] else 0)
            if b0 == 0xFF:
                raise ListingError("%s: tile 63 with both flips is the hide code" % w)
            return bytes([b0, ((y + 32) // 4) << 4 | (x + 32) // 4])
        kv = {}
        for tok in a:
            k, sep, v = tok.partition("=")
            if not sep:
                raise ListingError("%s: .fxeffect takes KEY=VALUE operands" % w)
            kv[k.strip()] = v.strip()
        keys = [f[0] for f in FX_FIELDS]
        if sorted(kv) != sorted(keys):
            raise ListingError("%s: .fxeffect needs exactly the keys %s" % (w, ", ".join(keys)))
        out = bytearray()
        for k, n, kind in FX_FIELDS:
            if kind == "l":
                out += word_bytes(Expr(kv[k], w).word(labels), w)
            elif n == 1:
                out.append(byte_val(num(kv[k], w), w, False))
            else:
                out += word_bytes(num(kv[k], w), w)
        return bytes(out)


FORMATS = [TextFormat(), MenuFormat(), FxFormat()]
