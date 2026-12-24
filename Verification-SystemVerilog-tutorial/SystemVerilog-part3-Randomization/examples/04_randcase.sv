// 04 — randcase: weighted random branch selection, no class needed.
// ------------------------------------------------------------------
// Section 1 — weights 1 / 5 / 3: probability = weight / sum
// ------------------------------------------------------------------
module tb_randcase;
    initial begin
        for (int i = 0; i < 10; i++)
            randcase
                1 : $display("Wt 1");    // 1/9  = 11.11%
                5 : $display("Wt 5");    // 5/9  = 55.56%
                3 : $display("Wt 3");    // 3/9  = 33.33%
            endcase
    end
endmodule

// Output — Wt 5 most often, Wt 1 least:
//   Wt 5  Wt 5  Wt 3  Wt 5  Wt 1  Wt 3  Wt 5  Wt 3  Wt 3  Wt 5

// ------------------------------------------------------------------
// Section 2 — a zero-weight branch is never taken
// ------------------------------------------------------------------
module tb_randcase_zero;
    initial begin
        for (int i = 0; i < 5; i++)
            randcase
                0 : $display("Wt 0");    // contributes nothing — never runs
                5 : $display("Wt 5");
                3 : $display("Wt 3");
            endcase
    end
endmodule

// Output: only Wt 5 / Wt 3 appear. Wt 0 never does.

// ------------------------------------------------------------------
// Section 3 — ALL weights zero: legal, but nothing happens
// ------------------------------------------------------------------
module tb_randcase_all_zero;
    initial begin
        randcase
            0 : $display("Wt 0.1");
            0 : $display("Wt 0.2");
            0 : $display("Wt 0.3");
        endcase
        // ncsim: *W,RANDNOB: The sum of the weight expressions in the
        //   randcase statement is 0. No randcase branch was taken.
        // Runtime WARNING, not a compile error — easy to miss in a
        // regression log when the weights come from variables.
    end
endmodule

// ------------------------------------------------------------------
// Section 4 — the practice: weighted transaction-type selector
// ------------------------------------------------------------------
module tb_selector;
    initial begin
        repeat (10) begin
            randcase
                10 : $display("READ");    // 10/21 ≈ 47.6%
                10 : $display("WRITE");   // 10/21 ≈ 47.6% (equal to READ)
                1  : $display("ERROR");   //  1/21 ≈ 4.8%  (~1-in-20)
            endcase
        end
    end
endmodule

// RULES:
// - Weights are NOT percentages — only the ratios matter. 1,5,3 is the
//   same distribution as 10,50,30 or 100,500,300.
// - Internally: one random draw in [0, sum); branches cover it in
//   declaration order.
// - randcase is a standalone PROCEDURAL statement — no rand variable,
//   no randomize() call. A dist constraint, by contrast, only acts on
//   the next randomize() of the class that holds it.
// - Typical use: mostly normal read/write traffic with occasional
//   injected error scenarios.
