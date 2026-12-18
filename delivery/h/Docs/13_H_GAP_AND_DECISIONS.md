# H6 — Gap vs client target (honest result statement)

Target: **$50 → $400 in 20 days** = **+700%** = 8×, about **+10.9% per day compounded**.
Every achieved figure below is from a real Strategy Tester run (`evidence/h/`).

## Achieved result inside the approved 5% cap

| Account | Config | Horizon | Net | Max DD |
|---|---|---|---|---|
| $1,000 | Balanced | 81 days | **+0.78%** | 3.20% |
| $1,000 | Balanced | best 20-day window | **+3.63%** | ~3.2% |
| $50 cent | Balanced | 81 days | +0.16% | 0.65% |
| $50 cent | Balanced | best 20-day window | +0.71% | — |
| $10,000 | Balanced | 81 days | +0.08% | 0.33% |
| $50 standard | any preset | — | **cannot run** (0.01 lot > cap) | breaches |

## The exact gap

| Measure | Target | Best measured at 5% | Gap |
|---|---|---|---|
| 20-day return (best feasible window) | +700% | **+3.63%** ($1,000) | ~**193× short** |
| 20-day return on a literal $50 cent start | +700% | +0.71% | ~**990× short** |
| Daily rate | +10.87%/day | +0.18%/day ($1,000) | ~61× per day |

## What closed part of the gap

1. **Lot sizing.** The old build used a fixed 0.01 lot, leaving ~90% of the 5% budget
   unused. With equity-scaled / basket-risk sizing, the *same trades* move from **+0.08%
   on $10,000 to +0.78% on $1,000** — a ~10× improvement in percentage terms by actually
   using the budget. Proven by the identical-trades natural experiment in H1. This is the
   single largest honest gain.
2. **Cent-account support + feasibility engine.** A $50 standard account went from
   repeated breaches and 96.9% idle to a *normal* 206-trade run on a cent-style balance
   with 0 breaches. This makes a $50 start *tradeable at all* — but at ~+0.16% over 81
   days, not +700%.

## What could not be closed, and why (the maths)

A grid's profit and drawdown scale roughly with the size of the bet. At the 5% cap the
best measured 20-day result is +3.63% at ~3.2% drawdown. To reach each tier by scaling
the bet (first-order):

| Tier | Required 20-day return | Bet multiplier | Implied drawdown | Approvable? |
|---|---|---|---|---|
| 2× (+100%) | +100% | ~28× | ~**90%** | No — account wiped |
| 4× (+300%) | +300% | ~83× | ~**265%** | No |
| 8× (+700%) | +700% | ~193× | ~**615%** | No |

You cannot buy +700% with a 5% drawdown: the required position size implies a drawdown
several times the account. And in the real hostile window, **raising risk made it
worse**: the risk ladder returned −0.70% at a 5% cap and −10.21% at a 50% cap (20-day),
because the edge is thin and trend-sensitive. The walk-forward test found **no
TP/step/level setting** that was positive both in-sample and out-of-sample, and the entry
filters did not help out-of-sample. So the target cannot be closed by sizing, tuning, or
risk.

## What the client must decide

1. **Accept a realistic expectation** at 5% risk: roughly +0.2% to +0.8% per 20 days on a
   feasible/cent account (best measured 20-day window ~+3.6%), not 8×.
2. **Open a cent account** so a $50 balance can run the grid safely.
3. **Choose a horizon** — steady small gains over months rather than 8× in 20 days.
4. **Growth profile (≥12% DD)** — only with written approval; still does not reach $400
   and is explicitly not safe.
5. **Or a different strategy class** — if 8× in 20 days is non-negotiable, a grid with a
   5% drawdown limit is the wrong tool.

## Plain words

**$50 → $400 in 20 days is not reachable at a 5% drawdown limit.** The best honest result
inside 5% is far below $400: about **+0.8% over 81 days** on a properly sized $1,000
account (best single 20-day window about +3.6%), and about **+0.16% over 81 days** on a
$50 cent account. The previous $800-from-$50 grid earned that by taking a very large
drawdown; that and a 5% safety limit cannot both be true.
