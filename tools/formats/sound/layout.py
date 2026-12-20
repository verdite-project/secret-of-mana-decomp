"""Where the sound data sits in the ROM and in SPC700 RAM (ARAM).

Every number here was read from the 65816 loader at C3:0000-06C7 or from the tables it
uses; docs/formats/sound.md walks through the evidence.  File offset = address & $3FFFFF.
"""

BANK = 0xC30000


def rom_offset(addr):
    return addr & 0x3FFFFF


# ---- ROM layout (SNES addresses).  The blocks are contiguous from C3:06C8 to C5:FFFF.
COMMAND_MACROS = 0xC306C8      # 16 x 4 bytes: sound commands $70-$7F expand to these
ECHO_PRESETS = 0xC30708        # 16 x 4 bytes: EDL, echo volume, EFB, FIR set
DRIVER = 0xC30748              # upload block 0: length word + SPC700 program
SFX_BRR = 0xC31AE2             # upload block 2: length word + sound-effect samples
SFX_DIR = 0xC320D5             # upload block 3: length word + sample directory, slots 0..10
STATIC_ADSR = 0xC32103         # upload block 4: length word + ADSR, slots 0..11
STATIC_TUNING = 0xC3211D       # upload block 5: length word + tuning, slots 0..11
SFX_SEQ = 0xC32137             # upload block 1: length word + sound-effect sequences
SONG_POINTERS = 0xC33D39       # 64 x 3 bytes
SAMPLE_POINTERS = 0xC33DF9     # 33 x 3 bytes
SAMPLE_LOOPS = 0xC33E5C        # 33 words: loop start, bytes from the sample start
SAMPLE_TUNING = 0xC33E9E       # 33 x 2 bytes
SAMPLE_ADSR = 0xC33EE0         # 33 x 2 bytes
SONG_INSTRUMENTS = 0xC33F22    # 67 rows x 16 words
SAMPLE_DATA = 0xC34782         # 33 x (length word + BRR)
SOUND_END = 0xC60000           # song data, 131 stale bytes, then $FF to the end of bank $C5

MACRO_COUNT = 16
ECHO_COUNT = 16
SONG_COUNT = 64
SAMPLE_COUNT = 33
SONG_INSTRUMENT_ROWS = 67      # the table is 3 rows longer than the song pointer table
SONG_INSTRUMENT_SLOTS = 16
STATIC_SLOTS = 12              # ADSR / tuning entries uploaded at boot
SFX_COUNT = 256

# ---- ARAM layout
ARAM_DRIVER = 0x0200
ARAM_TUNING = 0x1800           # 2 bytes per instrument slot
ARAM_ADSR = 0x1880             # 2 bytes per instrument slot
ARAM_DIR = 0x1900              # S-DSP sample directory, 4 bytes per slot
ARAM_SONG = 0x1A00             # song header (20 bytes) + track data
ARAM_SFX_SEQ = 0x2C00          # 256 x 2 voice pointers, then sequences
ARAM_SFX_BRR = 0x4800          # sound-effect samples; song samples follow
SONG_HEADER_SIZE = 20          # base word, 8 track pointers, end pointer
SFX_TABLE_SIZE = SFX_COUNT * 4
FIRST_SONG_SLOT = 0x20         # instrument slot of the first entry of a song's list

# ---- the driver image itself (for cross-checks against the assembled source)
DRIVER_COMMAND_LENGTHS = 0x1484    # ARAM address of the 46 operand counts ($D2..$FF)
