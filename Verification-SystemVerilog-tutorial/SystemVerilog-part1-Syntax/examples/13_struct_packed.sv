// SystemVerilog Part 1 — Data Types — 14: packed structures
//
// packed = members become contiguous bits of ONE vector, with NO
// gaps. The FIRST-declared member occupies the MOST significant bits;
// a member's position depends on the widths of every member before it.

// Equivalent to: bit [7:0] ctrl_reg;
//   ctrl_reg [7:4] = mode
//   ctrl_reg [3:1] = cfg
//   ctrl_reg [0]   = en
typedef struct packed {
    bit [3:0] mode;
    bit [2:0] cfg;
    bit       en;
} st_ctrl;

module tb;
    st_ctrl ctrl_reg;

    initial begin
        // Initialize the packed structure variable
        ctrl_reg = '{4'ha, 3'h5, 1};
        $display("ctrl_reg = %p", ctrl_reg);

        // Change one member by name
        ctrl_reg.mode = 4'h3;
        $display("ctrl_reg = %p", ctrl_reg);

        // Assign a RAW value to the whole struct — it splits cleanly because the struct is packed. The bits are assigned
        // into the named fields (8'hfa = 1111_1010)
        ctrl_reg = 8'hfa;
        $display("ctrl_reg = %p", ctrl_reg);
    end
endmodule

// Output:
//   ctrl_reg = '{mode:'ha, cfg:'h5, en:'h1}
//   ctrl_reg = '{mode:'h3, cfg:'h5, en:'h1}
//   ctrl_reg = '{mode:'hf, cfg:'h5, en:'h0}
//
// The struct and the raw 8-bit vector are two views of the SAME bits.
// Quick check: ctrl_reg = 8'b0000_0001 -> mode=0, cfg=0, en=1 (only
// the bottom bit, which belongs entirely to en).
