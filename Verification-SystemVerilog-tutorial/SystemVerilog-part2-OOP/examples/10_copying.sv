// 10 — Copying objects: handle assignment vs shallow copy vs deep copy.
// ------------------------------------------------------------------
// Section 1 — plain assignment copies the HANDLE, not the object
// ------------------------------------------------------------------
class Packet;
    int addr;
endclass

module tb_handle_assign;
    initial begin
        Packet p1, p2;
        p1 = new();
        p1.addr = 10;
        p2 = p1;            // p2 is now an ALIAS for the same object
        p2.addr = 99;
        $display("p1.addr=%0d p2.addr=%0d", p1.addr, p2.addr);  // 99 99
    end
endmodule

// ------------------------------------------------------------------
// Section 2 — SHALLOW copy: p2 = new p1
//   Primitives are copied by value; NESTED objects are SHARED —
//   p1.hdr and p2.hdr point to the same Header object.
// ------------------------------------------------------------------
class Header;
    int id;
    function new(int id);
        this.id = id;
    endfunction
endclass

class Packet2;
    int    addr;
    int    data;
    Header hdr;                  // a handle, not a contained object

    function new(int addr, int data, int id);
        hdr = new(id);
        this.addr = addr;
        this.data = data;
    endfunction

    function void display(string name);
        $display("[%s] addr=0x%0h data=0x%0h id=%0d", name, addr, data, hdr.id);
    endfunction
endclass

module tb_shallow;
    initial begin
        Packet2 p1, p2;
        p1 = new(32'hface_cafe, 32'h1234_5678, 26);
        p1.display("p1");

        p2 = new p1;             // SHALLOW copy
        p2.display("p2");

        p1.addr   = 32'habcd_ef12;
        p1.data   = 32'h5a5a_5a5a;
        p1.hdr.id = 17;          // modifies the SHARED Header object

        p1.display("p1");
        p2.display("p2");        // primitives unchanged, but hdr.id IS 17!
    end
endmodule

// Output:
//   [p1] addr=0xfacecafe data=0x12345678 id=26
//   [p2] addr=0xfacecafe data=0x12345678 id=26
//   [p1] addr=0xabcdef12 data=0x5a5a5a5a id=17
//   [p2] addr=0xfacecafe data=0x12345678 id=17   <- shared nested object

// ------------------------------------------------------------------
// Section 3 — DEEP copy: a custom copy() that copies nested VALUES,
//              not handles. Destination must already be constructed!
// ------------------------------------------------------------------
module tb_deep;
    Packet2 p1, p2;
    initial begin
        p1 = new(32'hface_cafe, 32'h1234_5678, 26);

        p2 = new(1, 2, 3);       // construct destination FIRST
        // p2.copy(p1) needs Packet2 to have:
        //   function void copy(Packet2 p);
        //       this.addr   = p.addr;
        //       this.data   = p.data;
        //       this.hdr.id = p.hdr.id;   // copy the VALUE, not the handle
        //   endfunction
        p2.copy(p1);

        p1.addr   = 32'habcd_ef12;
        p1.data   = 32'h5a5a_5a5a;
        p1.hdr.id = 17;
        p1.display("p1");
        p2.display("p2");        // hdr.id STAYS 26 — fully independent
    end
endmodule

// Output:
//   [p1] addr=0xabcdef12 data=0x5a5a5a5a id=17
//   [p2] addr=0xfacecafe data=0x12345678 id=26

// ------------------------------------------------------------------
// Section 4 — deep copy, delegated: each class copies its OWN fields
//              and cascades cleanly through any nesting depth
// ------------------------------------------------------------------
class SubHeader;
    int priority_level;
    function new(int p);
        priority_level = p;
    endfunction
    function void copy(SubHeader s);
        this.priority_level = s.priority_level;
    endfunction
endclass

class Header2;
    int       id;
    SubHeader sub;
    function new(int id, int pri);
        this.id = id;
        sub = new(pri);
    endfunction
    function void copy(Header2 h);
        this.id  = h.id;
        this.sub.copy(h.sub);    // delegate to SubHeader's copy()
    endfunction
endclass

class Packet3;
    int     addr;
    int     data;
    Header2 hdr;
    function new(int addr, int data, int id, int pri);
        hdr = new(id, pri);
        this.addr = addr;
        this.data = data;
    endfunction
    function void copy(Packet3 p);
        this.addr = p.addr;
        this.data = p.data;
        this.hdr.copy(p.hdr);    // delegate to Header2's copy()
    endfunction
endclass

// SHALLOW vs DEEP — side by side:
//   Primitive fields : copied independently  / copied independently
//   Nested object    : handle SHARED         / values copied, separate
//   Syntax           : p2 = new p1           / p2.copy(p1) custom
//   Built-in         : yes                   / no — implement yourself
//   Isolation        : primitives only       / full
