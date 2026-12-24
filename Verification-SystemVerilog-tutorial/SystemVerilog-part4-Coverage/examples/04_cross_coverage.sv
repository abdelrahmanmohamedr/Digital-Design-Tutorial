// 04 — Cross coverage: combinations across coverpoints, binsof +
//      intersect, illegal_bins / ignore_bins.
// ------------------------------------------------------------------
// Section 1 — a basic cross: the full product matrix
// ------------------------------------------------------------------
covergroup master_slave_cg @(posedge clk);
    master_id_cp : coverpoint master_id {
        bins master0 = {0};
        bins master1 = {1};
        bins master2 = {2};
        bins master3 = {3};
    }
    slave_id_cp : coverpoint slave_id {
        bins slave0 = {0};
        bins slave1 = {1};
        bins slave2 = {2};
        bins slave3 = {3};
    }
    ms_cross : cross master_id_cp, slave_id_cp;   // 4 x 4 = 16 bins:
endgroup                                          // <master0,slave0> ...
                                                  // up to <master3,slave3>
// Cross bin count = PRODUCT of the coverpoints' bin counts.
// "Did master 0 ever talk to slave 1?" — invisible without a cross.

// ------------------------------------------------------------------
// Section 2 — user-defined cross bins with binsof / intersect
// ------------------------------------------------------------------
covergroup master_slave_refined @(posedge clk);
    master_id_cp : coverpoint master_id { bins master0={0}; bins master1={1};
                                          bins master2={2}; bins master3={3}; }
    slave_id_cp  : coverpoint slave_id  { bins slave0={0}; bins slave1={1};
                                          bins slave2={2}; bins slave3={3}; }
    ms_cross : cross master_id_cp, slave_id_cp {
        // two selections ANDed -> exactly <master0, slave1>:
        bins master0_slave1 = binsof(master_id_cp.master0) &&
                              binsof(slave_id_cp.slave1);
        // no condition on master -> ANY master with slave 3 (4 products):
        bins any_master_slave3 = binsof(slave_id_cp.slave3);
        // intersect checks OVERLAP, not containment — [0:1] selects
        // master0 and master1 bins and slave3 selects slave3 bin -> 2 products:
        bins low_masters_slave3 = binsof(master_id_cp) intersect {[0:1]} &&
                                  binsof(slave_id_cp) intersect {3};
        // two selections ORed -> master3 OR slave0:
        // 4 + 4 - 1 (<master3, slave0> is in both) = 7 products
        bins master3_or_slave0 = binsof(master_id_cp.master3) ||
                                 binsof(slave_id_cp.slave0);
    }
endgroup

// ------------------------------------------------------------------
// Section 3 — illegal_bins and ignore_bins
// ------------------------------------------------------------------
covergroup master_slave_exceptions @(posedge clk);
    master_id_cp : coverpoint master_id {
        bins master0={0}; bins master1={1};
        bins master2={2}; bins master3={3};
        // no such master -> runtime ERROR if sampled:
        illegal_bins bad_master = {[4:7]};
    }
    slave_id_cp : coverpoint slave_id {
        bins slave0={0}; bins slave1={1};
        bins slave2={2}; bins slave3={3};
        // unused addresses -> silently left out of coverage:
        ignore_bins unused_slave = {[4:7]};
    }
    ms_cross : cross master_id_cp, slave_id_cp {
        bins master0_slave1 = binsof(master_id_cp.master0) &&
                              binsof(slave_id_cp.slave1);
        bins any_master_slave3 = binsof(slave_id_cp.slave3);
        // must NEVER happen -> runtime ERROR if hit, excluded from total:
        illegal_bins bad_config = binsof(master_id_cp.master0) &&
                                  binsof(slave_id_cp.slave0);
        // valid but not a coverage goal -> excluded from total silently:
        ignore_bins not_critical = binsof(master_id_cp.master3) &&
                                   binsof(slave_id_cp.slave2);
    }
endgroup

// 16 products: 1 in master0_slave1, 4 in any_master_slave3,
// 1 illegal, 1 ignored -> 9 automatic + 2 user = 11 bins counted.

// ------------------------------------------------------------------
// Section 4 — rules and the practice
// ------------------------------------------------------------------
// RULES:
// - cross accepts coverpoint NAMES or plain variables of the SAME
//   covergroup; crossing an expression needs a named coverpoint first.
// - A plain variable in a cross gets an implicit coverpoint (auto bins).
// - Label every cross: readable reports + referenceable in code.
// - Unmarked invalid combinations become auto bins that can never be
//   hit — coverage can never reach 100% without illegal_bins /
//   ignore_bins.
// - Covergroups are NOT synthesizable; in RTL wrap them in
//   `ifndef SYNTHESIS or keep them in a bind file.
//
// PRACTICE: cp_dir (read/write) x cp_region (low/high) = 4 auto bins;
//   bins all_writes = binsof(cp_dir) intersect {1};
//   groups <write,low>+<write,high>, leaving 2 automatic read bins.
