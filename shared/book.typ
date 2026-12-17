// What both books share: fonts, line height, and a page that KDP can print.

#let sans = "IBM Plex Sans"
#let mono = "IBM Plex Mono"
#let serif = "IBM Plex Serif"
#let display = "Bricolage Grotesque"

// The Plex files give their semibold and medium weights families of their own.
#let semibold(family) = (font: family + " SmBld", weight: 600)
#let medium(family) = (font: family + " Medm", weight: 500)

// A line is 1em high from 0.875em above the baseline, so the leading for
// lines `height` apart is what is left over.
#let line-height(height) = height - 1em

// Colour that runs off the page: give a block this outset and the page's
// bleed cuts it.
#let off = 1in

// `first-page` is the number printed on the first page. Typst takes the
// first page of a file for a right-hand one; a sample that starts on an even
// page is bound the other way round, which puts the margins and the bleed
// where the book will have them.
#let book(
  title: none,
  trim: (8in, 10in),
  margin: (:),
  first-page: 1,
  footer: page-number => none,
  body,
) = {
  let bleed = if sys.inputs.at("bleed", default: "no") == "yes" { 0.125in } else { 0in }
  set document(title: title, author: "The KoraOS authors")
  set page(
    width: trim.at(0),
    height: trim.at(1),
    margin: margin,
    binding: if calc.even(first-page) { right } else { left },
    bleed: (top: bleed, bottom: bleed, outside: bleed, inside: 0in),
    // Typst lays this out on the page with its bleed: step back to the trim.
    foreground: context {
      let n = counter(page).get().first()
      let outside = if calc.even(n) { (left: bleed) } else { (right: bleed) }
      pad(y: bleed, ..outside, block(width: 100%, height: 100%, footer(n)))
    },
  )
  set text(lang: "en", region: "gb", top-edge: 0.875em, bottom-edge: -0.125em)
  // Typst sets code at 0.8em; this brings it back to the size of the text.
  show raw: set text(font: mono, size: 1.25em)
  counter(page).update(first-page)
  body
}
