// File list for the conv accelerator testbench. Paths are relative to conv_acc_mem_A/
// (compile.sh cd's there). Usage: vlog -sv -timescale 1ns/1ns +acc=pr -f filelist.f

// ---- include directories -------------------------------------------------
+incdir+uvc/clock_uvc
+incdir+uvc/reset_uvc
+incdir+uvc/apb_uvc
+incdir+conv_acc/tb
// Person C's files (tests, sequences, tb_env, top_config, base_test, coverage)
+incdir+../conv_acc_mem_C

// ---- uVC interfaces ------------------------------------------------------
uvc/clock_uvc/clock_if.sv
uvc/reset_uvc/reset_if.sv
uvc/apb_uvc/apb_if.sv

// ---- DUT (Group 1 conv accelerator RTL) ----------------------------------
conv_acc/dut/wt_rf.sv
conv_acc/dut/ifm_stream_buf.sv
conv_acc/dut/line_buffer.sv
conv_acc/dut/window_regs.sv
conv_acc/dut/mac_array.sv
conv_acc/dut/ofm_sram_wrap.sv
conv_acc/dut/ctrl_fsm.sv
conv_acc/dut/apb_wrapper.sv
conv_acc/dut/apb_ctrl.sv
conv_acc/dut/conv_top.sv

// ---- testbench -----------------------------------------------------------
conv_acc/tb/tb_pkg.sv
conv_acc/tb/tb_top.sv
