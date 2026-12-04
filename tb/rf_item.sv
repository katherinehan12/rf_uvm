class rf_item extends uvm_sequence_item;
    rand bit        reset, clk_en;
    rand bit [2:0]  rs, rt, rd;
    rand bit [15:0] rd_result_data;
    rand bit        write_rd, movi_lower, movi_higher;
    rand bit [7:0]  imm;
    rand bit        carry, borrow;
    
    //observed
    logic [15:0] rs_data, rt_data, rd_data;
    logic        carry_out, borrow_out;

    `uvm_object_utils(rf_item)

    function new(string name = "rf_item");
        super.new(name);
    endfunction

    constraint c_dist {
        reset       dist {0 := 97, 1 := 3};
        clk_en      dist {1 := 90, 0 := 10};
        write_rd    dist {1 := 60, 0 := 40};
        movi_lower  dist {1 := 15, 0 := 85};
        movi_higher dist {1 := 15, 0 := 85};
    }

    constraint c_legal {
        !(movi_lower && movi_higher);
        (movi_lower || movi_higher) -> write_rd;
    }

    constraint c_corners {
        rd_result_data dist {16'h0000 := 5, 16'hFFFF := 5, [16'h0001:16'hFFFE] :/ 90};
        imm dist {8'h00 := 5, 8'hFF := 5, [8'h01:8'hFE] :/ 90};
    }

    // Printing
    virtual function string convert2string();
        return $sformatf("rst=%0b en=%0b rs=%0d rt=%0d rd=%0d wr=%0b movil=%0b movih=%0b imm=%02h data=%04h cin=%0b bin=%0b | rs_d=%h rt_d=%h rd_d=%h c=%b b=%b",
        reset, clk_en, rs, rt, rd, write_rd, movi_lower, movi_higher, imm,rd_result_data, carry, borrow, rs_data, rt_data, rd_data, carry_out, borrow_out);
    endfunction
endclass