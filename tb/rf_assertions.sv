module rf_assertions (
  input logic        clk_pi, clk_en_pi, reset_pi,
  input logic [2:0]  rs_pi, rt_pi, rd_pi,
  input logic [15:0] rd_result_data_pi,
  input logic        write_rd_pi, movi_lower_pi, movi_higher_pi,
  input logic [7:0]  imm_pi,
  input logic        carry_pi, borrow_pi,
  input logic [15:0] rs_data_po, rt_data_po, rd_data_po,
  input logic        carry_po, borrow_po
);
  // Before the first reset everything is X
  bit seen_reset;
  always @(posedge clk_pi) if (reset_pi === 1'b1) seen_reset <= 1'b1;

  // A1 (R1): the cycle after a reset, every register reads back its own index. Flags are 0
  a_reset_values: assert property (@(posedge clk_pi)
    reset_pi |=> (rs_data_po == {13'b0, rs_pi}) && (rt_data_po == {13'b0, rt_pi}) && (rd_data_po == {13'b0, rd_pi}) && !carry_po && !borrow_po)
    else $error("A1 a_reset_values failed @%0t", $time);

  // A2 (R3): with the clock enable off, state holds (same read address, same data; flags too)
  a_hold_regs: assert property (@(posedge clk_pi)
    (seen_reset && !reset_pi && !clk_en_pi) |=> ((rs_pi != $past(rs_pi)) || (rs_data_po == $past(rs_data_po))) && ((rt_pi != $past(rt_pi)) || (rt_data_po == $past(rt_data_po))))
    else $error("A2 a_hold_regs failed @%0t", $time);

  a_hold_flags: assert property (@(posedge clk_pi)
    (seen_reset && !reset_pi && !clk_en_pi) |=> (carry_po == $past(carry_po)) && (borrow_po == $past(borrow_po)))
    else $error("A2 a_hold_flags failed @%0t", $time);

  // A3 (R4): with the clock enable on, flags load the inputs every cycle
  a_flags_load: assert property (@(posedge clk_pi)
    (seen_reset && !reset_pi && clk_en_pi) |=> (carry_po == $past(carry_pi)) && (borrow_po == $past(borrow_pi)))
    else $error("A3 a_flags_load failed @%0t", $time);

  // A4 (R6, R7): MOVIL keeps the upper byte, MOVIH keeps the lower byte
  a_movil_merge: assert property (@(posedge clk_pi)
    (seen_reset && !reset_pi && clk_en_pi && write_rd_pi && movi_lower_pi) |=> ((rs_pi != $past(rd_pi)) || (rs_data_po == {$past(rd_data_po[15:8]), $past(imm_pi)})) && ((rt_pi != $past(rd_pi)) || (rt_data_po == {$past(rd_data_po[15:8]), $past(imm_pi)})))
    else $error("A4 a_movil_merge failed @%0t", $time);

  a_movih_merge: assert property (@(posedge clk_pi)
    (seen_reset && !reset_pi && clk_en_pi && write_rd_pi && movi_higher_pi && !movi_lower_pi) |=> ((rs_pi != $past(rd_pi)) || (rs_data_po == {$past(imm_pi), $past(rd_data_po[7:0])})) && ((rt_pi != $past(rd_pi)) || (rt_data_po == {$past(imm_pi), $past(rd_data_po[7:0])})))
    else $error("A4 a_movih_merge failed @%0t", $time);

  // A5: after the first reset, no output is ever X or Z
  a_no_x: assert property (@(posedge clk_pi)
    seen_reset |-> !$isunknown({rs_data_po, rt_data_po, rd_data_po, carry_po, borrow_po}))
    else $error("A5 a_no_x failed @%0t", $time);

  int unsigned n_reset, n_hold, n_en, n_movil, n_movih;
  int unsigned n_movil_checked, n_movih_checked;
  bit movil_q, movih_q;
  logic [2:0] rd_q;

  always @(posedge clk_pi) begin
    if (reset_pi === 1'b1) n_reset++;
    if (seen_reset && !reset_pi && !clk_en_pi) n_hold++;
    if (seen_reset && !reset_pi &&  clk_en_pi) n_en++;
    if (seen_reset && !reset_pi && clk_en_pi && write_rd_pi && movi_lower_pi) n_movil++;
    if (seen_reset && !reset_pi && clk_en_pi && write_rd_pi && movi_higher_pi && !movi_lower_pi) n_movih++;

    // did the previous cycle's movi write get read back this cycle? (non-vacuous checks)
    if (movil_q && (rs_pi == rd_q || rt_pi == rd_q)) n_movil_checked++;
    if (movih_q && (rs_pi == rd_q || rt_pi == rd_q)) n_movih_checked++;
    movil_q <= seen_reset && !reset_pi && clk_en_pi && write_rd_pi && movi_lower_pi;
    movih_q <= seen_reset && !reset_pi && clk_en_pi && write_rd_pi && movi_higher_pi && !movi_lower_pi;
    rd_q    <= rd_pi;
  end

  final $display("RF_ASSERT trigger counts: reset=%0d hold=%0d enabled=%0d movil=%0d movih=%0d | merge checks that actually compared a value: movil=%0d movih=%0d", n_reset, n_hold, n_en, n_movil, n_movih, n_movil_checked, n_movih_checked);
  initial $display("RF_ASSERT: bound at %m");
endmodule

bind regfile rf_assertions u_rf_assertions (.*);