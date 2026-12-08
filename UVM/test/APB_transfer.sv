
/******************************************************************************
 * DVT CODE TEMPLATE: sequence item
 * Created by anton on Oct 3, 2023
 * uvc_company = uvc_company, uvc_name = uvc_name
 *******************************************************************************/

`ifndef IFNDEF_GUARD_uvc_company_uvc_name_item
`define IFNDEF_GUARD_uvc_company_uvc_name_item

//------------------------------------------------------------------------------
//
// CLASS: uvc_company_uvc_name_item
//
//------------------------------------------------------------------------------

class  apb_transfer extends uvm_sequence_item;


	rand   bit          read_write;
	rand   logic [31:0] data;
	rand   logic [5:0]  addr;
	bit          [31:0] read_data;
	bit                 error;


	// TODO it is a good practice to define a c_default_values_*
	// constraint for each field in which you constrain the field to some
	// default value or range. You can disable these constraints using
	// set_constraint_mode() before you call the randomize() function



	function new (string name = "apb_transfer");
		super.new(name);
	endfunction : new

	virtual function bit do_compare(uvm_object rhs, uvm_comparer comparer);
		apb_transfer txn;
		bit status = 0;
		$cast(txn, comparer);

		status &= (data == txn.data);
		status &= (addr == txn.addr);

		return status;

	endfunction : do_compare
	
    `uvm_object_utils_begin(apb_transfer)
        `uvm_field_int(addr,       UVM_ALL_ON)
        `uvm_field_int(data,       UVM_ALL_ON)
        `uvm_field_int(read_write, UVM_ALL_ON)
        `uvm_field_int(read_data,  UVM_ALL_ON)
        `uvm_field_int(error,      UVM_ALL_ON)
    `uvm_object_utils_end

endclass :  apb_transfer

`endif // IFNDEF_GUARD_uvc_company_uvc_name_item 