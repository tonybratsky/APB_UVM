
`uvm_analysis_imp_decl(_drv)
`uvm_analysis_imp_decl(_mon)

class apb_scoreboard extends uvm_scoreboard;
	`uvm_component_utils(apb_scoreboard)

	// TLM analysis ports
	uvm_analysis_imp_drv #(apb_transfer, apb_scoreboard) drv_imp;
	uvm_analysis_imp_mon #(apb_transfer, apb_scoreboard) mon_imp;

	// Queues to store transactions
	apb_transfer drv_queue[$];
	apb_transfer mon_queue[$];

	// Scoreboard statistics
	int total_transactions = 0;
	int drv_transactions = 0;
	int mon_transactions = 0;
	int passed = 0;
	int failed = 0;
	bit dbg;

	function new(string name, uvm_component parent);
		super.new(name, parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		drv_imp = new("drv_imp", this);
		mon_imp = new("mon_imp", this);
	endfunction

	// Write method for driver transactions (expected)
	function void write_drv(apb_transfer txn);
		apb_transfer txn_copy;

		if (!$cast(txn_copy, txn.clone()))
			`uvm_fatal("SCB/DRV", "Transaction clone failed")

		drv_queue.push_back(txn_copy);
		drv_transactions++;

		if (dbg)
			`uvm_info("SCB/DRV", $sformatf("Expected transaction:\n%s", txn_copy.sprint()), UVM_HIGH)

		check_transaction();
	endfunction

	// Write method for monitor transactions (actual)
	function void write_mon(apb_transfer txn);
		apb_transfer txn_copy;

		if (!$cast(txn_copy, txn.clone()))
			`uvm_fatal("SCB/MON", "Transaction clone failed")

		mon_queue.push_back(txn_copy);
		mon_transactions++;

		if (dbg)
			`uvm_info("SCB/MON", $sformatf("Actual transaction:\n%s", txn_copy.sprint()), UVM_HIGH)

		check_transaction();
	endfunction

	// Transaction comparison logic
	protected function void check_transaction();

		apb_transfer expected;
		apb_transfer actual;

		while (drv_queue.size() > 0 && mon_queue.size() > 0) begin

			expected = drv_queue.pop_front();
			actual   = mon_queue.pop_front();

			total_transactions++;

			if (compare_transactions(expected, actual)) begin
				passed++;
				
				`uvm_info("SCB", $sformatf("%sPASS Transaction matched!%s", `COLOR_GREEN, `COLOR_RESET), UVM_MEDIUM)
				
				if (dbg)

					`uvm_info("SCB", $sformatf("%sPASS Transaction matched!\nExpected:\n%s\nActual:\n%s%s", `COLOR_GREEN, expected.sprint(), actual.sprint(), `COLOR_RESET), UVM_MEDIUM)
			end
			else begin
				failed++;
				
				`uvm_error("SCB", $sformatf("%sFAIL Transaction mismatch!%s", `COLOR_RED, `COLOR_RESET))
				
				if (dbg)
				`uvm_error("SCB", $sformatf("%sFAIL Transaction mismatch!\nExpected:\n%s\nActual:\n%s%s", `COLOR_RED, expected.sprint(), actual.sprint(), `COLOR_RESET))
			end
		end

	endfunction

	// Detailed comparison method
	protected function bit compare_transactions(
			apb_transfer exp,
			apb_transfer act
		);

		bit success = 1;

		if (exp.addr !== act.addr) begin
			`uvm_error("SCB/CMP",
				$sformatf("Address mismatch - Exp: %h, Act: %h",
					exp.addr, act.addr))
			success = 0;
		end

		if (exp.read_write !== act.read_write) begin
			`uvm_error("SCB/CMP", $sformatf("Direction mismatch - Exp: %b, Act: %b", exp.read_write, act.read_write))
			success = 0;
		end

		if (exp.data !== act.data) begin
			`uvm_error("SCB/CMP",
				$sformatf("Data mismatch - Exp: %h, Act: %h",
					exp.data, act.data))
			success = 0;
		end

		if (exp.error !== act.error) begin
			`uvm_error("SCB/CMP",
				$sformatf("Error mismatch - Exp: %b, Act: %b",
					exp.error, act.error))
			success = 0;
		end

		return success;

	endfunction

	// Report final results
	function void report_phase(uvm_phase phase);
		string summary;
		int unmatched;
		int total_checked;

		super.report_phase(phase);

		// Check for unmatched transactions
		unmatched = drv_queue.size() + mon_queue.size();

		if (unmatched > 0) begin
			failed += unmatched;

			`uvm_error("SCB/QUEUE",
				$sformatf("Unmatched transactions: DRV=%0d, MON=%0d",
					drv_queue.size(), mon_queue.size()))
		end

		// Verify transaction counts
		if (drv_transactions != mon_transactions) begin
			`uvm_error("SCB/COUNT",
				$sformatf("Transaction count mismatch: DRV=%0d MON=%0d",
					drv_transactions, mon_transactions))
		end

		// Check that the scoreboard received traffic
		if (total_transactions == 0) begin
			`uvm_error("SCB/EMPTY", "No APB transactions were compared")
		end

		total_checked = passed + failed;

		summary = "\n\n\n--- SCOREBOARD SUMMARY ---\n";
		summary = {summary, $sformatf("Driver Transactions: %0d\n", drv_transactions)};
		summary = {summary, $sformatf("Monitor Transactions: %0d\n", mon_transactions)};
		summary = {summary, $sformatf("Total Transactions: %0d\n", total_checked)};
		summary = {summary, $sformatf("Passed: %0d\n", passed)};
		summary = {summary, $sformatf("Failed: %0d\n", failed)};
		summary = {summary, $sformatf("Driver Queue: %0d\n", drv_queue.size())};
		summary = {summary, $sformatf("Monitor Queue: %0d\n", mon_queue.size())};
		summary = {summary, $sformatf("Pass Rate: %0.1f%%\n",
				(total_checked > 0) ? (100.0 * passed / total_checked) : 0.0)};

		`uvm_info("SCB/REPORT", summary, UVM_MEDIUM)

	endfunction
endclass