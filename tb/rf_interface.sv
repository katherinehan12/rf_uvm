`timescale 1ns/1ns
interface rf_interface (input logic clk_pi);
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

    // Driving clock block
    clocking drv_cb @(posedge clk_pi);
        default input #1step output #1;
        output clk_en_pi, reset_pi, rs_pi, rt_pi, rd_pi, rd_result_data_pi, write_rd_pi,
        movi_lower_pi, movi_higher_pi, imm_pi, carry_pi, borrow_pi;
    endclocking

    // Monitoring clock block
    clocking mon_crb @(posedge clk_pi);
        default input #1step;
        input clk_en_pi, reset_pi, rs_pi, rt_pi, rd_pi, rd_result_data_pi, write_rd_pi,
        movi_lower_pi, movi_higher_pi, imm_pi, carry_pi, borrow_pi,
        rs_data_po, rt_data_po, rd_data_po, carry_po, borrow_po;
    endclocking
endinterface