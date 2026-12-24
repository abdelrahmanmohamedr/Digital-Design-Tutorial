// 03 — Bins: taking control of how values are grouped.
//      Coverage % = bins hit / total bins — so bin definition IS the
//      metric definition.
// ------------------------------------------------------------------
// Section 1 — manual bins, sampled manually (no sampling event!)
// ------------------------------------------------------------------
module tb_manual_bins;
    bit [2:0] mode;
    covergroup cg;                    // no sampling event on purpose
        coverpoint mode {
            bins one  = {1};
            bins five = {5};
        }
    endgroup
    initial begin
        cg cg_inst = new();
        for (int i = 0; i < 5; i++) begin
            #10 mode = $random;
            $display("[%0t] mode = 0x%0h", $time, mode);
            cg_inst.sample();         // manual sampling
        end
        $display("Coverage = %0.2f %%", cg_inst.get_inst_coverage());
    end
endmodule

// Output (values 4,1,1,3,5 — both bins hit): Coverage = 100.00 %

// ------------------------------------------------------------------
// Section 2 — automatic bins: [] makes one bin PER VALUE
// ------------------------------------------------------------------
module tb_auto_bins;
    bit [2:0] mode;
    covergroup cg;
        coverpoint mode {
            bins range[] = {[0:$]};   // 8 separate bins, one per value
        }
    endgroup
    initial begin
        cg cg_inst = new();
        for (int i = 0; i < 5; i++) begin
            #10 mode = $random;
            cg_inst.sample();
        end
        $display("Coverage = %0.2f %%", cg_inst.get_inst_coverage());
    end
endmodule

// Output (distinct values hit: 1,3,4,5): Coverage = 50.00 %  (4/8)

// ------------------------------------------------------------------
// Section 3 — a FIXED number of bins splits the range
// ------------------------------------------------------------------
module tb_fixed_bins;
    bit [2:0] mode;
    covergroup cg;
        coverpoint mode {
            bins range[4] = {[0:$]};  // bin0->[0:1] bin1->[2:3]
        }                             // bin2->[4:5] bin3->[6:7]
    endgroup
    initial begin
        cg cg_inst = new();
        for (int i = 0; i < 5; i++) begin
            #10 mode = $random;
            cg_inst.sample();
        end
        $display("Coverage = %0.2f %%", cg_inst.get_inst_coverage());
    end
endmodule

// Output — mode never hit 6 or 7, so bin3 [6:7] is unhit:
//   Coverage = 75.00 %  (3/4)

// UNEVEN splits: the first N-1 bins get an equal floor-divided share;
// the LAST bin absorbs the remainder.
//   bins range[3] = {[1:4], 7};  // 5 values into 3 bins:
//                                // bin1->1  bin2->2  bin3->[3,4,7]
//   -> same 5 samples hit bin1 and bin3, bin2 (value 2) unhit:
//   Coverage = 66.67 %
//   bins range[4] = {[1:10], 1, 3, 6};  // 13 values into 4:
//                                       // [1,2,3] [4,5,6] [7,8,9] [10,1,3,6]

// ------------------------------------------------------------------
// Section 4 — default, and the [] gotcha
// ------------------------------------------------------------------
// bins others = default;   // catches any legal value not claimed by
//                          // another bin — NOT an error catcher!
//                          // illegal values need illegal_bins instead.
//
// THE ONE-CHARACTER TRAP:
//   bins r = {[0:7]}    -> ONE bin for the whole range: hit by ANY
//                          value 0..7 (and 100% after one sample!)
//   bins r[] = {[0:7]}  -> EIGHT bins: every value must be seen.
//
// bins range[2] = {[0:$]}; on a 4-bit addr -> [0:7] and [8:15].
//
// Custom bins are what make WIDE fields practical: a 32-bit address
// grouped into named windows (low_region, high_region, reserved)
// instead of billions of automatic bins.
