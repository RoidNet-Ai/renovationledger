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

## The Play set: its own capture pass

Play frames do not come from the Apple captures. The Apple captures are
1170x2900 and a Play frame can show only the top (1920-540)/0.84103 = 1640 rows,
so almost every crop would end inside a card. Play instead gets a second capture
pass at 1170x1640, the viewport that fits the Play page whole: 1640 rows render
to 1379px of card, inside the 1405px the page has under the card top, so nothing
is cropped by the page edge. The pass runs through the same widget test with
--dart-define=SHOT_SIZE=1170x1640 --dart-define=CAPTURE_SUBDIR=captures_play, and
set_config points Play at store/captures_play through captures_dir_play.

Both frames start at row 0, the app's own top bar, and end in a band with no
card. The card's bottom is the frame's own bottom (phone_bottom is set per frame,
not shared), because the two languages reach different bands:

| frame | en rows / card | ar rows / card | caption |
| --- | --- | --- | --- |
| changes | 0-1344 / 1130px | 0-1275 / 1072px | a change moves the total only once you approve it |
| tab_library | 0-1317 / 1108px | 0-1179 / 991px | the clauses and the snag list, before the last payment |

tab_records is not in the Play set, and the reason is the app, not the crop: its
list card runs from 1049 to 1183 and clips its own last row ("Second fix and
sockets") mid-glyph at the card's bottom edge. Both bands below it (1184-1231 and
1425-1447) were tried and both shipped a sliced word, so the screen is named
missing. The same clip is worth a look in the app: a list card that cuts a row
reads as breakage on a real phone.

## Re-shot at a3a1e1f, and the search creative is gone from the set

The set was stamped 1e0e1e9, which is not an ancestor of main: the app code moved on (l10n.dart
gained arUnit and countedNoun), so main was merged into the set branch, both capture dirs were
deleted and re-shot, and the stamp moved to the merge commit. Apple captures at the default
1170x2900, Play at 1170x1640 through CAPTURE_SUBDIR=captures_play and SHOT_SIZE=1170x1640 - the pass
this set documents, and the reason a Play frame shows a whole screen instead of a crop. All ten
frames came back byte-identical in both languages.

`graphics/<locale>/search.png` is deleted from the set. It is a 1290x2796 ad creative, not a store
asset, and that folder is the feature-graphic slot: the frame check fails a file there that is not
1024x500, which is how it was found. render.py no longer builds it; the SEARCH block stays in
set_config so a campaign can still produce it.

render.py also used to announce any failed frame check as "a frame carries the framework's debug
banner". It now names the check and points at the lines above, because a misfiled graphic read as a
banner defect sends you looking in the wrong place.

## Apple frame 2 starts at 500, not 420

At 420 the crop opened on the change-order card's intro paragraph, and the app's own scroll had
already clipped that paragraph's first line, so the frame opened on a single orphan line ("pending
ones do not.") sitting at the card's top edge. It read as a sentence cut in half. Rows 473-521 of
store/captures/changes.png are a blank band between that paragraph and the four figures; the crop
starts at 500, inside that band, and the card's rounded top edge still shows. The bottom is 2320
instead of 2399 so the visible window keeps the same capture rows it was measured to end in
(660 + (2177 - 500) * 0.98974 = 2320). Only app-store/en/02.png changed in the re-render; the other
eleven files are byte-identical. The Arabic frame never showed the fragment: its paragraph is
shorter, so the whole paragraph sat above the crop.

## Two rules for the crop, learned the hard way

**A crop boundary must not fall inside a paragraph.** The frame must not open on the tail of a
sentence, and it must not end mid-sentence either. Apple frame 2 shipped one round opening on the
orphan line "pending ones do not." - the app's own scroll had clipped that paragraph's first line,
so the crop boundary landed inside the paragraph and the frame read as a broken app. No checker
would say a word: every pixel it measures is fine, the card starts in a gap, and nothing is sliced
through its middle. Check it by eye, on the first and last visible line of every card in every
frame: the first line must be the start of a sentence and the last line must be the end of one.
This has now bitten twice, both times in English only, because a longer English paragraph overflows
a card that Arabic's shorter copy leaves room in. A set whose Arabic frames are all clean proves
nothing about the English ones.

**A capture size that is not the documented one silently changes the set.** Each store has one
documented capture pass - Apple at 1170x2900, Play at 1170x1640 through CAPTURE_SUBDIR and
SHOT_SIZE. Shooting Play at 1080x1920 instead moved four of five frames while the harness, the
captions and the checks all stayed green: the geometry changed, nothing else did, and nothing
failed. Shoot the documented size, and treat a re-shoot that changes frames you did not mean to
touch as a signal that the capture pass, not the app, is what moved.

## The 6.9-inch Apple set (1320x2868)

App Store Connect's largest required display size. It is the same ten frames, the
same crops and the same captions as the 6.7-inch set: the capture window does not
change (1170x2900), only the canvas does. `canvas2.PROFILES["apple69"]` carries the
geometry, every number the Apple profile's own times k = 1320/1290 = 1.02326, and
`APPLE69 = APPLE` in `set_config.py` keeps the two lists one list. Render it with
`--profile apple69`, into `app-store-69/<locale>/01..10.png`. Measured after the
first render: card top and card bottom land within 0.2% of canvas height of the
6.7-inch frame on all twenty frames, both languages, so the two sets are one
design at two sizes rather than two sets.
