class rf_driver extends uvm_driver #(rf_item);
    `uvm_component_utils(rf_driver)

    virtual rf_interface vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase); // Find the if that tb_top stored
        super.build_phase(phase);

        // Check if the virtual interface name is vif in the lookup table
        if(!uvm_config_db#(virtual rf_interface)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "virtual interface not found for rf_driver")
    endfunction

    task run_phase(uvm_phase phase);
        rf_item item;
        init_pins();
        forever begin
            seq_item_port.get_next_item(item); // Ask for next sequence
            drive_item(item); // Apply the sequence inputs
            seq_item_port.item_done();
        end
    endtask

    task init_pins();
        vif.drv_cb.reset_pi          <= 0;
        vif.drv_cb.clk_en_pi         <= 0;
        vif.drv_cb.rs_pi             <= 0;
        vif.drv_cb.rt_pi             <= 0;
        vif.drv_cb.rd_pi             <= 0;
        vif.drv_cb.rd_result_data_pi <= 0;
        vif.drv_cb.write_rd_pi       <= 0;
        vif.drv_cb.movi_lower_pi     <= 0;
        vif.drv_cb.movi_higher_pi    <= 0;
        vif.drv_cb.imm_pi            <= 0;
        vif.drv_cb.carry_pi          <= 0;
        vif.drv_cb.borrow_pi         <= 0;
    endtask

    task drive_item(rf_item item);
        vif.drv_cb.reset_pi          <= item.reset;
        vif.drv_cb.clk_en_pi         <= item.clk_en;
        vif.drv_cb.rs_pi             <= item.rs;
        vif.drv_cb.rt_pi             <= item.rt;
        vif.drv_cb.rd_pi             <= item.rd;
        vif.drv_cb.rd_result_data_pi <= item.rd_result_data;
        vif.drv_cb.write_rd_pi       <= item.write_rd;
        vif.drv_cb.movi_lower_pi     <= item.movi_lower;
        vif.drv_cb.movi_higher_pi    <= item.movi_higher;
        vif.drv_cb.imm_pi            <= item.imm;
        vif.drv_cb.carry_pi          <= item.carry;
        vif.drv_cb.borrow_pi         <= item.borrow;
        @(vif.drv_cb); // Wait one clock cycle
    endtask
endclass