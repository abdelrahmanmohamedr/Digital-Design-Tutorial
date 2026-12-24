// 00 — Code coverage types: statement, branch, condition, expression.
//      Code coverage = simulator instruments the RTL; it measures
//      EXECUTION, not correctness.
// ------------------------------------------------------------------
// Section 1 — statement vs branch coverage
// ------------------------------------------------------------------
module mem_slice (
    input  logic        enable,
    input  logic [7:0]  data_in,
    output logic [7:0]  data_out
);
    always_comb begin
        if (enable)
            data_out = data_in;   // line covered if enable=1 ever occurs
        else
            data_out = '0;        // line covered if enable=0 ever occurs
    end
endmodule

// BRANCH vs STATEMENT — the classic hole:
//   if (enable)
//       data_out = data_in;    // no else!
// With enable always 1, STATEMENT coverage = 100% (the only line ran).
// BRANCH coverage flags the hole: the false path (enable=0, do nothing)
// was never taken. Branch coverage always tracks BOTH directions of a
// decision, even with no explicit else.

// A case statement needs every arm hit — including default.
// A case WITHOUT a default arm creates unreachable-looking branch
// holes for undefined inputs. Always include default in RTL.

// ------------------------------------------------------------------
// Section 2 — condition vs expression coverage (masking detection)
// ------------------------------------------------------------------
// if (req_valid && !fifo_full)
//     accept_req <= 1'b1;
//
// BRANCH: overall condition true at least once AND false at least once.
// CONDITION: each operand seen as BOTH 0 and 1 somewhere in the suite
//   (req_valid 0 and 1; fifo_full 0 and 1) — not necessarily same test.
// EXPRESSION: each operand must INDEPENDENTLY change the outcome —
//   a test pair per operand, others held constant. In short:
//   condition checks that operands TOGGLED; expression checks that
//   they MATTERED.
//
// MASKING — the case only expression coverage catches:
//   if req_valid is ALWAYS 0, the AND is always 0. Condition coverage
//   FLAGS req_valid itself (never seen 1) — but PASSES fifo_full,
//   which toggles 0<->1 freely even though its value is masked:
//   flipping fifo_full alone can never change the outcome. Condition
//   coverage only asks "did the operand toggle?" — expression
//   coverage asks "did toggling it ALONE ever change the result?"
//   and flags the hole.
//
// Expression is stricter still — it can fail even when condition
// coverage fully passes on EVERY operand. For a && b && c:
//   (a,b,c) = (1,0,0) -> 0     a: seen 0,1  ok
//   (a,b,c) = (0,1,1) -> 0     b: seen 0,1  ok
//   (a,b,c) = (1,1,1) -> 1     c: seen 0,1  ok   outcome 0,1 ok
//   Condition: fully satisfied. Expression: b FAILS — b never flips
//   ALONE with a and c held constant, so nothing proves it mattered.
//
// Expression coverage ≈ MC/DC (Modified Condition/Decision Coverage),
// the same concept mandated for avionics software under DO-178C.
//
// PRACTICE: enable branch + condition + expression together — small
// runtime overhead, significantly more holes caught.

// ------------------------------------------------------------------
// Section 3 — toggle coverage: stuck signals
// ------------------------------------------------------------------
// Toggle tracks each bit transitioning BOTH 0->1 and 1->0.
//
// input logic reset_n
// If reset_n is driven low only at time 0 and never toggles again,
// the 1->0 transition is missing -> a toggle hole on a DUT INPUT
// means whole classes of scenarios were never generated.
//
// Review toggle holes on INTERFACE signals first — the fastest way to
// spot large stimulus gaps. Exclude memory arrays and clock-gating
// cells from toggle coverage to keep reports manageable.

// HOW IT'S COLLECTED (the flow):
//   compile with instrumentation (-cm line+cond+toggle / -coverage)
//   -> run all tests, each appends to the coverage DB (.vdb / .ucdb)
//   -> MERGE all runs into one database
//   -> analyze holes: add tests or justify exclusions
// Coverage is CUMULATIVE — merge before analyzing, never per-run.

// ------------------------------------------------------------------
// Section 4 — the closure reality
// ------------------------------------------------------------------
// 100% is rarely achievable: unreachable code (a default arm guarding
// impossible values) and impractical simulation time. Standard:
// project thresholds (commonly 90-95% line/branch) + DOCUMENTED,
// reviewed exclusions — not blanket exclusions to inflate numbers.
//
// CODE COVERAGE MEASURES EXECUTION, NOT CORRECTNESS:
// - no output checking (a buggy datapath hits every line)
// - no semantic awareness (a missing feature was never coded — no hole)
// - some corners unreachable by random stimulus
// - test quality invisible (one sloppy sweeping test = same 100%)
