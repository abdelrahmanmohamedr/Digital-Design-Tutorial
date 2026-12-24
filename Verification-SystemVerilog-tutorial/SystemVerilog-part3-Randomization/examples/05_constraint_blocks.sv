// 06 — Constraint blocks: named class members, ANDed and solved
//      simultaneously, conflicting = runtime failure.
// ------------------------------------------------------------------
// Section 1 — one block, two expressions (implicitly ANDed)
// ------------------------------------------------------------------
class Packet;
    rand bit [3:0] mode;
    constraint c_mode {
        mode > 2;         // strict — 2 itself excluded
        mode <= 6;
    }
endclass

module tb_simple;
    Packet pkt = new();
    initial begin
        for (int i = 0; i < 5; i++) begin
            assert(pkt.randomize()) else $fatal(1, "Randomization failed");
            $display("mode = %0d", pkt.mode);
        end
    end
endmodule

// Output — only 3..6 legal (out of the natural 0..15):
//   mode = 6   mode = 6   mode = 5   mode = 4   mode = 5

// ------------------------------------------------------------------
// Section 2 — multiple focused blocks, all solved at once
// ------------------------------------------------------------------
class BusTransaction;
    rand bit [31:0] addr;
    rand bit [7:0]  data;
    rand bit [2:0]  burst_len;
    rand bit        read_write;

    constraint c_addr_align { addr[1:0] == 2'b00; }              // 4-byte aligned
    constraint c_addr_range { addr >= 32'hF000_0000;             // MMIO window
                              addr <= 32'hFACE_FACE; }
    constraint c_burst { burst_len >= 1; burst_len <= 4; }       // 1-4 beats
    constraint c_read_data { (read_write == 0) -> (data == 8'h0); }
endclass

// Why separate blocks? Readability + selective constraint_mode(0) +
// per-block override in subclasses.

// ------------------------------------------------------------------
// Section 3 — additive vs conflicting blocks
// ------------------------------------------------------------------
class Tx;
    rand bit [31:0] addr;
    // ADDITIVE — the solver works in the intersection:
    // constraint c_range  { addr >= 32'hF000_0000; addr <= 32'hFACE_FACE; }
    // constraint c_tighter{ addr <= 32'hF400_0000; }   // [F000_0000, F400_0000]

    // CONFLICTING — randomize() FAILS at runtime (not compile time):
    // constraint c_high { addr >= 32'hFACE_FFFF; }
    // constraint c_low  { addr <= 32'hF000_0000; }  // ranges never overlap
endclass

// ------------------------------------------------------------------
// Section 4 — the practice: override replaces, never narrows
// ------------------------------------------------------------------
class BaseCmd;
    rand bit [3:0] opcode;
    constraint c_op { opcode inside {[0:15]}; }
endclass

class RestrictedCmd extends BaseCmd;
    constraint c_op { opcode inside {[0:3]}; }  // REPLACES the parent's c_op
endclass

module tb_override;
    initial begin
        RestrictedCmd cmd = new();
        for (int i = 0; i < 3; i++) begin
            void'(cmd.randomize());
            $display("opcode = %0d", cmd.opcode);
        end
    end
endmodule

// Output: only 0..3 ever — 4..15 are gone entirely, because the
// child's c_op replaces the parent's rather than ANDing with it.

// RULES:
// - Constraint blocks are first-class class members: inherited,
//   overridable, individually enable/disable-able.
// - All active blocks are ONE simultaneous AND — source order is
//   irrelevant. (Ordering that matters needs solve...before.)
// - Duplicate constraint names in one class = compile error.
// - An empty constraint block is legal and does nothing.
// - Conflicts fail randomize() at runtime — check the return value.
