// 12 — solve...before: re-weighting probabilities WITHOUT changing
//      legality. Default = uniform across the JOINT solution space.

// ------------------------------------------------------------------
// Section 1 — WITHOUT solve...before: P(a=1) is only 1/5 = 20%
//   Valid (a,b) pairs: (0,0)(0,1)(0,2)(0,3)(1,3) — all equally likely.
//   Only 1 of 5 has a=1, so the single-bit a lands on 1 just 20%.
// ------------------------------------------------------------------
class ABC;
    rand bit        a;
    rand bit [1:0]  b;
    constraint c_ab { a -> b == 3'h3; }
endclass

module tb_no_solve;
    initial begin
        ABC abc = new;
        for (int i = 0; i < 8; i++) begin
            abc.randomize();
            $display("a=%0d b=%0d", abc.a, abc.b);
        end
    end
endmodule

// Output — a=1 appears only occasionally:
//   a=0 b=0   a=0 b=1   a=0 b=0   a=0 b=1
//   a=0 b=2   a=1 b=3   a=0 b=3   a=0 b=3

// ------------------------------------------------------------------
// Section 2 — WITH solve a before b: a gets a flat 50/50 first,
//   then b is resolved. P(a=1) jumps from 20% to 50%.
//   Pair probabilities: (0,x) each 1/8=12.5%, (1,3) = 50%.
// ------------------------------------------------------------------
class ABC2;
    rand bit        a;
    rand bit [1:0]  b;
    constraint c_ab { a -> b == 3'h3;
                      solve a before b;      // order hint ONLY
                    }
endclass

module tb_solve;
    initial begin
        ABC2 abc = new;
        for (int i = 0; i < 8; i++) begin
            abc.randomize();
            $display("a=%0d b=%0d", abc.a, abc.b);
        end
    end
endmodule

// Output — a=1 now shows up far more often:
//   a=1 b=3   a=1 b=3   a=0 b=1   a=0 b=0
//   a=0 b=0   a=0 b=1   a=1 b=3   a=0 b=2

// ------------------------------------------------------------------
// Section 3 — the practice: compute the shift for a wider b
// ------------------------------------------------------------------
// rand bit a;  rand bit [2:0] b;  constraint c { a -> b == 3'h7; }
//   WITHOUT: 8 pairs with a=0 + 1 pair with a=1 = 9 total
//            -> P(a=1) = 1/9 ≈ 11.1%
//   WITH solve a before b: a is 50/50 on its own
//            -> P(a=1) = 50%
// The wider b gets, the more the default dilutes a=1 — and the more
// solve...before restores it.

// RULES:
// - The solver distributes uniformly over COMBINATIONS, not per
//   variable — a variable corresponding to fewer combos becomes rarer.
// - solve...before changes probability weighting ONLY: every generated
//   combination still satisfies the original constraint.
// - Not allowed on randc variables (they are always solved first).
// - Variables must be integral; circular orderings
//   (solve a before b + solve b before a) are illegal.
// - Classic use: boost an error-injection corner case that the sheer
//   number of "normal" combinations would otherwise drown out.
