
class apb_tst extends uvm_test;
	
	// Env instance
	apb_env m_env;
	apb_seq m_seq;

	// Table printer instance(optional)
	uvm_table_printer printer;

	`uvm_component_utils(apb_tst)

	function new(string name = "apb_tst", uvm_component parent=null);
		super.new(name,parent);
	endfunction : new

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		//TODO Create the env
		m_env = apb_env::type_id::create("m_env", this);

		// Create a specific depth printer for printing the created topology
		printer = new();
		printer.knobs.depth = 3;
	endfunction : build_phase

	task run_phase(uvm_phase phase);
		phase.raise_objection(this);
		
		m_seq = apb_seq::type_id::create("m_seq");
		m_seq.start(m_env.my_agent.m_sequencer);
		
		phase.drop_objection(this);
	endtask : run_phase

endclass : apb_tst

