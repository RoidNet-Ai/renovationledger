#!/usr/bin/env python3
"""Verify store/sheet_config.py headlines still exist in the HTML frames."""
import glob, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "store"))
from sheet_config import CONFIG  # noqa: E402

root = os.path.join(os.path.dirname(__file__), "..", "store", "screenshots")
missing = []
for loc, frames in CONFIG["frames"].items():
    html = ""
    for path in glob.glob(os.path.join(root, "**", loc, "*.html"), recursive=True):
        html += open(path, encoding="utf-8").read()
    for frame in frames:
        for line in frame["lines"]:
            for text, _accent in line:
                if text not in html:
                    missing.append((loc, text))
if missing:
    print("MISSING", missing)
    sys.exit(1)
print("store copy ok:", {k: len(v) for k, v in CONFIG["frames"].items()})
