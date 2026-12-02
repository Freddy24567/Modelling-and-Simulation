(* ::Package:: *)
(* Numerical-method checks (simulation parameters, not system parameters).
   1. Fixed-step Euler and RK4 against the adaptive solver on the Model 3 limit cycle: how large can the step be?
   2. Ensemble outcomes under much tighter solver tolerances.
   3. Lyapunov exponent under tighter tolerances.
   4. People balance: arrivals - departures - change in the number of people held, over a 30-min run.
   Output: results_numerics.txt *)
SetDirectory[DirectoryName[$InputFileName]];
Get["crowd_core.wl"]; Get["ens_defs.wl"]; Get["lyap_defs.wl"];
log = OpenWrite["results_numerics.txt"];
say[args__] := (WriteString[log, StringJoin[ToString /@ {args}], "\n"]; Print[args]);
scale = vd rhoMax;
(* 1. step-size test on the unforced anti-phase cycle (c = 0, k = -2, m = 4, lag 10 s, 1.2 persons m^-1 s^-1 per exit) *)
Pc = Join[nominal, <|"mu" -> 2.4/scale, "c" -> 0, "m" -> 4, "kap" -> -2 rhoMax, "lag" -> 10/T0|>];
icC = {0.001, 0.3, 0.25, 0, 0, 0, 0, 0, 0};
(* period and amplitude are measured on the SOLVER GRID (not on the interpolant between steps) over the last 100 T *)
cyc[opts___] := Module[{so = Quiet@Check[sim2[Pc, icC, 400, opts], $Failed], g, r, mid, cr},
   If[so === $Failed || (Subscript[x, 2] /. so)["Domain"][[1, 2]] < 400, Return[{"diverged", "-"}]];
   g = Select[Flatten[(Subscript[x, 2] /. so)["Grid"]], # >= 300 &]; r = rhoMax (Subscript[x, 2] /. so) /@ g;
   If[! VectorQ[r, NumericQ] || Max[Abs[r]] > 100, Return[{"diverged", "-"}]];
   If[Max[r] - Min[r] < 10^-4, Return[{"steady state at " <> ToString[Round[Mean[r], 0.01]], 0.}]];
   mid = Mean[r]; cr = Table[If[r[[i]] < mid <= r[[i + 1]], g[[i]] + (g[[i + 1]] - g[[i]]) (mid - r[[i]])/(r[[i + 1]] - r[[i]]), Nothing], {i, Length[r] - 1}];   (* upward crossings of the mean *)
   {If[Length[cr] > 2, Round[T0 Mean[Differences[cr]], 0.01], "no cycle"], Round[Max[r] - Min[r], 0.001]}];
ref = cyc[PrecisionGoal -> 10, AccuracyGoal -> 12, MaxStepSize -> 0.01];
say["STEP reference (adaptive, PrecisionGoal 10): period ", ref[[1]], " s, amplitude ", ref[[2]], " persons m^-2; default NDSolve: ", cyc[]];
say["STEP timescales: T = ", Round[T0, 0.01], " s; one lag stage = ", 10./4, " s = ", Round[10/4/T0, 0.01], " T"];
Do[say["STEP dt = ", dt, " T (", Round[dt T0, 0.01], " s): RK4 {period s, amplitude} = ", cyc[Method -> {"FixedStep", Method -> {"ExplicitRungeKutta", "DifferenceOrder" -> 4}}, StartingStepSize -> dt, MaxStepFraction -> 1],
   "; Euler = ", cyc[Method -> {"FixedStep", Method -> "ExplicitEuler"}, StartingStepSize -> dt, MaxStepFraction -> 1]], {dt, {1., 0.5, 0.25, 0.1, 0.05, 0.02, 0.01}}];
(* 2. ensemble under tight tolerances *)
LaunchKernels[];
With[{dir = Directory[]}, ParallelEvaluate[SetDirectory[dir]; Get["crowd_core.wl"]; Get["ens_defs.wl"]; Get["lyap_defs.wl"]]];
SeedRandom[2026]; Ds = Table[draw[], {200}]; DistributeDefinitions[Ds];
tight = {PrecisionGoal -> 10, AccuracyGoal -> 10, MaxStepSize -> 0.05};
Do[Module[{a, b, ok},
   ParallelEvaluate[$simOpts = {}]; a = ParallelTable[runOne[Ds[[i]], c[[2]], c[[1]], 0.8, None, 5, None, c[[3]]], {i, 200}];
   With[{t = tight}, ParallelEvaluate[$simOpts = t]]; b = ParallelTable[runOne[Ds[[i]], c[[2]], c[[1]], 0.8, None, 5, None, c[[3]]], {i, 200}];
   ok = Flatten[Position[Transpose[{a, b}], {_Association, _Association}, {1}]];
   say["TOL ensemble k = ", c[[1]], ", w = ", c[[2]], " m", If[c[[3]] === None, "", ", with the entry-flow limiter (a Min in the right-hand side) at " <> ToString[c[[3]]]], " (", Length[ok], " draws; default vs PrecisionGoal 10, MaxStepSize 0.05 T): 'exceeds' flags differing ",
    Count[Transpose[{a[[ok, Key["anyCrush"]]], b[[ok, Key["anyCrush"]]]}], {x_, y_} /; x =!= y], ", 'persistent crush' flags differing ",
    Count[Transpose[{a[[ok, Key["persistent"]]], b[[ok, Key["persistent"]]]}], {x_, y_} /; x =!= y],
    "; mean exposure ", Round[Mean[a[[ok, Key["exposure"]]]], 0.01], " vs ", Round[Mean[b[[ok, Key["exposure"]]]], 0.01], " person-min; largest single-draw difference ",
    Round[Max[Abs[a[[ok, Key["exposure"]]] - b[[ok, Key["exposure"]]]]], 0.01],
    "; largest difference in queue person-min ", Round[Max[Abs[a[[ok, Key["queueExp"]]] - b[[ok, Key["queueExp"]]]]], 0.01], ", in peak density ", Round[Max[Abs[a[[ok, Key["rhoPeak"]]] - b[[ok, Key["rhoPeak"]]]]], 0.001]]],
  {c, {{-0.5, 2.2, None}, {0.25, 2.5, None}, {0, 2.8, None}, {0.25, 2.5, 1.2}}}];
ParallelEvaluate[$simOpts = {}];
(* 3. Lyapunov exponent under tighter tolerances (30 s surges, w = 2.2 m) *)
perMin = 60/T0;
lamT = ParallelMap[Function[o, Block[{$segOpts = o}, lyap[fOf[Pof[2.2, 30]], ic0, 500, 25, 160, 10.^-6]]],
   {{PrecisionGoal -> 10, AccuracyGoal -> 12, MaxStepSize -> 0.02}, {PrecisionGoal -> 12, AccuracyGoal -> 14, MaxStepSize -> 0.01}, {PrecisionGoal -> 8, AccuracyGoal -> 10, MaxStepSize -> 0.05}}];
MapThread[say["TOL lambda at 30 s, ", #1, ": ", If[AssociationQ[#2], ToString[Round[perMin #2["lambda"], 0.001]] <> " +- " <> ToString[Round[perMin #2["se"], 0.001]] <> " per min", "failed"]] &,
  {{"standard (PrecisionGoal 10, max step 0.02 T)", "tighter (PrecisionGoal 12, max step 0.01 T)", "looser (PrecisionGoal 8, max step 0.05 T)"}, lamT}];
(* 4. people balance (an invariant of the model): d(q + u1 + u2)/ds = mu(s) - outflow, so arrivals - departures - change in people held must vanish *)
Do[Module[{P = Join[nominal, <|"mu" -> 5/(2.5 scale), "A" -> 0.8, "om" -> 2 Pi T0/180, "m" -> 4, "lag" -> 10/T0, "kap" -> kk rhoMax, "b" -> 0.2|>], v = vars2[4], o, so, smax = 1800/T0, in, held, Nz = Lz0 2.5 rhoMax, resid},
   so = NDSolve[Join[Thread[D[v, s] == rhs2[v, s, P]], Thread[(v /. s -> 0) == {0.001, 0.2, 0.2, 0, 0, 0, 0, 0, 0}],
       {o'[s] == pos[v[[2]]] (1 - P["c"] v[[4]]) + pos[v[[3]]] (1 - P["c"] v[[5]]), o[0] == 0}], Join[Table[Subscript[x, i], {i, 9}], {o}], {s, 0, smax}, MaxSteps -> 10^7][[1]];
   in = NIntegrate[P["mu"] (1 + P["A"] Sin[P["om"] s]), {s, 0, smax}];
   held[t_] := (Subscript[x, 1][t] + Subscript[x, 2][t] + Subscript[x, 3][t]) /. so;
   resid = Nz ((in - (o[smax] /. so)) - (held[smax] - held[0]));
   say["BALANCE k = ", kk, ", w = 2.5 m, 180 s headway, 30 min, default tolerances: arrivals ", Round[Nz in], " persons, departures ", Round[Nz o[smax] /. so], ", change in people held ", Round[Nz (held[smax] - held[0]), 0.1],
    "; residual ", ToString[CForm[N[Round[resid, 10.^-5]]]], " persons (", ToString[CForm[N[Round[Abs[resid]/(Nz in), 10.^-9]]]], " of throughput)"]], {kk, {0, 0.5}}];
Close[log]; Print["done numerics"];
