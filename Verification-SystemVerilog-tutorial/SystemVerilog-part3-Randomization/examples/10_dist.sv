// 10 — dist: weighted distributions. := per-value weight, :/ split
//      across a range. The two operators differ enormously.
// ------------------------------------------------------------------
// Section 1 — := : every listed value gets the weight individually
//   total = 20 + (5x50) + 40 + 10 = 320
// ------------------------------------------------------------------
class myClass;
    rand bit [2:0] typ;
    constraint dist1 { typ dist { 0:=20, [1:5]:=50, 6:=40, 7:=10 }; }
endclass

module tb_dist_coloneq;
    initial begin
        for (int i = 0; i < 10; i++) begin
            myClass cls = new();
            cls.randomize();
            $display("itr=%0d typ=%0d", i, cls.typ);
        end
    end
endmodule

// Output — 1..5 dominate (each 50/320 ≈ 15.6%):
//   typ=5,1,6,3,2,3,0,5,1,4  (8 of 10 draws in [1:5])

// ------------------------------------------------------------------
// Section 2 — :/ : the range shares ONE weight, 50/5 = 10 each
//   total = 20 + 50 + 40 + 10 = 120
// ------------------------------------------------------------------
class myClass2;
    rand bit [2:0] typ;
    constraint dist2 { typ dist { 0:/20, [1:5]:/50, 6:/40, 7:/10 }; }
endclass

module tb_dist_colonslash;
    initial begin
        for (int i = 0; i < 10; i++) begin
            myClass2 cls = new();
            cls.randomize();
            $display("itr=%0d typ=%0d", i, cls.typ);
        end
    end
endmodule

// Output — 6 (40/120 = 33%) now appears most: typ=5,6,4,6,6,4,2,3,4,6

// ------------------------------------------------------------------
// Section 3 — the 40x difference (from SystemVerilog Constraints)
// ------------------------------------------------------------------
// constraint priority_dist {
//     priority dist { [0:7] :/ 10, 8 := 50 };
// }
// :/ -> each of 0..7 gets 10/8 = 1.25; value 8 gets 50.
//      Out of 60 total: 8 ≈ 83%, any one of 0..7 ≈ 2%  -> ~40x!
// := -> each of 0..7 gets the full 10. Ratio 50:10 = 5x only.
// Swapping ONE operator changes the distribution dramatically.

// ------------------------------------------------------------------
// Section 4 — the practice: dist + implication combined
// ------------------------------------------------------------------
class Frame;
    rand bit [2:0] kind;    // 0=DATA, 1=CTRL, 2=IDLE
    rand bit [7:0] len;
    constraint c_kind_dist { kind dist { 0 := 60, 1 := 30, 2 := 10 }; }
    constraint c_idle_len  { (kind == 2) -> (len == 0); }
endclass

module tb_frame;
    initial begin
        Frame f = new();
        repeat (4) begin
            void'(f.randomize());
            $display("kind=%0d len=%0d", f.kind, f.len);
        end
    end
endmodule

// Output (kind weights translate directly to 60/30/10 percentages;
// len forced to 0 whenever kind lands on IDLE=2):
//   kind=0 len=124     kind=0 len=87
//   kind=1 len=200     kind=2 len=0

// RULES:
// - dist weights are relative (not percentages): 1,5,3 = 10,50,30.
// - dist only takes effect when randomize() runs on the class.
// - Weighted branching OUTSIDE a class? randcase is the simpler tool.
