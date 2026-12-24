// SystemVerilog Part 1 — 23: Associative arrays — sparse lookup by key
//
// int m_data [string]; — the type INSIDE the brackets is the KEY.
// No storage until a key is written. Iteration (foreach, %p,
// first/next) is always SORTED KEY order — never insertion order.

// ------------------------------------------------------------------
// Section 1 — methods: size/num/exists/first/last/next/prev
// first()/last()/next()/prev() take the index variable by REF and
// return SUCCESS (0 on failure) — the key comes back via the ref arg.
// ------------------------------------------------------------------
module tb;
    int fruits_l0 [string];

    initial begin
        fruits_l0 = '{ "apple" : 4,
                       "orange" : 10,
                       "plum" : 9,
                       "guava" : 1 };

        $display("fruits_l0.size() = %0d", fruits_l0.size());  // 4
        $display("fruits_l0.num() = %0d", fruits_l0.num());    // 4

        if (fruits_l0.exists("orange"))
            $display("Found %0d orange !", fruits_l0["orange"]);
        if (!fruits_l0.exists("apricots"))
            $display("Sorry, season for apricots is over ...");

        // String keys are visited alphabetically:
        // apple, guava, orange, plum
        begin
            string f;
            if (fruits_l0.first(f))
                $display("fruits_l0.first [%s] = %0d", f, fruits_l0[f]);
        end
        begin
            string f;
            if (fruits_l0.last(f))
                $display("fruits_l0.last [%s] = %0d", f, fruits_l0[f]);
        end
        begin
            string f = "orange";
            if (fruits_l0.prev(f))
                $display("fruits_l0.prev [%s] = %0d", f, fruits_l0[f]);
        end
        begin
            string f = "orange";
            if (fruits_l0.next(f))
                $display("fruits_l0.next [%s] = %0d", f, fruits_l0[f]);
        end
    end
endmodule

// Output:
//   fruits_l0.size() = 4
//   fruits_l0.num() = 4
//   Found 10 orange !
//   Sorry, season for apricots is over ...
//   fruits_l0.first [apple] = 4
//   fruits_l0.last [plum] = 9
//   fruits_l0.prev [guava] = 1
//   fruits_l0.next [plum] = 9

// ------------------------------------------------------------------
// Section 2 — next()/prev() walk sparse integer keys in sorted order
// ------------------------------------------------------------------
module tb_sorted_walk;
    int aa_array [int];

    initial begin
        // Assigned in mixed order — 5, 8, 1, 2
        aa_array[5] = 20;
        aa_array[8] = 10;
        aa_array[1] = 50;
        aa_array[2] = 100;

        int idx;
        aa_array.next(idx);   // smallest key > 0  -> 1
        $display("aa_array[%0d]=%0d", idx, aa_array[idx]);
        aa_array.next(idx);   // next after 1      -> 2
        $display("aa_array[%0d]=%0d", idx, aa_array[idx]);
        idx = 5;
        aa_array.prev(idx);   // largest key < 5   -> 2
        $display("aa_array[%0d]=%0d", idx, aa_array[idx]);
    end
endmodule

// Output:
//   aa_array[1]=50
//   aa_array[2]=100
//   aa_array[2]=100
//
// Scoreboard pattern: my_txn pending [bit [31:0]] keyed by random
// transaction ID — direct lookup via exists()/delete(), no scanning.
// Nesting works both ways: int fruits [] [string] (dynamic array of
// associative arrays) or typedef int int_da []; int_da fruits [string].

// ------------------------------------------------------------------
// Section 3 — nesting: dynamic array of associative arrays, and the
// reverse. Note the typedef — a dynamic array's dimension must be
// NAMED via typedef before it can be a value type of another array.
// ------------------------------------------------------------------
module tb_nesting;
    // Dynamic array of associative arrays: int fruits [] [string];
    int fruits [] [string];
    initial begin
        fruits = new [2];
        fruits[0] = '{ "apple" : 1, "grape" : 2 };
        fruits[1] = '{ "melon" : 3, "cherry" : 4 };
        foreach (fruits[i])                       // outer: 0, 1
            foreach (fruits[i][fruit])            // inner: sorted keys
                $display("fruits[%0d][%s] = %0d", i, fruit, fruits[i][fruit]);
    end
endmodule

// Output (cherry before melon — alphabetical, not insertion order):
//   fruits[0][apple] = 1
//   fruits[0][grape] = 2
//   fruits[1][cherry] = 4
//   fruits[1][melon] = 3

typedef int int_da [];
module tb_nesting2;
    // Associative array of dynamic arrays — sparse memory model:
    // each populated address holds a variable-length burst of data.
    int_da fruits [string];
    initial begin
        fruits["apple"] = new [2];
        fruits["apple"] = '{ 4, 5 };
        foreach (fruits[str1])
            foreach (fruits[str1][i])
                $display("fruits[%s][%0d] = %0d", str1, i, fruits[str1][i]);
    end
endmodule

// Output:
//   fruits[apple][0] = 4
//   fruits[apple][1] = 5

// ------------------------------------------------------------------
// Section 4 — THE worked example: out-of-order response scoreboard
// keyed by a random 32-bit transaction ID. The ID space (2^32) is
// almost entirely empty — a static array is impossible and a dynamic
// array would need O(n) scanning per response. An associative array
// gives direct key lookup with sparse storage.
// ------------------------------------------------------------------
class txn;
    bit [31:0] id;
    bit [31:0] data;
    function new (bit [31:0] id, bit [31:0] data);
        this.id   = id;
        this.data = data;
    endfunction
endclass

module tb_scoreboard;
    txn pending_reqs [bit [31:0]];    // key = transaction ID

    initial begin
        // Request arrives: store it under its random ID
        pending_reqs[32'hA5F0_1234] = new (32'hA5F0_1234, 32'hDEAD_BEEF);
        pending_reqs[32'h0000_0042] = new (32'h0000_0042, 32'hCAFE_F00D);

        // Response arrives (out of order): guard with exists(), then
        // compare and delete — direct lookup, no scanning.
        if (pending_reqs.exists(32'h0000_0042)) begin
            $display("ID 0x42 matched: data = %0h",
                     pending_reqs[32'h0000_0042].data);
            pending_reqs.delete(32'h0000_0042);
        end

        if (pending_reqs.exists(32'h0000_0042))
            $display("still pending");
        else
            $display("ID 0x42 deleted — %0d requests still outstanding",
                     pending_reqs.size());
    end
endmodule

// Output:
//   ID 0x42 matched: data = cafef00d
//   ID 0x42 deleted — 1 requests still outstanding
