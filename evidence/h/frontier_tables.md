# Return vs Drawdown frontier (real MT5 Strategy Tester)

Window 20d = 2026.09.15–2026.10.05; full = 2026.09.14–2026.12.04. 1-minute OHLC, EURUSD_RMG, leverage 1:500. Growth* = above-checklist profile (ack on).

### 20-day window

| Account | Preset | Net % | MaxDD % | PF | Trades | Breaches | Feasible | MaxSafeLvls | WorstCase% |
|---|---|---|---|---|---|---|---|---|---|
| $50 std | Conservative | -4.12 | 4.12 | 0.0 | 2 | 2 | no | 0 | 48.0 |
| $50 std | Balanced | -0.32 | 5.08 | 0.92 | 3 | 16 | no | 0 | 100.0 |
| $50 std | Aggressive | -1.72 | 5.45 | 0.84 | 4 | 16 | no | 0 | 315.0 |
| $50 std | Growth* | -7.44 | 10.95 | 0.6 | 6 | 1 | no | 0 | 141.0 |
| $50 cent | Conservative | -0.4 | 0.58 | 0.5 | 22 | 0 | yes | 11 | 0.48 |
| $50 cent | Balanced | -0.31 | 0.63 | 0.82 | 40 | 0 | yes | 13 | 1.0 |
| $50 cent | Aggressive | -4.17 | 4.31 | 0.4 | 63 | 2 | yes | 14 | 3.15 |
| $50 cent | Growth* | -0.7 | 1.14 | 0.74 | 73 | 0 | yes | 23 | 1.41 |
| $200 | Conservative | -2.23 | 5.07 | 0.77 | 20 | 6 | no | 1 | 12.0 |
| $200 | Balanced | -1.09 | 4.29 | 0.96 | 29 | 4 | no | 1 | 25.0 |
| $200 | Aggressive | -2.21 | 4.68 | 0.84 | 21 | 3 | no | 1 | 78.75 |
| $200 | Growth* | -4.32 | 10.3 | 0.89 | 61 | 4 | no | 2 | 35.25 |
| $1,000 | Conservative | -2.01 | 2.91 | 0.5 | 22 | 0 | yes | 4 | 2.4 |
| $1,000 | Balanced | -1.57 | 3.17 | 0.82 | 40 | 0 | yes | 5 | 5.0 |
| $1,000 | Aggressive | -5.07 | 5.26 | 0.6 | 51 | 6 | no | 4 | 15.75 |
| $1,000 | Growth* | -3.49 | 5.69 | 0.74 | 73 | 0 | yes | 8 | 7.05 |
| $10,000 | Conservative | -0.2 | 0.29 | 0.5 | 22 | 0 | yes | 17 | 0.24 |
| $10,000 | Balanced | -0.16 | 0.32 | 0.82 | 40 | 0 | yes | 20 | 0.5 |
| $10,000 | Aggressive | -2.14 | 2.97 | 0.48 | 73 | 0 | yes | 21 | 1.57 |
| $10,000 | Growth* | -0.7 | 1.14 | 0.74 | 73 | 0 | yes | 35 | 1.41 |

### Full available period

| Account | Preset | Net % | MaxDD % | PF | Trades | Breaches | Feasible | MaxSafeLvls | WorstCase% |
|---|---|---|---|---|---|---|---|---|---|
| $50 std | Conservative | -4.12 | 4.12 | 0.0 | 2 | 2 | no | 0 | 48.0 |
| $50 std | Balanced | -0.32 | 5.08 | 0.92 | 3 | 62 | no | 0 | 100.0 |
| $50 std | Aggressive | -1.72 | 5.45 | 0.84 | 4 | 62 | no | 0 | 315.0 |
| $50 std | Growth* | -7.44 | 10.95 | 0.6 | 6 | 1 | no | 0 | 141.0 |
| $50 cent | Conservative | -0.69 | 1.17 | 0.79 | 106 | 0 | yes | 11 | 0.48 |
| $50 cent | Balanced | 0.16 | 0.65 | 1.02 | 206 | 0 | yes | 13 | 1.0 |
| $50 cent | Aggressive | -4.17 | 4.31 | 0.4 | 63 | 2 | yes | 14 | 3.15 |
| $50 cent | Growth* | -0.13 | 1.57 | 0.99 | 348 | 0 | yes | 23 | 1.41 |
| $200 | Conservative | -2.23 | 5.07 | 0.77 | 20 | 52 | no | 1 | 12.0 |
| $200 | Balanced | -1.09 | 4.29 | 0.96 | 29 | 4 | no | 1 | 25.0 |
| $200 | Aggressive | -2.21 | 4.68 | 0.84 | 21 | 3 | no | 1 | 78.75 |
| $200 | Growth* | -8.83 | 10.82 | 0.82 | 65 | 5 | no | 2 | 35.25 |
| $1,000 | Conservative | -2.86 | 4.28 | 0.78 | 82 | 0 | yes | 4 | 2.4 |
| $1,000 | Balanced | 0.78 | 3.2 | 1.02 | 206 | 0 | yes | 5 | 5.0 |
| $1,000 | Aggressive | -5.07 | 5.26 | 0.6 | 51 | 52 | no | 4 | 15.75 |
| $1,000 | Growth* | -0.66 | 7.52 | 0.99 | 348 | 0 | yes | 8 | 7.05 |
| $10,000 | Conservative | -0.34 | 0.59 | 0.79 | 106 | 0 | yes | 17 | 0.24 |
| $10,000 | Balanced | 0.08 | 0.33 | 1.02 | 206 | 0 | yes | 20 | 0.5 |
| $10,000 | Aggressive | -0.4 | 3.2 | 0.97 | 347 | 0 | yes | 21 | 1.57 |
| $10,000 | Growth* | -0.13 | 1.57 | 0.99 | 348 | 0 | yes | 35 | 1.41 |
