// 12 — Inheritance: extends, method override, and why the HANDLE's
//      declared type decides dispatch (without virtual).
// ------------------------------------------------------------------
// Section 1 — extends: inherit everything, add what's new, override
//              what must differ
// ------------------------------------------------------------------
class Packet;
    int addr;
    function new(int addr);
        this.addr = addr;
    endfunction
    function void display();
        $display("[Base] addr=0x%0h", addr);
    endfunction
endclass

class ExtPacket extends Packet;      // child of Packet
    int data;                        // genuinely NEW property

    function new(int addr, data);
        super.new(addr);             // run the parent constructor first
        this.data = data;
    endfunction

    function void display();         // completely REPLACES the parent's
        $display("[Child] addr=0x%0h data=0x%0h", addr, data);
    endfunction
endclass

module tb_extends;
    Packet    bc;
    ExtPacket sc;
    initial begin
        bc = new(32'hface_cafe);
        bc.display();                // [Base]  — bc is a plain Packet

        sc = new(32'hfeed_feed, 32'h1234_5678);
        sc.display();                // [Child] — sc's own version
        // If ExtPacket defined no display() at all, sc.display() would
        // run the INHERITED parent version and print only addr.
    end
endmodule

// Output:
//   [Base] addr=0xfacecafe
//   [Child] addr=0xfeedfeed data=0x12345678

// ------------------------------------------------------------------
// Section 2 — a base-typed handle pointing at a child object
//              STILL calls the base version (no virtual yet!)
// ------------------------------------------------------------------
module tb_handle_type;
    Packet    p;
    ExtPacket sc;
    initial begin
        sc = new(32'hfeed_feed, 32'h1234_5678);
        p = sc;              // legal UPCAST: child object in parent handle
        p.display();         // [Base] addr=0xfeedfeed — dispatch follows
                             // p's DECLARED type, not the object's actual type
    end
endmodule

// Output: [Base] addr=0xfeedfeed