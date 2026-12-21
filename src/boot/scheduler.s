; boot/scheduler.s
; 7E:A826-7E:AF59
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Task_Yield, Task_ReapDead, Task_Spawn, Task_WaitMessage, Task_Preempt, Task_MakeReady
.export Task_Kill, Task_GetParentId, Task_GetCurrentId, Task_FindById, Task_SetDirectPage
.export Title_WaitForMessage, Boot_Main, Boot_MainAlternate

; Sets up the task system: a zeroed pool of 20 task blocks of $10 bytes (taskPool) linked
; into taskFreeHead; clears taskSlotInUse, the ready and yielded lists and taskCurrent.
Task_InitPool:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    ldx #$0140
    lda #$0000
    jsr Mem_AllocFilled
    stx a:.loword(taskPool)
    stx a:.loword(taskFreeHead)
    ldy #$0013
@linkLoop:
    txa
    clc
    adc #$0010
    sta a:TaskBlock::link,x
    tax
    dey
    bne @linkLoop
    stz a:.loword(taskReadyHead)
    stz a:.loword(taskYieldedHead)
    stz a:.loword(taskSlotInUse)
    ldx #$00AA
    ldy #$00AB
    lda #$0013
    jsr Util_Copy
    stz a:.loword(taskCurrent)
    stz a:.loword(taskReadyHead)
    stz a:.loword(taskYieldedHead)
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Frees the task pool. Unreferenced.
Task_FreePool:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    ldx a:.loword(taskPool)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; Runs the task system until every spawned task has ended: installs the frame IRQ, keeps S
; in schedCallerStack, creates the idle task (descriptor 7E:600A) in front of the ready list
; and jumps into Task_Resume. Control comes back through Task_IdleMain, which returns from
; here once taskLiveCount is 0 (after releasing the IRQ).
Task_RunScheduler:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    jsr Irq_Install
    tsc
    sta a:.loword(schedCallerStack)
    sep #$20
    .a8
    ldx #$600A
    lda #$7E
    jsr Task_Create
    lda a:TaskBlock::id,x
    sta a:.loword(taskIdleId)
    rep #$20
    .a16
    lda a:.loword(taskReadyHead)
    sta a:TaskBlock::link,x
    jmp Task_Resume

; Idle task: yields (Task_WaitMessage with X = 0) until taskLiveCount is 0, then restores
; schedCallerStack, releases the IRQ and returns from Task_RunScheduler.
Task_IdleMain:
    rep #$20
    .a16
@waitLoop:
    .i16
    ldx #$0000
    jsr Task_WaitMessage
    lda a:.loword(taskLiveCount)
    bne @waitLoop
    lda a:.loword(schedCallerStack)
    tcs
    jsr Irq_Release
    plb
    plp
    pld
    rts

; Inserts task block X into the ready list (taskReadyHead) in ascending TaskBlock::priority,
; after the tasks of equal priority. X preserved.
Task_InsertReady:
@nextBlock = $01                        ; the old link of previousBlock
@previousBlock = $01                    ; block whose link the new one follows (taskReadyHead - link at first)
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    lda a:TaskBlock::priority,x
    phx
    ldx #$00A0
@findLoop:
    stx z:@previousBlock
    ldy a:TaskBlock::link,x
    beq @insert
    tyx
    cmp a:TaskBlock::priority,x
    bcs @findLoop
@insert:
    rep #$20
    .a16
    ldx z:@previousBlock
    lda a:TaskBlock::link,x
    sta z:@nextBlock
    pla
    sta a:TaskBlock::link,x
    tax
    lda z:@nextBlock
    sta a:TaskBlock::link,x
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Far wrapper of Task_Yield. Unreferenced.
Task_YieldFar:
    jsr Task_Yield
    rtl

; Suspends the current task (interrupts off; S saved in its block): with messages queued it
; goes back into the ready list (state 2), else onto taskYieldedHead (state 4, waiting).
; Falls into Task_SwitchNext / Task_Resume, which start the head of the ready list.
; Out, when the task runs again: X = the message taken from its queue (Msg_Take).
Task_Yield:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    php
    sei
    ldx a:.loword(taskCurrent)
    tsc
    sta a:TaskBlock::savedStack,x
    sep #$20
    .a8
    ldy a:TaskBlock::messageQueue,x
    beq @noMessages
    lda #TASK_READY
    sta a:TaskBlock::state,x
    jsr Task_InsertReady
    bra Task_SwitchNext
@noMessages:
    lda #TASK_WAITING
    sta a:TaskBlock::state,x
    rep #$20
    .a16
    lda a:.loword(taskYieldedHead)
    sta a:TaskBlock::link,x
    stx a:.loword(taskYieldedHead)

; Takes the head of the ready list, creating a new idle task (7E:600A) when it is empty.
Task_SwitchNext:
    rep #$20
    .a16
    ldx a:.loword(taskReadyHead)
    bne Task_Resume
    sep #$20
    .a8
    .i16
    ldx #$600A
    lda #$7E
    jsr Task_Create
    lda a:TaskBlock::id,x
    sta a:.loword(taskIdleId)
    rep #$20
    .a16

; Makes task X current and switches to its stack. State 8 (new): starts its entry by RTL
; (stack from Task_InitStack); state $10 (ending): resets D and S to its stack page and
; starts its exit routine by RTL; otherwise state 1 and returns from its Task_Yield with X =
; the next queued message.
Task_Resume:
    lda a:TaskBlock::link,x
    sta a:.loword(taskReadyHead)
    stz a:TaskBlock::link,x
    stx a:.loword(taskCurrent)
    lda a:TaskBlock::savedStack,x
    tcs
    sep #$20
    .a8
    lda a:TaskBlock::state,x
    cmp #TASK_CREATED
    beq @startEntry
    cmp #TASK_ENDING
    beq @startExitRoutine
    lda #TASK_RUNNING
    sta a:TaskBlock::state,x
    rep #$20
    .a16
    ldy a:TaskBlock::messageQueue,x
    tyx
    jsr Msg_Take
    ldy a:.loword(taskCurrent)
    sta a:TaskBlock::messageQueue,y
    plp
    plb
    plp
    pld
    rts
@startEntry:
    .a8
    lda #TASK_RUNNING
    sta a:TaskBlock::state,x
    inc a:.loword(irqWindowCount)
    cli
    dec a:.loword(irqWindowCount)
    rtl
@startExitRoutine:
    rep #$20
    .a16
    tsc
    and #$FF00
    tcd
    clc
    adc #$00F6
    tcs
    lda z:TaskStackPage::exitReturn
    sta z:TaskStackPage::entryReturn
    sep #$20
    .a8
    lda z:TaskStackPage::exitReturn+2
    sta z:TaskStackPage::entryReturn+2
    lda #TASK_RUNNING
    sta a:TaskBlock::state,x
    inc a:.loword(irqWindowCount)
    cli
    dec a:.loword(irqWindowCount)
    rtl

; Frees one task from taskDeadHead per call: its heap blocks, timers, message queue, held
; messages and private block, then clears it and gives back its block and stack slot
; (Task_FreeSlot).
Task_ReapDead:
@deadBlock = $01                        ; TaskBlock taken from taskDeadHead
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    ldx a:.loword(taskDeadHead)
    beq @return
    lda a:TaskBlock::link,x
    sta a:.loword(taskDeadHead)
    stx z:@deadBlock
    lda a:TaskBlock::id,x
    jsr Mem_FreeOwnedBy
    ldx z:@deadBlock
    lda a:TaskBlock::id,x
    jsr Timer_FreeOwnedBy
    ldy z:@deadBlock
    ldx a:TaskBlock::messageQueue,y
    jsr Msg_FreeQueue
    ldx z:@deadBlock
    lda a:TaskBlock::id,x
    jsr Msg_FreeHeldBy
    ldy z:@deadBlock
    ldx a:TaskBlock::privateBlock,y
    beq @markFree
    jsr Mem_Free
@markFree:
    ldx z:@deadBlock
    lda #TASK_FREE
    sta a:TaskBlock::state,x
    stz a:TaskBlock::id,x
    jsr Task_FreeSlot
@return:
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; A task's entry or exit routine returns here (Task_InitStack puts it on the task stack):
; marks the current task ending (state $10), moves it to taskDeadHead, lowers taskLiveCount
; and switches to the next task.
Task_ReturnTrampoline:
    sep #$20
    .a8
    sei
    lda #$7F
    pha
    plb
    ldx a:.loword(taskCurrent)
    lda #TASK_ENDING
    sta a:TaskBlock::state,x
    rep #$20
    .a16
    lda a:.loword(taskDeadHead)
    sta a:TaskBlock::link,x
    stx a:.loword(taskDeadHead)
    dec a:.loword(taskLiveCount)
    jmp Task_SwitchNext

; Builds a new task's start frame at the top of its stack page (bank 0, DB = 0 inside):
; $F7 entry - 1 and bank, $FA Task_ReturnTrampoline - 1 (bank $7E), $FD exit - 1 and bank,
; so RTL from S = page + $F6 starts the entry. In: X = stack page, Y = task descriptor in bank 0
; (+0 entry, +2 bank, +4 exit routine).
Task_InitStack:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    rep #$20
    .a16
    lda #.loword(Task_ReturnTrampoline-1)
    sta a:TaskStackPage::trampolineReturn,x
    lda a:TaskRecord::mainRoutine,y
    dec a
    sta a:TaskStackPage::entryReturn,x
    lda a:TaskRecord::exitRoutine,y
    dec a
    sta a:TaskStackPage::exitReturn,x
    sep #$20
    .a8
    lda #$7E
    sta a:TaskStackPage::trampolineReturn+2,x
    lda a:TaskRecord::mainRoutine+2,y
    sta a:TaskStackPage::entryReturn+2,x
    sta a:TaskStackPage::exitReturn+2,x
    plb
    plp
    pld
    rts

; Gives task block X a stack slot: the first free byte of taskSlotInUse (set to A), which
; gives the task id (2-21) and its stack page (id * $100, TaskBlock::savedStack = page + $F6),
; and builds the start frame (Task_InitStack). In: A low = creator id, X = block, Y = descriptor.
; Out: X = block, or 0 when all 20 slots are taken.
Task_AllocSlot:
@creatorId = $01                        ; A low at entry
@block = $02                            ; X at entry
@descriptor = $04                       ; Y at entry
@enteredA = $04                         ; stack: A at entry, the copy the prologue pushed
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0003
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    sty z:@descriptor
    sta z:@creatorId
    stx z:@block
    ldx #$00AA
    ldy #$0014
@scanLoop:
    lda a:$0000,x
    beq @claimSlot
    inx
    dey
    bne @scanLoop
    ldx #$0000
    bra @return
@claimSlot:
    lda z:@creatorId
    sta a:$0000,x
    tya
    sec
    sbc #$17
    eor #$FF
    ldx z:@block
    sta a:TaskBlock::id,x
    dec a
    xba
    lda #$00
    rep #$20
    .a16
    clc
    adc #$01F6
    sta a:TaskBlock::savedStack,x
    sec
    sbc #$00F6
    tax
    ldy z:@descriptor
    jsr Task_InitStack
    sep #$20
    .a8
    ldx z:@block
@return:
    rep #$20
    .a16
    tsc
    clc
    adc #$0005
    tcs
    plp
    pld
    rts

; Gives back task block X: clears its taskSlotInUse byte (from the page of savedStack) and
; pushes the block onto taskFreeHead.
Task_FreeSlot:
    phd
    php
    rep #$30
    .a16
    .i16
    txy
    lda a:TaskBlock::savedStack,x
    sec
    sbc #$0200
    and #$FF00
    xba
    clc
    adc #$00AA
    tax
    sep #$20
    .a8
    stz a:$0000,x
    rep #$20
    .a16
    lda a:.loword(taskFreeHead)
    sta a:TaskBlock::link,y
    sty a:.loword(taskFreeHead)
    plp
    pld
    rts

; Creates a task (not yet ready) from a 10-byte descriptor, copied to the frame: +0 entry,
; +2 bank, +3 priority, +4 exit routine, +8 private block size. Takes a block from taskFreeHead,
; sets creatorId (current task, or 1), stack slot, priority, state 8, a timer and the private
; block (Mem_AllocFilled, when the size is nonzero; A holds the timer's address then, so the
; block is filled with that address's low byte, not 0). In: A low = descriptor bank, X = address.
; Out: X = task block, 0 when none is free.
Task_Create:
@enteredA = $0C                         ; stack: A at entry, the copy the prologue pushed
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    ldy #$000A
    phy
    pha
    phx
    lda #$00
    pha
    rep #$20
    .a16
    tdc
    clc
    adc #$0004
    pha
    jsr Util_CopyFar
    tsc
    clc
    adc #$0008
    tcs
    ldx a:.loword(taskFreeHead)
    beq @return
    stx z:TaskCreateFrame::newTask
    ldy a:TaskBlock::link,x
    sty a:.loword(taskFreeHead)
    stz a:TaskBlock::link,x
    sep #$20
    .a8
    lda #$01
    ldx a:.loword(taskCurrent)
    beq @storeCreator
    lda a:TaskBlock::id,x
@storeCreator:
    ldx z:TaskCreateFrame::newTask
    sta a:TaskBlock::creatorId,x
    rep #$20
    .a16
    tdc
    clc
    adc #$0004
    tay
    sep #$20
    .a8
    lda a:TaskBlock::creatorId,x
    jsr Task_AllocSlot
    lda z:TaskCreateFrame::descriptor+TaskRecord::priority
    sta a:TaskBlock::priority,x
    lda #TASK_CREATED
    sta a:TaskBlock::state,x
    lda a:TaskBlock::id,x
    rep #$20
    .a16
    jsr Timer_Alloc
    txa
    ldx z:TaskCreateFrame::newTask
    sta a:TaskBlock::timer,x
    ldx z:TaskCreateFrame::descriptor+TaskRecord::privateSize
    beq @storeBlock
    jsr Mem_AllocFilled
@storeBlock:
    txa
    ldx z:TaskCreateFrame::newTask
    sta a:TaskBlock::privateBlock,x
@return:
    tsc
    clc
    adc #$000D
    tcs
    plp
    pld
    rts

; Creates a task (Task_Create) and makes it ready, counting it in taskLiveCount; interrupts off
; meanwhile. In: A low = descriptor bank, X = descriptor. Out: X = task block (0 = failed),
; A low = its id.
Task_Spawn:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    rep #$20
    .a16
    php
    sei
    jsr Task_Create
    txa
    beq @return
    jsr Task_InsertReady
    lda a:TaskBlock::id,x
    inc a:.loword(taskLiveCount)
@return:
    plp
    plb
    plp
    pld
    rts

; Waits for a message with the current task's timer running (resume, yield, stop). A
; timer message (type $FF) is freed and X = 0 returned; else X = the message.
Task_WaitOnTimer:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    php
    sei
    ldy a:.loword(taskCurrent)
    ldx a:TaskBlock::timer,y
    jsr Timer_Resume
    jsr Task_Yield
    phx
    ldy a:.loword(taskCurrent)
    ldx a:TaskBlock::timer,y
    jsr Timer_Stop
    plx
    beq Task_WaitMessageDone
    lda a:MsgRecord::kind,x
    and #$FF
    cmp #$FF
    bne @return
    jsr Msg_Free
    ldx #$0000
@return:
    plp
    plb
    plp
    pld
    rts

; Waits for a message with a timeout: X = frames on the task's timer; X = 0 just yields once
; (an empty queue is marked $FFFF so the task stays ready). Out: X = message, or 0 when the
; timeout or nothing came (the task's own $FF timer message is freed).
Task_WaitMessage:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    php
    sei
    txa
    bne @startTimer
    ldx a:.loword(taskCurrent)
    lda a:TaskBlock::messageQueue,x
    bne @yield
    lda #$FFFF
    sta a:TaskBlock::messageQueue,x
    bra @yield
@startTimer:
    ldy a:.loword(taskCurrent)
    ldx a:TaskBlock::timer,y
    tay
    jsr Timer_Start
@yield:
    jsr Task_Yield
    phx
    ldy a:.loword(taskCurrent)
    ldx a:TaskBlock::timer,y
    jsr Timer_Stop
    plx
    beq Task_WaitMessageDone
    lda a:MsgRecord::kind,x
    and #$00FF
    cmp #$00FF
    bne Task_WaitMessageDone
    ldy a:.loword(taskCurrent)
    lda a:TaskBlock::timer,y
    cmp a:MsgRecord::payload+1,x
    bne Task_WaitMessageDone
    jsr Msg_Free
    ldx #$0000

Task_WaitMessageDone:
    plp
    plb
    plp
    pld
    rts

; Gives up the rest of the frame (from Irq_Handler): marks an empty message queue $FFFF so
; the current task stays ready, then Task_Yield. Out: X = a message taken from the queue, or 0.
Task_Preempt:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    php
    sei
    ldx a:.loword(taskCurrent)
    lda a:TaskBlock::messageQueue,x
    bne @yield
    lda #$FFFF
    sta a:TaskBlock::messageQueue,x
@yield:
    jsr Task_Yield
    plp
    plb
    plp
    pld
    rts

; Wakes task X: when it is waiting (state 4) unlinks it from taskYieldedHead, sets state 2
; and inserts it into the ready list; a waiting task missing from that list gets state $80.
; Other states are left alone. X preserved.
Task_MakeReady:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    lda a:TaskBlock::state,x
    cmp #TASK_WAITING
    bne @return
    rep #$20
    .a16
    txa
    ldx #$00A2
@findLoop:
    cmp a:TaskBlock::link,x
    beq @unlink
    ldy a:TaskBlock::link,x
    tyx
    bne @findLoop
    tax
    sep #$20
    .a8
    lda #$80
    sta a:TaskBlock::state,x
    bra @return
@unlink:
    tay
    lda a:TaskBlock::link,y
    sta a:TaskBlock::link,x
    sep #$20
    lda #TASK_READY
    sta a:TaskBlock::state,y
    tyx
    jsr Task_InsertReady
@return:
    plb
    plp
    pld
    rts

; Kills a task: finds it, wakes it and sets state $10, so that its next run starts its exit
; routine (Task_Resume). In: A low = task id. Interrupts off meanwhile.
Task_Kill:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    php
    sei
    jsr Task_FindById
    cpx #$0000
    beq @return
    jsr Task_MakeReady
    lda #TASK_ENDING
    sta a:TaskBlock::state,x
@return:
    plp
    plb
    plp
    pld
    rts

; Out: A low = the current task's creatorId (1 when no task runs). X = taskCurrent.
Task_GetParentId:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    lda #$01
    ldx a:.loword(taskCurrent)
    beq @return
    lda a:TaskBlock::creatorId,x
@return:
    plb
    plp
    pld
    rts

; Out: A low = the current task's id (1 when no task runs). X = taskCurrent.
Task_GetCurrentId:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    lda #$01
    ldx a:.loword(taskCurrent)
    beq @return
    lda a:TaskBlock::id,x
@return:
    plb
    plp
    pld
    rts

; Finds the task block with an id. In: A low = id. Out: X = block, 0 when not found (or A = 0).
Task_FindById:
@id = $01
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    rep #$20
    .a16
    and #$00FF
    beq @notFound
    sta z:@id
    ldy #$0014
    ldx a:.loword(taskPool)
@scanLoop:
    lda a:TaskBlock::id,x
    and #$00FF
    cmp z:@id
    beq @return
    clc
    txa
    adc #$0010
    tax
    dey
    bne @scanLoop
@notFound:
    ldx #$0000
@return:
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Points D at the current task's stack page (S & $1F00), so a task can keep variables at the
; bottom of its page. A is clobbered.
Task_SetDirectPage:
    php
    rep #$20
    .a16
    tsc
    and #$1F00
    tcd
    plp
    rts

; Out: X = the current task's private block (TaskBlock::privateBlock). Unreferenced.
Task_GetPrivateBlock:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    ldy a:.loword(taskCurrent)
    ldx a:TaskBlock::privateBlock,y
    plb
    plp
    pld
    rts

; Out: X = the current task's timer (TaskBlock::timer). Unreferenced.
Task_GetTimer:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    ldy a:.loword(taskCurrent)
    ldx a:TaskBlock::timer,y
    plb
    plp
    pld
    rts

; Boot set-up: clears and reserves 7F:0000-032D (Boot_ClearBss), unpacks BootData_Lz to 7E:5000,
; resets the PPU write queue and registers, Defer_Init, seeds the RNG from four SRAM words
; (30:6001/6401/6801/6C01 XORed), sets up the task, message, timer, pad, DMA, VRAM, palette,
; tile-area and tilemap systems, unpacks TitleFoliage_Lz (7E:2000), TitleLogo_Lz (7E:4000)
; and TitleFont_Lz (7E:4C00) and queues INIDISP = 0. DMAs run at once meanwhile
; (dmaRunImmediately).
Boot_Init:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    lda #$032E
    sec
    sbc #$0000
    tax
    jsr Boot_ClearBss
    lda #$007E
    ldy #$5000
    xba
    ora #^BootData_Lz
    ldx #.loword(BootData_Lz)
    jsl Lz_DecompressFar
    jsr Ppu_InitQueue
    jsr Ppu_LoadDefaults
    jsr Ppu_FlushQueue
    jsr Ppu_CommitShadow
    jsr Defer_Init
    inc a:.loword(dmaRunImmediately)
    lda f:$306001
    eor f:$306401
    eor f:$306801
    eor f:$306C01
    tax
    jsr Rng_Seed
    jsr Task_InitPool
    jsr Msg_InitPool
    jsr Timer_InitPool
    jsr Joy_Init
    jsr Dma_Init
    jsr Vram_Init
    jsr Pal_Init
    jsr Tile_InitAreas
    jsr Tmap_Init
    lda #$007E
    ldy #$2000
    xba
    ora #^TitleFoliage_Lz
    ldx #.loword(TitleFoliage_Lz)
    jsl Lz_DecompressFar
    lda #$007E
    ldy #$4000
    xba
    ora #^TitleLogo_Lz
    ldx #.loword(TitleLogo_Lz)
    jsl Lz_DecompressFar
    lda #$007E
    ldy #$4C00
    xba
    ora #^TitleFont_Lz
    ldx #.loword(TitleFont_Lz)
    jsl Lz_DecompressFar
    lda #<INIDISP
    jsr Ppu_BeginWrite
    lda #$0000
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    dec a:.loword(dmaRunImmediately)
    plb
    plp
    pld
    rts

; Sets and restores the data bank: no net effect. Called after the scheduler returns.
Boot_Finish:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    plb
    plp
    pld
    rts

; If tap-status bit 6 is set while the screen is at full brightness: sound command $F6, then
; toggles the adapter error notice every $30 frames (own timer), dropping pad messages and passing
; other messages back to itself, until the bit clears; removes the notice, sound command $F7.
; X preserved (Title_WaitForMessage's timeout). Bit 6 means a multitap in controller port 1
; (Joy_PollTapStatus); the notice is string $1A2 of titleCrawlStrings.
Title_HoldWhileTapInPort1:
@errorShown = $01                       ; $FF / 0, toggled when the timer expires
@timer = $02                            ; Timer_Alloc slot
    phd
    php
    rep #$30
    .a16
    .i16
    phb
    phx
    tsc
    tcd
    sep #$20
    .a8
    phx
    jsr Joy_GetTapStatus
    and #$40
    beq @return
    jsr Ppu_GetShadow
    lda a:<INIDISP,x
    cmp #INIDISP_BRIGHTNESS_MAX
    bne @return
    lda #SOUND_CMD_PAUSE
    sta f:soundCommand
    jsl Sound_Command
    jsr Task_GetCurrentId
    jsr Timer_Alloc
    stx z:@timer
    lda #$FF
    sta z:@errorShown
@toggleError:
    lda z:@errorShown
    jsr Title_ShowAdapterError
    ldy #$0030
    ldx z:@timer
    jsr Timer_Start
@waitLoop:
    jsr Joy_GetTapStatus
    and #$40
    beq @tapRemoved
    jsr Msg_Receive
    lda a:MsgRecord::kind,x
    cmp #$FF
    beq @timerExpired
    cmp #$FE
    beq @dropPadMessage
    phx
    jsr Task_GetCurrentId
    plx
    jsr Msg_Send
    bra @waitLoop
@dropPadMessage:
    jsr Msg_Free
    bra @waitLoop
@timerExpired:
    jsr Msg_Free
    lda z:@errorShown
    eor #$FF
    sta z:@errorShown
    bra @toggleError
@tapRemoved:
    lda z:@errorShown
    beq @freeTimer
    eor #$FF
    jsr Title_ShowAdapterError
@freeTimer:
    ldx z:@timer
    jsr Timer_Free
    lda #SOUND_CMD_RESUME
    sta f:soundCommand
    jsl Sound_Command
@return:
    plx
    pla
    pla
    pla
    plp
    pld
    rts

; In: X = frames (0 = use the task's timer). Waits for a message after Title_HoldWhileTapInPort1.
; A controller message ($FE) with payload 1 (button) returns A = 0, X = 0; other
; controller messages are dropped and the wait goes on with X = 0 (the task's timer, so
; the rest of the time). Out: X = message (A = its kind - $FE), or 0 with
; A = 1 on timeout.
Title_WaitForMessage:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
@waitLoop:
    jsr Title_HoldWhileTapInPort1
    cpx #$0000
    beq @waitTimer
    jsr Task_WaitMessage
    bra @checkMessage
@waitTimer:
    jsr Task_WaitOnTimer
@checkMessage:
    cpx #$0000
    beq @timedOut
    lda a:MsgRecord::kind,x
    sec
    sbc #$FE
    bne @return
    lda a:MsgRecord::payload+1,x
    cmp #$01
    beq @buttonPressed
    jsr Msg_Free
    ldx #$0000
    bra @waitLoop
@buttonPressed:
    jsr Msg_Free
    ldx #$0000
    lda #$00
    bra @return
@timedOut:
    lda #$01
@return:
    plb
    plp
    pld
    rts

; Boot entry (C1:4CF6): Boot_Init, runs the title task (descriptor 7E:6488) under the scheduler,
; then enters the game: Stub_Ui_Init, Stub_RingMenu_Init and JML Stub_Title_RunFileSelect.
Boot_Main:
    jsr Boot_Init
    .i16
    ldx #$6488
    .a8
    lda #$7E
    jsr Task_Spawn
    jsr Task_RunScheduler
    jsr Boot_Finish
    jsl Stub_Ui_Init
    jsl Stub_RingMenu_Init
    jml Stub_Title_RunFileSelect

; Alternative boot entry (C1:4D0B): Boot_Init and runs the second sequence (task 7E:5EC3)
; under the scheduler, then continues with Boot_Main (set-up again, title).
Boot_MainAlternate:
    jsr Boot_Init
    .i16
    ldx #$5EC3
    .a8
    lda #$7E
    jsr Task_Spawn
    jsr Task_RunScheduler
    jsr Boot_Finish
    jmp Boot_Main

; Zero-fills 7F:0000 to X - 1 (Util_Fill) and reserves that range as the first heap blocks
; (Mem_Alloc). In: X = size.
Boot_ClearBss:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    phx
    txy
    ldx #$0000
    lda #$00
    jsr Util_Fill
    plx
    jsr Mem_Alloc
    plb
    plp
    pld
    rts
