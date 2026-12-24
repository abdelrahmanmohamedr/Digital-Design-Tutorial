// SystemVerilog Part 1 — 30: modports — direction views over one bundle
//
// Without a modport, every net in an interface is inout by default —
// nothing stops two modules from driving the same signal, which
// silently produces X. A modport restricts each module to the
// directions ITS view declares. Directions are declared as seen FROM
// INSIDE the module using that view.

// ------------------------------------------------------------------
// Section 1 — two modports over the same signals: named vs connecting
// ------------------------------------------------------------------
interface myInterface;
    logic ack;
    logic gnt;
    logic sel;

    // From dut0's perspective: ack/sel come IN, gnt/irq go OUT
    modport dut0 (input  ack, sel,
                  output gnt);
    // Mirror image for dut1
    modport dut1 (input  gnt,
                  output ack, sel);
endinterface

// Named port bundle: the DESIGN's port list fixes the modport —
// the TB just hands over the whole interface object.
module dut0_named (myInterface.dut0 _if);
    // _if.gnt is writable; writing _if.ack here would be an error
endmodule

// Connecting port bundle: the design accepts a generic view of the
// interface — the TESTBENCH chooses the modport at instantiation.
module dut0_connect (myInterface _if);
endmodule

module tb1;
    myInterface _if ();
    dut0_named   d0 (.*);                  // modport from the port list
    dut0_connect c0 (._if (_if.dut0));     // modport from the TB
endmodule

// ------------------------------------------------------------------
// Section 2 — master / slave / monitor: the classic modport use
// ------------------------------------------------------------------
interface ms_if (input logic clk);
    logic       sready;   // slave ready to accept
    logic       rstn;     // active-low reset
    logic [1:0] addr;
    logic [7:0] data;

    modport slave  (input  addr, data, rstn, clk,
                    output sready);
    modport master (output addr, data,
                    input  clk, sready, rstn);
    // A monitor is a passive observer: EVERY signal is an input,
    // including sready which the slave drives — each modport is just
    // a different view over the same underlying signals.
    modport monitor (input addr, data, rstn, clk, sready);
endinterface

module master (ms_if.master mif);
    always @(posedge mif.clk) begin
        if (!mif.rstn) begin
            mif.addr <= 0;
            mif.data <= 0;
        end else if (mif.sready) begin
            mif.addr <= mif.addr + 1;
            mif.data <= mif.addr * 4;   // reads addr BEFORE it increments
        end                             // (both assignments non-blocking)
    end
endmodule

module slave (ms_if.slave sif);
    reg [7:0] reg_a [4];    // one register per address

    always @(posedge sif.clk)
        if (!sif.rstn)
            foreach (reg_a[i]) reg_a[i] <= 0;
        else
            reg_a[sif.addr] <= sif.data;

    // Ready except when addr wraps (3 -> 0): one extra cycle then
    assign sif.sready = sif.addr != 2'd3;
endmodule

// Both sub-modules share the SAME physical bus signals — safe because
// each is restricted to its own modport:
module d_top (ms_if tif);
    master m0 (tif.master);
    slave  s0 (tif.slave);
endmodule

module tb2;
    reg clk = 0;
    always #10 clk = ~clk;

    ms_if  if0 (clk);
    d_top  d0  (if0);

    initial begin
        if0.rstn <= 0;
        repeat (3) @(posedge clk);
        if0.rstn <= 1;
        repeat (10) @(posedge clk);
        $display("reg_a = %p", d0.s0.reg_a);
        $finish;
    end
endmodule

// Output:
//   reg_a = '{0, 4, 8, 12}    (addr a got data = a*4, pipelined by 1 cycle)