// SystemVerilog Part 1 — Data Types — 06: signed vs unsigned + sign cast
// ------------------------------------------------------------------
// Section 1 — signed vs unsigned: SAME width, different interpretation
// byte and byte unsigned are both 8 bits ($bits returns 8 for each) —
// unsigned only shifts the range to 0..255.
// ------------------------------------------------------------------
module tb_sign;
    byte s_byte;            // by default signed
    byte unsigned u_byte;   // explicitly unsigned

    initial begin
        $display("Size s_byte=%0d, u_byte=%0d", $bits(s_byte), $bits(u_byte));

        #1 s_byte  = 'h7F;  // 127 — the "assumed" max for both
        u_byte     = 'h7F;
        #1 s_byte  += 1;    // signed rolls over to -128 ...
        u_byte     += 1;    // ... unsigned keeps counting to 128
        #1 u_byte  = 'hFF;  // 255 — max unsigned byte
        #1 u_byte  += 1;    // wraps around to 0
    end

    initial begin
        $monitor("[%0t ns] s_byte=%0d u_byte=%0d", $time, s_byte, u_byte);
    end
endmodule

// Output:
//   Size s_byte=8, u_byte=8
//   [0 ns] s_byte=0    u_byte=0
//   [1 ns] s_byte=127  u_byte=127
//   [2 ns] s_byte=-128 u_byte=128
//   [3 ns] s_byte=-128 u_byte=255
//   [4 ns] s_byte=-128 u_byte=0
