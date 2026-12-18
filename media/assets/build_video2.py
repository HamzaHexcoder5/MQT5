import os
from PIL import Image, ImageDraw, ImageFont

B = r'D:\RiskManagedGrid_v2'
OUT = os.path.join(B, 'assets', 'video2')
os.makedirs(OUT, exist_ok=True)
W, H = 1920, 1080
BG = (9, 15, 26); CARD = (17, 28, 45); CYAN = (34, 211, 238)
WHITE = (235, 242, 250); MUTED = (143, 163, 191); GREEN = (34, 197, 94)

def font(sz, bold=False):
    return ImageFont.truetype(os.path.join('C:/Windows/Fonts', 'arialbd.ttf' if bold else 'arial.ttf'), sz)

def base():
    img = Image.new('RGB', (W, H), BG)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, W, 8], fill=CYAN)
    return img, d

def kicker(d, text, x=90, y=70):
    d.text((x, y), text, font=font(22, True), fill=CYAN)

def title(d, text, x=90, y=110, size=54):
    d.text((x, y), text, font=font(size, True), fill=WHITE)

def shot(img, path, box, border=CYAN):
    s = Image.open(path).convert('RGB')
    if box:
        s = s.crop(box)
    return s

def paste_card(img, s, xy, maxw, maxh, border=CYAN):
    r = min(maxw / s.width, maxh / s.height)
    s = s.resize((int(s.width * r), int(s.height * r)), Image.LANCZOS)
    x, y = xy
    card = Image.new('RGB', (s.width + 8, s.height + 8), CARD)
    card.paste(s, (4, 4))
    d = ImageDraw.Draw(card)
    d.rectangle([0, 0, card.width - 1, card.height - 1], outline=border, width=2)
    img.paste(card, (x, y))
    return s.width + 8, s.height + 8

# Scene 1
img, d = base()
kicker(d, 'METATRADER 5  ·  MQL5')
title(d, 'RISK-MANAGED GRID EA', y=150, size=72)
d.text((92, 260), 'Drawdown control first.', font=font(38), fill=CYAN)
d.text((92, 330), 'A grid system with a hard risk engine, verified close-all,', font=font(26), fill=MUTED)
d.text((92, 368), 'spread and session filters, and a responsive dashboard.', font=font(26), fill=MUTED)
d.rounded_rectangle([90, 520, 560, 590], 12, fill=CARD, outline=(40, 60, 90))
d.text((114, 538), 'Prepared for Sandeep', font=font(26), fill=WHITE)
d.text((92, 640), 'Version 2.00  ·  December 2026', font=font(20), fill=(100, 116, 139))
d.text((1420, 640), '54 inputs  ·  3 presets', font=font(20), fill=(100, 116, 139))
img.save(os.path.join(OUT, 's1.png'))

# Scene 2 dashboard
img, d = base()
kicker(d, 'THE DASHBOARD')
title(d, 'Everything that matters, at a glance', y=104, size=44)
panel = Image.open(os.path.join(B, 'evidence/screenshots/ui_full.png')).convert('RGB').crop((0, 0, 330, 205))
panel = panel.resize((990, 615), Image.LANCZOS)
card = Image.new('RGB', (998, 623), CARD)
card.paste(panel, (4, 4))
d2 = ImageDraw.Draw(card)
d2.rectangle([0, 0, 997, 622], outline=CYAN, width=2)
img.paste(card, (70, 240))
d.text((1110, 270), 'State and account', font=font(26, True), fill=CYAN)
d.text((1110, 310), 'Drawdown vs 5% cap', font=font(24), fill=WHITE)
d.text((1110, 346), 'Daily loss vs 2% cap', font=font(24), fill=WHITE)
d.text((1110, 382), 'Margin and exposure', font=font(24), fill=WHITE)
d.text((1110, 418), 'Spread and session', font=font(24), fill=WHITE)
d.text((1110, 500), 'Both controls require', font=font(22), fill=MUTED)
d.text((1110, 532), 'a second click.', font=font(22), fill=MUTED)
img.save(os.path.join(OUT, 's2.png'))

# Scene 3 risk engine
img, d = base()
kicker(d, 'THE RISK ENGINE')
title(d, 'Capital protection is the product', y=104, size=44)
rows = [
    ('5%', 'peak drawdown cap — verified close-all, then lock'),
    ('2%', 'daily loss cap on the broker server day'),
    ('200%', 'minimum margin level, pre-trade and continuous'),
    ('0', 'unlimited martingale — every scale capped'),
]
y = 260
for big, txt in rows:
    d.text((100, y), big, font=font(56, True), fill=CYAN)
    d.text((330, y + 14), txt, font=font(30), fill=WHITE)
    y += 130
d.text((100, 820), 'Every breach, rejection and close is written to the log.', font=font(24), fill=MUTED)
img.save(os.path.join(OUT, 's3.png'))

# Scene 4 tester report
img, d = base()
kicker(d, 'REAL METATRADER 5 STRATEGY TESTER')
title(d, 'Measured, not promised', y=104, size=44)
s = shot(img, os.path.join(B, 'evidence/screenshots/tester_backtest.png'), (24, 330, 1260, 600))
paste_card(img, s, (90, 250), 1180, 520)
d.rounded_rectangle([1320, 300, 1850, 620], 14, fill=CARD, outline=CYAN, width=2)
d.text((1350, 330), 'NET PROFIT', font=font(22), fill=MUTED)
d.text((1350, 366), '+316.81', font=font(58, True), fill=GREEN)
d.text((1350, 450), 'MAX EQUITY DD', font=font(22), fill=MUTED)
d.text((1350, 486), '0.39%', font=font(52, True), fill=WHITE)
d.text((1350, 566), 'PF 1.17  ·  978 trades', font=font(22), fill=WHITE)
d.text((90, 860), 'EURUSD H1 · Jan–Dec 2026 · 1-minute OHLC · deposit 10,000 · history quality 100%',
       font=font(22), fill=MUTED)
img.save(os.path.join(OUT, 's4.png'))

# Scene 5 equity graph
img, d = base()
kicker(d, 'EQUITY CURVE  ·  JAN–DEC 2026')
title(d, 'Risk kept the drawdown flat', y=104, size=44)
s = shot(img, os.path.join(B, 'evidence/screenshots/tester_graph.png'), (24, 335, 1260, 600))
paste_card(img, s, (90, 240), 1740, 600)
d.text((90, 880), '+3.17% on 10,000  ·  equity drawdown 0.39%  ·  1,363,759 ticks  ·  history quality 100%',
       font=font(24), fill=MUTED)
img.save(os.path.join(OUT, 's5.png'))

# Scene 6 deliverables
img, d = base()
kicker(d, 'DELIVERY')
title(d, 'Ready to run on your account', y=104, size=44)
items = [
    ('Source + compiled EA', 'RiskManagedGridEA.mq5 / .ex5'),
    ('Three presets', 'conservative · balanced · aggressive'),
    ('Documentation', 'user guide, architecture, test evidence'),
    ('Support', 'seven-day bug-fix window'),
]
y = 250
for a, b in items:
    d.rounded_rectangle([90, y, 1830, y + 110], 14, fill=CARD, outline=(30, 45, 66))
    d.text((120, y + 20), a, font=font(30, True), fill=CYAN)
    d.text((120, y + 62), b, font=font(24), fill=MUTED)
    y += 130
d.text((90, 820), 'Load a preset, review on demo, then go live when you are satisfied.', font=font(26), fill=WHITE)
img.save(os.path.join(OUT, 's6.png'))
print('scenes ready')
