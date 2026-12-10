#!/bin/tcsh -f

set proj_dir = "/h/d5/c/ne3026sr-s/ICProject2/veri/conv_acc_mem_A"
cd "${proj_dir}"

mkdir -p cov_runs logs

# 1. Clean stale library and _opt, then compile DUT with code coverage
rm -rf work _opt
vlib work

vlog -sv -timescale 1ns/1ns +acc=pr \
  +incdir+uvc/clock_uvc+uvc/reset_uvc+uvc/apb_uvc+conv_acc/tb+../conv_acc_mem_C \
  +cover=sbceft \
  conv_acc/dut/wt_rf.sv \
  conv_acc/dut/ifm_stream_buf.sv \
  conv_acc/dut/line_buffer.sv \
  conv_acc/dut/window_regs.sv \
  conv_acc/dut/mac_array.sv \
  conv_acc/dut/ofm_sram_wrap.sv \
  conv_acc/dut/ctrl_fsm.sv \
  conv_acc/dut/apb_wrapper.sv \
  conv_acc/dut/apb_ctrl.sv \
  conv_acc/dut/conv_top.sv

vlog -sv -timescale 1ns/1ns +acc=pr \
  +incdir+uvc/clock_uvc+uvc/reset_uvc+uvc/apb_uvc+conv_acc/tb+../conv_acc_mem_C \
  uvc/clock_uvc/clock_if.sv \
  uvc/reset_uvc/reset_if.sv \
  uvc/apb_uvc/apb_if.sv \
  conv_acc/tb/tb_pkg.sv \
  conv_acc/tb/tb_top.sv

if ($status != 0) then
  echo "ERROR: vlog compilation failed. Aborting regression."
  exit 1
endif

# 2. Run all tests across all seeds in batch mode
set tests = (full_conv_test ifm_backpressure_test ofm_read_test error_test wgt_load_test cov_boost_test)
set seeds = (1 42 1337)
set ucdb_list = ()

foreach t ($tests)
  foreach s ($seeds)
    set ucdb_file = "cov_runs/cov_${t}_s${s}.ucdb"
    set log_file  = "logs/${t}_s${s}.log"
    rm -f "${ucdb_file}" "${log_file}"
    set ucdb_list = ($ucdb_list "${ucdb_file}")

    vsim -c work.tb_top -coverage -l "${log_file}" \
      "+UVM_NO_RELNOTES" "+UVM_VERBOSITY=UVM_MEDIUM" \
      "+UVM_TESTNAME=${t}" "+ntb_random_seed=${s}" \
      -do "coverage save -onexit ${ucdb_file}; run -all; quit -f"
  end
end

# 3. Validate and merge UCDB files
set valid_ucdbs = ()
foreach f ($ucdb_list)
  if (-f "$f" && ! -z "$f") then
    set valid_ucdbs = ($valid_ucdbs "$f")
  else
    echo "WARNING: Missing or empty UCDB: $f"
  endif
end

rm -f cov_runs/merged_all.ucdb
if ($#valid_ucdbs > 0) then
  vcover merge -out cov_runs/merged_all.ucdb $valid_ucdbs
endif

# 4. Generate per-run summary table
set summary_file = "cov_runs/regression_summary.txt"
printf "%-22s | %-6s | %-6s | %-5s | %-5s | %-8s | %s\n" \
  "Test" "Seed" "Status" "ERR" "FATAL" "FuncCov" "SCB Summary" > "${summary_file}"
printf "%s\n" "----------------------------------------------------------------------------------------------------------" >> "${summary_file}"

foreach t ($tests)
  foreach s ($seeds)
    set log_file = "logs/${t}_s${s}.log"
    set err_cnt  = `awk '/^# UVM_ERROR *:/ {print $4; exit}' "${log_file}"`
    set fat_cnt  = `awk '/^# UVM_FATAL *:/ {print $4; exit}' "${log_file}"`
    set fcov     = `awk '/\[m_conv_coverage\]/ {print $NF; exit}' "${log_file}"`
    set scb_line = `awk '/\[SCB\].*items=/ {sub(/.*\[SCB\] /, ""); print; exit}' "${log_file}"`

    if ("$err_cnt" == "") set err_cnt = "N/A"
    if ("$fat_cnt" == "") set fat_cnt = "N/A"
    if ("$fcov"    == "") set fcov    = "N/A"

    if (("$err_cnt" == "0") && ("$fat_cnt" == "0")) then
      set status = "PASS"
    else
      set status = "FAIL"
    endif

    printf "%-22s | %-6s | %-6s | %-5s | %-5s | %-8s | " \
      "$t" "$s" "$status" "$err_cnt" "$fat_cnt" "$fcov" >> "${summary_file}"
    printf "%s\n" "$scb_line" >> "${summary_file}"
  end
end

cat "${summary_file}"

# 5. Generate merged summary, detailed text report, and HTML report
if (-f "cov_runs/merged_all.ucdb") then
  echo "" | tee -a "${summary_file}"
  echo "Merged coverage summary:" | tee -a "${summary_file}"
  vcover report -summary -codeAll cov_runs/merged_all.ucdb | tee -a "${summary_file}"
  vcover report -details -annotate -all -codeAll -output cov_runs/merged_coverage_report.txt cov_runs/merged_all.ucdb
  rm -rf cov_runs/html_report
  vcover report -html -codeAll -output cov_runs/html_report cov_runs/merged_all.ucdb
else
  echo "ERROR: cov_runs/merged_all.ucdb was not created." | tee -a "${summary_file}"
endif
