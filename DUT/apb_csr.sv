module apb_csr (
//  AXI System Synchronization slave
		aclk          ,
		aresetn       ,
//  APB peripheral bus slave
		s_csr_psel    ,
		s_csr_penable ,
		s_csr_paddr   , // select byte
		s_csr_pwrite  ,
		s_csr_pwdata  ,
		s_csr_prdata  ,
		s_csr_pready  ,
		s_csr_pslverr ,
// testing
		loop_back     ,
//  CSR registers
		control       ,
		pulse         , // last register
		status          // all
	);

	import apb_pkg::*;

	parameter int APB_BYTE_ADDRESS_WIDTH =  6;
	parameter bit [31:0] TEST_PULSE_MASK = '0;

	localparam int NoB = 1 << APB_BYTE_ADDRESS_WIDTH; //64 Number of Bits
	localparam int NoR = NoB >> 2; //16 Number of Registers
	localparam int AM = APB_BYTE_ADDRESS_WIDTH - 1;//5 Address most significant bit
	localparam int RM = AM  - 2;//3 Register Most significant bit

	localparam int SM = NoR - 1;// 16 Status Most significant bit
	localparam int CM = SM  - 1;// 15 Control Most significant bit

	typedef logic [AM:0]        csr_address_t   ;
	typedef logic [RM:0]        csr_selector_t  ;
	typedef logic [CM:0][31:0]  csr_control_t   ;
	typedef logic       [31:0]  csr_pulse_t     ;
	typedef logic [SM:0][31:0]  csr_status_t    ; // all regs

// port declarations
//  AXI System Synchronization slave
	input  logic            aclk            ;
	input  logic            aresetn         ;
//  APB peripheral bus slave
	input  logic [AM:0]     s_csr_paddr     ; // 8 words, 32 bytes
	input  logic            s_csr_psel      ;
	input  logic            s_csr_penable   ;
	input  logic            s_csr_pwrite    ;
	input  logic [31:0]     s_csr_pwdata    ;
	output logic [31:0]     s_csr_prdata    ;
	output logic            s_csr_pready    ;
	output logic            s_csr_pslverr   ;
//  control
	output csr_control_t    control         ;// array
	output csr_pulse_t      pulse           ;
	input  csr_status_t     status          ; // read back array

	input                   loop_back       ; // testing

	logic wr_0r, wr_1r, lb_1r;

	csr_control_t   ctl     ;
	csr_pulse_t     pls_mask;// mask
	csr_pulse_t     pls_os  ;// one-shot
	csr_pulse_t     pls_fb  ;// feedback toggle
	csr_status_t    sts     ;

	apb_t apb;

	always_comb begin
		apb = '0;
		apb = '{
			addr   : s_csr_paddr        ,
			sel    : s_csr_psel         ,
			enable : s_csr_penable      ,
			write  : s_csr_pwrite       ,
			wstrb  : {4{s_csr_pwrite}}  ,
			wdata  : s_csr_pwdata       ,
			rdata  : s_csr_prdata       ,
			ready  : s_csr_pready       ,
			slverr : s_csr_pslverr
		};
	end

	wire csr_read  = apb.sel & ~apb.write;
	wire csr_write = apb.sel &  apb.write & ~apb.enable;

	wire [RM:0] csr_addr  = apb.addr[AM:2]; // register index
	wire [31:0] csr_wdata = apb.wdata;

	wire sel_last = &csr_addr;

	wire wr_0 = csr_write & !sel_last;
	wire wr_1 = csr_write &  sel_last;

// single clock cycle
	wire wr_ctl = ~wr_0r & wr_0;
	wire wr_pls = ~wr_1r & wr_1; // one clock cycle rising edge of wr_1
	wire lb_pls =  lb_1r ^ loop_back; // both edges start and end of loop back testing

	always_ff @(posedge aclk) if(~aresetn) begin
			wr_0r   <= '0;
			wr_1r   <= '0;
			lb_1r   <= '0;
			ctl     <= '0;
			pls_os  <= '0;
			pls_fb  <= '0;
			pulse   <= '0;
		end else begin
			wr_0r   <= wr_0;//generate pulls
			wr_1r   <= wr_1;//generate pulls
			lb_1r   <= loop_back;//generate pulls
			if(lb_pls) ctl <= '0; else // automatically clear control after test
				if(wr_ctl) ctl[csr_addr] <= csr_wdata;
			pls_os  <= wr_pls ? csr_wdata : '0; // pulls one shot
			pls_fb  <= (pls_os ^ pls_fb); // feed back pulls that was written last
			pulse   <= pls_os & ~pls_mask;
		end

	assign pls_mask = loop_back ? TEST_PULSE_MASK : '0; // if not test then pass
	assign control  = loop_back ? '0 : ctl;
	assign sts      = loop_back ? {pls_fb, ctl} : status; // get last pulls data written and control 

	assign s_csr_prdata  = sts[csr_addr];
	assign s_csr_pready  = s_csr_psel & s_csr_penable;
	assign s_csr_pslverr = 1'b0;

// synthesis translate_off

	bit DEBUG = 1;

	initial if(DEBUG) info;

	task info;
		begin
			$display("APB_BYTE_ADDRESS_WIDTH %0d, Number of Registers %0d, Control MSB %d (%0d bits), Status MSB %d (%0d bits)",
				APB_BYTE_ADDRESS_WIDTH, NoR, CM, $bits(csr_control_t), SM, $bits(csr_status_t));
		end
	endtask : info

// synthesis translate_on

endmodule : apb_csr

