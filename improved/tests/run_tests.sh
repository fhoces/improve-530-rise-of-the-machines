#!/bin/bash
# Runs every test of the stand-ins in GNU Octave 10.3.0, each in a new process. Exit 1 when one fails.
here="$(cd "$(dirname "$0")" && pwd)"
bad=0
for t in test_vec2mat test_xlsread test_fmincon test_lsqnonlin test_lsqnonlin_large; do
  echo "== $t"
  /usr/bin/time -l "$here/../code/oct.sh" --eval \
    "global nfail; nfail=0; addpath('$here/../standins'); addpath('$here'); $t; exit(double(nfail>0));" 2> "$here/$t.err" || bad=1
  grep -vE '^ +[0-9.]+ |^Command exited' "$here/$t.err"
  grep 'maximum resident' "$here/$t.err" | awk '{printf "peak memory %.2f GB\n", $1/1e9}'
done
[ $bad = 0 ] && echo "ALL PASS" || echo "SOME FAILED"
exit $bad
