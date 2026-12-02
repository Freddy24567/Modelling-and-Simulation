(* ::Package:: *)
(* Redraw Fig 8 from the saved intervention results (int_results.m) without re-running the ensemble. *)
SetDirectory[DirectoryName[$InputFileName]];
ir = Import["int_results.m"];
{ks, short, means, delayS, diffs, overN} = ir /@ {"ks", "short", "means", "delayS", "diffs", "overN"};
nOpt = Length[short];
Get["fig8_plot.wl"];
Print["fig8 redrawn"];
