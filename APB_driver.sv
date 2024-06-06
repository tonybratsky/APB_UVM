/******************************************************************************
 * DVT CODE TEMPLATE: driver
 * Created by anton on Oct 3, 2023
 * uvc_company = uvc_company, uvc_name = uvc_name
 *******************************************************************************/

`ifndef IFNDEF_GUARD_uvc_company_uvc_name_driver
`define IFNDEF_GUARD_uvc_company_uvc_name_driver

//------------------------------------------------------------------------------
//
// CLASS: uvc_company_uvc_name_driver
//
//------------------------------------------------------------------------------

class apb_driver extends uvm_driver#(apb_transfer) ;
	`uvm_component_utils(apb_driver)

	// The virtual interface to HDL signals.
	virtual apb_csr_interface.driver_mp vif;

	uvm_analysis_port#(apb_transfer) apb_a_port;


	function new (string name = "apb_driver", uvm_component parent);
		super.new(name, parent);
	endfunction : new

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		apb_a_port = new("apb_a_port",this);

		// Get the interface
		if(!uvm_config_db#(virtual apb_csr_interface.driver_mp)::get(this, "", "vif", vif))
			`uvm_fatal("NOVIF", {"virtual interface must be set for: ", get_full_name(), ".vif"})

	endfunction: build_phase

	task run_phase(uvm_phase phase);
		forever begin
			seq_item_port.get_next_item(req);

			if (req.read_write)
				apb_a_port.write(req);

			drive_item();
			seq_item_port.item_done();
			seq_item_port.put_response(req);
		end
	endtask : run_phase


	task drive_item();
		int timeout_cycles = 12;

		idle();
		setup();
		acess();

		fork : driver_fork
			wait (vif.pready);
			fork : timeout
				while (timeout_cycles) begin
					@(posedge vif.pclk);
					timeout_cycles--;
				end
				$display("Timeout!");
			join
		join_any

		disable driver_fork;

	endtask : drive_item

	task idle;
		vif.psel    <= 0;
		vif.penable <= 0;

	endtask : idle

	task setup;
		vif.paddr <= req.addr;
		vif.pwrite <= req.read_write;
		vif.pwdata <= req.data;

		wait(vif.prstn);
		@(posedge vif.pclk);

		vif.psel <= 1;

	endtask : setup

	task acess;

		@(posedge vif.pclk);
		vif.penable <= 1;
		@(posedge vif.pclk);


	endtask : acess

endclass : apb_driver

`endif // IFNDEF_GUARD_uvc_company_uvc_name_driver
