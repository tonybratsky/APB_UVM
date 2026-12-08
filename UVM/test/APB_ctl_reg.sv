
`ifndef IFNDEF_GUARD_APB_REG_MODEL
`define IFNDEF_GUARD_APB_REG_MODEL

class apb_ctl_reg extends uvm_reg;

    `uvm_object_utils(apb_ctl_reg)

    rand uvm_reg_field data;

    function new(string name = "apb_ctl_reg");

        super.new(name, 32, 0);

    endfunction : new

    virtual function void build();

        data = uvm_reg_field::type_id::create("data");

        data.configure(
            this,       // Parent register
            32,         // Field width
            0,          // LSB position
            "RW",       // Access type
            0,          // Volatile
            '0,      // Reset value
            1,          // Has reset
            1,          // Is randomizable
            0           // Individually accessible
        );

    endfunction : build

endclass : apb_ctl_reg

`endif