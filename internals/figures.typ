// Figures drawn from data, so that the next chapter can use them too.

#import "style.typ": *

#let arrow(start, end, colour: navy) = {
  let (dx, dy) = (end.at(0) - start.at(0), end.at(1) - start.at(1))
  let length = calc.sqrt(dx.pt() * dx.pt() + dy.pt() * dy.pt())
  let (ux, uy) = (dx.pt() / length, dy.pt() / length)
  let (head, half) = (7pt, 3.5pt)
  let base = (end.at(0) - ux * head, end.at(1) - uy * head)
  place(line(start: start, end: base, stroke: 1.5pt + colour))
  place(polygon(
    fill: colour,
    end,
    (base.at(0) - uy * half, base.at(1) + ux * half),
    (base.at(0) + uy * half, base.at(1) - ux * half),
  ))
}

// A trip from a program into the kernel and back. `leave` and `back` are the
// program's two steps and `steps` the kernel's, each (name, note); `held` is
// (first, last, label), the kernel's steps that hold a lock, by the numbers
// printed on them.
#let round-trip(leave: none, steps: (), back: none, waiting: none, held: none) = {
  let pitch = 45pt
  let card = 33pt
  let first-y = 30pt
  let height = first-y + steps.len() * pitch
  let program-card = (x: 7.5pt, width: 114pt)
  let kernel-card = (x: 166.5pt, width: 184.5pt)
  let last-y = first-y + (steps.len() - 1) * pitch

  let step(number, (name, note), where, y, side) = place(dx: where.x, dy: y, box(
    width: where.width,
    height: card,
    fill: white,
    stroke: 1.1pt + side.strong,
    inset: (x: 7.5pt),
    align(horizon, grid(
      columns: (15pt, 1fr),
      column-gutter: 4.5pt,
      align: horizon,
      text(size: 11.25pt, fill: if side == program { rgb("#B35C00") } else { side.text }, ..semibold(mono))[#number],
      {
        set par(leading: line-height(12.75pt))
        text(..semibold(mono), name)
        linebreak()
        note
      },
    )),
  ))
  let label(x, side, body) = place(dx: x, dy: 10pt, text(size: 9.75pt, weight: 700, fill: side.text, body))

  block(width: 100%, height: height, {
    set align(left + top)
    set text(font: sans, size: 9.4pt)
    place(rect(width: 129pt, height: 100%, fill: program.pale))
    place(dx: 157.5pt, rect(width: 100% - 157.5pt, height: 100%, fill: kernel.pale))
    label(program-card.x, program)[Program (EL0)]
    label(kernel-card.x, kernel)[Kernel (EL1)]

    // The program, standing still between its two steps.
    let middle = program-card.x + program-card.width / 2
    place(line(
      start: (middle, first-y + card),
      end: (middle, last-y),
      stroke: (paint: program.strong, thickness: 1.5pt, dash: (3.75pt, 4.5pt)),
    ))
    place(dx: program-card.x, dy: first-y + card, box(
      width: program-card.width,
      height: last-y - first-y - card,
      align(center + horizon, box(
        fill: program.pale,
        inset: (x: 2pt, y: 7pt),
        width: 72pt,
        { set par(leading: line-height(12.75pt)); text(fill: program.text, waiting) },
      )),
    ))

    let edge = program-card.x + program-card.width
    arrow((edge, first-y + card / 2), (kernel-card.x - 1pt, first-y + card / 2))
    arrow((kernel-card.x, last-y + card / 2), (edge + 1pt, last-y + card / 2))
    for i in range(steps.len() - 1) {
      let x = kernel-card.x + kernel-card.width / 2
      arrow((x, first-y + i * pitch + card), (x, first-y + (i + 1) * pitch - 1pt))
    }

    step(1, leave, program-card, first-y, program)
    for (i, it) in steps.enumerate() { step(i + 2, it, kernel-card, first-y + i * pitch, kernel) }
    step(steps.len() + 2, back, program-card, last-y, program)

    if held != none {
      let (from, to, body) = held
      place(dx: 358.5pt, dy: first-y + (from - 2) * pitch, box(
        width: 51pt,
        height: (to - from) * pitch + card,
        fill: kernel.strong,
        inset: 6pt,
        align(center + horizon, {
          set par(leading: line-height(12.75pt))
          text(fill: white, ..semibold(sans), body)
        }),
      ))
    }
  })
}

// Memory as rows of equal cells: (name, fill, text colour, bold) each.
#let cells(columns, items) = grid(
  columns: (1fr,) * columns,
  gutter: 1.5pt,
  ..items.map(((name, fill, on, bold)) => box(
    width: 100%,
    height: 22.5pt,
    fill: fill,
    align(center + horizon, text(
      size: 9pt,
      fill: on,
      tracking: if name.len() > 3 { -0.45pt } else { 0pt },
      ..if bold { semibold(mono) } else { (font: mono, weight: 400) },
      name,
    )),
  ))
)

// The trap frame that kernel_entry saves: 31 general registers and three more.
#let trap-frame(highlight: ()) = {
  let general = range(31).map(n => {
    let marked = n in highlight
    ("x" + str(n), if marked { program.bright } else { kernel.pale }, navy, marked)
  })
  let special = ("sp", "elr", "spsr").map(name => (name, kernel.strong, white, true))
  cells(17, general + special)
}

// The numbers from 0 up, 16 to a row, with what each row is for. `used` are
// (first, last) pairs; `highlight` marks one number.
#let number-map(rows, used: (), highlight: none) = {
  let taken(n) = used.any(((first, last)) => first <= n and n <= last)
  let cell(n) = {
    let (fill, on) = if n == highlight { (program.bright, navy) } else if taken(n) { (kernel.strong, white) } else { (white, grey) }
    box(width: 100%, height: 17.5pt, fill: fill, stroke: if fill == white { 0.75pt + rule-grey }, align(center + horizon, text(
      size: 7.8pt,
      fill: on,
      ..if fill == white { (font: mono) } else { semibold(mono) },
    )[#n]))
  }
  grid(
    columns: (1fr,) * 16 + (112pt,),
    column-gutter: (1.5pt,) * 15 + (9pt,),
    row-gutter: 3pt,
    align: left + horizon,
    ..rows.enumerate().map(((r, label)) => {
      let name = {
        set text(font: sans, size: 9pt, fill: navy)
        set par(leading: line-height(10.5pt))
        label
      }
      range(16).map(i => cell(r * 16 + i)) + (name,)
    }).flatten(),
  )
}

// Programs on their cores over time. Each lane is (name, spans); a span is
// (length, kind, label) with kind "program", "kernel", "waits" or "asleep".
#let timeline(lanes, marks: ()) = {
  let name-width = 62pt
  let height = 27pt
  let gap = 12pt
  let top-room = 4pt
  layout(size => {
    let total = lanes.at(0).at(1).map(span => span.at(0)).sum()
    let unit = (size.width - name-width) / total
    let full = top-room + lanes.len() * height + (lanes.len() - 1) * gap
    block(width: 100%, height: full + 20pt, {
      set align(left + top)
      set text(font: sans, size: 9pt)
      for (l, (name, spans)) in lanes.enumerate() {
        let y = top-room + l * (height + gap)
        place(dy: y, box(height: height, width: name-width - 6pt, align(horizon, {
          set par(leading: line-height(12pt))
          name
        })))
        let x = name-width
        for (length, kind, label) in spans {
          let look = (
            program: (fill: program.bright, on: navy, stroke: none),
            kernel: (fill: kernel.strong, on: white, stroke: none),
            waits: (fill: white, on: kernel.text, stroke: (paint: kernel.strong, thickness: 1.1pt, dash: (3pt, 2.5pt))),
            asleep: (fill: rgb("#EEF0F5"), on: grey, stroke: none),
          ).at(kind)
          place(dx: x + 0.75pt, dy: y, box(
            width: length * unit - 1.5pt,
            height: height,
            fill: look.fill,
            stroke: look.stroke,
            align(center + horizon, text(fill: look.on, size: 8.6pt, ..semibold(sans), label)),
          ))
          x += length * unit
        }
      }
      for (at, label) in marks {
        let x = name-width + at * unit
        place(line(start: (x, 0pt), end: (x, full + 4pt), stroke: (paint: navy, thickness: 1.1pt, dash: (2pt, 2pt))))
        place(dx: x - 60pt, dy: full + 7pt, box(width: 120pt, align(center, text(fill: navy, label))))
      }
    })
  })
}

// The address space as uptr_ok sees it.
#let pointer-check() = {
  let column(width, name, fill, on, verdict, good, then) = (width: width, cell: {
    set align(center)
    box(width: 100%, height: 30pt, fill: fill, stroke: if fill == white { 0.75pt + rule-grey }, align(horizon, text(fill: on, ..semibold(sans), name)))
    v(5pt, weak: true)
    text(fill: if good { kernel.text } else { program.text }, ..semibold(sans), verdict)
    v(4pt, weak: true)
    text(fill: grey, then)
  })
  let columns = (
    column(46pt, [0], white, navy, [Refused], false, []),
    column(84pt, [Code], kernel.pale, navy, [Passes], true, [A write stops the machine]),
    column(1fr, [RAM], kernel.strong, white, [Passes], true, [A write goes in, whoever the memory belongs to]),
    column(84pt, [Devices], program.bright, navy, [Passes], true, [A write is an order to a device]),
    column(62pt, [4 GB and above], white, navy, [Refused], false, []),
  )
  set text(font: sans, size: 9pt, fill: navy)
  set par(leading: line-height(12pt))
  grid(columns: columns.map(c => c.width), column-gutter: 2pt, align: top, ..columns.map(c => c.cell))
}
