`timescale 1ns/1ns
interface rf_if (input logic clk_pi);
    // DUT inputs
    logic        clk_en_pi, reset_pi;
    logic [2:0]  rs_pi, rt_pi, rd_pi;
    logic [15:0] rd_result_data_pi;
    logic        write_rd_pi, movi_lower_pi, movi_higher_pi;
    logic [7:0]  imm_pi;
    logic        carry_pi, borrow_pi;

    // DUT outputs
    logic [15:0] rs_data_po, rt_data_po, rd_data_po;
    logic        carry_po, borrow_po;
endinterface