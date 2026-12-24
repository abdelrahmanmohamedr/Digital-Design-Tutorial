// 18 — Abstract classes: virtual class (cannot instantiate) and
//      pure virtual methods (prototype only — implementation is
//      mandatory in subclasses).

// ------------------------------------------------------------------
// Section 1 — the same class, with and without virtual
// ------------------------------------------------------------------
class BaseClass;
    int data;
    function new();
        data = 32'hc0de_c0de;
    endfunction
endclass

module tb_normal;
    initial begin
        BaseClass base;
        base = new();                        // fine
        $display("data=0x%0h", base.data);
    end
endmodule

// Output: data=0xc0dec0de

// class BaseClass2;
// class BaseClass2;   <- add the keyword:
// virtual class BaseClass2;
//     int data;
//     function new();
//         data = 32'hc0de_c0de;
//     endfunction
// endclass
//
// module tb_abstract;
//     initial begin
//         BaseClass2 base;
//         base = new();
//         // ^ *E,CNIABC: An abstract (virtual) class cannot be
//         //   instantiated.  (COMPILE error — no syntax around it,
//         //   not even BaseClass2::new)
//     end
// endclass

// ------------------------------------------------------------------
// Section 2 — extending an abstract class is the whole point
// ------------------------------------------------------------------
virtual class BaseClass3;
    int data;
    function new();
        data = 32'hc0de_c0de;
    endfunction
endclass

class ChildClass extends BaseClass3;
    function new();
        // no super.new() written — but the base constructor still runs
        // implicitly first (no required args), then we overwrite data
        data = 32'hfade_fade;
    endfunction
endclass

module tb_extend_abstract;
    initial begin
        ChildClass child;
        child = new();
        $display("data=0x%0h", child.data);
    end
endmodule

// Output: data=0xfadefade

// ------------------------------------------------------------------
// Section 3 — pure virtual: prototype ONLY, ends at the semicolon
// ------------------------------------------------------------------
virtual class Shape;
    int data;
    pure virtual function int getData();    // no body, no endfunction
endclass

class Circle extends Shape;
    virtual function int getData();
        data = 32'hcafe_cafe;
        return data;
    endfunction
endclass

module tb_pure_virtual;
    initial begin
        Circle child;
        child = new();                        // Circle implemented it — OK
        $display("data = 0x%0h", child.getData());
    end
endmodule

// Output: data = 0xcafecafe

// ------------------------------------------------------------------
// Section 4 — the practice: TWO pure virtual methods
// ------------------------------------------------------------------
virtual class Shape2;
    pure virtual function int getData();
    pure virtual function int getDoubled();
endclass

class Circle2 extends Shape2;
    virtual function int getData();
        data = 32'hcafe_cafe;
        return data;
    endfunction
    virtual function int getDoubled();
        return data * 2;                      // 0x95fd95fc
    endfunction
endclass

module tb_two_pure;
    initial begin
        Circle2 child;
        child = new();       // BOTH methods needed — omit either one and
                             // Circle2 stays abstract itself, and new()
                             // fails to compile.
        $display("data = 0x%0h", child.getData());
        $display("doubled = 0x%0h", child.getDoubled());
    end
endmodule

// Output:
//   data = 0xcafecafe
//   doubled = 0x95fd95fc

// RULES:
// - virtual class = abstract: extension only, never direct instantiation.
// - Extending still runs the base constructor (implicitly, if it takes
//   no required arguments).
// - pure virtual = interface enforcement: a missing implementation in
//   a subclass is a COMPILE-time error, not a runtime surprise.
