
`ifndef IFNDEF_GUARD_APB_PROTOCOL_CHECKER
`define IFNDEF_GUARD_APB_PROTOCOL_CHECKER

module apb_protocol_checker (
    apb_csr_interface vif
);

    default clocking cb @(posedge vif.pclk);
    endclocking

    default disable iff (!vif.prstn);

    // ------------------------------------------------
    // A_APB_001: PENABLE requires PSEL
    // ------------------------------------------------

    a_enable_requires_select:
        assert property (vif.penable |-> vif.psel)
        else $error("APB: PENABLE without PSEL");


    // ------------------------------------------------
    // A_APB_002: SETUP must transition to ACCESS
    // ------------------------------------------------

    a_setup_to_access:
        assert property ((vif.psel && !vif.penable)|=>(vif.psel && vif.penable))
        else $error("APB: Invalid SETUP to ACCESS");


    // ------------------------------------------------
    // A_APB_003: ACCESS must terminate after completion
    // ------------------------------------------------

    a_access_complete:
        assert property ((vif.psel && vif.penable && vif.pready)|=>!vif.penable)
        else $error("APB: ACCESS continued after completion");


    // ------------------------------------------------
    // A_APB_004: ACCESS continues during wait states
    // ------------------------------------------------

    a_wait_state:
        assert property ((vif.psel && vif.penable && !vif.pready)|=>(vif.psel && vif.penable))
        else $error("APB: ACCESS terminated before PREADY");


    // ------------------------------------------------
    // A_APB_005: Address and direction stability
    // ------------------------------------------------

    a_control_stable:
        assert property ((vif.psel && (!vif.penable || !vif.pready))|=>$stable({vif.paddr, vif.pwrite}))
        else $error("APB: Address or direction changed");


    // ------------------------------------------------
    // A_APB_006: Write data and strobe stability
    // ------------------------------------------------

    a_write_data_stable:
        assert property ((vif.psel && vif.pwrite &&(!vif.penable || !vif.pready))|=>$stable({vif.pwdata, vif.pwstrb}))
        else $error("APB: Write data or strobes changed");


    // ------------------------------------------------
    // A_APB_007: Read strobes must be zero
    // ------------------------------------------------

    a_read_strobes:
        assert property ((vif.psel && !vif.pwrite)|->(vif.pwstrb == '0))
        else $error("APB: Write strobes active during read");


    // ------------------------------------------------
    // A_APB_008: Control signals must be known
    // ------------------------------------------------

    a_control_known:
        assert property (!$isunknown({vif.psel, vif.penable}))
        else $error("APB: Unknown control signals");


    // ------------------------------------------------
    // A_APB_009: Write signals must be known
    // ------------------------------------------------

    a_write_signals_known:
        assert property ((vif.psel && vif.pwrite)|->!$isunknown({vif.paddr,vif.pwdata,vif.pwstrb}))
        else $error("APB: Unknown write signals");

endmodule : apb_protocol_checker

`endif
