(* ::Package:: *)
(* Ensemble risk maps over exit width and herding strength (Model 4). Independent of the other scripts.
   Output: figures/fig07_risk_maps.png, results_ens.txt, ens_results.m (interventions: ens_interventions.wls) *)
SetDirectory[DirectoryName[$InputFileName]];
Get["crowd_core.wl"]; Get["ens_defs.wl"];
LaunchKernels[];
With[{dir = Directory[]}, ParallelEvaluate[SetDirectory[dir]; Get["crowd_core.wl"]; Get["ens_defs.wl"]]];
log = OpenWrite["results_ens.txt"];
say[args__] := (WriteString[log, StringJoin[ToString /@ {args}], "\n"]; Print[args]);
style = {Frame -> True, FrameStyle -> Directive[Black, 12], LabelStyle -> Directive[Black, 12]};
pct[p_] := ToString[NumberForm[100 p, {3, 1}]] <> "%";
SeedRandom[2026]; nD = 200; Ds = Table[draw[], {nD}];
DistributeDefinitions[Ds];
say["ENS scenario: two exits, mean arrivals 5 persons/s, train pulses A = 0.8, headway 120-300 s, 30 min run, metrics over last 10 min; ", nD, " draws of 10 parameters plus a small random initial asymmetry; common random numbers across designs"];

(* ===== grid over herding k (evenly spaced) and width w ===== *)
ks = Range[-1, 1, 0.25]; ws = {1.4, 1.6, 1.8, 2.0, 2.2, 2.5, 2.8, 3.0, 3.2, 3.6};
grid = Table[ParallelTable[runOne[Ds[[i]], w, k, 0.8], {i, nD}], {k, ks}, {w, ws}];
nFail = Count[Flatten[grid], $Failed]; say["ENS integration failures: ", nFail];
(* which uncertain parameter drives the outcome? Spearman rank correlation of crush exposure with each sampled parameter, at w = 2.5 m *)
rankKeys = {"f", "rc", "rmax", "c", "Lz", "tauK", "tauI", "tauq", "b", "per"};
rankAt[kk_] := Module[{cell = grid[[FirstPosition[ks, _?(# == kk &)][[1]], FirstPosition[ws, 2.5][[1]]]], ok}, ok = Flatten[Position[cell, _Association, {1}]];
   Table[key -> SpearmanRho[If[key === "b", Abs[#[key]], #[key]] & /@ Ds[[ok]], cell[[ok, Key["exposure"]]]], {key, rankKeys}]];
rank = Table[kk -> rankAt[kk], {kk, {0, 0.25}}];
Do[say["RANK k = ", r[[1]], ", w = 2.5 m: Spearman correlation of crush exposure with each sampled parameter (|b| for the bias): ", SortBy[MapAt[Round[#, 0.01] &, r[[2]], {All, 2}], -Abs[#[[2]]] &]], {r, rank}];
grid = Map[DeleteCases[#, $Failed] &, grid, {2}];
cnt[key_] := Map[Count[#[[All, Key[key]]], True] &, grid, {2}];
nn = Map[Length, grid, {2}];
pAny = N[cnt["anyCrush"]/nn]; pPers = N[cnt["persistent"]/nn]; pOver = N[cnt["overload"]/nn];
eMean = Map[Mean[#[[All, Key["exposure"]]]] &, grid, {2}]; qMean = Map[Mean[#[[All, Key["queueExp"]]]] &, grid, {2}];
Do[say["ENS k = ", ks[[a]], ": ", Table[{ws[[b]], "P(exceeds rho_c)" -> Round[pAny[[a, b]], 0.001], "CI" -> Round[wilson[cnt["anyCrush"][[a, b]], nn[[a, b]]], 0.01],
     "P(persistent)" -> Round[pPers[[a, b]], 0.001], "CI" -> Round[wilson[cnt["persistent"][[a, b]], nn[[a, b]]], 0.01],
     "zone person-min above rho_c" -> Round[eMean[[a, b]], 0.1], "queue person-min" -> Round[qMean[[a, b]], 0.1], "P(overload)" -> Round[pOver[[a, b]], 0.01]}, {b, Length[ws]}]], {a, Length[ks]}];
kcw = Table[{w, kcOf[w]}, {w, ws}];
say["ENS deterministic reference: pitchfork threshold k_c(w) at mean demand, nominal parameters, no pulses, b = 0 (not a risk boundary): ", kcw];
(* safe frontier: narrowest width from which EVERY wider tested width has a 95% Wilson upper bound below 5% *)
frontier[key_] := Table[Module[{ok = Table[wilson[cnt[key][[a, b]], nn[[a, b]]][[2]] < 0.05, {b, Length[ws]}], j},
     j = SelectFirst[Range[Length[ws]], AllTrue[ok[[# ;;]], TrueQ] &, None]; {ks[[a]], If[j === None, None, ws[[j]]]}], {a, Length[ks]}];
fA = frontier["anyCrush"]; fP = frontier["persistent"];
say["ENS safe frontier (all wider widths have upper 95% bound < 5%), exceeds rho_c: ", fA];
say["ENS safe frontier, persistent crush: ", fP];
(* a station sized to Network Rail's normal-operation flows: 50 and 40 persons per metre per minute are 3.0 m and 3.75 m per exit at 5 persons/s *)
Do[Module[{b = FirstPosition[ws, wB][[1]]}, say["BENCH w = ", wB, " m per exit (mean demand ", Round[150/wB, 0.1], " persons per m per min): draws exceeding rho_c by k ", cnt["anyCrush"][[All, b]], "; persistent crushes by k ", cnt["persistent"][[All, b]], " (of ", nD, ")"]], {wB, {3.0, 3.6}}];
say["ENS note: with 200 draws the upper bound is below 5% only if at most 3 draws are positive; probabilities are over the assumed parameter ranges, not real-world frequencies"];

(* ===== same grid with an entry-flow limiter (cap per metre of exit); failure = an exit exceeds rho_c OR the queue grows without bound ===== *)
capDes = 1.2;
gridL = Table[DeleteCases[ParallelTable[runOne[Ds[[i]], w, k, 0.8, None, 5, None, capDes], {i, nD}], $Failed], {k, ks}, {w, ws}];
cntL[key_] := Map[Count[#[[All, Key[key]]], True] &, gridL, {2}]; nnL = Map[Length, gridL, {2}];
cntFail = Map[Count[#, r_ /; r["anyCrush"] || r["overload"]] &, gridL, {2}];
pFailL = N[cntFail/nnL];
fL = Table[Module[{ok = Table[wilson[cntFail[[a, b]], nnL[[a, b]]][[2]] < 0.05, {b, Length[ws]}], j},
     j = SelectFirst[Range[Length[ws]], AllTrue[ok[[# ;;]], TrueQ] &, None]; {ks[[a]], If[j === None, None, ws[[j]]]}], {a, Length[ks]}];
say["ENS limiter (entry flow capped at ", capDes, " persons m^-1 s^-1 per metre of exit): draws exceeding rho_c over the whole grid ", Total[Flatten[cntL["anyCrush"]]], " of ", Total[Flatten[nnL]],
  "; P(queue overload) by width (same for every k: ", Union[Round[N[cntL["overload"]/nnL], 0.001]] // Length, " distinct rows): ", Thread[ws -> Round[N[cntL["overload"]/nnL][[5]], 0.01]],
  "; highest zone density ", Round[Max[Map[Max[#[[All, Key["rhoPeak"]]]] &, gridL, {2}]], 0.01]];
say["ENS safe frontier with limiter (no exceedance and no overload): ", fL, "; queue stable needs 2 w cap > 5, i.e. w > ", 5/(2 capDes), " m"];

(* ===== Fig 7: risk maps with safe frontier (drawing code shared with replot_fig7.wls) ===== *)
Get["fig7_plot.wl"];

Export["ens_results.m", <|"ks" -> ks, "ws" -> ws, "pAny" -> pAny, "pPers" -> pPers, "eMean" -> eMean, "qMean" -> qMean, "pOver" -> pOver, "kcw" -> kcw, "fA" -> fA, "fP" -> fP, "cntAny" -> cnt["anyCrush"], "cntPers" -> cnt["persistent"], "n" -> nn, "pFailL" -> pFailL, "fL" -> fL, "capDes" -> capDes, "rank" -> rank|>];
Close[log]; Print["done ens grid"];
