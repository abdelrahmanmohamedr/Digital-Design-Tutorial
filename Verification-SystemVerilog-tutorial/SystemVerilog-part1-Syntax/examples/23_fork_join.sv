// SystemVerilog Part 1 — 28: fork...join — wait for ALL threads
//
// The parent waits for the SLOWEST spawned thread. A begin/end block
// inside the fork counts as ONE thread. A task called from multiple
// concurrent threads MUST be automatic.

// ------------------------------------------------------------------
// Section 1 — basic fork...join: main resumes at the slowest thread
// ------------------------------------------------------------------
module tb;
    initial begin
        $display("[%0t] Main Thread: Fork join going to start", $time);
        fork
            // Thread 1 — finishes last (30ns)
            #30 $display("[%0t] Thread1 finished", $time);
            // Thread 2 — a begin/end block counts as ONE thread
            begin
                #5  $display("[%0t] Thread2 ...", $time);
                #10 $display("[%0t] Thread2 finished", $time);
            end
            // Thread 3
            #20 $display("[%0t] Thread3 finished", $time);
        join
        $display("[%0t] Main Thread: Fork join has finished", $time);
    end
endmodule

// Output:
//   [0]  Main Thread: Fork join going to start
//   [5]  Thread2 ...
//   [15] Thread2 finished
//   [20] Thread3 finished
//   [30] Thread1 finished
//   [30] Main Thread: Fork join has finished