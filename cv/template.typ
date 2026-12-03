// =====================================================================
// JobSeek CV template (Typst 0.12+)
// ---------------------------------------------------------------------
// Clean, single-column, ATS-friendly layout:
//   - no tables, grids, columns, icons or images
//   - one subtle accent colour (section headings + rule only)
//   - standard system fonts with fallbacks
//   - real text everywhere so ATS parsers can extract it in reading order
//
// Usage (from cv/master.typ):
//   #import "template.typ": *
// Usage (from applications/<company>/<date>_<role>/cv.typ):
//   #import "../../../cv/template.typ": *
//
//   #show: cv.with(
//     name: "YOUR NAME",
//     title: "Target Role",
//     contact: ("City, Country", "you@example.com", "+00 00000 00000"),
//   )
//
//   #section("Experience")
//   #entry(title: "Role", org: "Company", location: "City", dates: "2022 – Present",
//     bullets: ("Did X.", "Did Y."))
//
//   #section("Skills")
//   #skills((
//     "Languages": ("Python", "SQL"),
//     "Tools": ("Git", "Docker"),
//   ))
//
// Compile: typst compile <file>.typ <file>.pdf --root <workspace-root>
// =====================================================================

// The single accent colour. Keep it dark and subtle so the CV prints well.
#let accent = rgb("#1f3a5f")

// Fonts, tried in order. Calibri/Arial ship with Windows and Office; Arial and
// Helvetica with macOS; Carlito, Liberation Sans and DejaVu Sans with most Linux
// distros. Typst warns about families it can't find, which is harmless.
// Trim this list to the fonts on your system to silence the warnings.
#let fonts = ("Calibri", "Arial", "Helvetica", "Carlito", "Liberation Sans", "DejaVu Sans")

// ---------------------------------------------------------------------
// cv: page setup + header. Use as a show rule wrapper (see above) or call
// directly as cv(name: ..., title: ..., contact: ...)[ body ].
//   name:    string (also used as PDF author metadata)
//   title:   string, headline / target role (optional)
//   contact: array of strings or content, e.g. link("mailto:a@b.com")[a@b.com]
// ---------------------------------------------------------------------
#let cv(name: "", title: "", contact: (), body) = {
  set document(
    title: if name != "" { name + " - CV" } else { "CV" },
    author: name,
  )
  set page(paper: "a4", margin: 1.5cm, numbering: none)
  set text(
    font: fonts,
    size: 10.5pt,
    lang: "en",
    hyphenate: false,
  )
  set par(justify: false, leading: 0.55em, spacing: 0.7em)
  set list(marker: [•], indent: 0.4em, body-indent: 0.5em, spacing: 0.45em)
  set heading(numbering: none)

  // Section headings: bold, upper-case, accent colour, thin rule underneath.
  show heading.where(level: 1): it => block(
    width: 100%,
    above: 1em,
    below: 0.55em,
    sticky: true,
    stroke: (bottom: 0.6pt + accent),
    inset: (bottom: 2.5pt),
    text(size: 11pt, weight: "bold", fill: accent, upper(it.body)),
  )

  // Links stay plain text colour (ATS and print friendly).
  show link: it => it

  // Header
  align(center, {
    block(below: 0.45em, text(size: 20pt, weight: "bold", name))
    if title != "" {
      block(above: 0.45em, below: 0.45em, text(size: 11.5pt, fill: accent, title))
    }
    if contact.len() > 0 {
      block(above: 0.45em, text(size: 9.5pt, contact.join("  |  ")))
    }
  })
  v(0.3em)

  body
}

// ---------------------------------------------------------------------
// section: a top-level CV section heading (real heading, so it also shows
// up in the PDF outline / bookmarks).
// ---------------------------------------------------------------------
#let section(title) = heading(level: 1, title)

// ---------------------------------------------------------------------
// entry: one job / project / degree.
//   Line 1: title (bold) ........................ dates (right-aligned)
//   Line 2: org, location (italic)
//   Then:   bullet list
// Any field may be left as "" and is then skipped.
// ---------------------------------------------------------------------
#let entry(title: "", org: "", location: "", dates: "", bullets: ()) = {
  block(width: 100%, above: 0.85em, below: 0.4em, sticky: bullets.len() > 0, {
    text(weight: "bold", title)
    if dates != "" {
      h(1fr)
      dates
    }
    let parts = (org, location).filter(p => p != "" and p != none)
    if parts.len() > 0 {
      linebreak()
      emph(parts.join(", "))
    }
  })
  if bullets.len() > 0 {
    list(..bullets)
  }
}

// ---------------------------------------------------------------------
// letter: one-page cover letter with the same header style as the CV.
//   #show: letter.with(
//     name: "...", contact: (...),
//     recipient: ("Acme GmbH", "Hiring Team", "Berlin"),
//     date: "12.11.2026",
//     subject: "Application: Intern/Working Student, ...",
//   )
//   Dear Hiring Team,
//   ...paragraphs...
// ---------------------------------------------------------------------
#let letter(name: "", contact: (), recipient: (), date: "", subject: "", closing: "Kind regards,", body) = {
  set document(title: if name != "" { name + " - Cover Letter" } else { "Cover Letter" }, author: name)
  set page(paper: "a4", margin: (x: 2.2cm, y: 2cm), numbering: none)
  set text(font: fonts, size: 11pt, lang: "en", hyphenate: false)
  set par(justify: true, leading: 0.6em, spacing: 1em)

  align(center, {
    block(below: 0.45em, text(size: 18pt, weight: "bold", name))
    if contact.len() > 0 { text(size: 9.5pt, contact.join("  |  ")) }
  })
  line(length: 100%, stroke: 0.6pt + accent)
  v(0.8em)

  grid(columns: (1fr, auto),
    recipient.join(linebreak()),
    date,
  )
  v(1em)
  text(weight: "bold", subject)
  v(0.6em)

  body

  v(1em)
  closing
  linebreak()
  v(0.3em)
  name
}

// ---------------------------------------------------------------------
// skills: dictionary of category -> array of strings.
//   skills(("Languages": ("Python", "SQL"), "Tools": ("Git",)))
// Renders one plain-text line per category: "Category: a, b, c".
// Note: a one-element array needs a trailing comma: ("Git",)
// ---------------------------------------------------------------------
#let skills(groups) = {
  for (category, items) in groups {
    block(above: 0.4em, below: 0.4em, {
      strong(category + ":")
      [ ]
      items.join(", ")
    })
  }
}
