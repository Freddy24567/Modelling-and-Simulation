(* ::Package:: *)
(* Interventions at a FIXED width (w = 2.5 m), across all herding strengths k, paired on the same 200 draws (Model 4).
   Output: figures/fig08_interventions.png, fig09_smoothing.png, results_int.txt, int_results.m *)
SetDirectory[DirectoryName[$InputFileName]];
Get["crowd_core.wl"]; Get["ens_defs.wl"];
LaunchKernels[];
With[{dir = Directory[]}, ParallelEvaluate[SetDirectory[dir]; Get["crowd_core.wl"]; Get["ens_defs.wl"]]];
log = OpenWrite["results_int.txt"];
say[args__] := Module[{t = StringReplace[StringJoin[ToString /@ {args}], {"\[CapitalDelta]" -> "d", "\[Minus]" -> "-", "\[Rho]" -> "rho", "\[Hyphen]" -> "-"}]}, WriteString[log, t, "\n"]; Print[t]];
style = {Frame -> True, FrameStyle -> Directive[Black, 12], LabelStyle -> Directive[Black, 12]};
pStr[p_] := If[p < 10^-4, "p < 1e-4", "p = " <> ToString[NumberForm[N[p], 2]]];
SeedRandom[2026]; nD = 200; Ds = Table[draw[], {nD}];
DistributeDefinitions[Ds];
wI = 2.5; ks = Range[-1, 1, 0.25];
gateRho = {4, 3};   (* persons m^-2: entry gate closes above 4, reopens below 3 (design choice, well below the fold) *)
capDes = 1.2;       (* persons per second per metre of exit width: entry-flow limiter (an upstream gateline sized to the exit) *)
say["INT scenario: as the ensemble grid, two exits of w = ", wI, " m each, 200 draws, common random numbers; every option is run on the same draws"];
say["INT options: smoothing = pulse amplitude A 0.8 -> 0.3 (peak arrivals 9 -> 6.5 persons/s, same mean 5); signage = herding strength shifted by dk (ASSUMED effect: -0.5, and -0.25 as a weaker case); display = perception lag 2 s instead of 8-15 s; gate = entry to an exit zone closes when its (sensed) density exceeds 4 persons m^-2 and reopens below 3 (WhenEvent; held people wait in the queue); limiter = entry flow into each exit zone capped at ", capDes, " persons per second per metre of exit width (an upstream gateline sized to the exit); smoothing + limiter = both; fixed even split = arrivals are divided equally between the exits by a barrier (k = 0 and b = 0 for every draw, whatever the crowd prefers); bias halved = the layout bias b of every draw is halved"];

(* ===== interventions: option = {name, k shift, A, lag, gate, cap} ===== *)
opts = {{"no change", 0, 0.8, None, None, None}, {"smoothed arrivals", 0, 0.3, None, None, None}, {"signage \[CapitalDelta]k = \[Minus]0.5", -0.5, 0.8, None, None, None},
   {"signage \[CapitalDelta]k = \[Minus]0.25", -0.25, 0.8, None, None, None}, {"fast display (2 s lag)", 0, 0.8, 2, None, None},
   {"smoothing + signage \[CapitalDelta]k = \[Minus]0.5", -0.5, 0.3, None, None, None}, {"smoothing + signage \[CapitalDelta]k = \[Minus]0.25", -0.25, 0.3, None, None, None},
   {"density\[Hyphen]triggered gate (ideal sensor)", 0, 0.8, None, gateRho, None}, {"gate with 5 s sensor lag", 0, 0.8, None, Append[gateRho, 5], None},
   {"entry\[Hyphen]flow limiter", 0, 0.8, None, None, capDes},
   {"smoothing + limiter", 0, 0.3, None, None, capDes},
   {"fixed even split (barrier; k = 0, b = 0 whatever the crowd prefers)", 0, 0.8, None, None, None, "split"},
   {"bias halved (more even layout)", 0, 0.8, None, None, None, "halfBias"}};
names = opts[[All, 1]];
short = {"no change", "smoothing", "signage", "signage (weak)", "fast display", "smoothing + signage", "smoothing + weak signage", "gate, ideal sensor", "gate, 5 s sensor lag", "entry\[Hyphen]flow limiter", "smoothing + limiter", "fixed even split", "bias halved"};   (* row labels *)
(* an option may carry a seventh element: "split" forces an even split (k = 0, b = 0), "halfBias" halves the bias b of every draw *)
runOpt[d_, k_, o_] := Module[{dd = d, kk = k + o[[2]], mod = If[Length[o] >= 7, o[[7]], None]},
   Which[mod === "split", dd = Join[d, <|"b" -> 0|>]; kk = 0, mod === "halfBias", dd = Join[d, <|"b" -> d["b"]/2|>]];
   runOne[dd, wI, kk, o[[3]], o[[4]], 5, o[[5]], o[[6]]]];
DistributeDefinitions[runOpt, wI];
res = Table[Table[ParallelTable[runOpt[Ds[[i]], k, o], {i, nD}], {o, opts}], {k, ks}];
nFail = Count[Flatten[res], $Failed]; say["INT integration failures: ", nFail];
(* keep draws that succeeded under every option for that k *)
res = Table[Module[{ok = Flatten[Position[Transpose[res[[a]]], {__Association}, {1}]]}, #[[ok]] & /@ res[[a]]], {a, Length[ks]}];
ex[v_] := v[[All, Key["exposure"]]]; qx[v_] := v[[All, Key["queueExp"]]];
SeedRandom[7];
diffs = Table[bootDiff[ex[res[[a, 1]]], ex[res[[a, j]]]], {a, Length[ks]}, {j, 2, Length[opts]}];
qdiffs = Table[bootDiff[qx[res[[a, 1]]], qx[res[[a, j]]]], {a, Length[ks]}, {j, 2, Length[opts]}];
means = Table[Mean[ex[res[[a, j]]]], {a, Length[ks]}, {j, Length[opts]}];
qmeans = Table[Mean[qx[res[[a, j]]]], {a, Length[ks]}, {j, Length[opts]}];
Do[say["INT k = ", ks[[a]], " (n = ", Length[res[[a, 1]]], "): baseline zone person-min above rho_c ", Round[means[[a, 1]], 0.1], ", queue person-min ", Round[qmeans[[a, 1]], 0.1],
   " | change in zone exposure (paired mean, 95% CI): ", Table[names[[j]] -> Round[diffs[[a, j - 1]], 0.1], {j, 2, Length[opts]}],
   " | change in queue person-min: ", Table[names[[j]] -> Round[qdiffs[[a, j - 1, 1]], 0.1], {j, 2, Length[opts]}],
   " | persistent crushes: ", Table[names[[j]] -> Count[res[[a, j]][[All, Key["persistent"]]], True], {j, Length[opts]}],
   " | exceeds rho_c: ", Table[names[[j]] -> Count[res[[a, j]][[All, Key["anyCrush"]]], True], {j, Length[opts]}]], {a, Length[ks]}];
(* mean queueing delay per passenger: queue person-minutes over the 10-min window / passengers arriving in it (5 persons/s x 600 s) *)
delayS = 60 qmeans/(5 600.);
say["DELAY mean queueing delay per passenger (s) by k: ", Table[names[[j]] -> Round[delayS[[All, j]], 0.1], {j, {1, 2, 3, 5, 6, 8, 9, 10, 11, 12, 13}}]];
overN = Table[Count[res[[a, j]][[All, Key["overload"]]], True], {a, Length[ks]}, {j, Length[opts]}];
anyN = Table[Count[res[[a, j]][[All, Key["anyCrush"]]], True], {a, Length[ks]}, {j, Length[opts]}];
(* the queue the limiter creates: largest number of people waiting (both exits together), and the holding area at 0.45 m^2 per person (Network Rail run-off density) *)
Do[Module[{qp = Table[res[[a, j]][[All, Key["qPeak"]]], {a, Length[ks]}]},
   say["QUEUE ", names[[j]], ": peak queue in persons by k {median, 95th percentile, largest}: ", Table[Round[{Median[qp[[a]]], Quantile[qp[[a]], 0.95], Max[qp[[a]]]}], {a, Length[ks]}],
    "; over all k: median ", Round[Median[Flatten[qp]]], ", 95th percentile ", Round[Quantile[Flatten[qp], 0.95]], " persons, i.e. ", Round[0.45 Median[Flatten[qp]]], " and ", Round[0.45 Quantile[Flatten[qp], 0.95]], " m^2 of holding area for both exits",
    "; Spearman correlation of the peak queue with the headway at k = 0: ", Round[SpearmanRho[#["per"] & /@ Ds[[;; Length[qp[[5]]]]], qp[[5]]], 0.01]]], {j, {10, 11}}];
Do[say["OPTION ", names[[j]], ": mean zone exposure by k ", Round[means[[All, j]], 0.1], "; draws exceeding rho_c by k ", anyN[[All, j]], "; persistent crushes by k ", Table[Count[res[[a, j]][[All, Key["persistent"]]], True], {a, Length[ks]}],
   "; overloaded draws by k ", overN[[All, j]], "; highest zone density ", Round[Max[Table[Max[res[[a, j]][[All, Key["rhoPeak"]]]], {a, Length[ks]}]], 0.01]], {j, {11, 12, 13}}];
Do[say["CLOSED-LOOP ", names[[j]], ": draws exceeding rho_c by k ", Table[Count[res[[a, j]][[All, Key["anyCrush"]]], True], {a, Length[ks]}],
   "; highest zone density over all draws and k ", Round[Max[Table[Max[res[[a, j]][[All, Key["rhoPeak"]]]], {a, Length[ks]}]], 0.01],
   "; overloaded draws (queue still growing) by k ", Table[Count[res[[a, j]][[All, Key["overload"]]], True], {a, Length[ks]}]], {j, {8, 9, 10}}];
say["CLOSED-LOOP reference, no change: draws exceeding rho_c by k ", Table[Count[res[[a, 1]][[All, Key["anyCrush"]]], True], {a, Length[ks]}], "; overloaded draws by k ", Table[Count[res[[a, 1]][[All, Key["overload"]]], True], {a, Length[ks]}]];
(* crush-onset flow (fold) of each draw, to compare with the limiter *)
onsetF = Table[Module[{d = Ds[[i]], th}, th = d["rc"]/d["rmax"]; d["f"] vd d["rmax"] Max[Table[y (1 - d["c"] y^6/(y^6 + th^6)), {y, 0, 1, 0.001}]]], {i, nD}];
(* where do design flows sit relative to each draw's crush trap? recovery flow = what the fully blocked exit passes at close packing *)
recF = Table[Module[{d = Ds[[i]], th, gg, iMax}, th = d["rc"]/d["rmax"]; gg = Table[y (1 - d["c"] y^6/(y^6 + th^6)), {y, 0, 1, 0.001}]; iMax = First[Ordering[gg, -1]];
    d["f"] vd d["rmax"] Min[gg[[iMax ;;]]]], {i, nD}];   (* smallest flow the exit passes anywhere above the fold, up to close packing *)
say["TRAP crushed state: in ", Count[Ds, d_ /; Module[{th = d["rc"]/d["rmax"], gg}, gg = Table[y (1 - d["c"] y^6/(y^6 + th^6)), {y, 0, 1, 0.001}]; Min[gg[[First[Ordering[gg, -1]] ;;]]] < Last[gg] - 10^-9]], " of the ", nD, " draws the crushed state is a steady state below close packing (bounded queue); in the others the zone packs and the queue grows"];
Do[say["TRAP design flow ", fl[[1]], " (", fl[[2]], " persons m^-1 s^-1): of the ", nD, " draws, below the trap (a crush clears) ", Count[recF, r_ /; fl[[2]] < r], ", inside the trap ", Count[Transpose[{recF, onsetF}], {r_, o_} /; r <= fl[[2]] < o],
   ", above the onset flow ", Count[onsetF, o_ /; fl[[2]] >= o]], {fl, {{"normal operation, 40 per m per min", 40/60.}, {"normal operation, 50 per m per min", 50/60.}, {"disruption, 65 per m per min", 65/60.}, {"evacuation, 80 per m per min", 80/60.}, {"Green Guide, 82 per m per min", 82/60.}}}];
say["TRAP ranges over the draws: recovery flow ", Round[MinMax[recF], 0.01], " (median ", Round[Median[recF], 0.01], "), onset flow ", Round[MinMax[onsetF], 0.01], " (median ", Round[Median[onsetF], 0.01], ")"];
(* analytic limiter results: (i) worst-corner crush-onset flow over the STATED parameter ranges; (ii) with entry <= cap the zone density cannot pass the lower root of v_d rho (1 - c S) = cap *)
onsetOf[f_, c_, rc_, rm_] := f vd rm Max[Table[y (1 - c y^6/(y^6 + (rc/rm)^6)), {y, 0, 1, 0.0005}]];
onsetWorst = Min[Table[onsetOf[0.8, 0.9, 6, rm], {rm, 9, 10, 0.05}]];
rhoBound[d_, cap_] := Module[{th = d["rc"]/d["rmax"]}, d["rmax"] y /. FindRoot[d["f"] vd d["rmax"] y (1 - d["c"] y^6/(y^6 + th^6)) == cap, {y, 0.3}]];
say["LIMITER analytic: lowest crush-onset flow over the stated ranges (v_d factor 0.8, c = 0.9, rho_c = 6) = ", Round[onsetWorst, 0.01], " persons m^-1 s^-1 (lowest among the 200 draws: ", Round[Min[onsetF], 0.01],
  "); density bound for cap ", capDes, ": largest lower root over the draws = ", Round[Max[rhoBound[#, capDes] & /@ Ds], 0.01], " persons m^-2 (simulated highest: see CLOSED-LOOP line); queue stable needs cap > 5/(2 w): w > ", Round[5/(2 capDes), 0.01], " m"];
limX = Table[Module[{r = DeleteCases[ParallelTable[runOne[Ds[[i]], c[[2]], c[[1]], 0.8, None, 5, None, capDes], {i, nD}], $Failed]},
    {c, Count[r[[All, Key["anyCrush"]]], True], Count[r[[All, Key["overload"]]], True], Round[60 Mean[r[[All, Key["queueExp"]]]]/3000., 0.1], Round[60 Max[r[[All, Key["queueExp"]]]]/3000., 0.1]}],
   {c, {{-1, 2.2}, {0, 2.2}, {0.5, 2.2}, {0.75, 2.2}, {1, 2.2}, {1.5, 2.5}, {2, 2.5}, {2, 3.6}}}];
Do[say["LIMITER extra {k, w} = ", r[[1]], ": draws exceeding rho_c ", r[[2]], ", overloaded ", r[[3]], ", mean delay ", r[[4]], " s, worst draw ", r[[5]], " s"], {r, limX}];
(* which uncertain parameter drives the outcome? Spearman rank correlation of baseline exposure with each sampled parameter *)
Do[Module[{a = First[FirstPosition[ks, _?(# == kk &)]], e, keys = {"f", "rc", "rmax", "c", "Lz", "tauK", "tauI", "tauq", "b", "per"}, rk},
   e = ex[res[[a, 1]]]; rk = Table[key -> Round[SpearmanRho[If[key === "b", Abs[#[key]], #[key]] & /@ Ds[[;; Length[e]]], e], 0.01], {key, keys}];
   say["RANK k = ", kk, ": Spearman correlation of crush exposure (no intervention) with each sampled parameter (|b| for the bias): ", SortBy[rk, -Abs[#[[2]]] &]]], {kk, {0, 0.25}}];
say["LIMITER design window at w = ", wI, " m: mean demand per metre of exit ", 5/(2 wI), " < cap < lowest crush-onset flow in the ensemble ", Round[Min[onsetF], 0.01], " (median ", Round[Median[onsetF], 0.01], ") persons m^-1 s^-1"];
(* sensitivity of the closed-loop options at k = 0.25 and k = 1: {label, gate, cap} *)
clVar = {{"gate 4/3 ideal", {4, 3}, None}, {"gate 5/4 ideal", {5, 4}, None}, {"gate 6/5 ideal", {6, 5}, None}, {"gate 4/3 lag 5 s", {4, 3, 5}, None}, {"gate 4/3 lag 10 s", {4, 3, 10}, None},
   {"limiter 1.37 (Green Guide)", None, 1.37}, {"limiter 1.2", None, 1.2}, {"limiter 1.0", None, 1.0}, {"limiter 0.8", None, 0.8}, {"limiter 1.2 + gate 4/3 lag 10 s", {4, 3, 10}, 1.2}};
clSens = Table[Module[{r = DeleteCases[ParallelTable[runOne[Ds[[i]], wI, k, 0.8, None, 5, cv[[2]], cv[[3]]], {i, nD}], $Failed]},
    {k, cv[[1]], Count[r[[All, Key["anyCrush"]]], True], Round[Max[r[[All, Key["rhoPeak"]]]], 0.1], Round[60 Mean[r[[All, Key["queueExp"]]]]/3000., 0.1], Count[r[[All, Key["overload"]]], True]}], {k, {0.25, 1}}, {cv, clVar}];
Do[say["SENS k = ", r[[1]], ", ", r[[2]], ": draws exceeding rho_c ", r[[3]], ", highest density ", r[[4]], ", mean delay ", r[[5]], " s, overloaded draws ", r[[6]]], {r, Flatten[clSens, 1]}];
(* robustness over the unknown k (all 9 values, same width, same draws); regret is taken among the open-loop options 1-7, the gate is reported separately *)
worst = Max /@ Transpose[means]; regret = Max /@ Transpose[Table[means[[a, 1 ;; 7]] - Min[means[[a, 1 ;; 7]]], {a, Length[ks]}]];
say["ROBUST (k unknown, 9 values at w = ", wI, " m): worst-case mean zone exposure ", Thread[names -> Round[worst, 0.1]], "; maximum regret among the open-loop options ", Thread[names[[1 ;; 7]] -> Round[regret, 0.1]]];
Module[{am1 = 1, b0, s5}, b0 = res[[am1, 1]][[All, Key["anyCrush"]]]; s5 = res[[am1, 3]][[All, Key["anyCrush"]]];
  say["OVERCORRECT k = -1 -> -1.5 (signage dk = -0.5, outside the ensemble range of k): draws exceeding rho_c ", Count[b0, True], " -> ", Count[s5, True], "; McNemar (crush removed, added, p) ", {#[[1]], #[[2]], pStr[#[[3]]]} &@ mcnemar[b0, s5],
   "; change in zone exposure ", Round[diffs[[am1, 2]], 0.1], " (not significant); |k| = 1.5 exceeds the m = 4 Hopf threshold 0.97 of Model 3 (c = 0)"]];
say["ROBUST caveat: the signage effect dk is assumed, not measured; combining two assumed effects helps almost by construction, so the dk = -0.25 rows show how the ranking depends on it"];

(* ===== Fig 8: scorecard, every option against every k (drawing code shared with replot_fig8.wls) ===== *)
nOpt = Length[opts];
Get["fig8_plot.wl"];
say["FIG8 rows: ", short[[rows]], "; outlined cells (significantly worse than no change): ", Table[short[[j]] -> Pick[ks, worse[[All, j]]], {j, rows}]];

(* ===== Fig 9: the smoothing paradox at k = 0.25 ===== *)
a25 = Position[ks, 0.25][[1, 1]];
Module[{base = res[[a25, 1]], met = res[[a25, 2]], cat, cb, cm, flip, i0, d, run, ts, Pb},
  cat[v_] := Which[v["frac"] == 0, 1, v["frac"] >= 0.999, 3, True, 2];
  cb = Counts[cat /@ base]; cm = Counts[cat /@ met];
  flip = Flatten[Position[Transpose[{cat /@ base, cat /@ met}], {2, 3}]];
  say["SMOOTH k = 0.25, w = ", wI, " m: draws never above rho_c / intermittent / above rho_c the whole window: pulsed ", Lookup[cb, {1, 2, 3}, 0], ", smoothed ", Lookup[cm, {1, 2, 3}, 0],
   "; intermittent -> continuous under smoothing: ", Length[flip], "; mean time-fraction above rho_c pulsed ", Round[Mean[base[[All, Key["frac"]]]], 0.01], " smoothed ", Round[Mean[met[[All, Key["frac"]]]], 0.01]];
  (* mechanism for one such draw: pulse troughs fall below the recovery threshold, smoothed demand does not *)
  i0 = First[flip]; d = Ds[[i0]];
  run[A_, gate_ : None, cap_ : None] := Module[{T = d["Lz"]/(d["f"] vd), rm = d["rmax"], P, sol, ic},
    P = <|"mu" -> 5/(wI d["f"] vd rm), "A" -> A, "om" -> 2 Pi T/d["per"], "c" -> d["c"], "th" -> d["rc"]/rm, "n" -> 6, "eps" -> d["tauK"]/T, "sq" -> d["tauq"]/T,
      "kap" -> 0.25 rm, "b" -> d["b"], "m" -> 4, "lag" -> d["tauI"]/T, "cap" -> If[cap === None, Infinity, cap/(d["f"] vd rm)]|>;
    ic = Join[{0.001, 0.2, 0.2} + {0, d["ic"][[1]], d["ic"][[2]]}, {0, 0}, ConstantArray[0, 4]];
    sol = If[gate === None, sim2[P, ic, 1800/T], sim2gate[P, ic, 1800/T, gate[[1]]/rm, gate[[2]]/rm]];
    {Table[{t/60, rm Max[Subscript[x, 2][t/T] /. sol, Subscript[x, 3][t/T] /. sol]}, {t, 0, 1800, 2}], Table[{t/60, 5 (1 + A Sin[2 Pi t/d["per"]])/(2 wI)}, {t, 0, 1800, 2}]}];
  Module[{rb = run[0.8], rmt = run[0.3], rg = run[0.8, None, capDes], rec = d["f"] vd d["rmax"] (1 - d["c"]/(1 + (d["rc"]/d["rmax"])^6)),
      on = d["f"] vd d["rmax"] Max[Table[y (1 - d["c"] y^6/(y^6 + (d["rc"]/d["rmax"])^6)), {y, 0, 1, 0.001}]]},
   Module[{below}, below[dem_] := Module[{sel = Select[dem, #[[2]] < rec &]}, {Round[60 Length[sel] 2/60/(1800/d["per"]), 1], If[sel === {}, None, Round[Mean[sel[[All, 2]]], 0.01]]}];
    say["SMOOTH mechanism (draw ", i0, ", headway ", Round[d["per"]], " s): per-exit demand pulsed 0.2-1.8, smoothed 0.7-1.3 persons m^-1 s^-1 (even split assumed); this draw's bistable band: recovery below ", Round[rec, 0.01], ", onset above ", Round[on, 0.01],
     "; seconds per headway below the recovery threshold and mean demand then: pulsed ", below[rb[[2]]], ", smoothed ", below[rmt[[2]]], " (recovery near the threshold takes many minutes, Fig 3b)"]];
   fig9b = Column[{
      Show[ListLinePlot[{rb[[2]], rmt[[2]]}, PlotStyle -> {{Thick, Gray}, {Thick, RGBColor[0.76, 0.25, 0.05]}}, PlotRange -> {{0, 30}, {0, 2.4}}],
       Graphics[{Opacity[0.15], RGBColor[0.76, 0.25, 0.05], Rectangle[{0, rec}, {30, on}], Opacity[1], Black,
         Text[Style["shaded: crush trap of this draw", 10], {0.5, 2.2}, {-1, 0}]}],
       Evaluate[style], ImageSize -> 370, AspectRatio -> 0.32, FrameLabel -> {None, "demand per exit\n(persons m\:207b\.b9 s\:207b\.b9)"},
       PlotLabel -> "(b) one draw: demand per exit, and density"],
      ListLinePlot[{rb[[1]], rmt[[1]], rg[[1]]}, PlotStyle -> {{Thick, Gray}, {Thick, RGBColor[0.76, 0.25, 0.05]}, {Black}}, PlotRange -> {{0, 30}, {0, 10}},
       PlotLegends -> Placed[{"pulsed (A = 0.8)", "smoothed (A = 0.3)", "pulsed + entry\[Hyphen]flow limiter"}, Below], GridLines -> {None, {d["rc"]}}, GridLinesStyle -> Directive[Gray, Dotted], Epilog -> {Text[Style[Subscript["\[Rho]", "c"], 10, Black, Background -> White], {28.7, d["rc"]}]},
       Evaluate[style], ImageSize -> 370, AspectRatio -> 0.45, FrameLabel -> {"time (min)", "busier exit \[Rho]\n(persons m\:207b\.b2)"}]}, Spacings -> 0]];
  fig9a = BarChart[{Lookup[cb, {1, 2, 3}, 0], Lookup[cm, {1, 2, 3}, 0]}, ChartLabels -> {{"pulsed", "smoothed"}, None},
    ChartStyle -> {RGBColor[0.85, 0.85, 0.85], RGBColor[0.99, 0.7, 0.45], RGBColor[0.45, 0.05, 0]},
    ChartLegends -> Placed[{Row[{"never above ", Subscript["\[Rho]", "c"]}], "intermittent crush", "above for the whole 10 min"}, Below], LabelingFunction -> Above, PlotRange -> {Automatic, {0, 175}},
    Evaluate[style], ImageSize -> 270, AspectRatio -> 1.1, FrameLabel -> {None, "number of draws (of 200)"}, PlotLabel -> "(a) k = 0.25, w = 2.5 m"];
  Export["figures/fig09_smoothing.png", Grid[{{fig9a, fig9b}}, Spacings -> 2, Alignment -> Top], ImageResolution -> 150]];
Export["int_results.m", <|"delayS" -> delayS, "gateRho" -> gateRho, "res" -> res, "ks" -> ks, "w" -> wI, "names" -> names, "means" -> means, "qmeans" -> qmeans, "diffs" -> diffs, "qdiffs" -> qdiffs, "worst" -> worst, "regret" -> regret, "clSens" -> clSens, "limX" -> limX, "rank" -> rankOut, "overN" -> overN, "anyN" -> anyN, "short" -> short, "onsetWorst" -> onsetWorst, "capDes" -> capDes,
   "frac" -> Table[res[[a, j]][[All, Key["frac"]]], {a, Length[ks]}, {j, Length[opts]}], "persistent" -> Table[Count[res[[a, j]][[All, Key["persistent"]]], True], {a, Length[ks]}, {j, Length[opts]}]|>];
Close[log]; Print["done interventions"];
