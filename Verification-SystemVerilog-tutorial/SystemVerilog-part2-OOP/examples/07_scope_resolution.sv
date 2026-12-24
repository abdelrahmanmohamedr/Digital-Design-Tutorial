// 07 — :: scope resolution: extern bodies, static members, packages,
//      and beating wildcard-import shadowing.
// ------------------------------------------------------------------
// Section 1 — tie an extern method body back to its class
// ------------------------------------------------------------------
class ABC;
    int data;
    extern virtual function void display();
endclass

function void ABC::display();     // :: says which class this belongs to
    $display("data = 0x%0h", data);
endfunction

module tb_extern;
    initial begin
        ABC abc = new();
        abc.data = 32'hface_cafe;
        abc.display();
    end
endmodule

// Output: data = 0xfacecafe

// ------------------------------------------------------------------
// Section 2 — static members reachable before any object exists
// ------------------------------------------------------------------
class ABC2;
    static int data;
    static function void display();
        $display("data = 0x%0h", data);
    endfunction
endclass

module tb_static_via_colons;
    initial begin
        ABC2 a1, a2;
        ABC2::data = 32'hface_cafe;   // assigned BEFORE objects exist
        ABC2::display();
        a1 = new(); a2 = new();
        $display("a1.data=0x%0h a2.data=0x%0h", a1.data, a2.data);
    end
endmodule

// Output:
//   data = 0xfacecafe
//   a1.data=0xfacecafe a2.data=0xfacecafe

// ------------------------------------------------------------------
// Section 3 — namespace collision: local declaration SHADOWS a
//              wildcard import — :: forces the package's version
// ------------------------------------------------------------------
module tb_shadow;
    import my_pkg::*;
    typedef enum bit {TRUE, FALSE} e_bool;   // local: REVERSED order!

    initial begin
        e_bool val;
        val = my_pkg::TRUE;   // 0x1 — explicitly the package's TRUE
        $display("val = 0x%0h", val);
        val = TRUE;           // 0x0 — local declaration wins silently
        $display("val = 0x%0h", val);
    end
endmodule

// Output:
//   val = 0x1
//   val = 0x0
