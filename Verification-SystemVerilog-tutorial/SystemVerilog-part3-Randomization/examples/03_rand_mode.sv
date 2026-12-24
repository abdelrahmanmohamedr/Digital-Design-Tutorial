// 03 — rand_mode(): turn randomization off per variable or per object.
// ------------------------------------------------------------------
// Section 1 — enabled by default; query state with no argument
// ------------------------------------------------------------------
class Fruits;
    rand bit [3:0] var1;
    rand bit [1:0] var2;
endclass

module tb_rand_mode_on;
    initial begin
        Fruits f = new();
        $display("Before randomization var1=%0d var2=%0d", f.var1, f.var2);
        if (f.var1.rand_mode())
            if (f.var2.rand_mode())
                $display("Randomization of all variables enabled");
        f.randomize();
        $display("After randomization var1=%0d var2=%0d", f.var1, f.var2);
    end
endmodule

// Output:
//   Before randomization var1=0 var2=0
//   Randomization of all variables enabled
//   After randomization var1=15 var2=3

// ------------------------------------------------------------------
// Section 2 — disable ONE variable: it keeps its current value
// ------------------------------------------------------------------
module tb_rand_mode_var;
    initial begin
        Fruits f = new();
        f.var1.rand_mode(0);                 // task form: set state
        if (f.var1.rand_mode())
            $display("var1 enabled");
        else
            $display("Randomization of var1 disabled");
        f.randomize();
        $display("After randomization var1=%0d var2=%0d", f.var1, f.var2);
    end
endmodule

// Output — var1 stays at 0 (not reset: skipped by the solver entirely);
//   var2, still enabled, is randomized as usual:
//   Randomization of var1 disabled
//   After randomization var1=0 var2=3

// ------------------------------------------------------------------
// Section 3 — disable the WHOLE object at once
// ------------------------------------------------------------------
module tb_rand_mode_obj;
    initial begin
        Fruits f = new();
        f.rand_mode(0);                      // every rand property inside
        if (!f.var1.rand_mode())
            if (!f.var2.rand_mode())
                $display("Randomization of all variables disabled");
        f.randomize();                       // still returns success,
        $display("After randomization var1=%0d var2=%0d", f.var1, f.var2);
        //   ...but nothing changes — nothing left for the solver to do.
    end
endmodule

// Output:
//   Randomization of all variables disabled
//   After randomization var1=0 var2=0

// RULES:
// - rand_mode(0/1) as a task sets state; rand_mode() as a function
//   returns 1 (enabled) / 0 (disabled).
// - State is PER OBJECT INSTANCE — disabling f1.var1 never affects
//   another Fruits object.
// - A disabled variable is not cleared: it keeps whatever value it
//   held when disabled.
// - rand_mode targets a VARIABLE; constraint_mode targets a BLOCK.
//   They are not interchangeable.
// - Typical use: lock a packet's protocol version / destination after
//   the first randomization so later calls only randomize the payload.
