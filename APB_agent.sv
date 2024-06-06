
class apb_agent extends uvm_agent;

	apb_driver m_driver;
	apb_seqr m_sequencer;
	apb_monitor m_monitor;
	

	`uvm_component_utils(apb_agent)

	function new (string name = "apb_agent", uvm_component parent);
		super.new(name, parent);
	endfunction : new

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
			// Create the driver
			m_driver = apb_driver::type_id::create("m_driver", this);

			// Create the sequencer
			m_sequencer = apb_seqr::type_id::create("m_sequencer", this);
		
			// Create the monitor
			m_monitor = apb_monitor::type_id::create("m_monitor",this);

	endfunction : build_phase

	virtual function void connect_phase(uvm_phase phase);

			m_driver.seq_item_port.connect(m_sequencer.seq_item_export);
			
	endfunction : connect_phase

endclass : apb_agent

