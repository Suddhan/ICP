#!/bin/bash
# Run every test with several seeds in batch mode and print a pass/fail table.
# Usage: ./run_regression.sh [NUM_SEEDS] [TEST ...]
#   NUM_SEEDS  seeds 1..N per test (default 5)
#   TEST ...   tests to run (default: all tests listed below)
# Logs go to logs/<test>_seed<N>.log, coverage databases to cov/<test>_seed<N>.ucdb
# (merge them afterwards with ./coverage_merge.sh). Run "source sourceme" first.
cd "$(dirname "$0")" || exit 1

NSEEDS=${1:-5}
shift
if [ "$#" -gt 0 ]; then
    TESTS=("$@")
else
    TESTS=(basic_test ofm_read_test wgt_load_test ifm_backpressure_test error_test full_conv_test)
fi

mkdir -p logs cov
if ! bash compile.sh > logs/compile.log 2>&1; then
    echo "COMPILE FAILED - see logs/compile.log"
    exit 1
fi

pass=0; fail=0
printf "%-26s %-6s %-8s %-8s %s\n" TEST SEED ERRORS FATALS RESULT
for t in "${TESTS[@]}"; do
    for s in $(seq 1 "$NSEEDS"); do
        log=logs/${t}_seed${s}.log
        ucdb=cov/${t}_seed${s}.ucdb
        vsim -c work.tb_top -coverage +UVM_NO_RELNOTES +UVM_VERBOSITY=UVM_LOW \
             +UVM_TESTNAME=${t} -sv_seed ${s} \
             -do "coverage save -onexit ${ucdb}; run -all; quit -f" > "$log" 2>&1
        # UVM report summary lines look like:  # UVM_ERROR :    0
        errs=$(grep -E "UVM_ERROR *: *[0-9]+" "$log" | tail -1 | grep -oE "[0-9]+$")
        fats=$(grep -E "UVM_FATAL *: *[0-9]+" "$log" | tail -1 | grep -oE "[0-9]+$")
        if [ -z "$errs" ] || [ -z "$fats" ]; then
            result="FAIL (no UVM report summary: crash or hang)"; errs="-"; fats="-"; fail=$((fail+1))
        elif [ "$errs" -eq 0 ] && [ "$fats" -eq 0 ]; then
            result="PASS"; pass=$((pass+1))
        else
            result="FAIL"; fail=$((fail+1))
        fi
        printf "%-26s %-6s %-8s %-8s %s\n" "$t" "$s" "$errs" "$fats" "$result"
    done
done

echo "----"
echo "passed: $pass   failed: $fail"
[ "$fail" -eq 0 ]
