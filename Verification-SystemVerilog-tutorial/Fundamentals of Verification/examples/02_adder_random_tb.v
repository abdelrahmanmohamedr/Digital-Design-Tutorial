// Verification examples — 03: Linear random testbench (generation 4)
//
// Same structure as the linear TB — the only change is replacing
// hand-written values with $urandom calls, run 1000 times instead of 5.
// The seed is printed on the FIRST line so any failure is reproducible.

module adder (
    input  [3:0] a,
    input  [3:0] b,
    input        cin,
    output [3:0] sum,
    output       cout
);
    assign {cout, sum} = a + b + cin;
endmodule

module tb_adder_random;

    reg  [3:0] a;
    reg  [3:0] b;
    reg        cin;
    wire [3:0] sum;
    wire       cout;

    adder dut (
        .a(a), .b(b), .cin(cin),
        .sum(sum), .cout(cout)
    );

    reg clk = 0;
    always #5 clk = ~clk;

    integer i;
    reg [4:0] expected;   // 5 bits: bit[4] = carry, bits[3:0] = sum

    initial begin
        // ALWAYS print the seed first — a failing log without its seed
        // is an unreproducible, undebuggable bug.
        $display("Seed = %d", $get_initial_random_seed());

        // Known initial state
        a = 0; b = 0; cin = 0;
        @(posedge clk);
        @(posedge clk);

        // Run 1000 random test cases
        for (i = 0; i < 1000; i = i + 1) begin
            // Random values for all three inputs.
            // Truncation to [3:0] / [0:0] happens automatically —
            // only the lower bits are kept.
            a   = $urandom;   // random 4-bit operand A
            b   = $urandom;   // random 4-bit operand B
            cin = $urandom;   // random carry-in (0 or 1)

            @(posedge clk);   // wait for the output to settle

            // Compute the expected result INDEPENDENTLY (from the spec)
            expected = a + b + cin;

            // Compare — !== catches X or Z as a failure too
            if ({cout, sum} !== expected) begin
                $error("Test %d FAIL: a=%d b=%d cin=%d | expected=%d got=%d",
                       i, a, b, cin, expected, {cout, sum});
            end
        end

        $display("Random test complete: 1000 cases run");
        $finish;
    end
endmodule

// Seed control — pass the seed on the command line, one run per seed:
//   vcs  tb_adder_random.v +ntb_random_seed=42
//   xrun tb_adder_random.v -seed 42
// Nightly regression = the same TB with 10–50 different seeds; each seed
// explores a different region of the input space. Re-run ONLY the failing
// seed to reproduce a bug deterministically.
//
// $random vs $urandom:
//   $random — signed 32-bit; the sign bit biases narrow-width
//             distributions (values 8–15 on a 4-bit reg come out often).
//   $urandom — unsigned 32-bit + seed argument; the modern default.
