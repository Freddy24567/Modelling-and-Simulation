(* ::Package:: *)
(* Animations for the report/repo (model v5):
   figures/anim_cascade.gif  - Model 3 with blockage (c = 0.85, k = 0.5): exit 1 crushes, the backed-up queue then crushes exit 2
   figures/anim_cycle.gif    - Model 3b lagged avoidance (c = 0, k = -2, 10 s lag): the crowd sloshes between the exits
   Run:  wolframscript -file make_animation.wls *)
SetDirectory[DirectoryName[$InputFileName]];
Get["crowd_v5_core.wl"];
scale = vd rhoMax;
densCol[r_] := Blend[{RGBColor[0.97, 0.97, 0.95], RGBColor[0.99, 0.8, 0.6], RGBColor[0.76, 0.25, 0.05], RGBColor[0.35, 0.03, 0]}, Clip[r/rhoMax, {0, 1}]];
(* one frame: plan view of the two approach zones + queue, and the time series with a cursor *)
frame[sol_, tSec_, tMax_, rc_, title_] := Module[{s = tSec/T0, r1, r2, qN, ts1, ts2, plan, ser},
   r1 = rhoMax Subscript[x, 2][s] /. sol; r2 = rhoMax Subscript[x, 3][s] /. sol;
   qN = Max[0, Subscript[x, 1][s] /. sol];   (* queue in units of one full approach zone, N_max = L_z w rho_max *)
   plan = Graphics[{EdgeForm[Black], densCol[r1], Rectangle[{0, 3}, {4, 5}], densCol[r2], Rectangle[{0, 0}, {4, 2}],
      Black, Thickness[0.02], Line[{{4, -0.3}, {4, 0.4}}], Line[{{4, 1.6}, {4, 3.4}}], Line[{{4, 4.6}, {4, 5.3}}],
      Text[Style["exit 1", 12, Bold], {4.6, 4}, {-1, 0}], Text[Style["exit 2", 12, Bold], {4.6, 1}, {-1, 0}],
      Text[Style[ToString[NumberForm[r1, {3, 1}]] <> " per m\.b2", 13, If[r1 > 5, White, Black]], {2, 4}],
      Text[Style[ToString[NumberForm[r2, {3, 1}]] <> " per m\.b2", 13, If[r2 > 5, White, Black]], {2, 1}],
      Gray, Rectangle[{-3.2, 0}, {-2.4, Min[5, 5 qN/4]}], Black, Text[Style["queue\n" <> ToString[NumberForm[qN, {2, 1}]] <> " full zones", 11], {-2.8, 5.8}],
      Arrowheads[0.04], Arrow[{{-2.2, 2.5}, {-0.2, 1}}], Arrow[{{-2.2, 2.5}, {-0.2, 4}}]},
     PlotRange -> {{-4.6, 6.5}, {-0.6, 6.6}}, ImageSize -> 360];
   ser = Plot[{rhoMax Subscript[x, 2][t/T0] /. sol, rhoMax Subscript[x, 3][t/T0] /. sol}, {t, 0, tMax}, PlotRange -> {0, 10},
     PlotStyle -> {{Thick, RGBColor[0.12, 0.37, 0.66]}, {Thick, RGBColor[0.88, 0.54, 0]}}, Frame -> True, ImageSize -> 360,
     FrameLabel -> {"time (s)", "density (persons m\:207b\.b2)"}, PlotLegends -> Placed[{"exit 1", "exit 2"}, {0.2, 0.75}],
     GridLines -> {{tSec}, {rc}}, GridLinesStyle -> Directive[Gray, Dashed]];
   Labeled[Grid[{{plan, ser}}], Style[title <> "   t = " <> ToString[Round[tSec]] <> " s", 13, FontFamily -> "Helvetica"], Top]];
(* cascade *)
Pc = Join[base5, <|"mu" -> 2.4/scale, "c" -> 0.85, "kap" -> 0.5 rhoMax|>];
solC = sim2[Pc, {0, 0.32, 0.30, 0, 0}, 360/T0];
framesC = Table[Rasterize[frame[solC, t, 360, 6.5, "Herding (k = 0.5) with falls (c = 0.85): cascade"], ImageResolution -> 90], {t, 0, 360, 6}];
Export["figures/anim_cascade.gif", framesC, "DisplayDurations" -> 0.12, AnimationRepetitions -> Infinity];
(* cycle *)
Pl = Join[base5, <|"mu" -> 2.4/scale, "c" -> 0, "m" -> 4, "kap" -> -2 rhoMax, "lag" -> 10/T0|>];
solL = sim2[Pl, {0.001, 0.3, 0.25, 0, 0, 0, 0, 0, 0}, 160/T0];
framesL = Table[Rasterize[frame[solL, t, 160, 6.5, "Avoidance (k = \[Minus]2) with a 10 s lag: anti-phase cycle"], ImageResolution -> 90], {t, 0, 160, 2}];
Export["figures/anim_cycle.gif", framesL, "DisplayDurations" -> 0.1, AnimationRepetitions -> Infinity];
Export["figures/anim_cascade_still.png", frame[solC, 150, 360, 6.5, "Herding (k = 0.5) with falls (c = 0.85): cascade"], ImageResolution -> 150];
Print["done anim"];
