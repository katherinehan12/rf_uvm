class rf_seq extends uvm_sequence #(rf_item);
    `uvm_object_utils(rf_seq)

    function new(string name = "rf_seq");
        super.new(name);
    endfunction

    int unsigned num_items = 30;
    task body();
        rf_item item;
        item = rf_item::type_id::create("item");
        start_item(item); // Ask the sequencer for a turn
        if(!item.randomize() with {reset == 1; clk_en == 1;})
            `uvm_error("RAND", "randomize failed")
        finish_item(item); // Hand to driver

        repeat (num_items) begin
            item = rf_item::type_id::create("item");
            start_item(item);
            if(!item.randomize())
                `uvm_error("RAND", "randomize failed")
            finish_item(item);
        end

        item = rf_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with { reset == 0; clk_en == 0; write_rd == 0; })
            `uvm_error("RAND", "randomize failed")
        finish_item(item);
    endtask
endclass