// Verification examples — 00: The polarity bug
//
// A classic active-low reset bug: the sensitivity list is CORRECT
// (negedge rst -> active-low) but the body tests the WRONG level (if (rst)).
// The counter works during normal operation and fails exactly on the
// reset path — the scenario every test plan checks first.
// Only a testbench that actively drives rst low exposes it.

// ------------------------------------------------------------------
// BUGGY VERSION — reset fires when rst is HIGH (inverted intent)
// ------------------------------------------------------------------
module counter_buggy (
    input        clk,
    input        rst,        // intended as active-low reset
    output reg [7:0] count
);
    parameter MAX_VALUE = 8'd255;

    always @(posedge clk or negedge rst) begin
        if (rst) begin           // BUG: should be !rst for active-low
            count <= 8'd0;
        end else begin
            if (count == MAX_VALUE)
                count <= 8'd0;
            else
                count <= count + 1;
        end
    end
endmodule

// ------------------------------------------------------------------
// FIXED VERSION — reset fires when rst_n is LOW
// ------------------------------------------------------------------
module counter_fixed (
    input        clk,
    input        rst_n,      // active-low reset
    output reg [7:0] count
);
    parameter MAX_VALUE = 8'd255;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin        // active-low: reset fires when rst_n is 0
            count <= 8'd0;
        end else begin
            if (count == MAX_VALUE)
                count <= 8'd0;
            else
                count <= count + 1;
        end
    end
endmodule
