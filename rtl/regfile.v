`timescale 1ns/1ns

module regfile (
    input clk_pi,
    input clk_en_pi,
    input reset_pi,

    input [2:0] rs_pi,
    input [2:0] rt_pi,
    input [2:0] rd_pi,
    input [15:0] rd_result_data_pi,
    input write_rd_pi,

    input movi_lower_pi,
    input movi_higher_pi,
    input [7:0] imm_pi,

    input carry_pi,
    input borrow_pi, 

    output [15:0] rs_data_po,
    output [15:0] rt_data_po,
    output [15:0] rd_data_po,
    output carry_po,
    output borrow_po
);
    // There are NUM_REG registers, each 16-bits wide.
    parameter NUM_REG = 8;
    reg [15:0] REG_FILE [0:NUM_REG-1];
    reg CARRY_FLAG;
    reg BORROW_FLAG;

    integer 		       i;

    assign rs_data_po = REG_FILE[rs_pi];
    assign rt_data_po = REG_FILE[rt_pi];
    assign rd_data_po = REG_FILE[rd_pi];
    assign carry_po = CARRY_FLAG;
    assign borrow_po = BORROW_FLAG;
   
    always @(posedge clk_pi) begin

        // Syncronous reset - clear flags and set register $i to i
        if (reset_pi) begin
            CARRY_FLAG <= 1'b0;
            BORROW_FLAG <= 1'b0;
            for (i = 0; i < NUM_REG; i = i+1) begin
                REG_FILE[i] <= i[15:0];
            end
        end
		else if (clk_en_pi) begin
			CARRY_FLAG <= carry_pi;
			BORROW_FLAG <= borrow_pi;

			if (write_rd_pi) begin
				if (movi_lower_pi) begin // move immediate lower, update the lower byte
					REG_FILE[rd_pi] <= {REG_FILE[rd_pi][15:8], imm_pi};
				end
                else if (movi_higher_pi) begin // move immediate higher, update the higher byte
				    REG_FILE[rd_pi] <= {imm_pi, REG_FILE[rd_pi][7:0]};
				end
                else begin
					REG_FILE[rd_pi] <= rd_result_data_pi;
				end
			end
		end
	end
endmodule