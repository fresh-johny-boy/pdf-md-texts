# DESIGN.md — Enterprise Editorial PDF

Plain-text design system for the `pdf-md-texts` pipeline. Follows the [Google Stitch DESIGN.md format](https://stitch.withgoogle.com/docs/design-md/format/) popularised by [VoltAgent's awesome-design-md](https://github.com/VoltAgent/awesome-design-md), extended for print.

This file is the source of truth. The Typst template in [`_extensions/enterprise/template.typ`](_extensions/enterprise/template.typ) and the Quarto tokens in [`_brand.yml`](_brand.yml) implement the decisions captured here. When they disagree with this document, update the config — not this document.

---

## 1. Visual Theme & Atmosphere

- **Mood:** Quiet authority. Annual-report poise from a firm that doesn't need to shout.
- **Density:** Loose. Generous margins, unhurried leading, restrained hierarchy. Whitespace is content.
- **Philosophy:** Classic editorial typography refracted through software. One family, three weights, one accent, zero decoration. If it isn't content or structure, it isn't on the page.
- **Reference points:** Apple annual reports, Linear changelog PDFs, Stripe documentation, Monocle, the FT weekend edition.

## 2. Colour Palette & Roles

| Token      | Hex        | Role                                                                 |
| ---------- | ---------- | -------------------------------------------------------------------- |
| `ink`      | `#1A1A1A`  | Body text, headings, structural rules.                               |
| `paper`    | `#FFFFFF`  | Page background. Pure white; no warm tint.                           |
| `muted`    | `#6B6B6B`  | Subtitle, footer separators, figure captions.                        |
| `hairline` | `#E2E2E2`  | Thin rules under running elements.                                   |
| `surface`  | `#F7F7F5`  | Inline code pill, code-block fill.                                   |
| `accent`   | `#A51C30`  | The single accent — desaturated editorial red.                       |

**The accent is load-bearing.** Use it only for:
- Hyperlinks and cross-references (colour only, no underline).
- Emphasis in data visualisation where required by the chart spec.

**Never use the accent for:** body text, full-width backgrounds, heading fills, horizontal rules, bullet markers, borders, or any surface larger than a 1-2 pt stroke.

## 3. Typography Rules

**Single family, scale-driven hierarchy.** Inter for everything; weight and size carry the register.

| Role               | Family         | Size   | Weight | Notes                                              |
| ------------------ | -------------- | ------ | ------ | -------------------------------------------------- |
| Title (cover)      | Inter          | 32 pt  | 600    | Tracking `-0.3pt`. No rule beneath.                |
| H1                 | Inter          | 24 pt  | 600    | No rule. Let size do the work.                     |
| H2                 | Inter          | 16 pt  | 600    | `above: 2em, below: 1.4em`.                        |
| H3                 | Inter          | 10 pt  | 600    | Sentence case. **No tracking, no uppercase.**      |
| Body               | Inter          | 10 pt  | 400    | `leading: 0.65em`, justified, hyphenated.          |
| Subtitle           | Inter          | 13 pt  | 400    | `muted` fill, leading `0.85em`, left-aligned.      |
| Pull quote         | Inter          | 20 pt  | 500    | `leading: 1em`, unjustified, no hyphenation.       |
| Footer tag         | Inter          | 8 pt   | 400    | `muted`; operator name in ink 500.                 |
| Page number        | Inter          | 9 pt   | 500    | `muted`, right-aligned.                            |
| Inline code        | IBM Plex Mono  | 8.5 pt | 400    | Pill on `#F7F7F5`, 2 pt radius.                    |
| Block code         | IBM Plex Mono  | 8.5 pt | 400    | `surface` fill, 2 pt `hairline` left border.       |

**Licensed alternatives** (drop into [`_brand.yml`](_brand.yml) when procured):

- SF Pro Text / Display (Apple; free for macOS)
- Söhne (Klim)
- GT America (Grilli)
- ABC Diatype (Dinamo)

## 4. Component Stylings

### Headings
- H1 / H2 / H3 are differentiated **only** by size and weight. No rules, no uppercase, no tracking, no accent colour.
- H3 uses the same size and family as body text; weight 600 vs body's 400 is the entire signal. Do not add ornament.

### Links
```typst
show link: it => text(fill: accent, weight: "medium")[#it]
```
Colour-only. No underline, no bracketing, no trailing arrow glyph.

### Inline code
`#F7F7F5` surface fill, 2 pt radius, 4pt × 1pt inset, IBM Plex Mono 8.5 pt.

### Block code
`surface` fill, 2 pt `hairline` left border, 14 pt × 10 pt inset, full width. **Monochrome.** No syntax highlighting — the accent colour is reserved, and Typst's default Pandoc highlighting breaks the palette discipline. The language is signalled by the fence info-string, not by colour.

### Tables
- **Always full-width**, equal-width columns (`(1fr,) * n`).
- Top rule: 1 pt `ink`.
- Under-header rule: 0.5 pt `ink`.
- Bottom rule: 0.5 pt `ink`.
- No side borders, no vertical rules, no zebra striping.
- Header: Inter 9 pt weight 600, mixed case, `ink` fill. No tracking.
- Body cells: Inter 10 pt, tabular-lining figures.
- Numeric columns right-aligned (`---:` in Markdown), categorical columns left-aligned.
- Inset 10 pt × 11 pt for vertical breathing.

### Pull quotes
- Inter 20 pt weight 500, `ink`.
- No border, no italic, no quote marks, no attribution glyph.
- Left-aligned, unjustified, no hyphenation.
- `spacing: 2.4em` above and below.
- The size and air do all the work.

### Title block (page 1)
- Title → optional subtitle. **No rule, no eyebrow, no byline.**
- `below: 1.8em` before the first section heading.
- Operator identity is in the footer, not the title block.

### Figures
Centered, max 100% width. Caption: Inter 8.5 pt italic, `muted` fill, centered below.

## 5. Layout Principles

### Paper & margins
- Default paper: **US Letter** (8.5 × 11 in). A4 is a one-token swap in `_brand.yml`.
- Margin ratio: **inside 1.5 in · outside 1.25 in · top 1.25 in · bottom 1.5 in**. Asymmetric, Tschichold-adjacent; text block sits visually above centre, at rest.

### Line measure
- Target: **60-70 characters per line**.
- At 10 pt Inter on US Letter with the margins above, lines land at ~65-72 ch — within editorial tolerance, slightly wide if taste demands.

### Grid
- Single column for prose.
- Two columns allowed for reference tables or side-by-side code; default is one.

### Vertical rhythm
- `leading: 0.65em` body.
- Heading `above` scaled by level: 2em (H1), 2em (H2), 1.6em (H3).
- Paragraphs: no first-line indent; separation is one empty line.

## 6. Depth & Elevation

Print has no z-axis. Hierarchy is **weight × contrast × whitespace**, never shadows.

- No drop shadows. No gradients. No soft fills beyond the two code-surface greys.
- The only "elevation" cues are the 2 pt `hairline` left border on code blocks and the ink rules on tables — structural, not layered.
- Hairlines (0.5-1 pt) separate equal peers. No other rules exist on the page.

## 7. Do's and Don'ts

**Do**
- Let whitespace breathe. A sparse page is a confident page.
- Use the accent surgically; links are usually the only red on a page.
- Hyphenate justified body text. Ragged-right acceptable for H2+ only.
- Run every input through [`lib/sanitize.mjs`](lib/sanitize.mjs) before typesetting.

**Don't**
- Don't introduce a second accent "for emphasis". Weight is emphasis.
- Don't underline links. Don't add arrow glyphs.
- Don't colour headings in the accent. Headings are always `ink`.
- Don't enable syntax highlighting in the default theme.
- Don't use Quarto's default callout boxes — the design system has no tinted-box callout.
- Don't shrink margins to fit more content. Cut content.
- Don't add cover pages or colophon pages for briefs under 10 pages.

## 8. Responsive Behaviour (Print Variants)

| Format              | What changes                                                      |
| ------------------- | ----------------------------------------------------------------- |
| A4                  | Margins scale proportionally; line measure unchanged.             |
| Digital-only        | Inside/outside margins equalise to 1.375 in.                      |
| Executive summary   | 1-4 pp: same layout, same footer.                                 |
| Long-form (> 30 pp) | Add section pages: H1 on a blank page, body starts on the next.   |

Print-first. The same tokens can drive an HTML format, but screen is not the optimisation target — rendered PDFs are.

## 9. Agent Prompt Guide

Quick reference for agents writing documents in this system.

**Palette:** `#1A1A1A` ink · `#FFFFFF` paper · `#6B6B6B` muted · `#E2E2E2` hairline · `#A51C30` accent.

**Accent:** links only. Nothing else.

**Type scale (pt):** 8 (footer) · 8.5 (code) · 9 (page num) · 10 (body, H3) · 13 (subtitle) · 16 (H2) · 20 (pull quote) · 24 (H1) · 32 (title).

**Footer signature** is automatic — operator name + email (from `_brand.yml`) + document date (from frontmatter). Do not hand-write it into the Markdown.

**Prompts that produce correct output:**

- *"Write a one-page executive summary conforming to DESIGN.md: frontmatter with title / subtitle / date, one H1, two short paragraphs, one bullet list of three items, and a closing blockquote. No decoration, rely on hierarchy and whitespace."*
- *"Produce a quarterly risk review: frontmatter, H1 'Executive Summary', opening paragraph, H3 'Headline Numbers' with a GFM table (columns Region / Incidents / Mean TTR (min) / SLO Burn (%), numerics right-aligned), H2 'Key Findings' with bullets, blockquote pull-quote, H2 'Methodology', H2 'Next Steps' with numbered list. Plain prose; no HTML, no emoji, no colour in body."*
- *"Refactor this agent-written draft to pass the sanitiser: remove raw HTML, collapse duplicate H1s, ensure straight quotes become smart, and remove horizontal rules."*

**When in doubt, subtract.** The system's failure mode is a page doing too much.
