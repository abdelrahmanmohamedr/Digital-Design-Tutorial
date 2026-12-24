// 03 — this: the pre-defined handle to the current object; required
//      only when a local name shadows a class property.
// ------------------------------------------------------------------
// Section 1 — the classic shadowed constructor argument
// ------------------------------------------------------------------
class Packet;
    bit [31:0] addr;

    function new(bit [31:0] addr);
        // addr = addr;        // WRONG: compiles silently, assigns the
        //                     // local argument to ITSELF — the property
        //                     // stays at its default. No error!
        this.addr = addr;     // this.addr = class property
    endfunction
endclass

module tb_shadowed;
    initial begin
        Packet pkt = new(32'hdead_beef);
        $display("addr=0x%0h", pkt.addr);
    end
endmodule

// Output: addr=0xdeadbeef

// ------------------------------------------------------------------
// Section 2 — same fix inside a plain method (the practice)
// ------------------------------------------------------------------
class Config;
    bit [1:0] mode;
    function void set_mode(bit [1:0] mode);
        this.mode = mode;     // mode = mode would be a silent no-op
    endfunction
endclass

module tb_setter;
    initial begin
        Config cfg = new();
        cfg.set_mode(2'b10);
        $display("mode=0x%0h", cfg.mode);
    end
endmodule

// Output: mode=0x2