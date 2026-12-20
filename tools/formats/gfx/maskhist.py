"""Mask-and-history packing of the bank $C2 object engine (unpackers C2:24F1, C2:255E, C2:25D7).

Stream: groups of one mask byte followed by 0..8 data bytes.  The mask is read most
significant bit first; a 1 bit takes the next stream byte, a 0 bit repeats the output byte
from two positions back (the two bytes "before" the start are 00).  The unpacker always
works in whole groups: a size of n bytes produces 8 * ceil(n / 8) output bytes.

The original packer is greedy: a byte equal to the one two positions back is always coded
with a 0 bit (no exception in the ROM).
"""


def unpack(data, pos, size):
    """Return (output of 8*ceil(size/8) bytes, number of stream bytes used)."""
    groups = (size + 7) >> 3
    out = bytearray()
    a = b = 0          # a = last byte, b = the one before
    start = pos
    for _ in range(groups):
        mask = data[pos]
        pos += 1
        for bit in range(8):
            if mask & (0x80 >> bit):
                v = data[pos]
                pos += 1
            else:
                v = b
            a, b = v, a
            out.append(v)
    return bytes(out), pos - start


def pack(data):
    """Pack a whole number of 8-byte groups (len(data) must be a multiple of 8)."""
    if len(data) % 8:
        raise ValueError("maskhist.pack: length %d is not a multiple of 8" % len(data))
    out = bytearray()
    a = b = 0
    for g in range(0, len(data), 8):
        mask = 0
        lit = bytearray()
        for bit in range(8):
            v = data[g + bit]
            if v != b:
                mask |= 0x80 >> bit
                lit.append(v)
            a, b = v, a
        out.append(mask)
        out += lit
    return bytes(out)


def count_groups(stream):
    """Number of whole groups in a stream that is nothing but groups."""
    pos = groups = 0
    while pos < len(stream):
        pos += 1 + bin(stream[pos]).count("1")
        groups += 1
    if pos != len(stream):
        raise ValueError("maskhist: stream ends inside a group")
    return groups
