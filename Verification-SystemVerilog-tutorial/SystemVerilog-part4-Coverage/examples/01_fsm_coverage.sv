// 01 — FSM coverage: state coverage vs transition-arc coverage —
//      visiting a state is NOT exercising every way to reach it.
//      Source: ChipVerify "Code Coverage" (verification series)

// ------------------------------------------------------------------
// Section 1 — the arbiter FSM and its two test sequences
// ------------------------------------------------------------------
typedef enum logic [1:0] {
    IDLE  = 2'b00,
    REQ_A = 2'b01,
    REQ_B = 2'b10,
    GRANT = 2'b11
} arb_state_t;

// The tool auto-detects the state register and extracts the state
// graph from the RTL — no coverage code required from you.

// Two sequences the testbench ran:
//   Seq 1:  IDLE -> REQ_A -> GRANT -> IDLE
//   Seq 2:  IDLE -> REQ_B -> IDLE    (port B requests, withdraws)
//
// STATE coverage: all 4 states visited            -> 100%
// ARC coverage:  REQ_B -> GRANT was NEVER taken   -> HOLE

// ------------------------------------------------------------------
// Section 2 — the arc report (source -> destination pairs)
// ------------------------------------------------------------------
// Covered arcs:
//   IDLE  -> REQ_A  : covered
//   REQ_A -> GRANT  : covered
//   GRANT -> IDLE   : covered
//   IDLE  -> REQ_B  : covered
//   REQ_B -> IDLE   : covered
//
// Uncovered arcs (holes):
//   REQ_B -> GRANT  : NOT covered
//   // ^ port B WINNING arbitration was never tested — a real
//   //   protocol scenario, invisible to state coverage alone.

// ------------------------------------------------------------------
// Section 3 — why arcs matter for protocol controllers
// ------------------------------------------------------------------
// A bus protocol controller (AXI / PCIe / USB handshake style) may
// have 12 states but 40+ legal arcs. Full state coverage from a
// handful of tests is easy; closing every arc needs systematic
// scenario generation — especially ERROR-RECOVERY and TIMEOUT paths
// normal operation never triggers.
//
// Each uncovered arc drives a targeted test:
//   force the FSM into the SOURCE state, apply the input condition
//   that triggers that transition, and check the destination.
//
// PRACTICE: an 8-state FSM with every state visited does NOT imply
// full FSM coverage — both state AND arc coverage must hit 100%.
