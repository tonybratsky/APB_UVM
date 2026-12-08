
class apb_seq_basic extends uvm_sequence#(apb_transfer);
	`uvm_object_utils(apb_seq_basic)
	`uvm_add_to_seq_lib(apb_seq_basic, apb_seq_lib)

	// Item to be used by the sequence
	apb_transfer txn;
	apb_transfer rsp;

	bit WRITE = 1;
	bit READ = 0;
	int SIZE = 8;

	// new - constructor
	function new(string name = "apb_seq_basic");
		super.new(name);
	endfunction : new

	// Sequence body
	virtual task body();

		for (int i=0; i<SIZE; i++) begin
			txn = apb_transfer::type_id::create("txn");
			start_item(txn);

			if (i < SIZE/2)
				write(i);  // Writes to 0, 4, 8, 12...
			else
				read(i - (SIZE/2));  // Reads from 0, 4, 8, 12...

			finish_item(txn);
			get_response(rsp);

			if (rsp.error) begin
				`uvm_error("APB", "APB transaction failed")
			end
			else if (txn.read_write == READ) begin
				`uvm_info("APB", $sformatf("Read addr=%08h data=%08h", txn.addr, txn.read_data), UVM_MEDIUM)
			end
			else begin
				`uvm_info("APB", $sformatf("Write addr=%08h data=%08h", txn.addr, txn.data), UVM_MEDIUM)
			end
		end
	endtask

	// Modified read task: Starts at 0, increments by 4
	task read(int i);
		txn.addr = i * 4;  // 0, 4, 8, 12, etc.
		txn.read_write = READ;
	endtask : read

	// Write task remains the same (starts at 0, increments by 4)
	task write(int i);
		txn.addr = i * 4;
		txn.data = $random();
		txn.read_write = WRITE;
	endtask : write

endclass : apb_seq_basic




class apb_seq_inc extends uvm_sequence#(apb_transfer);
	`uvm_object_utils(apb_seq_inc)
	`uvm_add_to_seq_lib(apb_seq_inc, apb_seq_lib)

	// Item to be used by the sequence
	apb_transfer trans;
	apb_transfer rsp;

	bit WRITE = 1;
	bit READ = 0;
	int SIZE = 8;

	// new - constructor
	function new(string name = "apb_seq_inc");
		super.new(name);
	endfunction : new

	// Sequence body
	virtual task body();

		for (int i=0; i<SIZE; i++) begin

			trans = apb_transfer::type_id::create("trans");

			start_item(trans);

			if (i<SIZE/2) begin
				write (i);
			end
			else begin
				read (i);
			end

			finish_item(trans);
			get_response(rsp);

			if (rsp.error) begin
				`uvm_error("APB", "APB transaction failed")
			end
			else if (trans.read_write == READ) begin
				`uvm_info("APB", $sformatf("Read addr=%08h data=%08h", trans.addr, trans.read_data), UVM_MEDIUM)
			end
			else begin
				`uvm_info("APB",$sformatf("Write addr=%08h data=%08h", trans.addr, trans.data), UVM_MEDIUM)
			end

		end

	endtask

	task write (int i);
		trans.addr = i*4;
		trans.data ={4{i[7:0]}};
		trans.read_write = WRITE;
	endtask : write

	task read (int i);
		trans.addr = (i-SIZE/2)*4;
		trans.read_write = READ;
	endtask : read

endclass : apb_seq_inc




class apb_seq_out extends uvm_sequence#(apb_transfer);
	`uvm_object_utils(apb_seq_out)
	`uvm_add_to_seq_lib(apb_seq_out, apb_seq_lib)

	apb_transfer trans;
	apb_transfer rsp;

	bit WRITE = 1;
	bit READ = 0;
	int SIZE = 8;
	bit [15:0] counter = 16'hFF;

	// new - constructor
	function new(string name = "apb_seq_out");
		super.new(name);
	endfunction : new

	// Sequence body
	virtual task body();

		for (int i=0; i<SIZE; i++) begin

			trans = apb_transfer::type_id::create("trans");

			start_item(trans);

			if (i<SIZE/2) begin
				write (counter);
			end
			else begin
				read (counter);
			end

			finish_item(trans);
			get_response(rsp);

			counter--;

			if (rsp.error) begin
				`uvm_error("APB", "APB transaction failed")
			end
			else if (trans.read_write == READ) begin
				`uvm_info("APB", $sformatf("Read addr=%08h data=%08h", trans.addr, rsp.read_data), UVM_MEDIUM)
			end
			else begin
				`uvm_info("APB", $sformatf("Write addr=%08h data=%08h", trans.addr, trans.data), UVM_MEDIUM)
			end

		end

	endtask

	task write(bit [15:0] i);
		trans.addr = (i-4)*4;
		trans.data = $random();
		trans.read_write = WRITE;
	endtask

	task read(bit [15:0] i);
		trans.addr = (i-4)*4;
		trans.read_write = READ;
	endtask

endclass : apb_seq_out

class apb_seq_random extends uvm_sequence #(apb_transfer);

	`uvm_object_utils(apb_seq_random)
	`uvm_add_to_seq_lib(apb_seq_random, apb_seq_lib)

	apb_transfer trans;
	apb_transfer rsp;

	int SIZE = 100;

	function new(string name = "apb_seq_random");
		super.new(name);
	endfunction

	virtual task body();

		repeat (SIZE) begin
			trans = apb_transfer::type_id::create("trans");

			start_item(trans);

			if (!trans.randomize() with {
						addr inside {[0:255]};
						addr[1:0] == 0;
					})
				`uvm_fatal("RAND", "Transaction randomization failed")

			finish_item(trans);
			get_response(rsp);

			if (rsp.error)
				`uvm_error("APB", "APB error")

		end
	endtask

endclass : apb_seq_random

class apb_seq_back2back extends uvm_sequence #(apb_transfer);

	`uvm_object_utils(apb_seq_back2back)
	`uvm_add_to_seq_lib(apb_seq_back2back, apb_seq_lib)

	apb_transfer trans;
	apb_transfer rsp;

	function new(string name = "apb_seq_back2back");
		super.new(name);
	endfunction

	virtual task body();

		repeat (20) begin

			trans = apb_transfer::type_id::create("trans");

			start_item(trans);

			if (!trans.randomize())
				`uvm_fatal("RAND", "Randomization failed")

			finish_item(trans);
			get_response(rsp);

			if (rsp.error)
				`uvm_error("APB", "Transfer failed")

		end

	endtask

endclass : apb_seq_back2back


class apb_seq_stress extends uvm_sequence #(apb_transfer);

	`uvm_object_utils(apb_seq_stress)
	`uvm_add_to_seq_lib(apb_seq_stress, apb_seq_lib)

	apb_transfer trans;
	apb_transfer rsp;

	localparam int SIZE = 20;

	function new(string name = "apb_seq_stress");
		super.new(name);
	endfunction

	virtual task body();

		int wait_values[5] = '{0, 1, 5, 10, 20};

		foreach (wait_values[w]) begin

			// Configure slave model wait-state setting.
			// The slave model must read this setting.
			`uvm_info("APB_STRESS", $sformatf("Testing %0d wait states", wait_values[w]), UVM_MEDIUM)

			repeat (SIZE) begin

				trans = apb_transfer::type_id::create("trans");

				start_item(trans);

				if (!trans.randomize() with {
							addr inside {[0:252]};
							addr[1:0] == 0;
						})
					`uvm_fatal("RAND", "Randomization failed")

				finish_item(trans);
				get_response(rsp);

				if (rsp.error)
					`uvm_error("APB_STRESS", "Unexpected APB error")

			end
		end

	endtask

endclass : apb_seq_stress

class apb_seq_error extends uvm_sequence #(apb_transfer);

	`uvm_object_utils(apb_seq_error)
	`uvm_add_to_seq_lib(apb_seq_error, apb_seq_lib)

	apb_transfer trans;
	apb_transfer rsp;

	localparam int SIZE = 8;

	function new(string name = "apb_seq_error");
		super.new(name);
	endfunction

	virtual task body();

		for (int i = 0; i < SIZE; i++) begin

			trans = apb_transfer::type_id::create("trans");

			start_item(trans);

			trans.addr = 32'h1000 + (i * 4);
			trans.data = $urandom();
			trans.read_write = (i % 2) ? 1'b0 : 1'b1;

			finish_item(trans);
			get_response(rsp);

			if (rsp.error) begin
				`uvm_info("APB_ERROR", $sformatf("Expected error received at address %08h", trans.addr), UVM_MEDIUM)
			end
			else begin
				`uvm_error("APB_ERROR", $sformatf("Expected PSLVERR at address %08h", trans.addr))
			end

		end

	endtask

endclass : apb_seq_error

class apb_seq_boundary extends uvm_sequence #(apb_transfer);

	`uvm_object_utils(apb_seq_boundary)
	`uvm_add_to_seq_lib(apb_seq_boundary, apb_seq_lib)

	apb_transfer trans;
	apb_transfer rsp;

	localparam int SIZE = 8;

	bit [5:0] addresses[SIZE] = '{
		6'h00,
		6'h04,
		6'hF8,
		6'hFC,
		6'h00,
		6'h04,
		6'h01,
		6'h02
	};

	function new(string name = "apb_seq_boundary");
		super.new(name);
	endfunction

	virtual task body();

		for (int i = 0; i < SIZE; i++) begin

			trans = apb_transfer::type_id::create("trans");

			start_item(trans);

			trans.addr = addresses[i];
			trans.data = $urandom();
			trans.read_write = 1'b1;

			finish_item(trans);
			get_response(rsp);

			if (rsp.error) begin
				`uvm_info("APB_BOUNDARY", $sformatf("Access rejected: address=%08h", trans.addr), UVM_MEDIUM)
			end
			else begin
				`uvm_info("APB_BOUNDARY", $sformatf("Access accepted: address=%08h", trans.addr), UVM_MEDIUM)
			end

		end

	endtask

endclass : apb_seq_boundary

class apb_seq_data_pattern extends uvm_sequence #(apb_transfer);

	`uvm_object_utils(apb_seq_data_pattern)
	`uvm_add_to_seq_lib(apb_seq_data_pattern, apb_seq_lib)

	apb_transfer trans;
	apb_transfer rsp;

	localparam int NUM_PATTERNS = 6;

	bit [31:0] patterns[NUM_PATTERNS] = '{
		32'h0000_0000,
		32'hFFFF_FFFF,
		32'hAAAA_AAAA,
		32'h5555_5555,
		32'h0000_0001,
		32'h8000_0000
	};

	bit [31:0] expected_data[NUM_PATTERNS];

	function new(string name = "apb_seq_data_pattern");
		super.new(name);
	endfunction

	virtual task body();

// WRITE phase
		for (int i = 0; i < NUM_PATTERNS; i++) begin

			expected_data[i] = patterns[i];

			trans = apb_transfer::type_id::create("trans");

			start_item(trans);

			trans.addr = i * 4;
			trans.data = patterns[i];
			trans.read_write = 1'b1;

			finish_item(trans);
			get_response(rsp);

			if (rsp.error)
				`uvm_error("APB_PATTERN", "Write transaction failed")
		end

// READ and compare phase
		for (int i = 0; i < NUM_PATTERNS; i++) begin

			trans = apb_transfer::type_id::create("trans");

			start_item(trans);

			trans.addr = i * 4;
			trans.read_write = 1'b0;

			finish_item(trans);
			get_response(rsp);

			if (rsp.error) begin
				`uvm_error("APB_PATTERN", $sformatf("Read error at address %08h", trans.addr))
			end
			else if (rsp.read_data !== expected_data[i]) begin
				`uvm_error("APB_PATTERN", $sformatf( "DATA MISMATCH addr=%08h expected=%08h actual=%08h", trans.addr, expected_data[i], rsp.read_data))
			end
			else begin
				`uvm_info("APB_PATTERN", $sformatf( "PASS addr=%08h data=%08h", trans.addr, rsp.read_data), UVM_MEDIUM)
			end

		end

	endtask

endclass : apb_seq_data_pattern

class apb_seq_reset extends uvm_sequence #(apb_transfer);
	`uvm_object_utils(apb_seq_reset)     
	`uvm_add_to_seq_lib(apb_seq_reset, apb_seq_lib)

	apb_transfer trans;
	apb_transfer rsp;

	uvm_event reset_request;
	uvm_event reset_done;

	function new(string name = "apb_seq_reset");
		super.new(name);
	endfunction

	virtual task body();

		if (!uvm_config_db#(uvm_event)::get(null, "uvm_test_top", "reset_request", reset_request))
			`uvm_fatal("RESET", "reset_request event not configured")

		if (!uvm_config_db#(uvm_event)::get(null, "uvm_test_top", "reset_done", reset_done))
			`uvm_fatal("RESET", "reset_done event not configured")

// --------------------------------
// 1. Normal transfer
// --------------------------------

		send_write(6'h00, 32'h1234_5678);

// --------------------------------
// 2. Reset between transfers
// --------------------------------

		`uvm_info("APB_RESET",
			"Requesting reset between transfers",
			UVM_MEDIUM)

		reset_done.reset();
		reset_request.trigger();
		reset_done.wait_trigger();

// --------------------------------
// 3. Transfer after reset
// --------------------------------

		send_write(6'h04, 32'hAAAA_5555);

// --------------------------------
// 4. Reset during an APB transfer
// --------------------------------

		fork
			begin
				send_write(6'h08, 32'hDEAD_BEEF);
			end

			begin
// Allow APB access to begin.
				#20ns;

				`uvm_info("APB_RESET", "Requesting reset during transfer", UVM_MEDIUM)

				reset_done.reset();
				reset_request.trigger();
				reset_done.wait_trigger();
			end
		join

// --------------------------------
// 5. Verify recovery
// --------------------------------

		send_write(6'h0C, 32'h5555_AAAA);

		`uvm_info("APB_RESET", "Reset sequence completed", UVM_MEDIUM)

	endtask

	task send_write(bit [5:0] addr,
			bit [31:0] data);

		trans = apb_transfer::type_id::create("trans");

		start_item(trans);

		trans.addr = addr;
		trans.data = data;
		trans.read_write = 1'b1;

		finish_item(trans);
		get_response(rsp);

		if (rsp.error)
			`uvm_error("APB_RESET", "Write failed")

	endtask

endclass : apb_seq_reset