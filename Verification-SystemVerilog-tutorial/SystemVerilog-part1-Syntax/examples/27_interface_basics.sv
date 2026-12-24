// SystemVerilog Part 1 — 33: interface basics — one bundle instead of
//                                 a port per signal
//
// An interface bundles related signals (and the logic operating on
// them) into a single object that is instantiated ONCE and passed to
// every module that needs it. Declare the signals as `logic` (4-state)
// — a DUT reading an undriven interface signal must SEE X, and bit
// would silently turn that X into 0.

// ------------------------------------------------------------------
// Section 1 — a simple bus interface shared by TB and DUT
// ------------------------------------------------------------------
interface bus_if (input logic clk);
    logic        req;     // TB -> DUT: request a transfer
    logic        gnt;     // DUT -> TB: transfer granted
    logic [7:0]  addr;    // TB -> DUT: address
    logic [7:0]  rdata;   // DUT -> TB: read data
endinterface

module dut (bus_if bif);
    // Undriven until the TB drives it — a 4-state signal shows X:
    always @(posedge bif.clk)
        if (bif.req) begin
            bif.gnt   <= 1'b1;
            bif.rdata <= bif.addr + 8'h01;   // toy response
        end else begin
            bif.gnt <= 1'b0;
        end
endmodule

module tb;
    logic clk = 0;
    always #5 clk = ~clk;

    bus_if bif (clk);      // ONE instance owns the physical signals
    dut    dut0 (bif);     // both sides connect to the SAME instance

    initial begin
        // Everything is X until driven — visible because signals are
        // logic (4-state). A bit declaration would show 0 instead:
        $display("[%0t] req=%b gnt=%b rdata=%h", $time, bif.req, bif.gnt, bif.rdata);

        bif.req  = 1;
        bif.addr = 8'h10;
        @(posedge bif.clk);
        @(posedge bif.clk);
        $display("[%0t] req=%b gnt=%b rdata=%h", $time, bif.req, bif.gnt, bif.rdata);

        bif.req = 0;
        @(posedge bif.clk);
        $display("[%0t] req=%b gnt=%b rdata=%h", $time, bif.req, bif.gnt, bif.rdata);
        $finish;
    end
endmodule

// Output:
//   [0] req=x gnt=x rdata=xx      <-- 4-state logic: X is VISIBLE
//   [15] req=1 gnt=1 rdata=11
//   [25] req=0 gnt=0 rdata=11

// Why logic and not bit:
//   bit        = 2-state — an undriven signal silently reads 0 and a
//                real X-condition in the DUT becomes invisible.
//   logic      = 4-state — X/Z propagate into the DUT exactly like a
//                plain Verilog port would.
//   wire logic = only when the signal genuinely has MULTIPLE drivers.
