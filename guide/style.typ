// The user guide's look and the parts its pages are made of.

#import "../shared/book.typ": *

#let ink = rgb("#1B1D2B")
#let blue = rgb("#2447C6")
#let deep-blue = rgb("#16307F")
#let pale-blue = rgb("#EAEFFD")
#let yellow = rgb("#FFC72C")
#let pale-yellow = rgb("#FFF3CC")
#let coral = rgb("#D63A2C")
#let deep-red = rgb("#A3231A")
#let teal = rgb("#0B7A72")
#let screen = rgb("#14162A")
#let grey = rgb("#555A70")

#let margin = (inside: 48pt, outside: 42pt, top: 34.5pt, bottom: 52.5pt)

// The number on the outside edge, with the part on the left page and the
// project on the right one.
#let footer(part, project) = n => {
  let left-page = calc.even(n)
  let edge = if left-page { left } else { right }
  let number = box(
    width: 42pt,
    height: 22.5pt,
    fill: blue,
    outset: if left-page { (left: off) } else { (right: off) },
    align(center + horizon, text(fill: white, size: 11.25pt, weight: 700)[#n]),
  )
  let label = text(size: 9.4pt, fill: grey, if left-page { part } else { project })
  place(bottom + edge, dy: -19.5pt, grid(
    columns: 2,
    gutter: 10.5pt,
    align: horizon,
    ..if left-page { (number, label) } else { (label, number) },
  ))
}

#let guide(part: none, project: none, first-page: 1, body) = {
  show: book.with(
    title: [KoraOS: The User Guide],
    trim: (8in, 10in),
    margin: margin,
    first-page: first-page,
    footer: footer(part, project),
  )
  set text(font: sans, size: 11.25pt, fill: ink)
  set par(leading: line-height(15.75pt), spacing: line-height(15.75pt))
  set block(spacing: 9pt)
  set raw(theme: "code.tmTheme")
  show raw.where(block: false): set text(fill: blue, size: 0.93em)
  show heading: set text(font: display, weight: 800)
  show heading: set block(spacing: 0pt)
  show heading.where(level: 1): set text(size: 49.5pt, tracking: -1.1pt)
  show heading.where(level: 2): set text(size: 19.5pt)
  show heading.where(level: 3): set text(size: 18pt)
  body
}

// A program printed in the book is a file in listings/, so that it can be
// run as it is printed. Blank lines divide it into the parts of its project.
#let program(source) = source.trim().split("\n\n")

// ------------------------------------------------------------------ opening

#let stairs() = {
  let side = 12pt
  let cells = (
    (0, 0, yellow), (1, 0, yellow), (2, 0, coral), (4, 0, yellow),
    (0, 1, coral), (1, 1, yellow), (3, 1, teal),
    (0, 2, yellow), (2, 2, yellow),
    (0, 3, teal),
  )
  for (x, y, colour) in cells {
    // The first column runs off the page.
    let outset = if x == 0 { (left: off) } else { (:) }
    place(dx: x * side, dy: y * side, rect(width: side, height: side, fill: colour, outset: outset))
  }
}

// The top of a project's left page: what it is, what it makes, what it uses.
#let project-opener(kind: [Python project], title, picture: none, uses: (), body) = {
  let height = 234pt - margin.top
  block(width: 100%, height: height, fill: blue, outset: (x: off, top: off), below: 0pt, {
    set text(fill: white)
    place(dy: 13.5pt, block(width: 231pt, {
      block(below: 10.5pt, text(size: 10.5pt, fill: yellow, ..semibold(sans), kind))
      heading(level: 1, title)
      v(16.5pt)
      set text(size: 13.5pt)
      set par(leading: line-height(20.25pt))
      body
    }))
    place(dx: 249pt, dy: 25.5pt - margin.top, block(
      width: 243pt,
      height: 187.5pt,
      inset: 9pt,
      radius: 9pt,
      fill: screen,
      block(radius: 3pt, clip: true, width: 225pt, picture),
    ))
    place(dx: -margin.outside, dy: height, stairs())
  })
  v(7.5pt)
  pad(left: 30pt, {
    let chip(it) = box(
      fill: pale-blue,
      inset: (x: 8.25pt, y: 5.25pt),
      text(size: 10.5pt, fill: deep-blue, ..semibold(sans), it),
    )
    grid(
      columns: uses.len() + 1,
      column-gutter: (9pt,) + (6pt,) * (uses.len() - 1),
      align: horizon,
      text(size: 10.5pt, weight: 700)[You will use],
      ..uses.map(chip),
    )
  })
  v(10.5pt)
}

// -------------------------------------------------------------------- parts

#let step-counter = counter("step")

#let step(title) = {
  step-counter.step()
  block(above: 12pt, below: 9pt, grid(
    columns: 2,
    column-gutter: 9pt,
    align: horizon,
    box(width: 25.5pt, height: 25.5pt, fill: yellow, align(center + horizon, text(
      font: display,
      weight: 800,
      size: 15pt,
      context step-counter.display(),
    ))),
    heading(level: 3, title),
  ))
}

#let code(source, size: 10.9pt, width: 100%) = block(
  width: width,
  fill: pale-blue,
  inset: (x: 12pt, y: 13pt),
  {
    set text(size: size)
    set par(leading: line-height(17.25pt))
    raw(source, lang: "python", block: true)
  },
)

#let letter(n) = box(
  width: 15pt,
  height: 15pt,
  radius: 7.5pt,
  fill: blue,
  align(center + horizon, text(font: sans, size: 9.4pt, weight: 700, fill: white, numbering("A", n))),
)

// A listing with letters beside some of its lines and a note for each:
// `notes` are (line, note) pairs.
#let lettered-code(source, notes) = {
  let marks = notes.map(note => note.at(0))
  show raw.line: it => {
    let n = marks.position(line => line == it.number)
    // In a box of no size at the baseline, so that the line keeps its height.
    if n != none { box(width: 0pt, height: 0pt, place(dx: -22.5pt, dy: -7.5pt - 0.36em, letter(n + 1))) }
    it.body
  }
  grid(
    columns: (357pt, 1fr),
    column-gutter: 12pt,
    block(width: 100%, fill: pale-blue, inset: (left: 30pt, right: 7.5pt, y: 17.5pt), {
      set text(size: 9.45pt)
      set par(leading: line-height(17.25pt))
      raw(source, lang: "python", block: true)
    }),
    {
      set text(size: 10.1pt)
      set par(leading: line-height(13.5pt))
      stack(spacing: 10pt, ..notes.enumerate().map(((i, note)) => grid(
        columns: (15pt, 1fr),
        column-gutter: 6pt,
        letter(i + 1), pad(top: 2pt, note.at(1)),
      )))
    },
  )
}

#let tip(body) = block(
  width: 100%,
  fill: pale-yellow,
  inset: (x: 12pt, y: 11pt),
  text(size: 10.9pt, body),
)

// A letter in a coloured square, the same colour as in the figure.
#let key(name, colour, title, body, on: white) = grid(
  columns: (21pt, 1fr),
  column-gutter: 9pt,
  align: top,
  box(width: 21pt, height: 21pt, fill: colour, align(center + horizon, text(
    font: semibold(mono).font,
    weight: 600,
    size: 12pt,
    fill: on,
    name,
  ))),
  pad(top: 2pt)[*#title* \ #body],
)

// A call with each argument in a box and its meaning below. `arguments` are
// (name, meaning, fill, text colour); the values come from the program.
#let call-figure(call, arguments) = {
  let (name, values) = call.trim(")").split("(")
  set text(size: 15.75pt, ..semibold(mono))
  let cell(value, (parameter, meaning, colour, on)) = {
    set align(center)
    box(
      height: 28.5pt,
      width: calc.max(34.5pt, 10pt + value.len() * 9.6pt + 2pt),
      fill: colour,
      stroke: if colour == white { (paint: ink, thickness: 1.5pt) },
      align(center + horizon, text(fill: on, value)),
    )
    v(4pt, weak: true)
    set text(size: 9.4pt)
    set par(leading: line-height(12pt))
    parameter
    linebreak()
    text(font: sans, weight: 400, meaning)
  }
  grid(
    columns: arguments.len() + 2,
    column-gutter: 5.25pt,
    box(height: 28.5pt, align(horizon, name + "(")),
    ..values.split(", ").zip(arguments).map(((value, argument)) => cell(value, argument)),
    box(height: 28.5pt, align(horizon, ")")),
  )
}

// A line to type with the colour it draws in.
#let colour-line(colour, source) = grid(
  columns: 2,
  column-gutter: 6.75pt,
  align: horizon,
  rect(width: 10.5pt, height: 10.5pt, fill: colour, stroke: 1.1pt + ink),
  text(font: mono, size: 10.5pt, source),
)

// Yellow across the page always means "your turn".
#let your-turn(title, aside: none, body) = block(
  width: 100%,
  fill: yellow,
  outset: (x: off),
  inset: (top: 13.5pt, bottom: 14pt),
  {
    set text(size: 10.9pt)
    block(below: 9pt, grid(
      columns: 2,
      column-gutter: 10.5pt,
      align: bottom,
      heading(level: 3, title),
      pad(bottom: 1.2pt, text(font: mono, size: 10.9pt, aside)),
    ))
    body
  },
)
