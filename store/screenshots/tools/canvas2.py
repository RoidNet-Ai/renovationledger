# -*- coding: utf-8 -*-
"""Canvas layouts per store: Apple 6.7in 1290x2796, Google Play 1080x1920 (9:16)."""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from framelib import fonts_css, icon, MOTIFS, darken

PROFILES = {
    # Every number of the frame lives here: change a canvas by changing these,
    # never by editing the CSS strings below.
    "apple": dict(W=1290, H=2796, brand_top=104, brand_size=34, dot=64, icon=34, inset=96,
                  head_top=250, steps=(104, 92, 84, 76), sub=44, sub_small=40, sub_w=1000,
                  sub_gap=84, head_gap=110, phone_inset=66, phone_w=1158,
                  phone_scale=2.9242, dot_radius=20, screen_min=700, floor=1700, radius=66, cap_lo=520, cap_hi=1120,
                  bottom=2650),
    # iPhone 6.9in: the same canvas at 1320x2868, the largest display App Store
    # Connect asks for. Every number is the Apple set's own times
    # k = 1320/1290 = 1.02326, so the two sets are one design at two sizes.
    "apple69": dict(W=1320, H=2868, brand_top=106, brand_size=35, dot=66, icon=35, inset=98,
                    head_top=256, steps=(106, 94, 86, 78), sub=45, sub_small=41, sub_w=1023,
                    sub_gap=86, head_gap=113, phone_inset=68, phone_w=1185,
                    phone_scale=1185/396.0, dot_radius=20, screen_min=716, floor=1740,
                    radius=68, cap_lo=532, cap_hi=1146, bottom=2712),
    # iPad 13in: the same canvas rules at 2064x2752, the size App Store Connect
    # takes for a 13-inch iPad. Every number is the Apple set's own multiplied
    # by k = 2064/1290 = 1.6, so the two sets are one design at two sizes.
    "ipad": dict(W=2064, H=2752, brand_top=166, brand_size=54, dot=102, icon=54, inset=154,
                 head_top=400, steps=(166, 147, 134, 122), sub=70, sub_small=64, sub_w=1600,
                 sub_gap=134, head_gap=176, phone_inset=106, phone_w=1852,
                 phone_scale=1852/396.0, dot_radius=32, screen_min=1120, floor=2600, radius=106,
                 cap_lo=1056, cap_hi=1792, bottom=2560),
    "play": dict(W=1080, H=1920, brand_top=74, brand_size=26, dot=48, icon=26, inset=70,
                 head_top=170, steps=(84, 74, 68, 62), sub=33, sub_small=29, sub_w=817,
                 sub_gap=56, head_gap=77, phone_inset=48, phone_w=984,
                 phone_scale=984/396.0, dot_radius=14, screen_min=440, floor=980, radius=46, cap_lo=540, cap_hi=800,
                 bottom=1760),
}


def canvas_html(p, lang, app_name, headline, sub, phone_inner, motif="list",
                phone_top="auto", phone_scale=None, headline_size=None, profile="apple",
                phone_h=None, phone_bottom=None, center=False):
    pr = PROFILES[profile]
    W, H = pr["W"], pr["H"]
    if phone_scale is None:
        phone_scale = pr["phone_scale"]
    rtl = lang == "ar"
    fam = "'Almarai', sans-serif" if rtl else "'Noto Sans', 'Almarai', sans-serif"
    hlen = len(headline) * (0.95 if rtl else 1.0)
    hlen = max(hlen, 12)
    steps = pr["steps"]
    if headline_size is not None:
        size = headline_size
    elif hlen > 56:
        size = steps[3]
    elif hlen > 44:
        size = steps[2]
    elif hlen > 34:
        size = steps[1]
    else:
        size = steps[0]
    sub_size = pr["sub"] if len(sub or "") < 78 else pr["sub_small"]
    nlines = headline.count("\n") + 1
    sub_top = pr["head_top"] + int(size * 1.09) * nlines + int(pr["inset"] * 0.42)
    text_w = pr["sub_w"]
    sub_html = ""
    lines = 0
    if sub:
        per_line = max(16, int(text_w / (sub_size * 0.52)))
        lines = max(1, -(-len(sub) // per_line))
        sub_html = (f"<div class='sub' style='top:{sub_top}px;font-size:{sub_size}px;"
                    f"max-width:{text_w}px;color:rgba(255,255,255,.88)'>{sub}</div>")
    if sub:
        auto_top = sub_top + int(lines * sub_size * 1.38) + pr["sub_gap"]
    else:
        auto_top = pr["head_top"] + int(size * 1.09) * nlines + pr["head_gap"]
    if phone_top == "auto":
        phone_top = min(pr["cap_hi"], max(pr["cap_lo"], auto_top))
    cap = H - phone_top + int(30 * W / 1290)
    # Card height: the build fills this in from a measurement pass. Left as the
    # frame-bottom cap here so the HTML renders sensibly on its own.
    if phone_bottom is True:
        phone_bottom = pr["bottom"]
    if phone_bottom is not None:
        # The set is read as one design and the eye reads the bottom line: every
        # frame ends at the same y, and the crop offset is solved per screen so
        # the cut still lands in a band with no card pixel and no ink.
        phone_h = int(phone_bottom) - phone_top
    # A requested height is the height of the crop the card holds, so it is used
    # as given. The floor and the cap are what this canvas has room for, and
    # neither may override the crop: the floor left blank paper under the Apple
    # cards, and the cap clipped the bottom fifth off every Play frame in the
    # fleet - real pixels of a screen nobody could see all of. A card that does
    # not fit is a composition error, so it is refused here and the profile's
    # phone width is what has to change.
    if phone_h is None:
        phone_h = cap
    else:
        phone_h = int(phone_h)
        if phone_h > cap:
            raise SystemExit(
                "card height: the crop needs %d px, this canvas has %d at this "
                "caption - narrow the profile's phone_w to %d px"
                % (phone_h, cap, int(pr["phone_w"] * cap / phone_h)))

    k = W / 1290.0
    return f"""<!doctype html><html lang="{lang}" dir="{'rtl' if rtl else 'ltr'}"><head>
<meta charset="utf-8"><style>{fonts_css(rtl)}
*{{box-sizing:border-box;margin:0;padding:0}}
body{{width:{W}px;height:{H}px;overflow:hidden;background:#000}}
.canvas{{position:relative;width:{W}px;height:{H}px;overflow:hidden;
  background:linear-gradient(163deg, {p.primary} 0%, {p.deep} 62%, {darken(p.deep,0.25)} 100%);
  font-family:{fam};color:#fff}}
.glow{{position:absolute;border-radius:50%;
  background:radial-gradient(circle, rgba(255,255,255,.18) 0%, rgba(255,255,255,0) 70%)}}
.brand{{position:absolute;top:{pr['brand_top']}px;inset-inline-start:{pr['inset']}px;
  inset-inline-end:{pr['inset']}px;display:flex;align-items:center;gap:{int(24*k)}px;
  font-size:{pr['brand_size']}px;font-weight:700;letter-spacing:.06em;text-transform:uppercase}}
.brand .dot{{width:{pr['dot']}px;height:{pr['dot']}px;border-radius:{pr['dot_radius']}px;
  display:flex;align-items:center;justify-content:center;flex:0 0 auto}}
.canvas.center .headline,.canvas.center .sub{{text-align:center}}
.headline{{position:absolute;top:{pr['head_top']}px;inset-inline-start:{pr['inset']}px;
  inset-inline-end:{pr['inset']}px;font-weight:800;line-height:1.09;letter-spacing:-0.01em}}
.sub{{position:absolute;inset-inline-start:{pr['inset']}px;inset-inline-end:{pr['inset']}px;
  font-weight:400;line-height:1.36}}
.phone{{position:absolute;inset-inline-start:{pr['phone_inset']}px;width:{pr['phone_w']}px;
  top:{phone_top}px;height:{phone_h}px;border-radius:{pr['radius']}px;overflow:hidden;background:{p.paper};
  box-shadow:0 50px 130px rgba(0,0,0,.34)}}
.scaler{{position:absolute;top:0;left:0;width:396px;transform-origin:top left;transform:scale({phone_scale})}}
.screen{{width:396px;min-height:{pr['screen_min']}px;position:relative}}
</style></head><body data-card-scale="{phone_scale}" data-card-floor="{pr['floor']}" data-card-cap="{cap}"><div class="canvas{' center' if center else ''}">
<div class="glow" style="width:{int(1200*k)}px;height:{int(1200*k)}px;top:-{int(520*k)}px;inset-inline-end:-{int(380*k)}px"></div>
<div class="glow" style="width:{int(900*k)}px;height:{int(900*k)}px;top:{int(120*k)}px;inset-inline-start:-{int(420*k)}px;opacity:.55"></div>
<div class="brand" style="color:rgba(255,255,255,.94)">
  <span class="dot" style="background:rgba(255,255,255,.16)">{icon(MOTIFS.get(motif,'list'),pr['icon'],'#fff')}</span>
  <span>{app_name}</span>
</div>
<div class="headline" style="font-size:{size}px">{headline}</div>
{sub_html}
<div class="phone"><div class="scaler">
<div class="screen" style="background:{p.paper}">{phone_inner}</div>
</div></div>
</div>

</body></html>"""
