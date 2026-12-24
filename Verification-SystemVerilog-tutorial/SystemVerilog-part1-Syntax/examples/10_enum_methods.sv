// SystemVerilog Part 1 — Data Types — 11: enum iteration methods
//
// first() / last() / next(N=1) / prev(N=1) / num() / name()
// next() and prev() move in DECLARATION order, not numeric order —
// they only coincide with numeric order when values are sequential.

module tb_enum_methods;
    // GREEN = 0, YELLOW = 1, RED = 2, BLUE = 3
    typedef enum {GREEN, YELLOW, RED, BLUE} colors;

    initial begin
        colors color;

        color = YELLOW;
        $display("color.first() = %0d", color.first()); // GREEN = 0
        $display("color.last() = %0d",  color.last());  // BLUE = 3
        $display("color.next() = %0d",  color.next());  // RED = 2
        $display("color.prev() = %0d",  color.prev());  // GREEN = 0
        $display("color.num() = %0d",   color.num());   // 4 members
        $display("color.name() = %s",   color.name());  // YELLOW
    end
endmodule

// Output:
//   color.first() = 0
//   color.last() = 3
//   color.next() = 2
//   color.prev() = 0
//   color.num() = 4
//   color.name() = YELLOW
//
// Declaration-order trap: with
//   typedef enum {GREEN=5, YELLOW=1, RED=9, BLUE=2} colors;
// and color = YELLOW, color.next() returns RED (9) — RED is declared
// right after YELLOW in the source, even though 9 != 1 + 1.
