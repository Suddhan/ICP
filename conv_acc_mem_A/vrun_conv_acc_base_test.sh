#!/bin/bash
# Compile and run one test interactively.
# Usage: ./vrun_conv_acc_base_test.sh [TEST] [SEED]
#   TEST  UVM test name (default base_test). Available tests:
#         base_test basic_test ofm_read_test wgt_load_test ifm_backpressure_test
#         error_test full_conv_test
#   SEED  integer seed, or "random" (default)
# Run "source sourceme" once in the shell first.
TEST=${1:-base_test}
SEED=${2:-random}
cd "$(dirname "$0")" || exit 1
bash compile.sh || exit 1
vsim -i work.tb_top -coverage +UVM_NO_RELNOTES +UVM_VERBOSITY=UVM_HIGH +UVM_TESTNAME=${TEST} -sv_seed ${SEED}
