// 20 — Worked example: memory partitioning with the constraint solver.
//      Source: ChipVerify "SystemVerilog Memory Partition Constraint Example"

// ------------------------------------------------------------------
// Section 1 — one variable-sized block inside a 2KB SRAM
// ------------------------------------------------------------------
class MemoryBlock;
    bit [31:0]      m_ram_start;     // non-rand: RAM geometry
    bit [31:0]      m_ram_end;

    rand bit [31:0] m_start_addr;
    rand bit [31:0] m_end_addr;
    rand int        m_block_size;

    constraint c_addr { m_start_addr >= m_ram_start;
                        m_end_addr   <= m_ram_end;
                        m_start_addr % 4 == 0;
                        m_end_addr == m_start_addr + m_block_size - 1; };
    constraint c_blk_size { m_block_size inside {64, 128, 512}; };

    function void display();
        $display("Block Start = 0x%0h End = 0x%0h Size = %0d",
                  m_start_addr, m_end_addr, m_block_size);
    endfunction
endclass

module tb_block;
    initial begin
        MemoryBlock mb = new;
        mb.m_ram_start = 32'h0;
        mb.m_ram_end   = 32'h7FF;        // 2KB
        mb.randomize();
        mb.display();
    end
endmodule

// Output: Block Start = 0x714 End = 0x753 Size = 64
// (1812 + 64 - 1 = 1875 = 0x753 — end derived from start + size)

// ------------------------------------------------------------------
// Section 2 — N EQUAL partitions (integer division may leave a tail)
// ------------------------------------------------------------------
class EqualPartitions;
    bit [31:0]      m_ram_start = 32'h0;
    bit [31:0]      m_ram_end   = 32'h7FF;

    rand int        m_num_part;
    rand bit [31:0] m_part_start [];
    rand int        m_part_size;

    constraint c_parts { m_num_part > 4; m_num_part < 10; }
    constraint c_size  { m_part_size == (m_ram_end - m_ram_start)/m_num_part; }
    constraint c_part  { m_part_start.size() == m_num_part;
                         foreach (m_part_start[i]) {
                             if (i) m_part_start[i] == m_part_start[i-1] + m_part_size;
                             else   m_part_start[i] == m_ram_start;
                         } }
endclass

// Output (9 partitions): size = 227 bytes each (2047/9, remainder
// uncovered), starts 0x0, 0xe3, 0x1c6, ... — each exactly 227 apart.

// ------------------------------------------------------------------
// Section 3 — VARIABLE sizes that must SUM to the exact total
// ------------------------------------------------------------------
class VarPartitions;
    bit [31:0]      m_ram_start = 32'h0;
    bit [31:0]      m_ram_end   = 32'h7FF;

    rand int        m_num_part;
    rand bit [31:0] m_part_start [];
    rand int        m_part_size [];

    constraint c_parts { m_num_part > 4; m_num_part < 10; }
    constraint c_size  { m_part_size.size() == m_num_part;
                         m_part_size.sum() == m_ram_end - m_ram_start + 1;
                         foreach (m_part_size[i])
                             m_part_size[i] inside {16, 32, 64, 128, 512, 1024}; }
    constraint c_part  { m_part_start.size() == m_num_part;
                         foreach (m_part_start[i]) {
                             if (i) m_part_start[i] == m_part_start[i-1] + m_part_size[i-1];
                             else   m_part_start[i] == m_ram_start;
                         } }
endclass

// Output (7 partitions): sizes 512+128+64+1024+128+128+64 = 2048
// exactly — zero gaps, zero overlap. Note the +1: m_ram_end is the
// address of the LAST byte, not one past it.

// ------------------------------------------------------------------
// Section 4 — variable sizes WITH gaps (m_space[] may be 0 bytes)
// ------------------------------------------------------------------
// Add: rand int m_space [];      // gap between each pair
// constraint c_size adds:
//   m_space.size() == m_num_part - 1;
//   m_space.sum() + m_part_size.sum() == m_ram_end - m_ram_start + 1;
//   m_space[i] inside {0, 16, 32, 64, 128, 512, 1024};
// and each start becomes:
//   m_part_start[i] == m_part_start[i-1] + m_part_size[i-1] + m_space[i-1];

// THE PATTERN:
//   geometry as non-rand class members -> rules referencing them;
//   sizes drawn from a legal set -> sum() pinned to the exact total;
//   starts derived from the previous start + size (+ gap) with foreach.
//   Solver turns it into a valid memory map every run.
