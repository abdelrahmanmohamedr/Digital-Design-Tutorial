// SystemVerilog Part 1 — 20: Packed arrays — one contiguous vector
//
// A packed dimension is any [msb:lsb] BEFORE the variable name —
// guaranteed contiguous bits, no gaps. Only single-bit types (bit,
// logic, reg), enums and packed structs can be packed. The dimension
// CLOSEST to the name varies fastest.

// ------------------------------------------------------------------
// Section 1 — multidimensional packed array: 4 bytes, one vector
// bit [3:0][7:0] = 32 bits; m_data[i] returns a full BYTE because
// [7:0] is the inner (closest-to-name) dimension.
// ------------------------------------------------------------------
module tb;
    bit [3:0][7:0] m_data;   // MDA — 4 bytes

    initial begin
        m_data = 32'hface_cafe;
        $display("m_data = 0x%0h", m_data);

        for (int i = 0; i < $size(m_data); i++) begin
            $display("m_data[%0d] = %b (0x%0h)", i, m_data[i], m_data[i]);
        end
    end
endmodule

// Output:
//   m_data = 0xfacecafe
//   m_data[0] = 11111110 (0xfe)   <- byte 0 (LSB) — innermost segment
//   m_data[1] = 11001010 (0xca)
//   m_data[2] = 11001110 (0xce)
//   m_data[3] = 11111010 (0xfa)   <- byte 3 (MSB)
