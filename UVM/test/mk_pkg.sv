package mk_pkg;
	import uvm_pkg::*;
	`include "uvm_macros.svh"

	// Include the APB_transfer.sv file
	`include "APB_transfer.sv"

	// Include the apb_seq_lib.sv file
	`include "APB_seq_lib.sv"

	// Include other files
	`include "APB_reg_adapter.sv"
	`include "APB_ctl_reg.sv"
	`include "APB_reg_block.sv"
	`include "APB_seq.sv"
	`include "APB_seqr.sv"
	`include "APB_driver.sv"
	`include "APB_monitor.sv"
	`include "APB_agent.sv"
	`include "APB_scoreboard.sv"
	`include "APB_coverage.sv"
	`include "APB_reference_model.sv"
	`include "APB_env.sv"
	`include "APB_tst.sv"
	

endpackage : mk_pkg