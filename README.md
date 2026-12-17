# The KoraOS books

Two books about [KoraOS](https://koraos.org), an operating system for the
Raspberry Pi in the spirit of the home computers:

- **The user guide**: the book in the box. Switching on, KoraCLI, programming
  in Python, BASIC and C, graphics, games, and the machines of the 1980s in
  the emulators.
- **KoraOS Internals**: how the system works and why it was built that way,
  from power-on to a system call and back.

Both are at the planning stage: [plan.md](plan.md) has the outlines, with what
can be written today and what waits for KoraOS. So far there is a draft of one
chapter of the internals, system calls, and a sample spread of the guide.

KoraOS itself is in [kora-os/kora](https://github.com/kora-os/kora).

## Build

The books are written in [Typst](https://typst.app) (0.15 or later; on a Mac,
`brew install typst`). The fonts are in the repository.

```sh
./build.sh
```

This writes two PDFs of each to `build/`: `wheel-art.pdf` and
`system-calls.pdf` at the book's size, and the same with `-print` in the name,
which add the 0.125 in of bleed that Amazon KDP asks for.

## Layout

| Path | What |
| --- | --- |
| `guide/` | The user guide: its look (`style.typ`), pages, and pictures |
| `guide/listings/` | The programs it prints, as files that run on KoraOS |
| `internals/` | KoraOS Internals: its look, figures and pages |
| `shared/` | What both use: the page, its bleed, and the fonts |

## Licences

| What | Licence |
| --- | --- |
| Text and figures | [CC BY-SA 4.0](LICENSE) |
| Programs to type in (`guide/listings/`) | [MIT](LICENSES/MIT.txt) |
| Excerpts from KoraOS | [GPL-3.0-or-later](LICENSES/GPL-3.0-or-later.txt), as in their repositories |
| Fonts (`shared/fonts/`) | SIL Open Font License 1.1: [IBM Plex](shared/fonts/IBMPlex-OFL.txt), [Bricolage Grotesque](shared/fonts/BricolageGrotesque-OFL.txt) |
| The KoraOS name and logo, and the books' covers | Not licensed: all rights reserved |

You may copy, change, print and sell the books, with credit and under the same
licence, but not under the KoraOS name, logo or covers as if they were ours.

## Contributing

Corrections and ideas are welcome as issues and pull requests. By opening a
pull request you agree that your contribution is under the licences above, and
that it may appear in the printed and electronic editions we sell.
