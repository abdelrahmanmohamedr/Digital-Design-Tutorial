// SystemVerilog Part 1 — 21: Unpacked arrays — separate elements
//
// An unpacked dimension is any [size] AFTER the variable name — it
// creates separate, individually-addressable elements. Mixing packed
// (before the name) and unpacked (after) in one variable is normal.

// ------------------------------------------------------------------
// Section 1 — fixed-size unpacked array: 8 separate bytes
// ------------------------------------------------------------------
module tb;
    byte stack [8];   // depth = 8, each element is one byte

    initial begin
        foreach (stack[i]) begin
            stack[i] = $random;
            $display("Assign 0x%0h to index %0d", stack[i], i);
        end
        $display("stack = %p", stack);
    end
endmodule

// Output (values vary with the seed):
//   stack = '{'h24, 'h81, 'h9, 'h63, 'hd, 'h8d, 'h65, 'h12}

// ------------------------------------------------------------------
// Section 2 — packed + unpacked combined: each element is a 32-bit
// value organized as 4 bytes; [2][4] after the name = 8 elements.
// stack[0][0] selects an ELEMENT (unpacked indices);
// stack[0][0][2] then slices BYTE 2 out of it (a packed index).
// ------------------------------------------------------------------
module tb_mixed;
    bit [3:0][7:0] stack [2][4];

    initial begin
        foreach (stack[i])
            foreach (stack[i][j]) begin
                stack[i][j] = $random;
                $display("stack[%0d][%0d] = 0x%0h", i, j, stack[i][j]);
            end
        $display("stack[0][0][2] = 0x%0h", stack[0][0][2]);  // byte 2
    end
endmodule

// Dimension ordering rule ("which index varies fastest"):
//   bit [1:3][1:2] m_var4 [1:7][0:2];
//   fastest -> s0lowest: [1:2] (packed, closest to name), [1:3]
//   (packed, outer), [0:2] (unpacked, farthest from name), [1:7]
//   (unpacked, closest to name = slowest unpacked dim).
// Packed dims always vary faster than unpacked dims.
//
// Mistakes to remember:
// - bit [8] mem; is NOT 8 elements — unpacked size goes AFTER the name.
// - Fixed-size unpacked arrays cannot resize at runtime.
// - Hand-written nested loops in the wrong order silently change the
//   element visit sequence — match the foreach nesting to the dims.
