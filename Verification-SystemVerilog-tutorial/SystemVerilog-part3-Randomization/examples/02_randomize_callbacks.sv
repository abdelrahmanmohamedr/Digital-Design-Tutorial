// 02 — randomize() + the pre_randomize()/post_randomize() callbacks.

// ------------------------------------------------------------------
// Section 1 — the ordering: pre -> solver -> post -> return value
// ------------------------------------------------------------------
class Beverage;
    rand bit [7:0] beer_id;
    constraint c_beer_id { beer_id >= 10; beer_id <= 50; };

    function void pre_randomize();
        $display("This will be called just before randomization");
    endfunction
    function void post_randomize();
        $display("This will be called just after randomization");
    endfunction
endclass

module tb_callbacks;
    Beverage b;
    initial begin
        b = new();
        $display("Initial beerId = %0d", b.beer_id);
        if (b.randomize())
            $display("Randomization successful !");
        $display("After randomization beerId = %0d", b.beer_id);
    end
endmodule

// Output — pre runs first, the solver assigns, post runs, and only
// THEN does randomize() return (so "successful!" prints last):
//   Initial beerId = 0
//   This will be called just before randomization
//   This will be called just after randomization
//   Randomization successful !
//   After randomization beerId = 25

// ------------------------------------------------------------------
// Section 2 — post_randomize() derives fields: the checksum practice
// ------------------------------------------------------------------
class Beverage2;
    rand bit [7:0] beer_id;
         bit [7:0] checksum;      // NOT rand — computed after the solve
    constraint c_beer_id { beer_id >= 10; beer_id <= 50; };

    function void post_randomize();
        checksum = ~beer_id;      // depends on the FINAL randomized value
        $display("beer_id = %0d checksum = 0x%0h", beer_id, checksum);
    endfunction
endclass

module tb_checksum;
    initial begin
        Beverage2 b = new();
        void'(b.randomize());
    end
endmodule

// RULES:
// - post_randomize() runs ONLY on success; on failure the variables
//   keep their old values and the callback is skipped entirely.
// - pre_randomize(): set up state a constraint depends on (adjust a
//   range for the current test phase).
// - post_randomize(): fix up fields that need the randomized values —
//   checksum, parity, logging.
// - randomize() itself is built-in and CANNOT be overridden.
