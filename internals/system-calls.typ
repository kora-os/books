#import "style.typ": *
#import "figures.typ": number-map, pointer-check, round-trip, timeline, trap-frame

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

== Which call is it?

All the calls arrive at the same place. The processor does not know one from
another: it saw an `svc`, and the number in `x8` means something only to
KoraOS. `syscall_handle()` takes the number and the arguments out of the trap
frame, and a `switch` does the rest:

#listing(side: kernel,
  ```
  void syscall_handle(struct trapframe *tf) {
      uint64_t num = tf->regs[8];
      uint64_t a0 = tf->regs[0];
      ...
      long ret = -1;

      switch (num) {
      case SYS_getpid:
          ret = task_getpid();
          break;
      ...
      default:
          ret = -1;
          break;
      }

      tf->regs[0] = (uint64_t)ret;
  }
  ```,
)[The dispatcher, with 62 of its 63 calls left out. src/sys/syscall.c] <dispatcher>

Its last line is the neat part. The result is not returned: it is written into
the place where the program's own `x0` was saved, and `kernel_exit` loads it
into the register with all the others.

A number nobody has claimed falls through to `default` and gives `-1`. So does
number 3. It was `sbrk`, which grew a program's memory upwards in one piece.
With every program in the same address space, what lies above is usually
somebody else's, so the call was withdrawn. Its number stays empty: an old
program that still asks for `sbrk` should get a refusal, not a surprise. @numbers
shows the whole range.

#drawing(
  alt: "The numbers 0 to 79 in five rows, with the ones in use marked",
  number-map(
    (
      [The first calls: files, programs, memory],
      [Memory, tasks and threads],
      [Volumes and files],
      [Ports, handles and signals],
      [Keyboard, screen, machine and sound],
    ),
    used: ((0, 2), (4, 24), (32, 41), (48, 76)),
    highlight: 6,
  ),
)[KoraOS's 63 system calls by number, with getpid() in amber. The gaps are
  deliberate: each subject has room to grow without moving another.] <numbers>

== One answer for every failure

A call that fails says `-1`, and that is all it says. A missing file, a full
table, a pointer to nowhere: the program sees the same number.

#plain-table(
  columns: (118pt, 1fr),
  ([What comes back], [What it means]),
  [`-1`], [It failed, whatever the reason. This is almost every call.],
  [`NULL`], [`alloc_pages()` found no memory.],
  [`0`], [All went well. From a call that fetches the next thing, that there is
    none: the end of a file, of a directory, of the list of volumes.],
  [Nothing], [`exit()` and `thread_exit()` do not come back at all.],
)

Programs expect more than that. Standard C has `errno`, where a failed call
leaves its reason, and `perror()`, which prints it. The kernel does not supply
one, so the C library plays detective. When `fopen()` fails, it goes back to the
scene and asks the kernel a second question, `stat()`:

#listing(size: 9pt,
  ```
  static int open_error(const char *path, int flags) {
      struct kora_stat st;
      if (__syscall2(SYS_STAT, (long)path, (long)&st) < 0) {
          return ENOENT;  // also a missing parent directory when creating
      }
      if (flags & KORA_O_EXCL) {
          return EEXIST;
      }
      return st.is_dir ? EISDIR : EACCES;
  }
  ```,
)[Working out why a file did not open. user/libc/src/stdio/fopen.c]

If nothing has that name, the reason was "no such file". If something does, and
the program insisted on a new file, it was "already exists". Otherwise it is a
directory, or a file that may not be opened that way. The answer is a deduction,
and now and then a wrong one, when another program creates or removes the file
between the two questions.

#design-decision(
  [one way to fail],
  gain: [The kernel's error paths are one line long, and a program has one value
    to test for.],
  cost: [The reason. Inside the kernel the filesystem knows it, and throws it away
    at the door. The C library has to guess.],
)

== Pointers from strangers

`getpid()` is the easy case: no arguments. Most calls are handed an address, to
read a name from or to write an answer to, and the kernel is about to use it.
First it looks at it:

#listing(side: kernel,
  ```
  static bool uptr_ok(uint64_t addr, uint64_t len) {
      if (addr == 0) {
          return false;
      }
      uint64_t end = addr + len;
      if (end < addr) {
          return false;  // overflow
      }
      if (end > 0x100000000ULL) {
          return false;  // beyond the identity map
      }
      return true;
  }
  ```,
)[The whole check. src/sys/syscall.c]

On another system this function would ask whether the memory belongs to the
program. Here the question has no answer, because memory does not belong to
anyone in a way the processor can see. What is left is a check against
accidents. The commonest bad pointer of all is zero, and a wild one is often a huge
number. Those two kinds are refused. Everything between them
passes, as @pointers shows.

#drawing(
  alt: "The address space from 0 to above 4 GB: zero and 4 GB up are refused, code, RAM and devices pass",
  pointer-check(),
)[What the check lets through, and what happens when the kernel then writes
  there. The order is the Pi's; QEMU's virt machine has its devices first.] <pointers>

The second column hides a trap. Started on its own, this program tries to change
a word of the kernel's code by itself. Started with an argument, it asks the
kernel to put a file's details there:

#listing(
  ```
  #include "libk/koraos.h"

  #define CODE 0x40000000  // kernel code, on QEMU's virt machine

  int main(int argc, char **argv) {
      (void)argv;
      if (argc == 1) {
          *(int *)CODE = 1;  // the program writes there itself
      }
      stat("sys:", (struct stat *)CODE);  // the kernel does it
      return 0;
  }
  ```,
)[Two ways to write where nobody may.]

The memory map makes code read-only for everybody, kernel included (chapter 6).
So both writes fail, but not alike:

#output(
  ```
  >>> !badptr
  [fault] badptr (pid 6, thread 6): data abort writing 0x40000000,
  pc 0x413561f0, ESR 0x9200004e: program ended
  >>> !badptr please

  *** Synchronous exception in EL1 (kernel fault) ***
    ESR=0x9600004e EC=0x25 FAR=0x40000000 ELR=0x400a7d60
  ```,
)

The first time, the fault is the program's: it ends, and the prompt comes back.
The second time, the kernel itself was writing. There is no one to hand that
fault to, so the machine stops. The same wrong address costs one program or the
whole computer, depending on who follows it.

=== Copy first, then look

There is a second way to be caught out, and it needs no wild pointer. A program
can have several threads, and while one is in a system call another may be
running on the next core, changing the very memory the kernel is reading. The
big kernel lock does not stop it, since it is not in the kernel.

Suppose the kernel checked a file's name in place and then used it: the name
could change in between. So it takes a copy, and checks and uses that. Paths go
through `copy_user_path()`, which copies about 4 KB at most and stops at the zero that
ends the name. A request made of several fields, like the one `spawn_std()` takes, is
copied whole in one line:

#listing(side: kernel,
  ```
  if (!uptr_ok((uint64_t)request, sizeof(*request))) {
      return -1;
  }
  struct kspawn_request r = *request;  // from here on, only r
  ```,
)[A copy before use. src/sys/syscall.c (the comment is ours)]

The rule costs a few dozen bytes of kernel stack and is worth following without
thinking: check the address, copy what is there, forget the address.

== Calls that wait

`getpid()` is over in an instant. `msleep(500)` is not, and it takes the big
kernel lock on its way in like any other call. If it kept the lock while it
slept, the whole system would sleep with it.

It does not. A task that has to wait marks itself as blocked, lets go of the
lock, and gives its core to somebody else. When its time comes it carries on
from the same line, and the first thing it does is take the lock again:

#drawing(
  alt: "Two programs on two cores: A calls msleep and drops the lock while asleep; B waits for the lock, then runs its call",
  timeline(
    (
      ([*Program A* \ core 0], (
        (2.2, "program", [A]),
        (2.4, "kernel", [msleep()]),
        (8.2, "asleep", [A sleeps, and core 0 runs another task]),
        (1.6, "kernel", [back]),
        (1.6, "program", [A]),
      )),
      ([*Program B* \ core 1], (
        (3.2, "program", [B]),
        (1.4, "waits", [waits]),
        (2.6, "kernel", [getpid()]),
        (8.8, "program", [B, with as many calls as it likes]),
      )),
    ),
    marks: ((4.6, [A lets go of the lock]),),
  ),
)[A call that sleeps holds the lock only at its two ends. Blue is time spent
  holding it, so no two blue boxes ever overlap.]

Program B had to wait for a moment, between its `svc` and its turn in the kernel.
That waiting is done here:

#listing(side: kernel,
  ```
  static void bkl_take(void) {
      uint64_t flags = irq_save();
      while (!spin_trylock(&bkl)) {
          asm volatile("msr daifclr, #2\n\tyield\n\t"
                       "msr daifset, #2" ::: "memory");
      }
      bkl_holder = current;
      irq_restore(flags);
  }
  ```,
)[Waiting for the lock, with the door open to interrupts. src/proc/task.c (its
  one long string cut in two)]

Each time the lock turns out to be taken, the core opens interrupts for an
instant before it tries again. An interrupt that has arrived meanwhile is
served then and there, however long the wait. That works because of a rule the whole
kernel keeps: *an interrupt handler never takes the big kernel lock*. If one did,
it could find itself waiting for the very task it had interrupted.

`read()`, `waitpid()`, `port_wait()`, `sig_wait()` and the others that wait all
go the same way. Waiting costs nothing but time, and only the waiter's.

=== Keeping the lock on purpose

One call does the opposite. After `forbid()` a program goes back to its own code
with the lock still in its hand, and until it calls `permit()` no other program
can make a system call. The name and the idea are the Amiga's. We tried it
in QEMU, with a thread on core 1 that calls `getpid()` in a loop, as fast as it can, while the
main program on core 0 forbids and then counts to sixty million. The number of
calls that core 1 completed in that time was zero.

There is one catch. If the program that called `forbid()` sleeps or waits, the
lock is let go like any other, and taken back when the program runs again. What
it was protecting may have changed in between.

It is a blunt tool, for reading a list in the kernel's memory that must not
change under your eyes. Chapter 13 shows when it is the right one.

== Calls that never come back

Some programs go into the kernel and are never seen again. `exit()` is meant to
do that. The other case is `kill()`, which has a problem to solve: the victim may
be running at that moment, on another core, with the registers of that core in
use. Nobody can stop it safely from outside.

So nobody does. `kill()` only leaves a mark on the victim's threads, and each
thread finds its own mark. It looks in two places. One is on the way
in, right after the lock is taken and before its request is looked at. The other is at the end, in
`sched_preempt_check()`, step 8 of our round trip, which every return from the
kernel passes. A thread that makes no calls at all still has its core's clock
tick a hundred times a second, and a tick comes back the same way. So a
condemned thread runs its own code for one more tick at most: ten milliseconds.

By step 8 the thread has already given the lock back, in step 7. To die it takes
it once more, because ending a thread changes the kernel's tables like any other
call. The lock is dropped for the last time by a task that will never run again.

== The other visitors

`el0_sync` is not for system calls alone. It is where the processor goes for
anything the running program itself brought about, and the kernel reads the
cause from a register, `esr_el1`. Six of its bits hold the class of the
exception:

#plain-table(
  columns: (52pt, 1fr, 1fr),
  fills: (program.pale,),
  ([Class], [What the program did], [What the kernel does]),
  [`0x15`], [`svc`: a system call], [`syscall_handle()`],
  [`0x07`], [A floating-point instruction, while the registers are not its
    own], [Gives it the registers and lets it try again],
  [The rest], [Something wrong: a bad address, an instruction that does not
    exist], [Runs the program's fault handler if it set one, or ends the program],
)

The middle row is a trick worth its own section (chapter 9). Saving 32 wide
registers at every switch is wasted on tasks that never use them, so the kernel
waits until one does. Interrupts have a slot of their own, `el0_irq`.
They arrive whether the program likes it or not, and take no lock.

== Two doors on the program's side

A program has two ways to reach `svc`, and you will meet both in the source.

*libk* has one small function for each call, all made by the same three-line
macro. That is the `getpid()` at the start of this chapter. A C program that
includes `libk/koraos.h` calls them by name.

*The C library* has a single function for all of them, which takes the number as
its first argument and has to move everything along by one register:

#listing(
  ```
  __syscall:
      mov x8, x0      // the number
      mov x0, x1      // and the arguments, each one down
      mov x1, x2
      mov x2, x3
      mov x3, x4
      svc #0
      ret
  ```,
)[One door for the whole library. user/libc/src/sys/syscall.S (the comments are
  ours)]

Four more instructions buy something valuable. With a single door, the library's
tests can put another one in its place: on a Mac or a PC, `__syscall()` is a C
function that pretends to be KoraOS. The C library is tested, files and all,
without starting KoraOS once.

== Add a call of your own

The best way to understand the path is to lay a new stone on it. We will add
`getcore()`, which tells a thread which of the four cores it is running on. A
program cannot find that out alone: the kernel gets there through `tpidr_el1`,
a register that EL0 may not read. KoraOS does not have this call (`task_info()`
gives the answer among many others), so it is yours to add. All the paths are
inside `kernel/`.

#steps(
  [*Take a number.* 76 is the last one in use. Add 77 to the kernel's list,
    `include/sys/syscall.h`:
    #snippet(side: kernel, ```
    #define SYS_getcore 77
    ```)],
  [*Do the work.* In `src/sys/syscall.c`, before `default:`
    #snippet(side: kernel, ```
    case SYS_getcore:
        ret = this_cpu()->id;
        break;
    ```)],
  [*Make the stub.* Programs have a list of numbers of their own,
    `user/libk/abi.h`, with names in capitals. Add `#define SYS_GETCORE 77`
    there, and one line to `user/libk/syscall.S`:
    #snippet(```
    SYSCALL getcore, SYS_GETCORE
    ```)],
  [*Tell C about it.* In `user/libk/koraos.h`, next to `getpid()`:
    #snippet(```
    int getcore(void);  /* the core the calling thread runs on */
    ```)],
)

That is a working system call, and there is still something missing. KoraOS
keeps these numbers in three files: the kernel, libk and the C library each have
their own. Three lists will not stay equal by good intentions, so a test
compares them:

#output(
  ```
  $ python3 tests/check-syscall-abi.py
  syscall ABI: FAILED
  SYS_GETCORE: kernel=77, libc=None
  user/tests/libk_host.c differs from syscall.S: missing=['getcore'], extra=[]
  user/tests/libk_host_rename.h does not rename ['getcore']
  ```,
  size: 8.2pt,
)

It is a to-do list. The C library's copy is `user/libc/src/internal/syscall_abi.h`.
The other two files are the stand-ins that let programs be tested on your own
computer. Copy what they do for `gettid` in each, and run the test again:

#output(
  ```
  syscall ABI: 64 syscall numbers/stubs and 7 open flags agree
  ```,
)

Now a program to use it. It asks once from its main thread, then starts a thread
on each core and lets every one of them answer:

#listing(
  ```
  #include "libk/koraos.h"

  static long whereami(void *arg) {
      (void)arg;
      return getcore();
  }

  int main(void) {
      printf("main runs on core %d\n", getcore());
      for (int core = 0; core < 4; core++) {
          long answer = -1;
          int tid = thread_create(whereami, NULL, core);
          thread_join(tid, &answer);
          printf("thread %d ran on core %ld\n", tid, answer);
      }
      return 0;
  }
  ```,
)[Four threads, four answers. tests/user/cores.c]

Save it as `tests/user/cores.c` and add `cores` to the list of names in
`tests/user/probes.cmake`. Then, from the `kora` directory, `./build.sh --run`
builds the system with your call in it. At the prompt, type `!cores`:

#drawing(
  alt: "KoraOS's screen: main runs on core 0, and threads 7 to 10 ran on cores 0 to 3",
  box(stroke: 0.75pt + rule-grey, image("images/getcore.png", width: 100%)),
)[A system call that did not exist an hour ago.]

== What to remember

- A system call is one instruction, `svc #0`, with the call's number in `x8`. The
  kernel answers in `x0`, by writing to the trap frame.
- The big kernel lock is held from the door in to the door out, and never while
  a task sleeps.
- `-1` means it failed. Why is for the C library to work out.
- The pointer check stops accidents, not a determined program. KoraOS trusts its
  programs because they are yours.

#try-it(
  [Call number 200 with an `svc` of your own, in a few lines of inline assembly.
    What comes back, and which line of @dispatcher sent it?],
  [Give `getcore()` a sister that returns `this_cpu()->ticks`, the clock ticks
    its core has counted. Start a thread on each core and compare. Why are the
    four numbers not the same?],
  [Follow `stat()` through `src/sys/syscall.c`. How many times does it check an
    address, and what does it copy?],
)
