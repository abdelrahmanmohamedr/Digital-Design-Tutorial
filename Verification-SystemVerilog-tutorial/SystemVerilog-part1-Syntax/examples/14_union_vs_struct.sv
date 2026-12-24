// SystemVerilog Part 1 — Data Types — 17: union vs struct — shared storage
// Source: ChipVerify "SystemVerilog Union"
//
// Struct: every member gets its OWN storage (size = sum of members).
// Union:  all members share the SAME storage (size = largest member).
// Writing through one member and reading through another REINTERPRETS
// the same bits — the struct below is 64 bits wide, the union is 32.

// ------------------------------------------------------------------
// Struct version — assigning d.raw touches only raw's own bits
// ------------------------------------------------------------------
typedef struct packed {
    bit [31:0] raw;
    bit [15:0] high;
    bit [15:0] low;
} data_struct_t;

module tb_struct;
    initial begin
        data_struct_t d;
        d.raw = 32'hDEAD_BEEF;
        $display("raw = 0x%0h", d.raw);
        $display("high = 0x%0h", d.high);   // separate storage -> still 0
        $display("low = 0x%0h", d.low);     // separate storage -> still 0
    end
endmodule

// Output:
//   raw = 0xdeadbeef
//   high = 0x0
//   low = 0x0

// ------------------------------------------------------------------
// Union version — the SAME assignment instantly changes what the
// named fields read back. Nothing was copied or split: raw and halves
// occupy the exact same 32 bits. First-declared inner member (high)
// takes the MOST significant half.
// ------------------------------------------------------------------
typedef union packed {
    bit [31:0] raw;
    struct packed {
        bit [15:0] high;   // declared first — upper half
        bit [15:0] low;    // declared second — lower half
    } halves;
} data_t;

module tb_union;
    initial begin
        data_t d;
        d.raw = 32'hDEAD_BEEF;
        $display("raw = 0x%0h", d.raw);
        $display("high = 0x%0h", d.halves.high);
        $display("low = 0x%0h", d.halves.low);
    end
endmodule

// Output:
//   raw = 0xdeadbeef
//   high = 0xdead
//   low = 0xbeef
//
// Quick check: assign d.halves.low = 16'h1234 -> d.raw reads
// 0xdead1234 immediately (same storage; upper half untouched).
// One assignment touching everything (union) vs touching nothing
// (struct) is the entire practical difference.
