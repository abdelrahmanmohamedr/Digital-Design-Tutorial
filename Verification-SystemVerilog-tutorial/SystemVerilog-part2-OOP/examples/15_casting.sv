// 15 — Upcasts and downcasts: what the compiler allows, and $cast
//      for everything it does not.
// ------------------------------------------------------------------
// Section 1 — upcast (child -> base handle): always legal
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

module tb_upcast;
    Packet    bc;
    ExtPacket sc;
    initial begin
        sc = new(32'hfeed_feed, 32'h1234_5678);
        bc = sc;                    // ALLOWED
        bc.display();               // [Base] — non-virtual dispatch
        // $display("data=0x%0h", bc.data);
        // ^ *E,NOTCLM: data is not a class item.  bc's declared type
        //   (Packet) has no data — COMPILE error, regardless of what
        //   the object underneath actually contains.
    end
endmodule

// Output: [Base] addr=0xfeedfeed

// ------------------------------------------------------------------
// Section 2 — downcast (base -> child handle): compile error without
//              $cast; $cast checks the ACTUAL object at runtime
// ------------------------------------------------------------------
module tb_downcast;
    Packet    bc1, bc2;
    ExtPacket sc, result;

    initial begin
        bc1 = new(32'hface_cafe);            // a genuine Packet
        sc  = new(32'hfeed_feed, 32'h1234_5678);
        bc2 = sc;                            // bc2 carries a real ExtPacket

        // sc = bc1;   // *E,TYCMPAT — assignment type check failed
        //               (no implicit downcast in SystemVerilog)

        if ($cast(result, bc1))              // FUNCTION form: returns 0/1
            $display("Cast from bc1 succeeded");
        else
            $display("Cast from bc1 failed");   // bc1 is NOT an ExtPacket

        if ($cast(result, bc2))
            $display("Cast from bc2 succeeded");  // bc2 IS one underneath
        else
            $display("Cast from bc2 failed");
        // The declared type of bc1/bc2 is identical — only the actual
        // object each points to decides success or failure.
    end
endmodule

// Output:
//   Cast from bc1 failed
//   Cast from bc2 succeeded

// ------------------------------------------------------------------
// Section 3 — $cast as a TASK vs a FUNCTION
// ------------------------------------------------------------------
// TASK form:   $cast(sc, bc);   on failure -> RUNTIME error, target
//                              unchanged
// FUNCTION:    if (! $cast(c, b)) $error("Cast failed !");
//              assert($cast(c, b)) else $error("Cast failed !");
//              on failure -> returns 0, NO error message at all
//
// RULES:
// - Always check the function form's return value — a failed cast
//   silently leaves the destination handle alone.
// - $cast needs a real inheritance relationship; it is not a
//   converter between unrelated classes.
// - UVM uses this constantly: objects travel as base handles, and
//   $cast recovers the specific derived type when needed.
