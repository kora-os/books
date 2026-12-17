# The KoraOS books: plan

Two books, planned now and written as KoraOS gets there:

- **The user guide** (working title: *KoraOS: The User Guide*): the book in
  the box of a home computer that runs KoraOS. For a curious beginner from
  about 10 years old, and for the adult who misses their Commodore 64.
- **The internals** (*KoraOS Internals*): how the system works and why it was
  built that way. For someone who can read C and wants to understand a whole
  computer.

Written so far: a sample spread of the guide, [wheel art](guide/wheel-art.typ),
and a draft chapter of the internals, [system calls](internals/system-calls.typ).
`./build.sh` makes their PDFs.

Each chapter says whether KoraOS is ready for it:

- **ready**: it can be written today
- **partly**: something in it is still missing
- **M14** and so on: waits for that milestone of the [roadmap](https://github.com/kora-os/kora/blob/main/project_doc/roadmap.md)

## Book 1: the user guide

About 240 pages, 8 x 10 in. One colour for each part, so that the language
you are in shows on the edge of the page.

### Part 1: Switch on

| Chapter | Topics | Status |
|---|---|---|
| 1. Your computer | What each port is for, what you need, the first start | partly: an SD image to download |
| 2. The screen and the keys | The bars, the function keys, help with F1, stopping a program | ready |
| 3. Ten minutes of fun | One line each: a sum, a circle, a tune, a Spectrum | ready |

### Part 2: Finding your way

| Chapter | Topics | Status |
|---|---|---|
| 4. One prompt, four modes | Python, two BASICs, OS commands, borrowing a line from another mode | ready |
| 5. Files and disks | Volumes, assigns, paths, saving, USB drives | partly: cards are read-only, M13.3 |
| 6. Commands that work together | Pipes, background jobs, objects from commands | ready |
| 7. Make it yours | Fonts, screen size, the startup file, the editor | ready |

### Part 3: Python

| Chapter | Topics | Status |
|---|---|---|
| 8. First words | Values, names, `print` and `input`, reading an error message | ready |
| 9. Choices and loops | `if`, `while`, `for`; project: guess the number | ready |
| 10. Your own words | Functions, lists, dictionaries; project: hangman | ready |
| 11. Drawing | The canvas, coordinates, shapes; project: wheel art (the sample pages) | ready |
| 12. Colour | The palette, changing colours already on screen; project: a sunset that moves | ready |
| 13. Sound | Notes, voices, noise; project: a piano on the keyboard | ready |
| 14. The mouse | Position and buttons; project: a paint program | ready |

### Part 4: BASIC

| Chapter | Topics | Status |
|---|---|---|
| 15. Line by line | Why lines have numbers, `LIST`, `RUN`, `SAVE`; the two dialects | ready |
| 16. Classic BASIC | `GOTO` and `GOSUB`, `DRAW`, `PAINT`, `SOUND`; project: string art | ready |
| 17. BBC BASIC | Procedures, `GCOL`, graphics units, `SOUND`; project: sunburst | ready |
| 18. Listings to type in | Six short programs, as in the magazines, each with "what to change" | ready |
| 19. Mixing languages | Shared variables, calling Python from BASIC | ready |

### Part 5: Games

| Chapter | Topics | Status |
|---|---|---|
| 20. How a game works | The loop, input, one frame at a time; a bat and ball game | partly: smooth frames, M13.2 |
| 21. Sprites and layers | Sprites, tiles, scrolling, collisions | M14 |
| 22. Three games, step by step | A maze, a shooter, a platform game | M14 |
| 23. The third dimension | A spinning cube, then a textured one | M14, faster with M16 |

### Part 6: C

| Chapter | Topics | Status |
|---|---|---|
| 24. Hello, C | `cc`, types, functions, compiler errors | M15 |
| 25. Memory by hand | Arrays, pointers, what happens when one is wrong | M15 |
| 26. A fast game | Chapter 22's shooter in C, beside the Python one | M14, M15 |

### Part 7: The machines of the 1980s

| Chapter | Topics | Status |
|---|---|---|
| 27. The ZX Spectrum | Its keyboard (a full-page picture), a program, tapes and snapshots | ready |
| 28. The Commodore 64 | Open ROMs, a program, disks and cartridges | ready |
| 29. Adding ROMs and games | Where files go, formats, what you may legally use | ready |
| 30. More machines | MSX, BBC Master, Amiga and others as they arrive | a wish |

### Part 8: Under the bonnet

| Chapter | Topics | Status |
|---|---|---|
| 31. PEEK and POKE | What memory is, looking around, crashing the machine safely | ready |
| 32. Lights and buttons | GPIO: an LED, a button; project: traffic lights | ready |

**At the back:** keys on one page, a reference card for each language, the
palette printed in colour with its numbers, error messages and what to do, a
glossary, an index.

### A page's parts

- **Project spread**: the result first, then a drawing of the idea, then
  numbered steps. Every project ends with something to change.
- **Lettered notes** beside a listing instead of comments inside it: what you
  type stays short.
- **Yellow** always means "your turn", and one kind of box holds tips.

## Book 2: the internals

About 360 pages, 7 x 10 in. Amber is a program and blue the kernel in every
figure.

### Part 1: The idea

| Chapter | Topics | Status |
|---|---|---|
| 1. Why another operating system | Home computers, the user/developer, what KoraOS will not do | ready |
| 2. The hardware | Pi 3, Pi 4 and QEMU's virt; AArch64 in ten pages | ready |
| 3. The system on one page | Kernel, userland, KoraCLI, emulators, and who calls whom | ready |

### Part 2: Waking up

| Chapter | Topics | Status |
|---|---|---|
| 4. From power-on to `kernel_main` | Firmware, EL2/EL3 to EL1, the device tree | ready |
| 5. Exceptions and interrupts | Vectors, the trap frame, three interrupt controllers | ready |
| 6. One flat map | The MMU without protection, why code is read-only, PXN | ready |
| 7. Handing out memory | The frame pool, low memory, the kernel heap, DMA | ready |

### Part 3: Running programs

| Chapter | Topics | Status |
|---|---|---|
| 8. Loading a program | ELF, position-independent code, relocations, `argv` | ready |
| 9. Tasks and switching | Kernel stacks, `cpu_switch`, lazy floating point | ready |
| 10. Scheduling | Time slices, sleeping, placement on cores | ready |
| 11. System calls | The round trip (the sample pages), checking pointers, adding one | ready |
| 12. Four cores | Starting them, per-core data, interrupts between cores | ready |
| 13. Locks | The big kernel lock, spinlocks, `forbid` and `permit` | ready |
| 14. Threads and jobs | Processes and threads, mutexes, the job queue | ready |
| 15. Messages and signals | Ports, replies, waiting for several things at once | ready |
| 16. When it goes wrong | Faults a program can catch, kill, panic | ready |

### Part 4: Storage

| Chapter | Topics | Status |
|---|---|---|
| 17. Blocks | Ramdisk, SD, USB and VirtIO behind one interface | ready |
| 18. FAT32 | Clusters, long names, the sector cache, writing safely | ready |
| 19. Volumes and assigns | `name:path`, the Amiga's idea and where ours differs | ready |

### Part 5: Devices

| Chapter | Topics | Status |
|---|---|---|
| 20. USB and Circle | Borrowing a C++ stack, shims, keeping interrupts on core 0 | partly: hotplug, M11 |
| 21. From a key to a letter | HID reports, the input queue, focus, the line editor | ready |
| 22. The display | Mailbox, framebuffer, EDID, flipping two buffers | partly: M13.2 |
| 23. Sound | The synthesizer, DMA, the jack and HDMI | ready |

### Part 6: Userland

| Chapter | Topics | Status |
|---|---|---|
| 24. A small C library | Why not a port, one door to the kernel, `malloc` | ready |
| 25. A terminal in a library | Escape codes, cells, fonts, rendering | ready |
| 26. Screens | The screen manager, scaling, surviving its crash | ready |
| 27. The graphics library | Indexed screens, sprites, the CPU renderer | M14 |

### Part 7: KoraCLI

| Chapter | Topics | Status |
|---|---|---|
| 28. MicroPython on KoraOS | The port, its C modules, garbage collection | ready |
| 29. One prompt, four languages | Modes, shared variables, objects from commands | ready |
| 30. BASIC that becomes Python | The transpiler, line by line | ready |
| 31. Pipes and jobs | Pipelines across cores, output above the prompt | ready |

### Part 8: Guests and new muscles

| Chapter | Topics | Status |
|---|---|---|
| 32. The emulators | Two cores ported two ways, ROMs, sound and timing | ready |
| 33. A compiler on board | TinyCC, relocations, the SDK on the card | M15 |
| 34. The GPU | Two GPUs, checking against Mesa and the CPU renderer | M16 |

### Part 9: Working on KoraOS

| Chapter | Topics | Status |
|---|---|---|
| 35. Build it | Repositories, the SDK, images | ready |
| 36. Test it | Host tests, QEMU driven like a person, the debug console | ready |
| 37. Change it | One feature from idea to pull request, across repositories | ready |

**At the back:** every system call, the memory maps, the trap frame, limits
and constants, credits and licences, an index.

### A page's parts

- **Design decision** boxes: what we gain, what we give up. They can be read
  on their own, as a history of the system.
- **Round-trip figures**: numbered steps across the program and the kernel,
  with the real function names.
- **Every listing names its file**, and the book names the release it
  describes.

## What KoraOS needs first

Of the gaps above, three stop the user guide from being the book in the box:

1. **Saving on a Pi** (M13.3). `SAVE` fails on a card today, and a home
   computer that forgets your program is no home computer.
2. **An image to download.** Today a card means cloning and building.
3. **The graphics library** (M14), for the games part.

The internals book has no such blocker: 32 of its 37 chapters describe what
is already merged (22 of the guide's 32 do). It also goes out of date
whenever the kernel changes, so each edition is tied to a release.

## Printing on KDP

Prices are Amazon.co.uk's for paperbacks, from KDP's help pages on
2026-12-16. Both sizes count as "large", so the size changes nothing: the ink
and the number of pages do. The lowest price is the printing cost divided by
the 60% royalty rate.

| Book | Ink | Printing | Lowest list price |
|---|---|---|---|
| User guide, 240 pages | Premium colour | £15.20 | £25.34 |
| User guide, 240 pages | Standard colour | £7.33 | £12.22 |
| Internals, 360 pages | Premium colour | £22.38 | £37.30 |
| Internals, 360 pages | Standard colour | £10.57 | £17.62 |

- **Standard colour** is the choice (2026-12-17): premium doubles the price.
  The large flat areas of the user guide are what to look at in the sample.
- **One sample copy, when a book is ready to submit.** Until then, pages are
  read on screen and on a colour laser printer: `build/*.pdf` at "actual size"
  on A4.
- 8 x 10 in exists only as a paperback. 7 x 10 in can also be a hardcover, in
  premium colour.
- Colour that runs off the page needs 0.125 in of bleed. The inside margin is
  at least 0.5 in from 151 pages and 0.625 in from 301.
- KDP accepts a book that is also free on the web if its copyright owner
  publishes it. Leave the Kindle edition out of KDP Select, which wants it
  exclusive to Amazon.
- KDP asks the publisher to declare text, pictures and translations made with
  AI, even when heavily edited afterwards. Decide early how the books are
  written.

## Repository and licences

One repository, this one: `guide/`, `internals/` and `shared/` (type,
colours, figures). Not a submodule of kora: it changes at its own pace and
names the KoraOS release it describes.

| What | Licence |
|---|---|
| Text and figures | CC BY-SA 4.0 |
| Programs to type in | MIT, so that readers can do as they like with them |
| Excerpts from KoraOS | GPL-3.0-or-later, as in their repositories |
| The name, logo and covers | Not licensed |

- CC BY-SA lets anyone print and sell the book too, with credit and under the
  same licence. CC BY-NC-SA would forbid that, but it is not an open licence.
- Contributors agree to the licence and to the KDP edition when they open a
  pull request.
- Text from the guide and the kernel's documents is GPL today. Its author can
  relicense it; one commit in the kernel's documents is another contributor's
  and needs their agreement if its text is used.
- No pictures of commercial games (Manic Miner, Jetpac, Wonder Boy and the
  others on the site): use our own programs. The same goes for names that are
  trademarks, "Spirograph" among them. Check the Raspberry Pi trademark rules
  before that name goes on a cover.

**Tools.** Typst: plain text that reviews well in a pull request, real page
layout, a free program. The two sample spreads are built with it, bleed
included. Affinity gives a designer more freedom, but its files cannot be
reviewed or built in CI.

**Listings are tested.** Each program in the guide is a file, typed into
KoraOS in QEMU by `scripts/screenshots.py`, which takes its picture too. A
listing that stops working fails CI.

## First steps

1. Write one whole chapter of each, system calls first, then wheel art, and
   settle the voice and the look on them.
2. Write the chapters marked ready, the internals first. Each is a pull
   request to review.
3. Write the rest as KoraOS gets there, submit the books, and order a sample.
