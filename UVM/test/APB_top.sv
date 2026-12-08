`timescale 1ns/1ps;

import uvm_pkg::*;
`include "uvm_macros.svh"
import mk_pkg::*;

module top();

	wire pclk;
	wire prstn;

	parameter real CNTROL_APB_FREQ_MHz = 100;
	parameter int CNTROL_APB_RESET_cycles = 8;

	sync#(.FREQ_MHz(CNTROL_APB_FREQ_MHz), .RESET_cycles(CNTROL_APB_RESET_cycles)) apb_sync(.clk(pclk), .resetn(prstn));

	apb_csr_interface apb_csr_if(.pclk(pclk), .prstn(prstn));

	apb_protocol_checker u_apb_protocol_checker (.vif(apb_csr_if));

	apb_csr dut (

		.aclk(pclk),
		.aresetn(prstn),

		.s_csr_psel(apb_csr_if.psel),
		.s_csr_penable(apb_csr_if.penable),
		.s_csr_pwrite(apb_csr_if.pwrite),
		.s_csr_paddr(apb_csr_if.paddr),
		.s_csr_pwdata(apb_csr_if.pwdata),
		.s_csr_prdata(apb_csr_if.prdata),
		.s_csr_pready(apb_csr_if.pready)  ,
		.s_csr_pslverr(apb_csr_if.pslverr),

		.control(),
		.pulse(),
		.status(),
		.loop_back(1)
	);


	initial begin
		// Configure driver virtual interface
		uvm_config_db#(virtual apb_csr_interface.driver_mp) ::set(null, "*", "vif", apb_csr_if);
		uvm_config_db#(virtual apb_csr_interface.monitor_mp)::set(null,"uvm_test_top.m_env.m_agent.m_monitor","vif",apb_csr_if);

		run_test("apb_tst");

	end

//  initial begin
//      #5000ns;
//      $finish();
//  end

endmodule 