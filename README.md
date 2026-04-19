# pdf-md-texts

Turn AI-generated Markdown into branded editorial-grade PDFs with one command.

```
raw .md  →  remark (sanitise)  →  Quarto  →  Typst  →  .pdf
```

See [samples/demo.pdf](samples/demo.pdf) for the reference output.

## Quick start

```sh
brew install --cask quarto
brew install --cask font-inter font-ibm-plex-mono
npm install

# Build the sample
node bin/make-pdf.mjs samples/demo.md
```

Optional — expose globally:

```sh
npm link
make-pdf samples/demo.md -o /tmp/out.pdf
```

## How it works

- **remark** ([lib/sanitize.mjs](lib/sanitize.mjs)) strips HTML, normalises headings, squeezes paragraphs, applies smart typography.
- **Quarto** parses the cleaned Markdown and applies tokens from [_brand.yml](_brand.yml).
- **Typst** renders via [_extensions/enterprise/template.typ](_extensions/enterprise/template.typ).

The operator's identity (name + email, stamped into the footer of every page) lives in [_brand.yml](_brand.yml). Fork, change those two lines, and every PDF you produce carries your signature.

## Documentation

| File | Audience | What it covers |
| :--- | :------- | :------------- |
| [AGENTS.md](AGENTS.md) | Coding agents | How to write Markdown that renders correctly. Includes the model recommendation (Sonnet, no thinking). |
| [DESIGN.md](DESIGN.md) | Designers / humans | The design system — palette, typography, components, layout, do's and don'ts. |
| [set_up.md](set_up.md) | Architects | Original architectural rationale for the pipeline. |

## Customising the design system

- **Colours and fonts** — edit [_brand.yml](_brand.yml).
- **Layout and show rules** — edit [_extensions/enterprise/template.typ](_extensions/enterprise/template.typ).
- **Sanitisation plugins** — edit [lib/sanitize.mjs](lib/sanitize.mjs).

## Project map

```
AGENTS.md                 Agent contract (read first if you're an LLM).
DESIGN.md                 Design system source of truth.
bin/make-pdf.mjs          CLI: sanitize → stage → quarto render.
lib/sanitize.mjs          unified/remark AST pipeline.
_brand.yml                Operator identity + colour/type tokens.
_extensions/enterprise/   Custom Quarto typst format.
samples/demo.md           Reference input.
samples/demo.pdf          Reference output.
```
