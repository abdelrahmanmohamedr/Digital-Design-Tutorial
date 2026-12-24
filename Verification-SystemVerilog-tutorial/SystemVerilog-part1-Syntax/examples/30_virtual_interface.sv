// SystemVerilog Part 1 — 32: virtual interfaces — the class-to-RTL bridge
//
// A class can NEVER instantiate an interface (interfaces live in
// modules). A virtual interface is a HANDLE — like a class handle —
// that points at a real interface instance created elsewhere, letting
// class-based drivers/monitors reach actual DUT signals.

// ------------------------------------------------------------------
// Section 1 — Driver class reaching real signals through a vif handle
// ------------------------------------------------------------------
interface req_gnt_if (input logic clk);
    logic req;
    logic gnt;
    logic rstn;

    clocking cb @(posedge clk);
        default input #1step output #2ns;
        output req;
        input  gnt;
    endclocking

    modport TB (clocking cb, output rstn);
endinterface

class Driver;
    virtual req_gnt_if.TB vif;   // a HANDLE typed to the TB modport —
                                 // declaring it creates NO signals, and
                                 // the modport restricts the class to
                                 // exactly that view

    function new (virtual req_gnt_if.TB vif);
        this.vif = vif;          // an actual interface instance converts
    endfunction                  // to a virtual handle automatically —
                                 // no cast needed

    task drive_req (bit value);
        vif.cb.req <= value;     // same clocking-block skew as a module
    endtask                      // would get through vif.cb
endclass

module des (input logic clk, req, rstn, output logic gnt);
    always @(posedge clk or negedge rstn)
        if (!rstn) gnt <= 0;
        else       gnt <= req;
endmodule

module tb;
    logic clk = 0;
    always #10 clk = ~clk;

    req_gnt_if vif (.clk(clk));   // the REAL interface instance (a module!)
    des dut (.clk(clk), .req(vif.req), .rstn(vif.rstn), .gnt(vif.gnt));

    Driver drv;

    initial begin
        vif.rstn <= 0;
        repeat (3) @(posedge clk);
        vif.rstn <= 1;

        drv = new (vif);          // pass the physical instance in — this
                                  // is where the conversion happens
        repeat (2) @(posedge clk);
        drv.drive_req(1);         // class code drives real DUT signals

        repeat (5) @(posedge clk);
        $display("[%0t] gnt = %0b", $time, vif.gnt);
        $finish;
    end
endmodule

// Output:
//   [200] gnt = 1

// ------------------------------------------------------------------
// Section 2 — Monitor class: sampling through a virtual handle
// ------------------------------------------------------------------
class Monitor;
    virtual req_gnt_if.TB vif;

    function new (virtual req_gnt_if.TB vif);
        this.vif = vif;
    endfunction

    task sample_gnt (output bit gnt_val);
        @(vif.cb);                  // consumes time -> must be a task,
        gnt_val = vif.cb.gnt;       // and the value comes back through
    endtask                         // an output argument, not a return
endclass

// ------------------------------------------------------------------
// Section 3 — the #1 pitfall: an unassigned (null) virtual interface
// ------------------------------------------------------------------
// A virtual handle defaults to null, exactly like an unassigned class
// handle. Using it compiles FINE and fails at RUN TIME:
//
//   class Driver;
//       virtual req_gnt_if.TB vif;    // starts out null
//       task drive_req (bit value);
//           vif.cb.req <= value;      // runtime error: null dereference
//       endtask
//   endclass
//
//   initial begin
//       drv = new();                  // nobody assigned vif — ever
//       drv.drive_req(1);             // fails the first time this runs,
//   end                               // possibly deep into the test
//
// In UVM-style environments the vif is usually set once from the top
// level and retrieved via the configuration database — if the
// set/get pairing is mistyped anywhere, the handle stays null and the
// failure shows up only at run time. Check for null early:
//
//   if (vif == null) $fatal(1, "vif not set!");
