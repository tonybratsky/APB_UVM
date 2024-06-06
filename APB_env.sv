/******************************************************************************
 * DVT CODE TEMPLATE: env
 * Created by anton on Oct 3, 2023
 * uvc_company = uvc_company, uvc_name = uvc_name
 *******************************************************************************/

`ifndef IFNDEF_GUARD_uvc_company_uvc_name_env
`define IFNDEF_GUARD_uvc_company_uvc_name_env

//------------------------------------------------------------------------------
//
// CLASS: uvc_company_uvc_name_env
//
//------------------------------------------------------------------------------

class apb_env extends uvm_env;
	
	// Components of the environment
	apb_agent      my_agent;
	apb_scoreboard m_scoreboard;

	`uvm_component_utils(apb_env)

	function new(string name ="apb_env", uvm_component parent);
		super.new(name, parent);
	endfunction : new

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		// Create the agent
		my_agent = apb_agent::type_id::create("my_agent", this);
		
		m_scoreboard = apb_scoreboard::type_id::create("m_scoreboard",this);

	endfunction : build_phase
	
	virtual function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
	
		my_agent.m_monitor.m_anlysis_port.connect(m_scoreboard.scoreboard_mon);
		my_agent.m_driver.apb_a_port.connect(m_scoreboard.scoreboard_drv);
			
	endfunction : connect_phase

endclass : apb_env

`endif // IFNDEF_GUARD_uvc_company_uvc_name_env
