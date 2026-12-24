// 08 — VCS coverage flow: instrument -> simulate -> MERGE + report
//      with URG (Unified Report Generator).
//      NOTE: VCS does not use a .do file for reporting (that is the
//      Questa/ModelSim Tcl world) — the flow is shell commands plus
//      the urg report tool. This file is meant to be read as a script
//      walkthrough; run the lines in a real shell, or convert to a
//      Makefile for a regression.
// ------------------------------------------------------------------

# ------------------------------------------------------------------
# STEP 1 — compile with coverage instrumentation:
#   -cm selects the metrics (same families as Questa's bcestf):
#     line + cond + fsm + tgl + branch + assert
#   Functional coverage (covergroups) rides along automatically.
#   -cm_dir names the coverage database (.vdb) this build writes to;
#   -cm_name tags the run so merged reports can tell tests apart.
# ------------------------------------------------------------------
vcs -full64 -sverilog \
    +incdir+rtl \
    rtl/*.sv tb/*.sv \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_dir covdb/my_test.vdb \
    -cm_name my_test \
    -l compile.log

# Optional: scope the metrics with a -cm_hier config file, e.g.
#   +libext+... ; cover.cfg:
#     tree tb
#     line + cond + fsm + tgl + branch - module dut.mem_array
#   ... -cm_hier cover.cfg

# ------------------------------------------------------------------
# STEP 2 — simulate: the instrumentation is already baked into the
#   simv binary; it appends to the -cm_dir database as it runs.
# ------------------------------------------------------------------
./simv -cm_dir covdb/my_test.vdb -cm_name my_test -l sim.log

# ------------------------------------------------------------------
# STEP 3 — after the WHOLE regression, merge every run's .vdb.
#   Coverage is cumulative — merging is what makes the report honest.
# ------------------------------------------------------------------
#   (typically one .vdb per test, produced by the regression runner)

# ------------------------------------------------------------------
# STEP 4 — URG: merge + report in one step.
# ------------------------------------------------------------------
urg -full64 \
    -dir covdb/my_test.vdb covdb/another_test.vdb covdb/smoke.vdb \
    -metric line+cond+fsm+tgl+branch+assert \
    -grade \
    -details \
    -report urgReport

# What each flag does:
#   -dir      list of .vdb databases to MERGE (all regression runs)
#   -metric   which coverage families to report
#   -grade    score each metric against its threshold from a setup
#             file (the 90-95% sign-off targets)
#   -details  per-instance / per-bin hole listing
#   -report   output directory (urgReport/dashboard.html)
#
# Then open urgReport/dashboard.html — the browser report with the
# per-metric totals, hole lists, and the covergroup/cross/bin tables.

# ------------------------------------------------------------------
# GRADE / THRESHOLD file (setup file for -grade), e.g. grade.cfg:
#   threshold_parameters = 90
#   threshold_toggles    = 90
#   threshold_fsms       = 90
#   threshold_covergroups = 100
# ^ each hole that survives a GRADED, MERGED report must be either
#   FILLED (targeted test) or JUSTIFIED (documented exclusion) —
#   the same closure discipline from the deck.

# ------------------------------------------------------------------
# CHEAT SHEET — the one-liners people actually type:
#   vcs  ... -cm line+cond+fsm+tgl+branch+assert -cm_dir run.vdb
#   ./simv -cm_dir run.vdb
#   urg -dir *.vdb -metric line+cond+fsm+tgl+branch+assert \
#       -grade -details -report urgReport
#
# Questa equivalent for comparison (see 07_questa_coverage.do):
#   vcs -cm ...          <->  vlog -cover bcestf ...
#   simv -cm_dir ...     <->  vsim -coverage -onexit
#   urg -dir *.vdb       <->  vcover merge + vcover report
