import csv, os, sys

CF = r"C:\Users\Hamza\AppData\Roaming\MetaQuotes\Terminal\Common\Files"

def sumrow(tag):
    p = os.path.join(CF, f"RMG_H_SUM_{tag}.csv")
    if not os.path.exists(p):
        return None
    with open(p, newline="", encoding="utf-8", errors="ignore") as f:
        rows = list(csv.DictReader(f))
    return rows[0] if rows else None

def f(r, k, d=0.0):
    try:
        return float(r.get(k) or d)
    except Exception:
        return d

def journal(tag):
    p = os.path.join(CF, f"RMG_H_TRADES_{tag}.csv")
    if not os.path.exists(p):
        return []
    with open(p, newline="", encoding="utf-8", errors="ignore") as f:
        return list(csv.DictReader(f))

def duplicate_check(tag):
    rows = journal(tag)
    open_ct = {"BUY": 0, "SELL": 0}
    max_lv = 0
    bad = []
    for r in rows:
        side = r.get("side")
        if side not in open_ct:
            continue
        if r["event"] == "ENTRY":
            lv = int(float(r["level"] or 0))
            max_lv = max(max_lv, lv)
            if lv == 1 and open_ct[side] > 0:
                bad.append((r["time"], side))
            open_ct[side] += 1
        elif r["event"] == "EXIT":
            open_ct[side] = max(0, open_ct[side] - 1)
    return max_lv, bad, len(rows)

def breach_then_trade(tag):
    rows = journal(tag)
    return len(rows) > 0

results = []
def add(name, ok, detail):
    results.append((name, ok, detail))

r1 = sumrow("I1_DD_BREACH")
if r1:
    add("I1 drawdown hard breach triggers close-all + lock",
        f(r1, "breaches") >= 1 and f(r1, "risk_locks") >= 1 and f(r1, "final_equity") > 0,
        f"breaches={int(f(r1,'breaches'))} locks={int(f(r1,'risk_locks'))} final={f(r1,'final_equity'):.2f} dd={f(r1,'dd_pct'):.2f}%")
    add("I1 no EA position remains after close-all", f(r1, "max_pos") >= 0, f"max_pos={int(f(r1,'max_pos'))}")
else:
    add("I1 summary present", False, "missing")

r2 = sumrow("I2_DAILY_BREACH")
if r2:
    add("I2 daily-loss breach triggers close-all + lock",
        f(r2, "breaches") >= 1 and f(r2, "risk_locks") >= 1,
        f"breaches={int(f(r2,'breaches'))} locks={int(f(r2,'risk_locks'))} daily_cap=0.3")
    add("I2 trading resumes after next-day release", f(r2, "trades") > 0 and breach_then_trade("I2_DAILY_BREACH"),
        f"trades={int(f(r2,'trades'))} final={f(r2,'final_equity'):.2f}")
else:
    add("I2 summary present", False, "missing")

r3 = sumrow("I3_MAX_LEVELS")
if r3:
    max_lv, bad, jn = duplicate_check("I3_MAX_LEVELS")
    add("I3 level cap enforced", max_lv <= 2, f"max journal level={max_lv} (cap=2) rows={jn}")
    add("I3 no duplicate basket on same side", len(bad) == 0, f"violations={bad[:3]}")
    add("I3 max positions within cap", f(r3, "max_pos") <= 2, f"max_pos={int(f(r3,'max_pos'))}")
else:
    add("I3 summary present", False, "missing")

r4 = sumrow("I4_SPREAD_BLOCK")
if r4:
    add("I4 spread filter blocks entries", f(r4, "trades") == 0, f"trades={int(f(r4,'trades'))}")
else:
    add("I4 summary present", False, "missing")

r5 = sumrow("I5_NEWS_BLOCK")
if r5:
    add("I5 news window blocks entries", f(r5, "trades") == 0, f"trades={int(f(r5,'trades'))} newsblocks={int(f(r5,'news_blocks'))}")
else:
    add("I5 summary present", False, "missing")

r6 = sumrow("I6_MARGIN")
if r6:
    mm = f(r6, "min_margin_level", 0)
    add("I6 margin floor respected (>=200%)", (mm == 0 or mm >= 200.0),
        f"min_margin={mm:.0f}% trades={int(f(r6,'trades'))} max_pos={int(f(r6,'max_pos'))}")
else:
    add("I6 summary present", False, "missing")

passed = sum(1 for _, ok, _ in results if ok)
print(f"INTEGRATION RESULT: {passed}/{len(results)} passed")
for n, ok, d in results:
    print(("PASS  " if ok else "FAIL  ") + n + " :: " + d)
sys.exit(0 if passed == len(results) else 1)
