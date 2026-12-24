// SystemVerilog Part 1 — 24: Queues — FIFO ordering built in
//
// [$] unbounded, [$:N] bounded. push/pop at either end, insert/
// delete by index, $ = last index. The FIFO scoreboard pattern:
// push_back() arrivals, pop_front() processing in order.

// ------------------------------------------------------------------
// Section 1 — queue methods in action
// NOTE: insert/delete shift indices of everything after — index
// against the queue's CURRENT state, not its original layout.
// ------------------------------------------------------------------
module tb;
    string fruits[$] = '{"apple", "pear", "mango", "banana"};

    initial begin
        $display("Number of fruits=%0d fruits=%p", fruits.size(), fruits);

        fruits.insert(1, "peach");      // insert at index 1
        $display("Insert peach, size=%0d fruits=%p", fruits.size(), fruits);

        fruits.delete(3);               // delete by CURRENT index
        $display("Delete mango, size=%0d fruits=%p", fruits.size(), fruits);

        $display("Pop %s, size=%0d fruits=%p",
                 fruits.pop_front(), fruits.size(), fruits);
        fruits.push_front("apricot");
        $display("Push apricot, size=%0d fruits=%p", fruits.size(), fruits);
        $display("Pop %s, size=%0d fruits=%p",
                 fruits.pop_back(), fruits.size(), fruits);
        fruits.push_back("plum");
        $display("Push plum, size=%0d fruits=%p", fruits.size(), fruits);
    end
endmodule

// Output:
//   Number of fruits=4 fruits='{"apple", "pear", "mango", "banana"}
//   Insert peach, size=5 fruits='{"apple", "peach", "pear", "mango", "banana"}
//   Delete mango, size=4 fruits='{"apple", "peach", "pear", "banana"}
//   Pop apple, size=3 fruits='{"peach", "pear", "banana"}
//   Push apricot, size=4 fruits='{"apricot", "peach", "pear", "banana"}
//   Pop banana, size=3 fruits='{"apricot", "peach", "pear"}
//   Push plum, size=4 fruits='{"apricot", "peach", "pear", "plum"}

// ------------------------------------------------------------------
// Section 2 — FIFO scoreboard drain: push_back + pop_front until empty
// ------------------------------------------------------------------
module tb_fifo;
    int expected_q [$];

    initial begin
        expected_q.push_back(10);
        expected_q.push_back(20);
        expected_q.push_back(30);

        while (expected_q.size() > 0) begin
            $display("Popped %0d, remaining size=%0d",
                     expected_q.pop_front(), expected_q.size());
        end
    end
endmodule

// Output:
//   Popped 10, remaining size=2
//   Popped 20, remaining size=1
//   Popped 30, remaining size=0

// ------------------------------------------------------------------
// Section 3 — queues of class handles and of dynamic arrays
// ------------------------------------------------------------------
class Fruit;
    string name;
    function new (string name);
        this.name = name;
    endfunction
endclass

typedef string str_da [];          // a dynamic-array dimension must be
                                   // NAMED before it can be a queue's
                                   // element type
module tb_q3;
    Fruit    list  [$];            // queue of CLASS HANDLES
    str_da   queues [$];           // queue of dynamic arrays

    initial begin
        list.push_back(new("apple"));
        list.push_back(new("banana"));
        // %p prints the HANDLES, not the contents — each element is
        // a reference to the same object its handle points at (this
        // is how UVM scoreboards hold outstanding transactions):
        $display("list = %p", list);
        $display("list[0].name = %s (still reachable through the handle)",
                 list[0].name);

        queues.push_back('{ "a", "b" });
        queues.push_back('{ "c" });
        $display("queues = %p", queues);
    end
endmodule

// Output (handles look like 'my_pkg_Fruit-0x...'-style object refs):
//   list = '{"(object)", "(object)"}'  <- 2 handles, not names
//   list[0].name = apple (still reachable through the handle)
//   queues = '{"("a" "b")", "("c")"}'