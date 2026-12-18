# H7 (Roman Urdu) — Developer ke liye khulasa

## Kya banaya
Purane "Risk-Managed Grid EA" ko v2.10 me upgrade kiya:

- **Lot equity ke hisaab se** (fixed 0.01 nahi) — `RMG_LOT_BASKET_RISK` aur
  `RMG_LOT_EQUITY_STEP`, har lot par hard cap.
- **Feasibility check** start par: agar settings 5% cap me fit nahi hoti to **live
  account par EA start hi nahi karta** (clear message + fix). Tester me warn karta hai
  taake problem na chhupe.
- **Cent/micro account support**: `InpAccountScale` se cent currency auto-detect; risk
  maths account currency me, sirf dashboard $ me convert.
- **Symbol suitability scanner** (`RMG_Suitability.mq5`): batata hai kaun sa symbol $50
  par kitne levels chala sakta hai.
- **Growth profile** (alag preset): 12% DD / 4% daily — default OFF, bina
  `InpGrowthProfileAck=true` live par start nahi hota, red banner dikhta hai. Ye
  "safe" nahi hai.
- **Entry filters** (pullback, volatility regime, spread/ATR) — har ek alag test hua,
  in-sample aur out-of-sample.

## Asli numbers (saaray real MT5 Strategy Tester se, deterministic)
Test period: EURUSD_RMG, M5, 1-min OHLC, leverage 1:500. Data: 14 Sep – 04 Dec 2026,
EURUSD **−6.53%** (strong downtrend — grid ke liye mushkil). Har run se pehle tester ka
saved input set delete kiya gaya taake koi value leak na ho.

| Account | ~11 hafte ka result | Best 20-din | Max DD |
|---|---|---|---|
| $1,000 | **+0.78%** | +3.63% | 3.20% |
| $50 cent (5,000) | +0.16% | +0.71% | 0.65% |
| $10,000 | +0.08% | +0.36% | 0.33% |
| $50 standard | chal hi nahi sakta | 0.01 lot hi 48–100% risk = breach | 5.08% |

Aham sabak (natural experiment): **same trades**, sirf balance change. $1,000 par
+0.78%, $10,000 par +0.08% — bilkul ~10× kam, kyunke lot fixed tha. Matlab return lot
sizing se control hota tha, signal se nahi.

## $50 → $400 kyun nahi mumkin (maths)
- Target = $50 se $400 = **+700%** 20 din me = **rozana ~10.9%** (compounded).
- Best imandaar 20-din result (5% cap ke andar) = **+3.63%** ($1,000 par). Gap ≈ **193×**.
- Grid ka profit lot ke barabar barhta hai. +3.63% ko +700% tak le jane ke liye ~**190×
  risk** chahiye → drawdown ~**600%+** → account wipe.
- $50 standard par 0.01 lot hi bohot bara hai: 5 levels ka worst-case $50 = **100%**
  balance, max-safe levels = **0**. Isi liye test me **62 breaches** aur **96.9% idle**.
- Trend me risk barhane se **nuqsan barhta hai**: 20-din ladder me 5% cap = −0.7%,
  50% cap = −10.2%. Zyada risk = zyada loss, target nahi.
- Entry filters aur TP/step/level walk-forward: **koi bhi setting in-sample aur
  out-of-sample dono me positive nahi thi** (best IS setting OOS me fail). Isliye koi
  tuning nahi apnayi — defaults rakhe.

Yaani: purana "$800 from $50" grid **bohot bara drawdown** le kar kama raha tha. 5%
safety aur 8× — dono ek sath nahi ho sakte.

## Client (Sandeep) se kya confirm karwana hai
1. **Konsa option**: realistic target (5% par ~+0.2–0.8%/20d) / cent account / longer
   horizon / Growth profile / different strategy.
2. **Cent account**: haan kahe to $50 account grid safely chala sakega (USDJPY-class
   symbol par 17 levels tak).
3. **Growth profile**: likhit (written) approval chahiye; tab tak OFF.
4. Naya realistic profit target + drawdown limit likh kar de.

## Technical notes / gap
- $50 standard ka refusal **sahi** kaam karta hai: log me `[FEAS][WARN] worst-case
  basket=100.00% ... max-safe levels=0` aata hai aur dashboard par `INFEAS` badge.
- Forced-breach test final binary par pass: `RISK BREACH` → `Hard close-all verified:
  no EA positions remain` → `RISK LOCK engaged` → agle din `RISK LOCK released`.
- Sirf **Balanced** preset 11 hafton me positive raha (cent/$1k/$10k); Conservative,
  Aggressive, Growth downtrend me negative. Ye regime ki wajah se hai, isliye koi claim
  nahi — jo test hua wohi likha hai.
- Chart/tables: `evidence/h/` (frontier_scatter.png, frontier_tables.md,
  return_tiers.md, filters_*.csv, wf_*.csv, master_summary.csv).

Koi bhi performance claim sirf real run se hai; jo test nahi hua wo "not run" likha
gaya hai.
