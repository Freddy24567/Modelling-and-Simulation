(* ::Package:: *)
(* Fig 7: risk maps over width and herding strength with the safe frontier, and the sensitivity ranking.
   Loaded by make_figures_ens.wls after the grid is computed, and by replot_fig7.wls, which redraws the figure from ens_results.m.
   Needs: ks, ws, pAny, pPers, pFailL, fA, fP, fL, rank. Cells are drawn with equal widths (the tested widths are not evenly spaced). *)
style7 = {Frame -> True, FrameStyle -> Directive[Black, 12], LabelStyle -> Directive[Black, 12]};
cf = (Blend[{RGBColor[0.97, 0.97, 0.97], RGBColor[0.99, 0.8, 0.6], RGBColor[0.76, 0.25, 0.05], RGBColor[0.35, 0.03, 0]}, #] &);
wLab[w_] := ToString[NumberForm[w, {2, 1}]];
kLab[k_] := If[k < 0, "\[Minus]", ""] <> ToString[NumberForm[Abs[k], {3, 2}]];
dk7 = ks[[2]] - ks[[1]];
(* the bar marks the narrowest safe width: black with a white edge, so that it survives printing in grey *)
riskMap[pm_, fr_, title_] := Graphics[{
    Table[{cf[pm[[a, b]]], EdgeForm[White], Rectangle[{b - 0.5, ks[[a]] - dk7/2}, {b + 0.5, ks[[a]] + dk7/2}]}, {a, Length[ks]}, {b, Length[ws]}],
    Table[{If[pm[[a, b]] > 0.5, White, Black], Text[Style[Round[100 pm[[a, b]]], 9], {b, ks[[a]]}]}, {a, Length[ks]}, {b, Length[ws]}],
    Table[If[fr[[a, 2]] === None, {}, With[{j = FirstPosition[ws, _?(# == fr[[a, 2]] &)][[1]]},
       {White, Thickness[0.022], Line[{{j - 0.5, ks[[a]] - dk7/2}, {j - 0.5, ks[[a]] + dk7/2}}], Black, Thickness[0.011], Line[{{j - 0.5, ks[[a]] - dk7/2}, {j - 0.5, ks[[a]] + dk7/2}}]}]], {a, Length[ks]}]},
   Frame -> True, FrameTicks -> {{Table[{k, kLab[k]}, {k, ks}], None}, {Table[{b, wLab[ws[[b]]]}, {b, Length[ws]}], Table[{b, Round[150/ws[[b]]]}, {b, Length[ws]}]}},
   FrameLabel -> {{"herding strength k (m\.b2 per person)", None}, {"exit width w (m)", "mean demand (persons per m per min)"}}, PlotLabel -> title,
   PlotRange -> {{0.5, Length[ws] + 0.5}, {ks[[1]] - dk7/2, ks[[-1]] + dk7/2}}, AspectRatio -> 0.9, ImageSize -> 330, Evaluate[style7], FrameTicksStyle -> Directive[Black, 10]];
(* sensitivity: rank correlation of crush exposure with each sampled parameter *)
parLab = <|"f" -> Subscript["v", "d"], "rc" -> Subscript["\[Rho]", "c"], "rmax" -> Subscript["\[Rho]", "max"], "c" -> "c", "Lz" -> Subscript["L", "z"], "tauK" -> Subscript["\[Tau]", "K"],
   "tauI" -> "\[Tau]", "tauq" -> Subscript["\[Tau]", "q"], "b" -> "|b|", "per" -> Subscript["T", "h"]|>;
tornado = Module[{r0 = Association[rank[[1, 2]]], r1 = Association[rank[[2, 2]]], ord},
   ord = SortBy[Keys[r1], Abs[r1[#]] &];
   Graphics[{Table[{GrayLevel[0.6], Rectangle[{0, i + 0.02}, {r0[ord[[i]]], i + 0.38}], RGBColor[0.76, 0.25, 0.05], Rectangle[{0, i - 0.38}, {r1[ord[[i]]], i - 0.02}]}, {i, Length[ord]}],
     Black, Line[{{0, 0.4}, {0, Length[ord] + 0.6}}],
     GrayLevel[0.6], Rectangle[{0.2, 2.75}, {0.28, 3.05}], RGBColor[0.76, 0.25, 0.05], Rectangle[{0.2, 2.15}, {0.28, 2.45}], Black, Text[Style["k = 0", 10], {0.31, 2.9}, {-1, 0}], Text[Style["k = 0.25", 10], {0.31, 2.3}, {-1, 0}]},
    Frame -> True, FrameTicks -> {{Table[{i, parLab[ord[[i]]]}, {i, Length[ord]}], None}, {Automatic, None}},
    FrameLabel -> {"rank correlation with crush exposure", None}, PlotLabel -> "(d) sensitivity at w = 2.5 m",
    PlotRange -> {{-0.62, 0.62}, {0.4, Length[ord] + 0.6}}, AspectRatio -> 0.9, ImageSize -> 330, Evaluate[style7], GridLines -> {{-0.5, -0.25, 0.25, 0.5}, None}, GridLinesStyle -> Directive[GrayLevel[0.85]]]];
fig7 = Legended[Grid[{{riskMap[pAny, fA, Row[{"(a) a zone exceeds ", Subscript["\[Rho]", "c"]}]], riskMap[pPers, fP, "(b) persistent crush"]},
     {riskMap[pFailL, fL, "(c) with the entry\[Hyphen]flow limiter"], tornado}}, Spacings -> {1.5, 1.5}, Alignment -> Top],
   Placed[Row[{BarLegend[{cf[#/100] &, {0, 100}}, LegendLabel -> "share of draws (%)", LegendMarkerSize -> 160, LegendLayout -> "Row"], Spacer[25],
    LineLegend[{Directive[Black, Thickness[0.012]]}, {"narrowest safe width (upper 95% bound\nbelow 5% here and for every wider exit)"}]}], Below]];
Export["figures/fig07_risk_maps.png", fig7, ImageResolution -> 150];
