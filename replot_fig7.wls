(* ::Package:: *)
(* Redraw Fig 7 from the saved ensemble results (ens_results.m) without re-running the 32,400 simulations. *)
SetDirectory[DirectoryName[$InputFileName]];
er = Import["ens_results.m"];
{ks, ws, pAny, pPers, pFailL, fA, fP, fL} = er /@ {"ks", "ws", "pAny", "pPers", "pFailL", "fA", "fP", "fL"};
Get["fig7_plot.wl"];
Print["fig7 redrawn"];
