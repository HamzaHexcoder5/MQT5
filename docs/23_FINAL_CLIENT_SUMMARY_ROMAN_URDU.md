# Final risk-adjusted stage — Roman Urdu khulasa (developer)

## Is stage me kya kiya
X2 ($50 → $469 / 20 din) ko baseline ceiling maana (growth mumkin hai, proven), phir
engine ko client ki asal priority — **pehle capital bachao, phir grow** — par dobara
banaya. Naye controls engine me lagaye:
- **Drawdown throttle**: DD barhne par lot khud kam hota jaata hai (runaway grid se
  bachao).
- **Basket stop**: loss wali basket cut ho jaati hai.
- **ADX trend gate**: strong trend me nayi basket nahi.
- Client ke hard limits barqarar: DD close-all + lock, daily-loss close, 200% margin
  floor, spread/session filter, lot/position caps.

## Asli trade-off (real tester, 20 windows)
Pura return-vs-DD space search kiya. Frontier tees hai:

| Allowed DD | Best 20-din | Median | Survival |
|---|---|---|---|
| ≤5% | ~$51.76 | ~$50 | 100% |
| ≤10% | ~$87.73 | ~$57 | 100% |
| ≤15% | ~$92.30 | ~$53 | 100% |
| ≤20% | ~$118.30 | ~$53 | 100% |
| ≤40% (controlled) | ~$80 (median $57) | $57 | 100% |
| 60–95% (X2) | **$469** | **$43** | 89% |

Matlab: **strong DD control ke saath growth chhoti hai; $400 ke liye X2-level risk
chahiye jo aksar $50 ke aas paas khatam hota hai aur kabhi account ruin karta hai.**
Yeh sach hai — chhupana nahi.

## Teen profiles (sab 100% survival testing me)
| | Conservative | **Balanced (recommended)** | Aggressive |
|---|---|---|---|
| DD cap / daily | 5% / 2% | 20% / 8% | 40% / 16% |
| Basket risk | 15% | 60% | 80% |
| Median 20-din $ | $50.28 | $50.73 | $57.22 |
| Best 20-din $ | $51.76 | $70.25 | $79.96 |
| Median DD | 2.5% | 16.1% | 25.1% |
| Survival | 100% | 100% | 100% |

## BEST PRACTICAL = Balanced (cap 20%, risk 60%)
X2 se behtar kyun: **100% survival** (X2: 89%), **~16% median DD** (X2: 59%), positive
median, PF1.06, 2024/2025 dono me consistent. Imaandar limit: **$400 tak nahi
pahunchta** (~$70 best). Yeh drawdown control ki qeemat hai — jaisa client ne qubool
kiya tha.

X2 sirf **Maximum Growth (high-risk)** preset ke tor par available — yehi $400 tak
pahuncha (19 me 2 baar), magar **safe nahi**; written sign-off chahiye.

## Client se decisions
1. **Balanced** default confirm karein (recommended), ya
2. **Aggressive** (zyada upside ~$80, DD ~25%), ya
3. **Maximum Growth (X2)** — likhit sign-off: ~60% typical DD aur account loss ka risk
   qubool, ~10% chance $400.
4. **Cent account** confirm karein (lazmi).
5. Aage ke liye realistic profit/DD limit dein.

Har number real Strategy Tester run se; koi guarantee nahi. Safety controls final binary
par verified (compile 0/0, unit 50/50, forced-breach pass, deterministic reset per run).
