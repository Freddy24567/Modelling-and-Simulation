(* ::Package:: *)
(* Fig 7: risk maps over width and herding strength, with the safe frontier. Loaded by make_figures_ens.wls after the grid is computed,
   and by replot_fig7.wls, which redraws the figure from ens_results.m without re-running the ensemble.
   Needs: ks, ws, pAny, pPers, pFailL, fA, fP, fL. Cells are drawn with equal widths (the tested widths are not evenly spaced). *)
style7 = {Frame -> True, FrameStyle -> Directive[Black, 12], LabelStyle -> Directive[Black, 12]};
cf = (Blend[{RGBColor[0.97, 0.97, 0.97], RGBColor[0.99, 0.8, 0.6], RGBColor[0.76, 0.25, 0.05], RGBColor[0.35, 0.03, 0]}, #] &);
wLab[w_] := ToString[NumberForm[w, {2, 1}]];
kLab[k_] := ToString[NumberForm[k, {3, 2}]];
dk7 = ks[[2]] - ks[[1]];
riskMap[pm_, fr_, title_] := Graphics[{
    Table[{cf[pm[[a, b]]], EdgeForm[White], Rectangle[{b - 0.5, ks[[a]] - dk7/2}, {b + 0.5, ks[[a]] + dk7/2}]}, {a, Length[ks]}, {b, Length[ws]}],
    Table[{If[pm[[a, b]] > 0.5, White, Black], Text[Style[Round[100 pm[[a, b]]], 9], {b, ks[[a]]}]}, {a, Length[ks]}, {b, Length[ws]}],
    RGBColor[0.1, 0.5, 0.2], Thickness[0.012], Table[If[fr[[a, 2]] === None, {}, With[{j = FirstPosition[ws, _?(# == fr[[a, 2]] &)][[1]]}, Line[{{j - 0.5, ks[[a]] - dk7/2}, {j - 0.5, ks[[a]] + dk7/2}}]]], {a, Length[ks]}]},
   Frame -> True, FrameTicks -> {{Table[{k, kLab[k]}, {k, ks}], None}, {Table[{b, Rotate[wLab[ws[[b]]], 0]}, {b, Length[ws]}], None}},
   FrameLabel -> {"exit width w (m)", "herding strength k (m\.b2 per person)"}, PlotLabel -> title,
   PlotRange -> {{0.5, Length[ws] + 0.5}, {ks[[1]] - dk7/2, ks[[-1]] + dk7/2}}, AspectRatio -> 1, ImageSize -> 250, Evaluate[style7], FrameTicksStyle -> Directive[Black, 10]];
fig7 = Legended[Grid[{{riskMap[pAny, fA, Row[{"(a) exceeds ", Subscript["\[Rho]", "c"]}]], riskMap[pPers, fP, "(b) persistent crush"],
     riskMap[pFailL, fL, "(c) entry-flow limiter"]}}, Spacings -> 1.2],
   Placed[Row[{BarLegend[{cf[#/100] &, {0, 100}}, LegendLabel -> "share of draws (%)", LegendMarkerSize -> 160, LegendLayout -> "Row"], Spacer[25],
    LineLegend[{Directive[RGBColor[0.1, 0.5, 0.2], Thickness[0.012]]}, {"narrowest safe width (upper 95% bound\nbelow 5% here and for every wider exit)"}]}], Below]];
Export["figures/fig7_risk_heatmap.png", fig7, ImageResolution -> 150];
