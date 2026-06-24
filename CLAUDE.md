# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A CV generation pipeline: one YAML data file → one Typst template → multiple targeted PDF variants (full, backend, fullstack, ai). The only dependency is the `typst` CLI.

## Build commands

```bash
python3 build.py                      # all variants, with photo
python3 build.py backend ai           # selected variants only
python3 build.py --no-photo           # all variants, no photo

# Direct Typst (no Python needed):
typst compile --root . --input variant=full template/cv.typ output/cv-full.pdf
typst compile --root . --input variant=full --input photo=no template/cv.typ output/cv-full-nophoto.pdf
```

Install Typst on CachyOS/Arch: `sudo pacman -S typst`

## Architecture

- **`data/cv.yaml`** — single source of truth for all CV content
- **`template/cv.typ`** — Typst template; reads `cv.yaml` via `yaml("/data/cv.yaml")`; receives `variant` and `photo` as `sys.inputs`
- **`build.py`** — shells out to `typst compile` for each variant; no Python packages required
- **`output/`** — generated PDFs, not tracked in version control

## Variant filtering logic

In `cv.yaml`, bullets and skill groups carry optional tags:

- **No `tags` field** → appears in every variant
- **`tags: [backend]`** → appears in `full` and the named variants only
- **`variant == "full"`** always shows everything (see `visible()` in `cv.typ:46`)

Skill groups use `variants: [fullstack, ai]` instead of `tags` — same semantics but for entire skill categories (`cv.typ:205`).

Built-in variants: `full`, `backend`, `fullstack`, `ai`. Add a new variant by tagging bullets with the new name and passing `--input variant=<name>` (or adding it to `DEFAULT_VARIANTS` in `build.py:25`).

## Theme / styling

All colors and font fallback chains are defined at `template/cv.typ:26–33`. The font list is an ordered fallback — Typst picks the first installed font. `DejaVu Sans` at the end ensures the build never fails due to missing fonts.

## Photo handling

`photo: "data/photo-placeholder.jpg"` in `cv.yaml`. Pass `--input photo=no` at build time (or use `python3 build.py --no-photo`) to suppress without editing YAML. The `has-photo` logic is at `cv.typ:163`.
