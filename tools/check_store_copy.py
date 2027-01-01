#!/usr/bin/env python3
"""Verify store/sheet_config.py against the frames and the HTML that drew them.

Two halves a script can hold:
  * an entry sourced from "html" must still appear in the committed HTML frames;
  * the record must cover every frame that ships, in order, in both languages.

A "png"-sourced entry cannot be checked here - nothing can read words out of a
PNG - so it is counted and named, not silently trusted. The eye check that
produced it is recorded in the file's own docstring.
"""
import glob
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..")
sys.path.insert(0, os.path.join(ROOT, "store"))

from sheet_config import CONFIG  # noqa: E402

root = os.path.join(ROOT, "store", "screenshots")
bad = []
for loc, frames in CONFIG["frames"].items():
    html = ""
    for path in glob.glob(os.path.join(root, "**", loc, "*.html"), recursive=True):
        html += open(path, encoding="utf-8").read()
    png_only = 0
    for frame in frames:
        if frame.get("source") == "png":
            png_only += 1
            continue
        for line in frame["lines"]:
            for text, _accent in line:
                if text not in html:
                    bad.append("%s/%s: not in the html frames: %s" % (loc, frame.get("i"), text))
    d = os.path.join(root, "app-store", loc)
    have = sorted(n for n in os.listdir(d) if n.endswith(".png")) if os.path.isdir(d) else []
    want = [f["i"] + ".png" for f in frames]
    if have != want:
        bad.append("%s/app-store: holds %d frame(s), the record names %d" % (loc, len(have), len(want)))
    print("%s: %d frame(s) recorded, %d read off the html, %d off the PNG"
          % (loc, len(frames), len(frames) - png_only, png_only))

if bad:
    for line in bad:
        print("::error::store copy: " + line)
    sys.exit(1)
print("store copy ok")
