// 16 — unique: mutual distinctness for a variable list or array —
//      and the pigeonhole failure when the range is too small.
//      Source: ChipVerify "SystemVerilog Unique Constraint"

// ------------------------------------------------------------------
// Section 1 — unique over a list, combined with pinned values
// ------------------------------------------------------------------
class ABC;
    rand bit [1:0] a, b, c;
    constraint c_unique { unique {a, b, c}; }
    constraint c_pin    { a == 0; b == 1; }
endclass

module tb_unique_list;
    initial begin
        ABC abc = new();
        repeat (3) begin
            void'(abc.randomize());
            $display("a=%0d b=%0d c=%0d", abc.a, abc.b, abc.c);
        end
    end
endmodule

// Output — c must differ from both pins: only 2 or 3 remain:
//   a=0 b=1 c=2     a=0 b=1 c=3     a=0 b=1 c=2

// ------------------------------------------------------------------
// Section 2 — unique over an array: a random permutation
// ------------------------------------------------------------------
class ABC2;
    rand bit [1:0] arr[4];        // 4 elements, 4 possible values
    constraint c_unique { unique {arr}; }
endclass

module tb_unique_array;
    initial begin
        ABC2 abc = new();
        void'(abc.randomize());
        $display("arr = %p", abc.arr);
    end
endmodule

// Output — all four values, each exactly once, in some order:
//   arr = '{'h2, 'h0, 'h3, 'h1}

// ------------------------------------------------------------------
// Section 3 — the pigeonhole failure: more items than values
// ------------------------------------------------------------------
class ABC3;
    rand bit a, b, c;                 // 1 bit each: only 0 or 1 exist
    constraint c_unique { unique {a, b, c}; }
endclass

module tb_pigeonhole;
    initial begin
        ABC3 abc = new();
        if (!abc.randomize())
            $display("Randomization failed — 3 distinct values, only 2 exist");
        // *W,SVRNDF on every call, every seed: unique can never be
        // satisfied here. Widening to 2 bits each would fix it.
    end
endmodule

// Output: Randomization failed — 3 distinct values, only 2 exist

// ------------------------------------------------------------------
// Section 4 — the practice: excluding one value via a pinned var
// ------------------------------------------------------------------
class ABC4;
    rand bit [1:0] a, b;
    rand bit [1:0] excluded;
    constraint c_unique  { unique {a, b, excluded}; }
    constraint c_exclude { excluded == 2'd2; }    // 2 is banned
endclass

// a and b end up as two different values from the remaining
// {0, 1, 3}. unique's braces cannot hold a bare literal — the
// auxiliary pinned variable is the standard trick.

// RULES:
// - unique {a, b, c} == a != b; a != c; b != c; — just concise and it
//   scales to arrays where pairwise writing is impractical.
// - Other constraints (pins) shrink the pool unique draws from.
// - unique guarantees distinctness within ONE randomize() call —
//   no-repeat-ACROSS-calls is randc's job instead.
// - Canonical use: no two in-flight transactions share a tag/ID.
