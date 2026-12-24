// 13 — static constraints: constraint_mode() state shared per CLASS,
//      not per instance (the logic itself is unchanged).

// ------------------------------------------------------------------
// Section 1 — non-static (default): each instance has its own copy
// ------------------------------------------------------------------
class ABC;
    rand bit [3:0] a;
    constraint c1 { a > 5; }                // non-static
    static constraint c2 { a < 12; }        // static
endclass

module tb_nonstatic_off;
    initial begin
        ABC obj1 = new;
        ABC obj2 = new;
        obj1.c1.constraint_mode(0);          // ONLY obj1's copy goes off
        for (int i = 0; i < 3; i++) begin
            obj1.randomize();
            obj2.randomize();
            $display("obj1.a = %0d, obj2.a = %0d", obj1.a, obj2.a);
        end
    end
endmodule

// Output — obj1 shows a=3 (below c1's >5) but obj2 stays in (5,12):
//   obj1.a = 3, obj2.a = 6
//   obj1.a = 7, obj2.a = 11
//   obj1.a = 6, obj2.a = 6

// ------------------------------------------------------------------
// Section 2 — static: disabling through ANY handle affects ALL
// ------------------------------------------------------------------
module tb_static_off;
    initial begin
        ABC obj1 = new;
        ABC obj2 = new;
        obj1.c2.constraint_mode(0);          // class-wide, through obj1!
        for (int i = 0; i < 3; i++) begin
            obj1.randomize();
            obj2.randomize();
            $display("obj1.a = %0d, obj2.a = %0d", obj1.a, obj2.a);
        end
    end
endmodule

// Output — BOTH objects show values above 11 (c2 off everywhere),
// while non-static c1 keeps everything above 5 on both:
//   obj1.a = 15, obj2.a = 12
//   obj1.a = 9, obj2.a = 15
//   obj1.a = 14, obj2.a = 6

// RULES:
// - static changes ONLY how constraint_mode() propagates — the
//   constraint's logic while enabled is identical.
// - The shared state reaches instances created AFTER the mode change
//   too (there is exactly one enable/disable state per class).
// - Disabling through one instance's handle disables it everywhere,
//   regardless of which handle made the call.
// - Use: a hard protocol-wide legality rule that should never be
//   bypassed per-instance — but can be switched off entirely (debug /
//   formal) with one call.
// - Not to be confused with a static class PROPERTY (which shares a
//   VALUE): a static constraint shares only its on/off state.
