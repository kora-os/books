#import "style.typ": *
#import "figures.typ": round-trip, trap-frame

#show: internals.with(chapter: [System calls], number: 11, first-page: 148)

#chapter-opener([Part 3: Running programs], 11)[System calls]

On most systems a system call is a gate in a wall: the program cannot touch the
kernel's memory, so it has to ask. KoraOS has no such wall. A program may read
and write nearly all of RAM, the kernel's own data included. Why ask at all?

Because the kernel's tables are shared by every program on every core. A system
call is less a gate than an appointment: the trap takes the *big kernel lock*,
so only one task at a time is changing them. This chapter follows the smallest
call there is, `getpid()`, from the program and back.

== The calling convention

#registers(
  columns: (78pt, 1fr, 87pt),
  ([Register], [What it carries], [getpid()]),
  (program.pale, ([x8], [The call's number], `6`)),
  (program.pale, ([x0 to x3], [The arguments, in C's order], `none`)),
  (white, ([x4], [A fifth argument, for `thread_new` alone], [])),
  (kernel.pale, ([x0], [The result, on the way back], `the pid`)),
)

The C compiler already puts arguments in `x0` to `x3`, so a stub only has to
load the number and trap:

#listing(
  ```
  getpid:
      mov x8, #6      // SYS_GETPID
      svc #0          // trap into the kernel
      ret             // the pid is already in x0
  ```,
)[The stub, its macro expanded. user/libk/syscall.S]

#design-decision(
  [one lock for the whole kernel],
  gain: [Programs run in parallel on all four cores, while kernel code can be
    read as if there were one.],
  cost: [Only one program runs kernel code at a time. Linux 2.0 worked this way
    too; finer locks are a non-goal.],
)

#pagebreak()

== There and back

The `svc` instruction makes the processor do three things at once: switch to
EL1, note where the program was, and jump to the kernel's vector table.
Everything after that is KoraOS.

#drawing(
  alt: "Ten steps: the program's svc, eight steps in the kernel, four of them with the big kernel lock held, and the program's ret",
  round-trip(
    leave: ([svc \#0], [x8 is 6]),
    steps: (
      ([el0_sync], [Slot 0x400 of the vector table]),
      ([kernel_entry], [Saves the registers: 272 bytes]),
      ([bkl_enter_from_el0()], [Waits for the big kernel lock]),
      ([handle_sync_el0()], [Class 0x15: it was an svc]),
      ([syscall_handle()], [x8 is 6, so task_getpid()]),
      ([bkl_exit_to_el0()], [Lets the next task in]),
      ([sched_preempt_check()], [Another task may run first]),
      ([kernel_exit], [Loads them back, then eret]),
    ),
    back: ([ret], [x0 is the pid]),
    waiting: [The program stands still],
    held: (4, 7, [Big kernel lock held]),
  ),
)[The round trip of getpid(). Amber is the program and blue the kernel, here and
  in every figure of this book.]

#drawing(
  alt: "The trap frame: x0 to x30, sp, elr and spsr, with x0 and x8 marked",
  trap-frame(highlight: (0, 8)),
)[The trap frame of step 3: 34 registers of 8 bytes. The kernel reads the call's
  number from x8 and writes the result over x0, so step 9 hands it to the program
  with no extra work.]
