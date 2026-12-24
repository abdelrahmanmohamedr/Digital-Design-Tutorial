// 05 — const class properties: global constants (fixed at declaration,
//      usually static) vs instance constants (fixed once, in new()).
// ------------------------------------------------------------------
// Section 1 — global constant: value given AT DECLARATION
// ------------------------------------------------------------------
class Jumbo_Packet;
    const int max_size = 5 * 10;    // same for every object; often
                                    // declared static as well
    byte payload [];

    function new(int size);
        payload = new[ size > max_size ? max_size : size ];  // clamped
    endfunction
endclass

module tb_global_const;
    initial begin
        Jumbo_Packet m_pkt;
        m_pkt = new(100);            // requested 100, clamped to 50
        $display("size=%d", m_pkt.payload.size());
    end
endmodule

// Output: size=         50

// ------------------------------------------------------------------
// Section 2 — instance constant: no value at declaration, assigned
//              exactly ONCE, inside the constructor — each object can
//              end up with a different value. NEVER static.
// ------------------------------------------------------------------
class Big_Packet;
    const int size;                 // instance constant
    byte payload [];

    function new();
        size = $urandom % 10;       // the ONLY legal assignment point
        payload = new[ size ];
    endfunction
endclass

module tb_instance_const;
    initial begin
        Big_Packet m_pkt;
        m_pkt = new();
        $display("size=%d", m_pkt.payload.size());   // seed-dependent
        // m_pkt.size = 50;
        // ^ *E,CLSCON: Instance constant class properties cannot be
        //   assigned outside of a constructor.  (COMPILE-time error)
    end
endmodule

// ------------------------------------------------------------------
// Section 3 — both kinds together (the practice)
// ------------------------------------------------------------------
class Transaction;
    static const int MAX_ID = 100;  // global constant, shared
    const int id;                   // instance constant, per object

    function new(int requested_id);
        id = (requested_id > MAX_ID) ? MAX_ID : requested_id;
    endfunction
endclass

module tb_both_consts;
    initial begin
        Transaction t1, t2;
        t1 = new(50);      // under the limit -> kept
        t2 = new(150);     // over the limit  -> clamped to 100
        $display("t1.id=%0d, t2.id=%0d", t1.id, t2.id);
    end
endmodule

// Output: t1.id=50, t2.id=100

// SUMMARY TABLE
//   Global constant : value at declaration | once, at declaration | can be static | same for all objects
//   Instance const  : no value declared    | once, inside new()   | never static  | can differ per object
