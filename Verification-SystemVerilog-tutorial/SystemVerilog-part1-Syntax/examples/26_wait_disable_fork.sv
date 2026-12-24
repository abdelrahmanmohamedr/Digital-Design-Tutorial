// SystemVerilog Part 1 — 31: wait fork vs disable fork
//
// wait fork;    — block until EVERY DIRECT child of the current
//                 process finishes (from EVERY fork in this process,
//                 not just the latest one!).
// disable fork; — terminate every active DESCENDANT (children,
//                 grandchildren, ...) of the current process.
//
// After a join_any, the leftover threads need one of these:
// wait fork when you need their results, disable fork to abandon them.

// ------------------------------------------------------------------
// Section 1 — wait fork after join_any
// Three threads forked; Thread1 finishes first (40ns) so join_any
// resumes there. wait fork then blocks for the SLOWEST remaining
// child — Thread2 at 70ns.
// ------------------------------------------------------------------
module tb_top;
    initial begin
        fork
            // Thread1: finishes first at 40ns
            #40 $display("[%0t ns] Show #40 $display statement", $time);
            // Thread2: finishes at 70ns
            begin
                #20 $display("[%0t ns] Show #20 $display statement", $time);
                #50 $display("[%0t ns] Show #50 $display statement", $time);
            end
            // Thread3: finishes at 60ns
            #60 $display("[%0t ns] TIMEOUT", $time);
        join_any
        $display("[%0t ns] Fork join is done, wait fork to end", $time);

        wait fork;   // wait for ALL remaining forked processes
        $display("[%0t ns] Fork join is over", $time);
    end
endmodule

// Output:
//   [20 ns] Show #20 $display statement
//   [40 ns] Show #40 $display statement
//   [40 ns] Fork join is done, wait fork to end
//   [60 ns] TIMEOUT
//   [70 ns] Show #50 $display statement
//   [70 ns] Fork join is over

// ------------------------------------------------------------------
// Section 2 — wait fork covers EVERY child of this process, not just
// the most recent fork: even after a second join_any, wait fork also
// waits on Thread2/Thread3 left over from the FIRST fork block.
// ------------------------------------------------------------------
module tb_two_forks;
    initial begin
        fork
            #40 $display("[%0t ns] Show #40", $time);       // 40ns
            begin #20 $display("[%0t ns] Show #20", $time);
                  #50 $display("[%0t ns] Show #50", $time); end // 70ns
            #60 $display("[%0t ns] TIMEOUT", $time);        // 60ns
        join_any
        // Fork two MORE processes
        fork
            #10 $display("[%0t ns] Wait for 10", $time);    // 50ns
            #20 $display("[%0t ns] Wait for 20", $time);    // 60ns
        join_any
        wait fork;   // waits for leftovers of BOTH fork blocks
        $display("[%0t ns] Fork join is over", $time);
    end
endmodule

// Output:
//   [20 ns] Show #20
//   [40 ns] Show #40
//   [40 ns] Fork join is done, wait fork to end
//   [50 ns] Wait for 10
//   [60 ns] TIMEOUT
//   [60 ns] Wait for 20
//   [70 ns] Show #50
//   [70 ns] Fork join is over
//
// Scope difference: wait fork = direct children only; disable fork =
// the whole descendant tree. Choosing wrong is costly: disable fork
// when you needed results throws the work away; wait fork when you
// meant to abandon a stuck thread stalls the process indefinitely.

// ------------------------------------------------------------------
// Section 3 — disable fork completing the timeout pattern: after
// join_any fires, kill the losing thread (and anything it spawned)
// so it cannot linger for the rest of simulation.
// ------------------------------------------------------------------
module tb_disable_fork;
    initial begin
        fork
            begin : tx
                drive_stimulus();
            end
            begin : watchdog
                #1000;
                $display("TIMEOUT: stimulus did not finish");
            end
        join_any
        disable fork;    // kills tx OR watchdog, whichever lost
        // ... continue with checks
    end
endmodule

// disable fork is BLUNT: it kills ALL descendants of the current
// process, including grandchildren spawned by a child. To kill only
// one thread, capture its handle at spawn time and use .kill():
//   process p_h;
//   fork : A ... join_none
//   p_h = process::self();   // inside child A
//   // later: if (p_h != null) p_h.kill();
