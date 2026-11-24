class rf_monitor extends uvm_monitor;
    `uvm_component_utils(rf_monitor)

    virtual rf_interface vif;
    uvm_analysis_port #(rf_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual rf_interface)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "virtual interface not found for rf_monitor")
        ap = new ("ap", this);
    endfunction

    task run_phase(uvm_phase phase);
        rf_item item;
        forever begin
            @(vif.mon_cb); // Wait for a clock edge

            if (!$isunknown({vif.mon_cb.clk_en_pi, vif.mon_cb.reset_pi, vif.mon_cb.rs_pi, vif.mon_cb.rt_pi, vif.mon_cb.rd_pi,
                       vif.mon_cb.rd_result_data_pi, vif.mon_cb.write_rd_pi,
                       vif.mon_cb.movi_lower_pi, vif.mon_cb.movi_higher_pi,
                       vif.mon_cb.imm_pi, vif.mon_cb.carry_pi, vif.mon_cb.borrow_pi})) begin
                
                item = rf_item::type_id::create("mon_item");
                item.reset          = vif.mon_cb.reset_pi;
                item.clk_en         = vif.mon_cb.clk_en_pi;
                item.rs             = vif.mon_cb.rs_pi;
                item.rt             = vif.mon_cb.rt_pi;
                item.rd             = vif.mon_cb.rd_pi;
                item.rd_result_data = vif.mon_cb.rd_result_data_pi;
                item.write_rd       = vif.mon_cb.write_rd_pi;
                item.movi_lower     = vif.mon_cb.movi_lower_pi;
                item.movi_higher    = vif.mon_cb.movi_higher_pi;
                item.imm            = vif.mon_cb.imm_pi;
                item.carry          = vif.mon_cb.carry_pi;
                item.borrow         = vif.mon_cb.borrow_pi;

                item.rs_data        = vif.mon_cb.rs_data_po;
                item.rt_data        = vif.mon_cb.rt_data_po;
                item.rd_data        = vif.mon_cb.rd_data_po;
                item.carry_out      = vif.mon_cb.carry_po;
                item.borrow_out     = vif.mon_cb.borrow_po;

                `uvm_info("MON", item.convert2string(), UVM_MEDIUM)
                ap.write(item);
            end
        end
    endtask
endclass