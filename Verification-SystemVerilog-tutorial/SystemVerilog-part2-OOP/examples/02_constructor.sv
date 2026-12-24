// 02 — Constructor: new(), implicit constructor, super.new() chaining,
//      illegal qualifiers, typed constructors (factory pattern).
//      Source: ChipVerify "SystemVerilog Class Constructor"

// ------------------------------------------------------------------
// Section 1 — explicit constructor runs automatically at new()
// ------------------------------------------------------------------
class Packet;
    bit [31:0] addr;
    function new();
        addr = 32'hfade_cafe;
    endfunction
endclass

module tb_explicit_ctor;
    initial begin
        Packet pkt = new;               // new() called automatically
        $display("addr=0x%0h", pkt.addr);
    end
endmodule

// Output: addr=0xfadecafe

// ------------------------------------------------------------------
// Section 2 — no new() written? An IMPLICIT constructor still
//              initializes every property to its type's default
// ------------------------------------------------------------------
class Packet2;
    bit [31:0] addr;
endclass

module tb_implicit_ctor;
    initial begin
        Packet2 pkt = new;
        $display("addr=0x%0h", pkt.addr);   // 0x0 — never garbage
    end
endmodule

// Output: addr=0x0
