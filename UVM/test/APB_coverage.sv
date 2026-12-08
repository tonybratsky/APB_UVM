
/******************************************************************************
 * DVT CODE TEMPLATE: sequence item
 * Created by anton on Oct 3, 2023
 * uvc_company = uvc_company, uvc_name = uvc_name
 *******************************************************************************/

`ifndef IFNDEF_GUARD_uvc_company
`define IFNDEF_GUARD_uvc_company

//------------------------------------------------------------------------------
//
// CLASS: uvc_company_uvc_name_item
//
//------------------------------------------------------------------------------
class apb_coverage extends uvm_subscriber #(apb_transfer);
	`uvm_component_utils(apb_coverage)

	apb_transfer txn;

	covergroup apb_cg;

		cp_direction: coverpoint txn.read_write {
			bins read  = {0};
			bins write = {1};
		}

		cp_address: coverpoint txn.addr {
			bins registers[] = {
				'h00, 'h04, 'h08, 'h0C,
				'h10, 'h14, 'h18, 'h1C,
				'h20, 'h24, 'h28, 'h2C,
				'h30, 'h34, 'h38, 'h3C
			};
		}

		cp_error: coverpoint txn.error {
			bins success = {0};
			bins failure = {1};
		}

		cp_write_data: coverpoint txn.data
		iff (txn.read_write) {

			bins zero    = {32'h00000000};
			bins ones    = {32'hFFFFFFFF};

			bins alt_1   = {32'hAAAAAAAA};
			bins alt_2   = {32'h55555555};

			bins other   = {[32'h00000001:32'hFFFFFFFE]} with (item != 32'hAAAAAAAA && item != 32'h55555555);
		}

		cross_direction_address:
		cross cp_direction, cp_address;

		cross_direction_error:
		cross cp_direction, cp_error;

	endgroup

	function new(string name, uvm_component parent);
		super.new(name, parent);
		apb_cg = new();
	endfunction

// function that receives from analysis port
	virtual function void write(apb_transfer t);
		txn = t;
		apb_cg.sample();
	endfunction

	virtual function void report_phase(uvm_phase phase);
		super.report_phase(phase);
		`uvm_info("APB_COV",$sformatf("Functional coverage: %0.2f%%",apb_cg.get_inst_coverage()),UVM_LOW)
	endfunction

endclass : apb_coverage

`endif // IFNDEF_GUARD_uvc_company