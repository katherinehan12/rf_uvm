class rf_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(rf_scoreboard)

    uvm_analysis_imp #(rf_item, rf_scoreboard) item_export;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        item_export = new("item_export", this);
    endfunction

    bit[15:0] ref_reg [8]; // Expected register contents
    bit ref_carry, ref_borrow;
    bit model_valid; // Becomes 1 after the first reset

    function void update_model(rf_item t);
        if(t.reset) begin
            foreach (ref_reg[i]) ref_reg[i] = i;
            ref_carry = 0;
            ref_borrow = 0;
            model_valid = 1;
        end
        else if (t.clk_en) begin // R3: no enable = no change
            ref_carry = t.carry;
            ref_borrow = t.borrow;
            if (t.write_rd) begin // R9: no write_rd = no register change
                if (t.movi_lower) ref_reg[t.rd][7:0] = t.imm;
                else if (t.movi_higher) ref_reg[t.rd][15:8] = t.imm;
                else ref_reg[t.rd] = t.rd_result_data; // R5
            end
        end
    endfunction

    int unsigned num_checked, num_errors;

    function void check16(string what, logic [15:0] got, bit [15:0] expected, rf_item t);
        if (got !== expected) begin
            num_errors++;
            `uvm_error("SB", $sformatf("%s mismatch: expected %04h, got %04h | %s", what, expected, got, t.convert2string()))
        end
    endfunction

    function void check1(string what, logic got, bit expected, rf_item t);
        if(got !== expected) begin
            num_errors++;
            `uvm_error("SB", $sformatf("%s mismatch: expected %0b, got %0b | %s", what, expected, got, t.convert2string()))
        end
    endfunction

    function void check_outputs(rf_item t);
        num_checked++;
        check16("rs_data", t.rs_data, ref_reg[t.rs], t);
        check16("rt_data", t.rt_data, ref_reg[t.rt], t);
        check16("rd_data", t.rd_data, ref_reg[t.rd], t);
        check1("carry",   t.carry_out,  ref_carry,  t);
        check1("borrow",  t.borrow_out, ref_borrow, t);
    endfunction

    function void write(rf_item t);
        if(model_valid) check_outputs(t);
        update_model(t);
    endfunction

    function void report_phase(uvm_phase phase);
        if(num_checked == 0)
            `uvm_error("SB", "no cycles were checked (was there ever a reset?)")
        else if (num_errors == 0)
            `uvm_info("SB", $sformatf("PASS: %0d cycles checked, 0 mismatches", num_checked), UVM_LOW)
        else
            `uvm_error("SB", $sformatf("FAIL: %0d mismatches in %0d cycles checked", num_errors, num_checked))
    endfunction
endclass