// SystemVerilog Part 1 — Data Types — 09: enum basics + strong typing

// ------------------------------------------------------------------
// Section 1 — typedef enum: the standard pattern.
// First name = 0 by default; unassigned names auto-increment.
// ------------------------------------------------------------------
module tb_enum_basics;
    // "e_true_false" is a new data-type with two valid values
    typedef enum {TRUE, FALSE} e_true_false;

    initial begin
        // Declare a variable of type e_true_false (TRUE or FALSE only)
        e_true_false answer;

        answer = TRUE;
        // .name returns the string representation of the value
        $display("answer = %s", answer.name);
    end
endmodule

// Output:
//   answer = TRUE

// Why enums? Readability that survives hundreds of lines:
//   bit [1:0] light;
//   light = 2'b00;              // what does 00 mean here? RED?
//   if (light == 2'b00)         // hard to correlate far from the assignment
// vs:
//   typedef enum {RED, YELLOW, GREEN} e_light;
//   e_light light;
//   light = RED;
//   if (light == RED)           // obvious everywhere, shows by name in
//                               // waveforms and logs

// ------------------------------------------------------------------
// Section 2 — strong typing: an enum variable cannot be assigned a
// plain integer — cast explicitly, or the tool decides for you
// ------------------------------------------------------------------
module tb_enum_typing;
    typedef enum {RED, YELLOW, GREEN} e_light;
    e_light light;

    initial begin
        // light = 0;              // ILLEGAL — violates strict typing.
                                 // Some simulators hard-error (Riviera-PRO),
                                 // ncsim warns and continues — the same
                                 // code must behave identically on every
                                 // tool, so never rely on either behavior.

        light = e_light'(1);     // OK — explicit cast: 1 -> YELLOW
        $display("light = %s (%0d)", light.name(), light);

        // Comparisons auto-cast the enum to its integer value:
        if (light == RED | light == 2)
            $display("comparison with plain ints is legal");
        else
            $display("YELLOW (1) is neither RED (0) nor 2");
    end
endmodule

// Output:
//   light = YELLOW (1)
//   YELLOW (1) is neither RED (0) nor 2
