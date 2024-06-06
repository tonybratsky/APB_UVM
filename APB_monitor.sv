
class apb_monitor extends uvm_monitor;

	// The virtual interface to HDL signals.
	virtual  apb_csr_interface.driver_mp vif;

	// Collected item
	apb_transfer txn;

	// Collected item is broadcast on this port
	uvm_analysis_port #(apb_transfer) m_anlysis_port;

	`uvm_component_utils(apb_monitor)

	function new (string name, uvm_component parent);
		super.new(name, parent);


		// Allocate collected_item_port.

	endfunction : new

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		m_anlysis_port = new("m_anlysis_port", this);
		// Get the interface
		if(!uvm_config_db#(virtual apb_csr_interface.driver_mp)::get(this, "", "vif", vif))
			`uvm_fatal("NOVIF", {"virtual interface must be set for: ", get_full_name(), ".vif"})

	endfunction: build_phase

	virtual task run_phase(uvm_phase phase);

		`uvm_info(get_name(), "Inside MONITOR", UVM_MEDIUM)

		forever @(posedge vif.pclk) begin
			txn = apb_transfer::type_id::create("transfer_collected", this);

			wait(vif.psel && vif.penable && vif.pready);

			txn.addr       = vif.paddr;
			txn.read_write = vif.pwrite;

			if (vif.pwrite)
				txn.data = vif.pwdata;
			else begin 	 
				txn.data = vif.prdata;
				m_anlysis_port.write(txn);
			end

		end
	endtask : run_phase

endclass : apb_monitor

