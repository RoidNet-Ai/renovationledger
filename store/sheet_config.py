# -*- coding: utf-8 -*-
"""Store frame copy, read by the shared price gate (gate-35).

Every line is the headline printed on the frame of the same index in
store/screenshots/app-store/<lang>/, and `source` says where the copy was read
from: "html" where the frame's own committed HTML carries it, "png" where the
frame is PNG-only and the words were read off the image (English confirmed by
OCR of each frame, Arabic read frame by frame).

This is a record of the copy, not a generator. The frames are drawn by
store/screenshots/tools/render.py from store/captures; the captions it prints
live in set_config.py, and this file must agree with them. tools/check_store_copy.py
holds the half a script can: that the html-sourced lines are still in the html,
and that the record covers every frame that ships.
"""

CONFIG = {
    "frames": {
        "en": [
            {"i": "01", "capture": "tab_signature", "source": "html",
             "lines": [[("The whole job on one line: three months of payments in order", False)]], "sub": ""},
            {"i": "02", "capture": "changes", "source": "html",
             "lines": [[("A change moves the total only once you approve it", False)]], "sub": ""},
            {"i": "03", "capture": "tab_library", "source": "html",
             "lines": [[("The clauses and the snag list, before the last payment", False)]], "sub": ""},
            {"i": "04", "capture": "chapter_contractor", "source": "png",
             "lines": [[("Choose the contractor with clear checks", False)]], "sub": ""},
            {"i": "05", "capture": "tab_tools", "source": "png",
             "lines": [[("Calculators for what is left and what changed", False)]], "sub": ""},
            {"i": "06", "capture": "tool_remaining", "source": "png",
             "lines": [[("See the money left before the next stage", False)]], "sub": ""},
            {"i": "07", "capture": "chapter_budget", "source": "png",
             "lines": [[("Plan the budget before work starts", False)]], "sub": ""},
            {"i": "08", "capture": "chapter_payments", "source": "png",
             "lines": [[("Pay by stage, not by promise", False)]], "sub": ""},
            {"i": "09", "capture": "profile", "source": "png",
             "lines": [[("The project details on one page", False)]], "sub": ""},
            {"i": "10", "capture": "chapter_handover", "source": "png",
             "lines": [[("Handover and snag list before final payment", False)]], "sub": ""},
        ],
        "ar": [
            {"i": "01", "capture": "tab_signature", "source": "html",
             "lines": [[("المشروع كله على خط واحد: ثلاثة أشهر من الدفعات بالترتيب", False)]], "sub": ""},
            # Read off the frame, not the html: the committed ar/02.html still says
            # "التغيير لا يحرّك الإجمالي قبل اعتمادك", which is not what the PNG
            # prints. The frame is the asset that ships, so it wins.
            {"i": "02", "capture": "changes", "source": "png",
             "lines": [[("التغيير لا يحرك المبلغ الكلي قبل اعتمادك", False)]], "sub": ""},
            {"i": "03", "capture": "tab_library", "source": "html",
             "lines": [[("البنود وقائمة الملاحظات قبل الدفعة الأخيرة", False)]], "sub": ""},
            {"i": "04", "capture": "chapter_contractor", "source": "png",
             "lines": [[("اختر المقاول بفحوص واضحة", False)]], "sub": ""},
            {"i": "05", "capture": "tab_tools", "source": "png",
             "lines": [[("حاسبات للمتبقي ولما تغير", False)]], "sub": ""},
            {"i": "06", "capture": "tool_remaining", "source": "png",
             "lines": [[("اعرف المال المتبقي قبل المرحلة التالية", False)]], "sub": ""},
            {"i": "07", "capture": "chapter_budget", "source": "png",
             "lines": [[("خطط للميزانية قبل بدء العمل", False)]], "sub": ""},
            {"i": "08", "capture": "chapter_payments", "source": "png",
             "lines": [[("ادفع حسب المرحلة، لا حسب الوعد", False)]], "sub": ""},
            {"i": "09", "capture": "profile", "source": "png",
             "lines": [[("تفاصيل المشروع في صفحة واحدة", False)]], "sub": ""},
            {"i": "10", "capture": "chapter_handover", "source": "png",
             "lines": [[("التسليم وقائمة الملاحظات قبل الدفعة الأخيرة", False)]], "sub": ""},
        ],
    },
    "brand": {"en": ("Renovation Budget Ledger", "", []), "ar": ("دفتر ميزانية الترميم", "", [])},
}
