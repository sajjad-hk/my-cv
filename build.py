#!/usr/bin/env python3
"""
Build CV variants by shelling out to the `typst` CLI.

Install Typst:
    Arch/CachyOS:  sudo pacman -S typst
    macOS:         brew install typst
    Other:         https://github.com/typst/typst/releases

Usage:
    python3 build.py                       # all variants, with photo
    python3 build.py backend ai            # selected variants
    python3 build.py --no-photo            # all variants, no photo
    python3 build.py backend --no-photo    # combinations
"""
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).parent
TEMPLATE = ROOT / "template" / "cv.typ"
OUTPUT_DIR = ROOT / "output"

DEFAULT_VARIANTS = ["full", "backend", "fullstack", "ai"]


def check_typst() -> None:
    if shutil.which("typst") is None:
        print("ERROR: `typst` not found on PATH.", file=sys.stderr)
        print("Install it:", file=sys.stderr)
        print("  Arch/CachyOS:  sudo pacman -S typst", file=sys.stderr)
        print("  macOS:         brew install typst", file=sys.stderr)
        print("  Other:         https://github.com/typst/typst/releases", file=sys.stderr)
        sys.exit(1)


def build(variant: str, with_photo: bool) -> Path:
    OUTPUT_DIR.mkdir(exist_ok=True)
    suffix = "" if with_photo else "-nophoto"
    out = OUTPUT_DIR / f"cv-{variant}{suffix}.pdf"
    cmd = [
        "typst", "compile",
        "--root", str(ROOT),
        "--input", f"variant={variant}",
    ]
    if not with_photo:
        cmd += ["--input", "photo=no"]
    cmd += [str(TEMPLATE), str(out)]
    note = "  [no photo]" if not with_photo else ""
    print(f"  -> compiling '{variant}'{note} → {out.relative_to(ROOT)}")
    subprocess.run(cmd, check=True)
    return out


def main() -> None:
    check_typst()
    args = sys.argv[1:]
    with_photo = "--no-photo" not in args
    variants = [a for a in args if not a.startswith("--")] or DEFAULT_VARIANTS
    note = "  [no photo]" if not with_photo else ""
    print(f"Building {len(variants)} variant(s): {', '.join(variants)}{note}")
    for v in variants:
        build(v, with_photo)
    print("Done.")


if __name__ == "__main__":
    main()
