// SystemVerilog Part 1 — Data Types — 12: enum width — what it synthesizes into
// Source: ChipVerify "SystemVerilog Enumeration"
//
// The enum becomes a state register; the names exist only for the
// people reading the code and the waveforms. The BASE TYPE decides
// the register width — and the tool cannot prove the unused upper
// bits are always 0, so it keeps them.

module handshake (
    input  logic clk, rst_n, start, ack,
    output logic req, done
);
    // As written: default int (32-bit) base —
    //   synthesizes to 3 FFs + 10 logic cells (13 total)
    typedef enum {IDLE, REQ, WAIT, DONE} state_t;

    // With an explicit 2-bit base —
    //   typedef enum logic [1:0] {IDLE, REQ, WAIT, DONE} state_t;
    //   synthesizes to 2 FFs + 6 logic cells (8 total)
    // Four states need only 2 bits — give the enum an explicit
    // 2-state base type so the tool knows the real width.

    state_t state, next;

    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) state <= IDLE;
        else        state <= next;

    always_comb begin
        next = state;
        case (state)
            IDLE: if (start) next = REQ;
            REQ:  next = WAIT;
            WAIT: if (ack) next = DONE;
            DONE: next = IDLE;
        endcase
    end

    assign req  = (state == REQ)  || (state == WAIT);
    assign done = (state == DONE);
endmodule
