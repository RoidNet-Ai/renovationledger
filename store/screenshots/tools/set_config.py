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
    "captures_commit": "1e0e1e949b7cf705ab27e5021fe282a978fca71c",
    "phone_bottom": True,
}

# capture, offset (en, ar), caption en, caption ar
APPLE = [
    # 420 lands in the blank band above the stage card, so the app's own name
    # and kicker are not printed twice on one frame. Bottoms measured at
    # b53a1b6: each ends in a gap, in this app's own rows.
    ("tab_signature", (420, 420),
     "The whole job on one line: three months of payments in order",
     "المشروع كله على خط واحد: ثلاثة أشهر من الدفعات بالترتيب",
     None, (2590, 2698)),
    # The change order, which moves the total only once it is approved.
    ("changes", (420, 420),
     "A change moves the total only once you approve it",
     "التغيير لا يحرّك الإجمالي قبل اعتمادك",
     None, (2399, 2331)),
    # The clauses and the snag list, before the last payment.
    ("tab_library", (400, 400),
     "The clauses and the snag list, before the last payment",
     "البنود وقائمة الملاحظات قبل الدفعة الأخيرة",
     None, (2532, 2327)),
]

# Play is empty here on purpose. This repo's capture harness shoots one size,
# the Apple one; it has no 9:16 pass, so there is no Play capture to build a
# frame from at b53a1b6, and an older Play frame would be a picture of a build
# nobody can name. Adding the pass is the next step for this app, not a crop.
PLAY = []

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
