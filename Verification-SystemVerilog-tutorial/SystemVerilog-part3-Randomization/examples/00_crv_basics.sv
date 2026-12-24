// 00 — CRV basics: rand without a constraint, std::randomize() on plain
//      variables, and ALWAYS checking the return value.
// ------------------------------------------------------------------
// Section 1 — rand with no constraint: the full range is legal
// ------------------------------------------------------------------
class myPacket;
    rand bit [3:0] mode;    // 0..15, equally likely, every call
endclass

module tb_plain_rand;
    myPacket pkt;
    initial begin
        pkt = new();
        pkt.randomize();
        $display("mode = %0d", pkt.mode);
    end
endmodule

// Output: mode = <any value 0..15>

// ------------------------------------------------------------------
// Section 3 — check the return value: a deliberate failure caught
// ------------------------------------------------------------------
class myPacket2;
    rand bit [1:0] mode;
    constraint c_mode { mode < 3; }    // only 0, 1, 2
endclass

module tb_return_value;
    myPacket2 pkt;
    initial begin
        pkt = new();

        if (pkt.randomize())
            $display("Randomization OK   -> mode = %0d", pkt.mode);
        else
            $display("Randomization FAIL -> mode unchanged, still = %0d", pkt.mode);

        // mode == 5 can never satisfy c_mode -> guaranteed failure,
        // caught here instead of silently running with stale data
        if (pkt.randomize() with { mode == 5; })
            $display("Randomization OK   -> mode = %0d", pkt.mode);
        else
            $display("Randomization FAIL -> mode unchanged, still = %0d", pkt.mode);
    end
endmodule

// Output (second call fails, mode keeps its previous value):
//   Randomization OK   -> mode = 1
//   Randomization FAIL -> mode unchanged, still = 1

// RULES:
// - randomize() returns 1 on success, 0 on failure — on failure the
//   variables simply KEEP their previous values (no error by itself).
// - Inline constraints AND-combine with every class constraint — they
//   can never override them.
// - Inside a class method, a bare randomize() resolves to the object's
//   own method — use std::randomize() for local/non-rand variables.
// - rand/randc/constraint are verification-only — never synthesizable.
