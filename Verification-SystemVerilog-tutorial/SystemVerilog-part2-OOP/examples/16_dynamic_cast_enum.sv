// 16 — $cast on enums: the original use, and task-vs-function failure.
//      Source: ChipVerify "SystemVerilog Dynamic Cast"

// ------------------------------------------------------------------
// Section 1 — ordinary assignment to an enum is simulator-dependent!
// ------------------------------------------------------------------
typedef enum { PENNY=1, FIVECENTS=5, DIME=10, QUARTER=25, DOLLAR=100 } Cents;

module tb_enum_cast;
    Cents myCent;

    initial begin
        $cast(myCent, 10 + 5 + 10);        // 25 -> QUARTER
        $display("Money=%s", myCent.name());

        // myCent = 10 + 5 + 10;   // WITHOUT $cast:
        //   Riviera-PRO: hard compile error (VCP2694)
        //   ncsim:       only a WARNING (ENUMERR) — and it proceeds!
        //   Same code, different behavior per simulator — use $cast.
    end
endmodule

// Output: Money=QUARTER

// ------------------------------------------------------------------
// Section 2 — an invalid value, cast as a TASK (return ignored)
// ------------------------------------------------------------------
module tb_invalid_task;
    Cents myCent;
    initial begin
        $cast(myCent, 75);
        // ^ ncsim: *E,INVCST: Invalid cast: the source expression can
        //   not be cast to the type of the destination variable.
        //   (RUNTIME error — no way to catch it beforehand)
        $display("Money=%s", myCent.name());
        // myCent was left at 0 — not a named value of this enum
        // (values start at 1), so .name() prints nothing.
    end
endmodule

// Output: Money=

// ------------------------------------------------------------------
// Section 3 — the same invalid value, cast as a FUNCTION
// ------------------------------------------------------------------
module tb_invalid_fn;
    Cents myCent;
    initial begin
        if ($cast(myCent, 75))
            $display("Cast passed");
        else
            $display("Cast failed");    // caught cleanly — no error at all
    end
endmodule

// Output: Cast failed

// ------------------------------------------------------------------
// Section 4 — the practice: two function-form casts in a row
// ------------------------------------------------------------------
module tb_practice;
    Cents myCent;
    initial begin
        if ($cast(myCent, 50 + 50))          // 100 = DOLLAR
            $display("Cast passed: %s", myCent.name());
        else
            $display("Cast failed");

        if ($cast(myCent, 50))               // 50 matches nothing
            $display("Cast passed: %s", myCent.name());
        else
            $display("Cast failed");         // myCent STILL holds DOLLAR —
                                             // a failed cast never changes
                                             // the target variable
    end
endmodule

// Output:
//   Cast passed: DOLLAR
//   Cast failed

// RULES:
//   task form     : success assigns | failure = runtime error
//   function form : success returns 1 | failure returns 0, no error
//   either way    : a failed cast leaves the target EXACTLY as it was
