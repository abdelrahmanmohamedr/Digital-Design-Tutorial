// 01 — Handle vs object: null until new(), null dereference error,
//      two handles one object, arrays of handles.

// ------------------------------------------------------------------
// Section 1 — the handle is null until new() runs
// ------------------------------------------------------------------
class Packet;
    int count;
endclass

module tb_null_handle;
    Packet pkt;                        // handle only — points to NULL

    initial begin
        if (pkt == null)
            $display("Packet handle 'pkt' is null");
        // Compare with the null KEYWORD — pkt == "null" is a type
        // mismatch and will not compile.

        // $display("count = %0d", pkt.count);
        // ^ ncsim: *E,TRNULLID: NULL pointer dereference.
        //   Member access through a null handle = runtime error.
    end
endmodule

// ------------------------------------------------------------------
// Section 2 — after new(): object exists, count gets its default
// ------------------------------------------------------------------
module tb_constructed;
    Packet pkt, pkt2;

    initial begin
        pkt = new();
        if (pkt == null)
            $display("still null?");
        else
            $display("pkt now points to an object");
        $display("count = %0d", pkt.count);   // 0 — int default at construction

        // pkt2 = pkt;  <- copies the HANDLE, not the object:
        //                 pkt2.count reads the SAME memory as pkt.count.
        //                 pkt2.count = 5 would also change pkt.count.
    end
endmodule

// Output:
//   pkt now points to an object
//   count = 0

// ------------------------------------------------------------------
// Section 3 — alias vs copy (the practice): one object or two?
// ------------------------------------------------------------------
module tb_alias_vs_copy;
    Packet pkt, pkt_alias, pkt_copy;

    initial begin
        pkt       = new(5);
        pkt_alias = pkt;      // same object as pkt
        pkt_copy  = new(5);   // separate, independent object

        pkt.count = 99;

        $display("pkt.count       = %0d", pkt.count);       // 99
        $display("pkt_alias.count = %0d", pkt_alias.count); // 99  <- aliased
        $display("pkt_copy.count  = %0d", pkt_copy.count);  // 5   <- independent
    end
endmodule

// ------------------------------------------------------------------
// Section 4 — fixed, dynamic and associative arrays of objects:
//              every element still needs its own new()
// ------------------------------------------------------------------
class Packet2;
    int count;
    function new(int c = 0);
        count = c;
    endfunction
endclass

module tb_arrays_of_objects;
    Packet2 fixed_array [5];
    Packet2 dyn_array [];
    Packet2 assoc_array [string];

    initial begin
        // FIXED — handles reserved at compile time, objects at runtime
        for (int i = 0; i < 5; i++)
            fixed_array[i] = new(i * 10);
        $display("fixed_array[3].count = %0d", fixed_array[3].count);  // 30

        // DYNAMIC — new[n] allocates n HANDLES, not n objects
        dyn_array = new[3];
        for (int i = 0; i < dyn_array.size(); i++)
            dyn_array[i] = new(i + 1);
        foreach (dyn_array[i])
            $display("dyn_array[%0d].count = %0d", i, dyn_array[i].count); // 1,2,3

        // ASSOCIATIVE — objects keyed by name (scoreboard pattern)
        assoc_array["packet_A"] = new(50);
        assoc_array["packet_B"] = new(75);
        if (assoc_array.exists("packet_B"))
            $display("packet_B exists, count=%0d", assoc_array["packet_B"].count);
        foreach (assoc_array[k])
            $display("Key: %s, Count: %0d", k, assoc_array[k].count);
        // NOTE: assoc iteration order is not guaranteed — do not rely
        // on it matching insertion order.
    end
endmodule

// Output:
//   fixed_array[3].count = 30
//   dyn_array[0].count = 1
//   dyn_array[1].count = 2
//   dyn_array[2].count = 3
//   packet_B exists, count=75
//   Key: packet_A, Count: 50
//   Key: packet_B, Count: 75
