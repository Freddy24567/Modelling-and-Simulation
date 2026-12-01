(* ::Package:: *)
(* Still picture of Explorer 3 of the notebook (report Appendix E). Written by tools/build_notebook.py; the Manipulate code is the notebook's. *)
SetDirectory[DirectoryName[$InputFileName]];
Get["crowd_v5_core.wl"];
scale = vd rhoMax;
ex3 = Manipulate[Module[{P, so},
   P = Join[base5, <|"mu" -> 5/(w scale), "A" -> amp, "om" -> 2 Pi T0/180, "kap" -> k rhoMax, "b" -> 0.2, "m" -> 4, "lag" -> 10/T0, "cap" -> jl/scale|>];
   so = sim2[P, {0.001, 0.21, 0.2, 0, 0, 0, 0, 0, 0}, 1200/T0];
   Plot[{rhoMax Subscript[x, 2][t 60/T0] /. so, rhoMax Subscript[x, 3][t 60/T0] /. so, Max[0, Subscript[x, 1][t 60/T0] /. so]}, {t, 0, 20}, PlotRange -> {0, 10.2}, Frame -> True,
    PlotStyle -> {{Thick, RGBColor[0.12, 0.37, 0.66]}, {Thick, RGBColor[0.88, 0.54, 0]}, {Gray, Dashed}}, PlotLegends -> {"exit 1", "exit 2", "queue (full zones)"}, GridLines -> {None, {6.5}},
    FrameLabel -> {"time (min)", "\[Rho] (persons m\:207b\.b2)"}, ImageSize -> 540]],
  {{w, 2.5, "exit width w (m)"}, 1.6, 3.6, Appearance -> "Labeled"},
  {{k, 0.5, "herding strength k (m\.b2 per person)"}, -1, 2, Appearance -> "Labeled"},
  {{amp, 0.8, "pulse amplitude A"}, 0, 0.9, Appearance -> "Labeled"},
  {{jl, 1.2, "entry-flow limit (persons m\:207b\.b9 s\:207b\.b9)"}, 0.8, 3, Appearance -> "Labeled"},
  ContinuousAction -> False, SaveDefinitions -> True];
Export["figures/explorer_still.png", UsingFrontEnd[Rasterize[ex3, ImageResolution -> 150]]];
Print["explorer still done"];
