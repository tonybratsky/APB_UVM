package apb_pkg;

typedef struct packed {
	logic [31:0] addr   ;
	logic        sel    ;
	logic        enable ;
	logic        write  ;
	logic [ 3:0] wstrb  ;
	logic [31:0] wdata  ;
	logic [31:0] rdata  ;
	logic        ready  ;
	logic        slverr ;
} apb_t;

endpackage : apb_pkg
