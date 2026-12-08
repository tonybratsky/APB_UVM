`ifndef IFNDEF_GUARD_APB_REFERENCE_MODEL
`define IFNDEF_GUARD_APB_REFERENCE_MODEL

class apb_reference_model extends uvm_subscriber #(apb_transfer);
    `uvm_component_utils(apb_reference_model)

    // Output analysis port
    uvm_analysis_port #(apb_transfer) exp_ap;

    // Register configuration
    localparam int NUM_REGS = 16;
    localparam int DATA_WIDTH = 32;

    // Expected register contents
    logic [DATA_WIDTH-1:0] registers[NUM_REGS];

    function new(string name = "apb_reference_model",uvm_component parent = null);
        super.new(name, parent);

        exp_ap = new("exp_ap", this);
        reset_model();

    endfunction

    // Reset expected register contents
    virtual function void reset_model();

        foreach (registers[i])
            registers[i] = '0;

    endfunction

    // Receive transaction from driver
    virtual function void write(apb_transfer t);

        apb_transfer expected;
        int unsigned reg_addr;

        expected = apb_transfer::type_id::create("expected");

        expected.addr       = t.addr;
        expected.read_write = t.read_write;
        expected.data       = t.data;
        expected.read_data  = '0;
        expected.error      = 0;

        // Convert byte address to register index
        reg_addr = t.addr >> 2;

        if (reg_addr >= NUM_REGS) begin

            expected.error = 1;

        end else begin

            if (t.read_write) begin

                // WRITE operation
                registers[reg_addr] = t.data;

                `uvm_info("APB_REF",$sformatf("WRITE: addr=%h data=%h",t.addr, t.data), UVM_HIGH)

            end else begin

                // READ operation
                expected.read_data = registers[reg_addr];

                `uvm_info("APB_REF",$sformatf("READ: addr=%h expected=%h",t.addr, expected.read_data),UVM_HIGH)

            end

        end

        // Send expected transaction to scoreboard
        exp_ap.write(expected);

    endfunction

endclass

`endif
