// 19 — Worked example: bus transaction constraints (AXI/APB/WishBone
//      shape). Alignment + slave window + full burst span.
//      Source: ChipVerify "SystemVerilog Bus Protocol Constraints"

// ------------------------------------------------------------------
// Section 1 — the transaction class with class-level rules
// ------------------------------------------------------------------
// Burst  [0 -> 1 byte, 1 -> 2 bytes, 2 -> 3 bytes, 3 -> 4 bytes]
// Length -> max 8 transfers per burst; protocol sends only the first
// address, the slave computes the rest from burst and length.

class BusTransaction;
    rand int        m_addr;
    rand bit [31:0] m_data;
    rand bit [1:0]  m_burst;    // encoded: bytes/xfer - 1
    rand bit [2:0]  m_length;   // encoded: transfers - 1

    constraint c_addr { m_addr % 4 == 0; }   // always 4-byte aligned

    function void display(int idx = 0);
        $display("------ Transaction %0d------", idx);
        $display(" Addr   = 0x%0h", m_addr);
        $display(" Data   = 0x%0h", m_data);
        $display(" Burst  = %0d bytes/xfr", m_burst + 1);
        $display(" Length = %0d", m_length + 1);
    endfunction
endclass

// ------------------------------------------------------------------
// Section 2 — inline constraints for one slave's address window.
//   NOTE the third constraint: the BURST SPAN must also fit, or a
//   burst could start inside the window and run past its end!
// ------------------------------------------------------------------
module tb_bus;
    int slave_start, slave_end;
    BusTransaction bt;

    initial begin
        slave_start = 32'h200;               // targeting [0x200, 0x800)
        slave_end   = 32'h800;
        bt = new;

        bt.randomize() with { m_addr >= slave_start;
                              m_addr < slave_end;
                              (m_burst + 1) * (m_length + 1) + m_addr < slave_end;
                            };
        bt.display();
    end
endmodule

// Output:
//   ------ Transaction 0------
//    Addr   = 0x6e0            (1760 — inside [512, 2048), divisible by 4)
//    Data   = 0xbbe5ea58
//    Burst  = 4 bytes/xfr
//    Length = 5
// Span check: 4 x 5 = 20 bytes -> 1760 + 20 = 1780 < 2048. OK.

// ------------------------------------------------------------------
// Section 3 — the practice: evaluate two candidates against
//   slave_start = 0x100 (256), slave_end = 0x400 (1024)
// ------------------------------------------------------------------
// Candidate A: addr 900, burst 2 bytes/xfr, length 4 transfers
//   -> 900 in [256,1024)? yes. span 2x4=8 -> ends 908 < 1024. PASSES.
// Candidate B: addr 1010, burst 4 bytes/xfr, length 8 transfers
//   -> 1010 in range on its own, but span 4x8=32 -> ends 1042 > 1024.
//      FAILS — exactly the scenario the span constraint exists for.

// RULES:
// - Class-level constraints stay in force even when inline rules are
//   added — the alignment held without being repeated.
// - The "off by one" encoding (m_burst+1, m_length+1) is easy to
//   misread and silently undermines span math.
// - Real protocol stimulus needs SEVERAL rules together: alignment +
//   range + span, not one broad bound.
