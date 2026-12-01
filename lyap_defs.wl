(* ::Package:: *)
(* Shared numerics for the chaos analysis (load after crowd_v5_core.wl).
   seg  : integrates any system f[v, s] from s0 to s1 with NDSolve, checks that the end time was reached,
          retries once with explicit RK5, and counts retries/failures (nRetry, nFail).
          Tolerances are SIMULATION parameters, kept in $segOpts so that they can be refined in numerics_check.wls.
   lyap : largest Lyapunov exponent by the renormalised two-trajectory method (Benettin et al. 1980) with a batch-means standard error. *)
$segOpts = {PrecisionGoal -> 10, AccuracyGoal -> 12, MaxStepSize -> 0.02};
nFail = 0; nRetry = 0;
seg[f_, ic_, s0_, s1_] := Module[{n = Length[ic], v, z, so, try},
   v = Table[z[i][s], {i, n}];
   try[opts___] := Quiet@Check[NDSolve[Join[Thread[D[v, s] == f[v, s]], Thread[(v /. s -> s0) == ic]], Table[z[i], {i, n}], {s, s0, s1},
       Sequence @@ $segOpts, MaxSteps -> 10^7, opts][[1]], $Failed];
   so = try[];
   If[so === $Failed || (z[1] /. so)["Domain"][[1, 2]] < s1, nRetry++; so = try[Method -> {"ExplicitRungeKutta", "DifferenceOrder" -> 5}, StartingStepSize -> 10^-4]];
   If[so === $Failed || (z[1] /. so)["Domain"][[1, 2]] < s1, nFail++; Return[$Failed]];
   Table[z[i][s1], {i, n}] /. so];
(* returns <|lambda, se, local (per-segment exponents), q (queue at segment ends), xEnd|> or $Failed *)
lyap[f_, x0_, trans_, dT_, nSeg_, d0_] := Module[{x, y, loc = {}, qs = {}, nb = 10, bm},
   nRetry = 0; nFail = 0;   (* counters are per run *)
   x = seg[f, x0, 0, trans]; If[x === $Failed, Return[$Failed]];
   y = x + d0 Normalize[ConstantArray[1., Length[x0]]];
   Do[Module[{s0 = trans + (j - 1) dT, xn, yn, d}, xn = seg[f, x, s0, s0 + dT]; yn = seg[f, y, s0, s0 + dT];
      If[xn === $Failed || yn === $Failed, Return[$Failed, Module]];
      d = Norm[yn - xn]; AppendTo[loc, Log[d/d0]/dT]; x = xn; y = xn + d0 (yn - xn)/d; AppendTo[qs, x[[1]]]], {j, nSeg}];
   If[Length[loc] < nSeg, Return[$Failed]];
   bm = Mean /@ Partition[loc, Floor[nSeg/nb]];
   <|"lambda" -> Mean[loc], "se" -> StandardDeviation[bm]/Sqrt[Length[bm]], "local" -> loc, "q" -> qs, "xEnd" -> x, "retries" -> nRetry|>];
(* forced, lagged two-exit case used in Section 5: width w (m), surge period per (s), herding k *)
Pof[w_, per_, k_ : -2] := Join[base5, <|"mu" -> 5/(w vd rhoMax), "A" -> 0.8, "m" -> 4, "lag" -> 10/T0, "b" -> 0.1, "kap" -> k rhoMax, "om" -> 2 Pi T0/per|>];
fOf[P_] := Function[{v, s}, rhs2[v, s, P]];
ic0 = {0.001, 0.3, 0.28, 0.001, 0.001, 0, 0, 0, 0};
