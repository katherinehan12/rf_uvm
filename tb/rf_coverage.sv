class rf_coverage extends uvm_subscriber #(rf_item);
    `uvm_component_utils(rf_coverage)

    typedef enum {OP_RESET, OP_HOLD, OP_IDLE, OP_FULL, OP_MOVIL, OP_MOVIH, OP_BOTH, OP_MOVI_NOWR} op_e;

    rf_item item; // The item being sampled
    op_e op; // What kind of cycle it was
    bit raw_hit; // Read of the register being written
    bit pre_upper_nz, pre_lower_nz; // Byte of the destination before the write
    int unsigned op_count [op_e];

    function op_e classify(rf_item t);
        if (t.reset)
            return OP_RESET;
        if (!t.clk_en)
            return OP_HOLD;
        if (!t.write_rd)
            return (t.movi_lower || t.movi_higher) ? OP_MOVI_NOWR : OP_IDLE;
        if (t.movi_lower && t.movi_higher)
            return OP_BOTH;
        if (t.movi_lower)
            return OP_MOVIL;
        if (t.movi_higher)
            return OP_MOVIH;
        return OP_FULL;
    endfunction

    function void write(rf_item t);
        item = t;
        op = classify(t);
        op_count[op]++;
        raw_hit = (op inside {OP_FULL, OP_MOVIL, OP_MOVIH}) && (t.rs == t.rd || t.rt == t.rd);
        pre_upper_nz = (t.rd_data[15:8] !== 8'h00);
        pre_lower_nz = (t.rd_data[7:0] !== 8'h00);
        cg.sample();
    endfunction

    // Covergroup = list of coverpoints and crosses
    covergroup cg;
        option.per_instance = 1;

        cp_op : coverpoint op {
            bins reset      = {OP_RESET};
            bins hold       = {OP_HOLD};
            bins idle       = {OP_IDLE};
            bins full_write = {OP_FULL};
            bins movil      = {OP_MOVIL};
            bins movih      = {OP_MOVIH};
            bins both_movi  = {OP_BOTH};
            bins movi_nowr  = {OP_MOVI_NOWR};
        }

        cp_wop : coverpoint op iff (op inside {OP_FULL, OP_MOVIL, OP_MOVIH}) {
            bins full  = {OP_FULL};
            bins movil = {OP_MOVIL};
            bins movih = {OP_MOVIH};
        }

        cp_dest : coverpoint item.rd iff (op inside {OP_FULL, OP_MOVIL, OP_MOVIH}) {
            bins r[] = {[0:7]};
        }
        cp_rs : coverpoint item.rs { bins r[] = {[0:7]}; }
        cp_rt : coverpoint item.rt { bins r[] = {[0:7]}; }

        cp_data : coverpoint item.rd_result_data iff (op == OP_FULL) {
            bins zero = {16'h0000};
            bins max  = {16'hFFFF};
            bins low  = {[16'h0001:16'h7FFF]};
            bins high = {[16'h8000:16'hFFFE]};
        }
        cp_imm : coverpoint item.imm iff (op inside {OP_MOVIL, OP_MOVIH}) {
            bins zero = {8'h00};
            bins max  = {8'hFF};
            bins mid  = {[8'h01:8'hFE]};
        }

        cp_raw : coverpoint raw_hit { bins hit = {1}; }

        cp_pre_upper : coverpoint pre_upper_nz iff (op == OP_MOVIL) {
            bins upper_zero    = {0};
            bins upper_nonzero = {1};
        }
        cp_pre_lower : coverpoint pre_lower_nz iff (op == OP_MOVIH) {
            bins lower_zero    = {0};
            bins lower_nonzero = {1};
        }
        cp_en    : coverpoint item.clk_en;
        cp_wr    : coverpoint item.write_rd;
        cp_rst   : coverpoint item.reset;
        cp_flags : coverpoint {item.carry, item.borrow} iff (item.clk_en && !item.reset) {
            bins cb[] = {[0:3]};
        }

        x_wop_dest : cross cp_wop, cp_dest; // Write type x register (24 bins)
        x_en_wr    : cross cp_en, cp_wr; // Includes "write attempted with enable off"
        x_rst_en   : cross cp_rst, cp_en; // Includes "reset with enable off"
        x_flags_wr : cross cp_flags, cp_wr; // Flags with and without a write
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg = new();
    endfunction

    function void show(string name, real pct);
        if (pct < 100.0) begin
        `uvm_info("COV", $sformatf("  incomplete: %-12s %5.1f%%", name, pct), UVM_LOW)
        end
    endfunction

    function void report_phase(uvm_phase phase);
        begin
            op_e o;
            o = o.first();
            forever begin
                `uvm_info("COV", $sformatf("  %-12s %0d", o.name(), op_count.exists(o) ? op_count[o] : 0), UVM_LOW)
                if (o == o.last()) break;
                    o = o.next();
            end
        end
        /**
        `uvm_info("COV", $sformatf("total functional coverage = %0.1f%%", cg.get_inst_coverage()), UVM_LOW)
        show("cp_op",        cg.cp_op.get_inst_coverage());
        show("cp_wop",       cg.cp_wop.get_inst_coverage());
        show("cp_dest",      cg.cp_dest.get_inst_coverage());
        show("cp_rs",        cg.cp_rs.get_inst_coverage());
        show("cp_rt",        cg.cp_rt.get_inst_coverage());
        show("cp_data",      cg.cp_data.get_inst_coverage());
        show("cp_imm",       cg.cp_imm.get_inst_coverage());
        show("cp_raw",       cg.cp_raw.get_inst_coverage());
        show("cp_pre_upper", cg.cp_pre_upper.get_inst_coverage());
        show("cp_pre_lower", cg.cp_pre_lower.get_inst_coverage());
        show("cp_en",        cg.cp_en.get_inst_coverage());
        show("cp_wr",        cg.cp_wr.get_inst_coverage());
        show("cp_rst",       cg.cp_rst.get_inst_coverage());
        show("cp_flags",     cg.cp_flags.get_inst_coverage());
        show("x_wop_dest",   cg.x_wop_dest.get_inst_coverage());
        show("x_en_wr",      cg.x_en_wr.get_inst_coverage());
        show("x_rst_en",     cg.x_rst_en.get_inst_coverage());
        show("x_flags_wr",   cg.x_flags_wr.get_inst_coverage());
        **/
    endfunction
endclass