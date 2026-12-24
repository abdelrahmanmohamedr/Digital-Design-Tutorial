// SystemVerilog Part 1 — Data Types — 02: logic driven by always_comb / assign
// ------------------------------------------------------------------
// Section 1 — The modern RTL pattern: logic outputs assigned entirely
// inside always_comb (no wire or assign in sight). always_comb
// re-evaluates whenever ANY signal it reads changes.
// ------------------------------------------------------------------
module tb_mux;
    logic [1:0] sel;
    logic [7:0] a, b, c, d;
    logic [7:0] mux_out;

    // mux_out is driven only from inside this procedural block
    always_comb begin
        case (sel)
            2'b00: mux_out = a;
            2'b01: mux_out = b;
            2'b10: mux_out = c;
            2'b11: mux_out = d;
        endcase
    end

    initial begin
        a = 8'h11; b = 8'h22; c = 8'h33; d = 8'h44;
        sel = 2'b00; #1;
        $display("sel=%0b mux_out=0x%0h", sel, mux_out);
        sel = 2'b10; #1;
        $display("sel=%0b mux_out=0x%0h", sel, mux_out);
        sel = 2'b11; #1;
        $display("sel=%0b mux_out=0x%0h", sel, mux_out);
    end
endmodule

// Output:
//   sel=00 mux_out=0x11
//   sel=10 mux_out=0x33
//   sel=11 mux_out=0x44

// ------------------------------------------------------------------
// Section 2 — Driven purely by continuous assigns: identical to wire,
// only the declaration keyword differs.
// ------------------------------------------------------------------
module tb_gates;
    logic a, b;
    logic y_and, y_or, y_xor;

    // All three outputs are driven only by continuous assigns
    assign y_and = a & b;
    assign y_or  = a | b;
    assign y_xor = a ^ b;

    initial begin
        a = 1'b0; b = 1'b0; #1;
        $display("a=%0b b=%0b and=%0b or=%0b xor=%0b", a, b, y_and, y_or, y_xor);
        a = 1'b1; b = 1'b0; #1;
        $display("a=%0b b=%0b and=%0b or=%0b xor=%0b", a, b, y_and, y_or, y_xor);
        a = 1'b1; b = 1'b1; #1;
        $display("a=%0b b=%0b and=%0b or=%0b xor=%0b", a, b, y_and, y_or, y_xor);
    end
endmodule

// Output:
//   a=0 b=0 and=0 or=0 xor=0
//   a=1 b=0 and=0 or=1 xor=1
//   a=1 b=1 and=1 or=1 xor=0
