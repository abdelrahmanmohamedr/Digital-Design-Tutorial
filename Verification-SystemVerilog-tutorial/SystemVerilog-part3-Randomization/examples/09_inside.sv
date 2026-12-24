// 09 — inside: membership in a value list or inclusive range, in
//      constraints AND ordinary conditionals; inverted with !(...).
// ------------------------------------------------------------------
// Section 1 — inside in if / ternary (it is a general operator)
// ------------------------------------------------------------------
module tb_inside_cond;
    bit [3:0] m_data;
    bit       flag;
    initial begin
        for (int i = 0; i < 4; i++) begin
            m_data = $random;
            flag = m_data inside {[4:9]} ? 1 : 0;    // inclusive ends!
            if (m_data inside {[4:9]})
                $display("m_data=%0d INSIDE [4:9], flag=%0d", m_data, flag);
            else
                $display("m_data=%0d outside [4:9], flag=%0d", m_data, flag);
        end
    end
endmodule

// Output — boundary values 4 and 9 count as inside:
//   m_data=4 INSIDE [4:9], flag=1
//   m_data=1 outside [4:9], flag=0
//   m_data=9 INSIDE [4:9], flag=1
//   m_data=3 outside [4:9], flag=0

// ------------------------------------------------------------------
// Section 2 — inside as a constraint, and its inverted form
// ------------------------------------------------------------------
class ABC;
    rand bit [3:0] m_var;
    // constraint c_var { m_var inside {[3:7]}; }          // only 3..7
    constraint c_var { !(m_var inside {[3:7]}); }          // everything ELSE
endclass

module tb_inside_constraint;
    initial begin
        ABC abc = new();
        repeat (5) begin
            abc.randomize();
            $display("abc.m_var = %0d", abc.m_var);
        end
    end
endmodule

// Inverted output — 1, 12, 0, 14, 10 (never 3..7).
// With the normal version: 7, 6, 6, 3, 4.

// ------------------------------------------------------------------
// Section 3 — practical: target only the data half of a memory
// ------------------------------------------------------------------
class Data;
    rand bit [15:0] m_addr;
    constraint c_addr { m_addr inside {[16'h5000:16'h5fff]}; }
endclass

module tb_data_region;
    initial begin
        Data data = new();
        repeat (3) begin
            data.randomize();
            $display("addr = 0x%0h", data.m_addr);
        end
    end
endmodule

// Output: addr = 0x58ef / 0x563f / 0x5cee — always the data half,
// never straying into the instruction half (0x4000-0x4FFF).

// ------------------------------------------------------------------
// Section 4 — the practice: keep addr out of a reserved region
// ------------------------------------------------------------------
// class DeviceAddr;
//     rand bit [15:0] addr;
//     constraint c_addr { !(addr inside {[16'h8000:16'h80FF]}); }
// endclass

// RULES:
// - {4, 7, 9} = exact value list; {[4:9]} = inclusive contiguous range.
//   Similar syntax, very different meaning.
// - The negation wraps the WHOLE expression: !(x inside {...}) —
//   there is no !inside keyword form.
// - inside also works in if/ternary/any boolean context, not just
//   constraint blocks.
