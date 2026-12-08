class apb_tst extends uvm_test;
	`uvm_component_utils(apb_tst)
	// Env instance
	apb_env       m_env;
	apb_seq_lib   m_seq_lib;

	bit dbg_val;

	function new(string name = "apb_tst", uvm_component parent=null);
		super.new(name,parent);
	endfunction : new

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		// Configure agent operating mode
		uvm_config_db#(uvm_active_passive_enum)::set(this, "m_env.m_agent", "is_active", UVM_ACTIVE);

		m_env = apb_env::type_id::create("m_env", this);
		m_seq_lib = apb_seq_lib::type_id::create("m_seq_lib", this);

		`uvm_info ("CFG_PHASE", "Add sequences to library", UVM_MEDIUM)
		m_seq_lib.selection_mode = UVM_SEQ_LIB_RANDC;
		m_seq_lib.min_random_count = 1;
		m_seq_lib.max_random_count = 5;

		uvm_config_db#(bit)::set(this, "m_env.m_scoreboard", "dbg", 1);

	endfunction : build_phase

	function void start_of_simulation_phase(uvm_phase phase);
		super.start_of_simulation_phase(phase);
		uvm_root::get().print_topology();
	endfunction

	task run_phase(uvm_phase phase);
		phase.raise_objection(this);

		if (!m_seq_lib.randomize())
			`uvm_fatal("RAND_FAIL", "Sequence library randomization failed")
			
        `uvm_info("APB_TEST", $sformatf("Executing %0d sequences",m_seq_lib.sequence_count),UVM_MEDIUM)

		m_seq_lib.start(m_env.m_agent.m_sequencer);

		phase.drop_objection(this);
	endtask : run_phase

endclass : apb_tst


