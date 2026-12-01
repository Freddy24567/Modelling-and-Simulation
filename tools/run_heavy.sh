#!/bin/zsh
# Recompute the long results in order (of the order of an hour on 8 cores)
cd "${0:A:h}/.."
W=/Applications/Wolfram.app/Contents/MacOS/wolframscript
for f in chaos_lyapunov.wls make_figures_ens.wls ens_interventions.wls; do
  echo "== $f $(date +%H:%M:%S)"; $W -file $f > tools/run_${f%.wls}.out 2>&1; echo "   exit $? $(date +%H:%M:%S)"
done
