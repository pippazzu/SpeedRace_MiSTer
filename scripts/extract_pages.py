#!/usr/bin/env python3
"""Extract the scanned page images from the source PDFs at native resolution.

Each PDF page holds one embedded scan. The scan is decoded and saved as PNG
(lossless), without any resampling. Only lossless quarter turns are applied,
from ROTATE below, so that schematic text reads upright.

Usage: python scripts/extract_pages.py
Output: schematics/wheels/<prefix>-pNN.png, schematics/MANIFEST.txt
"""
import hashlib
import pathlib
import sys

import pypdf
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCES = {
    "wheels-sch": ROOT / "sources/wheels/midway wheels Schematics with Probe Analysis.pdf",
    "wheels-ops": ROOT / "sources/wheels/wheels General Operations and IC Diagnostics.pdf",
}
# Quarter turns counter-clockwise per page (PIL rotate angle), settled by
# looking at each page. Pages not listed are left as scanned.
ROTATE = {
    "wheels-sch": {n: 90 for n in range(1, 12)},
    "wheels-ops": {6: 270},  # board component layout, scanned sideways
}
OUT = ROOT / "schematics/wheels"


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    lines = []
    for prefix, pdf in SOURCES.items():
        reader = pypdf.PdfReader(str(pdf))
        for n, page in enumerate(reader.pages, 1):
            imgs = list(page.images)
            if len(imgs) != 1:
                print(f"{prefix} page {n}: {len(imgs)} images, expected 1", file=sys.stderr)
                return 1
            im = imgs[0].image
            w0, h0 = im.size
            angle = ROTATE[prefix].get(n, 0)
            if angle:
                im = im.rotate(angle, expand=True)  # quarter turn: lossless
            path = OUT / f"{prefix}-p{n:02d}.png"
            im.save(path)
            digest = hashlib.sha256(path.read_bytes()).hexdigest()[:16]
            lines.append(f"{path.relative_to(ROOT).as_posix()}  scan {w0}x{h0}  "
                         f"rot {angle}  saved {im.size[0]}x{im.size[1]}  mode {im.mode}  sha256/16 {digest}")
    (ROOT / "schematics/MANIFEST.txt").write_text("\n".join(lines) + "\n")
    print("\n".join(lines))
    return 0


if __name__ == "__main__":
    sys.exit(main())
