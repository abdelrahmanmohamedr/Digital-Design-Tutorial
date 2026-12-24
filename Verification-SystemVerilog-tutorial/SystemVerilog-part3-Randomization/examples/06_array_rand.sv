// 06 — Array randomization: static arrays, dynamic arrays and queues
//      (whose SIZE is an implicit random variable), foreach elements.
// ------------------------------------------------------------------
// Section 1 — static array: size fixed, only elements randomize
// ------------------------------------------------------------------
class Packet;
    rand bit [3:0] s_array [7];
endclass

module tb_static_array;
    initial begin
        Packet pkt = new();
        pkt.randomize();
        $display("queue = %p", pkt.s_array);
    end
endmodule

// Output: queue = '{'hf, 'hf, 'h2, 'h9, 'he, 'h4, 'ha}

// ------------------------------------------------------------------
// Section 2 — dynamic array: constrain .size() or it may be EMPTY
// ------------------------------------------------------------------
class PacketD;
    rand bit [3:0] d_array [];

    constraint c_array { d_array.size() > 5; d_array.size() < 10; }
    constraint c_val   { foreach (d_array[i]) d_array[i] == i; }

    function void display();
        foreach (d_array[i])
            $display("d_array[%0d] = 0x%0h", i, d_array[i]);
    endfunction
endclass

module tb_dyn_array;
    initial begin
        PacketD pkt = new();
        pkt.randomize();
        pkt.display();
    end
endmodule

// Output (size randomized to 9, each element equals its index):
//   d_array[0] = 0x0 ... d_array[8] = 0x8

// ------------------------------------------------------------------
// Section 3 — queue with size pinned to exactly 4
// ------------------------------------------------------------------
class PacketQ;
    rand bit [3:0] queue [$];
    constraint c_array { queue.size() == 4; }
endclass

module tb_queue;
    initial begin
        PacketQ pkt = new();
        pkt.randomize();
        $display("queue = %p", pkt.queue);   // %p prints arrays nicely
    end
endmodule

// Output: queue = '{'hf, 'hf, 'h2, 'h9}   — same length every call,
//                                            only values change

// ------------------------------------------------------------------
// Section 4 — the practice: exactly 3 elements, each = index * 2
// ------------------------------------------------------------------
class PacketE;
    rand bit [7:0] data_q [$];
    constraint c_size { data_q.size() == 3; }
    constraint c_val  { foreach (data_q[i]) data_q[i] == i * 2; }
endclass

module tb_even;
    initial begin
        PacketE pkt = new();
        pkt.randomize();
        $display("data_q = %p", pkt.data_q);
    end
endmodule

// Output: data_q = '{'h0, 'h2, 'h4}

// RULES:
// - rand applies the same to scalars, arrays, queues, dynamic arrays.
// - An UNCONSTRAINED dynamic array/queue size is itself random —
//   including 0 (an empty array on some runs).
// - foreach inside a constraint generates an independent value per
//   element following the rule — not one shared value.
