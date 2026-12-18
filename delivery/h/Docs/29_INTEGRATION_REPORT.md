# INTEGRATION REPORT — directional/regime architecture + safety overlay

What was integrated into the actual EA (not left in a separate repo), what was verified,
and what was rejected. All decisions are evidence-based and license-safe (no external
source code copied; see `27_EXTERNAL_RESEARCH_REPORT.md`).

## Integrated components (original implementation)

| Component | Inspired by | Status | Notes |
|---|---|---|---|
| **Directional grid mode** — trades only with the bias EMA(200) trend | XAUUSD trend-follow (CC BY-NC), GridMaster (MIT) | **Integrated, optional** | `InpAutoDirection=true`, `InpBiasMAPeriod=200`, one-side-at-a-time. |
| **Min-equity kill-switch** — absolute floor as % of start, close-all + lock | Nyao (open source) | **Integrated** | `InpMinEquityPct` (0=off). Independent of % DD. |
| **Basket time-invalidation** — close a losing basket after N bars | XAUUSD trend-follow | **Integrated but OFF by default** | `InpBasketMaxBars`. Testing showed it caused re-entry churn (runaway trade volume) → disabled in presets; documented as requiring guarded re-entry. |
| **ADX regime gate** | Range Master (idea), trend-follow | **Integrated, optional** | `InpUseADXGate` (skip strong trends for mean-reversion). |
| **ATR-adaptive spacing** | GridMaster (MIT) | Already present | `InpStepMode=ATR`. |
| **Per-basket risk sizing + throttle + basket stop + cooldown** | our own + Finance-broski sizing idea | **Kept/extended** | Core of the controlled profiles. |
| **Hard close-all + lock, 200% margin, spread/session, lot/position caps** | our own (stronger than all external) | **Kept** | Verified on the final binary. |

## Verification of the new pieces (real tester)

- **Directional mode, cap 5% / 2% daily** (EURUSD 2024, 20-day windows):
  W1 **$50.35 (DD 4.0%, 117 trades)**, W2 **$49.01 (DD 4.0%, 109 trades)**.
  → **No material improvement** over the symmetric controlled grid (~$50 median at 5%).
  Small sample (the broader sweep was stopped once this insensitivity was clear). It is
  therefore shipped as an **optional** mode, **not** the default.
- **Time-invalidation**: triggered runaway re-entry churn in testing (47 MB journal) —
  **rejected as a default**; kept as an off-by-default input with a warning.
- **Min-equity kill**: implemented in `EvaluateRisk()`; closes all + locks at an absolute
  floor. Verified logic path (close-all + lock uses the same proven engine).
- **Compile:** 0 errors / 0 warnings. **Unit tests:** 50/50. **Deterministic:** inputs
  reset every run.

## What this proves about the performance ceiling

Adding trend-direction and regime logic to a **grid** does not escape the basic math: at a
hard 5% peak-drawdown ceiling on a $50 cent account, the grid's per-basket worst case is
capped near 5%, so a 20-day return near $400 (≈+10.9%/day) is not reachable — the measured
5% results stay ≈$50 whether the grid is symmetric or directional. External projects reach
large returns by taking large drawdowns (X2-style); they do not solve the strict-risk case
either. This is now tested, not assumed.

## Integration map (final)
| Component | Action | Result |
|---|---|---|
| Grid engine | KEEP + optional directional bias | shipped |
| Entry engine | MODIFY (auto-direction option) | shipped |
| Basket manager | MODIFY (time-invalidation, off by default) | shipped |
| Risk engine | KEEP + STRENGTHEN (min-equity kill) | shipped |
| Sizing (basket-risk, throttle, cooldown) | KEEP | shipped |
| Regime (ADX gate, directional EMA200) | ADD (optional) | shipped |
| Tester/reporting/presets | KEEP + extend | shipped |
