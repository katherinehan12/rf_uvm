`timescale 1ns/1ns
module tb_top;
    import uvm_pkg::*;
    import rf_pkg::*;
    `include "uvm_macros.svh"

    logic clk = 0;
    always #5 clk = ~clk;
    rf_interface intf (.clk_pi(clk));
    regfile dut (.clk_pi(clk), .clk_en_pi(intf.clk_en_pi), .reset_pi(intf.reset_pi),
                .rs_pi(intf.rs_pi), .rt_pi(intf.rt_pi), .rd_pi(intf.rd_pi), .rd_result_data_pi(intf.rd_result_data_pi), .write_rd_pi(intf.write_rd_pi),
                .movi_lower_pi(intf.movi_lower_pi), .movi_higher_pi(intf.movi_higher_pi), .imm_pi(intf.imm_pi), .carry_pi(intf.carry_pi), .borrow_pi(intf.borrow_pi),
                .rs_data_po(intf.rs_data_po), .rt_data_po(intf.rt_data_po), .rd_data_po(intf.rd_data_po), .carry_po(intf.carry_po), .borrow_po(intf.borrow_po));

    initial begin
        uvm_config_db#(virtual rf_interface)::set(null, "*", "vif", intf);
        run_test();
    end

    initial begin
        $dumpfile("waves.vcd");
        $dumpvars(0, tb_top);
    end

    always @(posedge clk)
        $display("%4t | rst=%b en=%b wr=%b rd=%0d data=%h movil=%b movih=%b imm=%h | rs=%0d rs_d=%h",
        $time, intf.reset_pi, intf.clk_en_pi, intf.write_rd_pi, intf.rd_pi,
        intf.rd_result_data_pi, intf.movi_lower_pi, intf.movi_higher_pi, intf.imm_pi,
        intf.rs_pi, intf.rs_data_po);
endmodule