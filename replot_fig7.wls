(* ::Package:: *)
(* Redraw Fig 7 from the saved ensemble results (ens_results.m) without re-running the ensemble. *)
SetDirectory[DirectoryName[$InputFileName]];
er = Import["ens_results.m"];
{ks, ws, pAny, pPers, pFailL, fA, fP, fL, rank} = er /@ {"ks", "ws", "pAny", "pPers", "pFailL", "fA", "fP", "fL", "rank"};
Get["fig7_plot.wl"];
Print["fig7 redrawn"];
