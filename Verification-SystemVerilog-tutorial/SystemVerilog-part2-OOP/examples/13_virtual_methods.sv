// 13 — virtual methods: dispatch by the OBJECT's actual type instead
//      of the handle's declared type. Same code, keyword isolated.
// ------------------------------------------------------------------
// Section 1 — WITHOUT virtual: base version wins
// ------------------------------------------------------------------
class Packet;
    int addr;
    function new(int addr);
        this.addr = addr;
    endfunction
    function void display();                       // plain function
        $display("[Base] addr=0x%0h", addr);
    endfunction
endclass

class ExtPacket extends Packet;
    int data;
    function new(int addr, data);
        super.new(addr);
        this.data = data;
    endfunction
    function void display();
        $display("[Child] addr=0x%0h data=0x%0h", addr, data);
    endfunction
endclass

module tb_no_virtual;
    Packet    bc;
    ExtPacket sc;
    initial begin
        sc = new(32'hfeed_feed, 32'h1234_5678);
        bc = sc;
        bc.display();     // [Base] addr=0xfeedfeed
    end
endmodule

// Output: [Base] addr=0xfeedfeed

// ------------------------------------------------------------------
// Section 2 — WITH virtual: the child's version wins
// ------------------------------------------------------------------
class PacketV;
    int addr;
    function new(int addr);
        this.addr = addr;
    endfunction
    virtual function void display();               // the ONLY change
        $display("[Base] addr=0x%0h", addr);
    endfunction
endclass

class ExtPacketV extends PacketV;
    int data;
    function new(int addr, data);
        super.new(addr);
        this.data = data;
    endfunction
    virtual function void display();    // repeating virtual = optional
        $display("[Child] addr=0x%0h data=0x%0h", addr, data);
    endfunction
endclass

module tb_with_virtual;
    PacketV    bc;
    ExtPacketV sc;
    initial begin
        sc = new(32'hfeed_feed, 32'h1234_5678);
        bc = sc;
        bc.display();     // [Child] — dispatched on the ACTUAL object
    end
endmodule

// Output: [Child] addr=0xfeedfeed data=0x12345678

// ------------------------------------------------------------------
// Section 3 — the practice: virtual through THREE levels
// ------------------------------------------------------------------
class ExtPacket2V extends ExtPacketV;
    int crc;
    function new(int addr, data, crc);
        super.new(addr, data);
        this.crc = crc;
    endfunction
    virtual function void display();
        $display("[Grandchild] addr=0x%0h data=0x%0h crc=0x%0h", addr, data, crc);
    endfunction
endclass

module tb_virtual_chain;
    PacketV     bc1;
    PacketV     bc2;
    ExtPacketV sc;
    ExtPacket2V gc;
    initial begin
        sc = new(32'h8765_4321, 32'hdead_beef);
        gc = new(32'hfeed_feed, 32'h1234_5678, 32'habab_cdcd);
        bc1 = sc;          // PacketV-typed handle, ExtPacketV object
        bc2 = gc;          // PacketV-typed handle, ExtPacket2V object
        bc1.display();     // [child] — dispatches on the ACTUAL object
        bc2.display();     // [Grandchild] — most-derived override runs
    end
endmodule

// Output: [Child] addr=0x87654321 data=0xdeadbeef
//         [Grandchild] addr=0xfeedfeed data=0x12345678
//This is type of polymorphism as the same function name is used in different objects of the same handle type with different implementation.

// RULES:
// - Only the BASE declaration strictly needs virtual; overrides
//   participate automatically (repeat it for readability).
// - virtual changes METHOD dispatch only — property access through a
//   handle still follows the declared type (bc.data would not compile).
// - Rule of thumb: declare a base method virtual whenever a child
//   might override it. UVM declares build_phase/run_phase/write()
//   virtual for exactly this reason.
