// SystemVerilog Part 1 — Data Types — 07: string basics + operators
// ------------------------------------------------------------------
// Section 1 — string: dynamically sized, defaults to "", never
// truncates. NOT synthesizable — verification code only.
// ------------------------------------------------------------------
module tb_string;
    string dialog = "Hello!";   // declare + initialize

    initial begin
        $display("%s", dialog);          // %s string format
        foreach (dialog[i]) begin        // iterate individual characters
            $display("%s", dialog[i]);
        end
    end
endmodule

// Output:
//   Hello!
//   H
//   e
//   l
//   l
//   o
//   !

// The Verilog workaround — a fixed-width reg vector:
//   reg [16*8-1:0] my_string;          // can store 16 characters
//   my_string = "How are you";         // 5 zeros padded from MSB
//   my_string = "How are you doing?";  // 18 chars -> keeps the RIGHTMOST
//                                      // 16: "w are you doing?" — silent
//                                      // truncation, no error

// ------------------------------------------------------------------
// Section 2 — string operators: ==, !=, <, >, {}, {N{Str}}, Str[i]
// Comparison is lexicographic by ASCII, NOT by length:
// "Joey" < "Tribbiani" because 'J' (74) < 'T' (84).
// ------------------------------------------------------------------
module tb_string_ops;
    string firstname = "Joey";
    string lastname  = "Tribbiani";

    initial begin
        // Equality
        if (firstname == lastname)
            $display("firstname=%s is EQUAL to lastname=%s", firstname, lastname);
        if (firstname != lastname)
            $display("firstname=%s is NOT EQUAL to lastname=%s", firstname, lastname);

        // Comparison — lexicographic by ASCII value
        if (firstname < lastname)
            $display("firstname=%s is LESS THAN lastname=%s", firstname, lastname);
        if (firstname > lastname)
            $display("firstname=%s is GREATER THAN lastname=%s", firstname, lastname);

        // Concatenation
        $display("Full Name = %s", {firstname, " ", lastname});

        // Replication
        $display("%s", {3{firstname}});

        // Indexing — the byte (ASCII code) at index 2
        $display("firstname[2]=%s lastname[2]=%s", firstname[2], lastname[2]);
    end
endmodule

// Output:
//   firstname=Joey is NOT EQUAL to lastname=Tribbiani
//   firstname=Joey is LESS THAN lastname=Tribbiani
//   Full Name = Joey Tribbiani
//   JoeyJoeyJoey
//   firstname[2]=e lastname[2]=i
