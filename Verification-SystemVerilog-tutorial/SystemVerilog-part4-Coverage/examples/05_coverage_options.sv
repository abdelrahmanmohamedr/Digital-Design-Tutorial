// 06 — Coverage options: at_least, goal, weight, auto_bin_max,
//      per_instance, comment — and option vs type_option.
// ------------------------------------------------------------------
// Section 1 — at_least: hits required before a bin counts
// ------------------------------------------------------------------
covergroup cg_addr @(posedge clk);
    cp_addr : coverpoint addr {
        option.at_least = 3;      // a bin needs 3 HITS to count covered
        bins low  = {[0:63]};
        bins high = {[64:127]};
    }
endgroup

// low hit exactly 3 times, high hit once -> 50% (low counts, high
// does not yet). Default at_least = 1: any single hit counts.

// ------------------------------------------------------------------
// Section 2 — goal: the verdict threshold, NOT the percentage
// ------------------------------------------------------------------
covergroup cg_mode @(posedge clk);
    option.goal = 80;             // "done" once 80% of bins are hit
    cp_mode : coverpoint mode {
        bins b[] = {0,1,2,3,4,5,6,7,8,9};   // 10 explicit bins
    }
endgroup

// 8/10 bins hit -> reports 80% (same number as with no goal) AND the
// goal is MET. 7/10 -> reports 70%, goal not met. The reported
// percentage NEVER changes because of goal — only the verdict does.
// With goal < 100, a met goal does NOT mean every bin was hit.

// ------------------------------------------------------------------
// Section 3 — weight: contribution to a COMBINED score
// ------------------------------------------------------------------
covergroup cg1 @(posedge clk);
    option.weight = 5;            // counts 5x in the aggregate
    // ...
endgroup
covergroup cg2 @(posedge clk);
    option.weight = 1;            // default
    // ...
endgroup

// cg1 at 100%, cg2 at 0%:
//   plain average would say 50%
//   weighted: (5x100 + 1x0) / (5+1) = 83.3%
// weight never changes a covergroup's OWN percentage — only how it
// combines with others.
// PRACTICE: cg_a 60% @ weight 3 + cg_b 100% @ weight 1:
//   (3x60 + 1x100) / 4 = 70%.

// ------------------------------------------------------------------
// Section 4 — auto_bin_max, per_instance, comment
// ------------------------------------------------------------------
// option.auto_bin_max = N;   // cap on auto-created bins (default 64)
//                            // — a wide un-bin'd coverpoint gets split
//                            //   into at most N auto bins
// option.per_instance = 1;   // report EACH instance separately; by
//                            // default instances of the same covergroup
//                            // merge into one aggregate — per_instance
//                            // matters when every instance of a
//                            // multi-instantiated IP must be exercised
// option.comment = "...";    // documentation string in the report;
//                            // no effect on the number

// ------------------------------------------------------------------
// Section 5 — option vs type_option
// ------------------------------------------------------------------
// option.name = value;       -> THIS instance (or its own default)
// type_option.name = value;  -> the covergroup TYPE: shared identically
//                               by every instance, not overridable per
//                               instance
// Using the wrong one: a setting meant for everywhere only changes one
// instance (or vice versa).

// THE CLOSURE CONTEXT:
// goal gives sign-off a realistic target; weight makes critical
// protocol areas dominate the project-wide number; per_instance
// guarantees each clone of an IP was actually exercised.
