// 09 — typedef class: forward declaration for mutually-referencing
//      classes (the chicken-and-egg problem).
// ------------------------------------------------------------------
// Section 1 — the problem: used-before-declared compile error
// ------------------------------------------------------------------
// class ABC;
//     DEF def;          // *E,NOIPRT: Unrecognized declaration 'DEF'
// endclass              // DEF has not been declared yet
//
// class DEF;
//     ABC abc;
// endclass
//
// Reordering cannot fix this — whichever class comes first always
// references the other before it is declared.

// ------------------------------------------------------------------
// Section 2 — the fix: promise the compiler that DEF comes later
// ------------------------------------------------------------------
typedef class DEF;      // forward declaration — must come BEFORE the
                        // first reference, not just before the definition

class ABC;
    DEF def;
    int val = 10;
    function new(DEF d);
        def = d;
    endfunction
    function void show();
        $display("ABC.val=%0d, DEF.val=%0d", val, def.val);
    endfunction
endclass

class DEF;
    ABC abc;
    int val = 20;
endclass

module tb_forward_decl;
    initial begin
        DEF d = new();
        ABC a = new(d);     // a stores a handle to d
        a.show();           // reads its own val AND def.val through d
        // ABC a2 = new(null);  would compile, but a2.show() would crash
        //                      at runtime: null pointer dereference.
    end
endmodule

// Output: ABC.val=10, DEF.val=20