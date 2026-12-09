# APB UVM project — conversation handover

## Instructions for the next ChatGPT conversation
Continue developing my SystemVerilog APB UVM verification environment. Use the following context, retain my existing class and signal names, explain new components and connections, and provide practical SystemVerilog examples. Ask for current source code when exact behavior is uncertain. Do not assume proposed code has been compiled or implemented.

## Project and tools
- SystemVerilog UVM, Questa/ModelSim, DVT.
- Package: `mk_pkg`, importing `uvm_pkg::*` and including `uvm_macros.svh`.
- APB byte address width: 6 bits. Data width: 32 bits.
- Register index: `addr >> 2`, equivalent to `addr[5:2]`.
- 16 word locations, 0x00 through 0x3C in steps of four.
- Assumed 15 ordinary RW control registers (0x00–0x38), last location 0x3C special pulse register. Confirm exact read mux and error behavior from RTL.

## Existing components
`APB_transfer.sv`, `APB_seq_lib.sv`, `APB_seq.sv`, `APB_seqr.sv`, `APB_driver.sv`, `APB_monitor.sv`, `APB_agent.sv`, `APB_scoreboard.sv`, `APB_coverage.sv`, `APB_reference_model.sv`, `APB_env.sv`, `APB_tst.sv`, APB protocol checker.
RAL files discussed/started: `APB_ctl_reg.sv` (also called APB_reg_model.sv in examples), `APB_reg_block.sv`, `APB_reg_adapter.sv`. Proposed `APB_reg_seq.sv`. Predictor is provided by UVM. Confirm actual latest file contents before editing.

## Transaction and agent
`apb_transfer` fields: addr (6 bits), data (32-bit write data), read_write (1 write, 0 read), read_data (32-bit read data), error, begin_time.
Agent contains `m_driver`, `m_sequencer`, `m_monitor`. Monitor always exists; driver/sequencer only in active mode. Agent analysis ports `mon_ap` and `drv_ap`. Driver output `apb_a_port`, monitor output `m_analysis_port`.
Driver seq_item_port connects to sequencer seq_item_export. Monitor publishes completed transfers; driver must publish both read and write requests to reference model, not just writes.
Driver response handling: previous implementation used item_done() and put_response(req). RAL adapter provides_responses must match actual driver behavior. Prefer a separate response with set_id_info(req) if returning a response. Ensure sequences consume responses appropriately.

## Protocol checking
Sample completed transfer at rising PCLK with PSEL && PENABLE && PREADY and reset inactive. Setup one cycle then access; hold controls stable during waits; end access after completion. Previously saw repeated monitor transactions because ACCESS held too long, and unknown PWSTRB. Fix driver, not monitor suppression. Drive at falling edge or use correctly configured clocking blocks. Capture PRDATA and PSLVERR on completion. Handle timeout and reset explicitly.
Assertions include enable requires select (single-slave assumption), setup to access, access completion, wait state, stable address/direction/write data/strobes, zero strobes on read, known controls and write signals. Default clocking @(posedge vif.pclk); default disable iff (!vif.prstn). |-> same sampled cycle for single-cycle antecedent; |=> next cycle.

## Coverage
`apb_coverage extends uvm_subscriber #(apb_transfer)`; inherited analysis_export is actually uvm_analysis_imp. write(t) assigns txn=t and calls apb_cg.sample(). Monitor connects to coverage.analysis_export. Coverpoints direction, address (16 aligned locations), error, write data iff write. Cross direction/address and direction/error. Explicit bins for zero, all ones, AAAAAAAA, 55555555, other. Default bins do not count toward coverage. get_inst_coverage() returns 0–100 percent, not proof of correctness.

## Reference model
Extends uvm_subscriber #(apb_transfer), inherits input analysis_export; explicitly creates output uvm_analysis_port #(apb_transfer) exp_ap. Receives intended driver requests and sends one predicted transaction for each read AND write. Scoreboard compares against monitor transactions. Remove direct driver-to-scoreboard connection to avoid duplicate expected transactions.

Initial proposed code (simplified, not full RTL model):
```systemverilog
class apb_reference_model extends uvm_subscriber #(apb_transfer);
    `uvm_component_utils(apb_reference_model)
    uvm_analysis_port #(apb_transfer) exp_ap;
    localparam int NUM_REGS = 16;
    logic [31:0] registers[NUM_REGS];
    function new(string name="apb_reference_model", uvm_component parent=null);
        super.new(name,parent);
        exp_ap = new("exp_ap",this);
        reset_model();
    endfunction
    virtual function void reset_model();
        foreach(registers[i]) registers[i]='0;
    endfunction
    virtual function void write(apb_transfer t);
        apb_transfer expected;
        int unsigned reg_addr;
        expected=apb_transfer::type_id::create("expected");
        expected.addr=t.addr;
        expected.read_write=t.read_write;
        expected.data=t.data;
        expected.read_data='0;
        expected.error=0;
        reg_addr=t.addr >> 2;
        if(reg_addr>=NUM_REGS) expected.error=1;
        else if(t.read_write) registers[reg_addr]=t.data;
        else expected.read_data=registers[reg_addr];
        exp_ap.write(expected);
    endfunction
endclass
```
Limitations: assumes all requests complete successfully, full-width writes, zero reset, all 16 locations ordinary RW. Special pulse register is NOT actually ordinary RW; do not use this simplified prediction for special register tests without fixing it. Six-bit addresses cannot exceed 15 after shift, so range check does not establish actual PSLVERR policy. Unaligned addresses alias under shift unless DUT rejects them. Need runtime reset notification, abort handling and loopback modeling.
Scoreboard uses drv_imp (expected) and mon_imp (actual), with queues and order-independent arrival handling. Compare address, direction, error, write data for writes, read_data for successful reads. Optional rename drv_imp to exp_imp and mon_imp to act_imp, including corresponding macros/write methods. Monitor must capture PRDATA in read_data.

## Relevant RTL previously discussed
```systemverilog
wire wr_0 = csr_write & !sel_last;
wire wr_1 = csr_write & sel_last;
wire wr_ctl = ~wr_0r & wr_0;
wire wr_pls = ~wr_1r & wr_1;
wire lb_pls = lb_1r ^ loop_back;
always_ff @(posedge aclk) if(~aresetn) begin
    wr_0r <= '0; wr_1r <= '0; lb_1r <= '0;
    ctl <= '0; pls_os <= '0; pls_fb <= '0; pulse <= '0;
end else begin
    wr_0r <= wr_0; wr_1r <= wr_1; lb_1r <= loop_back;
    if(lb_pls) ctl <= '0;
    else if(wr_ctl) ctl[csr_addr] <= csr_wdata;
    pls_os <= wr_pls ? csr_wdata : '0;
    pls_fb <= (pls_os ^ pls_fb);
    pulse <= pls_os & ~pls_mask;
end
```
`pls_mask = loop_back ? TEST_PULSE_MASK : '0`; `control = loop_back ? '0 : ctl`. Loopback transitions clear ctl. Pulse feedback toggles based on previous pls_os; pulse output has clocked latency. APB bus record wstrb is `{4{s_csr_pwrite}}`, full writes only. Exact readback and error logic not yet confirmed.

## RAL — latest implementation discussion
RAL is register abstraction layer, not a replacement for independent reference model. Register block describes address map, register classes describe fields/access/reset, adapter translates operations, predictor updates mirrored values from observed APB transactions. Desired value and mirrored value are different concepts. RAL mirror is not a direct view of hardware.

### APB_ctl_reg.sv (or APB_reg_model.sv; use one only)
```systemverilog
class apb_ctl_reg extends uvm_reg;
    `uvm_object_utils(apb_ctl_reg)
    rand uvm_reg_field data;
    function new(string name="apb_ctl_reg");
        super.new(name,32,UVM_NO_COVERAGE);
    endfunction
    virtual function void build();
        data=uvm_reg_field::type_id::create("data");
        data.configure(this,32,0,"RW",0,uvm_reg_data_t'(0),1,1,0);
    endfunction
endclass
```
configure arguments: parent, width, LSB, access, volatile, reset value, has_reset, is_rand, individually_accessible. One field covers all 32 bits. Cast reset to uvm_reg_data_t to avoid width warnings.

### APB_reg_block.sv
```systemverilog
class apb_reg_block extends uvm_reg_block;
    `uvm_object_utils(apb_reg_block)
    rand apb_ctl_reg ctl[15];
    function new(string name="apb_reg_block");
        super.new(name,UVM_NO_COVERAGE);
    endfunction
    virtual function void build();
        default_map=create_map("apb_map",'h0,4,UVM_LITTLE_ENDIAN,1);
        foreach(ctl[i]) begin
            ctl[i]=apb_ctl_reg::type_id::create($sformatf("ctl_%0d",i));
            ctl[i].configure(this);
            ctl[i].build();
            default_map.add_reg(ctl[i],i*4,"RW");
        end
        lock_model();
        reset();
    endfunction
endclass
```
Map base 0, 4-byte bus, little endian, byte addressing enabled. Pulse register excluded pending confirmation of behavior. reset() only resets model, not DUT.

### APB_reg_adapter.sv
```systemverilog
class apb_reg_adapter extends uvm_reg_adapter;
    `uvm_object_utils(apb_reg_adapter)
    function new(string name="apb_reg_adapter");
        super.new(name);
        supports_byte_enable=0;
        provides_responses=1;
    endfunction
    virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);
        apb_transfer tr;
        tr=apb_transfer::type_id::create("tr");
        tr.addr=6'(rw.addr);
        tr.read_write=(rw.kind==UVM_WRITE);
        if(tr.read_write) tr.data=32'(rw.data);
        return tr;
    endfunction
    virtual function void bus2reg(uvm_sequence_item bus_item, ref uvm_reg_bus_op rw);
        apb_transfer tr;
        if(!$cast(tr,bus_item)) begin
            `uvm_fatal("APB_ADAPTER","Invalid APB transaction type")
            return;
        end
        rw.addr=uvm_reg_addr_t'(tr.addr);
        rw.kind=tr.read_write ? UVM_WRITE : UVM_READ;
        rw.n_bits=32;
        rw.byte_en='1;
        rw.data=tr.read_write ? uvm_reg_data_t'(tr.data) : uvm_reg_data_t'(tr.read_data);
        rw.status=tr.error ? UVM_NOT_OK : UVM_IS_OK;
    endfunction
endclass
```
Adapter is converter, not driver. provides_responses=1 assumes driver actually sends responses; otherwise set 0 and update request fields before completion. Width casts shown here refine earlier examples to avoid warnings.

### Environment integration
Latest examples use m_reg_model; some of my earlier code uses m_reg_block. Keep actual project naming consistent.
```systemverilog
class apb_env extends uvm_env;
    `uvm_component_utils(apb_env)
    apb_agent m_agent;
    apb_scoreboard m_scoreboard;
    apb_coverage m_coverage;
    apb_reference_model m_reference_model;
    apb_reg_block m_reg_block;
    apb_reg_adapter m_reg_adapter;
    uvm_reg_predictor #(apb_transfer) m_reg_predictor;
    function new(string name="apb_env",uvm_component parent=null);
        super.new(name,parent);
    endfunction
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        m_agent=apb_agent::type_id::create("m_agent",this);
        m_scoreboard=apb_scoreboard::type_id::create("m_scoreboard",this);
        m_coverage=apb_coverage::type_id::create("m_coverage",this);
        m_reference_model=apb_reference_model::type_id::create("m_reference_model",this);
        m_reg_block=apb_reg_block::type_id::create("m_reg_block");
        m_reg_block.build();
        m_reg_adapter=apb_reg_adapter::type_id::create("m_reg_adapter");
        m_reg_predictor=uvm_reg_predictor#(apb_transfer)::type_id::create("m_reg_predictor",this);
    endfunction
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        m_agent.mon_ap.connect(m_coverage.analysis_export);
        m_reg_predictor.map=m_reg_block.default_map;
        m_reg_predictor.adapter=m_reg_adapter;
        m_agent.mon_ap.connect(m_reg_predictor.bus_in);
        m_reg_block.default_map.set_auto_predict(0);
        if(m_agent.get_is_active()==UVM_ACTIVE) begin
            m_agent.mon_ap.connect(m_scoreboard.mon_imp);
            m_agent.drv_ap.connect(m_reference_model.analysis_export);
            m_reference_model.exp_ap.connect(m_scoreboard.drv_imp);
            m_reg_block.default_map.set_sequencer(m_agent.m_sequencer,m_reg_adapter);
        end
    endfunction
endclass
```
Predictor is built-in, parameterized by incoming bus transaction type. bus_in receives observed transactions. map identifies register from address; adapter converts transaction. set_sequencer binds frontdoor RAL operations to existing APB sequencer and adapter. Explicit prediction disables auto prediction to avoid duplicate mirror updates.

### Package order
```systemverilog
package mk_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    `include "APB_transfer.sv"
    `include "APB_seq_lib.sv"
    `include "APB_seq.sv"
    `include "APB_seqr.sv"
    `include "APB_driver.sv"
    `include "APB_monitor.sv"
    `include "APB_agent.sv"
    `include "APB_scoreboard.sv"
    `include "APB_coverage.sv"
    `include "APB_reference_model.sv"
    `include "APB_ctl_reg.sv"
    `include "APB_reg_block.sv"
    `include "APB_reg_adapter.sv"
    `include "APB_reg_seq.sv"
    `include "APB_env.sv"
    `include "APB_tst.sv"
endpackage
```
Use actual filenames/case and dependency order; do not include nonexistent sequence file until created. Include guards must be unique. Do not compile included classes separately. Previous errors: UVM_NO_COVERAGE undeclared, UVM_INFO undeclared (check lowercase macro and package scope), duplicate apb_reg_block, width mismatch 32/64.

### Proposed first RAL sequence
```systemverilog
class apb_reg_seq extends uvm_sequence;
    `uvm_object_utils(apb_reg_seq)
    apb_reg_block m_reg_block;
    uvm_status_e status;
    uvm_reg_data_t read_data;
    function new(string name="apb_reg_seq"); super.new(name); endfunction
    virtual task body();
        if(m_reg_block==null) `uvm_fatal("APB_REG_SEQ","No register model")
        m_reg_block.ctl[1].write(status,32'hAAAAAAAA,UVM_FRONTDOOR,.parent(this));
        if(status!=UVM_IS_OK) `uvm_error("APB_REG_SEQ","Write failed")
        m_reg_block.ctl[1].read(status,read_data,UVM_FRONTDOOR,.parent(this));
        if(status!=UVM_IS_OK) `uvm_error("APB_REG_SEQ","Read failed")
        if(read_data!==uvm_reg_data_t'(32'hAAAAAAAA))
            `uvm_error("APB_REG_SEQ",$sformatf("Read mismatch: %h",read_data))
    endtask
endclass
```
In test after hardware reset: create reg_seq, assign reg_seq.m_reg_block=m_env.m_reg_block, start(null), use phase objections. RAL map already has sequencer. Existing test also uses random-cyclic sequence library min_random_count=1 max_random_count=5; coordinate sequence execution rather than accidentally starting concurrent independent tests.
RAL APIs: write/read physical access, set/get desired value, get_mirrored_value, update writes desired if needed, mirror(UVM_CHECK) reads and compares, predict updates model, reset resets model only. Built-in uvm_reg_hw_reset_seq, uvm_reg_bit_bash_seq, uvm_reg_access_seq; actual hardware reset must be arranged and side-effect registers excluded/configured appropriately.

## Remaining work / next steps
1. Confirm latest RAL files and compile; test one RAL write/read and check scoreboard/predictor output.
2. Confirm driver response contract and monitor field mapping. Resolve any compilation warnings/errors.
3. Synchronize hardware reset, reference model, scoreboard queues, RAL mirror; handle aborted requests.
4. Model pulse register, loopback, feedback and mask correctly from full RTL; add DUT output monitor to check pulse/control timing.
5. Add agent configuration object (active/passive, timeout, coverage/check enable); reset monitor/agent.
6. Run RAL built-in tests for ordinary RW registers, expand functional coverage and targeted sequences.
7. Virtual sequencer only when coordinating multiple agents; optional performance monitor/logger.

## Status and limitations
This is a consolidated handover, not a word-for-word transcript. Code examples are proposed implementations, not verified current repository contents; none were compiled in this conversation. Some names and width casts were normalized for continuity. Exact DUT register behavior and current source files must be confirmed before claiming verification completeness.
