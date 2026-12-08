`ifndef IFNDEF_GUARD_APB_REG_ADAPTER
`define IFNDEF_GUARD_APB_REG_ADAPTER

class apb_reg_adapter extends uvm_reg_adapter;
    `uvm_object_utils(apb_reg_adapter)

    function new(string name = "apb_reg_adapter");
        super.new(name);
        supports_byte_enable = 0;
        provides_responses   = 1;

    endfunction : new

    // RAL -> APB transaction
    virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);

        apb_transfer tr;

        tr = apb_transfer::type_id::create("tr");

        tr.addr = 6'(rw.addr);
        tr.read_write = (rw.kind == UVM_WRITE);

        if (rw.kind == UVM_WRITE)
            tr.data = 32'(rw.data);

        return tr;

    endfunction : reg2bus


    // APB transaction -> RAL
    virtual function void bus2reg( uvm_sequence_item bus_item, ref uvm_reg_bus_op rw );

        apb_transfer tr;

        if (!$cast(tr, bus_item)) begin
            `uvm_fatal("APB_ADAPTER", "Invalid APB transaction type")
            return;
        end

        rw.addr = uvm_reg_addr_t'(tr.addr);
        rw.kind = tr.read_write ? UVM_WRITE : UVM_READ;
        rw.n_bits = 32;
        rw.byte_en = '1;

        if (tr.read_write)
            rw.data = uvm_reg_data_t'(tr.data);
        else
            rw.data = uvm_reg_data_t'(tr.read_data);

        rw.status = tr.error ? UVM_NOT_OK : UVM_IS_OK;

    endfunction : bus2reg

endclass : apb_reg_adapter

`endif
