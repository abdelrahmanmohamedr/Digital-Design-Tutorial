// 07 — Questa/ModelSim coverage flow as a .do (Tcl) script:
//      instrument -> simulate -> save UCDB -> merge -> report.
//      Questa collects BOTH code coverage (instrumented RTL) and
//      functional coverage (covergroups) into the same UCDB database.
//      NOTE: run the compile steps from the shell, or wrap them in a
//      .do with `vlog`/`vopt` calls (they are Tcl-visible commands too).
//
//      usage:  vsim -c -do 07_questa_coverage.do
// ------------------------------------------------------------------

# ------------------------------------------------------------------
# STEP 1 — compile with coverage instrumentation enabled
#   -cover bcestf  selects the CODE metrics:
#     b = branch   c = condition   e = expression
#     s = statement  t = toggle   f = fsm (states + arcs)
#   Functional coverage (covergroups) needs no qualifier here —
#   it is collected at vsim time with -coverage.
# ------------------------------------------------------------------
vlib work
vlog -sv -cover bcestf +incdir+rtl rtl/*.sv
vlog -sv -cover bcestf tb/*.sv

# optimization must preserve coverage visibility:
vopt -cover bcestf work.tb_top -o tb_cov

# ------------------------------------------------------------------
# STEP 2 — simulate: -coverage turns on BOTH code and functional
#   collection. -onexit saves the UCDB automatically when the
#   simulation ends, even on $finish.
# ------------------------------------------------------------------
vsim -c -coverage tb_cov -onexit +UVM_TESTNAME=my_test
run -all

# ...or save explicitly at a chosen point instead of -onexit:
coverage save -codeAll -functional ucdb/my_test.ucdb
quit -f

# ------------------------------------------------------------------
# STEP 3 — after the WHOLE regression, merge every run's UCDB into
#   ONE database. Coverage is cumulative: a line/bin hit by any test
#   stays hit. Analyzing a single run's UCDB under-reports coverage
#   and leads to redundant tests.
# ------------------------------------------------------------------
vcover merge -codeAll merged.ucdb \
    ucdb/my_test.ucdb ucdb/another_test.ucdb ucdb/smoke.ucdb

# ------------------------------------------------------------------
# STEP 4 — reports
# ------------------------------------------------------------------
# Interactive Tcl viewer (GUI):
#   vsim -viewcov merged.ucdb
#
# Text summary — the quick health check:
vcover report -codeAll -summary merged.ucdb
#   ^ prints per-metric totals: Statement / Branch / Condition /
#     Expression / Toggle / FSM / Assertion / Covergroup %

# Full text report, listing every HOLE below 90% with source context:
vcover report -codeAll -details -below 90 merged.ucdb

# Browsable HTML report (same data, for the regression dashboard):
vcover report -codeAll -details -below 90 -html covreport_html merged.ucdb

# Functional-coverage-only view (covergroup/cross/bin detail):
vcover report -functional -details merged.ucdb

# ------------------------------------------------------------------
# CHEAT SHEET — the one-liners people actually type:
#   vlog  -cover bcestf ...        # instrument at compile
#   vsim  -c -coverage tb -onexit  # run + auto-save UCDB
#   coverage save -codeAll -functional run1.ucdb   # explicit save
#   vcover merge merged.ucdb run*.ucdb             # whole regression
#   vcover report -codeAll -below 90 -html rep merged.ucdb
#
# The -below 90 flag = hole analysis: only what still needs work.
# Every hole that survives the merged report must then be either
# FILLED (targeted test) or JUSTIFIED (documented exclusion) —
# exactly the closure discipline from the deck.
