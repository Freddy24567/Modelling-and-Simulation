# Variables and parameters (report Table 2, with sources)

Status: **D** = fitted to data, **L** = taken from the literature, **M** = modelling choice (no direct measurement; swept or justified in the text), **S** = scenario or design choice.

## Variables
| Symbol | Meaning | Units | Non-dimensional form |
|---|---|---|---|
| t | time | s | s = t/T |
| ρ_i | density in the approach zone in front of exit i | persons m⁻² | u_i = ρ_i/ρ_max ∈ [0, 1] |
| Q | people queuing upstream (cannot enter a full zone) | persons | q = Q/N_max, with N_max = L_z w ρ_max (one full zone) |
| K_i | blocked fraction of exit i (the flow lost is c K_i) | – | K_i |
| y_j | lagged perceived density difference ρ₁ − ρ₂, stage j = 1…m (choice uses y_m) | persons m⁻² | y_j/ρmax (the code stores the scaled value, so κ = kρmax multiplies it) |

## Parameters
| Symbol | Meaning | Units | Value / range | Status | Source / justification | Controllable? |
|---|---|---|---|---|---|---|
| v_d | exit passage speed (slope of J = v_d ρ) | m s⁻¹ | 0.402 ± 0.011 | **D** | fit through origin to Nicolas, Bouzat & Kuperman 2017 Table 1 (9 runs, 72 cm doorway), adj. R² 0.993. Residuals are systematic: the line under-predicts at low density (−23% at 2.7 m⁻²) and over-predicts by 8% at 9.0 m⁻², so the data are mildly concave; a saturating fit puts its half-saturation density (22 m⁻²) far beyond the data, so it cannot be identified. Linear is a first-order choice; ±20% factor f ∈ [0.8, 1.2] covers it in the ensemble. The adj. R² of a fit through the origin is uncentred (not comparable with the saturating fit's 0.972). Scope: competitive egress through one 72 cm doorway, so v_dρmax = 3.8 persons m⁻¹ s⁻¹ is well above design capacities (Green Guide level exits: 82 persons m⁻¹ min⁻¹ = 1.37 m⁻¹ s⁻¹); all real-unit thresholds scale with v_d | no |
| ρ_max | close-packing density | m⁻² | 9–10 | **L** | Nicolas 2017 (≈ 9 m⁻² at the exit); Helbing et al. 2007 | no |
| ρ_c | crush (falls) onset density | m⁻² | 6–8 | **L** | No single published threshold: Still (2000, PhD thesis, Warwick) gives significant crush risk above ≈ 4 m⁻² and later interviews above ≈ 6 m⁻²; Fruin (1993) ≈ 7 m⁻² very dangerous. Liang et al. (2024, PLOS One 19(7): e0306764) *simulate* Itaewon: congestion onset above 7 m⁻², mean 7.57 m⁻² in the alley at the crush, peak 9.95 m⁻² (model output, not measured). They use pressure, not density, as the harm criterion, so ρ_c is a proxy | no |
| c | fraction of exit flow lost when fully blocked | – | 0.6–0.9 | **M** | no direct measurement; Helbing et al. 2007 report the flow falling by a factor of 3 or more above 6 persons m⁻² (Mina, 2006), which implies c ≥ 0.67. The trap needs c > 4n/(n+1)² = 0.49 (derived), so the whole range shows it | no |
| n | steepness of blockage onset S(ρ) | – | 6 | **M** | sharp onset; sets c* = 4n/(n+1)² | – |
| τ_K | blockage response time | s | 5–15 | **M** | time to fall / get up under compression, order of a few steps | no |
| E(ρ) = 1 − (ρ/ρ_max)⁸ | entry blocked near close packing | – | exponent 8 | **M** | entry only stops very near packing; people not entering wait in Q (conserved) | – |
| τ_q | time for queued people to push in when space appears | s | 2–10 | **M** | – | no |
| L_z | approach-zone depth (lumping length) | m | 1.5–3 | **M** | lumping choice; sets T = L_z/v_d; *not* a design lever | – |
| k | exit-choice sensitivity to density difference (k > 0 herding, k < 0 avoidance) | m² person⁻¹ | ensemble −1 … 1; Model 3–4 examples use −2 and 0.5 (risk reported **conditionally** on k) | **M** | sign context-dependent (Kinateder & Warren; Haghani & Sarvi 2017); no fitted value | yes (signage, stewards) |
| b | positional bias toward exit 1 | – | −0.8 … 0.8 | **S** | stairs or platform position | yes (layout) |
| τ | perception lag | s | 8–15 (fast displays: 2) | **M** | walking time to the exit ≈ 10–20 m ÷ 1.3 m s⁻¹ | yes (displays) |
| m | stages in the lag chain | – | 4 | **M** | Erlang-distributed lag; m → ∞ is a pure delay | – |
| w | exit width | m | 1.4–3.6 | **S** | design variable | yes |
| Λ(t) = Λ₀[1 + A sin(2πt/T_h)] | total arrivals (both exits) | persons s⁻¹ | Λ₀ = 5, A = 0.8 (smoothing: 0.3) | **S** | ≈ 600–1500 passengers per headway of 120–300 s | A: yes (smoothing) |
| T_h | pulse period (train headway) | s | 120–300 | **S** | timetable; sampled as uncertain in the ensemble | no |

## Initial-condition, intervention and simulation parameters
| Symbol | Meaning | Units | Value | Kind |
|---|---|---|---|---|
| ρ_i(0) | starting densities | persons m⁻² | (0.20 ± 0.01) ρmax | initial condition |
| Δk | shift of k by signage (assumed) | m² person⁻¹ | −0.5 (and −0.25) | intervention |
| J_lim | entry-flow limit per metre of exit | persons m⁻¹ s⁻¹ | 1.2 (tested 0.8–1.37) | intervention |
| – | gate thresholds (close, reopen); sensor lag | persons m⁻²; s | 4, 3; 0, 5 or 10 | intervention |
| – | run length; analysis window | min | 30; last 10 | simulation |
| – | solver | – | NDSolve adaptive; chaos scripts PrecisionGoal 10, AccuracyGoal 12, MaxStepSize 0.02 T | simulation |
| – | ensemble size; seed | – | 200 draws; SeedRandom[2026] | simulation |

## Characteristic scales (boxed in the report)
- T = L_z / v_d ≈ 5.0 s (L_z = 2 m) — e-folding time for a zone to empty through an open exit
- μ = Λ / (w v_d ρ_max) — total demand as a fraction of ONE exit's maximum flow (w · 3.8 persons m⁻¹ s⁻¹); with two equal exits and an even split each exit carries μ/2 (Models 1–2 use one exit, so there μ is that exit's load)
- θ = ρ_c / ρ_max, ε = τ_K / T, β = τ_q / T, κ = k ρ_max, δ = τ / T, T_h / T (in the code: th, eps, sq, kap, lag, om = 2π T/T_h)

## Numerical checks (reported in the methods)
- Largest Lyapunov exponent: renormalised two-trajectory method (Benettin et al. 1980), validated on Lorenz (σ = 10, β = 8/3, r = 28): 0.913 ± 0.009 vs literature 0.906. Every exponent has a batch-means standard error (10 batches); "chaotic" means λ > 3 SE.
- Chaos scripts: NDSolve with PrecisionGoal 10, AccuracyGoal 12, MaxStepSize 0.02 T, integrated one segment at a time; a segment that stops early is retried with explicit RK5 and counted (0 failures in the final runs).
- Ensemble and intervention runs: NDSolve defaults, each run checked to reach the end time (0 failures in all ensemble and intervention runs).
- Ensemble statistics: 200 draws per cell, common random numbers across designs, Wilson 95% intervals, McNemar tests for paired binary outcomes, paired bootstrap (2000 resamples) for exposure differences.
- Analytic checks: fold condition c* (symbolic, in the notebook), pitchfork κ_c and Hopf threshold (analytic = numeric eigenvalues), Hopf type (supercritical: sweeps from small and large starts coincide), uneven fixed points of Model 3 with falls (analytic branch with Jacobian stability: subcritical pitchfork, stable one-sided crush from 0.08 to 0.98 k_c).
- Step-size and tolerance tests (`numerics_check.wls`): fixed-step RK4 is correct up to Δt = 0.25 T and gives a false steady state at Δt = T; Euler inflates the cycle; tighter tolerances change no ensemble outcome; λ is stable under tighter and looser tolerances.
- Prediction-horizon test: 24 runs per initial error from 4 base points; slope 26 min per decade gives λ = 0.088 min⁻¹ against 0.077 ± 0.004 from the renormalisation method.
