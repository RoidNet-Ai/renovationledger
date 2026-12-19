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
    "captures_commit": None,
}

# capture, offset (en, ar), caption en, caption ar
APPLE = [
    # 340px lands in the blank band above the stage card, so the app's own
    # name and kicker are not printed twice on one frame.
    ("tab_signature", (420, 420), "The whole job on one line: three months of payments in order",
                                  "المشروع كله على خط واحد: ثلاثة أشهر من الدفعات بالترتيب"),
    ("tab_records", (280, 280), "Quotes, stage payments and materials in one ledger",
                                "عروض الأسعار ودفعات المراحل والمواد في دفتر واحد"),
    ("changes", (420, 420), "A change moves the total only once you approve it",
                            "التغيير لا يحرّك الإجمالي قبل اعتمادك"),
    ("tab_library", (400, 400), "The clauses and the snag list, before the last payment",
                                "البنود وقائمة الملاحظات قبل الدفعة الأخيرة"),
]

PLAY = APPLE[:4]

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
