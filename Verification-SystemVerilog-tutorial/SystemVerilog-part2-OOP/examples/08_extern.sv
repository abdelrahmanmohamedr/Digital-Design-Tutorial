// 08 — extern: declare signatures in the class body, define outside
//      with ClassName::method — the class body becomes a table of
//      contents.
// ------------------------------------------------------------------
// Section 1 — minimal extern
// ------------------------------------------------------------------
class ABC;
    extern function void display();
endclass

function void ABC::display();
    $display("Hello world");
endfunction

module tb_min_extern;
    initial begin
        ABC abc = new();
        abc.display();
    end
endmodule

// Output: Hello world

// ------------------------------------------------------------------
// Section 2 — where extern earns its keep: a scannable class body
// ------------------------------------------------------------------
class Counter;
    local int value;

    extern function new(int start_value = 0);
    extern function void increment();
    extern function void decrement();
    extern function int  get_value();
    extern function void reset();      // the practice: added in one line
endclass

// Outside definitions — note: NO extern, NO virtual repeated here.
function Counter::new(int start_value = 0);
    value = start_value;
endfunction

function void Counter::increment();
    value++;
endfunction

function void Counter::decrement();
    value--;
endfunction

function int Counter::get_value();
    return value;
endfunction

function void Counter::reset();
    value = 0;
endfunction

module tb_counter;
    initial begin
        Counter c = new(5);
        c.increment();
        c.increment();
        c.decrement();
        $display("value = %0d", c.get_value());
        c.reset();
        $display("value = %0d", c.get_value());
    end
endmodule

// Output:
//   value = 6
//   value = 0
