// SystemVerilog Part 1 — 30: fork...join_none — launch background work
//
// The parent continues IMMEDIATELY — the standard way to launch
// monitors/scoreboards that run for the whole test. Two traps:
// static tasks shared across threads, and forking inside a loop.

// ------------------------------------------------------------------
// Section 1 — join_none with an AUTOMATIC task (the correct version)
// ------------------------------------------------------------------
module tb;
    initial begin
        $display("[%0t] Main Thread: Fork join going to start", $time);
        fork
            print(20, "Thread1_0");
            print(30, "Thread1_1");
            print(10, "Thread2");
        join_none
        $display("[%0t] Main Thread: Fork join has finished", $time);
    end

    // Note that we need automatic task
    task automatic print(int _time, string t_name);
        #(_time) $display("[%0t] %s", $time, t_name);
    endtask
endmodule

// Output:
//   [0]  Main Thread: Fork join going to start
//   [0]  Main Thread: Fork join has finished    <- no waiting at all
//   [10] Thread2
//   [20] Thread1_0
//   [30] Thread1_1
