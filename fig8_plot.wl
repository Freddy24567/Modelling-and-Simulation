(* ::Package:: *)
(* Fig 8: scorecard of the interventions at w = 2.5 m. Loaded by ens_interventions.wls after the runs, and by replot_fig8.wls,
   which redraws the figure from int_results.m. Needs: ks, short (row labels), means (crush exposure), delayS (queueing delay),
   diffs (paired change in exposure with its 95% interval), overN (draws whose queue is still growing), nOpt. *)
rows = {1, 2, 3, 5, 6, 9, 8, 12, 10, 11};   (* options shown, top to bottom (the weaker signage cases and "bias halved" are in results_int.txt) *)
(* a cell is outlined when the option is significantly WORSE than no change (paired 95% interval for the change in exposure above zero) *)
worse = Table[j > 1 && diffs[[a, j - 1, 2, 1]] > 0, {a, Length[ks]}, {j, nOpt}];
cfE = (Blend[{RGBColor[0.97, 0.97, 0.97], RGBColor[0.99, 0.8, 0.6], RGBColor[0.76, 0.25, 0.05], RGBColor[0.35, 0.03, 0]}, #] &);
cfD = (Blend[{RGBColor[0.97, 0.97, 0.97], RGBColor[0.75, 0.85, 0.95], RGBColor[0.2, 0.45, 0.75], RGBColor[0.05, 0.15, 0.4]}, #] &);
lev[v_, top_] := Clip[Log10[1 + v]/Log10[1 + top], {0, 1}];
num[v_] := Which[v < 0.05, "0", v < 10, ToString[NumberForm[v, {2, 1}]], True, ToString[Round[v]]];
cw = 46; ch = 21; padL = 168;   (* cell size and left margin in printer's points *)
score[vals_, cfun_, top_, title_, marks_, plus_, bottom_] := Graphics[{
    Table[{cfun[lev[vals[[a, rows[[r]]]], top]], EdgeForm[White], Rectangle[{a - 0.5, -r - 0.5}, {a + 0.5, -r + 0.5}]}, {a, Length[ks]}, {r, Length[rows]}],
    Table[{If[lev[vals[[a, rows[[r]]]], top] > 0.55, White, Black], Text[Style[num[vals[[a, rows[[r]]]]] <> If[plus[[a, rows[[r]]]], "+", ""], 10], {a, -r}]}, {a, Length[ks]}, {r, Length[rows]}],
    Table[If[marks[[a, rows[[r]]]], {EdgeForm[{Black, Thickness[0.004]}], FaceForm[None], Rectangle[{a - 0.45, -r - 0.42}, {a + 0.45, -r + 0.42}]}, {}], {a, Length[ks]}, {r, Length[rows]}],
    Black, Thickness[0.002], Line[{{0.5, -1.5}, {Length[ks] + 0.5, -1.5}}]},
   Frame -> True, FrameTicks -> {{Table[{-r, short[[rows[[r]]]]}, {r, Length[rows]}], None}, {If[bottom, Table[{a, If[ks[[a]] < 0, "\[Minus]", ""] <> ToString[NumberForm[Abs[ks[[a]]], {3, 2}]]}, {a, Length[ks]}], None], None}},
   FrameLabel -> {If[bottom, "herding strength k (m\.b2 per person)", None], None}, PlotLabel -> title, FrameStyle -> Directive[Black, 11], LabelStyle -> Directive[Black, 11], FrameTicksStyle -> Directive[Black, 10.5],
   PlotRange -> {{0.5, Length[ks] + 0.5}, {-Length[rows] - 0.5, -0.5}}, AspectRatio -> Full,
   ImagePadding -> {{padL, 6}, {If[bottom, 44, 6], 24}}, ImageSize -> {padL + 6 + cw Length[ks], ch Length[rows] + 24 + If[bottom, 44, 6]}];
none8 = ConstantArray[False, {Length[ks], nOpt}];
fig8 = Column[{score[means, cfE, 3000, Row[{"(a) crush exposure: person\[Hyphen]minutes above ", Subscript["\[Rho]", "c"], " in the last 10 min"}], worse, none8, False],
    score[delayS, cfD, 300, "(b) queueing delay per passenger (s); + marks queues still growing", none8, Map[# > 10 &, overN, {2}], True]}, Spacings -> 0.3];
Export["figures/fig08_interventions.png", fig8, ImageResolution -> 150];
