
class apb_seq_lib extends uvm_sequence_library#(apb_transfer);
	`uvm_object_utils(apb_seq_lib)
	`uvm_sequence_library_utils(apb_seq_lib)

	function new(string name = "apb_seq_lib");
		super.new(name);
		init_sequence_library(); // Initialize the sequence library
	endfunction : new

endclass : apb_seq_lib