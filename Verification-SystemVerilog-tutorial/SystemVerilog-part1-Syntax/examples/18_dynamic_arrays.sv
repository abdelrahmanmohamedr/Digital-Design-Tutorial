// SystemVerilog Part 1 — 22: Dynamic arrays
//
// Empty brackets [] = dynamic array. Size is 0 at declaration until
// new[] allocates it. size()/delete() built in — delete() takes NO
// index (whole-array only).

// ------------------------------------------------------------------
// Section 1 — allocate + initialize + iterate
// ------------------------------------------------------------------
module tb;
    int array [];   // dynamic array of int

    initial begin
        array = new [5];              // allocate 5 elements (default 0)
        array = '{31, 67, 10, 4, 99}; // overwrite with values
        foreach (array[i])
            $display("array[%0d] = %0d", i, array[i]);
    end
endmodule

// Output:
//   array[0] = 31
//   array[1] = 67
//   array[2] = 10
//   array[3] = 4
//   array[4] = 99

// ------------------------------------------------------------------
// Section 2 — size() and delete()
// ------------------------------------------------------------------
module tb_methods;
    string fruits [];

    initial begin
        fruits = new [3];
        fruits = '{"apple", "orange", "mango"};
        $display("fruits.size() = %0d", fruits.size());  // 3
        fruits.delete();                                 // clears ALL
        $display("fruits.size() = %0d", fruits.size());  // 0
    end
endmodule

// ------------------------------------------------------------------
// Section 3 — grow while KEEPING contents, and copy semantics
// new [N] (old_array) copies the old elements into the new block.
// WITHOUT the (array) argument every element resets to default!
// id = array is an element-wise COPY — not a shared reference.
// ------------------------------------------------------------------
module tb_grow;
    int array [];
    int id [];

    initial begin
        array = new [5];
        array = '{1, 2, 3, 4, 5};

        id = array;                        // copy — array untouched
        $display("id = %p", id);

        id = new [id.size() + 1] (id);     // grow by 1, keep contents
        id [id.size() - 1] = 6;            // fill the new slot
        $display("New id = %p", id);
        $display("array.size() = %0d, id.size() = %0d",
                 array.size(), id.size()); // 5 vs 6 — independent
    end
endmodule

// Output:
//   id = '{1, 2, 3, 4, 5}
//   New id = '{1, 2, 3, 4, 5, 6}
//   array.size() = 5, id.size() = 6
//
// Note: assigning a literal (array = '{1,2,3};) auto-resizes without
// new[] — per IEEE 1800 §7.6. new[] is for pre-sizing and for
// grow-while-preserving. For repeated append, a queue is simpler.
