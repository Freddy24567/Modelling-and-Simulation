(* ::Package:: *)
(* Fig 6: is the forced, lagged two-exit model chaotic? Run after chaos_lyapunov.wls (reads chaos_results.m).
   (a) orbit diagram (state at each pulse against the pulse period, 28-33 s) above the largest Lyapunov exponent with 2 SE error bars;
   (b) Poincare sections for 25 s (locked), 60 s (quasi-periodic) and 30 s (chaotic), in the (rho1 - rho2, lagged signal) projection;
   (c) ensemble over starting states: spread of 100 runs started within 1e-6 of each other;
   (d) prediction horizon vs initial error (24 runs per initial error from 4 base points; medians and linear fit to all runs).
   Output: figures/fig06_chaos.png, figures/extra_lyapunov_scan.png (the coarse scan from 15 to 300 s), results_fig6.txt *)
SetDirectory[DirectoryName[$InputFileName]];
Get["crowd_core.wl"];
logf6 = "results_fig6.txt"; If[FileExistsQ[logf6], DeleteFile[logf6]];
say[a__] := Module[{s = OpenAppend[logf6]}, WriteString[s, StringJoin[ToString /@ {a}], "\n"]; Close[s]; Print[a]];
style = {Frame -> True, FrameStyle -> Directive[Black, 12], LabelStyle -> Directive[Black, 12]};
scale = vd rhoMax;
cr = Import["chaos_results.m"]; perMin = 60/cr["T0"];
icS = {0.001, 0.3, 0.28, 0.001, 0.001, 0, 0, 0, 0};
mk4[w_, per_] := Join[nominal, <|"mu" -> 5/(w scale), "A" -> 0.8, "m" -> 4, "lag" -> 10/T0, "b" -> 0.1, "kap" -> -2 rhoMax, "om" -> 2 Pi T0/per|>];
Get["lyap_defs.wl"];   (* seg: checked segment integrator *)
(* strobe map: integrate ONE forcing period at a time, checking each segment *)
poin[w_, per_] := Module[{Tf = per/T0, P = mk4[w, per], st = icS, pts = {}, f},
   f = Function[{v, s}, rhs2[v, s, P]]; nFail = 0; nRetry = 0;
   Do[st = seg[f, st, (j - 1) Tf, j Tf]; If[st === $Failed, Break[]]; If[j > 300, AppendTo[pts, rhoMax {st[[2]] - st[[3]], st[[9]]}]], {j, 1300}];
   {per, Length[pts], nRetry, nFail, pts}];
LaunchKernels[]; With[{d = Directory[]}, ParallelEvaluate[SetDirectory[d]; Get["crowd_core.wl"]; Get["lyap_defs.wl"]]];
(* orbit diagram: rho1 - rho2 at each pulse, 300 pulses after a 300-pulse transient *)
orbRun[w_, per_] := Module[{Tf = per/T0, P = mk4[w, per], st = icS, pts = {}, f},
   f = Function[{v, s}, rhs2[v, s, P]]; nFail = 0; nRetry = 0;
   Do[st = seg[f, st, (j - 1) Tf, j Tf]; If[st === $Failed, Break[]]; If[j > 300, AppendTo[pts, rhoMax (st[[2]] - st[[3]])]], {j, 600}];
   {per, pts, nRetry, nFail}];
DistributeDefinitions[poin, orbRun, mk4, icS, scale];
pp = ParallelMap[poin[2.2, #] &, {25, 60, 30}];
orb = ParallelMap[orbRun[2.2, #] &, Range[28., 33., 0.0125]];
say["FIG6 orbit diagram: ", Length[orb], " pulse periods from 28 to 33 s, 300 strobe points each after 300 pulses; runs cut short ", Count[orb, o_ /; Length[o[[2]]] < 300], ", segment retries ", Total[orb[[All, 3]]], ", failures ", Total[orb[[All, 4]]],
  "; periods where the 300 points span less than 0.01 persons m^-2 (repeats every pulse): ", Module[{lk = Select[orb, Length[#[[2]]] > 0 && Max[#[[2]]] - Min[#[[2]]] < 0.01 &][[All, 1]]}, If[lk === {}, "none", ToString[MinMax[lk]] <> " (" <> ToString[Length[lk]] <> " periods)"]],
  "; periods where the 300 points take at most 12 distinct values (rounded to 0.01; locked to every pulse or every few): ", Module[{lk = Select[orb, Length[#[[2]]] > 0 && Length[Union[Round[#[[2]], 0.01]]] <= 12 &][[All, 1]]}, Split[lk, #2 - #1 < 0.02 &] /. g_List /; VectorQ[g, NumericQ] :> If[Length[g] == 1, First[g], MinMax[g]]],
  "; sign of rho1 - rho2 on the branch that repeats every pulse: negative up to ", Max[Select[orb, Length[#[[2]]] > 0 && Max[#[[2]]] - Min[#[[2]]] < 0.01 && Mean[#[[2]]] < 0 &][[All, 1]]], " s, positive from ", Min[Select[orb, Length[#[[2]]] > 0 && Max[#[[2]]] - Min[#[[2]]] < 0.01 && Mean[#[[2]]] > 0 &][[All, 1]]], " s"];
Do[say["FIG6 Poincare w = 2.2 m, ", p[[1]], " s: ", p[[2]], " strobe points after a 300-period transient (retries ", p[[3]], ", failures ", p[[4]], "); distinct (rounded 1e-3): ", Length[Union[Round[p[[5]], 10.^-3]]]], {p, pp}];
(* scan data *)
scan = Select[cr["scan"], MatchQ[#[[1, 1]], "coarse" | "fine"] && AssociationQ[#[[2]]] &];
pts = SortBy[{#[[1, 3]], perMin #[[2]]["lambda"], perMin #[[2]]["se"]} & /@ scan, First];
cls[{p_, l_, e_}] := Which[l > 3 e, 3, l < -3 e, 1, True, 2];
colsC = {RGBColor[0.2, 0.45, 0.75], Gray, RGBColor[0.76, 0.25, 0.05]};
legC = {"\[Lambda] < 0 (3 SE): locked to the pulses", "\[Lambda] \[TildeTilde] 0: quasi\[Hyphen]periodic", "\[Lambda] > 0 (3 SE): chaotic"};
grpA = Table[{Log[#[[1]]], #[[2]]} & /@ Select[pts, cls[#] == g &], {g, 3}];
fig6a = Show[ListPlot[grpA, PlotStyle -> Table[{colsC[[g]], PointSize[0.022]}, {g, 3}], PlotLegends -> Placed[legC, Below]],
   Graphics[{Gray, Line[{{Log[12], 0}, {Log[330], 0}}], Opacity[0.1], Rectangle[{Log[28], -3.6}, {Log[33], 0.6}], Opacity[1], Black, Text[Style["Fig. 6a", 10], {Log[30.5], 0.4}],
     Dashed, Line[{{Log[120], -3.6}, {Log[120], 0.6}}], Text[Style["train headways \[RightArrow]", 10, Gray], {Log[125], -3.3}, {-1, 0}]}],
   Evaluate[style], ImageSize -> 330, AspectRatio -> 0.75, PlotRange -> {{Log[12], Log[330]}, {-3.6, 0.6}},
   FrameTicks -> {{Automatic, None}, {{Log[#], ToString[#]} & /@ {15, 20, 30, 50, 100, 200, 300}, None}},
   FrameLabel -> {"pulse period (s), log scale", "largest Lyapunov exponent \[Lambda] (min\:207b\.b9)"}, PlotLabel -> "coarse scan: w = 2.2 m, k = \[Minus]2, 10 s lag"];
Export["figures/extra_lyapunov_scan.png", fig6a, ImageResolution -> 150];
zoomPts = Select[pts, 27.9 <= #[[1]] <= 33.1 &];
padA = {{62, 12}, {46, 4}};
fig6o = ListPlot[Flatten[Table[{o[[1]], v}, {o, orb}, {v, o[[2]]}], 1], PlotStyle -> {Black, PointSize[0.0016], Opacity[0.35]},
   Evaluate[style], ImageSize -> 340, AspectRatio -> 0.5, PlotRange -> {{27.8, 33.2}, All}, Axes -> False, FrameTicks -> {{Automatic, None}, {Automatic, None}}, FrameTicksStyle -> {{Automatic, Automatic}, {Directive[FontOpacity -> 0, FontSize -> 1], Automatic}},
   ImagePadding -> {{62, 12}, {6, 26}}, FrameLabel -> {None, Row[{Subscript["\[Rho]", "1"], " \[Minus] ", Subscript["\[Rho]", "2"], " at each pulse"}]}, PlotLabel -> "(a) orbit diagram and Lyapunov exponent"];
fig6b = Show[ListPlot[Table[{#[[1]], Around[#[[2]], 2 #[[3]]]} & /@ Select[zoomPts, cls[#] == g &], {g, 3}], PlotStyle -> Table[{colsC[[g]]}, {g, 3}],
    PlotMarkers -> {{"\[FilledCircle]", 9}, {"\[FilledSquare]", 9}, {"\[FilledUpTriangle]", 12}}, IntervalMarkers -> "Bars"],
   Graphics[{Gray, Line[{{27.8, 0}, {33.2, 0}}], Black, Text[Style["28\[Dash]29.5 s: \[Lambda] = \[Minus]3 to \[Minus]1 (off scale)", 9], {27.9, 0.24}, {-1, 0}]}],
   Evaluate[style], ImageSize -> 340, AspectRatio -> 0.5, PlotRange -> {{27.8, 33.2}, {-0.7, 0.3}}, Axes -> False, ImagePadding -> padA,
   FrameLabel -> {"pulse period (s)", "\[Lambda] \[PlusMinus] 2 SE (min\:207b\.b9)"}];
leg6 = PointLegend[colsC, {"locked to the pulses", "quasi\[Hyphen]periodic", "chaotic"},
   LegendMarkers -> {{"\[FilledCircle]", 9}, {"\[FilledSquare]", 9}, {"\[FilledUpTriangle]", 12}}, LabelStyle -> Directive[Black, 11], LegendLayout -> "Row"];
fig6ab = Column[{fig6o, fig6b, leg6}, Spacings -> 0, Alignment -> Left];
(* (c) ensemble over starting states: 100 runs started within 1e-6 of a point on the attractor *)
sp = cr["spread"];
spCols = {colsC[[3]], colsC[[1]], Gray};
fig6s = Show[ListLinePlot[Table[{#[[1]], Log10[#[[2]]]} & /@ Select[q[[3]], #[[2]] > 0 &], {q, sp}], PlotStyle -> Table[{c, Thick}, {c, spCols}],
    PlotLegends -> None],
   Plot[-6.7 + (cr["pooled"][[1]]/Log[10]) t, {t, 0, 100}, PlotStyle -> {Black, Dashed}],
   Graphics[{Text[Style[Row[{"dashed: slope \[Lambda]/ln 10, \[Lambda] = ", NumberForm[cr["pooled"][[1]], 2], " min\:207b\.b9"}], 9], {3, -2.2}, {-1, 0}],
     Text[Style["red: 30 s pulses (chaotic)", 10, spCols[[1]]], {121, -7.4}, {1, 0}], Text[Style["grey: 60 s (quasi\[Hyphen]periodic)", 10, GrayLevel[0.35]], {121, -8.2}, {1, 0}], Text[Style["blue: 25 s (locked)", 10, spCols[[2]]], {121, -9.0}, {1, 0}]}],
   Evaluate[style], ImageSize -> 320, AspectRatio -> 0.75, PlotRange -> {{0, 125}, {-12, -1.5}}, Axes -> False,
   FrameLabel -> {"time (min)", Row[{Subscript["log", "10"], " spread of ", Subscript["\[Rho]", "1"], " across 100 starts"}]}, PlotLabel -> "(c) 100 starts within 10\:207b\:2076 of each other"];
labsP = {"25 s: one point (locked)", "60 s: closed curve (quasi\[Hyphen]periodic)", "30 s: thin, folded, broken set (chaotic)"};
fig6c = ListPlot[pp[[All, 5]], PlotStyle -> {{colsC[[1]], PointSize[0.03]}, {Gray, PointSize[0.006]}, {colsC[[3]], PointSize[0.006]}}, PlotLegends -> Placed[labsP, Below],
   Evaluate[style], ImageSize -> 320, AspectRatio -> 0.85, FrameLabel -> {Row[{Subscript["\[Rho]", "1"], " \[Minus] ", Subscript["\[Rho]", "2"], " at each pulse (persons m\:207b\.b2)"}], "perceived difference y (persons m\:207b\.b2)"},
   PlotLabel -> "(b) Poincar\[EAcute] sections, one point per pulse"];
(* (d) prediction horizon vs initial error: the lecture's test; slope gives an independent Lyapunov estimate *)
hz = cr["horizon"]; hzMed = cr["horizonMed"]; hzFit = cr["horizonFit"];
lamH = Log[10]/(-hzFit[[2]]);
fig6d = Show[ListPlot[{Log10[#[[1]]], #[[2]]} & /@ Select[hz, NumericQ[#[[2]]] &], PlotStyle -> {GrayLevel[0.65], PointSize[0.012]}],
   ListPlot[hzMed[[All, {1, 2}]], PlotStyle -> {colsC[[3]], PointSize[0.035]}],
   Plot[hzFit[[1]] + hzFit[[2]] x, {x, -9.3, -3.7}, PlotStyle -> {colsC[[3]], Thick}],
   Graphics[{Text[Style[Row[{"each extra digit buys ", Round[-hzFit[[2]]], " min\n\[Lambda] = ln 10 / slope = ", NumberForm[lamH, 2], " min\:207b\.b9"}], 10], {-3.8, 0.92 Max[hzMed[[All, 2]]]}, {1, 0}]}],
   Evaluate[style], ImageSize -> 310, AspectRatio -> 0.75, PlotRange -> {{-9.4, -3.6}, {0, All}},
   FrameLabel -> {Row[{Subscript["log", "10"], " of the initial difference"}], "prediction horizon (min)"}, PlotLabel -> "(d) 30 s pulses: horizon vs initial error"];
say["FIG6 horizon: lambda from horizon slope = ", Round[lamH, 0.001], " per min"];
Export["figures/fig06_chaos.png", Grid[{{fig6ab, fig6c}, {fig6s, fig6d}}, Spacings -> {2, 2}, Alignment -> Top], ImageResolution -> 150];
say["FIG6 summary: 30 s surges, pooled lambda = ", Round[cr["pooled"][[1]], 0.001], " +- ", Round[cr["pooled"][[2]], 0.001], " per min; e-folding time ", Round[1/cr["pooled"][[1]], 0.1], " min; Lorenz check ", cr["lorenz"]];
Print["fig6 done"];
