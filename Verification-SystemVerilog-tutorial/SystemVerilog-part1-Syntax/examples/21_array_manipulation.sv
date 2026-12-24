// SystemVerilog Part 1 (25: Array manipulation methods
//
// Shared pattern: array.method(iterator) with (expression).
// Default iterator name is item. with is MANDATORY for the find
// family; optional for min/max/unique; disallowed for reverse/shuffle.

// ------------------------------------------------------------------
// Section 1 (locator methods (never modify the array)
// find() returns VALUES; find_index() returns POSITIONS.
// ------------------------------------------------------------------
module tb_locators;
    int array[9] = '{4, 7, 2, 5, 7, 1, 6, 3, 1};
    int res[$];

    initial begin
        res = array.find(x) with (x > 3);           // '{4, 7, 5, 7, 6}
        $display("find(x) : %p", res);

        res = array.find_index with (item == 4);    // index of value 4
        $display("find_index : res[%0d] = 4", res[0]);

        res = array.find_first with (item < 5 & item >= 3);
        $display("find_first : %p", res);           // '{4}

        res = array.find_first_index(x) with (x > 5);
        $display("find_first_index: %p", res);      // '{1}

        res = array.find_last with (item <= 7 & item > 3);
        $display("find_last : %p", res);            // '{6}

        res = array.find_last_index(x) with (x < 3);
        $display("find_last_index : %p", res);      // '{8}
    end
endmodule

// Output:
//   find(x) : '{4, 7, 5, 7, 6}
//   find_index : res[0] = 4
//   find_first : '{4}
//   find_first_index: '{1}
//   find_last : '{6}
//   find_last_index : '{8}

// ------------------------------------------------------------------
// Section 2 (ordering (mutate IN PLACE) and reduction (one value)
// reverse/shuffle: with clause is ILLEGAL. sort/rsort: optional with.
// Reductions: sum/product/and/or/xor  xor() = instant parity check.
// ------------------------------------------------------------------
module tb_order_reduce;
    int array[9] = '{4, 7, 2, 5, 7, 1, 6, 3, 1};

    initial begin
        array.reverse();
        $display("reverse : %p", array);
        array.sort();
        $display("sort : %p", array);
        array.rsort();
        $display("rsort : %p", array);

        array.shuffle();               // no with clause allowed
        $display("shuffle : %p", array);
    end
endmodule

// Output (shuffle result varies):
//   reverse : '{1, 3, 6, 1, 7, 5, 2, 7, 4}
//   sort : '{1, 1, 2, 3, 4, 5, 6, 7, 7}
//   rsort : '{7, 7, 6, 5, 4, 3, 2, 1, 1}
//   shuffle : '{3, 6, 2, 5, 4, 7, 7, 1, 1}

module tb_reduce;
    int array[4] = '{1, 2, 3, 4};

    initial begin
        $display("sum = %0d", array.sum());
        $display("product = %0d", array.product());
        $display("and = 0x%0h", array.and());
        $display("or = 0x%0h", array.or());
        $display("xor = 0x%0h", array.xor());
    end
endmodule

// Output:
//   sum = 10
//   product = 24
//   and = 0x0
//   or = 0x7
//   xor = 0x4

// ------------------------------------------------------------------
// Section 4 (the with-clause rules as compile-time facts. Uncomment
// each marked line one at a time to see the exact compiler message.
// ------------------------------------------------------------------
module tb_with_rules;
    int arr [$] = '{4, 7, 5, 1, 6};

    initial begin
        // RULE 1: find family REQUIRES with (this does not compile:
        //   res = arr.find();                    // ERROR: missing with
        // RULE 2: min/max/unique treat with as OPTIONAL:
        int mn = arr.min();                      // legal: 1
        int mx = arr.max();                      // legal: 7
        int uv [] = arr.unique();                // legal
        // RULE 3: reverse/shuffle NEVER take with (does not compile:
        //   arr.reverse() with (item);           // ERROR: no with allowed
        // RULE 4: ordering methods return NOTHING (assign = illegal:
        //   int copy [] = arr.sort();            // ERROR: void method
        // RULE 5: iterator defaults to item; naming it with (x) renames it:
        int res2 [] = arr.find(x) with (x % 2 == 0);  // evens: '{4, 6}
        int cnt = res2.size();
        $display("min=%0d max=%0d evens=%0d", mn, mx, cnt);
    end
endmodule

// Output: min=1 max=7 evens=2   (4 and 6)
