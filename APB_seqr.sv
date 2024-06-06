
/******************************************************************************
 * DVT CODE TEMPLATE: sequencer
 * Created by anton on Oct 3, 2023
 * uvc_company = uvc_company, uvc_name = uvc_name
 *******************************************************************************/

`ifndef IFNDEF_GUARD_uvc_company_uvc_name_sequencer
`define IFNDEF_GUARD_uvc_company_uvc_name_sequencer

//------------------------------------------------------------------------------
//
// CLASS: uvc_company_uvc_name_sequencer
//
//------------------------------------------------------------------------------

class apb_seqr extends uvm_sequencer #(apb_transfer);
	
	`uvm_component_utils(apb_seqr)

	function new(string name = "apb_seqr", uvm_component parent);
		super.new(name, parent);
	endfunction : new

endclass : apb_seqr

`endif // IFNDEF_GUARD_uvc_company_uvc_name_sequencer 