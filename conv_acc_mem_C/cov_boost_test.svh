//------------------------------------------------------------------------------
// cov_boost_test
//
// Triggers resets during LOAD and COMPUTE, then runs full negative-weight and
// corner APB coverage stimulus.
//------------------------------------------------------------------------------
`ifndef COV_BOOST_TEST_SVH
`define COV_BOOST_TEST_SVH

class cov_boost_test extends base_test;
  `uvm_component_utils(cov_boost_test)

  function new(string name = "cov_boost_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task trigger_reset(int unsigned rst_delay = 0, int unsigned rst_len = 2);
    reset_seq rst = reset_seq::type_id::create("rst");
    if (!(rst.randomize() with { delay == rst_delay; length == rst_len; })) begin
      `uvm_fatal(get_name(), "Failed to randomize mid-run reset_seq")
    end
    rst.start(m_tb_env.m_reset_agent.m_sequencer);
  endtask

  virtual task run_phase(uvm_phase phase);
    cov_boost_seq seq_mid_load;
    cov_boost_seq seq_mid_comp;
    cov_boost_seq seq_full;
    process p_load, p_comp;

    phase.raise_objection(this);
    super.run_phase(phase);   // initial reset

    // 1. Mid-LOAD reset: start cov_boost_seq with run_full_compute = 0 on APB sequencer
    seq_mid_load = cov_boost_seq::type_id::create("seq_mid_load");
    seq_mid_load.run_full_compute = 0;
    fork
      begin
        p_load = process::self();
        seq_mid_load.start(m_tb_env.m_apb_agent.m_sequencer);
      end
    join_none
    #60ns;
    trigger_reset(0, 2);
    m_tb_env.m_apb_agent.m_sequencer.stop_sequences();
    if (p_load != null && p_load.status() != process::FINISHED)
      p_load.kill();

    // 2. Mid-COMPUTE reset: enter COMPUTE, then assert reset mid-run
    seq_mid_comp = cov_boost_seq::type_id::create("seq_mid_comp");
    seq_mid_comp.run_full_compute = 1;
    fork
      begin
        p_comp = process::self();
        seq_mid_comp.start(m_tb_env.m_apb_agent.m_sequencer);
      end
    join_none
    #400ns;
    trigger_reset(0, 2);
    m_tb_env.m_apb_agent.m_sequencer.stop_sequences();
    if (p_comp != null && p_comp.status() != process::FINISHED)
      p_comp.kill();

    // 3. Clean negative-weight + corner APB pass all the way through DONE -> IDLE
    seq_full = cov_boost_seq::type_id::create("seq_full");
    seq_full.run_full_compute = 1;
    seq_full.start(m_tb_env.m_apb_agent.m_sequencer);

    #100ns;
    phase.drop_objection(this);
  endtask

endclass : cov_boost_test

`endif
