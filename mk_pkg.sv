package mk_pkg;


	// UVM macros
	`include "uvm_macros.svh"
	// UVM class library compiled in a package
	import uvm_pkg::*;

	// Configuration object
//  `include "uvc_company_uvc_name_config_obj.svh"
	// Sequence item
	`include "APB_transfer.sv"
	// Sequence
	`include "APB_seq.sv"
	// Sequencer
	`include "APB_seqr.sv"
	// Driver
	`include "APB_driver.sv"
	//Monitor
	`include "APB_monitor.sv"
	// Agent
	`include "APB_agent.sv"
	//Scoreboard
	`include "APB_scoreboard.sv"
	// Environment
	`include "APB_env.sv"
	// Sequence library
	`include "APB_tst.sv"


endpackage :mk_pkg
