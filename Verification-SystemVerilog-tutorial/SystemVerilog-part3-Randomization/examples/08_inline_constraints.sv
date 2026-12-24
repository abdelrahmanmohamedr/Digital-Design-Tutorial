// 08 — Inline constraints: randomize() with { ... } adds, never
//      replaces. Conflict = SVRNDF warning + RNDOCS culprit dump.
// ------------------------------------------------------------------
// Section 1 — compatible inline constraint: both true at once
// ------------------------------------------------------------------
class Item;
    rand bit [7:0] id;
    constraint c_id { id < 25; }
endclass

module tb_inline_ok;
    initial begin
        Item itm = new();
        itm.randomize() with { id == 10; };
        $display("Item Id = %0d", itm.id);    // always 10
    end
endmodule

// Output: Item Id = 10   (10 and <25 coexist fine)

// ------------------------------------------------------------------
// Section 2 — incompatible inline constraint: the whole call fails
// ------------------------------------------------------------------
class Item2;
    rand bit [7:0] id;
    constraint c_id { id == 25; }
endclass

module tb_inline_conflict;
    initial begin
        Item2 itm = new();
        if (!itm.randomize() with { id < 10; })
            $display("Randomization failed");
        $display("Item Id = %0d", itm.id);
    end
endmodule

// Output — ncsim reports the failure AND names the culprits:
//   ncsim: *W,SVRNDF: The randomize method call failed.
//   ncsim: *W,RNDOCS: These constraints contribute to the set of
//     conflicting constraints:
//     constraint c_id { id == 25; }; (./testbench.sv,4)
//       if (! itm.randomize() with { id < 10; }) (./testbench.sv,10)
//   Randomization failed
//   Item Id = 0          <- stale prior value, NOT a sentinel!

// The same failure happens even for two individually-valid pinned
// values: with { id == 10; } vs c_id { id == 25; } — a variable
// cannot equal two different specific values at once.

// ------------------------------------------------------------------
// Section 3 — to REPLACE a constraint, disable it first
// ------------------------------------------------------------------
// If a test genuinely needs to replace c_id rather than add to it:
//   itm.c_id.constraint_mode(0);          // disable the original rule
//   itm.randomize() with { id < 10; };    // now this alone governs id
//   itm.c_id.constraint_mode(1);          // re-enable afterward

// RULES:
// - Inline constraints AND-combine with all class constraints for that
//   one call — valid in isolation is not enough, it must coexist.
// - A failed randomize() leaves variables at their STALE values (0 can
//   look legitimate — checking the return value is the only reliable
//   detection).
// - RNDOCS dumps list exactly which constraints/variables conflicted —
//   read them instead of guessing.
// - Inline can never override or disable a class rule — that needs
//   constraint_mode(0).
