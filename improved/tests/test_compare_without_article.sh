#!/bin/bash
# The article is optional in run_all.sh, so the comparison must also run without its markers, and a crash there must not be hidden.
# Usage: tests/test_compare_without_article.sh <package folder "Data">   (needs out/ from a finished run; works in a temporary copy)
here="$(cd "$(dirname "$0")/.." && pwd)"; d="$(mktemp -d)"; bad=0
mkdir -p "$d/out"; cp -Rp "$here/out/shipped" "$here"/out/pass1.mat "$here"/out/pass2.mat "$here"/out/*.csv "$d/out/"
(cd "$d" && python3 -I "$here/code/compare.py" "$1" > "$d/log" 2>&1) && grep -q "pass 1 against shipped baseline: PASSED" "$d/log" && grep -q "TEXT pass 1" "$d/log" \
  && echo "PASS  comparison runs without the article" || { echo "FAIL  comparison runs without the article"; bad=1; }
grep -q "pipefail" "$here/code/run_all.sh" && echo "PASS  run_all.sh stops when the comparison stops" || { echo "FAIL  run_all.sh stops when the comparison stops"; bad=1; }
exit $bad
