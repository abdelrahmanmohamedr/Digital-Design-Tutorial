// SystemVerilog Part 1 — Data Types — 04: 2-state basics — X/Z->0 and truncation
// ------------------------------------------------------------------
// Section 1 — X and Z collapse to 0 when assigned into a 2-state type.
// Silent — no error, no warning by default. This is why 2-state types
// are the WRONG choice for RTL signals that must show unknown/undriven.
// ------------------------------------------------------------------
module tb_xz;
    bit [3:0] var_b;     // 4-bit variable of type "bit" (2-state)
    logic [3:0] x_val;   // 4-bit variable of type "logic" (4-state)

    initial begin
        x_val = 4'b01zx;
        // Assigning a 4-state value to a "bit" variable: X and Z
        // are converted to zero
        var_b = x_val;
        $display("x_val=%b var_b=%b", x_val, var_b);
    end
endmodule

// Output:
//   x_val=01zx var_b=0100
// (the Z in bit 1 and the X in bit 0 both collapsed to 0)