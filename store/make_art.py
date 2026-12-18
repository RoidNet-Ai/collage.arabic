#!/usr/bin/env python3
"""Store art for Arabic Photo Collage.

The kit that draws this lives in RoidNet-Ai/roidnet-workflows under store-sheet:
the template, the sizes, the per-store frame limits and the four gates are
shared, so a new app inherits them instead of copying them. This repo supplies
only its own palette names, its copy and its captures, in store/sheet_config.py.

    STORE_SHEET_PATH=/path/to/roidnet-workflows/store-sheet \
        python3 store/make_art.py

The iPad set is the one size the kit cannot draw yet: it composes a phone device
at every size, so store/tablet.py writes 2064x2752 from the app's own tablet
captures (raw-ipad) after the kit has written everything else.
"""
from __future__ import annotations

import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

sys.path.insert(0, os.environ.get(
    'STORE_SHEET_PATH',
    os.path.join(ROOT, '..', 'roidnet-workflows', 'store-sheet')))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import tablet  # noqa: E402
from sheet import render  # noqa: E402
from sheet_config import CONFIG  # noqa: E402

if __name__ == '__main__':
    render.run(ROOT, CONFIG)
    tablet.render(ROOT, CONFIG)
