# AGENTS.md

How coding agents produce documents with this pipeline. This file is the contract. Read it, follow it, don't deviate.

## Model

**Always use `claude-sonnet-4-6`** (or the latest Sonnet).

This pipeline is fully built and stable. The agent's job is to write *content*, not to redesign the system. Sonnet is faster, cheaper, and sufficient for Markdown authoring.

- Do **not** use Opus.
- Do **not** enable extended thinking / reasoning modes.
- Do **not** "plan" before writing. Just write clean Markdown.

There is nothing to reason about beyond producing well-structured Markdown; the rendering system handles typography, layout, branding, and output.

## What the pipeline does

Takes a plain Markdown file → produces a branded editorial-grade PDF via one command.

```
input.md
  └─▶ remark (AST sanitize: strip HTML, normalize headings, smart quotes)
       └─▶ Quarto (+ _brand.yml tokens)
            └─▶ Typst (_extensions/enterprise/template.typ)
                 └─▶ output.pdf
```

The design system is fixed. Authors never edit the Typst template, `_brand.yml`, or the remark pipeline.

## How to build a PDF

```sh
# From the repo root:
node bin/make-pdf.mjs path/to/input.md
# or, with npm link:
make-pdf path/to/input.md -o path/to/output.pdf
```

Flags:
- `-o, --output <path>` — destination PDF (default: sibling to input).
- `--keep-staging` — preserve the temp dir for debugging.

## Your job: write Markdown that matches the spec below

### Frontmatter (required)

```yaml
---
title: "One short declarative title."
subtitle: "One sentence of scope. Optional but recommended."
date: "YYYY-MM-DD"
---
```

**Do NOT put author / contact / email in frontmatter.** Those come from `_brand.yml` (the operator's identity) and are stamped into the footer of every page automatically. Authors do not override them.

### Heading hierarchy

- `#` (H1) — top-level section. "Executive Summary", "Findings", etc.
- `##` (H2) — subsection.
- `###` (H3) — labelled block (renders as sentence-case bold).
- `####` and below — avoid. Use `###` instead.

One theme per H1. Don't skip levels. Don't duplicate the doc title as the first H1 — the title block already renders from frontmatter.

### Body prose

- Short paragraphs. Three to five sentences max.
- Active voice, specific, declarative.
- No filler ("it is worth noting", "as previously mentioned").
- No emojis, no ASCII dividers, no decorative punctuation.

### Tables

Use GFM with alignment markers. **Right-align numeric columns, left-align labels.**

```markdown
| Region        | Incidents | Mean TTR (min) | SLO Burn (%) |
| :------------ | --------: | -------------: | -----------: |
| North America | 2         | 34             | 0.8          |
| EMEA          | 1         | 19             | 0.3          |
| APAC          | 0         | —              | 0.0          |
```

The pipeline forces every table to full text-width with equal-width columns, ink top / under-header / bottom rules, bold mixed-case header, and tabular-lining numerals. Don't add your own chrome.

### Pull quotes

Use a plain blockquote. Keep it to one sentence, maybe two. Quote marks are supplied by typography — do not wrap in `"..."`.

```markdown
> Every incident this quarter started as a test we had decided,
> in a previous quarter, not to run.
```

### Links

Plain Markdown. Name the destination; never write "click here". Links render in the accent colour without underline.

```markdown
See the [reliability playbook](https://example.com/runbook) for procedure.
```

### Lists

`-` for bullets. `1.` for ordered. One level of nesting max for most docs.

## What NOT to do

| Don't | Why |
| :---- | :-- |
| Raw HTML (`<div>`, `<span>`, `<br>`, comments) | Stripped by the sanitiser. |
| Inline styles, classes, CSS, LaTeX escapes | No effect; ignored or stripped. |
| Multiple H1s of the same level for one theme | Breaks the section rhythm. |
| "Click here" / "this link" link text | Editorial sin. Name the destination. |
| Decorative emoji, icons, ASCII art | The design system doesn't use them. |
| Horizontal rules (`---`) in body | The design system doesn't use them. |
| Edits to `_brand.yml`, `_extensions/`, `lib/`, `bin/` | Those are infrastructure, not content. |
| Cover pages, colophons, ToCs | Removed intentionally — the system is brief-first. |

## Adopting this template for a new operator

Exactly one file to edit: [`_brand.yml`](_brand.yml). Replace the operator block:

```yaml
meta:
  prepared-by:
    name: Your Name
    email: you@example.com
```

The footer tag on every PDF now reads your name · email · document date. Nothing else needs to change. No file in `_extensions/` or `lib/` is operator-specific.

If you want a different accent colour, change one hex in `_brand.yml`:

```yaml
color:
  palette:
    accent: "#A51C30"   # anything you prefer; keep it a single accent
```

## Design system reference

Read [DESIGN.md](DESIGN.md) for the full editorial rulebook — colour tokens, type scale, component treatments, and the do's/don'ts that the template implements. It follows the [awesome-design-md](https://github.com/VoltAgent/awesome-design-md) / Google Stitch format.

## Troubleshooting

If the render fails:

1. Run `node bin/make-pdf.mjs samples/demo.md` first to confirm the toolchain works on a known-good input.
2. Re-run your doc with `--keep-staging` and inspect the generated `.typ` in the staging dir — syntax errors in Typst bubble up from there.
3. Verify fonts: `Inter` and `IBM Plex Mono` must be installed locally. Use `brew install --cask font-inter font-ibm-plex-mono`.
4. Confirm `_brand.yml` parses: `node -e "console.log(require('js-yaml').load(require('fs').readFileSync('_brand.yml','utf8')))"`.

## Project map

```
AGENTS.md                 This file.
DESIGN.md                 Design system (source of truth for look & feel).
README.md                 Human-facing quickstart.
_brand.yml                Operator identity + design tokens.
bin/make-pdf.mjs          CLI: sanitize → stage → quarto render.
lib/sanitize.mjs          unified/remark AST pipeline.
_extensions/enterprise/
  ├── _extension.yml      Custom Quarto typst format declaration.
  └── template.typ        Typst set/show rules (the actual typesetting).
samples/demo.md           Reference input that exercises every rule.
samples/demo.pdf          Reference output — inspect this first.
```
