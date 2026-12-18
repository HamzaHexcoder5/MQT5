# FINAL MULTI-WINDOW RESULTS

Deposit 5000 units = $50 cent-equivalent (scale 100). Money shown as % and real $.

## A. By preset (all 21 windows each)

| Preset | n | Mean % | Median % | Best % | Worst % | DD avg % | DD max % | PF | Trades | Breaches | Locks | Median $50→ |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| STRICT_ATFR | 21 | 0.12 | -0.38 | 5.99 | -3.34 | 3.40 | 4.17 | 1.07 | 44 | 0 | 0 | $49.81 |
| BALANCED_ATFR | 21 | 0.18 | -1.07 | 11.96 | -5.52 | 6.15 | 7.04 | 1.01 | 41 | 0 | 0 | $49.47 |
| AGGRESSIVE_CONTROLLED_ATFR | 21 | 0.10 | -2.82 | 26.84 | -10.28 | 11.08 | 13.20 | 1.10 | 41 | 0 | 4 | $48.59 |

## B. By preset and symbol

| Preset | Symbol | n | Mean % | Median % | Best % | Worst % | DD max % | PF |
|---|---|---|---|---|---|---|---|---|
| STRICT_ATFR | EURUSD | 7 | 0.18 | -0.06 | 5.99 | -3.23 | 4.17 | 1.20 |
| STRICT_ATFR | GBPUSD | 7 | -1.04 | -1.14 | 2.61 | -3.34 | 3.98 | 0.84 |
| STRICT_ATFR | USDJPY | 7 | 1.20 | 1.33 | 5.69 | -1.98 | 4.08 | 1.16 |
| BALANCED_ATFR | EURUSD | 7 | -0.17 | -0.20 | 9.64 | -4.93 | 6.78 | 1.05 |
| BALANCED_ATFR | GBPUSD | 7 | -2.35 | -3.19 | 5.99 | -5.52 | 7.04 | 0.78 |
| BALANCED_ATFR | USDJPY | 7 | 3.05 | 3.08 | 11.96 | -3.74 | 6.48 | 1.21 |
| AGGRESSIVE_CONTROLLED_ATFR | EURUSD | 7 | 0.82 | -0.86 | 26.84 | -9.55 | 12.82 | 1.34 |
| AGGRESSIVE_CONTROLLED_ATFR | GBPUSD | 7 | -4.65 | -6.84 | 11.16 | -10.28 | 13.20 | 0.76 |
| AGGRESSIVE_CONTROLLED_ATFR | USDJPY | 7 | 4.13 | 2.51 | 16.81 | -7.50 | 12.44 | 1.20 |

## C. In-sample (2024) vs out-of-sample (2025) vs forward (2026)

| Preset | Period | n | Mean % | Median % | Worst % | DD max % |
|---|---|---|---|---|---|---|
| STRICT_ATFR | IS 2024 | 12 | 0.11 | -0.28 | -3.34 | 4.17 |
| STRICT_ATFR | OOS 2025 | 6 | -0.91 | -0.89 | -2.84 | 4.08 |
| STRICT_ATFR | FWD 2026 | 3 | 2.21 | 2.61 | -1.98 | 3.14 |
| BALANCED_ATFR | IS 2024 | 12 | -0.07 | -1.43 | -5.52 | 7.04 |
| BALANCED_ATFR | OOS 2025 | 6 | -1.22 | -1.27 | -4.67 | 6.56 |
| BALANCED_ATFR | FWD 2026 | 3 | 3.96 | 5.99 | -3.74 | 5.70 |
| AGGRESSIVE_CONTROLLED_ATFR | IS 2024 | 12 | -1.16 | -3.69 | -10.28 | 13.20 |
| AGGRESSIVE_CONTROLLED_ATFR | OOS 2025 | 6 | -2.42 | -3.61 | -9.27 | 12.60 |
| AGGRESSIVE_CONTROLLED_ATFR | FWD 2026 | 3 | 10.17 | 11.16 | -7.50 | 10.44 |

## D. Per-window detail

| Preset | Symbol | Window | Net % | DD % | PF | Trades | Final $50→ | Breaches |
|---|---|---|---|---|---|---|---|---|
| AGGRESSIVE_CONTROLLED_ATFR | EURUSD | 2024-01 | -0.70 | 12.30 | 0.96 | 35 | $49.65 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | EURUSD | 2024-04 | -9.55 | 12.82 | 0.33 | 21 | $45.23 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | EURUSD | 2024-07 | -2.82 | 11.49 | 0.81 | 30 | $48.59 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | EURUSD | 2024-10 | -0.17 | 11.35 | 0.99 | 47 | $49.92 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | EURUSD | 2025-01 | -6.98 | 12.04 | 0.64 | 68 | $46.51 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | EURUSD | 2025-07 | -0.86 | 11.55 | 0.95 | 49 | $49.57 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | EURUSD | 2026-09 | +26.84 | 6.18 | 4.71 | 36 | $63.42 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | GBPUSD | 2024-01 | -10.28 | 12.11 | 0.37 | 21 | $44.86 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | GBPUSD | 2024-04 | -9.58 | 13.20 | 0.50 | 32 | $45.21 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | GBPUSD | 2024-07 | -5.05 | 9.87 | 0.75 | 31 | $47.48 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | GBPUSD | 2024-10 | -6.84 | 12.14 | 0.63 | 24 | $46.58 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | GBPUSD | 2025-01 | -2.68 | 11.57 | 0.88 | 77 | $48.66 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | GBPUSD | 2025-07 | -9.27 | 12.60 | 0.48 | 28 | $45.37 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | GBPUSD | 2026-09 | +11.16 | 9.48 | 1.70 | 41 | $55.58 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | USDJPY | 2024-01 | +16.35 | 9.81 | 1.70 | 64 | $58.17 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | USDJPY | 2024-04 | -4.56 | 11.37 | 0.74 | 42 | $47.72 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | USDJPY | 2024-07 | +16.81 | 8.43 | 1.61 | 47 | $58.40 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | USDJPY | 2024-10 | +2.51 | 12.44 | 1.12 | 29 | $51.26 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | USDJPY | 2025-01 | +9.84 | 9.31 | 1.80 | 63 | $54.92 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | USDJPY | 2025-07 | -4.54 | 12.13 | 0.72 | 33 | $47.73 | 0 |
| AGGRESSIVE_CONTROLLED_ATFR | USDJPY | 2026-09 | -7.50 | 10.44 | 0.71 | 41 | $46.25 | 0 |
| BALANCED_ATFR | EURUSD | 2024-01 | -0.04 | 6.39 | 1.00 | 36 | $49.98 | 0 |
| BALANCED_ATFR | EURUSD | 2024-04 | -4.93 | 6.78 | 0.33 | 21 | $47.53 | 0 |
| BALANCED_ATFR | EURUSD | 2024-07 | -1.93 | 6.09 | 0.77 | 31 | $49.03 | 0 |
| BALANCED_ATFR | EURUSD | 2024-10 | -0.20 | 5.86 | 0.98 | 47 | $49.90 | 0 |
| BALANCED_ATFR | EURUSD | 2025-01 | -3.60 | 6.50 | 0.65 | 69 | $48.20 | 0 |
| BALANCED_ATFR | EURUSD | 2025-07 | -0.13 | 5.87 | 0.98 | 49 | $49.94 | 0 |
| BALANCED_ATFR | EURUSD | 2026-09 | +9.64 | 5.70 | 2.64 | 36 | $54.82 | 0 |
| BALANCED_ATFR | GBPUSD | 2024-01 | -5.52 | 6.56 | 0.38 | 22 | $47.24 | 0 |
| BALANCED_ATFR | GBPUSD | 2024-04 | -5.04 | 7.04 | 0.50 | 32 | $47.48 | 0 |
| BALANCED_ATFR | GBPUSD | 2024-07 | -2.53 | 5.19 | 0.76 | 31 | $48.73 | 0 |
| BALANCED_ATFR | GBPUSD | 2024-10 | -3.19 | 6.54 | 0.66 | 25 | $48.40 | 0 |
| BALANCED_ATFR | GBPUSD | 2025-01 | -1.47 | 6.06 | 0.88 | 77 | $49.27 | 0 |
| BALANCED_ATFR | GBPUSD | 2025-07 | -4.67 | 6.56 | 0.48 | 27 | $47.66 | 0 |
| BALANCED_ATFR | GBPUSD | 2026-09 | +5.99 | 4.79 | 1.81 | 41 | $52.99 | 0 |
| BALANCED_ATFR | USDJPY | 2024-01 | +8.46 | 6.48 | 1.59 | 56 | $54.23 | 0 |
| BALANCED_ATFR | USDJPY | 2024-04 | -0.93 | 6.17 | 0.91 | 45 | $49.54 | 0 |
| BALANCED_ATFR | USDJPY | 2024-07 | +11.96 | 6.15 | 1.66 | 50 | $55.98 | 0 |
| BALANCED_ATFR | USDJPY | 2024-10 | +3.08 | 6.36 | 1.30 | 36 | $51.54 | 0 |
| BALANCED_ATFR | USDJPY | 2025-01 | +3.60 | 6.08 | 1.45 | 63 | $51.80 | 0 |
| BALANCED_ATFR | USDJPY | 2025-07 | -1.07 | 6.42 | 0.85 | 24 | $49.47 | 0 |
| BALANCED_ATFR | USDJPY | 2026-09 | -3.74 | 5.47 | 0.73 | 41 | $48.13 | 0 |
| STRICT_ATFR | EURUSD | 2024-01 | -1.05 | 3.37 | 0.81 | 35 | $49.47 | 0 |
| STRICT_ATFR | EURUSD | 2024-04 | -3.23 | 4.17 | 0.32 | 20 | $48.39 | 0 |
| STRICT_ATFR | EURUSD | 2024-07 | +1.67 | 3.15 | 1.33 | 24 | $50.84 | 0 |
| STRICT_ATFR | EURUSD | 2024-10 | +0.08 | 3.25 | 1.02 | 47 | $50.04 | 0 |
| STRICT_ATFR | EURUSD | 2025-01 | -2.14 | 3.72 | 0.62 | 70 | $48.93 | 0 |
| STRICT_ATFR | EURUSD | 2025-07 | -0.06 | 3.06 | 0.99 | 49 | $49.97 | 0 |
| STRICT_ATFR | EURUSD | 2026-09 | +5.99 | 2.44 | 3.34 | 35 | $53.00 | 0 |
| STRICT_ATFR | GBPUSD | 2024-01 | -3.34 | 3.98 | 0.38 | 51 | $48.33 | 0 |
| STRICT_ATFR | GBPUSD | 2024-04 | +0.44 | 3.98 | 1.09 | 45 | $50.22 | 0 |
| STRICT_ATFR | GBPUSD | 2024-07 | -1.14 | 2.50 | 0.80 | 31 | $49.43 | 0 |
| STRICT_ATFR | GBPUSD | 2024-10 | -2.60 | 3.91 | 0.56 | 36 | $48.70 | 0 |
| STRICT_ATFR | GBPUSD | 2025-01 | -0.38 | 3.14 | 0.94 | 77 | $49.81 | 0 |
| STRICT_ATFR | GBPUSD | 2025-07 | -2.84 | 3.91 | 0.48 | 31 | $48.58 | 0 |
| STRICT_ATFR | GBPUSD | 2026-09 | +2.61 | 2.68 | 1.63 | 38 | $51.30 | 0 |
| STRICT_ATFR | USDJPY | 2024-01 | +3.70 | 3.56 | 1.56 | 62 | $51.85 | 0 |
| STRICT_ATFR | USDJPY | 2024-04 | -0.63 | 3.41 | 0.88 | 45 | $49.68 | 0 |
| STRICT_ATFR | USDJPY | 2024-07 | +5.69 | 3.26 | 1.66 | 50 | $52.85 | 0 |
| STRICT_ATFR | USDJPY | 2024-10 | +1.71 | 3.39 | 1.32 | 36 | $50.85 | 0 |
| STRICT_ATFR | USDJPY | 2025-01 | +1.33 | 3.29 | 1.30 | 63 | $50.67 | 0 |
| STRICT_ATFR | USDJPY | 2025-07 | -1.40 | 4.08 | 0.70 | 42 | $49.30 | 0 |
| STRICT_ATFR | USDJPY | 2026-09 | -1.98 | 3.14 | 0.73 | 43 | $49.01 | 0 |
