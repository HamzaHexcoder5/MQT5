# 40 — CLIENT SUMMARY (ROMAN URDU)

## Kya bana hai

Aap ka MT5 robot dobara banaya gaya hai — **Adaptive Trend-Filtered Risk-Capped Basket
Grid (v4.00)**. Isme purani X2 wali grid growth ka idea rakha gaya hai, lekin wo
uncontrolled averaging hata di gayi hai jis se drawdown hua tha.

Ab EA:
- sirf tab entry leta hai jab trend, ADX direction, RSI pullback, volatility, spread,
  session aur news — sab agree karein;
- trend invalid ho jaye to us ke against positions add karna band kar deta hai;
- har basket ko average, target, stop aur hard risk budget ke sath manage karta hai;
- **5% peak-equity drawdown, 2% daily loss aur 200% minimum margin** ko hard enforce
  karta hai, verified close-all aur lock ke sath;
- un pairs ko trade nahi karta jo validation me pass nahi hue.

## Kya test hua

- **109 unit tests** — sab pass.
- **10 integration checks** — forced drawdown breach, daily-loss breach, level cap,
  duplicate basket, spread block, news block, margin floor, close-all, lock aur next-day
  release — sab pass.
- **63 real Strategy Tester runs**: 3 presets × 3 pairs × 7 alag 20-din windows, 2024,
  2025 aur 2026 me.

## Measured results

Primary — **STRICT (5% / 2%)**, sirf **USDJPY** par (yehi pair pass hua):

| | Har 20 din ka result |
|---|---|
| Median | **+1.33%** ($50 → $50.67) |
| Best | +5.69% ($52.85) |
| Worst | −1.98% ($49.01) |
| Maximum drawdown | **4.08%** (cap 5%) |
| Hard breaches | **0** |
| Survival | 7 / 7 windows |

Optional — **BALANCED (8% / 3%)**, same pair: median +3.08%, best +11.96%, worst −3.74%,
max drawdown 6.48%, 0 breaches.

Optional — **AGGRESSIVE CONTROLLED (15% / 6%)**: median +2.51%, best +16.81% ($58.40),
max drawdown 12.44%, 0 breaches, 4 temporary locks.

## Saaf baat

**$400 nahi mila.** Sab se behtar tested 20-din ka result $58.40 hai, aur us ke liye
12.4% drawdown chahiye. 5% drawdown ki hard limit ke andar $50 ko 20 din me 8 guna
karne ka maths allow nahi karta. X2 ne ek dafa $469 diya tha, lekin ~59% typical
drawdown, $43 median aur ~11% ruin ke sath — bilkul wohi behaviour jo aap ne hatwane ko
kaha tha.

EURUSD STRICT me taqreeban flat tha; GBPUSD negative tha. Is liye client presets me ye
dono disable hain. Aap chahen to `_ALLMAJORS` presets se research kar sakte hain.

Ye bhi disclose hai: 2025 out-of-sample teeno majors par negative tha. Ek alag
walk-forward test (24 runs) ne confirm kiya ke har parameter variant ka 2024 edge 2025 me
khatam ho gaya — shipped USDJPY variant in-sample +4.70% se out-of-sample −0.03% par aa
gaya. 2026 ke windows positive hain magar kam hain. Ye ek capital-protective system hai
jis me chhota, asli magar unstable edge hai — guaranteed compounder nahi. Real capital
lagane se pehle apne broker par forward-test zaroor karein.

## Aap ko kya karna hai

1. `RiskManagedGridEA.ex5` aur `STRICT_ATFR.set` install karein.
2. Apne broker ke **cent demo account** par **USDJPY** chart par attach karein.
3. Dashboard par 5%/2%/200% limits, symbol whitelist aur `[FEAS]` refusal check karein.
4. Kam az kam 20 trading din forward-test karein aur upar wale numbers se compare karein.
5. Sirf agar aap 8% drawdown ceiling accept karein to BALANCED try karein. AGGRESSIVE ko
   written opt-in rakhein.

Tamam source code, presets, tests, reports, CSVs, charts aur ye summary delivery package
me hain. Koi profitability promise nahi hai; jo numbers diye hain wo tester ne actually
produce kiye hain.
