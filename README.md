# Tipping points at the exit: modelling crowd crushes for station design

DESE71019 Modelling & Simulation coursework (Imperial College London, 2026/27), Wolfram Mathematica.
Lok Hang Liang and Ziai Tu.

**Design question.** How wide must the exits of a busy station concourse be, and which operational measures
keep the density at the exits below the crush threshold?

**Link to the course theme.** Escaping animals show the same collective behaviour: ants escaping through two exits
break the symmetry (Altshuler et al. 2005) and sheep clog at a gate (Garcimartín et al. 2015). The crush trap is the
crowd version of the spruce-budworm outbreak.

## Start here
- **`report.pdf`** — the report.
- **`crowd_crush_exit_design.nb`** — the notebook. Evaluate it top to bottom (about 10 minutes). It contains the model,
  the analysis, the figures of the report, short conclusions after each section, three interactive explorers
  (`Manipulate`) and an animation. Long computations load saved results by default (`runHeavy = False`);
  set `runHeavy = True` to recompute everything (of the order of an hour on 8 cores; `chaos_lyapunov.wls` is the longest).

## The models
| Model | Adds | New behaviour |
|---|---|---|
| 1 | one exit, conserved upstream queue | unique stable node |
| 2 | falls and blockage | saddle-node fold: the crush trap (hysteresis) |
| 3 | second exit, exit choice, perception lag | pitchfork (subcritical with falls: a stable one-sided crush below the threshold) and cascade (herding); Hopf cycle (lagged avoidance) |
| 4 | pulsed arrivals | locking, quasi-periodicity, chaos in a narrow band of pulse periods |
| use | ensembles over uncertain parameters | risk maps; smoothing, signage, displays, gates and an entry-flow limiter |

## Files
| File | Role | Report figures |
|---|---|---|
| `crowd_v5_core.wl` | model equations (dimensional form and scaling in the header); entry gates (`WhenEvent`) and entry-flow cap | |
| `ens_defs.wl` | parameter draws, one station run, outcome measures, statistics | |
| `lyap_defs.wl` | checked segment integrator, Lyapunov estimator | |
| `make_figures.wls` | calibration, Models 1–3 → `results.txt` | Figs 2–5, 10–12 (Appendices A, B, D) |
| `chaos_lyapunov.wls` | Lyapunov exponents, scans, prediction horizon → `results_chaos.txt`, `chaos_results.m` | |
| `make_fig6_chaos.wls` | Poincaré sections and the chaos figure → `results_fig6.txt` | Fig 6 |
| `make_figures_ens.wls` | risk maps with and without the limiter → `results_ens.txt`, `ens_results.m` | Fig 7 |
| `fig7_plot.wl`, `replot_fig7.wls` | drawing code of Fig 7; redraws it from `ens_results.m` without re-running the ensemble | Fig 7 |
| `ens_interventions.wls` | paired interventions, sensitivity → `results_int.txt`, `int_results.m` | Figs 8–9 |
| `numerics_check.wls` | step-size and tolerance tests → `results_numerics.txt` | Appendix C |
| `make_animation.wls` | `figures/anim_cascade.gif`, `figures/anim_cycle.gif` | Appendix E |
| `make_explorer_still.wls` | picture of Explorer 3 for the report (written by `tools/build_notebook.py`) | Appendix E |
| `make_diagrams.py` | systems diagrams in `figures/diagrams/` (Python, matplotlib) | Fig 1 |
| `docs/parameter_table.md` | variables, parameters, units, ranges, sources | Table 2 |
| `report/` | LaTeX source of the report | |
| `tools/` | `build_notebook.py`, `build_notebook.wls` (rebuild the notebook from the scripts), `run_heavy.sh` | |

## Figure files
File names keep their working numbers. Report Fig 1 is `figures/diagrams/fig_sys_all.pdf`; Fig 2 `fig1_bifurcation.png`; Fig 3 `fig3_surge_recovery.png`; Fig 4 `fig4_pitchfork.png`; Fig 5 `fig5_hopf.png`; Fig 6 `fig6_chaos_test.png`; Fig 7 `fig7_risk_heatmap.png`; Fig 8 `fig8_interventions.png`; Fig 9 `fig9_smoothing.png`; Fig 10 `fig0_calibration.png`; Fig 11 `fig2_trap_map.png`; Fig 12 `figA_hopf_threshold.png`; Fig 13 `anim_cascade_still.png` and `explorer_still.png`.

## Reproduce everything from the command line
```
W=/Applications/Wolfram.app/Contents/MacOS/wolframscript
$W -file make_figures.wls
$W -file chaos_lyapunov.wls && $W -file make_fig6_chaos.wls
$W -file make_figures_ens.wls
$W -file ens_interventions.wls
$W -file numerics_check.wls
$W -file make_animation.wls
python3 tools/build_notebook.py && $W -file make_explorer_still.wls && $W -file tools/build_notebook.wls
python3 make_diagrams.py figures/diagrams
```
All paths are relative to this folder and random seeds are fixed. Individual chaotic trajectories are sensitive to the last
bit of a parameter, so Lyapunov estimates reproduce to within their standard errors, not digit for digit.

## Data
Exit-flow calibration: Nicolas, Bouzat & Kuperman (2017), Transportation Research Part B 99, Table 1. Full references are in the report.
