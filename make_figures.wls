(* ::Package:: *)
(* Regenerates every figure and every number used in the report (model v5).
   Run:  /Applications/Wolfram.app/Contents/MacOS/wolframscript -file make_figures.wls
   Output: figures/*.png and results.txt in this folder. *)

SetDirectory[DirectoryName[$InputFileName]];
Get["crowd_v5_core.wl"];
Quiet@CreateDirectory["figures"];
log = OpenWrite["results.txt"];
say[args__] := (WriteString[log, StringJoin[ToString /@ {args}], "\n"]; Print[args]);
scale = vd rhoMax;   (* one exit's maximum specific flow, persons m^-1 s^-1 *)
(* unit strings *)
uDens = "density \[Rho] (persons m\:207b\.b2)";
uFlow = "arrival demand per metre of exit, \[CapitalLambda]/w (persons m\:207b\.b9 s\:207b\.b9)";
style = {Frame -> True, FrameStyle -> Directive[Black, 12], LabelStyle -> Directive[Black, 12]};
G[u_, c_, th_] := u (1 - c u^6/(u^6 + th^6));
rC = Subscript["\[Rho]", "c"]; vD = Subscript["v", "d"]; kC = Subscript["k", "c"];   (* subscripted labels *)
uFl = " persons m\:207b\.b9 s\:207b\.b9";

(* ===== Fig 0: calibration ===== *)
nic = {{2.69, 1.01}, {4.09, 1.35}, {4.94, 1.41}, {6.04, 1.71}, {3.70, 1.26}, {4.49, 1.39}, {7.63, 2.20}, {8.26, 2.36}, {8.98, 2.41}};
nicS = {#[[1]], #[[2]]/0.72} & /@ nic;
lin = LinearModelFit[nicS, r, r, IncludeConstantBasis -> False];
sat = NonlinearModelFit[nicS, jm r/(r + rh), {{jm, 4}, {rh, 5}}, r];
say["CAL v_d = ", lin["BestFitParameters"][[1]], " +- ", lin["ParameterErrors"][[1]], " m/s; adjR2 linear = ", lin["AdjustedRSquared"], "; saturating fit rho_h = ", rh /. sat["BestFitParameters"], " (beyond data), adjR2 = ", sat["AdjustedRSquared"]];
say["CAL T0 = L_z/v_d = ", T0, " s (L_z = 2 m); max exit flow v_d rho_max = ", scale, " persons m^-1 s^-1"];
fig0 = Show[ListPlot[nicS, PlotStyle -> {Black, PointSize[0.018]}], Plot[lin[r], {r, 0, 10}, PlotStyle -> {Thick, RGBColor[0.76, 0.25, 0.05]}],
   Graphics[{Gray, Dashed, Line[{{rhoMax, 0}, {rhoMax, 4}}], Text[Style["close packing", 11, Gray], {rhoMax - 0.1, 0.4}, {1, 0}]}],
   Evaluate[style], PlotRange -> {{0, 10}, {0, 4}}, FrameLabel -> {"density at the exit \[Rho] (persons m\:207b\.b2)", "specific flow J (persons m\:207b\.b9 s\:207b\.b9)"},
   PlotLabel -> Row[{"J = ", vD, " \[Rho],  ", vD, " = 0.402 \[PlusMinus] 0.011 m s\:207b\.b9"}], ImageSize -> 340, Axes -> False];
Export["figures/fig0_calibration.png", fig0, ImageResolution -> 150];

(* ===== Fig 1: Models 1-2 bifurcation diagram in real units ===== *)
c0 = 0.85; rc0 = 6.5; th0 = rc0/rhoMax;
uf = x /. FindRoot[D[G[x, c0, th0], x] == 0, {x, 0.5}];
lamOn = scale G[uf, c0, th0]; lamRec = scale G[1, c0, th0];
say["M1 safe demand Lam/w < v_d rho_c = ", vd rc0, " (rho_c = 6.5), ", vd 7, " (rho_c = 7)"];
say["M2 nominal c = 0.85, rho_c = 6.5: fold at rho = ", rhoMax uf, ", onset Lam/w = ", lamOn, "; recovery needs Lam/w < ", lamRec, " (blocked exit at close packing); cut needed = ", 1 - lamRec/lamOn];
say["M2 trap exists iff c > 4n/(n+1)^2 = ", N[24/49], " (n = 6), independent of rho_c"];
br1 = ParametricPlot[{scale G[x, c0, th0], rhoMax x}, {x, 0, uf}, PlotStyle -> {Black, Thickness[0.006]}];
br2 = ParametricPlot[{scale G[x, c0, th0], rhoMax x}, {x, uf, 1}, PlotStyle -> {Black, Dashed, Thickness[0.004]}];
m1line = Plot[r/vd, {r, 0, scale}, PlotStyle -> {Gray, Thickness[0.004]}];
lamM1 = vd rc0;   (* Model 1 safe limit *)
jam = Graphics[{RGBColor[0.76, 0.25, 0.05], Thickness[0.004], Dashing[{0.02, 0.01}], Line[{{lamRec, rhoMax}, {4, rhoMax}}],
    Arrowheads[0.018], Table[Arrow[{{xa, rhoMax - 0.55}, {xa, rhoMax - 0.05}}], {xa, 1.2, 3.9, 0.45}]}];
arrows = Graphics[{RGBColor[0.76, 0.25, 0.05], Arrowheads[0.03], Arrow[{{lamOn, rhoMax uf + 0.3}, {lamOn, rhoMax - 0.7}}], Arrow[{{lamRec, rhoMax - 0.3}, {lamRec, 0.9}}],
    Black, Text[Style["Model 1 (c = 0)", 10, Gray], {2.3, 4.9}, {-1, 0}],
    Gray, PointSize[0.015], Point[{lamM1, rc0}], Text[Style[NumberForm[lamM1, 2], 10, Gray], {lamM1 + 0.08, rc0 - 0.45}, {-1, 0}],
    Black, Text[Style["free flow\n(stable)", 10], {1.25, 2.0}, {-1, 0}], Text[Style["saddle", 10], {1.3, 8.5}, {-1, 0}],
    Text[Style[Row[{"crushed: \[Rho] \[RightArrow] ", Subscript["\[Rho]", "max"], ", queue grows"}], 10, RGBColor[0.76, 0.25, 0.05]], {1.0, 9.9}, {-1, 0}],
    Text[Style[Row[{NumberForm[lamOn, 3], ": crush forms"}], 10], {lamOn + 0.06, 7.6}, {-1, 0}],
    Text[Style[Row[{NumberForm[lamRec, 2], ": crush clears"}], 10], {lamRec + 0.06, 1.2}, {-1, 0}],
    Gray, Dashed, Line[{{0, rc0}, {4, rc0}}], Text[Style[rC, 11, Gray], {3.85, rc0 + 0.3}]}];
fig1 = Show[m1line, br1, br2, jam, arrows, Evaluate[style], ImageSize -> 370, PlotRange -> {{0, 4}, {0, 10.2}}, AspectRatio -> 0.75, FrameLabel -> {uFlow, uDens},
   PlotLabel -> "(a) steady states against demand"];
(* (b) basins of attraction of the full 3-D Model 2 (q, rho, K) at Lam/w = 1.2 (inside the bistable range), projected on (rho0, K0) with q0 = 0.
   The crushed state is a runaway (rho -> rho_max, queue grows), not a fixed point, so a 2-D stream plot would mislead; basins are honest. *)
P1b = Join[base5, <|"mu" -> 1.2/scale|>];
fate[u0_, k0_] := Module[{so = Quiet@sim1[P1b, {0, u0, k0}, 600/T0]}, rhoMax u[600/T0] /. so];
(* basin boundary by bisection on the initial blockage for each initial density (fast and smooth) *)
kBound[u0_] := If[fate[u0, 1.] < rc0, 1., Module[{lo = 0., hi = 1., mid}, Do[mid = (lo + hi)/2; If[fate[u0, mid] > rc0, hi = mid, lo = mid], {12}]; (lo + hi)/2]];
bnd = Table[{rhoMax u0, kBound[u0]}, {u0, 0.4, 0.999, 0.004}];
crushFrac = Total[(1 - bnd[[All, 2]]) 0.004];   (* share of the unit (u, K) square that ends in a crush *)
kTip = SelectFirst[Range[0, 1, 0.005], fate[0.99, #] > rc0 &];
say["M2 basins at Lam/w = 1.2: fraction of the (rho0, K0) square that locks into a crush ", crushFrac, "; with K0 = 0 even rho0 = 0.99 rho_max recovers (max rho0 tested); at rho0 = 0.99 rho_max a crush needs K0 >= ", kTip];
trajIC = {{0, 8.6/rhoMax, 0.78}, {0, 7.2/rhoMax, 0.97}, {0, 8.6/rhoMax, 0.6}, {0, 6.2/rhoMax, 0.9}};
trajs = Table[Module[{so = sim1[P1b, ic, 600/T0]}, Table[{rhoMax u[s], kb[s]} /. so, {s, 0, 600/T0, 0.02}]], {ic, trajIC}];
fpFree = {rhoMax uFree, Sf[uFree, th0]} /. uFree -> (y /. FindRoot[G[y, c0, th0] == 1.2/scale, {y, 0.3}]);
uSad = y /. FindRoot[G[y, c0, th0] == 1.2/scale, {y, uf, 0.99}, Method -> "Brent"];
fpSad = {rhoMax uSad, Sf[uSad, th0]}; qSad = P1b["sq"] (1.2/scale) (1/Ef[uSad] - 1);
say["M2 saddle at Lam/w = 1.2: rho = ", fpSad[[1]], ", K = ", fpSad[[2]], ", queue q = ", qSad, " (so the q0 = 0 slice passes close to it)"];
(* fixed points and eigenvalues of the one-exit model, state (q, u, K), by a central-difference Jacobian of rhs1 *)
numJac[f_, x0_] := Transpose[Table[(f[x0 + 10.^-6 UnitVector[Length[x0], j]] - f[x0 - 10.^-6 UnitVector[Length[x0], j]])/(2 10.^-6), {j, Length[x0]}]];
fp1[P_, u0_] := {P["sq"] P["mu"] (1/Ef[u0] - 1), u0, Sf[u0, P["th"]]};
eig1[P_, u0_] := Sort[Eigenvalues[numJac[rhs1[#, 0, P] &, fp1[P, u0]]]];
P1a = Join[P1b, <|"c" -> 0|>];
say["M1 fixed point at Lam/w = 1.2 (c = 0): rho* = ", rhoMax 1.2/scale, ", q* = ", fp1[P1a, 1.2/scale][[1]], "; eigenvalues (per T) ", eig1[P1a, 1.2/scale], " -> stable node"];
uFreeN = y /. FindRoot[G[y, c0, th0] == 1.2/scale, {y, 0.3}];
say["M2 fixed points at Lam/w = 1.2 (c = 0.85): free flow rho = ", rhoMax uFreeN, ", eigenvalues ", eig1[P1b, uFreeN], " (stable node); saddle rho = ", rhoMax uSad, ", eigenvalues ", eig1[P1b, uSad],
  " (one positive); fold where G'(u) = 0, i.e. det J = 0; recovery threshold v_d rho_max (1 - c S(1)) = ", scale (1 - c0 Sf[1, th0])];
(* nullclines of the q = 0 slice: K = S(u) and u (1 - c K) = mu E(u) *)
nullK = Table[{rhoMax y, Sf[y, th0]}, {y, 0.01, 1, 0.005}];
nullU = Select[Table[{rhoMax y, (1 - (1.2/scale) Ef[y]/y)/c0}, {y, 0.05, 0.999, 0.002}], 0 <= #[[2]] <= 1 &];
fig1b = Show[Graphics[{RGBColor[0.93, 0.95, 0.97], Rectangle[{0, 0}, {rhoMax, 1}], RGBColor[0.95, 0.72, 0.6], Polygon[Join[bnd, {{rhoMax 0.999, 1}, {bnd[[1, 1]], 1}}]]}],
   ListLinePlot[{nullK, nullU}, PlotStyle -> {{GrayLevel[0.35], Dashed, Thin}, {GrayLevel[0.35], Dotted}}],
   Graphics[{Text[Style["K\[CloseCurlyQuote] = 0", 9, GrayLevel[0.3]], {4.6, 0.16}], Text[Style["\[Rho]\[CloseCurlyQuote] = 0", 9, GrayLevel[0.3]], {4.4, 0.6}]}],
   Graphics[{Thickness[0.005], Arrowheads[0.03], MapThread[{#2, Arrow[#1]} &, {trajs, {RGBColor[0.6, 0.1, 0], RGBColor[0.6, 0.1, 0], Black, Black}}],
     PointSize[0.015], MapThread[{#2, Point[First[#1]]} &, {trajs, {RGBColor[0.6, 0.1, 0], RGBColor[0.6, 0.1, 0], Black, Black}}]}],
   Graphics[{Black, PointSize[0.025], Point[fpFree], Text[Style["free flow", 10], fpFree + {0.45, 0.09}, {-1, 0}],
     EdgeForm[{Black, Thick}], White, Disk[fpSad, {0.13, 0.013}], Black, Text[Style["saddle", 11], fpSad + {0.28, 0.0}, {-1, 0}],
     Gray, Dashed, Line[{{rc0, 0}, {rc0, 1}}], Text[Style[rC, 11, Gray], {rc0 + 0.15, 0.05}, {-1, 0}],
     RGBColor[0.6, 0.1, 0], Text[Style["orange area:\ncrush locks in\n(" <> ToString[Round[100 crushFrac]] <> "% of the square)", 10, Bold], {9.3, 0.3}, {1, 0}], Black, Text[Style["recovers", 10, Bold], {1.0, 0.85}, {-1, 0}]}],
   Evaluate[style], ImageSize -> 310, AspectRatio -> 0.85, FrameLabel -> {"density \[Rho] (persons m\:207b\.b2)", "blockage K"},
   PlotRange -> {{0, rhoMax}, {0, 1}}, PlotRangePadding -> Scaled[0.02], PlotLabel -> "(b) phase plane at \[CapitalLambda]/w = 1.2"];
Export["figures/fig1_bifurcation.png", Grid[{{fig1, fig1b}}, Spacings -> 2, Alignment -> Center], ImageResolution -> 150];

(* ===== Fig 2: trap map in (c, rho_c) ===== *)
crit[c_, th_] := Module[{r = Quiet@NSolve[{D[G[y, c, th], y] == 0, 0 < y < 1}, y, Reals]}, If[Head[r] =!= List || r === {}, {}, Sort[y /. r]]];
trapW[c_, th_] := Module[{cr = crit[c, th], on, rec}, If[cr === {}, 0, on = G[cr[[1]], c, th]; rec = Min[G[1, c, th], If[Length[cr] >= 2, G[cr[[2]], c, th], 2]]; (on - rec)/on]];
tg = Flatten[Table[{c, rc, trapW[c, rc/rhoMax]}, {c, 0.3, 0.98, 0.01}, {rc, 5.5, 8.5, 0.05}], 1];
boxPts = Select[tg, 0.6 <= #[[1]] <= 0.9 && 6 <= #[[2]] <= 8 &];
say["M2 trap in assumed box: fraction ", N@Mean[Boole[#[[3]] > 0] & /@ boxPts], ", relative demand cut needed: min ", Min[boxPts[[All, 3]]], " median ", Median[boxPts[[All, 3]]], " max ", Max[boxPts[[All, 3]]]];
fig2 = Show[ListDensityPlot[{#[[1]], #[[2]], 100 #[[3]]} & /@ Select[tg, #[[1]] > 24/49 &], ColorFunction -> (Blend[{White, RGBColor[0.99, 0.8, 0.6], RGBColor[0.76, 0.25, 0.05], RGBColor[0.4, 0.05, 0]}, #] &),
     PlotRange -> {{0.3, 0.98}, {5.5, 8.5}, All}, PlotLegends -> BarLegend[Automatic, LegendLabel -> "demand cut needed\nto clear a crush (%)"]],
   Graphics[{GrayLevel[0.88], Rectangle[{0.3, 5.5}, {24/49, 8.5}], Black, Text[Style["no trap\n(c < c*)", 12], {0.39, 7.0}],
     Thickness[0.004], Line[{{24/49, 5.5}, {24/49, 8.5}}], Text[Style["c* = 4n/(n+1)\.b2 = 0.49", 12], {0.5, 8.3}, {-1, 0}],
     Dashed, Line[{{0.6, 6}, {0.9, 6}, {0.9, 8}, {0.6, 8}, {0.6, 6}}], Text[Style["assumed range", 11], {0.75, 7.75}],
     PointSize[0.02], Point[{c0, rc0}], Text[Style["nominal", 10], {c0, rc0 - 0.15}, {0, 1}]}],
   FrameLabel -> {"blockage fraction c", Row[{"crush density ", rC, " (persons m\:207b\.b2)"}]}, PlotLabel -> "Model 2: where the crush trap exists", Evaluate[style], ImageSize -> 340, PlotRangePadding -> None];
Export["figures/fig2_trap_map.png", fig2, ImageResolution -> 150];

(* ===== Fig 3: surge and recovery (real time) ===== *)
P2 = base5;
runLam[lamFun_, smaxSec_] := Module[{so}, so = NDSolve[{q'[s] == lamFun[s T0]/scale - (lamFun[s T0]/scale + Max[q[s], 0]/P2["sq"]) Ef[u[s]],
      u'[s] == (lamFun[s T0]/scale + Max[q[s], 0]/P2["sq"]) Ef[u[s]] - Max[u[s], 0] (1 - P2["c"] kb[s]),
      kb'[s] == (Sf[u[s], P2["th"]] - kb[s])/P2["eps"], q[0] == 0, u[0] == 1.2/scale, kb[0] == Sf[1.2/scale, P2["th"]]}, {q, u, kb}, {s, 0, smaxSec/T0}, MaxSteps -> 10^7][[1]];
   Table[{s T0/60, rhoMax u[s] /. so}, {s, 0, smaxSec/T0, 0.2}]];
surge[dur_][t_] := If[20 < t < 20 + dur, 2.2, 1.2];
sA = runLam[surge[30], 600]; sB = runLam[surge[60], 600];
say["M2 surge at base 1.2: 30 s surge final rho = ", Last[sA][[2]], "; 60 s surge final rho = ", Last[sB][[2]]];
cutFun[cut_][t_] := Which[t < 20, 1.2, t < 80, 2.2, t < 300, 1.2, True, cut];
recs = Table[Module[{tr = runLam[cutFun[cut], 3600], t1}, t1 = SelectFirst[tr, #[[1]] > 5 && #[[2]] < rc0 &, {Infinity}][[1]]; say["M2 recovery: cut to ", cut, " -> crush clears ", If[t1 === Infinity, "never (within 1 h)", ToString[NumberForm[60 (t1 - 5), 3]] <> " s after the cut"]]; {cut, tr}], {cut, {0.9, 0.8, 0.6}}];
fig3a = ListLinePlot[Select[#, #[[1]] <= 4 &] & /@ {sA, sB}, PlotStyle -> {{Thick, Gray}, {Thick, Black}}, PlotLegends -> Placed[{"30 s surge (recovers)", "60 s surge (locks in)"}, {0.68, 0.5}],
   Evaluate[style], ImageSize -> 330, PlotRange -> {{0, 4}, {0, 10}}, FrameLabel -> {"time (min)", uDens}, PlotLabel -> Row[{"(a) \[CapitalLambda]/w surges 1.2 \[RightArrow] 2.2", uFl}], GridLines -> {None, {rc0}},
   Prolog -> {Opacity[0.12], Black, Rectangle[{20/60, 0}, {50/60, 10}], Opacity[0.07], Rectangle[{50/60, 0}, {80/60, 10}]}, Epilog -> {Text[Style[rC, 11, Gray], {3.85, rc0 + 0.35}]}];
fig3b = ListLinePlot[recs[[All, 2]], PlotStyle -> {{Thick, Black}, {Thick, GrayLevel[0.45]}, {Thick, GrayLevel[0.72]}},
   PlotLegends -> Placed[("\[CapitalLambda]/w cut to " <> ToString[#] <> " at 5 min") & /@ recs[[All, 1]], {0.7, 0.45}], Evaluate[style], ImageSize -> 330, PlotRange -> {0, 10},
   FrameLabel -> {"time (min)", uDens}, PlotLabel -> "(b) stewards cut arrivals after a crush", GridLines -> {{5}, {rc0}},
   Prolog -> {Opacity[0.12], Black, Rectangle[{20/60, 0}, {80/60, 10}]}, Epilog -> {Text[Style[rC, 11, Gray], {58, rc0 + 0.35}], Text[Style["cut", 10, Gray], {5.5, 0.4}, {-1, 0}]}];
Export["figures/fig3_surge_recovery.png", Grid[{{fig3a, fig3b}}, Spacings -> 2], ImageResolution -> 150];

(* ===== Fig 4: Model 3a pitchfork (c = 0) with unstable symmetric branch ===== *)
M3 = Join[base5, <|"mu" -> 2.4/scale|>];
symU[P_] := y /. FindRoot[G[y, P["c"], P["th"]] == P["mu"]/2, {y, 0.001, 0.5}, Method -> "Brent"];
jac2[P_, u0_] := Module[{st = Array[w, P["m"] + 5], I0, vals}, I0 = P["mu"]/Ef[u0];
   vals = Join[{w[1] -> P["sq"] (I0 - P["mu"]), w[2] -> u0, w[3] -> u0, w[4] -> Sf[u0, P["th"]], w[5] -> Sf[u0, P["th"]]}, Table[w[i] -> 0, {i, 6, P["m"] + 5}]];
   N[D[rhs2[st, 0, P], {st}] /. vals]];
maxRe[P_, u0_] := Max[Re[Eigenvalues[jac2[P, u0]]]];
Do[Module[{P = Join[M3, <|"c" -> cc|>], u0, an, nu}, u0 = symU[P];
   an = 2 (D[G[y, cc, P["th"]], y] /. y -> u0)/P["mu"] - (-8 u0^7)/Ef[u0];
   nu = kk /. FindRoot[maxRe[Join[P, <|"kap" -> kk|>], u0] == 0, {kk, 0.01, 60}, Method -> "Brent"];
   say["M3a c = ", cc, ": rho* = ", rhoMax u0, ", kappa_c analytic = ", an, ", numeric = ", nu, ", k_c = ", an/rhoMax, " m^2 per person"]], {cc, {0, 0.85}}];
P3a = Join[M3, <|"c" -> 0|>]; u3 = symU[P3a]; kc3 = (2/P3a["mu"] - (-8 u3^7)/Ef[u3])/rhoMax;
pf = Flatten[Table[Module[{so = sim2[Join[P3a, <|"kap" -> k rhoMax|>], {0, u3 + 0.002, u3, 0, 0}, 800]}, {{k, rhoMax Subscript[x, 2][800] /. so}, {k, rhoMax Subscript[x, 3][800] /. so}}], {k, 0, 1.2, 0.02}], 1];
(* (b) with blockage (c = 0.85): herding pushes one exit past Model 2's fold; k = 0 gives two copies of Model 2 *)
P3c = Join[M3, <|"c" -> 0.85|>];
jamTS = Table[Module[{so = sim2[Join[P3c, <|"kap" -> kk rhoMax|>], {0, 0.32, 0.30, 0, 0}, 120]}, Table[{s T0/60, rhoMax Subscript[x, 2][s] /. so}, {s, 0, 120, 0.1}]], {kk, {0, 0.5}}];
jamTS2 = Module[{so = sim2[Join[P3c, <|"kap" -> 0.5 rhoMax|>], {0, 0.32, 0.30, 0, 0}, 120]}, Table[{s T0/60, rhoMax Subscript[x, 3][s] /. so}, {s, 0, 120, 0.1}]];
tCross[ts_] := SelectFirst[ts, #[[2]] > rc0 &, {Infinity}][[1]];
(* type of the herding bifurcation WITH blockage: long runs just below and just above k_c (c = 0.85) *)
kc85 = (2 (D[G[y, 0.85, th0], y] /. y -> symU[P3c])/P3c["mu"] - (-8 symU[P3c]^7)/Ef[symU[P3c]])/rhoMax;
catTest = Table[Module[{so = sim2[Join[P3c, <|"kap" -> f kc85 rhoMax|>], {0, symU[P3c] + 0.0002, symU[P3c] + 0.0001, 0, 0}, 12000]},
    {f, Round[rhoMax {Subscript[x, 2][12000], Subscript[x, 3][12000]} /. so, 0.01]}], {f, {0.998, 1.001, 1.003, 1.01}}];
say["M3 bifurcation type with blockage (c = 0.85, k_c = ", kc85, "): final densities after 12000 T at k = f k_c: ", catTest, " -> just above k_c the even split jumps to both exits crushed (the one-crushed branch is unstable there)"];
say["M3 with blockage (c = 0.85, Lam/w = 1.2 per exit): k = 0 final rho1 = ", Last[jamTS[[1]]][[2]], "; k = 0.5 final rho1, rho2 = ", Last[jamTS[[2]]][[2]], ", ", Last[jamTS2][[2]],
  "; exit 1 passes rho_c at ", tCross[jamTS[[2]]], " min, exit 2 (queue overflow) at ", tCross[jamTS2], " min"];
(* uneven fixed points of Model 3 (no lag, b = 0), found analytically: G(u1) + G(u2) = mu and kappa (u1 - u2) = l(u1) - l(u2), l = ln(G/E).
   Parametrised by u1: this gives the whole branch, stable or not (simulations only ever show the stable part). *)
ellF[u_, c_] := Log[G[u, c, th0]/Ef[u]];
unevenBranch[c_] := Module[{us = symU[Join[M3, <|"c" -> c|>]], uTop, uLo},
   (* no falls: G is monotonic and the branch is the usual stable pitchfork arm. With falls (c above c-star) exit 2 stays on the free-flow branch (below the fold uf)
      while exit 1 runs through Model 2's saddle and on to the crush branch, so the scan continues almost to close packing *)
   {uTop, uLo} = If[c > 24/49, {0.9995, uf}, {0.63, us}];
   Table[Module[{u2 = Quiet@Check[y /. FindRoot[G[y, c, th0] == M3["mu"] - G[u1, c, th0], {y, 0.0001, uLo}, Method -> "Brent"], $Failed]},
     If[u2 === $Failed, Nothing, {(ellF[u1, c] - ellF[u2, c])/(u1 - u2)/rhoMax, rhoMax u1, rhoMax u2}]], {u1, If[c > 24/49, Join[Range[us + 0.001, 0.9985, 0.001], 1 - 10^-Range[3., 4.4, 0.05]], Range[us + 0.001, uTop - 0.0005, 0.001]]}]];
(* eigenvalues at an uneven fixed point {k, rho1, rho2} (queue and K at their steady values) *)
unevenEig[{k_, r1_, r2_}, c_] := Module[{st = Array[w, 5], P = Join[M3, <|"c" -> c, "kap" -> k rhoMax|>], u1 = r1/rhoMax, u2 = r2/rhoMax, I0},
   I0 = G[u1, c, th0]/(sig[k rhoMax (u1 - u2)] Ef[u1]);
   Eigenvalues[N[D[rhs2[st, 0, P], {st}] /. {w[1] -> P["sq"] (I0 - P["mu"]), w[2] -> u1, w[3] -> u2, w[4] -> Sf[u1, th0], w[5] -> Sf[u2, th0]}]]];
unevenRe[pt_, c_] := Max[Re[unevenEig[pt, c]]];
br0 = unevenBranch[0]; br85all = unevenBranch[0.85];
iFold = First[Ordering[br85all[[All, 1]], 1]];              (* the branch turns round at its smallest k *)
br85 = br85all[[;; iFold]];                                  (* unstable part: k_c back to the turning point *)
reS = unevenRe[#, 0.85] & /@ br85all[[iFold + 1 ;;]];
nStab = LengthWhile[reS, # < 0 &]; iEnd = iFold + nStab;     (* last stable point *)
br85s = br85all[[iFold ;; iEnd]]; br85x = br85all[[iEnd ;;]];
sadPt = First[SortBy[br85, Abs[#[[2]] - 7.56] &]];
say["M3 uneven branch with falls (c = 0.85), analytic: unstable from k_c = ", kc85, " back to a turning point at k = ", Round[br85all[[iFold, 1]], 0.001], " (", Round[br85all[[iFold, 1]]/kc85, 0.01], " k_c), {rho1, rho2} = ",
  Round[br85all[[iFold, 2 ;; 3]], 0.01], "; it passes Model 2's saddle beside the node, {rho1, rho2} = ", Round[sadPt[[2 ;; 3]], 0.01], ", at k = ", Round[sadPt[[1]], 0.001],
  " -> subcritical pitchfork; unstable points at 0.99 and 0.95 k_c: ", Table[Round[First[SortBy[br85, Abs[#[[1]] - f kc85] &]][[2 ;; 3]], 0.01], {f, {0.99, 0.95}}]];
say["M3 one-exit-crushed branch with falls: STABLE from k = ", Round[br85s[[1, 1]], 0.001], " to ", Round[br85s[[-1, 1]], 0.001], " (", Round[br85s[[1, 1]]/kc85, 0.01], " to ", Round[br85s[[-1, 1]]/kc85, 0.01], " k_c), with rho1 = ",
  Round[br85s[[1, 2]], 0.01], " to ", Round[br85s[[-1, 2]], 0.01], " and rho2 = ", Round[br85s[[1, 3]], 0.01], " to ", Round[br85s[[-1, 3]], 0.01], "; most negative max Re(eigenvalue) along it ", Round[Min[reS[[;; nStab]]], 0.001],
  "; eigenvalues just past the point where it loses stability: ", Round[unevenEig[br85all[[iEnd + 1]], 0.85], 0.001]];
(* dynamic check of the one-crushed state: start close to it and run 30000 T *)
oneTest = Table[Module[{pt = First[SortBy[br85all[[iFold ;;]], Abs[#[[1]] - fk kc85] &]], PP, u1, u2, I0, qs, so},
    PP = Join[P3c, <|"kap" -> fk kc85 rhoMax|>]; u1 = pt[[2]]/rhoMax; u2 = pt[[3]]/rhoMax;
    I0 = G[u1, 0.85, th0]/(sig[pt[[1]] rhoMax (u1 - u2)] Ef[u1]); qs = PP["sq"] (I0 - PP["mu"]);    (* steady queue of the one-crushed state *)
    so = sim2[PP, {qs, u1 - 0.02, u2 + 0.02, Sf[u1 - 0.02, th0], Sf[u2 + 0.02, th0]}, 30000];
    {fk, Round[rhoMax {Subscript[x, 2][30000], Subscript[x, 3][30000]} /. so, 0.01], Round[Subscript[x, 1][30000] /. so, 0.01]}], {fk, {0.1, 0.3, 0.5, 0.7, 0.9, 0.97, 1.05}}];
(* the same at 0.97 k_c but with the queue 1.5 zone-loads below its steady value: the basin is small near the Hopf point *)
oneTestQ = Module[{pt = First[SortBy[br85all[[iFold ;;]], Abs[#[[1]] - 0.97 kc85] &]], PP, u1, u2, I0, qs, so},
   PP = Join[P3c, <|"kap" -> 0.97 kc85 rhoMax|>]; u1 = pt[[2]]/rhoMax; u2 = pt[[3]]/rhoMax;
   I0 = G[u1, 0.85, th0]/(sig[pt[[1]] rhoMax (u1 - u2)] Ef[u1]); qs = PP["sq"] (I0 - PP["mu"]);
   so = sim2[PP, {qs - 1.5, u1, u2, Sf[u1, th0], Sf[u2, th0]}, 30000];
   {Round[qs, 0.01], Round[rhoMax {Subscript[x, 2][30000], Subscript[x, 3][30000]} /. so, 0.01]}];
say["M3 one-exit-crushed state, simulated from a nearby start at its steady queue {k/k_c, final {rho1, rho2}, final queue q}: ", oneTest,
  "; at 0.97 k_c with the queue 1.5 zone-loads below its steady value ", oneTestQ[[1]], " the run ends at ", oneTestQ[[2]], " (the basin shrinks towards the Hopf point; past it both exits crush)"];
(* dynamic check: start just inside and just outside the unstable point (K at its local equilibrium), 30000 T *)
subTest = Flatten[Table[Module[{pt = First[SortBy[br85, Abs[#[[1]] - fk kc85] &]], u0 = symU[P3c], PP, u1, u2, so},
     PP = Join[P3c, <|"kap" -> pt[[1]] rhoMax|>]; u1 = u0 + f (pt[[2]]/rhoMax - u0); u2 = u0 + f (pt[[3]]/rhoMax - u0);
     so = sim2[PP, {0.02, u1, u2, Sf[u1, th0], Sf[u2, th0]}, 30000];
     {Round[pt[[1]]/kc85, 0.01], f, Round[rhoMax {Subscript[x, 2][30000], Subscript[x, 3][30000]} /. so, 0.01]}], {fk, {0.99, 0.95, 0.9}}, {f, {0.9, 1.1}}], 1];
say["M3 below k_c with falls {k/k_c, start as a fraction of the unstable imbalance, final densities}: ", subTest, " -> inside the unstable branch the even split recovers; outside it one exit crushes (both near k_c), although k < k_c"];
redD = Directive[RGBColor[0.76, 0.25, 0.05], Dashed, Thickness[0.007]]; redS = Directive[RGBColor[0.76, 0.25, 0.05], Thickness[0.012]];
fig4 = Show[ListPlot[pf, PlotStyle -> {Black, PointSize[0.012]}],
   ListLinePlot[{br0[[All, {1, 2}]], br0[[All, {1, 3}]]}, PlotStyle -> {{Black, Thin}, {Black, Thin}}],
   ListLinePlot[{br85[[All, {1, 2}]], br85[[All, {1, 3}]], br85x[[All, {1, 2}]], br85x[[All, {1, 3}]]}, PlotStyle -> {redD, redD, redD, redD}],
   ListLinePlot[{br85s[[All, {1, 2}]], br85s[[All, {1, 3}]]}, PlotStyle -> {redS, redS}],
   Graphics[{RGBColor[0.76, 0.25, 0.05], Text[Style["with falls, stable:\none exit crushed", 9], {0.36, 8.5}, {-1, 0}], Text[Style["other exit open", 9], {0.5, 4.5}, {-1, 0}],
     Text[Style["unstable", 9], {0.2, 6.6}, {-1, 0}]}],
   Graphics[{Black, Dashed, Thickness[0.004], Line[{{kc3, rhoMax u3}, {1.2, rhoMax u3}}],
     Gray, Line[{{kc3, 0}, {kc3, 1.6}}], Black, Text[Style[Row[{kC, " = ", NumberForm[kc3, 3]}], 9], {kc3 - 0.03, 0.55}, {1, 0}],
     Text[Style["no falls: stable", 9], {0.95, 5.55}], Text[Style["even split, unstable", 9], {0.85, rhoMax u3 - 0.4}]}],
   Evaluate[style], PlotRange -> {{0, 1.2}, {0, 10}}, FrameLabel -> {"herding strength k (m\.b2 per person)", "density at each exit (persons m\:207b\.b2)"},
   PlotLabel -> "(a) uneven states against k", ImageSize -> 235, AspectRatio -> 0.9];
(* phase plane (rho1, rho2) without falls, below and above k_c *)
ppStarts = {{0.05, 0.5}, {0.5, 0.05}, {0.55, 0.45}, {0.1, 0.2}, {0.25, 0.6}, {0.6, 0.25}};
ppTraj[kk_] := Table[Module[{so = sim2[Join[P3a, <|"kap" -> kk rhoMax|>], {0, st[[1]], st[[2]], 0, 0}, 300]}, Table[rhoMax {Subscript[x, 2][s], Subscript[x, 3][s]} /. so, {s, 0, 300, 0.05}]], {st, ppStarts}];
ppLo = ppTraj[0.2]; ppHi = ppTraj[0.6];
fpHi = Union[Round[Last /@ ppHi, 0.01]];
say["M3a phase plane: k = 0.2 all starts end at ", Union[Round[Last /@ ppLo, 0.01]], "; k = 0.6 ends at ", fpHi];
arrowAt[tr_, i_] := Arrow[tr[[{i, i + 3}]]];
fig4p = Legended[Show[Graphics[{Thickness[0.004], GrayLevel[0.55], Line /@ ppLo, RGBColor[0.76, 0.25, 0.05], Line /@ ppHi,
      Arrowheads[0.05], GrayLevel[0.55], arrowAt[#, 30] & /@ ppLo, RGBColor[0.76, 0.25, 0.05], arrowAt[#, 40] & /@ ppHi,
      Black, PointSize[0.035], Point[fpHi], EdgeForm[{Black, Thick}], White, Disk[rhoMax {u3, u3}, 0.12]}],
    Evaluate[style], ImageSize -> 215, AspectRatio -> 1, PlotRange -> {{0, 6.2}, {0, 6.2}}, FrameLabel -> {Row[{Subscript["\[Rho]", "1"], " (persons m\:207b\.b2)"}], Row[{Subscript["\[Rho]", "2"], " (persons m\:207b\.b2)"}]},
    PlotLabel -> "(b) phase plane, c = 0"],
   Placed[LineLegend[{Directive[GrayLevel[0.55], Thick], Directive[RGBColor[0.76, 0.25, 0.05], Thick]}, {"k = 0.2 (below threshold)", "k = 0.6 (above)"}, LabelStyle -> Directive[Black, 12]], Below]];
fig4b = ListLinePlot[{jamTS[[1]], jamTS[[2]], jamTS2}, PlotStyle -> {{Thick, Gray}, {Thick, RGBColor[0.12, 0.37, 0.66]}, {Thick, RGBColor[0.88, 0.54, 0]}},
   PlotLegends -> Placed[{"k = 0: both exits", "k = 0.5: exit 1", "k = 0.5: exit 2"}, Below], GridLines -> {None, {rc0}},
   Epilog -> {Text[Style[rC, 11, Gray], {9.3, rc0 + 0.4}]}, PlotRange -> {0, 10}, Evaluate[style], ImageSize -> 235, AspectRatio -> 0.9,
   FrameLabel -> {"time (min)", uDens}, PlotLabel -> "(c) c = 0.85, k = 0.5: cascade"];
Export["figures/fig4_pitchfork.png", Grid[{{fig4, fig4p, fig4b}}, Spacings -> 1.2, Alignment -> Top], ImageResolution -> 150];

(* ===== Fig 5: Model 3b Hopf threshold vs lag stages + limit cycle ===== *)
P3b = Join[M3, <|"c" -> 0|>]; I3 = P3b["mu"]/Ef[u3]; a3 = 1 - I3 (-8 u3^7)/2; G13 = I3 Ef[u3]/2;
thr = Table[{m, Sec[Pi/(m + 1)]^(m + 1) a3/G13/rhoMax}, {m, 2, 10}];
numThr = Table[{m, Module[{lags = 10^Range[-1.5, 2, 0.02]}, SelectFirst[Range[0.5, 80, 0.05], Function[kk, AnyTrue[lags, maxRe[Join[P3b, <|"m" -> m, "kap" -> -kk, "lag" -> #|>], u3] > 0 &]]]]/rhoMax}, {m, {2, 3, 4, 6}}];
say["M3b Hopf: minimal avoidance |k| (analytic, m+1-stage secant): ", thr, "; numeric: ", numThr];
Ph = Join[P3b, <|"m" -> 4, "kap" -> -2 rhoMax|>];
lagH = tt /. FindRoot[maxRe[Join[Ph, <|"lag" -> tt|>], u3] == 0, {tt, 0.01, 5}, Method -> "Brent"];
anH = 4 ts /. FindRoot[{ArcTan[om/a3] + 4 ArcTan[om ts] == Pi, Sqrt[om^2 + a3^2] (1 + om^2 ts^2)^2 == G13 2 rhoMax}, {{om, 1.5}, {ts, 0.13}}];
say["M3b m = 4, k = -2: lag_H numeric = ", lagH, ", analytic = ", anH, " -> ", lagH T0, " s"];
lc = sim2[Join[Ph, <|"lag" -> 10/T0|>], {0.001, 0.3, 0.25, 0, 0, 0, 0, 0, 0}, 400];
lc2 = sim2[Join[Ph, <|"lag" -> 10/T0|>], {0.001, 0.05, 0.6, 0, 0, 0, 0, 0, 0}, 400];
lcd = Table[{(s - 350) T0, rhoMax Subscript[x, #][s] /. lc}, {s, 350, 350 + 100/T0, 0.02}] & /@ {2, 3};
pk = Module[{d = lcd[[1]], idx}, idx = Select[Range[2, Length[d] - 1], d[[#, 2]] > d[[# - 1, 2]] && d[[#, 2]] > d[[# + 1, 2]] &]; Mean[Differences[d[[idx, 1]]]]];
Module[{ev = Eigenvalues[jac2[Join[Ph, <|"lag" -> lagH|>], u3]], pr}, pr = SelectFirst[ev, Abs[Re[#]] < 10^-6 && Im[#] > 0 &];
  say["M3b at the Hopf point: eigenvalue pair +- ", Im[pr], " i per T -> predicted period at onset ", 2 Pi T0/Im[pr], " s; other eigenvalues have real parts <= ", Max[Re[Select[ev, Abs[Re[#]] > 10^-6 &]]]]];
say["M3b limit cycle (lag 10 s): period = ", pk, " s; exit-1 range ", MinMax[lcd[[1, All, 2]]], "; second IC range ", MinMax[Table[rhoMax Subscript[x, 2][s] /. lc2, {s, 350, 400, 0.05}]]];
(* Hopf bifurcation diagram: cycle extremes vs lag, from a small perturbation (forward) and a large one (to detect coexisting cycles) *)
lagsS = Range[0.5, 15, 0.25];
ampOf[lagS_, ic_] := Module[{so = Quiet@sim2[Join[Ph, <|"lag" -> lagS/T0|>], ic, 500]}, rhoMax MinMax[Table[Subscript[x, 2][s] /. so, {s, 400, 500, 0.02}]]];
hSmall = Table[{lagS, ampOf[lagS, {0.001, u3 + 0.001, u3, 0, 0, 0, 0, 0, 0}]}, {lagS, lagsS}];
hLarge = Table[{lagS, ampOf[lagS, {0.001, 0.05, 0.6, 0, 0, 0, 0, 0, 0}]}, {lagS, lagsS}];
coex = Select[Transpose[{lagsS, hSmall[[All, 2]], hLarge[[All, 2]]}], Abs[#[[2, 2]] - #[[3, 2]]] > 0.05 &];
say["M3b Hopf diagram (k = -2, m = 4, c = 0): amplitude (max - min rho1) at lag 3, 4, 6, 10 s = ", Table[Round[Subtract @@ Reverse[ampOf[l, {0.001, u3 + 0.001, u3, 0, 0, 0, 0, 0, 0}]], 0.01], {l, {3, 4, 6, 10}}],
  "; lags where small and large starts disagree (coexisting states, i.e. subcritical): ", If[coex === {}, "none (supercritical)", coex[[All, 1]]]];
fig5a = Show[ListPlot[{Flatten[Table[{{h[[1]], h[[2, 1]]}, {h[[1]], h[[2, 2]]}}, {h, Select[hSmall, #[[2, 2]] - #[[2, 1]] > 0.02 &]}], 1],
      Flatten[Table[{{h[[1]], h[[2, 1]]}, {h[[1]], h[[2, 2]]}}, {h, Select[hLarge, #[[2, 2]] - #[[2, 1]] > 0.02 &]}], 1]},
     PlotStyle -> {{Black, PointSize[0.014]}, {RGBColor[0.76, 0.25, 0.05], PointSize[0.006]}}, PlotLegends -> Placed[{"cycle max/min, small start", "large start"}, Below], Axes -> False],
   Graphics[{Black, Thickness[0.005], Line[{{0, rhoMax u3}, {lagH T0, rhoMax u3}}], Dashed, Line[{{lagH T0, rhoMax u3}, {15, rhoMax u3}}],
     Gray, Dashing[{}], Thickness[0.002], Line[{{lagH T0, 0}, {lagH T0, 6}}], Black, Text[Style[Row[{Subscript["\[Tau]", "H"], " = ", NumberForm[lagH T0, 2], " s"}], 11], {lagH T0 + 0.3, 5.6}, {-1, 0}],
     Text[Style["even split", 10], {9, rhoMax u3 + 0.3}]}],
   Evaluate[style], ImageSize -> 240, AspectRatio -> 0.85, PlotRange -> {{0, 15}, {0, 6}}, FrameLabel -> {"perception lag \[Tau] (s)", "exit-1 density (persons m\:207b\.b2)"},
   PlotLabel -> "(a) Hopf bifurcation in the lag"];
fig5c = ListPlot[{thr, numThr}, PlotStyle -> {{Black, PointSize[0.02]}, {RGBColor[0.76, 0.25, 0.05], PointSize[0.012]}}, PlotMarkers -> {{"\[EmptyCircle]", 14}, {"\[FilledCircle]", 9}},
   PlotLegends -> Placed[{"analytic criterion", "numeric eigenvalues"}, Below],
   Evaluate[style], ImageSize -> 215, AspectRatio -> 0.95, PlotRange -> {{1.5, 10.5}, {0, 3}},
   FrameLabel -> {"number of lag stages m", "smallest |k| (m\.b2 per person)"}, PlotLabel -> "threshold, minimised over the lag"];
fig5b = ListLinePlot[lcd, PlotStyle -> {{Thick, RGBColor[0.12, 0.37, 0.66]}, {Thick, RGBColor[0.88, 0.54, 0]}}, PlotLegends -> Placed[{"exit 1", "exit 2"}, Below],
   Evaluate[style], ImageSize -> 240, AspectRatio -> 0.8, FrameLabel -> {"time (s)", uDens}, PlotLabel -> "(c) anti-phase, period " <> ToString[Round[pk]] <> " s", PlotRange -> {0, 6}];
(* (b) the cycle in the (rho1, rho2) plane, approached from inside and from outside *)
cycIn = Table[rhoMax {Subscript[x, 2][s] - Subscript[x, 3][s], Subscript[x, 9][s]} /. lc, {s, 0, 400, 0.02}];
cycOut = Table[rhoMax {Subscript[x, 2][s] - Subscript[x, 3][s], Subscript[x, 9][s]} /. lc2, {s, 0, 400, 0.02}];
fig5p = Show[ListLinePlot[{cycOut[[;; 4000]], cycIn[[;; 6000]]}, PlotStyle -> {{RGBColor[0.76, 0.25, 0.05], Thickness[0.012]}, {GrayLevel[0.45]}}, PlotLegends -> Placed[{"start outside", "start inside"}, Below], PlotRange -> All],
   ListLinePlot[cycIn[[-1500 ;;]], PlotStyle -> {Black, Thick}],
   ListLinePlot[cycOut[[;; 200]], PlotStyle -> {RGBColor[0.76, 0.25, 0.05], Thickness[0.012]}],
   Graphics[{EdgeForm[{Black, Thick}], White, Disk[{0, 0}, 0.1], Black, PointSize[0.03], Point[{First[cycIn], First[cycOut]}]}],
   Evaluate[style], ImageSize -> 215, AspectRatio -> 1, PlotRange -> {{-6, 5.2}, {-3.6, 3.6}}, Axes -> False,
   FrameLabel -> {Row[{Subscript["\[Rho]", "1"], " \[Minus] ", Subscript["\[Rho]", "2"], " (persons m\:207b\.b2)"}], "perceived difference y (persons m\:207b\.b2)"}, PlotLabel -> "(b) limit cycle, \[Tau] = 10 s"];
Export["figures/fig5_hopf.png", Grid[{{fig5a, fig5p, fig5b}}, Spacings -> 1.2, Alignment -> Top], ImageResolution -> 150];
Export["figures/figA_hopf_threshold.png", fig5c, ImageResolution -> 150];

(* Fig 6 (chaos test) is made by make_fig6_chaos.wls after chaos_lyapunov.wls *)

Close[log];
Print["done"];
