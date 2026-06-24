# CV — Typst Template + YAML Data

A single source of truth for your CV (`data/cv.yaml`) rendered through one
Typst template (`template/cv.typ`) into multiple targeted variants (`output/`).

```
.
├── data/
│   └── cv.yaml          # ← edit this. All content lives here.
├── template/
│   └── cv.typ           # Typst template. Layout, typography, spacing.
├── build.py             # Renders all variants. Uses the `typst` Python pkg.
├── output/              # Rendered PDFs (gitignored in a real repo).
└── README.md
```

## Quick start

Install Typst (one-time):

```bash
# Arch / CachyOS
sudo pacman -S typst

# macOS
brew install typst

# Other distros — grab the binary
# https://github.com/typst/typst/releases
```

Then:

```bash
python3 build.py                  # build all variants → output/cv-*.pdf
python3 build.py backend ai       # build only some
python3 build.py --no-photo       # all variants WITHOUT photo (US/UK style)
```

`build.py` just calls the `typst` CLI under the hood — no Python packages
needed. If you'd rather call Typst directly:

```bash
typst compile --root . --input variant=full \
  template/cv.typ output/cv-full.pdf

# without photo:
typst compile --root . --input variant=full --input photo=no \
  template/cv.typ output/cv-full-nophoto.pdf
```

## Profile photo

The header supports an optional circular photo. Set `photo:` in `cv.yaml` to
a path under the project root:

```yaml
photo: "data/photo.jpg"     # or "" to omit
```

Photos are standard on CVs in Poland and most of the EU; usually omitted for
US/UK/CA/AU applications (ATS issues + anti-bias norms). Use `--no-photo` at
build time to suppress without editing the YAML.

## How variants work

Each experience bullet may carry tags:

```yaml
bullets:
  - text: "Designed and delivered Spring Boot microservices…"
    tags: [backend]
  - text: "Promoted to Product Architect."          # no tags → universal
```

Rules:

- A bullet with **no tags** appears in **every** variant.
- A bullet with tags appears only when the build variant is `full` or matches
  one of the listed tags.

Skill categories support the same idea via a `variants:` field:

```yaml
- category: "Frontend"
  items: [...]
  variants: [fullstack, ai]   # hidden in `backend` variant
```

Built-in variants: `full`, `backend`, `fullstack`, `ai`. Add new ones by adding
new tags to bullets and running with `--input variant=<name>` (or by adding
the name to `DEFAULT_VARIANTS` in `build.py`).

## Customizing the look

All theming lives in a single block near the top of `template/cv.typ`:

```typst
#let font-body = "Carlito"
#let font-head = "Carlito"

#let color-ink     = rgb("#111827")
#let color-muted   = rgb("#6b7280")
#let color-accent  = rgb("#1e3a5f")
#let color-rule    = rgb("#d1d5db")
#let color-link    = rgb("#1d4ed8")
```

Swap fonts to anything you have installed locally. Good choices for a modern
engineer CV: `Inter`, `IBM Plex Sans`, `Söhne`, `Geist`, `Atkinson Hyperlegible`.

## Writing better bullets

The seeded YAML uses `<TODO:…>` markers wherever an impact metric is missing.
Replace each one with a real number or concrete artifact. A bullet should
ideally read as **Action → Tech → Impact**:

> Cut p99 latency on `/availability` from 1.2s to 180ms by batching the
> per-spot lookup into one SQL `IN (…)` query (Spring Boot, MSSQL).

If you can't put a number on it, name the artifact: which service, which
client, which migration, which library you authored.

## Version control

Treat `cv.yaml` like source code:

```bash
git init
git add data/ template/ build.py README.md
echo "output/" >> .gitignore
git commit -m "cv: initial Typst + YAML setup"
```

Then branch per application if you want job-specific tweaks without forking
the whole thing.
