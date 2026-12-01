(* ::Package:: *)
(* Crowd crushes at exits: model v5 core definitions.
   Changes from v4 (after review, 2026-11-27):
   - people are conserved: arrivals that cannot enter a full zone wait in an upstream queue Q
   - exit flow is linear in density, J = v_d rho (the Nicolas 2017 data identify only this slope)
   - scaling by close-packing density rho_max, so u = rho/rho_max lies in [0, 1]

   Dimensional model (two exits i = 1, 2; zone area A_z = L_z w in front of each exit):
     dQ/dt     = Lam(t) - F1 - F2
     F_i       = p_i (Lam(t) + Q/tau_q) E(rho_i)                 entry into zone i
     A_z drho_i/dt = F_i - w v_d rho_i (1 - c K_i)               exit outflow, reduced by blockage
     tau_K dK_i/dt = S(rho_i) - K_i                              falls/blockage above crush density
     p_1 = sigma(k y + b), y = lagged (rho_1 - rho_2) via an m-stage chain of mean tau
   Scales: N_max = A_z rho_max, T = L_z/v_d, u = rho/rho_max, q = Q/N_max,
           mu = Lam/(w v_d rho_max) (demand / one exit's maximum flow), th = rho_c/rho_max,
           eps = tau_K/T, sq = tau_q/T, kap = k rho_max, lag = tau/T
   Non-dimensional:
     q'   = mu(s) - f1 - f2,   f_i = p_i (mu(s) + q/sq) E(u_i)
     u_i' = f_i - u_i (1 - c K_i)
     eps K_i' = S(u_i) - K_i
   E(u) = 1 - u^8 (entry blocked only near close packing), S(u) = u^n/(u^n + th^n), n = 6. *)

sig[z_] := 1/(1 + Exp[-z]);
pos[x_] := Max[x, 0];
vd = 0.402;          (* m/s, slope of Nicolas et al. 2017 Table 1 fit through origin *)
rhoMax = 9.5;        (* persons m^-2, close packing *)
Lz0 = 2.0;           (* m, approach-zone depth (lumping choice) *)
T0 = Lz0/vd;         (* s, characteristic time *)
Ef[u_] := Max[0, 1 - pos[u]^8];
Sf[u_, th_, n_ : 6] := pos[u]^n/(pos[u]^n + th^n);

(* nominal parameters (illustrative point inside the assumed ranges) *)
base5 = <|"mu" -> 0.5, "A" -> 0, "om" -> 1, "c" -> 0.85, "th" -> 6.5/rhoMax, "n" -> 6,
   "eps" -> 10/T0, "sq" -> 5/T0, "kap" -> 0, "b" -> 0, "m" -> 0, "lag" -> 1|>;

(* single exit (Models 1-2): state {q, u, K} *)
rhs1[{q_, u_, kb_}, s_, P_] := Module[{mu = P["mu"] (1 + P["A"] Sin[P["om"] s]), f},
   f = (mu + pos[q]/P["sq"]) Ef[u];
   {mu - f, f - pos[u] (1 - P["c"] kb), (Sf[u, P["th"], P["n"]] - kb)/P["eps"]}];

(* two exits (Models 3-4): state {q, u1, u2, K1, K2, y1..ym}; optional gates {g1, g2} in {0, 1} multiply the entry flows *)
rhs2[st_List, s_, P_, gates_ : {1, 1}] := Module[{m = P["m"], mu = P["mu"] (1 + P["A"] Sin[P["om"] s]), q, u1, u2, K1, K2, y, p, inflow, f1, f2},
   {q, u1, u2, K1, K2} = st[[1 ;; 5]];
   y = If[m == 0, u1 - u2, st[[-1]]];
   p = sig[P["kap"] y + P["b"]];
   inflow = mu + pos[q]/P["sq"];
   f1 = Min[gates[[1]] p inflow Ef[u1], Lookup[P, "cap", Infinity]]; f2 = Min[gates[[2]] (1 - p) inflow Ef[u2], Lookup[P, "cap", Infinity]];   (* optional entry-flow cap per exit *)
   Join[{mu - f1 - f2, f1 - pos[u1] (1 - P["c"] K1), f2 - pos[u2] (1 - P["c"] K2),
     (Sf[u1, P["th"], P["n"]] - K1)/P["eps"], (Sf[u2, P["th"], P["n"]] - K2)/P["eps"]},
    If[m == 0, {}, Join[{(u1 - u2 - st[[6]])/(P["lag"]/m)}, Table[(st[[i - 1]] - st[[i]])/(P["lag"]/m), {i, 7, m + 5}]]]]];

vars2[m_] := Table[Subscript[x, i][s], {i, m + 5}];
sim2[P_, ic_, smax_, opts___] := NDSolve[Join[Thread[D[vars2[P["m"]], s] == rhs2[vars2[P["m"]], s, P]],
     Thread[(vars2[P["m"]] /. s -> 0) == ic]], Table[Subscript[x, i], {i, P["m"] + 5}], {s, 0, smax}, MaxSteps -> 10^7, opts][[1]];
sim1[P_, ic_, smax_] := NDSolve[{q'[s] == rhs1[{q[s], u[s], kb[s]}, s, P][[1]], u'[s] == rhs1[{q[s], u[s], kb[s]}, s, P][[2]],
     kb'[s] == rhs1[{q[s], u[s], kb[s]}, s, P][[3]], q[0] == ic[[1]], u[0] == ic[[2]], kb[0] == ic[[3]]}, {q, u, kb}, {s, 0, smax}, MaxSteps -> 10^7][[1]];

(* density-triggered entry gates (closed-loop control, located exactly with WhenEvent):
   the gate of exit i closes when the SENSED density z_i rises above uOn and reopens when it falls below uOff;
   held people stay in the queue. The sensor is a first-order lag, z_i' = (u_i - z_i)/tauS (tauS in units of T; tauS = 0: ideal sensor) *)
sim2gate[P_, ic_, smax_, uOn_, uOff_, tauS_ : 0, opts___] := Module[{v = vars2[P["m"]], g1, g2, z1, z2, sens, sensEq},
   {sens, sensEq} = If[tauS > 0,
     {{z1[s], z2[s]}, {z1'[s] == (Subscript[x, 2][s] - z1[s])/tauS, z2'[s] == (Subscript[x, 3][s] - z2[s])/tauS, z1[0] == ic[[2]], z2[0] == ic[[3]]}},
     {{Subscript[x, 2][s], Subscript[x, 3][s]}, {}}];
   With[{s1 = sens[[1]], s2 = sens[[2]]},   (* WhenEvent holds its arguments, so the sensed quantities are injected *)
    NDSolve[Join[Thread[D[v, s] == rhs2[v, s, P, {g1[s], g2[s]}]], Thread[(v /. s -> 0) == ic], {g1[0] == 1, g2[0] == 1}, sensEq,
       {WhenEvent[s1 > uOn, g1[s] -> 0], WhenEvent[s1 < uOff, g1[s] -> 1], WhenEvent[s2 > uOn, g2[s] -> 0], WhenEvent[s2 < uOff, g2[s] -> 1]}],
      Join[Table[Subscript[x, i], {i, P["m"] + 5}], {g1, g2}], {s, 0, smax}, DiscreteVariables -> {g1, g2}, MaxSteps -> 10^7, opts][[1]]]];
