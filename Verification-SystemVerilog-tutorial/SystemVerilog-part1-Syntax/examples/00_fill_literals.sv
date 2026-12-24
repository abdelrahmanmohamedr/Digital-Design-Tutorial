// SystemVerilog Part 1 — Data Types — 00: Fill literals

// ------------------------------------------------------------------
// Section 1 — Enhanced (unbased unsized) fill literals: '0, '1, 'x, 'z
// One literal fills ALL bits of the target — no width, no radix needed.
// Verilog could fill with 0/Z/X only; filling with 1 needed the
// {WIDTH{1'b1}} concatenation workaround. SV removes both limits.
// Single digits ONLY: 'F0 / 'cafe still need an explicit radix.
// ------------------------------------------------------------------
module tb;
    reg [7:0]  m_var1;
    reg [15:0] m_var2;

    initial begin
        m_var1 = '1;   // fills all 8 bits  -> 0xff
        m_var2 = '1;   // fills all 16 bits -> 0xffff
        $display("m_var1=0x%0h m_var2=0x%0h", m_var1, m_var2);

        // This does NOT work — radix must be specified for multi-digit:
        // m_var1 = 'F0;
        // m_var2 = 'cafe;
    end
endmodule

// Output:
//   m_var1=0xff m_var2=0xffff