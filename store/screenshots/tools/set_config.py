# -*- coding: utf-8 -*-
"""The Renovation Budget Ledger store set, frame by frame.

Every frame is a real capture of the app's own widget tree, written by
`test/store_shots_test.dart`. Nothing here draws an app screen: if a capture is
missing the frame cannot be built.

A frame names the capture, the row of that capture the card starts on (`off`),
how many capture rows the card shows (`rows`), and the headline in both
languages. Rows are in the capture's own pixels, one number per language,
because the same sentence wraps differently in Arabic and English and the card
has to end in a band with no card pixel and no ink.

The captures were shot at the head of this set's build (1.1.0+2), in three
passes: Apple phone 1170x2900, Play 1170x1640, iPad 2064x2752.
"""

APP = {
    "name_en": "Renovation Budget Ledger",
    "name_ar": "دفتر ميزانية الترميم",
    "palette": dict(primary="#2F4858", paper="#F5F3EF", accent="#C97B2E", ink="#1A1A18"),
    "motif": "wallet",
    "captures_dir": "store/captures",
    "captures_dir_play": "store/captures_play",
    "captures_dir_ipad": "store/captures_ipad",
    "captures_commit": "c0c1efa",
    "headline_center": True,
}

# The Apple set: ten frames per language, iPhone 6.7in (1290x2796) and the same
# ten at iPad 13in (2064x2752). The change order comes first because it is the
# one thing this app does that a spreadsheet does not.
APPLE = [
    dict(capture="changes", off=(0, 0), rows=(2086, 2005),
         cap_en="A change moves the total only once you approve it",
         cap_ar="التغيير لا يحرّك الإجمالي قبل اعتمادك"),
    dict(capture="tab_signature", off=(560, 560), rows=(1900, 1900),
         cap_en="Paid, committed and still owed, on one line",
         cap_ar="المدفوع والملتزم والمتبقي على خط واحد"),
    dict(capture="tab_records", off=(400, 400), rows=(1474, 1399),
         cap_en="Every quote, payment and change order in one list",
         cap_ar="كل عرض ودفعة وأمر تغيير في قائمة واحدة"),
    dict(capture="tab_library", off=(257, 110), rows=(2010, 2010),
         cap_en="The clauses and the snag list, before the first argument",
         cap_ar="البنود وقائمة الملاحظات قبل أول خلاف"),
    dict(capture="profile", off=(0, 0), rows=(2150, 2150),
         cap_en="The job on one page: budget, safety extra and rooms",
         cap_ar="المشروع في صفحة واحدة: الميزانية والاحتياطي والغرف"),
    dict(capture="tab_tools", off=(0, 0), rows=(2150, 2150),
         cap_en="Seven calculators for the money questions of a build",
         cap_ar="سبع حاسبات لأسئلة المال في الترميم"),
    dict(capture="tool_remaining", off=(0, 0), rows=(944, 863),
         cap_en="What is left of the budget, the moment you ask",
         cap_ar="ما تبقى من الميزانية في اللحظة التي تسأل"),
    dict(capture="tool_paint", off=(0, 0), rows=(1207, 1196),
         cap_en="Litres of paint for the walls, from the wall area",
         cap_ar="لترات الدهان للجدران من مساحة الجدران"),
    dict(capture="tool_stage", off=(0, 0), rows=(1207, 1207),
         cap_en="A stage payment as a share of the contract",
         cap_ar="دفعة المرحلة كنسبة من العقد"),
    dict(capture="record_editor", off=(0, 0), rows=(828, 828),
         cap_en="One question per page, so a change order takes a minute",
         cap_ar="سؤال واحد في كل صفحة، فيأخذ أمر التغيير دقيقة"),
]

# Play is its own capture pass at 1170x1640: the same screens and seeds at a
# viewport that fits the Play page, so no Play frame needs a crop.
# Play is its own capture pass at 1170x1640: the same screens and seeds at a
# viewport that fits the Play page. Each frame ends in a band with no card,
# so the page edge never decides a cut.
PLAY = [
    dict(capture="changes", off=(0, 0), rows=(1180, 1180),
         cap_en="A change moves the total only once you approve it",
         cap_ar="التغيير لا يحرّك الإجمالي قبل اعتمادك"),
    dict(capture="tab_signature", off=(0, 0), rows=(1200, 1200),
         cap_en="Paid, committed and still owed, on one line",
         cap_ar="المدفوع والملتزم والمتبقي على خط واحد"),
    dict(capture="tab_records", off=(380, 380), rows=(850, 850),
         cap_en="Every quote, payment and change order in one list",
         cap_ar="كل عرض ودفعة وأمر تغيير في قائمة واحدة"),
    dict(capture="tab_library", off=(0, 0), rows=(1060, 1060),
         cap_en="The clauses and the snag list, before the first argument",
         cap_ar="البنود وقائمة الملاحظات قبل أول خلاف"),
    dict(capture="profile", off=(0, 0), rows=(1423, 1423),
         cap_en="The job on one page: budget, safety extra and rooms",
         cap_ar="المشروع في صفحة واحدة: الميزانية والاحتياطي والغرف"),
    dict(capture="tab_tools", off=(0, 0), rows=(870, 870),
         cap_en="Seven calculators for the money questions of a build",
         cap_ar="سبع حاسبات لأسئلة المال في الترميم"),
    dict(capture="tool_remaining", off=(0, 0), rows=(1233, 1233),
         cap_en="What is left of the budget, the moment you ask",
         cap_ar="ما تبقى من الميزانية في اللحظة التي تسأل"),
    dict(capture="tool_paint", off=(0, 0), rows=(1249, 1249),
         cap_en="Litres of paint for the walls, from the wall area",
         cap_ar="لترات الدهان للجدران من مساحة الجدران"),
]

# The iPad set is the Apple list, shot at the tablet window: the app lays itself
# out at 1032 points, so these are tablet screens, not a phone card enlarged.
# The iPad set is the same app at the tablet window (2064x2752), screen by
# screen the dense ones: at tablet size a four-card screen fills the whole
# frame with four colour blocks, so the list and detail screens carry this set.
# The iPad set is the same app at the tablet window (2064x2752). Two screens
# are not in it: the ledger carries the free-entry counter and the settings
# page carries the free tier, and a store frame may not say either word.
# The iPad set is the same app at the tablet window (2064x2752), ten screens.
# The settings page is not in it: it carries the free tier in words, and a
# store frame may not say that. The ledger is, cropped below its own counter
# for the same reason.
IPAD = [
    dict(capture="tab_records", off=(1520, 1520), rows=(1230, 1230),
         cap_en="Every quote, payment and change order in one list",
         cap_ar="كل عرض ودفعة وأمر تغيير في قائمة واحدة"),
    dict(capture="tab_library", off=(206, 206), rows=(1845, 1845),
         cap_en="The clauses and the snag list, before the first argument",
         cap_ar="البنود وقائمة الملاحظات قبل أول خلاف"),
    dict(capture="profile", off=(0, 0), rows=(1850, 1850),
         cap_en="The job on one page: budget, safety extra and rooms",
         cap_ar="المشروع في صفحة واحدة: الميزانية والاحتياطي والغرف"),
    dict(capture="tab_tools", off=(0, 0), rows=(1850, 1850),
         cap_en="Seven calculators for the money questions of a build",
         cap_ar="سبع حاسبات لأسئلة المال في الترميم"),
    dict(capture="changes", off=(0, 0), rows=(1408, 1408),
         cap_en="A change moves the total only once you approve it",
         cap_ar="التغيير لا يحرّك الإجمالي قبل اعتمادك"),
    dict(capture="tool_remaining", off=(0, 0), rows=(714, 714),
         cap_en="What is left of the budget, the moment you ask",
         cap_ar="ما تبقى من الميزانية في اللحظة التي تسأل"),
    dict(capture="tool_paint", off=(0, 0), rows=(772, 772),
         cap_en="Litres of paint for the walls, from the wall area",
         cap_ar="لترات الدهان للجدران من مساحة الجدران"),
    dict(capture="tool_stage", off=(0, 0), rows=(779, 779),
         cap_en="A stage payment as a share of the contract",
         cap_ar="دفعة المرحلة كنسبة من العقد"),
    dict(capture="record_editor", off=(0, 0), rows=(552, 552),
         cap_en="One question per page, so a change order takes a minute",
         cap_ar="سؤال واحد في كل صفحة، فيأخذ أمر التغيير دقيقة"),
    dict(capture="project", off=(0, 0), rows=(552, 552),
         cap_en="Name the job, set the budget, add the rooms",
         cap_ar="سمِّ المشروع، حدد الميزانية، أضف الغرف"),
]

FEATURE = {
    "capture": "changes",
    "promise_en": "Every quote, stage payment and change order on one line, with the balance always visible.",
    "promise_ar": "كل عرض سعر ودفعة مرحلة وأمر تغيير على خط واحد، والرصيد ظاهر دائماً.",
}

HEADER = {
    "capture": "changes",
    "claim_en": "The money side of a renovation",
    "claim_ar": "الجانب المالي من الترميم",
}

SEARCH = {
    "capture": "changes",
    "claim_en": "Paid, owed and pending",
    "claim_ar": "المدفوع والمتبقي والمعلّق",
}
