// 19 — Parameterized classes: #() with value parameters and type
//      parameters — one specification, many instantiations.
// ------------------------------------------------------------------
// Section 1 — parameterizing a VALUE (a width)
// ------------------------------------------------------------------
class something #(int size = 8);
    bit [size-1:0] out;
endclass

module tb_value_param;
    something  #(16) sth1;              // positional override
    something  #(.size(8)) sth2;        // named override (same as default)
    typedef something #(4) td_nibble;   // typedef names a parameterization
    td_nibble nibble;
    something  sth3;                    // no #() -> declared default (8)

    initial begin
        sth1 = new(); sth2 = new(); nibble = new(); sth3 = new();
        $display("sth1.out   = %0d bits", $bits(sth1.out));
        $display("sth2.out   = %0d bits", $bits(sth2.out));
        $display("nibble.out = %0d bits", $bits(nibble.out));
        $display("sth3.out   = %0d bits", $bits(sth3.out));
    end
endmodule

// Output:
//   sth1.out   = 16 bits
//   sth2.out   = 8 bits
//   nibble.out = 4 bits
//   sth3.out   = 8 bits

// ------------------------------------------------------------------
// Section 2 — parameterizing a TYPE with `type`
// ------------------------------------------------------------------
class stack #(type T = int);
    T item;
    function T add_a(T a);
        return item + a;
    endfunction
endclass

module tb_type_param;
    stack            st;                // T = int
    stack #(bit[3:0]) bs;               // T = 4-bit vector
    stack #(real)    rs;                // T = real

    initial begin
        st = new(); bs = new(); rs = new();

        st.item = -456;
        $display("st.item = %0d", st.add_a(10));    // -446 (int math)

        bs.item = 8'hA1;                 // 161 does NOT fit 4 bits!
        $display("bs.item = %0d", bs.add_a(10));
        // 161 truncates to lower 4 bits = 0x1; 1 + 10 = 11 (fits)

        rs.item = 3.14;
        $display("rs.item = %0.2f", rs.add_a(10));  // 13.14
    end
endmodule

// Output:
//   st.item = -446
//   bs.item = 11            <- silent truncation, not an error
//   rs.item = 13.14

// ------------------------------------------------------------------
// Section 3 — both kinds together (the practice)
// ------------------------------------------------------------------
class Buffer #(type T = int, int depth = 4);
    T data [depth];
endclass

module tb_buffer;
    Buffer            b1;    // defaults: int, depth=4
    Buffer #(byte, 2) b2;    // byte, depth=2
    initial begin
        b1 = new(); b2 = new();
        $display("b1 data = %0d bits", $bits(b1.data));  // 4 x 32 = 128
        $display("b2 data = %0d bits", $bits(b2.data));  // 2 x 8  = 16
    end
endmodule

// Output:
//   b1 data = 128 bits
//   b2 data = 16 bits

// RULES:
// - Same #() syntax as parameterized modules; parameters are like
//   constants local to the class, overridable at instantiation.
// - A type parameter accepts ANY type — including a class or struct.
// - Assigning a wider value into a narrower parameterized type
//   TRUNCATES silently — check the width fits.
// - UVM's uvm_sequencer#(REQ, RSP) is this exact pattern.
