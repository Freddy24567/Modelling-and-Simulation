(* ::Package:: *)
(* Chaos tests for Model 4 (pulsed arrivals).
   Largest Lyapunov exponent by the renormalised two-trajectory method (Benettin et al. 1980), validated on Lorenz.
   Every run returns its per-segment local exponents, so lambda comes with a batch-means standard error (10 batches);
   a run is called chaotic only if lambda > 3 SE.
   Integration is done one renormalisation segment at a time; a segment that stops early is retried with explicit RK5
   and counted (single long NDSolve runs of this non-smooth system sometimes stop with "step size effectively zero").
   Run:  wolframscript -file chaos_lyapunov.wls      (the longest script: tens of minutes on 8 cores)
   Output: results_chaos.txt, chaos_results.m *)
SetDirectory[DirectoryName[$InputFileName]];
Get["crowd_core.wl"];
logf = "results_chaos.txt"; If[FileExistsQ[logf], DeleteFile[logf]];
say[a__] := Module[{s = OpenAppend[logf]}, WriteString[s, StringJoin[ToString /@ {a}], "\n"]; Close[s]; Print[a]];
Get["lyap_defs.wl"];
lor[{a_, b_, c_}, s_] := {10 (b - a), a (28 - c) - b, a b - 8/3 c};
lz = lyap[lor, {1., 1., 1.}, 20, 1, 1000, 10.^-8];
say["LORENZ lambda (literature 0.906): ", lz["lambda"], " +- ", lz["se"], " (1000 unit-time segments)"];
scale = vd rhoMax; perMin = 60/T0;
SeedRandom[11]; icJ = Table[ic0 + Join[{0}, RandomReal[{-0.05, 0.05}, 2], ConstantArray[0, 6]], {3}];
LaunchKernels[];
With[{dir = Directory[]}, ParallelEvaluate[SetDirectory[dir]; Get["crowd_core.wl"]; Get["lyap_defs.wl"]]];
DistributeDefinitions[icJ, scale];
fmt[r_] := If[r === $Failed, "FAILED", ToString[NumberForm[r["lambda"], 3]] <> " +- " <> ToString[NumberForm[r["se"], 2]] <> " per T (" <>
     ToString[NumberForm[perMin r["lambda"], 3]] <> " +- " <> ToString[NumberForm[perMin r["se"], 2]] <> " per min)" <> If[r["lambda"] > 3 r["se"], " CHAOTIC", If[r["lambda"] < -3 r["se"], " locked", " ~0"]]];
(* 1. main case w = 2.2 m, 30 s surges: four initial conditions; estimator settings varied ONE at a time; controls at the same width *)
cases = Join[
   Table[{"30 s, IC " <> ToString[i], 2.2, 30, Join[{ic0}, icJ][[i]], 500, 25, 10.^-6}, {i, 4}],
   {{"30 s, d0 = 1e-7", 2.2, 30, ic0, 500, 25, 10.^-7}, {"30 s, interval 10 T", 2.2, 30, ic0, 500, 10, 10.^-6},
    {"25 s (control)", 2.2, 25, ic0, 500, 25, 10.^-6}, {"60 s (control)", 2.2, 60, ic0, 500, 25, 10.^-6}}];
nMain = 12000;   (* length of the main runs in T (about 17 h of model time) *)
DistributeDefinitions[nMain];
res = ParallelMap[Function[c, Module[{r = lyap[fOf[Pof[c[[2]], c[[3]]]], c[[4]], c[[5]], c[[6]], Round[nMain/c[[6]]], c[[7]]]}, {c, r, If[AssociationQ[r], r["retries"], "failed"]}]], cases];
Do[say["CASE ", r[[1, 1]], " (w ", r[[1, 2]], " m, transient ", r[[1, 5]], " T, ", Round[nMain/r[[1, 6]]], " x ", r[[1, 6]], " T, d0 = 1e", Round[Log10[r[[1, 7]]]], "): ", fmt[r[[2]]], "; segment retries ", r[[3]]], {r, res}];
lam4 = Select[res[[1 ;; 4, 2]], AssociationQ];
pool = Flatten[lam4[[All, "local"]]];   (* pooled over the initial conditions; SE from 20 batch means *)
poolSE = With[{bm = Mean /@ Partition[pool, Floor[Length[pool]/20]]}, StandardDeviation[bm]/Sqrt[Length[bm]]];
say["CASE summary 30 s: pooled over ", Length[lam4], " initial conditions (", Length[pool], " segments): lambda = ", Round[perMin Mean[pool], 0.001], " +- ", Round[perMin poolSE, 0.001],
  " per min (batch-means SE); individual runs ", Round[perMin lam4[[All, "lambda"]], 0.001], ", of which ", Count[lam4, r_ /; r["lambda"] > 3 r["se"]], " exceed 3 SE on their own; e-folding (Lyapunov) time ", Round[1/(perMin Mean[pool]), 0.1], " min"];
(* 2. scans: coarse over surge period, fine around 30 s, and real headways at the ensemble's k values *)
coarse = {15, 20, 22.5, 25, 27.5, 35, 40, 50, 60, 90, 120, 180, 240, 300};
fine = Range[28, 33, 0.25];
head = Flatten[Table[{k, per}, {k, {-1, 0, 0.5}}, {per, {120, 180, 240, 300}}], 1];
jobs = Join[{"coarse", -2, #} & /@ coarse, {"fine", -2, #} & /@ fine, {"headway", #[[1]], #[[2]]} & /@ head];
scan = ParallelMap[Function[j, {j, lyap[fOf[Pof[2.2, j[[3]], j[[2]]]], ic0, 500, 25, 100, 10.^-6]}], jobs];
over[r_] := If[AssociationQ[r], r["q"][[-1]] > r["q"][[50]] + 0.5, None];   (* rough flag only: segment ends are not phase-matched to the pulses *)
Do[If[MemberQ[{"coarse", "fine"}, r[[1, 1]]], say["SCAN ", r[[1, 1]], " k = ", r[[1, 2]], ", period ", r[[1, 3]], " s: ", fmt[r[[2]]], If[TrueQ[over[r[[2]]]], " (queue still growing, rough flag)", ""]]], {r, scan}];
Do[If[r[[1, 1]] == "headway", say["HEADWAY k = ", r[[1, 2]], ", period ", r[[1, 3]], " s: ", fmt[r[[2]]], If[TrueQ[over[r[[2]]]], " (queue still growing, rough flag)", ""]]], {r, scan}];
(* 3. unforced period at the chaos parameters (A = 0) *)
Module[{P = Join[Pof[2.2, 30], <|"A" -> 0|>], so, tt, r1, pk},
  so = sim2[P, ic0, 600, PrecisionGoal -> 10, AccuracyGoal -> 12, MaxStepSize -> 0.02];
  tt = Range[400, 600, 0.01]; r1 = (Subscript[x, 2] /. so) /@ tt;
  pk = tt[[Select[Range[2, Length[r1] - 1], r1[[#]] > r1[[# - 1]] && r1[[#]] > r1[[# + 1]] &]]];
  say["UNFORCED (A = 0) at w = 2.2 m, k = -2, lag 10 s, c = 0.85, b = 0.1: ", If[Length[pk] > 2, "limit cycle, period " <> ToString[NumberForm[T0 Mean[Differences[pk]], 3]] <> " s, rho1 range " <> ToString[Round[rhoMax MinMax[r1], 0.01]], "no oscillation; rho1 -> " <> ToString[rhoMax Last[r1]]]]];
(* 4. initial-condition ensemble: 100 starts within 1e-6 of a point on the attractor; spread of rho1 at each surge *)
spreadRun[per_] := Module[{P = Pof[2.2, per], Tf = per/T0, f, nT, x0, starts, traj},
   f = fOf[P]; nT = Ceiling[500/Tf]; x0 = seg[f, ic0, 0, nT Tf];
   SeedRandom[3]; starts = Table[x0 + Join[{0}, RandomReal[{-10^-6, 10^-6}, 2], ConstantArray[0, 6]], {100}];
   traj = ParallelMap[Function[st, Module[{xx = st, out = {}}, Do[xx = seg[f, xx, (nT + j - 1) Tf, (nT + j) Tf]; If[xx === $Failed, Break[]]; AppendTo[out, rhoMax xx[[2]]], {j, Ceiling[7200/per]}]; out]], starts];
   traj = Select[traj, Length[#] == Ceiling[7200/per] &];
   {per, Length[traj], Table[{j per/60, StandardDeviation[traj[[All, j]]]}, {j, Ceiling[7200/per]}]}];
DistributeDefinitions[spreadRun];
spread = spreadRun /@ {30, 25, 60};
Do[say["SPREAD ", s[[1]], " s surges: ", s[[2]], " runs; log10 SD of rho1 across runs at 0.5, 30, 60, 120 min: ",
   Round[Log10[Interpolation[s[[3]], InterpolationOrder -> 1] /@ {s[[3, 1, 1]], 30, 60, 120}], 0.1]], {s, spread}];
(* 5. prediction horizon vs initial error (30 s surges): time until two runs started d0 apart differ by 0.01 in scaled state
      (about 0.1 persons m^-2), sampled once per surge; 12 random directions per d0; slope of horizon vs log10(d0) gives lambda = ln 10 / slope *)
horizonRun[per_, d0s_, nBase_, nDir_, tol_, maxPer_] := Module[{P = Pof[2.2, per], Tf = per/T0, f, nT, x0, bases, refs, jobs},
   f = fOf[P]; nT = Ceiling[500/Tf]; x0 = seg[f, ic0, 0, nT Tf];
   (* base points on the attractor, 150 surges apart; one reference orbit per base point *)
   bases = NestList[Function[xb, Fold[Function[{xx, j}, seg[f, xx, (nT + j - 1) Tf, (nT + j) Tf]], xb, Range[150]]], x0, nBase - 1];
   refs = ParallelTable[FoldList[Function[{xx, j}, seg[f, xx, (nT + j - 1) Tf, (nT + j) Tf]], bases[[b]], Range[maxPer]], {b, nBase}];
   SeedRandom[5]; jobs = Flatten[Table[{d0, b, d0 Normalize[RandomVariate[NormalDistribution[], 9]]}, {d0, d0s}, {b, nBase}, {nDir}], 2];
   ParallelMap[Function[jb, Module[{xx = bases[[jb[[2]]]] + jb[[3]], h = Missing[]},
       Do[xx = seg[f, xx, (nT + j - 1) Tf, (nT + j) Tf]; If[xx === $Failed, Break[]]; If[Norm[xx - refs[[jb[[2]], j + 1]]] > tol, h = j per/60.; Break[]], {j, maxPer}]; {jb[[1]], h}]], jobs]];
DistributeDefinitions[horizonRun];
d0s = 10.^Range[-9, -4];
hz = horizonRun[30, d0s, 4, 6, 0.01, 800];   (* 4 base points x 6 directions = 24 runs per initial error *)
hzMed = Table[{Log10[d0], Median[Cases[Select[hz, #[[1]] == d0 &][[All, 2]], _?NumericQ]], Count[Select[hz, #[[1]] == d0 &][[All, 2]], _?NumericQ]}, {d0, d0s}];
hzFit = LinearModelFit[{Log10[#[[1]]], #[[2]]} & /@ Select[hz, NumericQ[#[[2]]] &], x, x];   (* fitted to all runs, not to the medians *)
hzCI = hzFit["ParameterConfidenceIntervals"][[2]];
say["HORIZON 30 s surges (state difference > 0.01 in scaled units, about 0.1 persons m^-2; 4 base points x 6 directions): {log10 d0, median horizon min, runs reaching it} = ", Round[hzMed, 0.1]];
say["HORIZON fit to all runs: each factor of 10 in initial precision buys ", Round[-hzFit["BestFitParameters"][[2]], 0.1], " min (95% CI ", Round[-Reverse[hzCI], 0.1],
  "); lambda = ln10/slope = ", Round[Log[10]/(-hzFit["BestFitParameters"][[2]]), 0.001], " per min (CI ", Round[Log[10]/(-hzCI), 0.001], "); renormalisation method: ", Round[perMin Mean[pool], 0.001], " +- ", Round[perMin poolSE, 0.001]];
Export["chaos_results.m", <|"lorenz" -> lz["lambda"], "cases" -> res, "scan" -> ({#[[1]], If[AssociationQ[#[[2]]], KeyDrop[#[[2]], "xEnd"], $Failed]} & /@ scan), "spread" -> spread, "horizon" -> hz, "horizonMed" -> hzMed, "horizonFit" -> hzFit["BestFitParameters"], "horizonCI" -> hzCI, "pooled" -> {perMin Mean[pool], perMin poolSE}, "T0" -> T0|>];
say["done"];
