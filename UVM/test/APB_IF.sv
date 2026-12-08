interface apb_csr_interface #(
		parameter int ADDR_WIDTH  = 6,
		parameter int DATA_FACTOR = 2
	)(
		input logic pclk,
		input logic prstn
	);

	localparam int DATA_BYTES = 1 << DATA_FACTOR;
	localparam int DATA_WIDTH = DATA_BYTES << 3;

	typedef logic [ADDR_WIDTH-1:0] addr_t;
	typedef logic [DATA_WIDTH-1:0] data_t;
	typedef logic [DATA_BYTES-1:0] strb_t;

	logic  psel;
	logic  penable;
	logic  pwrite;
	addr_t paddr;
	data_t pwdata;
	strb_t pwstrb;

	logic  pready;
	data_t prdata;
	logic  pslverr;

	// Master driver clocking block
	clocking drv_cb @(posedge pclk);
		default input #1step output #0;

		output psel, penable, pwrite, paddr, pwdata, pwstrb;
		input  pready, prdata, pslverr;
	endclocking

	// Monitor clocking block
	clocking mon_cb @(posedge pclk);
		default input #1step;

		input psel, penable, pwrite, paddr, pwdata, pwstrb;
		input pready, prdata, pslverr;
	endclocking

	// UVM master driver
	modport driver_mp (
		clocking drv_cb,
		input pclk, prstn
	);

	// UVM monitor
	modport monitor_mp (
		clocking mon_cb,
		input prstn,pclk
	);

endinterface