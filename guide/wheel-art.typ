#import "style.typ": *
#import "wheel.typ": tile, wheel-in-ring

#show: guide.with(part: [Part 3: Python], project: [Wheel art], first-page: 62)

#let (setup, definition, calls) = program(read("listings/wheel-art.py"))
#let (first, second, third) = calls.split("\n")

#project-opener(
  [Wheel art],
  picture: image("images/wheel-art.png", alt: "Three wheel drawings, red, cyan and yellow, on KoraOS's canvas"),
  uses: ([functions], [a for loop], [sine and cosine], [the canvas]),
)[
  Roll a small wheel around the inside of a ring, with a pen stuck in it, and
  the pen draws flowers. Nine lines of Python do the rolling for you.
]

== How the pen moves

#grid(
  columns: (210pt, 1fr),
  column-gutter: 21pt,
  align: horizon,
  wheel-in-ring(),
  stack(
    spacing: 14pt,
    key("R", blue)[The ring][Its radius. A bigger ring makes a bigger drawing.],
    key("r", yellow, on: ink)[The wheel][Its radius. It rolls around the ring without slipping.],
    key("d", coral)[The pen][How far it sits from the middle of the wheel.],
    [The wheel travels around the ring one way and spins the other. Add the
      two movements and you get the pen's place.],
  ),
)

#step[Open the canvas]

#grid(
  columns: (247.5pt, 1fr),
  column-gutter: 18pt,
  code(setup),
  [
    #set par(leading: line-height(16.5pt))
    Press *F3* for Python and type these two lines. `mode` opens a screen for
    drawing, 512 pixels wide and 384 high. Press any key to come back.
  ],
)

#pagebreak()

#step[Teach Python to draw it]

#lettered-code(definition, (
  (1, [A new word for Python, *spiro*, with five numbers to choose.]),
  (4, [120 small steps for each trip round the ring.]),
  (6, [The pen's place: the wheel's middle, plus the pen's.]),
  (8, [A short line from the last place to this one.]),
))

#tip[*Don't type the spaces.* KoraCLI adds them. After the last line, press
  Enter twice.]

#step[Run it]

#grid(
  columns: (auto, 1fr),
  column-gutter: 22.5pt,
  call-figure(first, (
    ("R", [ring], blue, white),
    ("r", [wheel], yellow, ink),
    ("d", [pen], coral, white),
    ("c", [colour], white, ink),
    ("turns", [trips round], white, ink),
  )),
  stack(
    spacing: 7.5pt,
    text(size: 10.9pt, weight: 700)[Then add two more on top],
    colour-line(rgb("#55FFFF"), second),
    colour-line(rgb("#FFFF55"), third),
  ),
)

#v(1fr)

#your-turn([Now move the pen], aside: [spiro(150, 45, #text(fill: deep-red, ..semibold(mono))[d], 14, 3)])[
  #grid(
    columns: (1fr,) * 4,
    column-gutter: 12pt,
    tile(150, 45, 10, 3)[near the middle],
    tile(150, 45, 25, 3)[halfway out],
    tile(150, 45, 45, 3)[on the rim],
    tile(150, 45, 70, 3)[past the rim],
  )
  #v(2pt)
  *Your turn.* Change `r` to 40 or 50. Why do some drawings close after one
  trip, and others need many? Page 64 has the answer.
]
