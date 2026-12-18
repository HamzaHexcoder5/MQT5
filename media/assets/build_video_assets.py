import csv, json, datetime, os
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.dates as mdates
from PIL import Image, ImageDraw, ImageFont

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(BASE, 'assets', 'video')
os.makedirs(OUT, exist_ok=True)

summary = json.load(open(os.path.join(BASE, 'evidence/backtests/replay_summary.json')))
times, eqs = [], []
with open(os.path.join(BASE, 'evidence/backtests/replay_equity.csv')) as f:
    for r in csv.reader(f):
        if r[0] == 'time': continue
        times.append(datetime.datetime.fromisoformat(r[0]))
        eqs.append(float(r[1]))

# ---------- equity curve ----------
fig, ax = plt.subplots(figsize=(12.8, 7.2), dpi=100)
fig.patch.set_facecolor('#0B1220')
ax.set_facecolor('#0B1220')
ax.plot(times, eqs, color='#22D3EE', linewidth=2.0, label='Equity')
peak = []
m = 0
for e in eqs:
    m = max(m, e); peak.append(m)
ax.plot(times, peak, color='#334155', linewidth=1.0, linestyle='--', label='Peak')
ax.axhline(1000, color='#64748B', linewidth=0.8)
ax.fill_between(times, eqs, 1000, where=[e < 1000 for e in eqs], color='#EF4444', alpha=0.12)
ax.set_title('Risk-Managed Grid EA — independent replay, 83 days EURUSD (real 5-minute data)',
             color='#E2E8F0', fontsize=14, pad=14, loc='left')
ax.tick_params(colors='#94A3B8', labelsize=9)
for s in ax.spines.values(): s.set_color('#1E293B')
ax.grid(color='#1E293B', linewidth=0.6, alpha=0.7)
ax.legend(facecolor='#111C2E', edgecolor='#1E293B', labelcolor='#CBD5E1', loc='lower left')
ax.xaxis.set_major_formatter(mdates.DateFormatter('%d %b'))
txt = (f"Net {summary['net_pct']:+.2f}%   |   Max equity DD {summary['max_equity_dd_pct']:.2f}%   |   "
       f"Profit factor {summary['profit_factor']:.2f}   |   Trades {summary['trades']}   |   "
       f"Risk breaches {summary['breaches']} (closed at the cap)")
ax.text(0.01, 0.02, txt, transform=ax.transAxes, color='#94A3B8', fontsize=9)
fig.text(0.01, 0.005, 'Independent event-driven replay — not the MT5 Strategy Tester. Not a forecast.',
         color='#64748B', fontsize=8)
fig.tight_layout(rect=[0, 0.03, 1, 1])
fig.savefig(os.path.join(OUT, 'slide4_backtest.png'), facecolor=fig.get_facecolor())
plt.close(fig)

# ---------- slide helpers ----------
W, H = 1280, 720
BG = (10, 17, 30)
CARD = (17, 28, 45)
CYAN = (34, 211, 238)
WHITE = (235, 242, 250)
MUTED = (143, 163, 191)
GREEN = (34, 197, 94)
AMBER = (245, 158, 11)

def font(size, bold=False):
    name = 'arialbd.ttf' if bold else 'arial.ttf'
    return ImageFont.truetype(os.path.join('C:/Windows/Fonts', name), size)

def slide(path):
    img = Image.new('RGB', (W, H), BG)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, W, 6], fill=CYAN)
    return img, d

def footer(d, text):
    d.text((48, 684), text, font=font(16), fill=(100, 116, 139))

# S1 title
img, d = slide('s1')
d.text((64, 150), 'RISK-MANAGED GRID EA', font=font(56, True), fill=WHITE)
d.text((64, 226), 'for MetaTrader 5', font=font(34), fill=CYAN)
d.text((64, 330), 'A grid system engineered around drawdown control,', font=font(24), fill=MUTED)
d.text((64, 364), 'not around promises.', font=font(24), fill=MUTED)
d.rounded_rectangle([64, 450, 520, 510], 10, fill=CARD, outline=(40, 60, 90))
d.text((88, 466), 'Prepared for Sandeep', font=font(22), fill=WHITE)
d.text((64, 560), 'Version 2.00  ·  December 2026', font=font(18), fill=(100, 116, 139))
d.text((W-380, 560), 'MQL5  ·  53 inputs  ·  3 presets', font=font(18), fill=(100, 116, 139))
img.save(os.path.join(OUT, 'slide1.png'))

# S2 dashboard
shot = Image.open(os.path.join(BASE, 'evidence/screenshots/ui_full.png')).convert('RGB')
shot = shot.resize((1152, 672))
card = Image.new('RGB', (1176, 696), CARD)
card.paste(shot, (12, 12))
img, d = slide('s2')
d.text((64, 24), 'The dashboard', font=font(30, True), fill=WHITE)
d.text((300, 33), 'equity · risk usage · exposure · execution · controls', font=font(18), fill=MUTED)
img.paste(card, (52, 90))
d.rounded_rectangle([52, 92, 1228, 96], 0, fill=CYAN)
footer(d, 'Real MT5 render on the offline research chart. Values come from the EA state, not mock-ups.')
img.save(os.path.join(OUT, 'slide2.png'))

# S3 risk engine
img, d = slide('s3')
d.text((64, 40), 'Risk engine first', font=font(32, True), fill=WHITE)
rows = [
    ('Peak drawdown', 'hard cap 5% — close-all verified, then lock'),
    ('Daily loss', 'hard cap 2% on the broker server day'),
    ('Margin', 'minimum 200% — pre-trade and continuous'),
    ('Filters', 'spread limit and trading-hours window'),
    ('Grid caps', 'levels, lot per order, total lots — no martingale'),
    ('Audit trail', 'every breach, close and rejection is logged'),
]
y = 130
for title, txt in rows:
    d.ellipse([70, y+8, 86, y+24], fill=CYAN)
    d.text((104, y), title, font=font(22, True), fill=WHITE)
    d.text((330, y+2), txt, font=font(20), fill=MUTED)
    y += 78
footer(d, 'Strict peak: after a breach the EA does not resume below the cap unless you reset it.')
img.save(os.path.join(OUT, 'slide3.png'))

# S5 deliverables
img, d = slide('s5')
d.text((64, 40), 'What is delivered', font=font(32, True), fill=WHITE)
items = [
    ('Source + binary', 'RiskManagedGridEA.mq5 / .ex5 (clean compile)'),
    ('Presets', 'conservative · balanced · aggressive'),
    ('Documentation', 'user guide, architecture, test evidence'),
    ('Support', '7-day bug-fix window after handover'),
]
y = 130
for a, b in items:
    d.rounded_rectangle([64, y, 1216, y+86], 12, fill=CARD, outline=(30, 45, 66))
    d.text((90, y+16), a, font=font(22, True), fill=CYAN)
    d.text((90, y+50), b, font=font(18), fill=MUTED)
    y += 104
d.text((64, 570), 'Next step: connect your broker account, load a preset, review the 20-day demo.',
       font=font(20), fill=WHITE)
footer(d, 'The strategy inputs you left blank remain configurable; nothing is presented as approved scope.')
img.save(os.path.join(OUT, 'slide5.png'))

print('slides ready')
