

//------------------------------------------------------------------------------
// Testbench package.
//
// The tb_pkg package provides a collection of files and
// uVCs that are used for testbench development
//
// It includes:
// - Clock uVC
// - Reset uVC
// - APB uVC
// - Test Environment
// - Scoreboard
// - Tests
//
// The package also imports the UVM package and includes
// the necessary UVM macros to support UVM-based testbenches
//
//------------------------------------------------------------------------------
`timescale 1ns/1ns 
package tb_pkg;
    // Import from UVM package
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    // Include files from the clock uVC
    `include "clock_config.svh"
    `include "clock_driver.svh"
    `include "clock_agent.svh"
    // Include files from the reset uVC
    `include "reset_seq_item.svh"
    `include "reset_seq.svh"
    `include "reset_config.svh"
    `include "reset_driver.svh"
    `include "reset_monitor.svh"
    `include "reset_agent.svh"
    // Include files from the apb uVC
    `include "apb_seq_item.svh"
    `include "apb_seq.svh"
    `include "apb_config.svh"
    `include "apb_driver.svh"
    `include "apb_monitor.svh"
    `include "apb_agent.svh"
    // Include files from the register model
    `include "conv_regs.sv"
    `include "conv_reg_adapter.sv"
    // Include files from the TB
    `include "scoreboard.svh"
    `include "conv_coverage.svh"
    `include "top_config.svh"
    `include "tb_env.svh"
    `include "base_test.svh"
    // Include the sequences (they are used by the tests below)
    `include "ofm_read_seq.svh"
    `include "wgt_load_seq.svh"
    `include "ifm_backpressure_seq.svh"
    `include "error_seq.svh"
    `include "full_conv_seq.svh"
    // Include the tests (select one with +UVM_TESTNAME=<test>)
    `include "basic_test.svh"
    `include "ofm_read_test.svh"
    `include "wgt_load_test.svh"
    `include "ifm_backpressure_test.svh"
    `include "error_test.svh"
    `include "full_conv_test.svh"
endpackage: tb_pkg
