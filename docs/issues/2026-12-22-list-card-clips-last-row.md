# The Spend list card clips its own last row

Found while shooting the Play set on 2026-12-22, at head b53a1b6.

`tab_records` (the Spend list) draws its records inside one card that runs from
capture row 1049 to row 1183 in a 1170-wide capture. The card ends mid-row: the
last row, "Second fix and sockets $1,900", is cut horizontally at the card's own
bottom edge, so the subtitle under it is half drawn.

The art pass found it because every frame of that screen shipped a sliced word,
whichever band the crop ended in. It is not a crop problem: the clip is in the
capture, so it is on the screen for a real user too, at the end of a list.

What to fix: the list card should either size itself to its rows or scroll with a
fade or a scrollbar, rather than cutting a row at a fixed height.

Effect on the store set: `tab_records` is named missing in
`store/screenshots/MEASUREMENTS.md` and is not in the Apple or the Play set until
this is fixed.
