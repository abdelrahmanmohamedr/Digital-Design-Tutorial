// SystemVerilog Part 1 — 29: fork...join_any — wait for the FIRST finisher
//
// The parent resumes as soon as ANY ONE thread finishes; the rest
// keep running in the background — nothing stops them automatically.
// THE use case: the timeout watchdog.

// ------------------------------------------------------------------
// Section 1 — basic race: parent resumes at the fastest thread
// ------------------------------------------------------------------
module tb;
    initial begin
        $display("[%0t] Main Thread: Fork join going to start", $time);
        fork
            print(20, "Thread1_0");
            print(30, "Thread1_1");
            print(10, "Thread2");       // fastest — parent resumes here
        join_any
        $display("[%0t] Main Thread: Fork join has finished", $time);
    end

    // Note that this task needs to be automatic
    task automatic print(int _time, string t_name);
        #(_time) $display("[%0t] %s", $time, t_name);
    endtask
endmodule

// Output:
//   [0]  Main Thread: Fork join going to start
//   [10] Thread2
//   [10] Main Thread: Fork join has finished   <- resumed at first finisher
//   [20] Thread1_0                             <- still running in background
//   [30] Thread1_1

// ------------------------------------------------------------------
// Section 2 — THE timeout pattern: race wait(event) vs #delay.
// Whichever finishes first wins, so the simulation can never hang
// waiting for an event that never comes.
// ------------------------------------------------------------------
module tb_timeout;
    bit done;

    initial begin
        fork
            begin
                wait (done);
                $display("[%0t] Event occurred", $time);
            end
            begin
                #100;
                $display("[%0t] Timed out", $time);
            end
        join_any
        // The losing thread is STILL RUNNING here — disable fork
        // would kill it (see 31_wait_disable_fork.sv).
    end

    initial begin
        #50 done = 1;    // event arrives before the 100ns timeout
    end
endmodule

// Output:
//   [50] Event occurred
// (with done never set: [100] Timed out instead)
//
// Remember:
// - join_any waits for exactly ONE thread — if you need all, use plain join.
// - "Done" for a nested join_any means its parent may stop WAITING on it;
//   it does NOT terminate whatever is still running inside that block.
// - The leftover threads need wait fork (collect results) or
//   disable fork (abandon them).
