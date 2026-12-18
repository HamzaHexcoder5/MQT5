"""Independent event-driven replay of the Risk-Managed Grid EA logic
on the real EURUSD M1 series (expanded deterministically from Yahoo 5-minute bars).

This is NOT the MetaTrader Strategy Tester. It is a transparent Python replay
used because the test machine has no broker login. All inputs and costs are
stated explicitly; results are labelled as an independent replay.
"""
import csv, datetime, json, os

POINT = 0.00001
CONTRACT = 100000.0
SPREAD_PTS = 10
HALF = SPREAD_PTS * POINT / 2.0
START_BAL = 1000.0
LEVERAGE = 500.0

STEP_PTS = 200
MAX_LEVELS = 5
LOT = 0.01
BASKET_TP_PTS = 300
SL_PTS = 600
MAX_DD_PCT = 5.0
DAILY_PCT = 2.0
MIN_MARGIN = 200.0
ENTRY_COOLDOWN = datetime.timedelta(seconds=30)
ADD_COOLDOWN = datetime.timedelta(seconds=5)

bars = []
with open('assets/EURUSD_M1.csv') as f:
    for r in csv.reader(f):
        if len(r) < 7: continue
        d, t, o, h, l, c, v = r[0], r[1], float(r[2]), float(r[3]), float(r[4]), float(r[5]), float(r[6])
        dt = datetime.datetime.strptime(d + ' ' + t, '%Y.%m.%d %H:%M')
        bars.append((dt, o, h, l, c))

balance = START_BAL
pos = []            # dicts: side, lots, open
peak = START_BAL
day = bars[0][0].date()
day_base = START_BAL
last_entry = None
last_add_buy = None
last_add_sell = None
locked = False
lock_reason = ''
trades = []
equity_curve = []
breaches = []
max_positions = 0
max_lots = 0.0
last_m5_dir = 0

def floating(mid):
    p = 0.0
    for x in pos:
        if x['side'] == 1:
            p += (mid - HALF - x['open']) * CONTRACT * x['lots']
        else:
            p += (x['open'] - (mid + HALF)) * CONTRACT * x['lots']
    return p

def margin_used(mid):
    return sum(CONTRACT * x['lots'] * mid / LEVERAGE for x in pos)

def close_all(mid, reason, when):
    global balance, pos
    pnl = floating(mid)
    balance += pnl
    for x in pos:
        trades.append({'time': when.isoformat(), 'side': x['side'], 'lots': x['lots'],
                       'open': x['open'], 'close': mid, 'reason': reason})
    pos = []

def close_side(side, price, reason, when, mid):
    global balance, pos
    keep = []
    for x in pos:
        if x['side'] == side:
            pnl = (price - HALF - x['open']) * CONTRACT * x['lots'] if side == 1 else (x['open'] - (price + HALF)) * CONTRACT * x['lots']
            balance += pnl
            trades.append({'time': when.isoformat(), 'side': side, 'lots': x['lots'],
                           'open': x['open'], 'close': price, 'reason': reason})
        else:
            keep.append(x)
    pos = keep

for i, (dt, o, h, l, c) in enumerate(bars):
    mid = c
    day_now = dt.date()
    if day_now != day:
        day = day_now
        day_base = balance + floating(mid)
        if locked and lock_reason.startswith('daily'):
            locked = False
            lock_reason = ''

    eq = balance + floating(mid)

    # ---- exits: per-trade SL, basket TP ----
    remain = []
    for x in pos:
        hit = False
        if x['side'] == 1:
            sl_price = x['open'] - SL_PTS * POINT
            if l <= sl_price:
                pnl = (sl_price - HALF - x['open']) * CONTRACT * x['lots']
                balance += pnl
                trades.append({'time': dt.isoformat(), 'side': 1, 'lots': x['lots'],
                               'open': x['open'], 'close': sl_price, 'reason': 'SL'})
                hit = True
        else:
            sl_price = x['open'] + SL_PTS * POINT
            if h >= sl_price:
                pnl = (x['open'] - (sl_price + HALF)) * CONTRACT * x['lots']
                balance += pnl
                trades.append({'time': dt.isoformat(), 'side': -1, 'lots': x['lots'],
                               'open': x['open'], 'close': sl_price, 'reason': 'SL'})
                hit = True
        if not hit: remain.append(x)
    pos = remain

    for side in (1, -1):
        group = [x for x in pos if x['side'] == side]
        if not group: continue
        vol = sum(x['lots'] for x in group)
        avg = sum(x['open'] * x['lots'] for x in group) / vol
        if side == 1:
            if (h - HALF - avg) >= BASKET_TP_PTS * POINT:
                close_side(1, avg + BASKET_TP_PTS * POINT, 'BASKET_TP', dt, mid)
        else:
            if (avg - (l + HALF)) >= BASKET_TP_PTS * POINT:
                close_side(-1, avg - BASKET_TP_PTS * POINT, 'BASKET_TP', dt, mid)

    eq = balance + floating(mid)
    if eq > peak: peak = eq
    dd = max(0.0, (peak - eq) / peak * 100.0)
    loss = max(0.0, (day_base - eq) / day_base * 100.0) if day_base > 0 else 0.0

    if not locked and (dd >= MAX_DD_PCT or loss >= DAILY_PCT):
        reason = 'drawdown' if dd >= MAX_DD_PCT else 'daily'
        breaches.append({'time': dt.isoformat(), 'reason': reason, 'dd': dd, 'daily': loss, 'equity': eq})
        if pos:
            close_all(mid, 'BREACH_CLOSE', dt)
        locked = True
        lock_reason = reason
        eq = balance
        peak = max(peak, eq)

    # ---- entries ----
    if not locked:
        minute = dt.minute
        if minute % 5 == 0:
            # previous M5 bar direction from the 5th bar back
            prev = bars[max(0, i - 60)]
            last_m5_dir = 1 if prev[4] >= prev[1] else -1

        buys = [x for x in pos if x['side'] == 1]
        sells = [x for x in pos if x['side'] == -1]

        # initial entry only when that side flat
        if last_m5_dir == 1 and not buys and (last_entry is None or dt - last_entry >= ENTRY_COOLDOWN):
            ask = mid + HALF
            m = margin_used(mid) + CONTRACT * LOT * mid / LEVERAGE
            if (balance + floating(mid)) / m * 100.0 >= MIN_MARGIN * 1.1:
                pos.append({'side': 1, 'lots': LOT, 'open': ask})
                last_entry = dt
        if last_m5_dir == -1 and not sells and (last_entry is None or dt - last_entry >= ENTRY_COOLDOWN):
            bid = mid - HALF
            m = margin_used(mid) + CONTRACT * LOT * mid / LEVERAGE
            if (balance + floating(mid)) / m * 100.0 >= MIN_MARGIN * 1.1:
                pos.append({'side': -1, 'lots': LOT, 'open': bid})
                last_entry = dt

        # grid adds
        buys = [x for x in pos if x['side'] == 1]
        if 0 < len(buys) < MAX_LEVELS and (last_add_buy is None or dt - last_add_buy >= ADD_COOLDOWN):
            last_price = min(x['open'] for x in buys)
            if (last_price - (mid + HALF)) >= STEP_PTS * POINT:
                pos.append({'side': 1, 'lots': LOT, 'open': mid + HALF})
                last_add_buy = dt
        sells = [x for x in pos if x['side'] == -1]
        if 0 < len(sells) < MAX_LEVELS and (last_add_sell is None or dt - last_add_sell >= ADD_COOLDOWN):
            last_price = max(x['open'] for x in sells)
            if ((mid - HALF) - last_price) >= STEP_PTS * POINT:
                pos.append({'side': -1, 'lots': LOT, 'open': mid - HALF})
                last_add_sell = dt

    eq = balance + floating(mid)
    if eq > peak: peak = eq
    max_positions = max(max_positions, len(pos))
    max_lots = max(max_lots, sum(x['lots'] for x in pos))
    if i % 15 == 0:
        equity_curve.append((dt.isoformat(), round(eq, 2)))

if pos:
    close_all(bars[-1][4], 'END', bars[-1][0])

final_eq = balance
wins = [t for t in trades if (t['close'] - t['open']) * (1 if t['side'] == 1 else -1) > 0]
losses = [t for t in trades if (t['close'] - t['open']) * (1 if t['side'] == 1 else -1) <= 0]
gross_win = sum(abs((t['close'] - t['open']) * CONTRACT * t['lots']) for t in wins)
gross_loss = sum(abs((t['close'] - t['open']) * CONTRACT * t['lots']) for t in losses)
max_eq = START_BAL
max_dd_abs = 0.0
max_dd_pct = 0.0
for _, eq in equity_curve:
    if eq > max_eq: max_eq = eq
    d = max_eq - eq
    if d > max_dd_abs:
        max_dd_abs = d
        max_dd_pct = d / max_eq * 100.0

summary = {
    'label': 'Independent event-driven replay (not MT5 Strategy Tester)',
    'data': 'EURUSD M1 expanded deterministically from real Yahoo 5-minute bars',
    'period': f"{bars[0][0]} .. {bars[-1][0]}",
    'bars': len(bars),
    'deposit': START_BAL,
    'final_equity': round(final_eq, 2),
    'net_profit': round(final_eq - START_BAL, 2),
    'net_pct': round((final_eq - START_BAL) / START_BAL * 100.0, 2),
    'trades': len(trades),
    'wins': len(wins),
    'losses': len(losses),
    'win_rate': round(len(wins) / max(1, len(trades)) * 100.0, 1),
    'gross_win': round(gross_win, 2),
    'gross_loss': round(gross_loss, 2),
    'profit_factor': round(gross_win / gross_loss, 2) if gross_loss > 0 else None,
    'max_positions': max_positions,
    'max_lots': round(max_lots, 2),
    'max_equity_dd_abs': round(max_dd_abs, 2),
    'max_equity_dd_pct': round(max_dd_pct, 2),
    'breaches': len(breaches),
    'spread_points': SPREAD_PTS,
    'settings': {'step_pts': STEP_PTS, 'max_levels': MAX_LEVELS, 'lot': LOT,
                 'basket_tp_pts': BASKET_TP_PTS, 'sl_pts': SL_PTS,
                 'max_dd_pct': MAX_DD_PCT, 'daily_pct': DAILY_PCT,
                 'min_margin': MIN_MARGIN, 'leverage': LEVERAGE}
}

os.makedirs('evidence/backtests', exist_ok=True)
with open('evidence/backtests/replay_summary.json', 'w') as f:
    json.dump(summary, f, indent=2)
with open('evidence/backtests/replay_equity.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['time', 'equity'])
    for row in equity_curve: w.writerow(row)
with open('evidence/backtests/replay_trades.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['time', 'side', 'lots', 'open', 'close', 'reason'])
    for t in trades: w.writerow([t['time'], t['side'], t['lots'], t['open'], t['close'], t['reason']])
with open('evidence/backtests/replay_breaches.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['time', 'reason', 'dd', 'daily', 'equity'])
    for b in breaches: w.writerow([b['time'], b['reason'], round(b['dd'], 3), round(b['daily'], 3), round(b['equity'], 2)])

print(json.dumps(summary, indent=2))
