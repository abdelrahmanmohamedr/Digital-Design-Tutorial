// 07 — External constraint blocks: prototype in the class, body
//      outside via :: (like extern functions).

// ------------------------------------------------------------------
// Section 1 — implicit vs explicit external prototypes
// ------------------------------------------------------------------
class ABC;
    rand bit [3:0] mode;

    constraint c_implicit;          // no keyword: missing body = WARNING
    extern constraint c_explicit;   // extern:  missing body = COMPILE ERROR
endclass

// Bodies defined outside the class, tied back with ::
constraint ABC::c_implicit  { mode > 2; }
constraint ABC::c_explicit  { mode <= 6; }

module tb_external;
    ABC abc;
    initial begin
        abc = new();
        for (int i = 0; i < 5; i++) begin
            abc.randomize();
            $display("mode = 0x%0h", abc.mode);
        end
    end
endmodule

// Output — both rules apply simultaneously regardless of where the
// bodies were written (2,6] -> only 3,4,5,6:
//   mode = 0x3   mode = 0x5   mode = 0x6   mode = 0x4   mode = 0x6

// ------------------------------------------------------------------
// Section 2 — a default constraint next to its variable (SNUG 2014
//            good-practice pattern, Ridgeway Listing 1)
// ------------------------------------------------------------------
// class packet;
//     rand int unsigned length;
//     constraint valid { length inside {[1:1024]}; }
// endclass
//
// class err_packet extends packet;    // override by NAME (replaces):
//     constraint valid { length == 0 || length > 1024; }
// endclass
//
// class any_packet extends packet;    // empty same-name block = the
//     constraint valid { }            // declarative way to DISABLE it
// endclass

// RULES:
// - Illegal: multiple bodies for one prototype, or a second block with
//   a prototype's name.
// - extern constraint = a promise the definition will exist somewhere —
//   omit it and compilation fails.
// - Use case (UVM-heavy TBs): keep the class declaration compact and
//   let environments fill in the constraint logic; modify constraint
//   logic without editing a shared library class.
// - A prototype with no body and no extern compiles but does nothing —
//   most simulators warn.
