// The internals' look and the parts its pages are made of. In every figure
// amber is a program and blue the kernel.

#import "../shared/book.typ": *

#let ink = rgb("#1B1D2B")
#let navy = rgb("#17233F")
#let grey = rgb("#4F566B")
#let rule-grey = rgb("#C9CFDD")

#let kernel = (
  strong: rgb("#2B4C9B"),
  bright: rgb("#5E86DE"),
  pale: rgb("#E6ECF8"),
  text: rgb("#2B4C9B"),
)
#let program = (
  strong: rgb("#C9761A"),
  bright: rgb("#F0A63A"),
  pale: rgb("#FDEFD9"),
  text: rgb("#7A3F00"),
)

#let margin = (inside: 48pt, outside: 39pt, top: 33pt, bottom: 45pt)

#let footer(chapter) = n => {
  set text(font: sans, size: 9.4pt, fill: grey)
  let number = text(weight: 700, fill: navy)[#n]
  let (edge, dx, parts) = if calc.even(n) {
    (left, margin.outside, (number, [KoraOS Internals]))
  } else {
    (right, -margin.outside, (chapter, number))
  }
  place(bottom + edge, dx: dx, dy: -24pt, stack(dir: ltr, spacing: 10.5pt, ..parts))
}

#let internals(chapter: none, number: 1, first-page: 1, body) = {
  show: book.with(
    title: [KoraOS Internals],
    trim: (7in, 10in),
    margin: margin,
    first-page: first-page,
    footer: footer(chapter),
  )
  set text(font: serif, size: 10.5pt, fill: ink)
  set par(leading: line-height(15.75pt), spacing: line-height(15.75pt) + 9.75pt)
  set block(spacing: 13pt)
  show strong: set text(..semibold(serif))
  show raw.where(block: false): set text(size: 0.9em)

  show heading: set text(font: sans, weight: 700, fill: navy)
  show heading.where(level: 2): set text(size: 14.25pt)
  show heading.where(level: 2): set block(above: 15pt, below: 12pt)

  // Figures and listings are numbered within their chapter: 11.1, 11.2.
  set figure(numbering: n => [#number.#n], gap: 7pt)
  show figure: set align(left)
  show figure.caption: it => {
    set align(left)
    set text(font: sans, size: 9.4pt, fill: grey)
    set par(leading: line-height(12.75pt))
    text(weight: 700, fill: navy)[#it.supplement #context it.counter.display(it.numbering)]
    [ ]
    it.body
  }
  body
}

// The band at the top of a chapter's first page.
#let chapter-opener(part, number, title) = {
  let height = 138pt - margin.top
  block(width: 100%, height: height, fill: navy, outset: (x: off, top: off), below: 0pt, {
    place(dy: 12pt, text(font: sans, size: 10.5pt, fill: rgb("#C7D3F0"), part))
    place(dy: 31pt, {
      show heading: set text(size: 33pt, fill: white, tracking: -0.6pt)
      heading(level: 1, title)
    })
    place(right, dy: -2.5pt, text(size: 78pt, fill: kernel.bright, ..medium(mono))[#number])
    // Amber for the first third of the page, blue for the rest.
    let third = 7in / 3 - margin.outside
    place(dy: height, rect(width: third, height: 6pt, fill: program.bright, outset: (left: off)))
    place(dx: third, dy: height, rect(width: 100% - third, height: 6pt, fill: kernel.bright, outset: (right: off)))
  })
  v(22pt)
}

// Rows are (fill, cells); `header` names the columns.
#let registers(columns: auto, header, ..rows) = {
  set text(font: sans, size: 10.1pt)
  show table.cell.where(x: 0): set text(..semibold(mono))
  show table.cell.where(y: 0): set text(font: sans, weight: 700, fill: grey)
  let filled = rows.pos()
  table(
    columns: columns,
    inset: (x: 7.5pt, y: 6.6pt),
    stroke: (x, y) => if y == 0 { (bottom: 1.5pt + navy) } else { (bottom: 0.75pt + rule-grey) },
    fill: (x, y) => if y > 0 { filled.at(y - 1).at(0) },
    table.header(..header),
    ..filled.map(row => row.at(1)).flatten(),
  )
}

#let drawing(body, alt: none, caption) = figure(
  kind: "drawing",
  supplement: [Figure],
  alt: alt,
  caption: caption,
  body,
)

// An excerpt: labels in bold, comments in amber.
#let listing(source, caption) = figure(
  kind: "listing",
  supplement: [Listing],
  caption: caption,
  block(width: 100%, fill: program.pale, inset: (x: 12pt, y: 11pt), {
    set align(left)
    set text(size: 9.75pt)
    set par(leading: line-height(15pt))
    show raw.line: it => {
      let comment = it.text.position("//")
      if it.text.ends-with(":") {
        text(..semibold(mono), it.text)
      } else if comment != none {
        it.text.slice(0, comment)
        text(fill: rgb("#8A4700"), it.text.slice(comment))
      } else { it.body }
    }
    source
  }),
)

// What was decided, what it gains and what it costs.
#let design-decision(title, gain: none, cost: none) = block(
  width: 100%,
  stroke: 1.5pt + kernel.strong,
  {
    set text(font: sans, size: 9.75pt)
    set par(leading: line-height(13.9pt))
    show strong: set text(font: sans, weight: 700)
    block(width: 100%, fill: kernel.strong, inset: (x: 11pt, y: 6.5pt), below: 0pt, text(
      size: 10.5pt,
      fill: white,
      ..semibold(sans),
    )[Design decision: #title])
    block(inset: (x: 11pt, top: 9.5pt, bottom: 11pt), above: 0pt, grid(
      columns: (1fr, 1fr),
      column-gutter: 13.5pt,
      [*What we gain.* #gain], [*What we give up.* #cost],
    ))
  },
)
