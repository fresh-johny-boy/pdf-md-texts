// Minimalist enterprise editorial PDF — black ink, white paper, single red accent.
// Design system in ../../DESIGN.md.

// ─── Palette ──────────────────────────────────────────────────────────────
#let ink      = rgb("#1A1A1A")
#let accent   = rgb("#A51C30")
#let muted    = rgb("#6B6B6B")
#let hairline = rgb("#E2E2E2")
#let surface  = rgb("#F7F7F5")

// ─── Type ─ single-family discipline ──────────────────────────────────────
#let display-font = "Inter"
#let body-font    = "Inter"
#let mono-font    = "IBM Plex Mono"

#let _empty(c) = {
  if c == none { return true }
  if type(c) == str { return c.len() == 0 }
  return c == [] or repr(c) == "[]"
}

#let conf(
  title: [],
  subtitle: [],
  author: [],
  contact: [],
  date: [],
  brand-name: [],
  brand-email: [],
  doc,
) = {
  set document(
    title: if not _empty(title) and type(title) == str { title } else { "Document" },
  )

  // Brand tag — prefers _brand.yml meta; falls back to doc frontmatter.
  let tag-name  = if not _empty(brand-name)  { brand-name }  else { author }
  let tag-email = if not _empty(brand-email) { brand-email } else { contact }

  set page(
    paper: "us-letter",
    margin: (inside: 1.5in, outside: 1.25in, top: 1.25in, bottom: 1.5in),
    header: none,
    footer: context {
      let n = counter(page).get().first()
      grid(
        columns: (1fr, auto),
        align: (left + horizon, right + horizon),
        text(font: body-font, size: 8pt, fill: muted)[
          #if not _empty(tag-name) [#text(fill: ink, weight: 500)[#tag-name]]
          #if not _empty(tag-email) [ · #tag-email]
          #if not _empty(date) [ · #date]
        ],
        text(font: body-font, size: 9pt, weight: 500, fill: muted)[#str(n)],
      )
    },
  )

  set par(justify: true, leading: 0.7em, first-line-indent: 0em)
  set text(
    font: body-font,
    size: 10pt,
    fill: ink,
    hyphenate: true,
    lang: "en",
    number-type: "lining",
  )

  // ── Headings ──
  show heading: set text(font: display-font, fill: ink)

  show heading.where(level: 1): it => block(above: 2em, below: 1.4em)[
    #text(font: display-font, size: 24pt, weight: 600, fill: ink)[#it.body]
  ]

  show heading.where(level: 2): it => block(above: 2em, below: 1.4em)[
    #text(font: display-font, size: 16pt, weight: 600, fill: ink)[#it.body]
  ]

  // H3: sentence case, no tracking, no uppercase. Weight carries the signal.
  show heading.where(level: 3): it => block(above: 1.6em, below: 0.7em)[
    #text(font: body-font, size: 10pt, weight: 600, fill: ink)[#it.body]
  ]

  // ── Links ──
  show link: it => text(fill: accent, weight: "medium")[#it]

  // ── Lists ──
  set list(marker: ([•], [–]))
  set enum(numbering: "1.")

  // ── Code ──
  show raw.where(block: false): it => box(
    fill: surface,
    inset: (x: 4pt, y: 1pt),
    outset: (y: 2pt),
    radius: 2pt,
  )[#text(font: mono-font, size: 8.5pt, fill: ink)[#it]]

  show raw.where(block: true): it => block(
    fill: surface,
    stroke: (left: 2pt + hairline),
    inset: (x: 14pt, y: 10pt),
    width: 100%,
    spacing: 1.5em,
  )[#text(font: mono-font, size: 8.5pt, fill: ink)[#it]]

  // ── Pull quotes: display-sized, no border, no italic, no quote marks ──
  show quote.where(block: true): it => block(
    above: 2.4em,
    below: 2.4em,
    width: 100%,
    breakable: false,
  )[
    #set par(leading: 1em, justify: false, first-line-indent: 0em)
    #text(
      font: display-font,
      size: 20pt,
      weight: 500,
      fill: ink,
      hyphenate: false,
    )[#it.body]
  ]

  // ── Tables: ink top, thin under-header, thin bottom, no verticals ──
  show table.cell.where(y: 0): it => text(
    font: body-font,
    size: 9pt,
    weight: 600,
    fill: ink,
  )[#it]

  show table: set text(
    font: body-font,
    size: 10pt,
    number-type: "lining",
    number-width: "tabular",
  )

  set table(
    stroke: (x, y) => (
      top:    if y == 0 { 1pt + ink } else if y == 1 { 0.5pt + ink } else { none },
      bottom: none,
      left:   none,
      right:  none,
    ),
    inset: (x: 10pt, y: 11pt),
  )

  // Force every table to occupy the full text measure. First column gets 2fr
  // (labels tend to be longer); remaining columns split the rest evenly.
  // The fractional-columns check breaks the show-rule recursion: our own
  // reconstructed tables hit the `already-fractional` branch and stop.
  show table: it => {
    let cols = it.columns
    let already-fractional = type(cols) == array and cols.len() > 0 and type(cols.at(0)) == fraction

    if already-fractional {
      return block(breakable: true, above: 1em, below: 1em, width: 100%)[
        #it
        #v(-1pt)
        #line(length: 100%, stroke: 0.5pt + ink)
      ]
    }

    let n = if type(cols) == array { cols.len() }
            else if type(cols) == int { cols }
            else { 0 }
    let full-cols = if n > 0 { (1fr,) * n } else { cols }

    table(
      columns: full-cols,
      align: it.align,
      stroke: it.stroke,
      inset: it.inset,
      ..it.children,
    )
  }

  // ── Figure captions ──
  show figure.caption: it => block(spacing: 0.6em)[
    #text(font: body-font, size: 8.5pt, style: "italic", fill: muted)[#it.body]
  ]

  // ─── Title block (inline, no cover, no rules) ───────────────────────────
  if not _empty(title) {
    block(above: 0em, below: 1.8em)[
      #text(font: display-font, size: 32pt, weight: 600, fill: ink, tracking: -0.3pt)[#title]
      #if not _empty(subtitle) [
        #v(0.5em)
        #block(width: 85%)[
          #text(font: body-font, size: 13pt, fill: muted)[
            #set par(leading: 0.85em, justify: false)
            #subtitle
          ]
        ]
      ]
    ]
  }

  doc
}

// Pandoc/Quarto variable injection.
#show: doc => conf(
  title:       [$title$],
  subtitle:    [$subtitle$],
  author:      [$for(author)$$author$$sep$, $endfor$],
  contact:     [$contact$],
  date:        [$date$],
  brand-name:  [$brand-name$],
  brand-email: [$brand-email$],
  doc,
)

$body$
