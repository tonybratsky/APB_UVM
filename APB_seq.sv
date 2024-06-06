
class apb_seq extends uvm_sequence#(apb_transfer);
	`uvm_object_utils(apb_seq)

	// Item to be used by the sequence
	apb_transfer txn;

	virtual apb_csr_interface.driver_mp vif;

	bit WRITE = 1;
	bit READ = 0;
	int SIZE = 16;

	// new - constructor
	function new(string name = "apb_seq");
		super.new(name);

	endfunction : new
	
	// Sequence body
	virtual task body();
		`uvm_info(get_type_name(), $sformatf("%s Starting... ", get_sequence_path()), UVM_MEDIUM);

		for (int i=0; i<SIZE; i++) begin
			txn = apb_transfer::type_id::create("txn");
			
			start_item(txn);

			if (i<SIZE/2)
				write (i);
			else
				read (i-(SIZE/2));


			finish_item(txn);
			get_response(rsp);
//          if (rsp)
//              $display("resp received");
//          else
//              $display("ERROR resp NOT received");
		end

	endtask


	task read (int i);
		txn.addr = i*4;
		txn.read_write = READ;
	endtask : read

	task write (int i);
		txn.addr = i*4;
		txn.data = $random();
		txn.read_write = WRITE;
	endtask : write

endclass : apb_seq
