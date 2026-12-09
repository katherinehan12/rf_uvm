# UVM Verification Environment for a 16-Bit Processor Register File

A UVM testbench for the register file from my processor (16 bit) class project. Run on Cadence Xcelium. Built to learn the verification flow!

## DUT
8 x 16-bit registers, carry/borrow flags, byte-merging immediate loads (MOVIL/MOVIH),
combinational reads, synchronous reset. Behavior is specified in `docs/spec.md`
(rules R1-R11), which also contains the verification plan.

## Environment
- `rf_interface.sv`: signal bundle, with clocking blocks for the driver and the monitor
- `rf_item.sv`: one clock cycle of stimulus (constrained random; legality rules in a named constraint)
- `rf_basic_seq.sv`, `rf_corner_seq.sv`: 500 random cycles, then directed corner cases
- `rf_driver.sv`, `rf_monitor.sv`, `rf_agent.sv`: drive the pins, sample them every cycle
- `rf_scoreboard.sv`: reference model written from the spec, checks every cycle
- `rf_coverage.sv`: 18 coverpoints and crosses (write type x register, read-during-write, ...)
- `rf_assertions.sv`: SVA checks bound onto the DUT (reset, hold, flags, byte merges, no X)

## Run
```
xrun -uvm -uvmhome CDNS-1.2 -sv -access +rwc -coverage all -covoverwrite -f sim/files.f +UVM_TESTNAME=rf_basic_test +UVM_NO_RELNOTES -svseed 1
```

## Results (clean DUT)
- Scoreboard: PASS, 0 mismatches, 624 cycles checked, on seeds 1-5
- Assertions: 0 failures on seeds 1-5; trigger counts [reset=14 hold=70 enabled=542 movil=90 movih=74; merge checks that compared a value: movil=25 movih=22 (seed 1, clean DUT)]
- Functional coverage: 89.4% on the first 500-item random run. After weighting data and immediate values toward corners, seed 4 reached 99.3%. Adding directed items for both-MOVI cycles brought every seed (1-5) to 100%.

# Bug Table

| # | Bug injected | Caught by | Seeds | Notes |
|---|---|---|---|---|
| 1 | MOVIL clears the upper byte instead of keeping it| scoreboard: rt_data mismatch | 5 of 5 | A write only becomes visible on the next read; needs a non-zero upper byte|
| 2 | Flags update only on a write | scoreboard and a_flags_load | 5 of 5 | |
| 3 | movi_higher has priority over movi_lower | scoreboard and a_movil_merge | 5 of 5 | Seed 4 was only caught by the directed items|

## Limitations
The reference model and assertions are derived from my own spec, so a shared
misreading of the spec would not be caught. The DUT was also not independently reviewed.