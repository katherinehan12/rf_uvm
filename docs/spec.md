# Register File Spec (16-bit processor)

8 x 16-bit registers ($0-$7), CARRY and BORROW flags. Single clock, synchronous.

## Behavior
- R1  Reset (reset_pi) is synchronous, has priority over clk_en_pi: flags <= 0, REG[i] <= i.
- R2  Reads are combinational: rs_data_po = REG[rs_pi], rt_data_po = REG[rt_pi],
      rd_data_po = REG[rd_pi]. No bypass: a read of a register being written in the
      same cycle returns the OLD value; the new value appears after the clock edge.
- R3  If clk_en_pi = 0 (and no reset), nothing changes: registers and flags hold.
- R4  When clk_en_pi = 1 (and no reset), CARRY <= carry_pi and BORROW <= borrow_pi
      every cycle, whether or not a register is written.
- R5  Full write: write_rd_pi = 1, no movi: REG[rd_pi] <= rd_result_data_pi.
- R6  MOVIL: write_rd_pi = 1, movi_lower_pi = 1: REG[rd_pi][7:0] <= imm_pi, [15:8] kept.
- R7  MOVIH: write_rd_pi = 1, movi_higher_pi = 1: REG[rd_pi][15:8] <= imm_pi, [7:0] kept.
- R8  If both movi_lower_pi and movi_higher_pi are 1, movi_lower_pi wins.
- R9  If write_rd_pi = 0, no register changes (movi inputs are ignored).
- R10 $0 is an ordinary register (writable, not hardwired to zero).
- R11 Before the first reset, registers and outputs are unknown (X).

## Input legality
The decoder never asserts both movi bits, and never asserts a movi bit without write_rd_pi.
The testbench generates these illegal combinations only in a dedicated corner-case sequence.

## Verification plan (first draft)
| Feature | Stimulus | Checked by | Coverage |
|---|---|---|---|
| R1 reset | reset at random times, with clk_en 0 and 1 | scoreboard, SVA | reset x clk_en |
| R2 reads | random addresses, same-address read/write | scoreboard | rs/rt/rd addresses, read==write address |
| R3 hold | clk_en = 0 cycles with writes attempted | scoreboard, SVA | clk_en x write_rd |
| R4 flags | random carry/borrow, with and without writes | scoreboard | carry x borrow x write_rd |
| R5-R7 writes | random data, movi lower/higher | scoreboard | write type x register, data corners |
| R8-R9 corners | illegal movi combinations | scoreboard | both-movi, movi without write |