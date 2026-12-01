# Builds tools/nb_spec.wls (a list of notebook items) from the final scripts, so that the
# notebook code is exactly the code that produced the report figures.
# Then run:  wolframscript -file tools/build_notebook.wls   -> crowd_crush_exit_design.nb
import re, os
os.chdir(os.path.dirname(os.path.abspath(__file__)) + '/..')
rd = lambda p: open(p).read()

def chunks(src, marker=r'\(\* ===== '):
    parts = re.split('(?m)^(?=' + marker + ')', src)
    return parts[0], parts[1:]

def strip_say_log(code):
    out = []
    for line in code.splitlines():
        if re.match(r'^(log = OpenWrite|logf6? = |say\[a(rgs)?__\] :=|Close\[log\]|SetDirectory\[DirectoryName|Get\["crowd_v5_core.wl"\]|Print\["(done|fig6)|LaunchKernels\[\]; With)', line.strip()):
            continue
        out.append(line)
    return '\n'.join(out).strip()

items = []
T = lambda kind, s: items.append((kind, s.strip()))

# ---------------- front matter ----------------
T('Title', 'Tipping points at the exit: modelling crowd crushes for station design')
T('Subtitle', 'DESE71019 Modelling & Simulation coursework notebook. Sections 2–6 follow the report sections.')
T('Text', 'This notebook reproduces every number and figure in the report. Run it top to bottom (Evaluation ▸ Evaluate Notebook; about 10 minutes). '
  'It must sit in the same folder as crowd_v5_core.wl, ens_defs.wl, lyap_defs.wl and the saved result files (*.m, results_*.txt); figures are written to figures/. '
  'Three computations are longer (Lyapunov exponents and prediction horizon; the ensemble grids of 32,400 runs; the intervention study). '
  'With runHeavy = False the notebook shows their saved figures and results and runs a small live example of each; set runHeavy = True to recompute them with the scripts in the Appendix (of the order of an hour on 8 cores; chaos_lyapunov.wls is the longest).')
T('Text', 'Design question: how wide must the exits of a busy station concourse be, and which operational measures keep the density at the exits below the crush threshold? '
  'The model is built in four iterations, each adding one mechanism and one new behaviour:\n'
  '   Model 1  one exit, conserved queue                         → unique stable node\n'
  '   Model 2  + falls and blockage                              → saddle-node fold: the crush trap (hysteresis)\n'
  '   Model 3  + second exit, exit choice and a perception lag   → pitchfork and cascade (herding); Hopf cycle (lagged avoidance)\n'
  '   Model 4  + pulsed arrivals                                 → locking, quasi-periodicity and (rarely) chaos\n'
  'Each model reduces to the previous one when its switch is off (c = 0; k = 0 with equal exits; τ → 0; A = 0). Section 6 then uses Model 4 for design under uncertainty.\n'
  'Link to the course theme: escaping animals show the same collective behaviour. Ants escaping through two exits break the symmetry (Altshuler et al. 2005), as in Model 3, '
  'and sheep clog at a gate (Garcimartín et al. 2015); the crush trap is the crowd version of the spruce-budworm outbreak (Ludwig et al. 1978).')
T('Section', '1. Setup and model definitions (report Section 2: model and scaling)')
T('Input', 'SetDirectory[If[$FrontEnd =!= Null, NotebookDirectory[], Directory[]]];\nrunHeavy = False;   (* True: recompute the long results (see Appendix) *)\nsay[a__] := Print[a];')
T('Text', 'Dimensional model (exits i = 1, 2; an approach zone of area L_z w in front of each):\n'
  '   dQ/dt = Λ(t) − F₁ − F₂,   F_i = p_i (Λ(t) + Q/τ_q) E(ρ_i)   (entry into zone i; people who cannot enter wait in Q)\n'
  '   L_z w dρ_i/dt = F_i − w v_d ρ_i (1 − c K_i)   (exit flow v_d ρ per metre, reduced by blockage)\n'
  '   τ_K dK_i/dt = S(ρ_i) − K_i   (falls/blockage switch on above the crush density ρc)\n'
  '   p₁ = σ(k y_m + b),  y_m = ρ₁ − ρ₂ passed through m lag stages of mean total delay τ\n'
  'Scales: u = ρ/ρmax, q = Q/(L_z w ρmax), s = t/T with T = L_z/v_d ≈ 5 s (e-folding time for a zone to empty through an open exit). '
  'Groups: μ = Λ/(w v_d ρmax) (demand / one exit’s maximum flow), θ = ρc/ρmax, ε = τ_K/T, β = τ_q/T, κ = k ρmax, δ = τ/T, T_h/T, and A, b, c, n, m. '
  'Sixteen parameters in three dimensions give thirteen groups by dimensional analysis; the model has twelve, because Λ and w appear only as Λ/w.\n'
  'Non-dimensional:  q′ = μ(s) − f₁ − f₂,  f_i = p_i (μ(s) + q/β) E(u_i),  u_i′ = f_i − u_i (1 − c K_i),  ε K_i′ = S(u_i) − K_i,  p₁ = σ(κ η_m + b),  (δ/m) η_j′ = η_{j−1} − η_j,  η₀ = u₁ − u₂, '
  'with E(u) = 1 − u⁸ and S(u) = uⁿ/(uⁿ + θⁿ), n = 6. In the code μ is "mu", θ "th", ε "eps", β "sq", κ "kap", δ "lag". '
  'Models 1–2 use one exit (rhs1); Models 3–4 use two (rhs2). rhs2 also takes optional entry gates and an optional entry-flow cap, used for the interventions of Section 6.')
core = rd('crowd_v5_core.wl').replace('(* ::Package:: *)\n', '')
core = re.sub(r'^\(\* Crowd crushes at exits.*?\*\)\s*', '', core, flags=re.S)
T('Input', core)
T('Text', 'Ensemble definitions (Section 6): parameter draws, one 30-minute station run and its outcome measures, Wilson intervals, McNemar test, paired bootstrap.')
T('Input', re.sub(r'^\(\* Model 4b ensemble definitions.*?\*\)\s*', '', rd('ens_defs.wl').replace('(* ::Package:: *)\n', ''), flags=re.S))
T('Text', 'Numerics for the chaos analysis (Section 5): a checked segment integrator and the Lyapunov estimator.')
T('Input', re.sub(r'^\(\* Shared numerics.*?\*\)\s*', '', rd('lyap_defs.wl').replace('(* ::Package:: *)\n', ''), flags=re.S))

mf = rd('make_figures.wls')
head_, ch = chunks(mf)
head_ = strip_say_log(head_.replace('(* ::Package:: *)', ''))
head_ = re.sub(r'\(\* Regenerates every figure.*?\*\)\s*', '', head_, flags=re.S)
T('Text', 'Shared plotting settings and units.')
T('Input', head_)
fig = {re.search(r'Fig (\d)', c).group(1): strip_say_log(c) for c in ch if re.search(r'Fig (\d)', c)}

T('Section', '2. Calibration (report Section 2 and Appendix A)')
T('Text', 'Nicolas, Bouzat & Kuperman (2017) measured flow through a 0.72 m doorway at nine densities. A line through the origin gives v_d = 0.402 ± 0.011 m/s. '
  'A saturating fit puts its half-saturation density (22 persons m⁻²) far outside the data, so only the slope is identified. '
  'Residuals show mild curvature (−23% at 2.7, +8% at 9 persons m⁻²); the ensemble covers this with a ±20% factor on v_d. '
  'These were competitive egress trials, so v_d ρmax = 3.8 persons m⁻¹ s⁻¹ is an upper bound on capacity and every real-unit threshold scales with v_d.')
T('Input', fig['0'] + '\nfig0')

T('Section', '3. Models 1–2: one exit and the crush trap (report Figs 2–3, Appendix B)')
T('Text', 'Model 1 (c = 0) has one fixed point ρ* = Λ/(w v_d), a stable node. Model 2 adds blockage. Fixed points satisfy G(u) = μ with G(u) = u(1 − c S(u)); '
  'two of them merge in a fold where G′(u) = 0. The symbolic cell derives the condition: with z = (u/θ)ⁿ, G′ = 1 − c z(z+n+1)/(1+z)², and the fraction is at most (n+1)²/(4n), '
  'so a fold exists if and only if c > c* = 4n/(n+1)² = 0.49, independent of ρc.')
T('Input', r"""(* symbolic check of the fold condition *)
Gs[u_] := u (1 - c u^n/(u^n + th^n));
check = FullSimplify[(D[Gs[u], u] /. u -> th z^(1/n)) - (1 - c z (z + n + 1)/(1 + z)^2), Assumptions -> {z > 0, th > 0, n > 1}];   (* 0 means G' = 1 - c h(z) *)
hz[z_] := z (z + n + 1)/(1 + z)^2;
zStar = z /. First@Solve[D[hz[z], z] == 0 && z > 0, z, Assumptions -> n > 1];
{"G' - (1 - c h(z))" -> check, "z* " -> zStar, "max h" -> FullSimplify[hz[zStar], n > 1], "c* = 1/max h" -> FullSimplify[1/hz[zStar], n > 1], "n = 6" -> (1/hz[zStar] /. n -> 6)}""")
T('Input', fig['1'] + '\nGrid[{{fig1, fig1b}}, Spacings -> 2]')
T('Text', 'Report Fig 2. (a) At nominal parameters a crush forms above 1.72 persons m⁻¹ s⁻¹. The crushed state is not a fixed point (the zone fills to close packing and the queue grows); '
  'it ends only when demand falls below v_d ρmax (1 − c S(ρmax)) = 0.87, a 49% cut. Network Rail plans station passageways for 40–50 persons per metre per minute in normal operation (0.67–0.83, below the band), but allows 65 in disruption and 80 in evacuation (1.08 and 1.33), and the Green Guide allows 82 (1.37) on level egress routes at sports grounds: these lie inside the band. '
  '(b) Phase plane at Λ/w = 1.2: nullclines, the node (eigenvalues −1.05, −0.98, −0.45 per T), the saddle (−1.87, −0.68, +0.21) and the basin of the crush, found by bisection. '
  'Only 9% of the square ends in a crush, and none of it with K = 0: a crush is locked in by falls that build up during a sustained surge.')
T('Text', 'Report Appendix B: the trap exists over the whole assumed range of c and ρc; the demand cut needed to clear a crush is 7–63% (median 28%).')
T('Input', fig['2'] + '\nfig2')
T('Text', 'Report Fig 3: hysteresis in time. A 30 s surge recovers, a 60 s surge locks in. Cutting demand to 0.9 never clears the crush; 0.8 takes 17 min, 0.6 takes 5.5 min.')
T('Input', fig['3'] + '\nGrid[{{fig3a, fig3b}}, Spacings -> 2]')
T('Text', 'Conclusion (Models 1–2): crush risk is a tipping point. A surge of about a minute can lock in a crush, and clearing it needs a much larger demand cut than preventing it. Size exits for surges, not for mean flow.')

T('Section', '4. Model 3: two exits, choice and delay (report Figs 4–5, Appendix D)')
T('Text', 'People pick exit 1 with probability σ(k y_m + b). A perturbation that moves people from one exit to the other leaves the queue unchanged, which gives the herding threshold '
  'k_c = [2G′(u*)/μ − E′(u*)/E(u*)]/ρmax by hand; the numerical Jacobian agrees (0.335 without falls, 0.316 with them). '
  'Without falls the pitchfork is supercritical (a: bifurcation diagram; b: phase plane below and above k_c). '
  'With falls it is subcritical. The uneven fixed points are found analytically (unevenBranch; stability from the Jacobian, unevenEig): the branch leaves k_c backwards and unstable, passes Model 2’s saddle beside free flow, '
  'and turns round at k = 0.024 (under a tenth of k_c) into a stable state with one exit crushed (8–9.4 persons m⁻²) beside one in free flow (below 4), which is linearly stable up to 0.98 k_c and is lost there in a subcritical Hopf bifurcation (its basin shrinks to nothing; beyond it both exits crush). '
  'So below k_c the even split survives only imbalances smaller than the dashed branch: at 0.99 k_c the threshold is (4.0, 2.2) persons m⁻², and a start 10% beyond the threshold crushes one exit at 0.9 k_c and both at 0.95 k_c and above (subTest, oneTest). '
  'Panel (c) shows the cascade at k = 0.5: exit 1 passes ρc at 0.8 min, its throughput collapses, the queue backs up and exit 2 is crushed at 4.0 min.')
T('Input', fig['4'] + '\nGrid[{{fig4, fig4p, fig4b}}, Spacings -> 1.2, Alignment -> Top]')
T('Text', 'For avoidance (k < 0) with an m-stage lag, the growth rate r of the same perturbation obeys (r + a)(1 + r δ/m)^m + Γ = 0, with Γ = |κ| μ/2 and a = 1 − μ E′(u*)/(2E(u*)). '
  'A cycle exists for some lag if and only if Γ/a > sec(π/(m+1))^(m+1); for m = 4 this needs |k| > 0.97, the edge of the assumed range, so the example uses k = −2. '
  'The even split loses stability at τ_H = 2.6 s (eigenvalue pair ±3.73 i per T). Small and large starts reach the same branch and the amplitude grows from zero: a supercritical Hopf bifurcation. '
  'At τ = 10 s the exits fill and empty in anti-phase with a 25 s period. The last plot is the threshold against the number of lag stages (analytic and numerical).')
T('Input', fig['5'] + '\nColumn[{Grid[{{fig5a, fig5p, fig5b}}, Spacings -> 1.2, Alignment -> Top], fig5c}]')
T('Text', 'Conclusion (Model 3): two exits that share a crowd are less safe than two separate exits at the same demand per metre. Herding concentrates the crowd and, with falls, cascades to both exits; out-of-date information makes avoidance overshoot. Both are problems of information, not of width.')

T('Section', '5. Model 4: pulsed arrivals and chaos (report Fig 6)')
T('Text', 'Arrivals pulse with period T_h and meet the model’s own 25 s cycle. Chaos is tested in three ways at w = 2.2 m, k = −2, τ = 10 s, c = 0.85, b = 0.1: '
  'the largest Lyapunov exponent (renormalised two-trajectory method with a batch-means standard error; validated on Lorenz, 0.913 against 0.906), Poincaré sections (one point per pulse), '
  'and the prediction horizon against initial error. All integration is done in checked segments (lyap_defs.wl). The cell below shows the saved results and figure; set runHeavy = True to recompute.')
T('Input', 'If[runHeavy, Get["chaos_lyapunov.wls"]; Get["make_fig6_chaos.wls"]; say[a__] := Print[a]];\nColumn[Select[StringSplit[Import["results_chaos.txt", "Text"], "\\n"], StringStartsQ["LORENZ" | "CASE" | "UNFORCED" | "HEADWAY" | "HORIZON"]]]')
T('Input', 'Import["figures/fig6_chaos_test.png"]')
T('Text', 'Live example: two runs started 10⁻⁶ apart, compared once per pulse. At 30 s pulses the difference grows exponentially (chaos); at 25 s it dies away (locked).')
T('Input', r"""sepRun[per_] := Module[{P = Pof[2.2, per], Tf = per/T0, f, x, y, out = {}},
   f = fOf[P]; x = seg[f, ic0, 0, 100 Tf]; y = x + 10.^-6 UnitVector[9, 2];
   Do[x = seg[f, x, (100 + j - 1) Tf, (100 + j) Tf]; y = seg[f, y, (100 + j - 1) Tf, (100 + j) Tf]; AppendTo[out, {j per/60., Norm[x - y] + 10.^-16}], {j, 240}]; out];
ListLogPlot[{sepRun[30], sepRun[25]}, Joined -> True, Frame -> True, PlotRange -> All, PlotLegends -> {"30 s pulses", "25 s pulses"},
  FrameLabel -> {"time (min)", "difference between the two runs (scaled state)"}, ImageSize -> 420]""")
T('Text', 'Conclusion (Model 4): chaos is real at 30 s pulses (λ = 0.077 ± 0.004 per minute pooled over four starts; the horizon test gives 0.088, each extra digit of initial precision buying 26 minutes), '
  'but it occupies a band narrower than 0.5 s at the edge of the range of periods where the response repeats with every pulse, and it was found only at k = −2, twice the strongest avoidance assumed. At train headways (120–300 s) the response locks to the trains for k = −1 and 0; at k = 0.5 the queue keeps growing and λ cannot be told from zero (under 1.5 standard errors). '
  'Over a peak hour, prediction is limited by uncertain parameters, not by sensitivity to initial conditions, which is why Section 6 varies the parameters.')

T('Section', '6. Design under uncertainty (report Figs 7–9)')
T('Text', 'One 30-minute scenario: two exits, 5 persons/s on average, pulses of amplitude 0.8; outcomes measured over the last 10 minutes. '
  '200 draws of ten parameters (v_d factor, ρmax, ρc, c, τ_K, τ_q, L_z, bias b, lag τ, headway) with a slightly uneven start, shared by every design. Results are reported for each k. '
  'Outcomes: a draw “exceeds” if either zone passes ρc; it has a “persistent crush” if a zone stays above ρc for a whole headway; crush exposure is person-minutes in a zone above ρc. '
  'Report Fig 7: (a, b) no control; (c) with an entry-flow limiter of 1.2 persons per second per metre of exit (failure = exceeds ρc or the queue grows without bound).')
T('Input', 'If[runHeavy, Get["make_figures_ens.wls"]; say[a__] := Print[a]];\nColumn[Select[StringSplit[Import["results_ens.txt", "Text"], "\\n"], StringStartsQ["ENS scenario" | "ENS integration" | "ENS safe" | "ENS limiter"]]]   (* full grid: results_ens.txt *)')
T('Input', 'Import["figures/fig7_risk_heatmap.png"]')
T('Text', 'Without control, 2.5 m per exit is enough to avoid persistent crushes if people do not herd (k ≤ 0), 3.6 m is needed at k = 0.25 and no tested width is enough for k ≥ 0.5. '
  'Interventions at w = 2.5 m on the same draws (report Figs 8–9): smoothed arrivals (A 0.8 → 0.3), signage (assumed Δk = −0.5), fast displays (2 s lag), smoothing with signage, '
  'density-triggered gates (WhenEvent; ideal or with a 5 s sensor lag) and a fixed entry-flow limiter.')
T('Input', 'If[runHeavy, Get["ens_interventions.wls"]; say[a__] := Print[a]];\nColumn[Select[StringSplit[Import["results_int.txt", "Text"], "\\n"], StringStartsQ["INT scenario" | "INT options" | "TRAP" | "DELAY" | "CLOSED" | "LIMITER" | "RANK" | "SMOOTH" | "OVERCORRECT"]]]   (* per-k detail: results_int.txt *)')
T('Input', 'Column[{Import["figures/fig8_interventions.png"], Import["figures/fig9_smoothing.png"]}]')
T('Text', 'Live example: one draw (number 3) at k = 0.25, w = 2.5 m with pulsed arrivals, smoothed arrivals, a gate with a 5 s sensor lag, and the entry-flow limiter.')
T('Input', r"""SeedRandom[2026]; Ds = Table[draw[], {200}]; d3 = Ds[[3]];
oneRun[A_, gate_, cap_] := Module[{T = d3["Lz"]/(d3["f"] vd), rm = d3["rmax"], P, ic, so},
   P = <|"mu" -> 5/(2.5 d3["f"] vd rm), "A" -> A, "om" -> 2 Pi T/d3["per"], "c" -> d3["c"], "th" -> d3["rc"]/rm, "n" -> 6, "eps" -> d3["tauK"]/T, "sq" -> d3["tauq"]/T,
     "kap" -> 0.25 rm, "b" -> d3["b"], "m" -> 4, "lag" -> d3["tauI"]/T, "cap" -> If[cap === None, Infinity, cap/(d3["f"] vd rm)]|>;
   ic = Join[{0.001, 0.2, 0.2} + {0, d3["ic"][[1]], d3["ic"][[2]]}, {0, 0}, ConstantArray[0, 4]];
   so = If[gate === None, sim2[P, ic, 1800/T], sim2gate[P, ic, 1800/T, gate[[1]]/rm, gate[[2]]/rm, gate[[3]]/T]];
   Table[{t/60, rm Max[Subscript[x, 2][t/T] /. so, Subscript[x, 3][t/T] /. so]}, {t, 0, 1800, 2}]];
ListLinePlot[{oneRun[0.8, None, None], oneRun[0.3, None, None], oneRun[0.8, {4, 3, 5}, None], oneRun[0.8, None, 1.2]}, Frame -> True, PlotRange -> {0, 10.2}, ImageSize -> 560,
  PlotStyle -> {Gray, RGBColor[0.76, 0.25, 0.05], RGBColor[0.2, 0.45, 0.75], {Black, Thick}}, GridLines -> {None, {d3["rc"]}},
  PlotLegends -> {"pulsed", "smoothed", "gate, 5 s sensor lag", "entry-flow limiter 1.2"}, FrameLabel -> {"time (min)", "density at the busier exit (persons m\:207b\.b2)"}]""")
T('Text', 'Findings (report Section 6).\n'
  '• No behavioural measure works for every k. Signage removes most exposure when people herd (−262 of 295 person-minutes at k = 0.25) but little when they already avoid; fast displays make herding worse (+41, interval 33 to 51).\n'
  '• The smoothing paradox: at k = 0.25 smoothing raises the draws that never exceed ρc from 23 to 127, but also the draws crushed for the whole window from 23 to 64. '
  'Between trains, unsmoothed demand falls to 0.2 persons m⁻¹ s⁻¹ per exit, far below the 0.87 recovery threshold, so a crush clears every time; smoothed demand dips only to 0.7, where recovery takes longer than the gap between trains.\n'
  '• Gates: with an ideal sensor they prevent every exceedance; with a 5 s sensor lag they fail in 81–200 of 200 draws, because the queue released on reopening fills the zone faster than the sensor responds.\n'
  '• Entry-flow limiter: if entry is capped at J_lim per metre of exit, the density cannot pass the free-flow root of v_d ρ (1 − c S(ρ)) = J_lim as long as J_lim is below the crush-onset flow, '
  'and the queue stays bounded if Λ₀/(2w) < J_lim. The lowest onset flow anywhere in the assumed ranges is 1.26 persons m⁻¹ s⁻¹ (1.44 among the draws). '
  'With J_lim = 1.2 no zone exceeded 3.8 persons m⁻² in 16,200 runs; the only failures are growing queues: every draw when w < 2.1 m, and 4% of draws at k = 1, w = 2.2 m. The cost is a mean queueing delay of 14–22 s per passenger at 2.5 m and 22–28 s at 2.2 m. '
  'Evacuation design flows (1.33–1.37) are above the worst-case onset flow, so the limiter must be set below them (1.2 persons m⁻¹ s⁻¹ is 72 per metre per minute, between Network Rail’s disruption and evacuation criteria). For herding beyond the assumed range (k = 2) the limiter still prevents crushes but a quarter of draws develop a growing queue.')

T('Section', '7. Interactive explorers and animation')
T('Text', 'Explorer 1 (Model 2): set the base demand, the surge size and length, the blockage fraction and the crush density. The left panel shows where the base and surge demands sit on the steady-state curve; the right panel shows whether the surge locks in a crush.')
T('Input', r'''surgeRun[lam_, amp_, dur_, c_, rc_] := Module[{P = Join[base5, <|"c" -> c, "th" -> rc/rhoMax|>], lf, u0},
   lf[t_] := If[20 < t < 20 + dur, lam + amp, lam];
   u0 = Quiet@Check[y /. FindRoot[G[y, c, rc/rhoMax] == lam/scale, {y, 0.001, 0.999}, Method -> "Brent"], lam/scale];
   NDSolve[{qq'[s] == lf[s T0]/scale - (lf[s T0]/scale + Max[qq[s], 0]/P["sq"]) Ef[uu[s]],
      uu'[s] == (lf[s T0]/scale + Max[qq[s], 0]/P["sq"]) Ef[uu[s]] - Max[uu[s], 0] (1 - c kk[s]),
      kk'[s] == (Sf[uu[s], rc/rhoMax] - kk[s])/P["eps"], qq[0] == 0, uu[0] == u0, kk[0] == Sf[u0, rc/rhoMax]},
     {qq, uu, kk}, {s, 0, 600/T0}, MaxSteps -> 10^6][[1]]];
Manipulate[Module[{so = surgeRun[lam, amp, dur, c, rc]},
   GraphicsRow[{
     Show[ParametricPlot[{scale G[y, c, rc/rhoMax], rhoMax y}, {y, 0, 1}, PlotStyle -> Black, Frame -> True, AspectRatio -> 0.8,
       PlotRange -> {{0, 4}, {0, 10}}, FrameLabel -> {"\[CapitalLambda]/w (persons m\:207b\.b9 s\:207b\.b9)", "\[Rho] (persons m\:207b\.b2)"}, PlotLabel -> "steady states"],
      Graphics[{Blue, Dashed, Line[{{lam, 0}, {lam, 10}}], Red, Line[{{lam + amp, 0}, {lam + amp, 10}}]}]],
     Plot[rhoMax uu[t/T0] /. so, {t, 0, 600}, PlotRange -> {0, 10}, Frame -> True, AspectRatio -> 0.8, GridLines -> {{20, 20 + dur}, {rc}},
      FrameLabel -> {"time (s)", "\[Rho] (persons m\:207b\.b2)"}, PlotLabel -> "surge response", PlotStyle -> Thick]}, ImageSize -> 640]],
  {{lam, 1.2, "base demand \[CapitalLambda]/w"}, 0.5, 2.5, Appearance -> "Labeled"},
  {{amp, 1.0, "surge size"}, 0, 2, Appearance -> "Labeled"},
  {{dur, 45, "surge length (s)"}, 0, 120, Appearance -> "Labeled"},
  {{c, 0.85, "blockage fraction c"}, 0, 0.95, Appearance -> "Labeled"},
  {{rc, 6.5, "crush density \[Rho]c"}, 5.5, 8.5, Appearance -> "Labeled"},
  ContinuousAction -> False, SaveDefinitions -> True]''')
T('Text', 'Explorer 2 (Model 3): herding strength k (k < 0 is avoidance), perception lag, blockage and demand per exit. With k above k_c one exit takes the crowd; with a lag and strong avoidance the exits oscillate.')
T('Input', r'''Manipulate[Module[{P, so, m = If[lagS > 0.2, 4, 0]},
   P = Join[base5, <|"mu" -> 2 lam/scale, "c" -> c, "kap" -> k rhoMax, "m" -> m, "lag" -> Max[lagS, 0.2]/T0|>];
   so = sim2[P, Join[{0.001, lam/scale + 0.01, lam/scale - 0.01, 0, 0}, ConstantArray[0, m]], 300/T0];
   Plot[{rhoMax Subscript[x, 2][t/T0] /. so, rhoMax Subscript[x, 3][t/T0] /. so}, {t, 0, 300}, PlotRange -> {0, 10}, Frame -> True,
    PlotStyle -> {{Thick, RGBColor[0.12, 0.37, 0.66]}, {Thick, RGBColor[0.88, 0.54, 0]}}, PlotLegends -> {"exit 1", "exit 2"}, GridLines -> {None, {6.5}},
    FrameLabel -> {"time (s)", "\[Rho] (persons m\:207b\.b2)"}, ImageSize -> 520]],
  {{k, 0.5, "herding strength k (m\.b2 per person)"}, -3, 1, Appearance -> "Labeled"},
  {{lagS, 0, "perception lag (s)"}, 0, 20, Appearance -> "Labeled"},
  {{c, 0.85, "blockage fraction c"}, 0, 0.95, Appearance -> "Labeled"},
  {{lam, 1.2, "demand per exit \[CapitalLambda]/w"}, 0.5, 2, Appearance -> "Labeled"},
  ContinuousAction -> False, SaveDefinitions -> True]''')
T('Text', 'Explorer 3 (Model 4 with an entry-flow limiter): exit width, herding strength, pulse amplitude and the limiter setting (2.5 or more switches it off in practice). The plot shows both exit densities and the queue (in full zones).')
T('Input', r"""Manipulate[Module[{P, so},
   P = Join[base5, <|"mu" -> 5/(w scale), "A" -> amp, "om" -> 2 Pi T0/180, "kap" -> k rhoMax, "b" -> 0.2, "m" -> 4, "lag" -> 10/T0, "cap" -> jl/scale|>];
   so = sim2[P, {0.001, 0.21, 0.2, 0, 0, 0, 0, 0, 0}, 1200/T0];
   Plot[{rhoMax Subscript[x, 2][t 60/T0] /. so, rhoMax Subscript[x, 3][t 60/T0] /. so, Max[0, Subscript[x, 1][t 60/T0] /. so]}, {t, 0, 20}, PlotRange -> {0, 10.2}, Frame -> True,
    PlotStyle -> {{Thick, RGBColor[0.12, 0.37, 0.66]}, {Thick, RGBColor[0.88, 0.54, 0]}, {Gray, Dashed}}, PlotLegends -> {"exit 1", "exit 2", "queue (full zones)"}, GridLines -> {None, {6.5}},
    FrameLabel -> {"time (min)", "\[Rho] (persons m\:207b\.b2)"}, ImageSize -> 540]],
  {{w, 2.5, "exit width w (m)"}, 1.6, 3.6, Appearance -> "Labeled"},
  {{k, 0.5, "herding strength k (m\.b2 per person)"}, -1, 2, Appearance -> "Labeled"},
  {{amp, 0.8, "pulse amplitude A"}, 0, 0.9, Appearance -> "Labeled"},
  {{jl, 1.2, "entry-flow limit (persons m\:207b\.b9 s\:207b\.b9)"}, 0.8, 3, Appearance -> "Labeled"},
  ContinuousAction -> False, SaveDefinitions -> True]""")
T('Text', 'Animation: the herding cascade of report Fig 4c in plan view (zones coloured by density, upstream queue in units of one full zone). The anti-phase cycle is in figures/anim_cycle.gif. Both GIFs are made by make_animation.wls.')
an = rd('make_animation.wls')
an = an[an.index('densCol[r_]'):an.index('framesC =')]
T('Input', 'If[runHeavy, Get["make_animation.wls"]];   (* writes the GIFs *)\n' + an.strip() + '\nAnimate[frame[solC, t, 360, 6.5, "Herding (k = 0.5) with falls (c = 0.85): cascade"], {t, 0, 360, 3}, AnimationRunning -> False, SaveDefinitions -> True]')

T('Section', '8. Numerical checks (report Appendix C)')
T('Text', 'Step size and tolerances are simulation parameters, not properties of the system. numerics_check.wls tests them: fixed-step RK4 and Euler against the adaptive solver on the Model 3 cycle, '
  'the ensemble under much tighter tolerances, and the Lyapunov exponent under tighter and looser tolerances.')
T('Input', 'If[runHeavy, Get["numerics_check.wls"]; say[a__] := Print[a]];\nColumn[StringSplit[Import["results_numerics.txt", "Text"], "\\n"]]')

T('Section', '9. Conclusions and limitations')
T('Text', '(1) Size for surges. Falls create a crush trap between 0.87 and 1.72 persons m⁻¹ s⁻¹; a one-minute surge can lock in a crush that needs a 49% demand cut to clear, and at nominal parameters evacuation design flows lie inside the trap.\n'
  '(2) Width alone is not enough. 2.5 m per exit prevents persistent crushes only if people do not herd; no tested width does if they herd strongly, because the crush cascades from one exit to the other; even weak herding lets a one-sided crush coexist with the even split.\n'
  '(3) Be careful with information and smoothing. Faster displays amplify herding, delayed information can make strong avoidance oscillate, and smoothing arrivals can turn intermittent crushes into continuous ones. Chaos was found only far from operating conditions.\n'
  '(4) Limit the inflow. An entry-flow limiter set at 1.2 persons s⁻¹ per metre of exit, between the mean demand and the lowest crush-onset flow, prevents crushes in the model at 2.5 m per exit for every behaviour in the assumed range (2.2 m for k ≤ 0.75), for 14–28 s of queueing per passenger.\n\n'
  'Limitations: lumped zones (no density waves inside a zone); c, τ_K and k have no direct measurements and were varied, n and m were fixed, and the signage effect is assumed; ρc is a density proxy for a force criterion; '
  'the limiter moves the wait upstream and the model does not describe crowding inside the queue; v_d comes from competitive egress through one doorway; entry from the queue has no capacity of its own (a queue of 100 pushes in at 4 persons m⁻¹ s⁻¹ at 2.5 m), which makes the gate result pessimistic; times in seconds depend on the lumping length L_z. '
  'The most valuable measurement would be the sign and size of k, from CCTV counts of exit choice against the density difference between exits.')

T('Section', 'Appendix: scripts for the long computations (run when runHeavy = True)')
for f in ['chaos_lyapunov.wls', 'make_fig6_chaos.wls', 'make_figures_ens.wls', 'fig7_plot.wl', 'ens_interventions.wls', 'numerics_check.wls']:
    T('Subsection', f)
    T('Program', rd(f))

# a still picture of Explorer 3 for the report (Appendix E): the same Manipulate code, rasterised by make_explorer_still.wls
ex3 = [v for k, v in items if k == 'Input' and v.startswith('Manipulate[Module[{P, so},') and '"cap" -> jl/scale' in v][0]
with open('make_explorer_still.wls', 'w') as fh:
    fh.write('(* ::Package:: *)\n(* Still picture of Explorer 3 of the notebook (report Appendix E). Written by tools/build_notebook.py; the Manipulate code is the notebook\'s. *)\n'
             'SetDirectory[DirectoryName[$InputFileName]];\nGet["crowd_v5_core.wl"];\nscale = vd rhoMax;\n'
             'ex3 = ' + ex3 + ';\n'
             'Export["figures/explorer_still.png", UsingFrontEnd[Rasterize[ex3, ImageResolution -> 150]]];\nPrint["explorer still done"];\n')

def wl(s):
    s = s.replace('\\', '\\\\').replace('"', '\\"')
    return '"' + ''.join(c if ord(c) < 128 else '\\:%04x' % ord(c) for c in s) + '"'
with open('tools/nb_spec.wls', 'w') as fh:
    fh.write('nbItems = {\n' + ',\n'.join('{' + wl(k) + ', ' + wl(v) + '}' for k, v in items) + '\n};\n')
print(len(items), 'items')
