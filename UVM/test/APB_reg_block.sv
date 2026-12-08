`ifndef IFNDEF_GUARD_APB_REG_BLOCK
`define IFNDEF_GUARD_APB_REG_BLOCK

class apb_reg_block extends uvm_reg_block;
    `uvm_object_utils(apb_reg_block)

    rand apb_ctl_reg ctl[16];

    function new(string name = "apb_reg_block");
        super.new(name, UVM_NO_COVERAGE);
    endfunction : new

    virtual function void build();

        // Create APB address map (*,Base address, Bus width in bytes, *, Byte addressing)
        default_map = create_map("apb_map", 'h0, 4, UVM_LITTLE_ENDIAN, 1);

        // Create control registers
        foreach (ctl[i]) begin

            ctl[i] = apb_ctl_reg::type_id::create($sformatf("ctl_%0d", i));

            ctl[i].configure(this);
            ctl[i].build();

            // Assign register address
            default_map.add_reg(ctl[i], i * 4, "RW");

        end

        // Finalize register model
        lock_model();

        // Initialize register mirror
        reset();

    endfunction : build

endclass : apb_reg_block

`endif
