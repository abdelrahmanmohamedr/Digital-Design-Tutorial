// SystemVerilog Part 1 — Data Types — 03: what logic synthesizes into
//
// Declaring a signal as logic says NOTHING about whether it becomes a
// wire, a gate output or a flip-flop — that is decided by HOW the
// signal is assigned. Every signal below is a logic.

module logic_kinds (
    input  logic       clk,
    input  logic [7:0] a, b,
    output logic [7:0] sum_q, larger, a_inv
);
    logic [7:0] sum;

    always_comb sum = a + b;            // an 8-bit adder
    always_ff @(posedge clk)
        sum_q <= sum;                   // 8 flip-flops
    assign larger = (a > b) ? a : b;    // a comparator and a mux
    assign a_inv = ~a;                  // 8 inverters
endmodule

// Synthesis result (Yosys, SkyWater 130nm cell library):
//   8 flip-flops — all for sum_q, the only signal assigned on a clock
//   edge. The other 66 cells are combinational: the adder driving sum,
//   the comparator/mux driving larger, and the inverters for a_inv.
//   sum, larger and a_inv are declared EXACTLY like sum_q, but none of
//   them holds a value of its own.
//
// Style guide: declare every internal signal as logic by default; use
// wire only when a signal actually needs multiple drivers (shared bus).
