#!/bin/bash
# The whole chain. Usage: code/run_all.sh <the package's Data folder, the one with README.pdf> [article.pdf]
# The package is copied and never changed. About 8 minutes.
set -e -o pipefail
cd "$(dirname "$0")/.."
export REF="$(cd "$1" && pwd)"
mkdir -p out/shipped out/sheets out/article out/pass1 out/pass2 logs
[ -e package ] && { echo "package/ exists already: move it away first"; exit 1; }
cp -Rp "$REF" package
python3 -I code/export_shipped.py "$REF" out/shipped > logs/export_shipped.log
if [ -n "$2" ]; then python3 -I code/read_printed_figures.py "$2" out/shipped out/article/printed_markers.csv > logs/printed.log; fi
Rscript --no-init-file code/sheets_to_csv.R "$REF/Data" out/sheets > logs/sheets.log
bash tests/run_tests.sh > logs/tests.log 2>&1
for g in gate123 gate3b_vintage gate6_12 gate6b stored_valemp; do
  [ $g = gate3b_vintage ] && [ ! -f out/article/printed_markers.csv ] && continue
  code/oct.sh code/$g.m > logs/$g.log 2>&1
done
code/oct.sh code/run_530.m load "$PWD/out/load.mat" > logs/load.log 2>&1
python3 -I code/gate45.py out/load.mat "$REF/Intermediate/for_calibration_exercise.mat" > logs/gate45.log
code/oct.sh code/gate5b.m > logs/gate5b.log 2>&1
code/oct.sh code/run_530.m 0 "$PWD/out/pass1.mat" > logs/pass1.log 2>&1
cp -p package/Intermediate/{emp_path_standard,sol_sim_use,for_calibration_exercise}.mat package/output/TablesPaper/Table1.mat out/pass1/
code/oct.sh code/run_530.m 1 "$PWD/out/pass2.mat" > logs/pass2.log 2>&1
cp -p package/Intermediate/{emp_path_standard,sol_sim_use,for_calibration_exercise}.mat package/output/TablesPaper/TableA1.mat \
      "package/code/Main Quantitative Exercise/sol_sim_use_30.mat" out/pass2/
code/oct.sh code/diag_stored_H.m > logs/diag_stored_H.log 2>&1
python3 -I code/compare.py "$REF" | tee logs/compare.log
