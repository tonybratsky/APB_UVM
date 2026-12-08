
`uvm_analysis_imp_decl(_drv)
`uvm_analysis_imp_decl(_mon)

class apb_scoreboard extends uvm_scoreboard;
	// TLM analysis FIFOs that fetch data from the monitor
	uvm_analysis_imp_mon #(apb_transfer, apb_scoreboard) scoreboard_mon;
	uvm_analysis_imp_drv #(apb_transfer, apb_scoreboard) scoreboard_drv;

	apb_transfer que_txn_drv [$];
	apb_transfer que_txn_mon [$];

	apb_transfer apb_txn_write;
	apb_transfer apb_txn_read;

	apb_transfer drv_txn;
	apb_transfer mon_txn;

	uvm_comparer comparer;

	`uvm_component_utils(apb_scoreboard)

	function new(string name, uvm_component parent);
		super.new(name, parent);
	endfunction : new

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		drv_txn = apb_transfer::type_id::create("drv_txn", this);
		mon_txn = apb_transfer::type_id::create("mon_txn", this);

		scoreboard_mon = new("scoreboard_mon", this);
		scoreboard_drv = new("scoreboard_drv", this);
		comparer       = new();

	endfunction : build_phase

	virtual function void write_mon (apb_transfer mon_txn);
		$display("WRITE MONITOR");
		que_txn_mon.push_back(mon_txn);
		memory_verify(mon_txn);
		//mon_txn.print();
	endfunction :  write_mon

	virtual function void write_drv (apb_transfer drv_txn);
		$display("WRITE DRIVER");
		que_txn_drv.push_back(drv_txn);
		//drv_txn.print();
	endfunction :  write_drv
	
	protected task memory_verify (apb_transfer mon_txn);
		
		apb_txn_write = que_txn_drv.pop_front();
		
		if (mon_txn.addr == apb_txn_write.addr)
			`uvm_info(get_type_name(), $sformatf("PASS ADDRES Ox%h Ox%h", mon_txn.addr, apb_txn_write.addr), UVM_LOW)
		else 
			`uvm_info(get_type_name(), $sformatf("FAIL ADDRES Ox%h Ox%h", mon_txn.addr, apb_txn_write.addr), UVM_LOW)
		
		if (mon_txn.data == apb_txn_write.data)
			`uvm_info(get_type_name(), $sformatf("PASS DATA Ox%h Ox%h", mon_txn.data, apb_txn_write.data), UVM_LOW)
		else 
			`uvm_info(get_type_name(), $sformatf("FAIL DATA Ox%h Ox%h", mon_txn.data, apb_txn_write.data), UVM_LOW)
		
//		forever begin
//			wait (que_txn_mon.size())
//				apb_txn_write = que_txn_drv.pop_front();
//				apb_txn_read  = que_txn_mon.pop_front();
//				compare_txn();
//		
//		end
		
	endtask : memory_verify

	task compare_txn ();

		`uvm_info("COMPARE TXN", "compare obj", UVM_LOW)
		if (comparer.compare_object("apb_transfer", apb_txn_write, apb_txn_read))
			`uvm_info("RESULT", "PASS", UVM_LOW)
		else begin
			`uvm_info("RESULT", "FAIL", UVM_LOW)
//           apb_txn_write.print();
//           apb_txn_read.print();
		end
	endtask : compare_txn

endclass : apb_scoreboard
