// 00 — Class basics: properties + methods, constructor defaults, this,
//      objects from one blueprint, arrays of class objects.

// ------------------------------------------------------------------
// Section 1 — a packet class: data + behavior in one unit
// ------------------------------------------------------------------
class myPacket;
    bit [2:0] header;
    bit       encode;
    bit [2:0] mode;
    bit [7:0] data;
    bit       stop;

    function new(bit [2:0] header = 3'h1, bit [2:0] mode = 5);
        this.header = header;     // this. = class property,
        this.encode = 0;          // plain name  = constructor argument
        this.mode   = mode;
        this.stop   = 1;
    endfunction

    function void display();
        $display("Header = 0x%0h, Encode = %0b, Mode = 0x%0h, Stop = %0b",
                  this.header, this.encode, this.mode, this.stop);
    endfunction
endclass

module tb_basics;
    myPacket pkt0, pkt1;

    initial begin
        pkt0 = new(3'h2, 3'h3);   // arguments override defaults
        pkt0.display();

        pkt1 = new();             // pure defaults: header=1, mode=5
        pkt1.display();
        // pkt0 and pkt1 hold completely independent objects — changing
        // pkt0.header later never affects pkt1.header.
    end
endmodule

// Output:
//   Header = 0x2, Encode = 0, Mode = 0x3, Stop = 1
//   Header = 0x1, Encode = 0, Mode = 0x5, Stop = 1
