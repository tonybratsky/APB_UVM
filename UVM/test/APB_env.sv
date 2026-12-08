
`ifndef IFNDEF_GUARD_APB_ENV
`define IFNDEF_GUARD_APB_ENV

class apb_env extends uvm_env;

	`uvm_component_utils(apb_env)

	// Environment components
	apb_agent           m_agent;
	apb_scoreboard      m_scoreboard;
	apb_coverage        m_coverage;
	apb_reference_model m_reference_model;

	// RAL components
	apb_reg_block                    m_reg_block;// register struc and reg map
	apb_reg_adapter                  m_reg_adapter;//adapter that converts transactions reg2bus and bus2reg
	uvm_reg_predictor#(apb_transfer) m_reg_predictor; //receives the transactions from monitor created by UVM

	function new(string name = "apb_env",
			uvm_component parent = null);
		super.new(name, parent);
	endfunction : new

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		// Environment components
		m_agent = apb_agent::type_id::create("m_agent", this);
		m_scoreboard = apb_scoreboard::type_id::create("m_scoreboard", this);
		m_coverage = apb_coverage::type_id::create("m_coverage", this);
		m_reference_model = apb_reference_model::type_id::create("m_reference_model", this);

		// RAL register block
		m_reg_block = apb_reg_block::type_id::create("m_reg_block");
		m_reg_block.build();

		// RAL adapter
		m_reg_adapter = apb_reg_adapter::type_id::create("m_reg_adapter");

		// RAL predictor
		m_reg_predictor = uvm_reg_predictor#(apb_transfer)::type_id::create("m_reg_predictor", this);

	endfunction : build_phase

	virtual function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);

		// Monitor -> Coverage
		m_agent.mon_ap.connect(m_coverage.analysis_export);

		// RAL predictor configuration
		m_reg_predictor.map = m_reg_block.default_map; //convert a bus address to the corresponding register address
		m_reg_predictor.adapter = m_reg_adapter;

		// Disable automatic prediction
		m_reg_block.default_map.set_auto_predict(0);

		// Monitor -> RAL Predictor
		m_agent.mon_ap.connect(m_reg_predictor.bus_in);

		if (m_agent.get_is_active() == UVM_ACTIVE) begin

			// Monitor -> Scoreboard
			m_agent.mon_ap.connect(m_scoreboard.mon_imp);

			// Driver -> Reference Model
			m_agent.drv_ap.connect(m_reference_model.analysis_export);

			// Reference Model -> Scoreboard
			m_reference_model.exp_ap.connect(m_scoreboard.drv_imp);

			// RAL -> APB Sequencer
			//This line tells the RAL register map which sequencer to send transactions to and which adapter to use to convert them into APB transactions.
			m_reg_block.default_map.set_sequencer(m_agent.m_sequencer,m_reg_adapter);

		end

	endfunction : connect_phase

endclass : apb_env

`endif
