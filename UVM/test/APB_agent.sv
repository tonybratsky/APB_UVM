
class apb_agent extends uvm_agent;

	apb_driver m_driver;
	apb_seqr m_sequencer;
	apb_monitor m_monitor;

	uvm_analysis_port #(apb_transfer) mon_ap;
	uvm_analysis_port #(apb_transfer) drv_ap;


	`uvm_component_utils(apb_agent)

	function new (string name = "apb_agent", uvm_component parent);
		super.new(name, parent);
	endfunction : new

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		mon_ap = new("mon_ap", this);
		drv_ap = new("drv_ap", this);

		if (get_is_active() == UVM_ACTIVE) begin
			m_driver = apb_driver::type_id::create("m_driver", this);
			m_sequencer = apb_seqr::type_id::create("m_sequencer", this);
		end

		// Create the monitor
		m_monitor = apb_monitor::type_id::create("m_monitor",this);

	endfunction : build_phase

	virtual function void connect_phase(uvm_phase phase);

		m_monitor.m_analysis_port.connect(mon_ap);
		
		if (get_is_active() == UVM_ACTIVE) begin
			// Driver -> Sequencer
			m_driver.seq_item_port.connect(m_sequencer.seq_item_export);
			// Driver -> Agent
			m_driver.apb_a_port.connect(drv_ap);

		end

	endfunction : connect_phase

endclass : apb_agent

