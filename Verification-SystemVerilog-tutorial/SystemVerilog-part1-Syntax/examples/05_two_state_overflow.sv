// SystemVerilog Part 1 — Data Types — 05: signed overflow wraps around
//
// byte / shortint / int / longint are all SIGNED by default (bit is
// not) — two's complement, so out-of-range values wrap around, exactly
// like signed char in C. byte: 8 bits, range -128..127.

module tb_byte;
    byte m_var_s;   // by default signed — positive and negative numbers

    initial begin
        #10 m_var_s = 0;          // assign 0
        #20 m_var_s = 2**7 - 1;   // assign 127 (max positive)
        #30 m_var_s = 2**7;       // assign 128 -> wraps
        #40 m_var_s = 2**8 - 1;   // assign 255 -> wraps
    end

    initial
        $monitor("[%0t] m_var_s = 'd%0d (0x%0h)", $time, m_var_s, m_var_s);
endmodule

// Output:
//   [0]   m_var_s = 'd0    (0x0)
//   [30]  m_var_s = 'd127  (0x7f)
//   [60]  m_var_s = 'd-128 (0x80)   <- 128 wraps to -128
//   [100] m_var_s = 'd-1   (0xff)   <- 255 reads as -1: same bit pattern,
//                                    different interpretation (signed)
//
// Same pattern at other widths (shortint 16-bit, int 32-bit,
// longint 64-bit) — none raise a warning by default.
