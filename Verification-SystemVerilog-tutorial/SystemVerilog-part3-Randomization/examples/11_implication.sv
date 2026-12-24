// 11 — Implication (->) and if/else inside constraints: conditional
//      rules. False antecedent = variable left COMPLETELY unconstrained
//      by that rule (no default!).
// ------------------------------------------------------------------
// Section 1 — the implication operator
// ------------------------------------------------------------------
class ABC;
    rand bit [2:0] mode;
    rand bit [3:0] len;
    constraint c_mode { mode == 2 -> len > 10; }
endclass

module tb_impl;
    initial begin
        ABC abc = new;
        for (int i = 0; i < 10; i++) begin
            abc.randomize();
            $display("mode=%0d len=%0d", abc.mode, abc.len);
        end
    end
endmodule

// Output — len > 10 ONLY on the rows where mode == 2 (12); elsewhere
// len is free, including values under 10:
//   mode=1 len=11   mode=6 len=3    mode=3 len=9    mode=7 len=11
//   mode=3 len=15   mode=2 len=12   mode=3 len=6    mode=2 len=12
//   mode=4 len=9    mode=7 len=13

// ------------------------------------------------------------------
// Section 2 — implication over a range: mode inside [5:B] -> mod_en
// ------------------------------------------------------------------
class ABC2;
    rand bit [3:0] mode;
    rand bit       mod_en;
    constraint c_mode { mode inside {[4'h5:4'hB]} -> mod_en == 1; }
endclass

// Output (ncsim): mode=0x9 mod_en=1, mode=0x5 mod_en=1 — the two rows
// in range obey; everywhere else mod_en shows both 0 and 1 freely.

// ------------------------------------------------------------------
// Section 3 — if/else: adds an explicit OTHERWISE branch
// ------------------------------------------------------------------
class ABC3;
    rand bit [3:0] mode;
    rand bit       mod_en;
    constraint c_mode {
        if (mode inside {[4'h5:4'hB]})
            mod_en == 1;
        else {
            if (mode == 4'h1)
                mod_en == 1;
            else
                mod_en == 0;
        }
    }
endclass

// Output: [5:B] -> mod_en=1; mode==1 -> mod_en=1; anything else
// (e.g. mode=0x2) -> mod_en=0. Every row matches the 3-way branch.
// -> alone could never express the "otherwise mod_en == 0" part.

// ------------------------------------------------------------------
// Section 4 — the practice: write/read transaction rules
// ------------------------------------------------------------------
class Trans;
    rand bit       is_write;
    rand bit [7:0] data;
    constraint c_data {
        if (is_write)
            data != 0;
        else
            data == 0;
    }
endclass

module tb_trans;
    initial begin
        Trans t = new();
        repeat (4) begin
            void'(t.randomize());
            $display("is_write=%0b data=%0d", t.is_write, t.data);
        end
    end
endmodule

// Output — is_write=0 forces data=0; is_write=1 allows 1..255:
//   is_write=1 data=183     is_write=0 data=0
//   is_write=1 data=42      is_write=0 data=0

// RULES:
// - = has NO meaning inside a constraint — == is the fixing operator.
// - Multiple statements in one branch need curly braces { } (single
//   statement does not).
// - Nested if/else is allowed.
// - Use case: protocol legality ("if WRITE, data must be provided") —
//   one implication instead of separate subclasses per command type.
