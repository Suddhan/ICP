//------------------------------------------------------------------------------
// cov_boost_seq class
//
// Targets unaligned WGT/IFM accesses, non-weight writes in LOAD, negative
// weight accumulation with MAC_DBG readback, and DONE-state corner accesses.
//------------------------------------------------------------------------------
`ifndef COV_BOOST_SEQ_SVH
`define COV_BOOST_SEQ_SVH

class cov_boost_seq extends conv_base_seq;
  `uvm_object_utils(cov_boost_seq)

  bit run_full_compute = 1;

  function new(string name = "cov_boost_seq");
    super.new(name);
  endfunction

  virtual task body();
    bit [31:0] rd;

    // 1. Unaligned addresses outside valid/OFM windows -> PSLVERR + PADDR[1:0] toggles
    expect_err_write(12'h009, 32'hA5A5_5A5A);
    expect_err_read (12'h00A, rd);
    expect_err_write(12'h00E, 32'h1234_5678);
    expect_err_write(12'h101, 32'hFFFF_FFFF);
    expect_err_read (12'h102, rd);
    expect_err_write(12'hE41, 32'h0102_0304);

    // 2. Enter LOAD, perform a non-weight write in LOAD, then write negative weights
    write_reg(ADDR_CTRL, 32'h0000_0001);       // IDLE -> LOAD
    write_reg(ADDR_MAC_DBG, 32'h0000_0000);    // non-weight write while in LOAD
    write_reg(ADDR_WGT0, 32'h8080_8080);       // -128 in w[0..3]
    write_reg(ADDR_WGT1, 32'hC0C0_C0C0);       // -64  in w[4..7]
    write_reg(ADDR_WGT2, 32'h0000_00FF);       // -1   in w[8] -> LOAD -> COMPUTE

    if (!run_full_compute) return;

    // 3. Stream high unsigned pixels (255) to drive negative accumulator sums
    for (int k = 0; k < 196; k++) begin
      write_reg(IFM_BASE + 4*k, 32'hFFFF_FFFF, 0);
    end

    // 4. Wait for DONE, test DONE corner writes/reads, read MAC_DBG, return to IDLE
    wait_done();
    read_reg(ADDR_STATUS, rd);
    write_reg(ADDR_CTRL, 32'h0000_0001);       // CTRL[0]=1 in DONE (remains DONE)
    read_reg(ADDR_MAC_DBG, rd);                // samples mac_result_r
    write_reg(ADDR_CTRL, 32'h0000_0000);       // DONE -> IDLE
  endtask

endclass : cov_boost_seq

`endif
