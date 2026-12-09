#!/bin/bash
# usage: ./sim/bugrun.sh "label for this bug"
echo "### $1"
for s in 1 2 3 4 5; do
  xrun -uvm -uvmhome CDNS-1.2 -sv -access +rwc -coverage all -covoverwrite \
       -f sim/files.f +UVM_TESTNAME=rf_basic_test +UVM_NO_RELNOTES -svseed $s > run_$s.log 2>&1
  first=$(grep -m1 "UVM_ERROR.*\[SB\]" run_$s.log | sed -E 's/.*@ ([0-9]+):.*/\1/')
  asserts=$(grep -cE "A[1-5] a_" run_$s.log)
  verdict=$(grep -E "\[SB\] (PASS|FAIL)" run_$s.log | sed -E 's/.*\[SB\] (PASS|FAIL).*/\1/')
  echo "seed $s: ${verdict:-NO-VERDICT}  first scoreboard error @ ${first:--}  assertion failures: $asserts"
done