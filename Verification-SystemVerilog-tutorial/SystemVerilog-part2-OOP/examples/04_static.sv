// 04 — static: one shared copy per CLASS (not per object) + static
//      methods callable with no object at all.
// ------------------------------------------------------------------
// Section 1 — static property vs per-instance property
// ------------------------------------------------------------------
class Packet;
    bit [15:0] addr;
    bit [7:0]  data;
    static int static_ctr = 0;   // ONE copy shared by every object
    int        ctr        = 0;   // fresh copy per object

    function new(bit [15:0] ad, bit [7:0] d);
        addr = ad;
        data = d;
        static_ctr++;            // keeps climbing across all objects
        ctr++;                   // 0 -> 1 for THIS object only
        $display("static_ctr=%0d ctr=%0d addr=0x%0h data=0x%0h",
                  static_ctr, ctr, addr, data);
    endfunction
endclass

module tb_static_var;
    initial begin
        Packet p1, p2, p3;
        p1 = new(16'hdead, 8'h12);
        p2 = new(16'hface, 8'hab);
        p3 = new(16'hcafe, 8'hfc);
    end
endmodule

// Output:
//   static_ctr=1 ctr=1 addr=0xdead data=0x12
//   static_ctr=2 ctr=1 addr=0xface data=0xab
//   static_ctr=3 ctr=1 addr=0xcafe data=0xfc

// ------------------------------------------------------------------
// Section 2 — static method: callable with NO object, via ::
// ------------------------------------------------------------------
class Packet2;
    static int ctr = 0;
    function new();
        ctr++;
    endfunction
    static function get_pkt_ctr();
        $display("ctr=%0d", ctr);
    endfunction
endclass

module tb_static_fn;
    Packet2 pkt [6];
    initial begin
        for (int i = 0; i < $size(pkt); i++)
            pkt[i] = new;
        Packet2::get_pkt_ctr();   // static call via ::  — no object needed
        pkt[5].get_pkt_ctr();     // through an instance — SAME result
    end
endmodule

// Output (both identical — one shared ctr either way):
//   ctr=6
//   ctr=6

// ------------------------------------------------------------------
// Section 3 — a static method can NEVER access non-static members
// ------------------------------------------------------------------
// class Packet3;
//     static int ctr = 0;
//     bit [1:0] mode;
//     static function get_pkt_ctr();
//         $display("ctr=%0d mode=%0d", ctr, mode);
//                                       ^^^^^
//         *E,CLSNSU: A static class method cannot access non static
//         class members. (mode exists only inside actual objects.)
//     endfunction
// endclass
//
// Also illegal: declaring a static method virtual (same reason a
// constructor cannot be virtual — virtual dispatch needs an object).

// ------------------------------------------------------------------
// Section 4 — the practice: run-wide totals with two static counters
// ------------------------------------------------------------------
class Packet4;
    static int total_bytes = 0;
    static int static_ctr  = 0;
    function new();
        static_ctr++;
        total_bytes++;            // 1 byte per packet, for simplicity
    endfunction
    static function report();
        $display("Packets created: %0d, Total bytes: %0d", static_ctr, total_bytes);
    endfunction
endclass

module tb_report;
    initial begin
        Packet4 p1, p2, p3;
        p1 = new(); p2 = new(); p3 = new();
        Packet4::report();
    end
endmodule

// Output: Packets created: 3, Total bytes: 3
