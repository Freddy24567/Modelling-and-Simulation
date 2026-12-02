# Tipping points at the exit: modelling crowd crushes for station design

DESE71019 Modelling and Simulation coursework, Imperial College London, 2026/27 (Wolfram Mathematica).
Lok Hang Liang and Ziai Tu.

**Design question.** How wide must the exits of a busy station concourse be, and which operational measures
keep the density at the exits below the crush threshold?

![Herding cascade: exit 1 is crushed, the queue backs up and exit 2 follows](figures/anim_cascade.gif)

*Model 3 with herding and falls. Exit 1 is overloaded, its throughput collapses, the queue backs up and exit 2 is crushed
four minutes later.*

## Start here

- **[`report.pdf`](report.pdf)**: the report.
- **[`crowd_crush_exit_design.nb`](crowd_crush_exit_design.nb)**: the notebook (Mathematica). All outputs are saved, so it can
  be read without running anything. It has the model, the analysis, every figure of the report, a short conclusion after
  each section, three interactive explorers (`Manipulate`) and an animation.
- **[`crowd_crush_exit_design.pdf`](crowd_crush_exit_design.pdf)**: the same notebook as a PDF, for reading without Mathematica.

## Main results

- Falls create a **crush trap**: at nominal parameters a crush forms above 1.72 persons per second per metre of exit
  and clears only below 0.87. The onset flow was not fitted and matches measured bottleneck capacity.
- With two exits, herding breaks the even split in a **subcritical pitchfork**: a one-sided crush coexists with the even
  split far below the threshold, and above it the crush cascades to both exits. Strong avoidance on out-of-date
  information oscillates (**Hopf**). Pulsed arrivals give weak **chaos** only near a 30 s pulse period.
- Width alone is safe only if people do not herd. Two measures prevent persistent crushes for every behaviour tested:
  dividing arrivals evenly between the exits, and an **entry-flow limiter** set below the crush-onset flow.

| Crush trap (report Fig 2) | Risk maps (report Fig 7) |
|---|---|
| ![Model 2: steady states, regime diagram and phase portraits](figures/fig02_crush_trap.png) | ![Risk over exit width and herding strength](figures/fig07_risk_maps.png) |

![Anti-phase cycle of the two exits](figures/anim_cycle.gif)

*Strong avoidance with a 10 s perception lag: the two exits fill and empty in anti-phase every 25 s.*

## The models

| Model | Adds | New behaviour |
|---|---|---|
| 1 | one exit, conserved upstream queue | unique stable node |
| 2 | falls and blockage | saddle-node fold: the crush trap (hysteresis) |
| 3 | second exit with exit choice; perception lag | pitchfork and cascade (herding); Hopf cycle (lagged avoidance) |
| 4 | pulsed arrivals | locking, quasi-periodicity, chaos in a narrow band of pulse periods |

Model 4 is then used for design under uncertainty: ensembles over uncertain parameters, risk maps, and ten options
(smoothing, signage, displays, gates, an even split, an entry-flow limiter and combinations).

## Report figures

| Report figure | File in `figures/` | Made by | Notebook section |
|---|---|---|---|
| 1 Systems diagram | `fig01_systems_diagram.pdf` | `make_diagrams.py` | 1 |
| 2 Crush trap | `fig02_crush_trap.png` | `make_figures.wls` | 3 |
| 3 Surge and recovery | `fig03_surge_recovery.png` | `make_figures.wls` | 3 |
| 4 Herding | `fig04_herding.png` | `make_figures.wls` | 4 |
| 5 Lagged avoidance | `fig05_lagged_avoidance.png` | `make_figures.wls` | 4 |
| 6 Chaos tests | `fig06_chaos.png` | `chaos_lyapunov.wls`, then `make_fig6_chaos.wls` | 5 |
| 7 Risk maps and sensitivity | `fig07_risk_maps.png` | `make_figures_ens.wls` (drawing: `fig7_plot.wl`) | 6 |
| 8 Interventions | `fig08_interventions.png` | `ens_interventions.wls` (drawing: `fig8_plot.wl`) | 6 |
| 9 Smoothing | `fig09_smoothing.png` | `ens_interventions.wls` | 6 |
| A1 Calibration, A2 Hopf threshold | `figA1_calibration.png`, `figA2_hopf_threshold.png` | `make_figures.wls` | 2, 4 |
| A3 Animation frame, A4 Explorer | `figA3_animation_frame.png`, `figA4_explorer.png` | `make_animation.wls`, `make_explorer_picture.wls` | Explorers |

Files named `extra_*.png` are shown in the notebook but not in the report.

## Files

| File | Role |
|---|---|
| `crowd_core.wl` | model equations (dimensional form and scaling in the header), entry gates (`WhenEvent`), entry-flow cap |
| `ens_defs.wl` | parameter draws, one station run, outcome measures, statistics |
| `lyap_defs.wl` | checked segment integrator, Lyapunov estimator |
| `make_figures.wls` | calibration and Models 1–3; writes `results.txt` |
| `chaos_lyapunov.wls`, `make_fig6_chaos.wls` | Lyapunov exponents, scans, prediction horizon, orbit diagram; write `results_chaos.txt`, `chaos_results.m`, `results_fig6.txt` |
| `make_figures_ens.wls` | risk maps with and without the limiter; writes `results_ens.txt`, `ens_results.m` |
| `ens_interventions.wls` | paired interventions; writes `results_int.txt`, `int_results.m` |
| `replot_fig7.wls`, `replot_fig8.wls` | redraw Figs 7 and 8 from the saved results in a few seconds |
| `numerics_check.wls` | step-size, tolerance and conservation tests; writes `results_numerics.txt` |
| `make_animation.wls` | the two GIFs |
| `make_diagrams.py` | systems diagram (Python, matplotlib) |
| `docs/parameter_table.md` | variables, parameters, units, ranges and sources (report Table 2) |
| `report/` | LaTeX source of the report |
| `tools/` | `build_notebook.py` and `build_notebook.wls` assemble the notebook from the scripts, so the notebook's code is the code that made the report's figures |

## Reproduce

Requirements: Wolfram Mathematica 15.0 (with `wolframscript` on the path); Python 3 with matplotlib for the systems diagram.

The quickest check redraws two figures from the saved results:

```
wolframscript -file replot_fig7.wls
wolframscript -file replot_fig8.wls
```

Everything from scratch (of the order of an hour on 8 cores; `chaos_lyapunov.wls` is the longest):

```
wolframscript -file make_figures.wls
wolframscript -file chaos_lyapunov.wls
wolframscript -file make_fig6_chaos.wls
wolframscript -file make_figures_ens.wls
wolframscript -file ens_interventions.wls
wolframscript -file numerics_check.wls
wolframscript -file make_animation.wls
python3 make_diagrams.py figures
python3 tools/build_notebook.py
wolframscript -file make_explorer_picture.wls
wolframscript -file tools/build_notebook.wls
```

All paths are relative to this folder and random seeds are fixed. Chaotic trajectories are sensitive to the last bit of a
parameter, so Lyapunov estimates reproduce to within their standard errors, not digit for digit.

## Data and sources

- Exit-flow calibration: Nicolas, Bouzat & Kuperman (2017), *Transportation Research Part B* 99, 30–43, Table 1.
- Comparison data: Seyfried et al. (2009), *Transportation Science* 43, 395–406; Helbing, Johansson & Al-Abideen (2007),
  *Physical Review E* 75, 046109; Haghani et al. (2016), *PLoS ONE* 11(11), e0166908.
- Design flows: Network Rail (2023), *Station Capacity Planning*, NR/GN/CIV/100/03; Sports Grounds Safety Authority (2018),
  *Guide to Safety at Sports Grounds*.
- Course-theme links: Altshuler et al. (2005), Garcimartín et al. (2015), Ludwig, Jones & Holling (1978).

The full reference list with DOIs is in the report.

## How to cite

Liang, L.H. and Tu, Z. (2026). *Tipping points at the exit: modelling crowd crushes for station design*. DESE71019
coursework, Imperial College London. https://github.com/Freddy24567/Modelling-and-Simulation
