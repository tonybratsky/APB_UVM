/******************************************************************************
 * DVT CODE TEMPLATE: driver
 * Created by anton on Oct 3, 2023
 * uvc_company = uvc_company, uvc_name = uvc_name
 *******************************************************************************/

`ifndef IFNDEF_GUARD_apb_driver
`define IFNDEF_GUARD_apb_driver

//------------------------------------------------------------------------------
//
// CLASS: uvc_company_uvc_name_driver
//
//------------------------------------------------------------------------------

class apb_driver extends uvm_driver #(apb_transfer);

	`uvm_component_utils(apb_driver)

	virtual apb_csr_interface.driver_mp vif;

	uvm_analysis_port #(apb_transfer) apb_a_port;

	int TIME_OUT = 12;

	function new(string name = "apb_driver",
			uvm_component parent = null);
		super.new(name, parent);
	endfunction

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		apb_a_port = new("apb_a_port", this);

		if (!uvm_config_db#( virtual apb_csr_interface.driver_mp )::get(this, "", "vif", vif))
			`uvm_fatal("NOVIF", "APB interface not found")
	endfunction

	task run_phase(uvm_phase phase);

		apb_transfer rsp;

		idle();

		wait (vif.prstn === 1'b1);

		forever begin
			seq_item_port.get_next_item(req);

			drive_item();

			// Create response
			rsp = apb_transfer::type_id::create("rsp");
			rsp.set_id_info(req);

			rsp.addr  = req.addr;
			rsp.data  = req.read_write ? req.data : vif.drv_cb.prdata;
			rsp.error = vif.drv_cb.pslverr;

			// Publish completed transaction score board & coverage collector depending on the connection
			apb_a_port.write(req);

			seq_item_port.item_done(rsp);
		end

	endtask

	task drive_item();
		int timeout_cycles;

		timeout_cycles = 0;

		setup();
		access(timeout_cycles);
		idle();

	endtask

	task idle();
		@(negedge vif.pclk);

		vif.drv_cb.psel    <= 1'b0;
		vif.drv_cb.penable <= 1'b0;
		vif.drv_cb.pwrite  <= 1'b0;
		vif.drv_cb.paddr   <= '0;
		vif.drv_cb.pwdata  <= '0;
	endtask

	task setup();
		@(negedge vif.pclk);

		vif.drv_cb.psel    <= 1'b1;
		vif.drv_cb.penable <= 1'b0;
		vif.drv_cb.paddr   <= req.addr;
		vif.drv_cb.pwrite  <= req.read_write;
		vif.drv_cb.pwdata  <= req.data;

		// Complete SETUP cycle
		@(posedge vif.pclk);
	endtask

	task access(ref int timeout_cycles);

		// Enter ACCESS phase
		@(negedge vif.pclk);
		vif.drv_cb.penable <= 1'b1;

		forever begin
			@(posedge vif.pclk);

			if (vif.drv_cb.pready === 1'b1) begin

				if (!req.read_write)
					req.data = vif.drv_cb.prdata;

				// Optional:
				req.error = vif.drv_cb.pslverr;

				`uvm_info("APB_DRIVER", $sformatf( "APB transfer completed addr=%08h data=%08h", req.addr, req.data), UVM_MEDIUM)

				break;
			end

			timeout_cycles++;

			if (timeout_cycles >= TIME_OUT) begin
				`uvm_error("APB_TIMEOUT", $sformatf( "APB timeout at address %08h", req.addr))
				break;
			end
		end

	endtask

endclass

`endif // IFNDEF_GUARD_apb_driver
