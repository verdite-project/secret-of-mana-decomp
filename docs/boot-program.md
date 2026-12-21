# The boot/title program (`$7E:8000`)

Own analysis. The code/data map is produced by `tools/formats/lz/bootmap.py` from
`db/boot/seeds.txt`; the machine-readable results are in `db/boot/` (see the end of this
file). Addresses without a bank are in bank `$7E`.

## What it is

A self-contained program of 22,227 bytes that the ROM decompresses to RAM
(`C7:7C00` -> `7E:8000-D6D2`) and jumps into. It shows the opening/title sequence and
then returns control to ROM code. It brings its own small operating system: a preemptive
task scheduler with messages and timers, a heap, queues for DMA transfers and PPU register
writes, managers for VRAM, palettes, tilemaps and sprites, controller reading, and a
Huffman + DCT picture decoder. All of it is hand-written in the frame style described in
`docs/survey.md` (cluster E), and laid out module by module: the zero-initialised variables
of the modules sit in bank `$7F` in the same order as the modules' code.

It is linked as a program with separate sections:

| Section | Where | Source |
|---|---|---|
| code | `7E:8000-D6D2` | LZ blob `C7:7C00` |
| initialised data | `7E:5000-6BE5` | LZ blob `C7:B480`, loaded by `Boot_Init` |
| graphics | `7E:2000-3FFF`, `7E:4000-4BFF`, `7E:4C00-4FFF` | LZ blobs `DC:F240`, `DC:E800`, `C7:C1C0`, loaded by `Boot_Init` |
| zero data | `7F:0000-032D` | cleared by `Boot_ClearBss` (`LDA #$032E / SBC #$0000`: end minus start) |
| heap | bank `$7F`, 128-byte blocks from `7F:0000` (the first 7 blocks are the zero data) | |
| task stacks | `00:0200-15FF`, one page per task | |

Nothing outside the program calls into it except the two entry jumps: the ROM contains
no other `JSL`/`JML` to `7E:8000-D6D2` in traced code.

## Entry, boot sequence, hand-off

Reset: `Reset_Entry` (`00:8004`) -> `JML Boot_ResetFar` (`C1:0010`) -> `Boot_Reset` (16-bit
index, 8-bit A, `S=$01FF`, `B=0`), which calls `Boot_LoadProgram` (screen off, interrupts off,
`RTI` opcodes at `$0100`/`$0104`, decompress the program) and then `JML 7E:AF0B`.

`Boot_Main` (`AF0B`):

1. `Boot_Init` (`AD75`): clear and reserve the zero data; decompress the data section;
   initialise every module (PPU queue and register defaults, deferred-write queue, random
   numbers seeded from four save-RAM words `30:6001/6401/6801/6C01` XORed together, tasks, messages,
   timers, controllers, DMA queue, VRAM allocator, palettes, tile areas, tilemaps);
   decompress the three graphics blobs; queue the first PPU writes.
2. `Task_Spawn` the task described at `7E:6488` (`Title_TaskMain`).
3. `Task_RunScheduler` (`A88F`): installs the IRQ handler, creates the idle task and runs
   tasks until none is left. Then the idle task restores the caller's stack, releases the
   IRQ and returns here.
4. `Boot_Finish` (no net effect), then `JSL C0:0000`, `JSL C0:0012`, `JML C0:0009`
   (`Stub_Ui_Init`, `Stub_RingMenu_Init`, `Stub_Title_RunFileSelect`). From then on the
   program is gone: `Title_RunFileSelect` uses `menuModeFlags`, `loadedSaveChecksum`,
   `menuEntrance`, `eventFlags` and other addresses inside the old image as ordinary
   variables. When the file screen is left by the idle timeout (`titleIdleFrames` =
   `$0707`) it jumps to `Boot_ResetFar`, which decompresses the program afresh.

Second entry `Boot_MainAlternate` (`AF28`), reached by `Boot_ResetToAlternate` <-
`Boot_ResetToAlternateFar` <- `Jump_Boot_ReloadProgram` <- `Stub_Boot_ReloadProgram` <- `JML`
in the event-script interpreter (`Event_OpSystem`, `C1:EBEE`): the same, but it first runs the
task described at `7E:5EC3` (main routine `934F`) to completion, and only then falls into
`Boot_Main`. What that sequence shows was not determined.

Two things in the program leave it by themselves:

- `Joy_Update` (`A740`): when a controller reads `$3030` (L+R+Select+Start) it pushes the
  word at `00:FFFC` minus one and `RTL`s: soft reset.
- `Title_CheckRegion` (`D445`): if bit 4 of `$213F` is set (50 Hz console) it turns the
  screen on, draws a text screen and loops forever.

## Interrupts

`Irq_Install` (`A1E2`) writes `JML 7E:A266` to `$0104` and `RTI` to `$0100`, sets the
vertical timer to line `$C0` and enables the V-count IRQ. There is no NMI handler; NMI is
enabled only inside the IRQ handler so that the handler can poll the vertical-blank flag
in `$4210`.

`Irq_Handler` (`A266`), once per frame at line 192:

1. queue the sprite table for OAM (`Spr_QueueOamUpload`), latch the DMA queue (`Dma_Kick`),
   count the queued PPU writes, tick timers until line `$DE` (`Timer_TickBeforeVblank`);
2. wait for vertical blank;
3. `Dma_RunQueue` (stops when the beam would leave blank), `Ppu_FlushQueue`, the deferred
   memory writes (`Defer_RunAll`), `Dma_ReleaseDone`, `Ppu_CommitShadow`, the remaining timers,
   `Joy_Update`, `Task_ReapDead`;
4. `Task_Preempt`: the interrupted task yields. Scheduling is therefore preemptive, once
   per frame, among tasks of equal priority.

## Tasks

A task is described by a 10-byte record in the data section (`TaskRecord`):

```
+0  24-bit address of the main routine (ends with RTL)
+3  priority; the ready queue is sorted ascending, the lowest value runs first
+4  16-bit address of an exit routine in the same bank (stored minus 1 without a test for 0;
    two records hold 0)
+6  $0100 in every record except the idle task's; not read by the code
+8  size of a private memory block to allocate for the task, 0 = none
```

`Task_Create` copies the record, takes a control block (20 exist, 16 bytes each) and a
slot. Slot `k` (2..21) is the task id and gives the stack page `k` (`$0200`..`$1500`);
the initial stack pointer is page+`$F6`. `Task_InitStack` plants three far return
addresses at the top of the page: main-1, `Task_ReturnTrampoline`-1, exit-1. The first
switch to the task `RTL`s into main; when main returns it lands in the trampoline, which
marks the task as ending and puts it on the dead list. The exit routine runs only for a task
ended by `Task_Kill`: `Task_Resume` then copies the exit address over the entry address and
`RTL`s into it, and the exit routine returns into the trampoline in turn. `Task_ReapDead`
(in the IRQ) frees a dead task's heap blocks, messages, timer, private block, control block
and stack slot. Tasks point the direct page at their stack page (`Task_SetDirectPage`) or
at a frame on the stack.

Control block (`TaskBlock`): `link`, `state` (1 running, 2 ready, 4 waiting for a message,
8 created, `$10` ending, 0 free), `priority`, `id`, `creatorId` (id of the creator),
`savedStack`, `privateBlock`, `messageQueue`, `timer` (the task's timer).

Tasks in the program (records in the data section):

| Record | Main | Exit | Prio | Started by | What the code shows |
|---|---|---|---|---|---|
| `6488` | `CD50` `Title_TaskMain` | `D3EA` | `$70` | `Boot_Main` | the title sequence, see below |
| `649C` | `D54C` `Title_SoundTaskMain` | `D5B5` | `$72` | `Title_RunSequence` | `JSL C3:0000` with `$1E00=$F0` (sound driver upload), reports to its creator, then every 6 frames sends 8 bytes of a palette buffer to CGRAM |
| `6492` | `D0CC` `Title_ExitTaskMain` | 0 | `$74` | `Title_OnButtonPress` | unless the title is already up (`titleShown`): fades out, draws text page 0, fades in, waits 30 frames; then fades out and reports to its creator |
| `5F12` | `968D` `Pic_TaskMain` | `9675` | `$90` | `Title_ShowPicture` | decodes the picture at `D2:E536` (Huffman + DCT, 232 colours) block row by block row |
| `5EA0` | `8D1A` `Crawl_TaskMain` | `8DA0` | `$78` | `Title_OpenBand` | text crawl: lines from `titleCrawlStrings` scrolled up through BG2VOFS HDMA with a colour gradient (`7E:5C53-5CFB`) |
| `5EAA` | `8DCD` `Caption_TaskMain` | `8E94` | `$78` | `Title_ShowPicture` | caption lines with a colour HDMA (`7E:5D63-5D86`) |
| `5F1C` | `98AF` `Flyer_TaskMain` | `990D` | `$80` | `Title_StartFlyers`, 10 at a time | a 9-piece sprite group rising from below the screen with a random velocity, 10 animation frames (`flyerFrames`) |
| `5EC3` | `934F` `AltSeq_TaskMain` | `9364` | `$80` | `Boot_MainAlternate` | second sequence: a night sky (per-band background colour by HDMA, 16 twinkling stars, 4 scene sprites); starts `601E` and `60BE`, then at random a shooting star `6014` |
| `601E` | `B949` `AltScene_TaskMain` | `B96B` | `$70` | `AltSeq_Init` | sends the tiles at `7E:2000-3FFF` to VRAM and builds their tilemap (`BA7F`); 9 sprite objects placed from `altSceneSpritePos`, changed at random intervals |
| `60BE` | `CA41` `AltLayer_TaskMain` | `CA56` | `$80` | `AltSeq_Init` | a BG1 layer (`7E:57C0`, tilemap bytes `altLayerTileNumbers`) faded in from black by colour subtraction after 360 frames |
| `6014` | `B312` `ShootStar_TaskMain` | `B333` | `$80` | `AltSeq_TwinkleStars` | one sprite moving down-left with a tile animation (shooting star) |
| `600A` | `A8BE` `Task_IdleMain` | 0 | `$FF` | `Task_RunScheduler`, `Task_Yield` | waits until no task is left |

## The title sequence (`CD50-D5C3`)

`Title_TaskMain`: `Spr_Init`, `View_Init` with `X=$100`, `Y=$E0`, `Title_LoadGraphics`
(allocates tile memory, sends `7E:4000-4FFF` to VRAM, loads a palette from `7E:5120`,
allocates a tilemap), makes itself the receiver of tap-status messages
(`Joy_SetNotifyTask`), `Title_RunSequence`, clears the receiver again, returns.

`Title_RunSequence` (`D473`): start the sound task; `Title_CheckRegion`; then a loop of
stages, each of which ends early when `Title_WaitFrames` reports a button press:

1. `Title_ShowPicture` (`D23E`): start the picture task, draw text page `$3A0`, fade in; when the sound task has
   reported, send sound command `01 2D 0B 0F` through `$1E00` / `JSL C3:0004`; wait; fade
   out; draw text page 0; sound command `01 2C 0F 0F`; fade in; start task `5EAA`.
2. After 1,380 frames: `Title_OpenBand` (`D2FC`), `Title_SlideBg1Down` (`D348`),
   `Title_WidenBand` (`D377`), with waits of 240 and 198 frames between them. They step
   BG1VOFS through the register queue and call `Title_SetLayerBand` (`CE6B`) with a changing
   parameter every 3 frames; `Title_OpenBand` starts task `5EA0`.
3. Two rounds of three bursts of ten `98AF` sprite tasks, 300 frames apart.
4. `Title_EndRound` (`D40D`): fade out, stop the tasks, wait 180 frames; repeat from 1.

On a button press (`Title_OnButtonPress`): sound command `80 20`, start task `6492`, release the
controllers. At the end the sequence fades out, kills its child tasks and returns, which
ends `Title_TaskMain`; with no task left the scheduler returns to `Boot_Main`.

`Title_WaitFrames` (`D17F`, `X` = frames) is the sequence's message pump: it waits for a
message or the timeout and dispatches by sender (caption task, exit task, sound task,
picture task, the flyer tasks) and handles a button press. `Title_HoldWhileTapInPort1`, called by
its wait, holds the title while a multitap sits in controller port 1 (`joyTapStatus` bit 6,
`Joy_PollTapStatus`): when that bit is set and the screen is at full brightness, it sends sound command `$F6`, toggles
the adapter error notice (`Title_ShowAdapterError`) every `$30` frames,
and sends `$F7` when the bit clears.

## Modules

Ranges are code ranges; "vars" are the module's variables in bank `$7F`.

| Range | Bytes | Module | Vars | Notes |
|---|---|---|---|---|
| `8000-833D` | 830 | tile-memory areas | `$16` | 8 areas; `809B` allocates VRAM for a number of tiles of a given depth and programs the base registers, `81D6` hands out tiles, `82D4` uploads |
| `833E-87DE` | 1,185 | picture colours | `$18-$1C` | palette of the decoded picture, RGB -> nearest palette entry (lookup at `7F:8000`) |
| `87DF-881F` | 65 | `View_Init` | `$1E-$34` | stores origin and size (`X=$100`, `Y=$E0`) and allocates a 32-byte block; nothing reads them |
| `8820-8F07` | 1,768 | tasks `8D1A`, `8DCD` | `$3A-$63` | text crawl and caption: text lines, HDMA scroll and colour tables, adapter error notice |
| `8F08-934E` | 1,095 | DMA request queue | `$64-$7B` | 32 requests of 16 bytes; types 1 VRAM, 2 CGRAM, 3 WRAM, 4 OAM, 5 HDMA channel |
| `934F-964A` | 764 | task `934F` | `$7C-$7E` | second sequence |
| `964B-9715` | 203 | task `968D` | | picture decoding driver |
| `9716-9792` | 125 | helpers | | copy fixed tile blocks from the data section into a tilemap |
| `9793-995B` | 457 | task `98AF` | | rising sprite groups (`Flyer_*`) |
| `995C-A060` | 1,797 | picture decoder | `00:0110-0116`, `00:1600-1DFF` | coefficient reader, dequantise, inverse transform, colour conversion |
| `A061-A1E1` | 385 | Huffman reader | `$8A` | |
| `A1E2-A2EA` | 265 | interrupt | `$8C-$90` | |
| `A2EB-A825` | 1,339 | controllers | `$92-$97` | 5 pads (multitap), automatic or serial read per port through two 4-entry tables; a task claims pads and gets messages of type `$FE` |
| `A826-AD74` | 1,359 | tasks | `$98-$BE` | |
| `AD75-AF3B` | 455 | boot | | `Boot_Init`, the hold while a multitap is in port 1, the two entries |
| `AF3C-B128` | 493 | heap | `$C0-$2C3` | 256 blocks of 128 bytes, run-length and owner maps |
| `B129-B311` | 489 | messages | `$2C4-$2C6` | 256 messages of 8 bytes: `+0` link, `+2` type or sender, `+3..` payload |
| `B312-B42A` | 281 | task `B312` | | shooting star |
| `B42B-B948` | 1,310 | sprites | `$2C8-$2D0` | 128 objects, 32 groups, `$220`-byte OAM buffer |
| `B949-BB66` | 542 | task `B949` | | second-sequence scene: background from `7E:2000-3FFF`, 9 animated sprite objects |
| `BB67-BE5A` | 756 | palettes | `$2D2` | 16 buffers of 16 colours, upload through the DMA queue |
| `BE5B-BF6D` | 275 | picture output | `$2D4` | tile memory and upload for the decoded picture |
| `BF6E-C25A` | 749 | PPU register queue | `$2D6-$2E2` | writes are queued and applied in vertical blank; 96-byte shadow block: `$2100-$2133` plus the second bytes of the write-twice registers |
| `C25B-C34C` | 242 | random numbers | `$2E4-$2F3` | 15-byte subtractive generator |
| `C34D-C6B0` | 868 | helpers | | bit mask, highest bit, fill, copy, far copy (the copies build `MVN / RTL` on the stack) |
| `C6B1-C8C7` | 535 | tilemaps | `$2F4` | 4 records (one per BG): buffer, VRAM units, BGnSC |
| `C8C8-CA40` | 377 | deferred memory writes | `$2F6-$300` | small writes or block copies queued for vertical blank |
| `CA41-CB56` | 278 | task `CA41` | | second-sequence BG1 layer fading in from black |
| `CB57-CD4F` | 505 | timers | `$302-$304` | 32 timers of 4 bytes, one per task; expiry sends message type `$FF` |
| `CD50-D5C3` | 2,164 | title sequence | `$306-$32B` | |
| `D5C4-D6D2` | 271 | VRAM allocator | `$32C` | 32 units with owner bytes |

## Routines with proposed names

The first names given in the boot analysis, each with its evidence. Every boot routine now has
a name (see "Not done" below); the later names are in `db/modules/boot/labels.txt`. Full list
with flags: `db/boot/routines.txt`; these names in the database syntax: `db/boot/labels.txt`.

| Address | Name | In -> out, evidence |
|---|---|---|
| `AF0B` | `Boot_Main` | first entry |
| `AF28` | `Boot_MainAlternate` | second entry |
| `AD75` | `Boot_Init` | calls every module's init |
| `AF3C` | `Boot_ClearBss` | `X` = size: fill from `7F:0000`, then allocate the same size |
| `A1E2` | `Irq_Install` | writes the `JML` at `$0104`, enables the V IRQ, counts users in `irqUseCount` |
| `A241` | `Irq_Release` | decrements `irqUseCount`, at 0 clears the IRQ enable |
| `A266` | `Irq_Handler` | ends with `RTI` |
| `A826` | `Task_InitPool` | allocates `$140` bytes, links 20 control blocks |
| `A88F` | `Task_RunScheduler` | saves `S` in `schedCallerStack`, switches to the first task |
| `A8BE` | `Task_IdleMain` | loops on `Task_WaitMessage(0)` until `taskLiveCount` = 0, restores `schedCallerStack` |
| `A8D6` | `Task_InsertReady` | `X` = control block: insert by priority |
| `A911` | `Task_Yield` | saves `S`, picks the head of the ready queue, switches stacks; -> `X` = message or 0 |
| `A9C7` | `Task_ReapDead` | frees one ended task per call |
| `AA22` | `Task_ReturnTrampoline` | return address of every task's main routine |
| `AA42` | `Task_InitStack` | `X` = stack page, `Y` = record |
| `AA77` | `Task_AllocSlot` | finds a free slot in `taskSlotInUse`, derives id and stack |
| `AAD7` | `Task_FreeSlot` | |
| `AAFF` | `Task_Create` | `A` = bank, `X` = record -> `X` = control block or 0 |
| `AB88` | `Task_Spawn` | `Task_Create` + `Task_InsertReady` -> `A` = id |
| `ABE7` | `Task_WaitMessage` | `X` = frames (0 = just yield) -> `X` = message, 0 on timeout |
| `AC44` | `Task_Preempt` | yield from the IRQ handler |
| `AC69` | `Task_MakeReady` | `X` = control block: move from the waiting list to the ready queue |
| `ACAC` | `Task_Kill` | `A` = id: state `$10` |
| `ACD0` | `Task_GetParentId` | -> `A` |
| `ACE9` | `Task_GetCurrentId` | -> `A` (1 when no task runs) |
| `AD02` | `Task_FindById` | `A` = id -> `X` |
| `AD41` | `Task_SetDirectPage` | `D` = `S & $1F00` |
| `AF59` | `Mem_AllocBlocks` | `A` = blocks -> `X` = address or 0 |
| `B00F` | `Mem_FreeBlocks` | `X` = address |
| `B081` | `Mem_Alloc` | `X` = bytes -> `X` |
| `B0A1` | `Mem_AllocFilled` | `A` = fill byte, `X` = bytes -> `X` |
| `B0D6` | `Mem_Free` | `X` |
| `B0E8` | `Mem_FreeOwnedBy` | `A` = task id |
| `B129` | `Msg_InitPool` | |
| `B16F` | `Msg_FreeHeldBy` | `A` = task id |
| `B1A9` | `Msg_Alloc` | -> `X`; `+2` = sender id |
| `B1DD` | `Msg_Free` | `X` |
| `B20B` | `Msg_Take` | `X` = message -> `A` = next in queue; marks the holder |
| `B23A` | `Msg_FreeQueue` | `X` = first message |
| `B258` | `Msg_Send` | `A` = receiver id, `X` = message; appends, wakes the receiver |
| `B2AB` | `Msg_SendFront` | same, at the head of the queue |
| `B2FB` | `Msg_Receive` | yields until a message arrives -> `X` |
| `CB57` | `Timer_InitPool` | |
| `CB86` | `Timer_Alloc` | `A` = task id -> `X` |
| `CBCA` | `Timer_Free` | |
| `CBDC` | `Timer_FreeOwnedBy` | `A` = task id |
| `CC16` | `Timer_Start` | `X` = timer, `Y` = frames |
| `CC43` | `Timer_Stop` | |
| `CC57` | `Timer_Resume` | |
| `CC8C` | `Timer_Expire` | sends message type `$FF` to the owner |
| `CCB7` | `Timer_TickBeforeVblank` | stops at line `$DE`, remembers the rest in `timerTickRemaining` |
| `CD05` | `Timer_TickRemaining` | |
| `8F08` | `Dma_Init` | |
| `8F8F` | `Dma_AllocHdmaChannel` | |
| `8FC7` | `Dma_AllocRequest` | `A` = type, high byte = group -> `X` = request; when none is free it waits a frame and retries (group `$FF`: returns 0 instead) |
| `9066` | `Dma_FreeRequest` | |
| `90DA` | `Dma_Submit` | `X` = request: append to the queue, or program the HDMA channel |
| `9164` | `Dma_Kick` | latches the queue length for this frame |
| `91B8` | `Dma_RunQueue` | writes `$43x0-$43x6`, the B-bus address register and `$420B` per request |
| `92E9` | `Dma_ReleaseDone` | frees finished requests and their buffers |
| `BF6E` | `Ppu_InitQueue` | |
| `BFDA` | `Ppu_LoadDefaults` | 38 register/value pairs from `ppuDefaultWrites` |
| `C01E` | `Ppu_GetShadow` | -> `X` |
| `C030` | `Ppu_BeginWrite` | `A` = register low byte -> `X` = node, `+2` = current shadow value |
| `C097` | `Ppu_QueueWrite` | `X` = node |
| `C0C2` | `Ppu_CountQueued` | -> `A` |
| `C0FD` | `Ppu_FlushQueue` | writes the registers (`ppuRegWriteKind` says one byte, two registers, or two writes) |
| `C18B` | `Ppu_CommitShadow` | |
| `C25B` | `Rng_Step` | |
| `C288` | `Rng_Below` | `A` = n (0 = 256) -> `A` < n |
| `C2D9` | `Rng_Seed` | `X` = seed (0 -> `$7524`) |
| `C34D` | `Util_BitMask` | `A` -> `X` = `1 << (A & 15)` |
| `C365` | `Util_HighestBit` | `X` -> `A` = index of the top set bit, `$FF` if none |
| `C37D` | `Util_Fill` | `A` = byte, `X` = address, `Y` = count |
| `C3BF` | `Util_Copy` | `A` = count, `X` = source, `Y` = destination, current bank |
| `C44E` | `Util_CopyFar` | arguments on the stack |
| `A2EB` | `Joy_Init` | |
| `A351` | `Joy_Claim` | `A` = pad (5 = all): owner = current task |
| `A3A5` | `Joy_Release` | |
| `A3FC` | `Joy_SetMask` | `A` = pad, `X` = button mask |
| `A573` / `A615` | `Joy_ReadPort1Auto` / `Joy_ReadPort2Auto` | `$4218` / `$421A` |
| `A5B2` / `A654` | `Joy_ReadPort1Serial` / `Joy_ReadPort2Serial` | 16 clocked reads of `$4016` / `$4017` |
| `A6B7` | `Joy_ReadPad` | `X` = pad index x 2 |
| `A6FF` | `Joy_Update` | per frame; soft reset; sends messages |
| `BB67` | `Pal_Init` | |
| `BBAB` | `Pal_Alloc` | `A` = first buffer to try -> `X` |
| `BBFE` | `Pal_Upload` | `X` = buffer -> `A` = palette number |
| `BC9A` | `Pal_Load` | `A` = start<<4 \| count-1, bank in the high byte, `Y` = source, `X` = buffer |
| `B42B` | `Spr_Init` | |
| `B804` | `Spr_QueueOamUpload` | |
| `CD50` | `Title_TaskMain` | |
| `D3EA` | `Title_TaskCleanup` | exit routine of the title task |
| `CDBF` | `Title_LoadGraphics` | |
| `CD82` | `Title_DrawTextPage` | `X` = offset into `titleTextPages`: 29 rows of 32 tiles |
| `D17F` | `Title_WaitFrames` | `X` = frames -> `A` = 0 when interrupted |
| `D1DA` / `D20D` | `Title_FadeOut` / `Title_FadeIn` | steps register `$00` every 4 frames |
| `D445` | `Title_CheckRegion` | |
| `D473` | `Title_RunSequence` | |
| `D54C` | `Title_SoundTaskMain` | |

Dead-code names in `db/boot/labels.txt` (`Task_FreePool`, `Dma_Shutdown`, `Joy_Shutdown`,
`Msg_FreePool`, `Pal_Shutdown`, `Timer_FreePool`, `Ppu_CancelWrite`, `Task_YieldFar`) are the
unreferenced counterparts of the routines above; each frees what the matching init
allocated or undoes the matching operation.

## Code/data map

Method: recursive descent from the two entry jumps, the IRQ handler, the 22 routine
addresses in the 12 task records, `Task_ReturnTrampoline` and `Task_IdleMain`, with M/X
tracking, `PHP`/`PLP` pairing and per-routine exit flags; two 4-entry jump tables
(`A60D`, `A6AF`); three places where an `RTL`/`RTS` is a computed jump
(`C411`, `C4A5`, `C536`) and one that leaves the program (`A74A`).

| Class | Bytes | |
|---|---|---|
| proven code | 20,151 | 10,726 instructions, 257 routines |
| probable code | 2,027 | 36 routines nothing refers to, plus 4 epilogues after endless loops; all start with the frame prologue directly after another routine and decode without conflict |
| jump tables | 16 | `A60D`, `A6AF` |
| data | 33 | `BCE9-BD08` (16 colours, read only by the unreferenced routine `BD09`), `BE5A` (one stray byte `$07`) |
| unknown | 0 | |

No instruction is reached in two M/X states that change its length. Entry state of every
routine is 8-bit A, 16-bit index or irrelevant (all but a handful open with
`PHD / PHP / REP #$30` and end with `PLP / PLD`), so routines return with the caller's
flags; the exceptions are listed with their exit flags in `db/boot/routines.txt`.

An original bug that affects the code map: in `Spr_RebuildOam` (`B840`, reached only from the
unreferenced `Spr_ApplyOrder`), the branch at `B856` (taken when an allocation fails) reaches
`B8C6` with 8-bit A, where `ADC #$0008` was assembled for 16-bit A. The map follows the 16-bit
path only (`skipbranch` in `seeds.txt`). The other defects of the boot program are listed in
[original-bugs.md](original-bugs.md).

Pointers a relocatable source has to express symbolically:

- code -> code: `JSR`/`JMP` operands, the two jump tables, and the immediates listed as
  `ptr16`, `ptrlo`, `ptrhi`, `ptrbank` in `db/boot/operands.txt` (the trampoline address in
  `Task_InitStack`, the three stack-return addresses, the IRQ vector bytes in
  `Irq_Install`, the colour table);
- code -> data section: `dimm16` / `dlong` in `operands.txt` (41 immediates, checked only
  by range; a few may be constants);
- data section -> code: the 22 pointers in the task records (`db/boot/dataseg.txt`);
- 16-bit immediates that fall inside `8000-D6D2` but are constants are marked `const`
  (for example `#$8000` sizes, and `#$B480` / `#$C1C0`, the ROM addresses of two LZ blobs).

In a moved ROM the program itself stays at `7E:8000`; what changes in it are its references into the
ROM. In the rotated ROM 30 bytes of the image differ, and 20 of the compressed blob; in the two padded
ROMs 4 and 1. The build proves them (`shift-report.txt`, [database.md](database.md), "Shifted builds"): the blob is
decoded with `tools/formats/lz/somlz.py` and compared byte for byte with the linked image, and each differing byte
of that image must lie in a symbolic field that holds its moved target.

## Files in `db/boot/`

| File | Content |
|---|---|
| `seeds.txt` | hand-maintained input: entries, tables, special returns, dead routines, names, pointer notes |
| `ranges.txt` | generated: the whole program `8000-D6D2` in consecutive ranges, each with its class and, for code and dead code, the M/X state a linear disassembler needs at the start of the range (a code range is split where that state changes) |
| `routines.txt` | generated: routine entries, entry flags, name, number of callers, exit flags |
| `tables.txt` | generated: jump tables with targets |
| `operands.txt` | generated: operand classification for the generator |
| `trace.txt`, `labels.txt`, `data.txt` | generated: the same facts in the syntax of `db/modules/<module>/` (`docs/database.md`), ready to merge into the module that owns the program |
| `ram.txt` | hand-written: named variables, `db/modules/*/ram.txt` syntax |
| `dataseg.txt` | hand-written: task records and other known objects of the data section |

Regenerate with `python tools/formats/lz/bootmap.py --write`; `--gaps --diag` prints the
non-code ranges and the tracer's diagnostics, `--dis ADDR [N]` a listing with flags.

## Not done

- The data section (`7E:5000-6BE5`) is rebuilt from its binary. Only the objects listed
  in `dataseg.txt` are identified; the rest (palettes, sprite and tile tables for the
  tasks) is not mapped.
- All 288 routines have names (105 in `db/boot/labels.txt`, 183 in
  `db/modules/boot/labels.txt`, with headers in `db/modules/boot/comments.txt`). The 7
  former automatic labels are not routines: `C412`, `C4A6`, `C537` are where `Util_Copy`,
  `Util_CopyFar` and `Util_CopyBackward` continue after the `MVN`/`MVP` built on the stack
  returns (now entries `Util_CopyResume`, `Util_CopyFarResume`, `Util_CopyBackwardResume`),
  and `9646`, `BA1C`, `CB54`, `D5B1` are the epilogues after endless loops (now locals
  `@unreachedExit` of the routine before).
- What the second sequence (`Boot_MainAlternate`, reached from an event-script handler at
  `C1:EBEE`) is in the game was not checked in an emulator; the code shows a night sky
  with twinkling stars and shooting stars, a 9-sprite animated scene and a BG1 layer fading in
  from black (colour subtraction).
- The end of the picture stream at `D2:E536` and its exact entropy coding are not
  determined.
- Nothing here was checked in an emulator; all of it is static reading of the code.
