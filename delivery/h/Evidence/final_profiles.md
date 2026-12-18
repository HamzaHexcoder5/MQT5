# Second-stage: risk-first profiles & Pareto frontier

### Pareto frontier — return achieved by realized drawdown band (all real runs)

| DD band % | Runs | Median $ | P90 $ | Best $ | Median PF | Surv% | Best tag |
|---|---|---|---|---|---|---|---|
| 0-5 | 13 | 50.24 | 51.36 | 51.76 | 1.02 | 100.0 | K1_EURUSD_2025_07 |
| 5-7.5 | 3 | 57.9 | 60.68 | 61.38 | 1.6 | 100.0 | B3_GBPUSD_2024_01 |
| 7.5-10 | 19 | 58.7 | 82.42 | 87.73 | 1.24 | 100.0 | CI_EURUSD_2024_W2 |
| 10-15 | 18 | 58.13 | 86.7 | 92.3 | 1.35 | 100.0 | RF2_EURUSD_2024_04 |
| 15-20 | 14 | 64.84 | 107.94 | 118.3 | 1.54 | 100.0 | CI_USDJPY_2024_W1 |
| 20-101 | 107 | 44.7 | 145.09 | 469.47 | 0.95 | 86.0 | X2_GBPUSD_2024_W1 |

### Candidate profiles across windows

| Profile | Runs | Hits400 | Median $ | Best $ | Worst $ | Surv% | MedianDD% | WorstDD% | MedianPF |
|---|---|---|---|---|---|---|---|---|---|
| Conservative candidate (cap 5%, risk 15%) | 10 | 0 | 50.28 | 51.76 | 48.03 | 100.0 | 2.5 | 4.0 | 1.03 |
| Balanced- candidate (cap 10%, risk 40%) | 10 | 0 | 49.02 | 61.38 | 46.21 | 100.0 | 8.3 | 8.6 | 0.89 |
| Balanced+ candidate (cap 15%, risk 50%) | 10 | 0 | 47.16 | 62.14 | 43.95 | 100.0 | 12.9 | 14.6 | 0.82 |
| Growth candidate (cap 20%, risk 60%) | 10 | 0 | 50.73 | 70.25 | 41.77 | 100.0 | 16.1 | 20.4 | 1.06 |
| Controlled aggressive (cap 30%, risk 70%) | 10 | 0 | 50.99 | 84.82 | 35.67 | 100.0 | 20.7 | 29.2 | 1.03 |
| Controlled aggressive+ (cap 40%, risk 80%) | 10 | 0 | 57.22 | 79.96 | 35.82 | 100.0 | 25.1 | 38.8 | 1.18 |
| Aggressive X2 (cap 95%, risk 95%) | 19 | 2 | 43.17 | 469.47 | 4.23 | 89.0 | 58.6 | 95.3 | 0.92 |

### Best-practical ranking (survival + DD + return)

| Profile | Runs | Hits400 | Median $ | Best $ | Worst $ | Surv% | MedianDD% | WorstDD% | MedianPF | score |
|---|---|---|---|---|---|---|---|---|---|---|
| Aggressive X2 (cap 95%, risk 95%) | 19 | 2 | 43.17 | 469.47 | 4.23 | 89.0 | 58.6 | 95.3 | 0.92 | 131.67000000000002 |
| Conservative candidate (cap 5%, risk 15%) | 10 | 0 | 50.28 | 51.76 | 48.03 | 100.0 | 2.5 | 4.0 | 1.03 | 69.03 |
| Balanced- candidate (cap 10%, risk 40%) | 10 | 0 | 49.02 | 61.38 | 46.21 | 100.0 | 8.3 | 8.6 | 0.89 | 64.87 |
| Controlled aggressive+ (cap 40%, risk 80%) | 10 | 0 | 57.22 | 79.96 | 35.82 | 100.0 | 25.1 | 38.8 | 1.18 | 64.67 |
| Growth candidate (cap 20%, risk 60%) | 10 | 0 | 50.73 | 70.25 | 41.77 | 100.0 | 16.1 | 20.4 | 1.06 | 62.67999999999999 |
| Balanced+ candidate (cap 15%, risk 50%) | 10 | 0 | 47.16 | 62.14 | 43.95 | 100.0 | 12.9 | 14.6 | 0.82 | 60.709999999999994 |
| Controlled aggressive (cap 30%, risk 70%) | 10 | 0 | 50.99 | 84.82 | 35.67 | 100.0 | 20.7 | 29.2 | 1.03 | 60.64000000000001 |

