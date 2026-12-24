// 02 — Covergroups & coverpoints: the functional coverage building
//      blocks, sampling events, and reading the percentage.
// ------------------------------------------------------------------
// Section 1 — one coverpoint, sampled on a clock edge
// ------------------------------------------------------------------
module tb_cov1;
    bit [1:0] mode;
    bit       clk;
    always #20 clk = ~clk;

    covergroup cg @(posedge clk);     // sampling event
        coverpoint mode;              // 2 bits -> 4 automatic bins
    endgroup

    cg cg_inst;

    initial begin
        cg_inst = new();              // instantiate like a class object
        for (int i = 0; i < 5; i++) begin
            @(negedge clk);
            mode = $random;           // stimulus: fresh value each cycle
            $display("[%0t] mode=0x%0h", $time, mode);
        end
    end

    initial begin
        #500 $display("Coverage = %0.2f %%", cg_inst.get_inst_coverage());
        $finish;
    end
endmodule

// Output — only 0x0 and 0x1 ever appeared: 2 of 4 bins hit.
//   Coverage = 50.00 %
// Coverage % = bins hit / total bins.

// ------------------------------------------------------------------
// Section 2 — multiple coverpoints (variables, slices, expressions)
// ------------------------------------------------------------------
module tb_cov2;
    bit [1:0] mode;.
    bit [2:0] cfg;
    bit       clk;
    always #20 clk = ~clk;

    covergroup cg @(posedge clk);
        cp_mode    : coverpoint mode;        // plain variable
        cp_cfg_10  : coverpoint cfg[1:0];    // a bit-slice
        cp_cfg_lsb : coverpoint cfg[0];      // a single bit
        cp_sum     : coverpoint (mode + cfg);// a whole expression
    endgroup

    cg cg_inst;
    initial begin
        cg_inst = new();
        for (int i = 0; i < 5; i++) begin
            @(negedge clk);
            mode = $random; cfg = $random;
        end
    end
    initial #500 begin
        $display("Coverage = %0.2f %%", cg_inst.get_inst_coverage());
        $finish;
    end
endmodule

// Output: Coverage = 78.12 %
// cp_mode 50% (2/4) + cp_cfg_10 100% + cp_cfg_lsb 100% + cp_sum 62.5% (5/8)
// -> the covergroup's number is the AVERAGE across its coverpoints:
//    (50 + 100 + 100 + 62.5) / 4 = 78.125%

// ------------------------------------------------------------------
// Section 3 — sampling control: sample()/@event, iff, start/stop
// ------------------------------------------------------------------
// Two sampling triggers:
//   covergroup cg @(posedge clk);    // automatic on the event
//   covergroup cg2 @ (eventA);       // eventA triggered with ->eventA;
//   ...or no event, and you call cg_inst.sample() yourself.
//
// Conditional collection, two ways:
//   coverpoint mode iff (!_if.reset) { ... }   // per-coverpoint guard
//   cg.stop(); ... cg.start();                 // whole-group toggle
//
// Without an iff/stop guard, the coverpoint happily samples garbage
// during reset — polluting bins with values no real stimulus hit.
// Without ANY sampling event and no sample() call, coverage silently
// stays 0% forever — no error warns you.

// ------------------------------------------------------------------
// Section 4 — the practice: custom bins replace default bins
// ------------------------------------------------------------------
// coverpoint key {
//     bins low  = {[0:1]};
//     bins high = {[2:3]};
// }
// 2 custom bins instead of 4 automatic ones — key hits 100% as soon
// as ANY value from each half has been seen.

// FUNCTIONAL COVERAGE'S CORE LIMITATION:
// it is only as good as the model written for it. 10 spec features,
// 3 forgotten in the coverage model -> the report can show 100% while
// 3 features were never measured at all. Coverage models need spec
// review, not just code review.
