// 06 — Encapsulation: local vs protected access levels.

// ------------------------------------------------------------------
// Section 1 — access matrix
//   Qualifier | same class | child class | outside hierarchy
//   public (default)   yes   yes   yes
//   protected          yes   yes   NO      <- compile error outside
//   local              yes   NO    NO      <- compile error outside AND in child
//   Both are checked at COMPILE time.

// ------------------------------------------------------------------
// Section 2 — local: readable inside its own class only
// ------------------------------------------------------------------
class ABC;
    byte       public_var;
    local byte local_var;

    function void display();
        // fine: display() is a member of ABC itself
        $display("public_var=0x%0h, local_var=0x%0h", public_var, local_var);
    endfunction
endclass

module tb_local_outside;
    initial begin
        ABC abc = new();
        abc.display();                             // OK
        $display("public_var = 0x%0h", abc.public_var);   // OK — public
        // $display("local_var = 0x%0h", abc.local_var);
        // ^ *E,CLSNLO: Access to local member 'local_var' in class 'ABC'
        //   is not allowed here.  (COMPILE error)
    end
endmodule

// Output:
//   public_var=0x0, local_var=0x0
//   public_var = 0x0

// ------------------------------------------------------------------
// Section 3 — local stays hidden from CHILD classes too
// ------------------------------------------------------------------
class ABC2;
    local byte local_var;
endclass

class DEF extends ABC2;
    function show();
        // $display("local_var = 0x%0h", local_var);
        // ^ *E,CLSNLO again — inheritance does NOT open local members.
        $display("cannot see ABC2's local_var from here");
    endfunction
endclass

// ------------------------------------------------------------------
// Section 4 — protected: the middle ground (child CAN reach it)
// ------------------------------------------------------------------
class ABC3;
    byte            public_var;
    protected byte  protected_var;
    function void display();
        $display("public_var=0x%0h, protected_var=0x%0h", public_var, protected_var);
    endfunction
endclass

module tb_protected_outside;
    initial begin
        ABC3 abc = new();
        abc.display();
        // $display("protected_var = 0x%0h", abc.protected_var);
        // ^ *E,CLSNPO: Access to protected member 'protected_var'
        //   in class 'ABC3' is not allowed here.
    end
endmodule

class DEF3 extends ABC3;
    function show();
        // OK — protected members ARE visible to subclasses:
        $display("protected_var = 0x%0h", protected_var);
    endfunction
endclass

// Output (DEF3 case): protected_var = 0x0

// ------------------------------------------------------------------
// Section 5 — mixing both in one base class (the practice)
// ------------------------------------------------------------------
class Base;
    local     byte secret;
    protected byte shared;
endclass

class Derived extends Base;
    function void show();
        $display("shared = 0x%0h", shared);   // compiles — protected
        // $display("secret = 0x%0h", secret); // *E,CLSNLO — local
    endfunction
endclass