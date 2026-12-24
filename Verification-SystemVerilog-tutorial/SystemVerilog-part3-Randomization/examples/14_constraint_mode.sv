// 14 — constraint_mode(): toggle a constraint block at runtime.
//      Disabling removes the restriction — the variable falls back to
//      its FULL natural range, not to any special value.
// ------------------------------------------------------------------
// Section 1 — query state (function form), randomize enabled
// ------------------------------------------------------------------
class Fruits;
    rand bit[3:0] num;
    constraint c_num { num > 4; num < 9; }   // legal: 5,6,7,8
endclass

module tb_cm_on;
    initial begin
        Fruits f = new();
        $display("Before randomization num = %0d", f.num);
        if (f.c_num.constraint_mode())          // function: 1 = enabled
            $display("Constraint c_num is enabled");
        f.randomize();
        $display("After randomization num = %0d", f.num);
    end
endmodule

// Output:
//   Before randomization num = 0
//   Constraint c_num is enabled
//   After randomization num = 8

// ------------------------------------------------------------------
// Section 2 — disable: the full natural range returns
// ------------------------------------------------------------------
module tb_cm_off;
    initial begin
        Fruits f = new();
        f.c_num.constraint_mode(0);             // task form: turn OFF
        if (f.c_num.constraint_mode())
            $display("Constraint c_num is enabled");
        else
            $display("Constraint c_num is disabled");
        f.randomize();
        $display("After randomization num = %0d", f.num);
        // Re-enabling (constraint_mode(1)) restores the exact rule.
    end
endmodule

// Output — num escapes the (4,9) window to a legal 4-bit value:
//   Constraint c_num is disabled
//   After randomization num = 15

// ------------------------------------------------------------------
// Section 3 — a typo'd constraint name fails at COMPILE time
// ------------------------------------------------------------------
module tb_cm_typo;
    initial begin
        Fruits f = new();
        // f.c_does_not_exist.constraint_mode(1);
        // ^ ncvlog: *E,NOTCLM: c_does_not_exist is not a class item.
        // Compile error — never a silent runtime failure.
    end
endmodule

// RULES:
// - constraint_mode() is a built-in and CANNOT be overridden.
// - Task form (0/1) sets state; function form (no arg) returns it.
// - Disabling does not assign any fallback value — it just removes
//   that rule, letting the type's whole range back in.
// - Per-instance unless declared static (see 13_static_constraints.sv).
// - Use: deliberately generate illegal/out-of-range values for one
//   directed test without a dedicated subclass.
