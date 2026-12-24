// 13 — super: the base class as seen from inside a child.
// ------------------------------------------------------------------
// Section 1 — super requires a REAL inheritance relationship
// ------------------------------------------------------------------
class Packet;
    int addr;
    function void display();
        $display("[Base] addr=0x%0h", addr);
    endfunction
endclass

// class extPacket;               // extends MISSING -> not a child at all
//     function new();
//         super.new();
//         // *E,CLSSPX: 'super' can only be used within a class scope
//         //   that derives from a base class.  (COMPILE-time)
//     endfunction
// endclass

// ------------------------------------------------------------------
// Section 2 — reach the overridden parent version with super.method()
// ------------------------------------------------------------------
class extPacket extends Packet;
    function void display();
        super.display();                        // parent's line FIRST
        $display("[Child] addr=0x%0h", addr);   // then our own
    endfunction
    function new();
        super.new();
    endfunction
endclass

module tb_super;
    Packet    p;
    extPacket ep;
    initial begin
        ep = new();
        ep.display();
    end
endmodule

// Output:
//   [Base] addr=0x0
//   [Child] addr=0x0

// Without super.display(), the override would print ONLY the child's
// line — an override replaces the parent version unless you call it.

// ------------------------------------------------------------------
// Section 3 — the practice: chain one more level
// ------------------------------------------------------------------
class extPacket2 extends extPacket;
    function new();
        super.new();
    endfunction
    function void display();
        super.display();                        // extPacket's override
        $display("[Grandchild] addr=0x%0h", addr);
    endfunction
endclass

module tb_super_chain;
    initial begin
        extPacket2 gc;
        gc = new();
        gc.display();
    end
endmodule

// Output:
//   [Base] addr=0x0
//   [Child] addr=0x0
//   [Grandchild] addr=0x0

// RULES:
// - super works ONLY inside a class that actually extends another.
// - Needed only to reach a member the child has OVERRIDDEN — an
//   inherited-but-not-overridden method is reachable unqualified.
// - super.method() reaches exactly ONE level up. It is NOT an
//   automatic "run every ancestor" chain: each level must call
//   super.method() itself or the chain stops there.
// - UVM pattern: overridden build_phase/run_phase call
//   super.build_phase(phase) first — the base setup still happens.
