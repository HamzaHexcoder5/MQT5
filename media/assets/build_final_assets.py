import os
from PIL import Image, ImageDraw, ImageFont

B = r'D:\RiskManagedGrid_v2'
OUT = os.path.join(B, 'assets', 'final')
os.makedirs(OUT, exist_ok=True)
W, H = 1920, 1080
NAVY = (9, 16, 28); CARD = (16, 27, 44); BORDER = (38, 56, 82)
CYAN = (34, 211, 238); WHITE = (236, 243, 251); MUTED = (146, 165, 191); GREEN = (34, 197, 94)

def font(s, b=False):
    return ImageFont.truetype(os.path.join('C:/Windows/Fonts', 'arialbd.ttf' if b else 'arial.ttf'), s)

def bg(w=W, h=H):
    img = Image.new('RGB', (w, h), NAVY)
    d = ImageDraw.Draw(img)
    for y in range(0, h, 80):
        d.line([(0, y), (w, y)], fill=(15, 24, 38), width=1)
    for x in range(0, w, 80):
        d.line([(x, 0), (x, h)], fill=(15, 24, 38), width=1)
    d.rectangle([0, 0, w, 6], fill=CYAN)
    return img, d

def shield(d, x, y, s, color=CYAN, fill=(12, 22, 36), width=6):
    pts = [(x + s*0.5, y), (x + s, y + s*0.18), (x + s, y + s*0.58),
           (x + s*0.5, y + s), (x, y + s*0.58), (x, y + s*0.18)]
    d.polygon(pts, fill=fill, outline=color)
    d.line(pts + [pts[0]], fill=color, width=width, joint='curve')
    gx0, gy0, gx1, gy1 = x + s*0.22, y + s*0.3, x + s*0.78, y + s*0.72
    for i in range(1, 3):
        d.line([(gx0 + (gx1-gx0)*i/3, gy0), (gx0 + (gx1-gx0)*i/3, gy1)], fill=color, width=2)
        d.line([(gx0, gy0 + (gy1-gy0)*i/3), (gx1, gy0 + (gy1-gy0)*i/3)], fill=color, width=2)
    d.line([(gx0, gy1), (gx0 + (gx1-gx0)*0.35, gy1 - (gy1-gy0)*0.35),
            (gx0 + (gx1-gx0)*0.6, gy1 - (gy1-gy0)*0.1),
            (gx1, gy0)], fill=color, width=5)
    return

def icon_calendar(d, x, y, s):
    d.rounded_rectangle([x, y+s*0.12, x+s, y+s], 10, outline=CYAN, width=5)
    d.line([(x+s*0.2, y+s*0.3), (x+s*0.8, y+s*0.3)], fill=CYAN, width=4)
    for i in range(3):
        d.line([(x+s*0.22+i*s*0.22, y), (x+s*0.22+i*s*0.22, y+s*0.18)], fill=CYAN, width=5)

def icon_gauge(d, x, y, s):
    d.arc([x, y+s*0.1, x+s, y+s*1.1], 180, 360, fill=CYAN, width=6)
    d.line([(x+s*0.5, y+s*0.6), (x+s*0.78, y+s*0.32)], fill=CYAN, width=6)
    d.ellipse([x+s*0.44, y+s*0.54, x+s*0.56, y+s*0.66], fill=CYAN)

def icon_sliders(d, x, y, s):
    for i in range(3):
        yy = y + s*0.25 + i*s*0.25
        d.line([(x, yy), (x+s, yy)], fill=CYAN, width=4)
        d.ellipse([x+s*(0.2+0.25*i), yy-6, x+s*(0.2+0.25*i)+12, yy+6], fill=NAVY, outline=CYAN, width=4)

def icon_file(d, x, y, s):
    d.polygon([(x+s*0.15, y), (x+s*0.65, y), (x+s*0.85, y+s*0.2),
               (x+s*0.85, y+s), (x+s*0.15, y+s)], outline=CYAN, width=5)
    for i in range(3):
        d.line([(x+s*0.26, y+s*0.5+i*s*0.14), (x+s*0.72, y+s*0.5+i*s*0.14)], fill=CYAN, width=4)

def icon_support(d, x, y, s):
    d.ellipse([x, y, x+s, y+s], outline=CYAN, width=5)
    d.ellipse([x+s*0.3, y+s*0.3, x+s*0.7, y+s*0.7], outline=CYAN, width=4)
    for a in (45, 135, 225, 315):
        import math
        r1 = s*0.35; r2 = s*0.5
        cx = x+s/2; cy = y+s/2
        d.line([(cx+math.cos(math.radians(a))*r1, cy+math.sin(math.radians(a))*r1),
                (cx+math.cos(math.radians(a))*r2, cy+math.sin(math.radians(a))*r2)], fill=CYAN, width=5)

# ---------- logo ----------
logo = Image.new('RGB', (360, 360), NAVY)
d = ImageDraw.Draw(logo)
shield(d, 40, 20, 280)
logo.save(os.path.join(OUT, 'logo.png'))

# ---------- intro ----------
img, d = bg()
d.text((90, 90), 'METATRADER 5   ·   LIVE DEMO', font=font(22, True), fill=CYAN)
d.text((90, 150), 'RISK-MANAGED', font=font(84, True), fill=WHITE)
d.text((90, 250), 'GRID EA', font=font(84, True), fill=CYAN)
d.text((92, 380), 'A grid system engineered around drawdown control,', font=font(28), fill=MUTED)
d.text((92, 420), 'not around promises.', font=font(28), fill=MUTED)

chips = [('5% drawdown cap', icon_gauge), ('2% daily loss', icon_calendar), ('200% margin floor', icon_sliders)]
cx = 90
for label, fn in chips:
    d.rounded_rectangle([cx, 510, cx + 300, 600], 14, fill=CARD, outline=BORDER, width=2)
    fn(d, cx + 20, 528, 54)
    d.text((cx + 92, 540), label, font=font(22, True), fill=WHITE)
    cx += 320

d.text((90, 1000), 'Version 2.00  ·  EURUSD H1  ·  December 2026', font=font(20), fill=(110, 130, 155))

# logo card
d.rounded_rectangle([1180, 80, 1840, 350], 18, fill=CARD, outline=BORDER, width=2)
img.paste(Image.open(os.path.join(OUT, 'logo.png')).resize((210, 210)), (1210, 110))
d.text((1450, 130), 'RMG', font=font(64, True), fill=WHITE)
d.text((1452, 210), 'RISK-MANAGED GRID', font=font(22, True), fill=CYAN)
d.text((1452, 246), 'MQL5 Expert Advisor', font=font(18), fill=MUTED)
d.text((1452, 286), 'v2.00', font=font(18), fill=(110, 130, 155))

# dashboard card
shot = Image.open(os.path.join(B, 'evidence/screenshots/ea_ready.png')).convert('RGB')
shot = shot.crop((360, 110, 800, 570)).resize((620, 647), Image.LANCZOS)
card = Image.new('RGB', (628, 655), CARD); card.paste(shot, (4, 4))
dc = ImageDraw.Draw(card); dc.rectangle([0, 0, 627, 654], outline=BORDER, width=2)
img.paste(card, (1196, 380))
d.text((1196, 1046), 'Live dashboard  ·  EURUSD H1', font=font(18), fill=(110, 130, 155))
img.save(os.path.join(OUT, 's1.png'))

# ---------- report ----------
img, d = bg()
d.text((90, 70), 'REAL METATRADER 5 STRATEGY TESTER', font=font(22, True), fill=CYAN)
d.text((90, 110), 'Measured, not promised', font=font(52, True), fill=WHITE)
rep = Image.open(os.path.join(B, 'evidence/screenshots/tester_backtest.png')).convert('RGB').crop((24, 330, 1260, 600))
rep = rep.resize((1480, 323), Image.LANCZOS)   # preserved 1236:270 ratio
card = Image.new('RGB', (1488, 331), CARD); card.paste(rep, (4, 4))
dc = ImageDraw.Draw(card); dc.rectangle([0, 0, 1487, 330], outline=BORDER, width=2)
img.paste(card, (90, 250))
kpis = [('NET PROFIT', '+316.81', GREEN), ('MAX EQUITY DD', '0.39%', WHITE), ('PROFIT FACTOR', '1.17', WHITE),
        ('TRADES', '978', WHITE), ('SHARPE', '3.42', WHITE), ('BREACHES', '0', GREEN)]
x, y = 1630, 250
for i, (lab, val, col) in enumerate(kpis):
    d.rounded_rectangle([x, y, 1850, y + 96], 12, fill=CARD, outline=BORDER, width=2)
    d.text((x + 20, y + 12), lab, font=font(14, True), fill=MUTED)
    d.text((x + 20, y + 38), val, font=font(34, True), fill=col)
    y += 110
d.text((90, 1000), 'EURUSD H1  ·  Jan–Dec 2026  ·  1-minute OHLC  ·  history quality 100%  ·  deposit 10,000',
       font=font(20), fill=(110, 130, 155))
img.save(os.path.join(OUT, 's5.png'))

# ---------- equity ----------
img, d = bg()
d.text((90, 70), 'EQUITY CURVE  ·  2026', font=font(22, True), fill=CYAN)
d.text((90, 110), 'Risk kept the drawdown flat', font=font(52, True), fill=WHITE)
gr = Image.open(os.path.join(B, 'evidence/screenshots/tester_graph.png')).convert('RGB').crop((24, 335, 1260, 600))
gr = gr.resize((1480, 317), Image.LANCZOS)     # preserved 1236:265
card = Image.new('RGB', (1488, 325), CARD); card.paste(gr, (4, 4))
dc = ImageDraw.Draw(card); dc.rectangle([0, 0, 1487, 324], outline=BORDER, width=2)
img.paste(card, (90, 250))
kpis = [('RETURN', '+3.17%', GREEN), ('MAX DD', '0.39%', WHITE), ('TRADES', '978', WHITE), ('PF', '1.17', WHITE)]
x, y = 1630, 300
for lab, val, col in kpis:
    d.rounded_rectangle([x, y, 1850, y + 110], 12, fill=CARD, outline=BORDER, width=2)
    d.text((x + 20, y + 14), lab, font=font(15, True), fill=MUTED)
    d.text((x + 20, y + 44), val, font=font(38, True), fill=col)
    y += 128
d.text((90, 1000), 'Tester equity, Jan–Dec 2026  ·  no risk breach  ·  past performance is not a forecast',
       font=font(20), fill=(110, 130, 155))
img.save(os.path.join(OUT, 's6.png'))

# ---------- closing ----------
img, d = bg()
d.text((90, 80), 'DELIVERY', font=font(22, True), fill=CYAN)
d.text((90, 120), 'Ready to run on your account', font=font(52, True), fill=WHITE)
tiles = [
    ('Source + compiled EA', 'RiskManagedGridEA.mq5 / .ex5', icon_file),
    ('Three presets', 'conservative · balanced · aggressive', icon_sliders),
    ('Documentation', 'user guide · architecture · test evidence', icon_file),
    ('Seven-day support', 'bug-fix window after handover', icon_support),
]
pos = [(90, 260), (990, 260), (90, 560), (990, 560)]
for (title, sub, fn), (x, y) in zip(tiles, pos):
    d.rounded_rectangle([x, y, x + 840, y + 240], 18, fill=CARD, outline=BORDER, width=2)
    fn(d, x + 40, y + 60, 90)
    d.text((x + 160, y + 55), title, font=font(30, True), fill=WHITE)
    d.text((x + 160, y + 105), sub, font=font(20), fill=MUTED)
    d.text((x + 160, y + 150), 'Included', font=font(18, True), fill=CYAN)
d.text((90, 930), 'Load a preset, review on demo, then go live.', font=font(26), fill=CYAN)
img.paste(Image.open(os.path.join(OUT, 'logo.png')).resize((70, 70)), (1680, 900))
d.text((1770, 918), 'RMG  v2.00', font=font(20, True), fill=WHITE)
img.save(os.path.join(OUT, 's7.png'))
print('final assets ready')
