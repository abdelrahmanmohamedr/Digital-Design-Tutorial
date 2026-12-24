// SystemVerilog Part 1 — 27: The six loops
//
// forever / repeat / while / for / do-while / foreach.
// forever and condition-waiting while loops NEED timing control in
// the body, or simulation time never advances and the run hangs.

// ------------------------------------------------------------------
// Section 1 — forever: free-running background work. The $finish in
// a separate initial block is what stops the run (forever never exits
// on its own). Remove the #5 and the loop spins at time 0 forever -simulation stuck-.
// ------------------------------------------------------------------
module tb_forever;
    initial begin
        forever begin
            #5 $display("Hello World !");
        end
    end
    initial
        #50 $finish;   // terminate after 50ns
endmodule

// Output: "Hello World !" at 5, 10, ... 45 ns (9 times), then
//   Simulation complete via $finish(1) at time 50 NS + 0

// ------------------------------------------------------------------
// Section 2 — repeat: fixed count. repeat(3) @(posedge clk) is the
// shortest way to wait three clock edges.
// ------------------------------------------------------------------
module tb_repeat;
    initial begin
        repeat(5) begin
            $display("Hello World !");
        end
    end
endmodule

// ------------------------------------------------------------------
// Section 3 — while: checks BEFORE each pass (0+ runs) -not synthesizable-.
// ------------------------------------------------------------------
module tb_while;
    bit clk;
    always #10 clk = ~clk;

    initial begin
        bit [3:0] counter;
        while (counter < 10) begin
            @(posedge clk);
            counter++;
            $display("Counter = %0d", counter);
        end
        $finish;
    end
endmodule

// ------------------------------------------------------------------
// Section 4 — for: init; condition; step on one line. With constant
// bounds and no timing control, synthesis UNROLLS it into hardware.
// ------------------------------------------------------------------
module tb_for;
    bit clk;
    always #10 clk = ~clk;

    initial begin
        bit [3:0] counter;
        for (counter = 2; counter < 14; counter = counter + 2) begin
            @(posedge clk);
            $display("Counter = %0d", counter);
        end
        $finish;
    end
endmodule

// ------------------------------------------------------------------
// Section 5 — do-while: body runs AT LEAST ONCE, check afterwards.
// ------------------------------------------------------------------
module tb_do_while;
    bit clk;
    always #10 clk = ~clk;

    initial begin
        bit [3:0] counter;
        do begin
            @(posedge clk);
            counter++;
            $display("Counter = %0d", counter);
        end while (counter < 5);
        $finish;
    end
endmodule

// ------------------------------------------------------------------
// Section 6 — foreach: walks every array element automatically —
// no index declaration, no bound hardcoding. Works on fixed arrays,
// dynamic arrays, queues and associative arrays.
// ------------------------------------------------------------------
module tb_foreach;
    bit [7:0] array [8];

    initial begin
        foreach (array[index])
            array[index] = index;
        foreach (array[index])
            $display("array[%0d] = %0h", index, array[index]);
    end
endmodule

// Design vs verification:
//   for (constant bounds)  -> synthesizable (unrolled)
//   foreach (fixed array)  -> synthesizable in most tools (unrolled)
//   repeat                 -> some tools, constant count only
//   while / do-while       -> testbench only (data-dependent = no unroll)
//   forever                -> testbench only
//
// break exits the innermost loop; continue skips to the next pass —
// how a monitor leaves a forever loop on timeout.

// ------------------------------------------------------------------
// Section 7 — break and continue inside a monitoring loop.
// break exits the innermost loop; continue jumps to the next pass.
// ------------------------------------------------------------------
module tb_break_continue;
    initial begin
        forever begin
            @(posedge clk);
            if (!valid) continue;      // skip idle cycles entirely
            if (frame_err) begin
                err_count++;
                if (err_count == MAX_ERRS) break;   // stop monitoring
            end
            check_data();
        end
        $display("monitor stopped after %0d frame errors", err_count);
    end
endmodule

// Classic while + timeout pattern:
while (!done) begin
       if (timeout_cntr++ > TIMEOUT_LIMIT) break;   // give up
      @(posedge clk);
   end
