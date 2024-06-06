interface apb_csr_interface (input logic pclk, prstn);

	parameter int ADDR_WIDTH = 6;
	parameter int DATA_FACTOR = 2;

	localparam int DATA_BYTES = 1 << DATA_FACTOR;
	localparam int DATA_WIDTH = DATA_BYTES << 3;

	typedef logic [ADDR_WIDTH-1:0] addr_t;
	typedef logic [DATA_WIDTH-1:0] data_t;
	typedef logic [DATA_BYTES-1:0] strb_t;

	logic  psel    ;
	logic  penable ;
	logic  pwrite  ;
	addr_t paddr   ;
	data_t pwdata  ;
	strb_t pwstrb  ;

	logic  pready  ;
	data_t prdata  ;
	logic  pslverr ;
	
	modport driver_mp(
		input  pclk, prstn, psel, penable, pwrite, paddr, pwdata, pwstrb,
		output pready, prdata, pslverr
		);

endinterface;