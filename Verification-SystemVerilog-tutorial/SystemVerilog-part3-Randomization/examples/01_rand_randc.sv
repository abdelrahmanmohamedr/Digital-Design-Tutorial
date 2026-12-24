// 01 — rand vs randc: uniform with repeats vs cyclic no-repeats.
// ------------------------------------------------------------------
// Section 1 — rand: uniformly distributed, repeats allowed
// ------------------------------------------------------------------
class Packet;
    rand bit [2:0] data;
endclass

module tb_rand;
    initial begin
        Packet pkt = new();
        for (int i = 0; i < 10; i++) begin
            pkt.randomize();
            $display("itr=%0d data=0x%0h", i, pkt.data);
        end
    end
endmodule

// Output — note 0x2 and 0x1 repeat: each call is an independent 1-in-8 pick
//   itr=0 data=0x7    itr=5 data=0x4
//   itr=1 data=0x2    itr=6 data=0x0
//   itr=2 data=0x2    itr=7 data=0x1
//   itr=3 data=0x1    itr=8 data=0x5
//   itr=4 data=0x2    itr=9 data=0x0

// ------------------------------------------------------------------
// Section 2 — randc: cycles through EVERY value before repeating
// ------------------------------------------------------------------
class PacketC;
    randc bit [2:0] data;
endclass

module tb_randc;
    initial begin
        PacketC pkt = new();
        for (int i = 0; i < 10; i++) begin
            pkt.randomize();
            $display("itr=%0d data=0x%0h", i, pkt.data);
        end
    end
endmodule

// Output — all 8 values appear once (itr 0-7), then a NEW shuffled
// cycle starts at itr=8 (a repeat across the boundary is legal):
//   itr=0 data=0x6    itr=5 data=0x1
//   itr=1 data=0x3    itr=6 data=0x5
//   itr=2 data=0x4    itr=7 data=0x2
//   itr=3 data=0x7    itr=8 data=0x5  <- new cycle begins
//   itr=4 data=0x0    itr=9 data=0x0

// ------------------------------------------------------------------
// Section 3 — the practice: randc over a 2-bit range
// ------------------------------------------------------------------
class Packet2;
    randc bit [1:0] data;
endclass

module tb_randc_small;
    initial begin
        Packet2 pkt = new();
        for (int i = 0; i < 4; i++) begin
            pkt.randomize();
            $display("itr=%0d data=0x%0h", i, pkt.data);
        end
    end
endmodule

// Output (order varies by seed; the GUARANTEE does not):
//   each of 0x0, 0x1, 0x2, 0x3 appears exactly once in 4 iterations

// RULES:
// - randc properties are solved BEFORE other rand properties of the
//   same object — the cyclic behavior holds regardless of constraints.
// - randc is for SMALL ranges: short IDs, mode selects, opcode fields.
//   A wide randc variable forces the solver to remember an entire
//   permutation — impractical for wide buses/counters.
// - No repeats within a cycle; a repeat right ACROSS the cycle
//   boundary is legal.
// - Classic randc use: round-robin arbiter testing — every requester
//   guaranteed a turn instead of left out by chance.
