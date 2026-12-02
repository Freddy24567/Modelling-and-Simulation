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
        if re.match(r'^(log = OpenWrite|logf6? = |say\[a(rgs)?__\] :=|Close\[log\]|SetDirectory\[DirectoryName|Get\["crowd_core.wl"\]|Print\["(done|fig6)|LaunchKernels\[\]; With)', line.strip()):
            continue
        out.append(line)
    return '\n'.join(out).strip()

items = []

def chunk(key):
    # the part of make_figures.wls whose '(* ===== ... ===== *)' heading contains key
    hits = [c for c in ch if key in c.split('\n')[0]]
    assert len(hits) == 1, key
    return strip_say_log(hits[0])

def cells(key, show):
    # one notebook cell per '(* --- ... *)' block of that part; the last cell also displays the figure
    parts = [p.strip() for p in re.split(r'(?m)^(?=\(\* --- )', chunk(key)) if p.strip()]
    for p in parts[:-1]:
        T('Input', p)
    T('Input', parts[-1] + '\n' + show)

T = lambda kind, s: items.append((kind, s.strip()))

# ---------------- front matter ----------------
T('Title', 'Tipping points at the exit: modelling crowd crushes for station design')
T('Subtitle', 'Lok Hang Liang and Ziai Tu. DESE71019 Modelling and Simulation, Imperial College London, December 2026.')
T('Text', 'Companion to the report (report.pdf in https://github.com/Freddy24567/Modelling-and-Simulation). Section numbers and figure numbers are those of the report.')
T('Text', 'How to read this notebook. Every output is saved, so the notebook can be read without running anything. '
  'The three interactive explorers and the animation are in the section "Explorers and animation"; they carry their own definitions and work on their own (click Enable Dynamics if asked). '
  'To re-run everything, keep the notebook in the same folder as crowd_core.wl, ens_defs.wl, lyap_defs.wl, the drawing files (fig7_plot.wl, fig8_plot.wl) and the saved results (*.m, results_*.txt), '
  'and choose Evaluation ▸ Evaluate Notebook (about 15 minutes). Three computations are longer: the Lyapunov exponents and prediction horizon, the ensemble grids (36,000 runs) and the intervention study. '
  'With runHeavy = False the notebook loads their saved results, redraws the figures from them and runs a small live example of each; '
  'set runHeavy = True to recompute them with the scripts listed in the Appendix (of the order of an hour on 8 cores; chaos_lyapunov.wls is the longest).')
T('Section', '1. Design question and the four models (report Section 1)')
T('Text', 'How wide must the exits of a busy station concourse be, and which operational measures keep the density at the exits below the crush threshold? '
  'The setting is two exits that share the passengers of trains arriving every 2–5 minutes, about 5 persons per second on average. '
  'The model is built in four iterations; each reduces to the previous one when its switch is off.')
T('Input', r'''Grid[{{"Model", "Adds", "Switch", "New behaviour (driving parameter)"},
   {1, "one exit, conserved upstream queue", "\[Dash]", "unique stable node"},
   {2, "falls and blockage", "c = 0", "crush trap: saddle-node fold, hysteresis (\[CapitalLambda]/w)"},
   {3, "second exit with exit choice; perception lag", "k = 0; \[Tau] \[RightArrow] 0", "pitchfork and cascade (k); Hopf cycle (\[Tau])"},
   {4, "pulsed arrivals", "A = 0", "locking, quasi-periodicity, chaos (pulse period)"}},
  Frame -> All, FrameStyle -> GrayLevel[0.7], Alignment -> Left, Spacings -> {1.2, 0.8}, Background -> {None, {GrayLevel[0.93], None}}]''')
T('Text', 'Systems diagram (report Fig 1). Orange: what Model 2 adds; blue: Model 3; green: Model 4. Drawn by make_diagrams.py.')
T('Input', 'Show[Import["figures/fig01_systems_diagram.png"], ImageSize -> 720]')
T('Text', 'Link to the course theme: escaping animals show the same collective behaviour. Ants escaping through two exits break the symmetry (Altshuler et al. 2005), as in Model 3, '
  'and sheep clog at a gate (Garcimartín et al. 2015); the crush trap is the crowd version of the spruce-budworm outbreak (Ludwig et al. 1978).')
T('Section', '2. Model, parameters and scaling (report Section 2)')
T('Input', 'SetDirectory[If[$FrontEnd =!= Null, NotebookDirectory[], Directory[]]];\nrunHeavy = False;   (* True: recompute the long results (see Appendix) *)\nsay[a__] := Print[a];\n(* shows selected lines of a results file *)\nshowLog[file_, tags_] := Column[Pane[Style[#, 11, FontFamily -> "Helvetica"], 760] & /@ Select[StringSplit[Import[file, "Text"], "\\n"], StringStartsQ[tags]], Dividers -> All, FrameStyle -> GrayLevel[0.8], Spacings -> 1.2];')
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
core = rd('crowd_core.wl').replace('(* ::Package:: *)\n', '')
core = re.sub(r'^\(\* Crowd crushes at station exits.*?\*\)\s*', '', core, flags=re.S)
T('Input', core)
T('Text', 'Ensemble definitions (Section 6): parameter draws, one 30-minute station run and its outcome measures, Wilson intervals, McNemar test, paired bootstrap.')
T('Input', re.sub(r'^\(\* Ensemble definitions for the design study.*?\*\)\s*', '', rd('ens_defs.wl').replace('(* ::Package:: *)\n', ''), flags=re.S))
T('Text', 'Numerics for the chaos analysis (Section 5): a checked segment integrator and the Lyapunov estimator.')
T('Input', re.sub(r'^\(\* Shared numerics.*?\*\)\s*', '', rd('lyap_defs.wl').replace('(* ::Package:: *)\n', ''), flags=re.S))

mf = rd('make_figures.wls')
head_, ch = chunks(mf)
head_ = strip_say_log(head_.replace('(* ::Package:: *)', ''))
head_ = re.sub(r'\(\* Regenerates the figures.*?\*\)\s*', '', head_, flags=re.S)
T('Text', 'Shared plotting settings and units.')
T('Input', head_)
T('Subsection', 'Calibration of the exit-flow law (report Fig A1)')
T('Text', 'Nicolas, Bouzat & Kuperman (2017) measured flow through a 0.72 m doorway at nine densities. A line through the origin gives v_d = 0.402 ± 0.011 m/s. '
  'A saturating fit puts its half-saturation density (22 persons m⁻²) far outside the data, so only the slope is identified. '
  'Residuals show mild curvature (−23% at 2.7, +8% at 9 persons m⁻²); the ensemble covers this with a ±20% factor on v_d. '
  'These were competitive egress trials, so v_d ρmax = 3.8 persons m⁻¹ s⁻¹ is an upper bound on capacity and every real-unit threshold scales with v_d.')
cells('Calibration', 'fig0')

T('Section', '3. Models 1–2: one exit and the crush trap (report Section 3, Figs 2–3)')
T('Text', 'Model 1 (c = 0) has one fixed point, u* = μ, that is ρ* = Λ/(w v_d). The cell below shows symbolically that it is stable for every demand below capacity: the trace of the Jacobian is negative and its determinant is E(u*)/β > 0.')
T('Input', r'''(* Model 1: fixed point, Jacobian, trace and determinant for any demand mu; eigenvalues at 1.2 persons per metre per second *)
m1rhs = {mu - (mu + q/bq) (1 - u^8), (mu + q/bq) (1 - u^8) - u};
fp1s = {u -> mu, q -> bq mu (1/(1 - mu^8) - 1)};
J1 = D[m1rhs, {{q, u}}] /. fp1s;
{"right-hand side at the fixed point" -> Simplify[m1rhs /. fp1s], "trace" -> Simplify[Tr[J1]], "determinant" -> Simplify[Det[J1]],
 "eigenvalues at 1.2 (per T)" -> Eigenvalues[N[J1 /. {mu -> 1.2/(vd rhoMax), bq -> nominal["sq"]}]]}''')
T('Text', 'Model 2 adds blockage. Fixed points satisfy G(u) = μ with G(u) = u(1 − c S(u)); '
  'two of them merge in a fold where G′(u) = 0. The symbolic cell derives the condition: with z = (u/θ)ⁿ, G′ = 1 − c z(z+n+1)/(1+z)², and the fraction is at most (n+1)²/(4n), '
  'so a fold exists if and only if c > c* = 4n/(n+1)² = 0.49, independent of ρc.')
T('Input', r"""(* symbolic check of the fold condition *)
Gs[u_] := u (1 - c u^n/(u^n + th^n));
check = FullSimplify[(D[Gs[u], u] /. u -> th z^(1/n)) - (1 - c z (z + n + 1)/(1 + z)^2), Assumptions -> {z > 0, th > 0, n > 1}];   (* 0 means G' = 1 - c h(z) *)
hz[z_] := z (z + n + 1)/(1 + z)^2;
zStar = z /. First@Solve[D[hz[z], z] == 0 && z > 0, z, Assumptions -> n > 1];
{"G' - (1 - c h(z))" -> check, "z* " -> zStar, "max h" -> FullSimplify[hz[zStar], n > 1], "c* = 1/max h" -> FullSimplify[1/hz[zStar], n > 1], "n = 6" -> (1/hz[zStar] /. n -> 6)}""")
cells('Models 1-2', 'Column[{Grid[{{fig1, fig1r}}, Spacings -> 2, Alignment -> Bottom], fig1p}, Alignment -> Center, Spacings -> 1.5]')
T('Text', 'Report Fig 2. (a) At nominal parameters a crush forms above 1.72 persons m⁻¹ s⁻¹ (μ = 0.45). The crushed state is not a fixed point (the zone fills to close packing and the queue grows); '
  'it ends only when demand falls below v_d ρmax (1 − c S(ρmax)) = 0.87 (μ = 0.23), a 49% cut. '
  '(b) Against the blockage fraction c the onset and recovery flows meet in a cusp at c*. For c < 0.71 the recovery flow is a second fold and the crushed state is a steady state with a bounded queue; for larger c it is the flow at close packing. '
  '(c–e) Phase portraits below, inside and above the trap for the planar system with the queue in balance (StreamPlot, nullclines, node, saddle, basin of the crush). '
  'At 1.2 the node has eigenvalues (−1.05, −0.98, −0.45) per T and the saddle (−1.87, −0.68, +0.21): a state near the saddle leaves it with an e-folding time of 23 s. '
  'Only 12% of the plane ends in a crush, and none of it with K = 0: a crush is locked in by falls that build up during a sustained surge. (For the full model started with an empty queue the share is 9%.)')
T('Text', 'Extra figure (not in the report): the demand cut needed to clear a crush over c and ρc. Inside the assumed range it is 7–63% (median 28%).')
cells('map of the trap', 'fig2')
T('Text', 'Report Fig 3: hysteresis in time. A 30 s surge recovers, a 60 s surge locks in. Cutting arrivals to 0.9 never clears the crush; 0.8 takes 17 min, 0.6 takes 5.5 min. '
  'Holding entry completely for 15 s and then admitting at most 1.5 (below the onset flow) clears the zone in 7 s and the backlog in 6 min, although arrivals stay at 1.2; reopening without a cap crushes the exit again.')
cells('surge and recovery', 'Grid[{{fig3a, fig3b}}, Spacings -> 2, Alignment -> Top]')
T('Text', 'Check that each model reduces to the previous one: Model 2 with c = 0 gives Model 1, and Model 3 with k = 0 and b = 0 gives two copies of Model 2.')
T('Input', r'''redCheck = Module[{mu1 = 1.2/scale, s1, s2, s3},
   s1 = sim1[Join[nominal, <|"mu" -> mu1, "c" -> 0|>], {0, 0.2, 0}, 400];
   s2 = sim1[Join[nominal, <|"mu" -> mu1|>], {0, 0.2, 0}, 400];
   s3 = sim2[Join[nominal, <|"mu" -> 2 mu1|>], {0, 0.2, 0.2, 0, 0}, 400];
   Grid[{{"case", "final density (persons m\:207b\.b2)"},
     {"Model 2 with c = 0", rhoMax u[400] /. s1}, {"Model 1 formula \[CapitalLambda]/(w v_d)", 1.2/vd},
     {"Model 2 (c = 0.85)", rhoMax u[400] /. s2}, {"Model 3 with k = 0, b = 0: exit 1, exit 2", rhoMax {Subscript[x, 2][400], Subscript[x, 3][400]} /. s3}},
    Frame -> All, FrameStyle -> GrayLevel[0.7], Alignment -> Left]]''')
T('Text', 'Conclusion (Models 1–2). Falls turn a smooth capacity limit into a tipping point. A surge of about a minute can lock in a crush, and clearing it needs a much larger demand cut than preventing it, or a short complete hold of entry. '
  'The onset flow, 1.72 (1.26–2.75 over the assumed ranges), was not fitted and sits at measured bottleneck capacity (1.61–1.97, Seyfried et al. 2009); '
  'the model locks in at least ten times faster than the 2006 Mina disaster developed (Helbing et al. 2007), so its times are orders of magnitude only (report Table 4).')
T('Section', '4. Model 3: two exits, choice and delay (report Section 4, Figs 4–5, A2)')
T('Text', 'People pick exit 1 with probability σ(k y_m + b). A perturbation that moves people from one exit to the other leaves the queue unchanged, which gives the herding threshold '
  'k_c = [2G′(u*)/μ − E′(u*)/E(u*)]/ρmax by hand; the numerical Jacobian agrees (0.335 without falls, 0.316 with them). '
  'Without falls the pitchfork is supercritical (panel a). '
  'With falls it is subcritical (panel b). The uneven fixed points are found analytically (unevenBranch; stability from the Jacobian, unevenEig): the branch leaves k_c backwards and unstable '
  'and turns round at k = 0.024 (under a tenth of k_c) into a stable state with one exit crushed (8–9.4 persons m⁻²) beside one in free flow (below 4), which is lost in a Hopf bifurcation at 0.98 k_c. '
  'Panel (c) is an ensemble over starting states: 200 random pairs of starting densities. At k = 0.25, 68 return to the even split, 127 end with one exit crushed and 5 with both; '
  'at k = 0.1 (a third of k_c) 96 still end with one exit crushed; at k = 0 none do; at 0.95 k_c 149 end with both exits crushed. So k < k_c does not make the even split safe. '
  'Panel (d) shows the cascade at k = 0.5: exit 1 passes ρc at 0.8 min, its throughput collapses, the queue backs up and exit 2 is crushed at 4.0 min.')
cells('Model 3 with herding', 'Grid[{{fig4, fig4s}, {fig4e, fig4b}}, Spacings -> {1.5, 1.5}, Alignment -> Top]')
T('Text', 'Extra figure (not in the report): the phase plane of the two densities without falls, below and above k_c. The even split (open point) attracts every start at k = 0.2 and is a saddle between two uneven states at k = 0.6.')
T('Input', 'fig4p')
T('Text', 'For avoidance (k < 0) with an m-stage lag, the growth rate r of the same perturbation obeys (r + a)(1 + r δ/m)^m + Γ = 0, with Γ = |κ| μ/2 and a = 1 − μ E′(u*)/(2E(u*)). '
  'A cycle exists for some lag if and only if Γ/a > sec(π/(m+1))^(m+1); for m = 4 this needs |k| > 0.97. '
  'Panel (a) maps both instabilities of the even split in the plane of k and lag: the assumed range reaches past the pitchfork line but only touches the Hopf curve (k = −0.98 at a 15 s lag), so the example uses k = −2. '
  'The even split loses stability at τ_H = 2.6 s (eigenvalue pair ±3.73 i per T). Small and large starts reach the same branch and the amplitude grows from zero: a supercritical Hopf bifurcation (b, c). '
  'At τ = 10 s the exits fill and empty in anti-phase with a 25 s period (d). The last plot is the threshold against the number of lag stages (report Fig A2).')
cells('perception lag', 'Column[{Grid[{{fig5r, fig5a}, {fig5p, fig5b}}, Spacings -> {1.5, 1.5}, Alignment -> Top], fig5c}]')
T('Text', 'Conclusion (Model 3). When people herd, two exits that share a crowd are less safe than two separate exits: herding concentrates the crowd, a one-sided crush is possible far below the threshold, and above it the crush cascades to both exits. Out-of-date information makes strong avoidance overshoot. Both instabilities come from information.')
T('Section', '5. Model 4: pulsed arrivals and chaos (report Section 5, Fig 6)')
T('Text', 'Arrivals pulse with period T_h and meet the model’s own 25 s cycle. Chaos is tested in five ways at w = 2.2 m, k = −2, τ = 10 s, c = 0.85, b = 0.1: '
  'an orbit diagram (the state at each pulse against the pulse period), the largest Lyapunov exponent (renormalised two-trajectory method with a batch-means standard error; validated on Lorenz, 0.913 against 0.906), '
  'Poincaré sections (one point per pulse), an ensemble of 100 starts within 10⁻⁶ of each other, and the prediction horizon against initial error. '
  'All integration is done in checked segments (lyap_defs.wl). The cells below show the saved results and figures; set runHeavy = True to recompute.')
T('Input', 'If[runHeavy, Get["chaos_lyapunov.wls"]; Get["make_fig6_chaos.wls"]; say[a__] := Print[a]];\nshowLog["results_chaos.txt", "LORENZ" | "CASE" | "UNFORCED" | "HEADWAY" | "SPREAD" | "HORIZON"]')
T('Input', 'Import["figures/fig06_chaos.png"]')
T('Text', 'Extra figure (not in the report): the coarse scan of the Lyapunov exponent from 15 to 300 s. Outside the band near 30 s the response is locked or quasi-periodic, including at train headways.')
T('Input', 'Import["figures/extra_lyapunov_scan.png"]')
T('Text', 'Live example: two runs started 10⁻⁶ apart, compared once per pulse. At 30 s pulses the difference grows exponentially (chaos); at 25 s it dies away (locked).')
T('Input', r"""sepRun[per_] := Module[{P = Pof[2.2, per], Tf = per/T0, f, x, y, out = {}},
   f = fOf[P]; x = seg[f, ic0, 0, 100 Tf]; y = x + 10.^-6 UnitVector[9, 2];
   Do[x = seg[f, x, (100 + j - 1) Tf, (100 + j) Tf]; y = seg[f, y, (100 + j - 1) Tf, (100 + j) Tf]; AppendTo[out, {j per/60., Norm[x - y] + 10.^-16}], {j, 240}]; out];
ListLogPlot[{sepRun[30], sepRun[25]}, Joined -> True, Frame -> True, PlotRange -> All, PlotLegends -> {"30 s pulses", "25 s pulses"},
  FrameLabel -> {"time (min)", "difference between the two runs (scaled state)"}, ImageSize -> 420]""")
T('Text', 'Conclusion (Model 4). Chaos is real at 30 s pulses (λ = 0.077 ± 0.004 per minute pooled over four starts; the horizon test gives 0.088, each extra digit of initial precision buying 26 minutes), '
  'but it occupies a band narrower than 0.5 s where locking to every pulse ends (the response repeats every pulse up to 29.86 s), and it was found only at k = −2, twice the strongest avoidance assumed. '
  'At train headways (120–300 s) the response locks to the trains for k = −1 and 0; at k = 0.5 the queue keeps growing and λ cannot be told from zero. '
  'Over a peak hour the outcome depends on which state the crowd starts in (Section 4) and on uncertain parameters, hardly on small errors in the start; Section 6 varies the parameters.')
T('Section', '6. Design under uncertainty (report Section 6, Figs 7–9)')
T('Text', 'One 30-minute scenario: two exits, 5 persons/s on average, pulses of amplitude 0.8; outcomes measured over the last 10 minutes. '
  '200 draws of ten parameters (v_d factor, ρmax, ρc, c, τ_K, τ_q, L_z, bias b, lag τ, headway) with a slightly uneven start, shared by every design. Results are reported for each k. '
  'Outcomes: a draw is an exceedance if either zone passes ρc; it has a persistent crush if a zone stays above ρc for a whole headway; crush exposure is person-minutes in a zone above ρc. '
  'Report Fig 7: (a, b) no control; (c) with an entry-flow limiter of 1.2 persons per second per metre of exit (failure = exceeds ρc or the queue grows without bound); (d) rank correlation of exposure with each sampled parameter. '
  'The figure is redrawn here from the saved grid (ens_results.m) with the drawing code of fig7_plot.wl.')
T('Input', 'If[runHeavy, Get["make_figures_ens.wls"]; say[a__] := Print[a]];\nshowLog["results_ens.txt", "ENS scenario" | "ENS integration" | "ENS safe" | "ENS limiter" | "BENCH" | "RANK"]   (* full grid: results_ens.txt *)')
T('Input', 'er = Import["ens_results.m"];\n{ks, ws, pAny, pPers, pFailL, fA, fP, fL, rank} = er /@ {"ks", "ws", "pAny", "pPers", "pFailL", "fA", "fP", "fL", "rank"};\nGet["fig7_plot.wl"];\nfig7')
T('Text', 'Without control, 2.5 m per exit is enough to avoid persistent crushes if people do not herd (k ≤ 0), 3.6 m is needed at k = 0.25 and no tested width is enough for k ≥ 0.5. '
  'A station sized to Network Rail’s normal-operation flows (50–40 persons per metre per minute, 3.0–3.75 m per exit here) has no persistent crush if people do not herd, but at 3.0 m it has them in 6% of draws at k = 0.25 and in half or more for k ≥ 0.5. '
  'Interventions at w = 2.5 m on the same draws (report Figs 8–9): smoothed arrivals (A 0.8 → 0.3), signage (assumed Δk = −0.5), fast displays (2 s lag), smoothing with signage, '
  'density-triggered gates (WhenEvent; ideal or with a 5 s sensor lag), a fixed even split between the exits, a fixed entry-flow limiter, and the limiter with smoothing. '
  'The scorecard is redrawn from the saved results (int_results.m) with fig8_plot.wl.')
T('Input', 'If[runHeavy, Get["ens_interventions.wls"]; say[a__] := Print[a]];\nshowLog["results_int.txt", "INT scenario" | "INT options" | "DELAY" | "QUEUE" | "OPTION" | "TRAP" | "CLOSED" | "LIMITER" | "SMOOTH" | "OVERCORRECT"]   (* per-k detail: results_int.txt *)')
T('Input', 'ir = Import["int_results.m"];\n{ks, short, means, delayS, diffs, overN} = ir /@ {"ks", "short", "means", "delayS", "diffs", "overN"}; nOpt = Length[short];\nGet["fig8_plot.wl"];\nColumn[{fig8, Import["figures/fig09_smoothing.png"]}, Spacings -> 2]')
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
  '• No behavioural measure works for every k. Signage removes most exposure when people herd (−262 of 295 person-minutes at k = 0.25) but little when they already avoid; fast displays make herding worse (+41, interval 33 to 50).\n'
  '• Smoothing alone can backfire: at k = 0.25 it raises the draws that never exceed ρc from 23 to 127, but also the draws crushed throughout from 23 to 64. '
  'Between trains, unsmoothed demand falls to 0.2 persons m⁻¹ s⁻¹ per exit, far below the 0.87 recovery threshold, so a crush clears every time; smoothed demand dips only to 0.7, where recovery takes longer than the gap between trains.\n'
  '• Gates: with an ideal sensor they prevent every exceedance for 7–20 s of delay; with a 5 s sensor lag a zone still overshoots in 81–200 of 200 draws, because the queue released on reopening fills the zone faster than the sensor responds.\n'
  '• A fixed even split removes the herding risk: no persistent crush in any draw and no queueing. It does nothing about the pulse peaks: 19 of 200 draws still exceed ρc briefly.\n'
  '• Entry-flow limiter: if entry is capped at J_lim per metre of exit, the density cannot pass the free-flow root of v_d ρ (1 − c S(ρ)) = J_lim as long as J_lim is below the crush-onset flow, '
  'and the queue stays bounded if Λ₀/(2w) < J_lim. The lowest onset flow anywhere in the assumed ranges is 1.26 persons m⁻¹ s⁻¹ (1.44 among the draws). '
  'With J_lim = 1.2 no zone exceeded 3.8 persons m⁻²; the only failures are growing queues (every draw when w < 2.1 m, and 4% of draws at k = 1, w = 2.2 m). '
  'At 2.5 m the cost is a mean delay of 13–22 s per passenger and a peak queue of about 180 people (270 at the 95th percentile), 80–120 m² of holding area at 0.45 m² per person. '
  'With smoothed arrivals as well: zero exposure, 1–12 s and about 25 people (125 at the 95th percentile).\n'
  '• Evacuation design flows (1.33–1.37) are above the worst-case onset flow, so the limiter must be set below them. At 25 persons per minute per ticket gate that is seven gates per 2.5 m exit (six pass only the mean demand).')
T('Section', 'Explorers and animation (report Appendix C)')
T('Text', 'Explorer 1 (Model 2): set the base demand, the surge size and length, the blockage fraction and the crush density. The left panel shows where the base and surge demands sit on the steady-state curve; the right panel shows whether the surge locks in a crush (grid lines: surge on and off, and the crush density).')
T('Input', r'''surgeRun[lam_, amp_, dur_, c_, rc_] := Module[{P = Join[nominal, <|"c" -> c, "th" -> rc/rhoMax|>], lf, u0},
   lf[t_] := If[20 < t < 20 + dur, lam + amp, lam];
   u0 = Quiet@Check[y /. FindRoot[G[y, c, rc/rhoMax] == lam/scale, {y, 0.001, 0.999}, Method -> "Brent"], lam/scale];
   NDSolve[{qq'[s] == lf[s T0]/scale - (lf[s T0]/scale + Max[qq[s], 0]/P["sq"]) Ef[uu[s]],
      uu'[s] == (lf[s T0]/scale + Max[qq[s], 0]/P["sq"]) Ef[uu[s]] - Max[uu[s], 0] (1 - c kk[s]),
      kk'[s] == (Sf[uu[s], rc/rhoMax] - kk[s])/P["eps"], qq[0] == 0, uu[0] == u0, kk[0] == Sf[u0, rc/rhoMax]},
     {qq, uu, kk}, {s, 0, 600/T0}, MaxSteps -> 10^6][[1]]];
Manipulate[Module[{so = surgeRun[lam, amp, dur, c, rc]},
   GraphicsRow[{
     Show[ParametricPlot[{scale G[y, c, rc/rhoMax], rhoMax y}, {y, 0, 1}, PlotStyle -> Black, Frame -> True, AspectRatio -> 0.8,
       PlotRange -> {{0, 4}, {0, 10}}, FrameLabel -> {"\[CapitalLambda]/w (persons m\:207b\.b9 s\:207b\.b9)", "\[Rho] (persons m\:207b\.b2)"}, PlotLabel -> "steady states (blue: base demand; red: surge)"],
      Graphics[{Blue, Dashed, Line[{{lam, 0}, {lam, 10}}], Red, Line[{{lam + amp, 0}, {lam + amp, 10}}]}]],
     Plot[rhoMax uu[t/T0] /. so, {t, 0, 600}, PlotRange -> {0, 10}, Frame -> True, AspectRatio -> 0.8, GridLines -> {{20, 20 + dur}, {rc}},
      FrameLabel -> {"time (s)", "\[Rho] (persons m\:207b\.b2)"}, PlotLabel -> "surge response", PlotStyle -> Thick]}, ImageSize -> 640]],
  {{lam, 1.2, "base demand \[CapitalLambda]/w (persons m\:207b\.b9 s\:207b\.b9)"}, 0.5, 2.5, Appearance -> "Labeled"},
  {{amp, 1.0, "surge size (persons m\:207b\.b9 s\:207b\.b9)"}, 0, 2, Appearance -> "Labeled"},
  {{dur, 45, "surge length (s)"}, 0, 120, Appearance -> "Labeled"},
  {{c, 0.85, "blockage fraction c"}, 0, 0.95, Appearance -> "Labeled"},
  {{rc, 6.5, "crush density \[Rho]c (persons m\:207b\.b2)"}, 5.5, 8.5, Appearance -> "Labeled"},
  ContinuousAction -> False, SaveDefinitions -> True]''')
T('Text', 'Explorer 2 (Model 3): herding strength k (k < 0 is avoidance), perception lag, blockage and demand per exit. With k above k_c one exit takes the crowd; with a lag and strong avoidance the exits oscillate.')
T('Input', r'''Manipulate[Module[{P, so, m = If[lagS > 0.2, 4, 0]},
   P = Join[nominal, <|"mu" -> 2 lam/scale, "c" -> c, "kap" -> k rhoMax, "m" -> m, "lag" -> Max[lagS, 0.2]/T0|>];
   so = sim2[P, Join[{0.001, lam/scale + 0.01, lam/scale - 0.01, 0, 0}, ConstantArray[0, m]], 300/T0];
   Plot[{rhoMax Subscript[x, 2][t/T0] /. so, rhoMax Subscript[x, 3][t/T0] /. so}, {t, 0, 300}, PlotRange -> {0, 10}, Frame -> True,
    PlotStyle -> {{Thick, RGBColor[0.12, 0.37, 0.66]}, {Thick, RGBColor[0.88, 0.54, 0]}}, PlotLegends -> {"exit 1", "exit 2"}, GridLines -> {None, {6.5}},
    FrameLabel -> {"time (s)", "\[Rho] (persons m\:207b\.b2)"}, ImageSize -> 520]],
  {{k, 0.5, "herding strength k (m\.b2 per person)"}, -3, 1, Appearance -> "Labeled"},
  {{lagS, 0, "perception lag (s)"}, 0, 20, Appearance -> "Labeled"},
  {{c, 0.85, "blockage fraction c"}, 0, 0.95, Appearance -> "Labeled"},
  {{lam, 1.2, "demand per exit \[CapitalLambda]/w (persons m\:207b\.b9 s\:207b\.b9)"}, 0.5, 2, Appearance -> "Labeled"},
  ContinuousAction -> False, SaveDefinitions -> True]''')
T('Text', 'Explorer 3 (Model 4 with an entry-flow limiter): exit width, herding strength, pulse amplitude and the limiter setting (2.5 or more switches it off in practice). The bias is fixed at b = 0.2 and the headway at 180 s. The plot shows both exit densities and the queue (in full zones).')
T('Input', r"""Manipulate[Module[{P, so},
   P = Join[nominal, <|"mu" -> 5/(w scale), "A" -> amp, "om" -> 2 Pi T0/180, "kap" -> k rhoMax, "b" -> 0.2, "m" -> 4, "lag" -> 10/T0, "cap" -> jl/scale|>];
   so = sim2[P, {0.001, 0.21, 0.2, 0, 0, 0, 0, 0, 0}, 1200/T0];
   Plot[{rhoMax Subscript[x, 2][t 60/T0] /. so, rhoMax Subscript[x, 3][t 60/T0] /. so, Max[0, Subscript[x, 1][t 60/T0] /. so]}, {t, 0, 20}, PlotRange -> {0, 10.2}, Frame -> True,
    PlotStyle -> {{Thick, RGBColor[0.12, 0.37, 0.66]}, {Thick, RGBColor[0.88, 0.54, 0]}, {Gray, Dashed}}, PlotLegends -> {"exit 1", "exit 2", "queue (full zones)"}, GridLines -> {None, {6.5}}, Epilog -> {Text[Style["crush density", 10, Gray], {19.8, 6.8}, {1, 0}]},
    FrameLabel -> {"time (min)", "density \[Rho] (persons m\:207b\.b2); queue (full zones)"}, ImageSize -> 540]],
  {{w, 2.5, "exit width w (m)"}, 1.6, 3.6, Appearance -> "Labeled"},
  {{k, 0.5, "herding strength k (m\.b2 per person)"}, -1, 2, Appearance -> "Labeled"},
  {{amp, 0.8, "pulse amplitude A"}, 0, 0.9, Appearance -> "Labeled"},
  {{jl, 1.2, "entry\[Hyphen]flow limit (persons m\:207b\.b9 s\:207b\.b9)"}, 0.8, 3, Appearance -> "Labeled"},
  ContinuousAction -> False, SaveDefinitions -> True]""")
T('Text', 'Animation: the herding cascade of report Fig 4d in plan view (zones coloured by density, upstream queue in units of one full zone). The anti-phase cycle is in figures/anim_cycle.gif. Both GIFs are made by make_animation.wls.')
an = rd('make_animation.wls')
an = an[an.index('densCol[r_]'):an.index('framesC =')]
T('Input', 'If[runHeavy, Get["make_animation.wls"]];   (* writes the GIFs *)\n' + an.strip() + '\nAnimate[frame[solC, t, 360, 6.5, "Herding (k = 0.5) with falls (c = 0.85): cascade"], {t, 0, 360, 3}, AnimationRunning -> False, SaveDefinitions -> True]')

T('Section', 'Numerical checks (report Appendix B)')
T('Text', 'Step size and tolerances are simulation parameters, not properties of the system. numerics_check.wls tests them: fixed-step RK4 and Euler against the adaptive solver on the Model 3 cycle, '
  'four ensemble cells under much tighter tolerances (one with the limiter), the Lyapunov exponent under tighter and looser tolerances, and the balance of people (arrivals − departures − change in people held) over a 30-minute run.')
T('Input', 'If[runHeavy, Get["numerics_check.wls"]; say[a__] := Print[a]];\nshowLog["results_numerics.txt", "STEP" | "TOL" | "BALANCE"]')
T('Section', 'Conclusions and limitations (report Section 7)')
T('Text', 'Falls turn a smooth capacity limit into a crush trap between 0.87 and 1.72 persons m⁻¹ s⁻¹ at nominal parameters, with an onset close to measured bottleneck capacity: exits must be sized for surges, and a crush is harder to clear than to prevent. '
  'With two exits, “how wide” depends on behaviour that the designer does not control: herding makes a one-sided crush possible far below the instability threshold and a cascade above it, and no tested width is safe when people herd strongly. '
  'Information measures help in one regime and harm in another, and chaos plays no part at operating conditions. '
  'The measures that work for every behaviour act on the flow itself: divide arrivals evenly between the exits, or limit entry to each exit to a flow between the mean demand and the lowest crush-onset flow, with space to hold the queue.\n\n'
  'Limitations: lumped zones (no waves inside a zone; times in seconds are too short by an order of magnitude); falls are deterministic above ρc, a density proxy for a force criterion, so the onset flow is a hazard threshold for a pressured crowd; '
  'c, τ_K and k have no direct measurements and were varied, n and m were fixed, and the signage effect is assumed; '
  'the limiter moves the wait upstream and the model does not describe crowding inside the queue; entry from the queue has no capacity of its own, which makes the gate result pessimistic. '
  'The most valuable measurement would be the sign and size of k, from CCTV counts of exit choice against the density difference between exits.')
T('Section', 'References')
T('Text', 'Altshuler, E. et al. (2005). Symmetry breaking in escaping ants. The American Naturalist 166, 643–649.\n'
  'Benettin, G., Galgani, L., Giorgilli, A., Strelcyn, J.-M. (1980). Lyapunov characteristic exponents for smooth dynamical systems and for Hamiltonian systems. Meccanica 15, 9–30.\n'
  'Danby, J.M.A. (1997). Computer Modeling: From Sports to Spaceflight… From Order to Chaos. Willmann-Bell.\n'
  'Garcimartín, A. et al. (2015). Flow and clogging of a sheep herd passing through a bottleneck. Physical Review E 91, 022808.\n'
  'Haghani, M., Sarvi, M. (2017). Following the crowd or avoiding it? Animal Behaviour 124, 47–56.\n'
  'Haghani, M., Sarvi, M., Shahhoseini, Z., Boltes, M. (2016). How simple hypothetical-choice experiments can be utilized to learn humans’ navigational escape decisions in emergencies. PLoS ONE 11(11), e0166908.\n'
  'Helbing, D., Johansson, A., Al-Abideen, H.Z. (2007). Dynamics of crowd disasters: an empirical study. Physical Review E 75, 046109.\n'
  'Ludwig, D., Jones, D.D., Holling, C.S. (1978). Qualitative analysis of insect outbreak systems: the spruce budworm and forest. Journal of Animal Ecology 47, 315–332.\n'
  'Network Rail (2023). Station Capacity Planning. Design Manual NR/GN/CIV/100/03, version 2.0.\n'
  'Nicolas, A., Bouzat, S., Kuperman, M.N. (2017). Pedestrian flows through a narrow doorway. Transportation Research Part B 99, 30–43.\n'
  'Seyfried, A. et al. (2009). New insights into pedestrian flow through bottlenecks. Transportation Science 43, 395–406.\n'
  'Sports Grounds Safety Authority (2018). Guide to Safety at Sports Grounds, 6th edition.\n'
  'Sprott, J.C. (2003). Chaos and Time-Series Analysis. Oxford University Press.\n'
  'Strogatz, S.H. (2024). Nonlinear Dynamics and Chaos, 3rd edition. CRC Press.\n'
  'The full list with DOIs is in the report.')
T('Section', 'Appendix: scripts for the long computations (run when runHeavy = True)')
for f in ['chaos_lyapunov.wls', 'make_fig6_chaos.wls', 'make_figures_ens.wls', 'fig7_plot.wl', 'ens_interventions.wls', 'fig8_plot.wl', 'numerics_check.wls']:
    T('Subsection', f)
    T('Program', rd(f))

# a still picture of Explorer 3 for the report (Appendix C): the same Manipulate code, rasterised by make_explorer_picture.wls
ex3 = [v for k, v in items if k == 'Input' and v.startswith('Manipulate[Module[{P, so},') and '"cap" -> jl/scale' in v][0]
with open('make_explorer_picture.wls', 'w') as fh:
    fh.write('(* ::Package:: *)\n(* Still picture of Explorer 3 of the notebook (report Appendix C). Written by tools/build_notebook.py; the Manipulate code is the notebook\'s. *)\n'
             'SetDirectory[DirectoryName[$InputFileName]];\nGet["crowd_core.wl"];\nscale = vd rhoMax;\n'
             'ex3 = ' + ex3 + ';\n'
             'Export["figures/figA4_explorer.png", UsingFrontEnd[Rasterize[ex3, ImageResolution -> 150]]];\nPrint["explorer still done"];\n')

def wl(s):
    s = s.replace('\\', '\\\\').replace('"', '\\"')
    return '"' + ''.join(c if ord(c) < 128 else '\\:%04x' % ord(c) for c in s) + '"'
with open('tools/nb_spec.wls', 'w') as fh:
    fh.write('nbItems = {\n' + ',\n'.join('{' + wl(k) + ', ' + wl(v) + '}' for k, v in items) + '\n};\n')
print(len(items), 'items')
