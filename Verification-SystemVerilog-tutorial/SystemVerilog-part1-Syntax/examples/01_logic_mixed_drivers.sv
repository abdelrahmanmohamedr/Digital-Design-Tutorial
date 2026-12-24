// SystemVerilog Part 1 — Data Types — 01: logic — object kinds & drivers
// ------------------------------------------------------------------
// Section 1 — Driven from a procedural block AND a continuous assign
// (two DIFFERENT variables — one driver each; mixing both on ONE
// variable is illegal)
// ------------------------------------------------------------------
module tb;
    logic [3:0] my_data;   // 4-bit logic variable
    logic en;              // 1-bit logic variable

    initial begin
        $display("my_data=0x%0h en=%0b", my_data, en); // default value is X
        my_data = 4'hB;   // logic can be driven in initial/always blocks
        $display("my_data=0x%0h en=%0b", my_data, en);
        #1;
        $display("my_data=0x%0h en=%0b", my_data, en);
    end

    assign en = my_data[0];  // logic can also be driven via assign
endmodule