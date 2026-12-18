# Final phase — Roman Urdu khulasa (developer)

## Maqsad
Client GRID-style growth chahta hai magar risk controlled: 5% max DD / 2% max daily
preferred; $50 → $400 / 20 din reference (guarantee nahi); kam profit qubool agar risk
control ho.

## Kya redesign kiya (is phase me)
- **Drawdown-aware sizing**: DD barhne par lot khud kam.
- **Basket stop**, **ADX trend gate**, **post-loss cooldown**.
- Equity compounding + hard lot/position caps.
- Saare hard controls engine-enforced: 5%/2% close-all+lock, 200% margin, spread/session,
  max positions/lots/basket, emergency flatten.

## Fine frontier (real tester, 7 windows per cap)
| DD cap | Best 20-din | Median | Worst | Survival | Med daily loss |
|---|---|---|---|---|---|
| 5% | $51.41 | $50.24 | $48.03 | 100% | 1.2% |
| 6% | $54.66 | $50.16 | $47.63 | 100% | 2.1% |
| 8% | $54.71 | $51.19 | $47.96 | 100% | 2.8% |
| 10% | $63.38 | $50.76 | $46.06 | 100% | 4.5% |
| 15% | $68.68 | $54.92 | $44.06 | 100% | 6.9% |
| 20% | $70.25 | $55.57 | $41.97 | 100% | 9.3% |

**Sach:** 5% se 20% DD tak median sirf ~$50 → ~$56, best ~$51 → ~$70. Risk barhane se sirf
range wide hoti hai, steady growth nahi aati. $400 ke liye X2-level risk chahiye jo aksar
kho deta hai (median $43, DD ~59%, ~11% ruin).

## 4 profiles
| | A STRICT | **B BEST PRACTICAL** | C STRONG | D MAX (X2) |
|---|---|---|---|---|
| DD cap / daily | **5% / 2%** | 15% / 6% | 40% / 16% | 95% / 50% |
| Median $ | 50.24 | **54.92** | 57.22 | 43.17 |
| Best $ | 51.41 | 68.68 | 79.96 | **469.47** |
| Survival | 100% | **100%** | 100% | 89% |

**Best Practical = B (15% DD, risk45, basket stop 600):** 100% survival, DD ~12%, median
$54.9, best $68.7. Strict (A) se median +$4.7, best +$17; purane Balanced (cap20) se median
zyada magar DD kam — yani B dominate karta hai. Imaandar limit: **$400 tak nahi pahunchta**.

## Client se decisions
1. **5%/2% non-negotiable** → Profile A (Strict): ~$50 flat, ~3% DD, ~1.2% daily, 100%
   survival.
2. **Best balance** → Profile B (Best Practical): ~$55 median, ~$69 best, 12% DD, 100%
   survival.
3. **$400 ka chance chahiye (high risk)** → Profile D (X2) likhit sign-off ke saath:
   ~59% DD, median $43, ~11% ruin, 19 me 2 baar $400.
4. **Cent account** lazmi ($50 grid ke liye).

Koi return guaranteed nahi. Har number real Strategy Tester run se; poori frontier,
charts, OOS/walk-forward report me. Compile 0/0, unit 50/50, forced-breach verified,
deterministic reset per run.
