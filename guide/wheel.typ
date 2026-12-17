// Drawings for the wheel art project, computed with the program's formula.

#import "style.typ": *

// The pen's path from step `from` to step `to`, 120 steps for each trip
// round the ring, as points around (0, 0).
#let pen-path(R, r, d, from, to, scale) = range(from, to + 1).map(i => {
  let t = i * 2 * calc.pi / 120
  let k = (R - r) / r
  (
    scale * ((R - r) * calc.cos(t) + d * calc.cos(k * t)),
    scale * ((R - r) * calc.sin(t) - d * calc.sin(k * t)),
  )
})

#let trace(points, centre, stroke) = place(curve(
  stroke: stroke,
  ..points.enumerate().map(((i, (x, y))) => {
    let point = (centre.at(0) + x, centre.at(1) + y)
    if i == 0 { curve.move(point) } else { curve.line(point) }
  }),
))

#let disc(centre, radius, ..style) = place(
  dx: centre.at(0) - radius,
  dy: centre.at(1) - radius,
  circle(radius: radius, ..style),
)

// The finished drawing with the pen `d` from the wheel's middle.
#let tile(R, r, d, turns, caption) = {
  let (width, height) = (112.5pt, 99pt)
  figure(
    alt: "Wheel drawing with the pen " + str(d) + " from the middle",
    box(width: width, height: height, fill: screen, trace(
      pen-path(R, r, d, 0, 120 * turns, 0.259pt),
      (width / 2, height / 2),
      (paint: rgb("#FFE45C"), thickness: 1.2pt, join: "round"),
    )),
  )
  v(5pt, weak: true)
  set text(size: 9.75pt)
  set par(leading: line-height(12.75pt))
  text(fill: deep-red, ..semibold(mono))[d = #d]
  linebreak()
  caption
}

// The wheel in the ring, stopped with the pen's trail behind it.
#let wheel-in-ring() = {
  let (R, r, d) = (170, 62, 62)
  let scale = 0.525pt
  let centre = (105pt, 99pt)
  let stop = 17
  let t = stop * 2 * calc.pi / 120
  let k = (R - r) / r
  let wheel = (
    centre.at(0) + scale * (R - r) * calc.cos(t),
    centre.at(1) + scale * (R - r) * calc.sin(t),
  )
  let from-wheel(angle, length) = (
    wheel.at(0) + scale * length * calc.cos(angle),
    wheel.at(1) - scale * length * calc.sin(angle),
  )
  let pen = from-wheel(k * t, d)
  let spoke(start, end, colour, thickness) = place(line(start: start, end: end, stroke: thickness + colour))
  let label(x, y, name, colour, ..style) = place(dx: x, dy: y, box(
    inset: (x: 3pt, y: 1.5pt),
    ..style,
    text(size: 12.75pt, fill: colour, ..semibold(mono), name),
  ))
  figure(
    alt: "A wheel rolling inside a ring, with a pen on the wheel's rim leaving a curved trail",
    box(width: 210pt, height: 198pt, {
      set align(left + top)
      disc(centre, scale * R, fill: pale-blue, stroke: 3.75pt + blue)
      trace(pen-path(R, r, d, stop - 210, stop, scale), centre, 1.1pt + coral.transparentize(55%))
      disc(wheel, scale * r, fill: yellow, stroke: 1.9pt + ink)
      spoke(
        centre,
        (centre.at(0) - scale * R * calc.cos(0.6), centre.at(1) - scale * R * calc.sin(0.6)),
        blue,
        1.9pt,
      )
      spoke(wheel, pen, coral, 2.6pt)
      spoke(wheel, from-wheel(-calc.pi / 2 - 0.5, r), ink, 1.9pt)
      disc(centre, 3pt, fill: blue)
      disc(wheel, 3pt, fill: ink)
      disc(pen, 6pt, fill: coral, stroke: 1.5pt + white)
      label(62pt, 45pt, "R", blue, fill: pale-blue)
      label(wheel.at(0) - 1.5pt, wheel.at(1) + 9pt, "r", ink)
      label(wheel.at(0) + 5pt, wheel.at(1) - 20pt, "d", deep-red)
    }),
  )
}
