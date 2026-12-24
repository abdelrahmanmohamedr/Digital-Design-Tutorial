// Verification examples — 05: Self-checking testbench (generation 5)
//
// The TB computes the expected output for every input using an
// INDEPENDENT reference model (here: a single addition, written from
// the spec — never translated from the RTL), compares automatically,
// and reports a pass/fail summary. $fatal at the end sets a non-zero
// exit code so regression scripts need no log parsing.

module adder (
    input  [3:0] a,
    input  [3:0] b,
    input        cin,
    output [3:0] sum,
    output       cout
);
    assign {cout, sum} = a + b + cin;
endmodule

module tb_adder_selfcheck;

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
    integer pass_count;
    integer fail_count;
    reg [4:0] expected;   // 5-bit: {cout_expected, sum_expected}

    initial begin
        $display("Seed = %d", $get_initial_random_seed());
        pass_count = 0;
        fail_count = 0;

        a = 0; b = 0; cin = 0;
        @(posedge clk);
        @(posedge clk);

        for (i = 0; i < 1000; i = i + 1) begin
            // Apply random stimulus
            a   = $urandom;
            b   = $urandom;
            cin = $urandom;
            @(posedge clk);                 // wait for output to settle

            // Reference model: independent computation from the spec
            expected = a + b + cin;

            // Checker: compare DUT output against expected.
            // Use !== so X or Z on DUT outputs are caught as failures.
            if ({cout, sum} !== expected) begin
                $error("FAIL [%d]: a=%d b=%d cin=%d | expected=%05b got=%b%04b",
                       i, a, b, cin, expected, cout, sum);
                fail_count = fail_count + 1;
            end else begin
                pass_count = pass_count + 1;
            end
        end

        // Final summary
        $display("------------------------------------------");
        $display("Results: %d passed, %d failed / 1000 total",
                 pass_count, fail_count);
        // $error during the run collects ALL failures;
        // $fatal exactly ONCE at the end sets the exit code.
        if (fail_count > 0)
            $fatal(1, "TEST FAILED — %d errors detected", fail_count);
        else
            $display("TEST PASSED");
        $finish;
    end
endmodule

// Passing run:
//   Seed = 42
//   ------------------------------------------
//   Results: 1000 passed, 0 failed / 1000 total
//   TEST PASSED
//
// Failing run (buggy RTL — carry-out never asserted):
//   Seed = 17
//   FAIL [23]: a=9 b=8 cin=0 | expected=10001 got=00001
//   FAIL [61]: a=12 b=11 cin=1 | expected=11000 got=01000
//   FAIL [204]: a=8 b=8 cin=0 | expected=10000 got=00000
//   ------------------------------------------
//   Results: 997 passed, 3 failed / 1000 total
//   FATAL: TEST FAILED — 3 errors detected
//
// Every FAIL line carries: iteration, exact inputs, expected in
// binary, actual value — each failure reproducible as a directed
// test in under a minute.
