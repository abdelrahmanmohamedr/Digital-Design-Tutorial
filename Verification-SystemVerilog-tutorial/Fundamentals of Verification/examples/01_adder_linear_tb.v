// Verification examples — 01: Linear testbench (generation 1)
// Source: ChipVerify "Linear Testbench"
//
// DUT: 4-bit adder. TB: fixed stimulus, one case per clock edge,
// $display output checked MANUALLY against the comments.
// No automation, no randomization, no reuse — the human is the checker.

// ------------------------------------------------------------------
// DUT: 4-bit adder
// ------------------------------------------------------------------
module adder (
    input  [3:0] a,
    input  [3:0] b,
    input        cin,
    output [3:0] sum,
    output       cout
);
    assign {cout, sum} = a + b + cin;
endmodule

// ------------------------------------------------------------------
// Linear testbench — top of the hierarchy, no ports
// ------------------------------------------------------------------
module tb_adder;

    // Signals that connect to the DUT ports
    reg  [3:0] a;      // operand A — driven by the testbench
    reg  [3:0] b;      // operand B — driven by the testbench
    reg        cin;    // carry-in — driven by the testbench
    wire [3:0] sum;    // result — driven by the DUT
    wire       cout;   // carry-out — driven by the DUT

    // Instantiate the DUT (connect by name)
    adder dut (
        .a   (a),
        .b   (b),
        .cin (cin),
        .sum (sum),
        .cout(cout)
    );

    // Clock generation — the adder is combinational, the clock only
    // paces the stimulus: one test per clock cycle
    reg clk = 0;
    always #5 clk = ~clk;   // toggle every 5 time units -> 10-unit period

    // Stimulus: applied inside an initial block (runs once)
    initial begin
        // Step 2 — start at a known state, wait 2 cycles
        a = 4'b0000;
        b = 4'b0000;
        cin = 1'b0;
        @(posedge clk);
        @(posedge clk);

        // Step 3 — drive one case per edge, print, check BY EYE
        // Test case 1: 0 + 0 + 0 = 0, no carry
        a = 4'd0; b = 4'd0; cin = 0;
        @(posedge clk);
        $display("a=%d b=%d cin=%d | sum=%d cout=%d", a, b, cin, sum, cout);
        // Expected: sum=0, cout=0

        // Test case 2: 3 + 5 + 0 = 8, no carry
        a = 4'd3; b = 4'd5; cin = 0;
        @(posedge clk);
        $display("a=%d b=%d cin=%d | sum=%d cout=%d", a, b, cin, sum, cout);
        // Expected: sum=8, cout=0

        // Test case 3: 7 + 8 + 0 = 15, no carry
        a = 4'd7; b = 4'd8; cin = 0;
        @(posedge clk);
        $display("a=%d b=%d cin=%d | sum=%d cout=%d", a, b, cin, sum, cout);
        // Expected: sum=15, cout=0

        // Test case 4: 8 + 8 = 16 -> sum=0, cout=1 (overflow)
        a = 4'd8; b = 4'd8; cin = 0;
        @(posedge clk);
        $display("a=%d b=%d cin=%d | sum=%d cout=%d", a, b, cin, sum, cout);
        // Expected: sum=0, cout=1

        // Test case 5: 15 + 15 + 1 = 31 -> sum=15, cout=1 (max inputs)
        a = 4'd15; b = 4'd15; cin = 1;
        @(posedge clk);
        $display("a=%d b=%d cin=%d | sum=%d cout=%d", a, b, cin, sum, cout);
        // Expected: sum=15, cout=1

        $display("Simulation complete.");
        $finish;
    end
endmodule

// Simulation output (the engineer compares each line vs the comments):
//   a=0 b=0 cin=0 | sum=0 cout=0
//   a=3 b=5 cin=0 | sum=8 cout=0
//   a=7 b=8 cin=0 | sum=15 cout=0
//   a=8 b=8 cin=0 | sum=0 cout=1
//   a=15 b=15 cin=1 | sum=15 cout=1
//   Simulation complete.