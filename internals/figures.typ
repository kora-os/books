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
