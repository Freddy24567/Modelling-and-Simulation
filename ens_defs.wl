(* ::Package:: *)
(* Ensemble definitions for the design study (Model 4). Load after crowd_core.wl.
   One 30-min station scenario: two exits of width w, mean arrivals 5 persons/s pulsed by trains.
   Metrics per run (last 10 min):
     exposure   = person-minutes spent in an approach zone above the crush density (both exits; zone people only)
     queueExp   = person-minutes spent in the upstream queue Q (delay / overload; not counted as crush exposure)
     anyCrush   = some exit exceeds rho_c at some time ("exceeds rho_c")
     persistent = some exit stays above rho_c for at least one full train headway ("persistent crush")
     frac       = largest fraction of the window that one exit spends above rho_c
     qPeak      = largest number of people in the upstream queue during the window
     overload   = queue Q larger by more than half a zone-load than a whole number of headways earlier
                  (same pulse phase, gap >= 300 s), i.e. demand above what the exits pass *)

$simOpts = {};   (* extra NDSolve options (simulation parameters); {} = adaptive defaults; refined in numerics_check.wls *)

draw[] := <|"f" -> RandomReal[{0.8, 1.2}], "rc" -> RandomReal[{6, 8}], "rmax" -> RandomReal[{9, 10}], "c" -> RandomReal[{0.6, 0.9}],
   "Lz" -> RandomReal[{1.5, 3}], "tauK" -> RandomReal[{5, 15}], "tauI" -> RandomReal[{8, 15}], "tauq" -> RandomReal[{2, 10}],
   "b" -> RandomReal[{-0.8, 0.8}], "per" -> RandomReal[{120, 300}], "ic" -> RandomReal[{-0.01, 0.01}, 2]|>;

(* gate = None, or {rhoOn, rhoOff} or {rhoOn, rhoOff, sensor lag in s} (persons m^-2) for density-triggered entry gates *)
(* cap = None, or the largest entry flow allowed into the zone of one exit, in persons per second per metre of exit width *)
runOne[d_, w_, k_, A_, lagS_ : None, Lam0_ : 5, gate_ : None, cap_ : None] := Module[{T, rm, P, sol, smax, per, dt = 0.1, tt, r1, r2, over1, over2, dom, Nz, expo, qq, gap, q1, q2, ic},
   rm = d["rmax"]; T = d["Lz"]/(d["f"] vd);
   P = <|"mu" -> Lam0/(w d["f"] vd rm), "A" -> A, "om" -> 2 Pi T/d["per"], "c" -> d["c"], "th" -> d["rc"]/rm, "n" -> 6,
     "eps" -> d["tauK"]/T, "sq" -> d["tauq"]/T, "kap" -> k rm, "b" -> d["b"], "m" -> 4, "lag" -> If[lagS === None, d["tauI"], lagS]/T, "cap" -> If[cap === None, Infinity, cap/(d["f"] vd rm)]|>;
   smax = 1800/T; per = d["per"]/T;
   ic = Join[{0.001, 0.2, 0.2} + {0, d["ic"][[1]], d["ic"][[2]]}, {0, 0}, ConstantArray[0, 4]];
   sol = Quiet@If[gate === None, sim2[P, ic, smax, Sequence @@ $simOpts], sim2gate[P, ic, smax, gate[[1]]/rm, gate[[2]]/rm, If[Length[gate] > 2, gate[[3]]/T, 0], Sequence @@ $simOpts]];
   dom = (Subscript[x, 2] /. sol)["Domain"][[1, 2]];
   If[dom < smax - 10^-6, Return[$Failed]];
   tt = Range[smax - 600/T, smax, dt];
   r1 = (Subscript[x, 2] /. sol) /@ tt; r2 = (Subscript[x, 3] /. sol) /@ tt;
   qq = Max[0, #] & /@ ((Subscript[x, 1] /. sol) /@ tt);
   over1 = (# >= P["th"]) & /@ r1; over2 = (# >= P["th"]) & /@ r2;
   Nz = d["Lz"] w rm;  (* people in a full zone *)
   expo = Nz (Total[Pick[r1, over1]] + Total[Pick[r2, over2]]) dt T/60;   (* person-minutes above rho_c, zones only *)
   gap = per Ceiling[(300/T)/per];   (* whole number of headways, >= 300 s: compares the same pulse phase *)
   q1 = Subscript[x, 1][smax - gap] /. sol; q2 = Subscript[x, 1][smax] /. sol;
   <|"exposure" -> expo, "queueExp" -> Nz Total[qq] dt T/60, "anyCrush" -> (Or @@ over1 || Or @@ over2),
     "persistent" -> (Max[Length /@ Select[Split[over1], First]~Join~{0}] dt >= per || Max[Length /@ Select[Split[over2], First]~Join~{0}] dt >= per),
     "frac" -> Max[Mean[Boole[over1]], Mean[Boole[over2]]], "overload" -> (q2 > q1 + 0.5), "rhoPeak" -> rm Max[Max[r1], Max[r2]], "qPeak" -> Nz Max[qq]|>];

wilson[kk_, n_] := Module[{p = kk/n, z = 1.96}, {(p + z^2/(2 n) - z Sqrt[p (1 - p)/n + z^2/(4 n^2)])/(1 + z^2/n), (p + z^2/(2 n) + z Sqrt[p (1 - p)/n + z^2/(4 n^2)])/(1 + z^2/n)}];
mcnemar[a_, b_] := Module[{n01 = Count[Transpose[{a, b}], {True, False}], n10 = Count[Transpose[{a, b}], {False, True}]},
   {n01, n10, If[n01 + n10 == 0, 1., 2 Min[0.5, CDF[BinomialDistribution[n01 + n10, 0.5], Min[n01, n10]]]]}];
(* paired bootstrap CI for a difference in mean exposure *)
bootDiff[a_, b_, nb_ : 2000] := Module[{n = Length[a], dd = b - a, bs}, bs = Table[Mean[RandomChoice[dd, n]], {nb}]; {Mean[dd], Quantile[bs, {0.025, 0.975}]}];
(* analytic herding threshold (symmetric state, nominal parameters, mean demand, no pulses, no bias): a deterministic reference, not a risk boundary *)
kcOf[w_, c_ : 0.85, rc_ : 6.5, Lam0_ : 5] := Module[{mu = Lam0/(w vd rhoMax), th = rc/rhoMax, u0, Gf},
   Gf[y_] := y (1 - c y^6/(y^6 + th^6));
   u0 = Quiet@Check[y /. FindRoot[Gf[y] == mu/2, {y, 0.001, 0.54}, Method -> "Brent"], $Failed];
   If[u0 === $Failed, None, (2 (D[Gf[z], z] /. z -> u0)/mu - (-8 u0^7)/Ef[u0])/rhoMax]];
