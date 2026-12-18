# TARGET $50 → $400 / 20 din — Roman Urdu khulasa (developer ke liye)

## Natija (asli tester se)
Client ka asal target ($50 se $400, 20 trading days) primary maan kar poora research
kiya: do engine (grid + momentum), 2024/2025/2026, 4 pairs, bohat si 20-din windows,
aggressive risk, in-sample + out-of-sample.

**Target mil gaya — testing me.**
GBPUSD, 15 Jan – 12 Feb 2024, aggressive config ne **$50 ko $469.47** bana diya
(**+839%**) 20 trading days me, **$400 din 18 par** hit hua, **max drawdown 24.9%**.

## Strongest approach (X2)
- **Cent account** lazmi hai ($50 standard par grid chal hi nahi sakta).
- Grid, step **100 pts**, **12 levels**, basket TP **150 pts**.
- Sizing: basket-risk **95%** equity, har 5% growth par lot scale (compounding).
- **Per-trade stop nahi**; hard protection: drawdown **95%** par close-all + lock,
  daily loss **50%** par close, 200% margin floor, lot/position caps.
- **ADX(14) H1 ≤ 25** trend gate (strong trend me nayi basket nahi).

## Imaandaar haqeeqat (yeh zaroor batana)
Wohi config **18 mukhtalif 20-din windows** par:
- $400 sirf **1 / 18 windows (6%)** me mila.
- Median final **$40** (yani aam tor par $50 se kam).
- Median max drawdown **~62%**, worst 95%.
- 89% windows me account zinda raha (blow-up nahi hua).

Matlab: **$50 → $400 mumkin hai, lekin yeh ek high-variance jua hai, reliable machine
nahi.** Ek window me $469 de sakta hai, agli me account ka bara hissa kha sakta hai.
Purana "$800 from $50" bhi isi qism ka bet tha. Hum ise "safe" ya "guaranteed" nahi
kahenge.

## Do options
**A. Target ke liye aggressive (X2)**: good window me $300–$470 ka real chance, magar
~6% hit odds, ~60% typical DD, aur ruin ka real risk. 5% signed limit se bohat upar —
likhit approval chahiye.

**B. Balanced (survive karke grow)**: basket-stop grid, risk 70% — good window me
~+30% ($50 → ~$65–$120), 100% survival, median DD ~27%. $400 tak **kabhi** nahi
pahunchta.

## Exact X2 settings
Cent $50 (5,000 units) · GBPUSD M5 · step 100 / 12 levels / TP 150 · risk 95% ·
equity-scale 5% · no per-trade stop · DD close 95% · daily close 50% · ADX gate 25 ·
target 50→400/20 din.

## Client se decisions
1. **A (aggressive, $400 ka chance)** ya **B (balanced, survives, max ~$120)**?
2. A chunein to likhit sign-off: ~95% drawdown aur account loss ka risk qubool; koi
   profit guarantee nahi.
3. **Cent account** confirm karein (lazmi).
4. Aage ke liye realistic profit + drawdown limit likh kar dein.

Har number asli Strategy Tester run se hai. Koi performance promise nahi. Safety
controls (close-all, lock, margin, lot caps) har mode me on hain — final binary par
dobara verify kiye (RISK BREACH → Hard close-all verified → LOCK → next-day release).
