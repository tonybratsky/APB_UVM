
class apb_monitor extends uvm_monitor;

	// The virtual interface to HDL signals.
	virtual  apb_csr_interface.monitor_mp vif;

	// Collected item
	apb_transfer txn;

	// Collected item is broadcast on this port
	uvm_analysis_port #(apb_transfer) m_analysis_port;

	`uvm_component_utils(apb_monitor)

	function new (string name, uvm_component parent);
		super.new(name, parent);


	// Allocate collected_item_port.

	endfunction : new

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		m_analysis_port = new("m_analysis_port", this);
		// Get the interface
		if(!uvm_config_db#(virtual apb_csr_interface.monitor_mp)::get(this, "", "vif", vif))
			`uvm_fatal("NOVIF", {"virtual interface must be set for: ", get_full_name(), ".vif"})

	endfunction: build_phase

	virtual task run_phase(uvm_phase phase);

		apb_transfer txn;

		`uvm_info(get_name(), "Inside MONITOR", UVM_MEDIUM)

		forever begin

			@(posedge vif.pclk);

			// Ignore reset
			if (!vif.prstn)
				continue;

			// Capture completed APB transaction
			if (vif.mon_cb.psel && vif.mon_cb.penable && vif.mon_cb.pready) begin

				txn = apb_transfer::type_id::create( "transfer_collected", this );

				txn.addr       = vif.mon_cb.paddr;
				txn.read_write = vif.mon_cb.pwrite;
				txn.error      = vif.mon_cb.pslverr;

				if (vif.mon_cb.pwrite)
					txn.data = vif.mon_cb.pwdata;
				else
					txn.data = vif.mon_cb.prdata;

				// Publish completed transaction
				m_analysis_port.write(txn);

			end
		end

	endtask : run_phase

endclass : apb_monitor

