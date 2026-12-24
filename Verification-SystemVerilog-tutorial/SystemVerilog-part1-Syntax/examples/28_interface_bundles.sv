// SystemVerilog Part 1 — 29: named vs generic interface bundles
//
// A module can accept an interface two ways: by naming the EXACT
// interface type it expects, or with the `interface` keyword as a
// generic placeholder that accepts ANY interface. The generic form is
// for reusable modules (checkers, monitors) that must work against
// multiple interface versions.

interface myInterface;
    logic ack;
    logic gnt;
endinterface

// ------------------------------------------------------------------
// Section 1 — named bundle: the port list pins the interface type
// ------------------------------------------------------------------
module myDesign_named (
    myInterface if0,        // exactly this interface type — the name
    input logic clk         // declared here (if0) is the ONLY name
);                          // usable to reach its signals inside
    always @(posedge clk)
        if (if0.ack)
            if0.gnt <= 1;
endmodule

// ------------------------------------------------------------------
// Section 2 — generic bundle: `interface` as a placeholder handle
// ------------------------------------------------------------------
module myDesign_generic (
    interface  a,           // accepts ANY interface — ANSI-style port
    input logic clk         // declaration is REQUIRED (non-ANSI is
);                          // illegal for a generic interface port)
    always @(posedge clk)
        if (a.ack)
            a.gnt <= 1;
endmodule

module tb;
    logic clk = 0;
    always #5 clk = ~clk;

    myInterface _if;

    initial begin
        _if.ack = 0;
        _if.gnt = 0;
        #3 _if.ack = 1;
        #20 $finish;
    end

    // Named bundle: just hand over the whole interface object
    myDesign_named    md0 (_if, clk);

    // Generic bundle: .* connects clk (name matches) but the generic
    // interface port ALWAYS needs an explicit named connection —
    // .* can never connect one, even if the names did match:
    myDesign_generic  md1 (.*, .a(_if));
endmodule

// ------------------------------------------------------------------
// Section 3 — the classic mistake: using a name that was not declared
// ------------------------------------------------------------------
// The port is declared as `a`, but the body references `if0.ack`:
//
//   module myDesign ( interface a, input logic clk);
//       always @(posedge clk)
//           if (if0.ack)      // ERROR — no port named if0 here;
//               if0.gnt <= 1; // copy-pasted from the named version!
//   endmodule
//
// Rule: whatever name is declared for the interface port in the port
// list is the name you must use EVERYWHERE inside the module body.

// The correct reusable checker (practice exercise solution):
module checker (
    interface  chk_if,      // generic: works against any interface
    input logic clk         // with ack/gnt signals
);
    always @(posedge clk)
        if (chk_if.ack)
            chk_if.gnt <= 1;
endmodule
