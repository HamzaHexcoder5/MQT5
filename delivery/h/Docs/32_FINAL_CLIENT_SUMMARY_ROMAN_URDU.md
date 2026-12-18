# Final — Roman Urdu khulasa (developer)

## Is phase me kya kiya
Client ka GRID-style growth + controlled risk (5% DD / 2% daily priority, $50→$400
reference) ko dekh kar pehle **real external research** ki (7 projects; licenses check):
- GridMaster Pro (MIT) — ATR grid, circuit breaker.
- XAUUSD trend-follow (CC BY-NC) — EMA200 trend gate, ADX, time exit.
- Finance-broski (reference) — risk-% sizing, daily guard.
- Range Master (closed) — ADX regime switch idea.
- Nyao (open) — min-equity kill.

Phir license-safe **architecture ideas apni original code me integrate** ki:
- **Directional grid** (`InpAutoDirection`, EMA200 bias) — sirf trend ki direction me grid.
- **Min-equity kill-switch** (`InpMinEquityPct`) — absolute floor par close-all + lock.
- **ADX gate**, **ATR spacing** (pehle se).
- **Basket time-invalidation** (`InpBasketMaxBars`) — integrate ki magar testing me re-entry
  churn (runaway) paida hua → default OFF rakha (documented).

## Testing (real, multi-window)
| DD cap | Best 20-din | Median | Survival |
|---|---|---|---|
| 5% | $51.41 | $50.24 | 100% |
| 10% | $63.38 | $50.76 | 100% |
| **15%** | **$68.68** | **$54.92** | 100% |
| 20% | $70.25 | $55.57 | 100% |

Directional mode 5% par: $50.35 / $49.01 (DD4%) — symmetric ke barabar, koi material
improvement nahi. Matlab trend-direction add karne se strict-risk ceiling nahi badalta
(yeh structural limit hai). **$400 sirf X2-level risk** se ($469 magar median $43, DD~59%,
~11% ruin).

## BEST CLIENT-FIT = Balanced (15% DD, basket risk 45%)
100% survival, median DD ~12%, median ~$55, best ~$69. Old Balanced (20%) se behtar
(median zyada, DD kam); X2 se bohot safe. Imaandar limit: **$400 tak nahi pahunchta** —
yeh client ki priority (risk first) ki qeemat hai.

## Client ko 3 options
- **Strict (5%/2%):** ~$50 flat, ~3% DD, bohot safe.
- **Balanced (15%/6%) — RECOMMENDED:** ~$55 typical, ~$69 best, ~12% DD, 100% survival.
- **X2 Max (95%):** sirf $400 ka raasta, magar ~59% DD + ~11% ruin → written sign-off.

## Zaroori
- **Cent account** lazmi ($50 standard par grid nahi chalta).
- Realistic expectation: strict risk par yeh **chhota, steady, safe** grid hai — fast 8×
  machine nahi. $400 reference hai jo extreme risk maangta hai.

Har number real Strategy Tester run se. Compile 0/0, unit 50/50, deterministic reset,
forced-breach verified. Koi profit guarantee nahi.
