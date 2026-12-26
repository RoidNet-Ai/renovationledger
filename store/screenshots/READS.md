# Frame reads

One line per committed frame: path, who read it, the date, a one-word verdict, and the reason
where the verdict is not clean. A frame with no line here is UNREAD, not passed.

Verdicts: **clean** (both bands whole: the card's first row of text is whole and its last row is
whole with the surface closing), **continuing** (both bands whole, the surface running past the
bottom edge - a legitimate end, rule 15), **sliced** (a row, glyph or control with its bottom or
top taken off - a defect), **unread**.

Why this set is here at all: it was outside the thirteen repos the lane started with. The frames
were in the tree and no record existed, so main brought the repo in on 26 Dec 09:01 - the standard
applies to every set, not to a list. Nothing about the frames changed for this read; only the
reading did.

Coverage: the two bands named in the `read` column, cut from the committed png and shown as a crop
scaled to 860px wide (0.65x for a phone frame, 0.42x for iPad) - enough to see a glyph or a control
with its edge taken off, not a 1:1 pixel read. The band between them was not read frame by frame;
it is app content between the composer's headline and the card's last row, and the gate measures
its size. A frame is clean *of the bands read*, which is what the column is for, so a later reader
can audit the claim rather than trust it.

Read against the committed files at 1c6fcc8 (main, 26 Dec 09:03).

| frame | reader | date | read | verdict | note |
|---|---|---|---|---|---|
| app-store/ar/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card closes above the edge |
| app-store/ar/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |
| app-store/ar/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |
| app-store/en/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |
| app-store/en/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |
| app-store/en/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |
| google-play/ar/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |
| google-play/ar/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |
| google-play/en/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |
| google-play/en/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |

Counts: 10 frames, 10 read, 10 clean, 0 continuing, 0 sliced, 0 unread.
