// 18 — Constraint expression rules: one relational operator per
//      expression, == (never =), bidirectional simultaneous solving.
// ------------------------------------------------------------------
// Section 1 — chained relational operators compile but LIE
// ------------------------------------------------------------------
class MyClass;
    rand bit [3:0] min, typ, max;
    rand bit [3:0] fixed;

    constraint my_range { 3 < min;         // each comparison its own
                          typ < max;       // expression — the solver
                          typ > min;       // ANDs them automatically
                          max < 14; }

    // constraint my_error { 0 < min < typ < max < 128; }
    // ^ compiles, but parses as ((((0<min) < typ) < max) < 128):
    //   each < yields 0 or 1, which then gets compared to the NEXT
    //   variable. It does NOT order the variables. Never chain.

    constraint c_fixed { fixed == 5; }     // == fixes; = has NO meaning

    function string display();
        return $sformatf("min=%0d typ=%0d max=%0d fixed=%d", min, typ, max, fixed);
    endfunction
endclass

module tb_expressions;
    initial begin
        for (int i = 0; i < 5; i++) begin
            myClass cls = new();
            cls.randomize();
            $display("itr=%0d %s", i, cls.display());
        end
    end
endmodule

// Output — every row satisfies all three conditions at once:
//   itr=0 min=7 typ=9 max=12 fixed=5
//   itr=1 min=4 typ=9 max=12 fixed=5
//   itr=2 min=7 typ=10 max=13 fixed=5
//   itr=3 min=4 typ=6 max=11 fixed=5
//   itr=4 min=8 typ=12 max=13 fixed=5

// ------------------------------------------------------------------
// Section 2 — inside vs relational bounds, and inverted inside
// ------------------------------------------------------------------
// constraint new_range { typ inside {[32:256]}; }   // == the two bounds
// constraint spec_range { typ inside {32, 64, 128}; } // value list
// rand bit [2:0] typ;
// constraint inv_range { !(typ inside {[3:6]}); }   // output: 0,1,7 only

// ------------------------------------------------------------------
// Section 3 — bidirectional: two blocks narrow to their intersection
// ------------------------------------------------------------------
class myClass2;
    rand bit [3:0] val;
    constraint c1 { val > 3; val < 12; }   // alone: 4..11
    constraint c2 { val >= 10; }           // alone: 10..15
endclass

module tb_bidirectional;
    initial begin
        for (int i = 0; i < 5; i++) begin
            myClass2 cls = new();
            cls.randomize();
            $display("itr=%0d val=%0d", i, cls.val);
        end
    end
endmodule

// Output — only 10 and 11, regardless of block order in the source:
//   itr=0 val=11   itr=1 val=11   itr=2 val=11
//   itr=3 val=10   itr=4 val=10

// RULES:
// - A constraint block contains EXPRESSIONS, not procedural statements
//   — no assignments, no begin/end (curly braces are the grouping).
// - Constraints are BIDIRECTIONAL: any expression can constrain any
//   variable, whichever side of the comparison it sits on.
