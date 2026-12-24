// SystemVerilog Part 1 — Data Types — 13: unpacked structs + typedef
//
// STRUCT LITERAL SYNTAX IS '{...} — plain {...} is a concatenation.
// Dropping the leading apostrophe is THE beginner error with structs.

// ------------------------------------------------------------------
// Section 1 — unpacked structure (the default)
// ------------------------------------------------------------------
module tb_struct_basic;
    // A structure storing the fruit's name, count and expiry in days.
    // (The declaration can also be placed outside the module.)
    struct {
        string fruit;
        int count;
        byte expiry;
    } st_fruit;

    initial begin
        // Initialize via a structure literal
        st_fruit = '{"apple", 4, 15};
        $display("st_fruit = %p", st_fruit);

        // Change two members — count keeps its original value: every
        // member is independent storage
        st_fruit.fruit  = "pineapple";
        st_fruit.expiry = 7;
        $display("st_fruit = %p", st_fruit);
    end
endmodule

// Output:
//   st_fruit = '{fruit:"apple", count:4, expiry:'hf}
//   st_fruit = '{fruit:"pineapple", count:4, expiry:'h7}

// ------------------------------------------------------------------
// Section 2 — typedef struct: one shape, many variables + VALUE copy
// Assigning one struct variable to another COPIES every field; the
// two are independent afterwards — the opposite of class handles.
// ------------------------------------------------------------------
module tb_struct_typedef;
    // st_fruit is now a DATA TYPE
    typedef struct {
        string fruit;
        int count;
        byte expiry;
    } st_fruit;

    initial begin
        st_fruit fruit1 = '{"apple", 4, 15};
        st_fruit fruit2;   // defaults: "", 0, 0

        $display("fruit1 = %p fruit2 = %p", fruit1, fruit2);

        // Contents are COPIED, not shared by reference
        fruit2 = fruit1;
        $display("fruit1 = %p fruit2 = %p", fruit1, fruit2);

        // Change fruit1 — fruit2 is NOT affected
        fruit1.fruit = "orange";
        $display("fruit1 = %p fruit2 = %p", fruit1, fruit2);
    end
endmodule

// Output:
//   fruit1 = '{fruit:"apple", count:4, expiry:'hf} fruit2 = '{fruit:"", count:0, expiry:'h0}
//   fruit1 = '{fruit:"apple", count:4, expiry:'hf} fruit2 = '{fruit:"apple", count:4, expiry:'hf}
//   fruit1 = '{fruit:"orange", count:4, expiry:'hf} fruit2 = '{fruit:"apple", count:4, expiry:'hf}