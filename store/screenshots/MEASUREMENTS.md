# How these frames were measured

Captures are the app's own widget tree at phone size, written by
`test/store_shots_test.dart` into `store/captures`. This set was shot from the
head stamped in `set_config.py` (`captures_commit`), on b53a1b6.

## Geometry

Apple 6.7in: canvas 1290x2796, card top 660, scale 0.98974 (1158/1170).
`bottom` is a canvas y: `canvas_y = 660 + (capture_row - offset) * 0.98974`.

## Method

1. Delete the capture dir, run the widget test, commit the captures alone.
2. Find the gaps on the capture: rows where every sampled pixel is the page
   background. A card edge is not a gap.
3. Put the bottom inside a gap, render, and check the rendered frame for a
   sliced row before believing the arithmetic.
4. Look at every frame in both languages.

A frame is evidence, a layout test is a shape check, and neither substitutes for
the other.

## The set

Apple, three frames: tab_signature 2590/2698, changes 2399/2331, tab_library
2532/2327. Offsets 420, 420, 400: the first puts the crop in the blank band above
the stage card so the app's own name is not printed twice on one frame.

## What is missing, and why

`tab_records` has no full-width gap below its last reachable one inside the Apple
window: the ledger rows run unbroken to the bottom of the capture, so the only
crop ends at row 1049 with a card 27 percent of the canvas tall. It is named
missing rather than cropped short.

Play is empty for a different reason: this repo's harness shoots one size, the
Apple one, and has no 9:16 pass, so there is no Play capture at this head to
build a frame from. An older Play frame would be a picture of a build nobody can
name. Adding the pass is the next step for this app.
