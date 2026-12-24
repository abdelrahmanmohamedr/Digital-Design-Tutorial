// SystemVerilog Part 1 — 39: packages — one shared namespace for types,
//                                 parameters, functions and tasks
//
// Verilog's problem: every function/type needed in several modules had
// to be redeclared in each one. A package fixes that — it is a
// separate namespace (declared outside any module) that anything can
// import. UVM itself is delivered as a package for exactly this reason.

// ------------------------------------------------------------------
// Section 1 — a basic package + wildcard import
// ------------------------------------------------------------------
package my_pkg;
    // Typedefs: reusable types, declared once
    typedef enum bit [1:0] { RED, YELLOW, GREEN, RSVD } e_signal;

    typedef struct {
        bit [3:0] signal_id;
        bit       active;
        bit [1:0] timeout;
    } e_sig_param;

    // Functions/tasks: static unless declared automatic
    function void calc_parity ();
        $display ("Called from somewhere");
    endfunction
endpackage

// Wildcard import: makes declarations VISIBLE, but only the ones
// actually referenced get pulled in — unused ones stay unimported.
import my_pkg::*;

class myClass;
    e_signal m_signal;
endclass

module tb1;
    myClass cls;
    initial begin
        cls          = new();
        cls.m_signal = GREEN;
        $display ("m_signal = %s", cls.m_signal.name());
        calc_parity();
    end
endmodule

// Output:
//   m_signal = GREEN
//   Called from somewhere
//
// Without the import, BOTH lines fail to compile: 'e_signal' and
// 'GREEN' would be undeclared identifiers.

// ------------------------------------------------------------------
// Section 2 — specific imports: enum LABELS are separate items
// ------------------------------------------------------------------
//   import my_pkg::e_signal;   // makes the TYPE visible...
//                              // ...but NOT its labels!
//   import my_pkg::RED;        // each label needs its own import
//   import my_pkg::GREEN;      // (or use the ::* wildcard instead)
//
// This applies per-label, not per-enum.

// ------------------------------------------------------------------
// Section 3 — search order: LOCAL always wins over a wildcard import
// ------------------------------------------------------------------
package rd_wr_pkg;
    typedef enum bit { READ, WRITE } e_rd_wr;   // READ = 0
endpackage

import rd_wr_pkg::*;

module tb2;
    // LOCAL declaration — same name, different value order: READ = 1
    typedef enum bit { WRITE, READ } e_wr_rd;

    initial begin
        e_wr_rd  opc1 = READ;            // resolves to the LOCAL READ = 1
        e_rd_wr  opc2 = READ;            // type from the package, but the
                                         // literal STILL resolves locally!
        $display ("READ1 = %0d READ2 = %0d ", opc1, opc2);

        // Forcing the package's own value needs an explicit qualifier:
        opc2 = rd_wr_pkg::READ;
        $display ("READ2 = %0d ", opc2);
    end
endmodule

// Output:
//   READ1 = 1 READ2 = 1     <-- opc2's declared type does NOT change
//                               which READ the literal resolves to
//   READ2 = 0               <-- only :: reaches the package's READ

// ------------------------------------------------------------------
// Section 4 — nested package references: imports are NOT transitive
// ------------------------------------------------------------------
package X;
    byte   lb    = 8'h10;
    int    word  = 32'hcafe_face;
    string name  = "X";
    function void display();
        $display("pkg=%s lb=0x%0h word=0x%0h", name, lb, word);
    endfunction
endpackage

package Y;
    import X::*;                  // Y can see X's declarations...
    byte   lb   = 8'h10 + X::lb;  // 0x10 + 0x10 = 0x20
    string name = "Y";
    function void display();
        // 'word' is not declared here, but resolves through Y's own
        // import of X:
        $display("pkg=%s lb=0x%0h word=0x%0h", name, lb, word);
    endfunction
endpackage

package Z;
    import Y::*;                  // ...but Z's import of Y gives Z only
    byte   lb   = 8'h10 + Y::lb;  // what Y DECLARES — Y's import of X
    string name = "Z";            // stays private to Y's namespace!
    function void display();
        // $display("... word ...", word);  // ERROR — Z cannot reach
        //                                   // X's 'word' through Y
        $display("pkg=%s lb=0x%0h", name, lb);
    endfunction
endpackage

module tb3;
    import Z::*;
    initial begin
        X::display();   // direct reference — always allowed
        Y::display();   // Y::display sees word through Y's own import
        display();      // found in Z because of the wildcard import
    end
endmodule

// Output:
//   pkg=X lb=0x10 word=0xcafeface
//   pkg=Y lb=0x20 word=0xcafeface
//   pkg=Z lb=0x30          <-- no word: imports are NOT transitive

// ------------------------------------------------------------------
// Section 5 — what synthesizes: enum-driven ALU opcode package
// ------------------------------------------------------------------
package alu_pkg;
    typedef enum logic [2:0] {
        ADD = 3'b000, SUB = 3'b001, AND = 3'b010,
        OR  = 3'b011, XOR = 3'b100
    } alu_op_t;
endpackage

module alu (
    input  logic [2:0]  opcode,
    input  logic [31:0] a, b,
    output logic [31:0] result
);
    import alu_pkg::*;      // enum labels usable directly in the case

    always_comb begin
        case (opcode)
            ADD: result = a + b;
            SUB: result = a - b;
            AND: result = a & b;
            OR:  result = a | b;
            XOR: result = a ^ b;
            default: result = 32'b0;
        endcase
    end
endmodule

// Or with NO import at all — qualify every use:
//   alu_pkg::ADD : result = a + b;
//
// Synthesizable inside a package: parameters, localparams, constant
// variables, typedefs, AUTOMATIC tasks/functions without static
// variables, and imports of other packages.
// NOT synthesizable: plain VARIABLE declarations — in simulation a
// package variable is shared global state (one module writes, another
// reads) — inter-module communication bypassing ports. Simulation-only.
