#!/bin/bash
# The second check of 22 December 2026. Usage: second_check/run.sh <package folder "Data">   after code/run_all.sh has finished.
# About 9 minutes. The package is not changed: the test with the stored solutions wiped works on a temporary copy.
set -e -o pipefail
cd "$(dirname "$0")/.."; export BLD="$PWD" REF="$(cd "$1" && pwd)" STANDIN_SHEETS="$PWD/out/sheets" OUTX="$(mktemp -d)"
o() { code/oct.sh --eval "warning('off','all'); addpath('$BLD/standins'); source('$BLD/second_check/$1.m');" 2>&1 | grep .; }
echo "== stand-ins on problems with a known solution"; o known_solutions_fmincon; o known_solutions_lsqnonlin
echo "== sheets and curve fit"; code/oct.sh --eval "addpath('$BLD/standins'); source('$BLD/second_check/sheets.m');" 2>&1; python3 -I second_check/sheets_and_curve.py "$REF" "$OUTX" "$BLD"
echo "== steady state by SciPy"; python3 -I second_check/steady_state_scipy.py "$REF"
echo "== Jacobian"; o jacobian_fourth_order
echo "== comparison with own readers"; python3 -I second_check/compare_again.py "$REF" "$BLD"
echo "== text numbers in every stored solution"; o text_numbers
echo "== other starting paths"; o other_starts
echo "== both passes with the stored solutions wiped"
d="$(mktemp -d)"; cp -Rp "$REF" "$d/package"; python3 -I second_check/wipe_stored_solutions.py "$d/package"
for m in 0 1; do DRV_PACKAGE="$d/package" code/oct.sh code/run_530.m $m "$d/pass$((m+1)).mat" > "$d/$m.log" 2>&1; done
python3 -I - "$d" <<'P'
import sys,numpy as np,scipy.io as io
for p in ('pass1','pass2'):
    a,b=io.loadmat(sys.argv[1]+f'/{p}.mat',squeeze_me=True),io.loadmat(f'out/{p}.mat',squeeze_me=True)
    print(p,'against the run on file, largest difference: series %.1e, solution %.1e'%(np.abs(a['valemp_use']-b['valemp_use']).max(),np.abs(a['sol_sim']-b['sol_sim']).max()))
P
