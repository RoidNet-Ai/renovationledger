# -*- coding: utf-8 -*-
"""The Renovation Budget Ledger store set, frame by frame.

Every frame is a real capture from store/captures, written by the app's own
widget test (test/store_shots_test.dart). Nothing here draws an app screen: if a
capture is missing the frame cannot be built.

`offset` moves the capture up inside the card, in capture pixels (the captures
are 1170 wide, three device pixels to the logical point). Each number below was
measured on this app's own captures, never copied from another app's set.
"""

APP = {
    "name_en": "Renovation Budget Ledger",
    "name_ar": "دفتر ميزانية الترميم",
    "palette": dict(primary="#2F4858", paper="#F5F3EF", accent="#C97B2E", ink="#1A1A18"),
    "motif": "wallet",
    "captures_dir": "store/captures",
    # Play is its own capture pass: the same screens and seeds shot at 1170x1640,
    # which renders to 1379px of card inside the 1405px the Play page has under
    # the card top. A whole screen fits, so no Play frame needs a crop.
    "captures_dir_play": "store/captures_play",
    # The iPad set is its own capture pass at 2064x2752 with a device pixel ratio
    # of 2, so the app lays out at 1032 logical points: a tablet layout, not a
    # phone capture enlarged.
    "captures_dir_tablet": "store/captures_tablet",
    "captures_commit": "749c0e52d9ea8d788884ce6c176ed15a5ff8c7ee",
    "phone_bottom": True,
}

# capture, offset (en, ar), caption en, caption ar
# iPad crop offsets, in capture rows of the tablet captures.
#
# The Apple offsets cannot be reused here. They were solved against a 1170 px
# phone capture whose app bar and section chrome sit where a tablet's page
# heading does, so the same number cut into the first card and shipped the
# chapter title sliced across the card's top edge in five frames (04, 06, 07,
# 08, 10 in both languages; Musa's review of the iPad set, issue #64).
#
# The tablet capture starts on a section label and the page's own heading
# ("HOME / My project", "REPORTS / Reports", "Choosing the contractor"), never
# on the app's name, so there is nothing to skip: every iPad frame is cut from
# row 0 and shows its heading whole.
OFFSETS_IPAD = {name: 0 for name in (
    "tab_signature", "changes", "tab_library", "chapter_contractor",
    "tab_tools", "tool_remaining", "chapter_budget", "chapter_payments",
    "profile", "chapter_handover",
)}

APPLE = [
    # 420 lands in the blank band above the stage card, so the app's own name
    # and kicker are not printed twice on one frame. Bottoms measured at
    # b53a1b6: each ends in a gap, in this app's own rows.
    ("tab_signature", (360, 358),
     "The whole job on one line: three months of payments in order",
     "المشروع كله على خط واحد: ثلاثة أشهر من الدفعات بالترتيب",
     None, (2590, 2698)),
    # The change order, which moves the total only once it is approved.
    # en starts at 500, not 420: at 420 the app's own scroll had already clipped
    # the card's intro paragraph, and one orphan line ("pending ones do not.")
    # sat at the card's top edge reading as a cut sentence. Rows 473-521 are a
    # blank band between that paragraph and the figures, so the crop starts
    # there. The bottom keeps the same capture row it had (2177), which is the
    # gap the set was measured to end in: 660 + (2177 - 500) * 0.98974 = 2320.
    ("changes", (500, 420),
     "A change moves the total only once you approve it",
     "التغيير لا يحرك المبلغ الكلي قبل اعتمادك",
     None, (2320, 2331)),
    # The clauses and the snag list, before the last payment.
    ("tab_library", (400, 400),
     "The clauses and the snag list, before the last payment",
     "البنود وقائمة الملاحظات قبل الدفعة الأخيرة",
     None, (2532, 2327)),
    ("chapter_contractor", (400, 400),
     "Choose the contractor with clear checks",
     "اختر المقاول بفحوص واضحة",
     None, (2532, 2327)),
    ("tab_tools", (400, 400),
     "Calculators for what is left and what changed",
     "حاسبات للمتبقي ولما تغير",
     None, (2532, 2327)),
    ("tool_remaining", (0, 0),
     "See the money left before the next stage",
     "اعرف المال المتبقي قبل المرحلة التالية",
     None, (2532, 2327)),
    ("chapter_budget", (400, 400),
     "Plan the budget before work starts",
     "خطط للميزانية قبل بدء العمل",
     None, (2532, 2327)),
    ("chapter_payments", (400, 400),
     "Pay by stage, not by promise",
     "ادفع حسب المرحلة، لا حسب الوعد",
     None, (2532, 2327)),
    ("profile", (0, 0),
     "The project details on one page",
     "تفاصيل المشروع في صفحة واحدة",
     None, (2532, 2327)),
    ("chapter_handover", (400, 400),
     "Handover and snag list before final payment",
     "التسليم وقائمة الملاحظات قبل الدفعة الأخيرة",
     None, (2532, 2327)),
]

# Play frames come from their own capture pass at 1170x1640, not from the Apple
# captures: the same screens and seeds at a viewport that fits the Play page, so
# the card is 1379px at most and the page edge never decides a cut. Each frame
# starts at row 0, the app's own top bar, and ends in a band with no card: the
# numbers are (rows kept) x 0.84103, in canvas pixels.
PLAY = [
    # en keeps rows 0-1344 (card 1130px), ar 0-1275 (1072px).
    ("changes", (0, 0),
     "A change moves the total only once you approve it",
     "التغيير لا يحرك المبلغ الكلي قبل اعتمادك",
     None, (1670, 1612)),
    # tab_records is not in this set. Its list card runs from 1049 to 1183 and
    # clips its own last row ("Second fix and sockets") mid-glyph at the card's
    # bottom edge, the same way renewalguard's records card does: any frame of it
    # ships a sliced word, whichever band the crop ends in.
    # en keeps rows 0-1317 (1108px), ar 0-1179 (991px).
    ("tab_library", (0, 0),
     "The clauses and the snag list, before the last payment",
     "البنود وقائمة الملاحظات قبل الدفعة الأخيرة",
     None, (1648, 1531)),
    ("tab_signature", (0, 0),
     "The whole job on one line",
     "المشروع كله على خط واحد",
     None, (1670, 1612)),
    ("tab_tools", (0, 0),
     "Calculators for what is left and what changed",
     "حاسبات للمتبقي ولما تغير",
     None, (1648, 1531)),
    ("tool_remaining", (0, 0),
     "See the money left before the next stage",
     "اعرف المال المتبقي قبل المرحلة التالية",
     None, (1670, 1612)),
    ("chapter_budget", (0, 0),
     "Plan the budget before work starts",
     "خطط للميزانية قبل بدء العمل",
     None, (1648, 1531)),
    ("profile", (0, 0),
     "The project details on one page",
     "تفاصيل المشروع في صفحة واحدة",
     None, (1648, 1531)),
    ("chapter_handover", (0, 0),
     "Handover and snag list before final payment",
     "التسليم وقائمة الملاحظات قبل الدفعة الأخيرة",
     None, (1648, 1531)),
]

SEARCH = {
    "capture": "tab_signature",
    "claim_en": "Paid, owed and pending",
    "claim_ar": "المدفوع والمتبقي والمعلّق",
    "phone_top": 1080,
    "headline_size": 124,
}

FEATURE = {
    "capture": "tab_signature",
    "promise_en": "Every quote, stage payment and change order on one line, with the balance always visible.",
    "promise_ar": "كل عرض سعر ودفعة مرحلة وأمر تغيير على خط واحد، والرصيد ظاهر دائماً.",
}
