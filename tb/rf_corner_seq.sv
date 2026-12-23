class rf_corner_seq extends uvm_sequence #(rf_item);
    `uvm_object_utils(rf_corner_seq)

    function new(string name = "rf_corner_seq");
        super.new(name);
    endfunction

    task body();
        rf_item item;

        // Reset while the clock enable is off: R1 says reset wins
        repeat (3) begin
            item = rf_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with { reset == 1; clk_en == 0; })
                `uvm_error("RAND", "randomize failed")
            finish_item(item);
        end

        // MOVIH into $0 right after a reset, while its lower byte is still 00
        item = rf_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with {reset == 0; clk_en == 1; write_rd == 1; movi_higher == 1; movi_lower == 0; rd == 0; })
            `uvm_error("RAND", "randomize failed")
        finish_item(item);

        // Illegal movi combinations (R8, R9): switch the legality rules off
        repeat (100) begin
            item = rf_item::type_id::create("item");
            start_item(item);
            item.c_legal.constraint_mode(0);
            if (!item.randomize() with { reset == 0; clk_en == 1; movi_lower || movi_higher; })
                `uvm_error("RAND", "randomize failed")
            finish_item(item);
        end

        // Both movi bits WITH a write: R8 says movi_lower wins
        repeat (5) begin
            item = rf_item::type_id::create("item");
            start_item(item);
            item.c_legal.constraint_mode(0);
            if (!item.randomize() with { reset == 0; clk_en == 1; write_rd == 1; movi_lower == 1; movi_higher == 1; })
                `uvm_error("RAND", "randomize failed")
            finish_item(item);
        end

        // A movi bit WITHOUT a write: R9 says nothing changes
        repeat (5) begin
            item = rf_item::type_id::create("item");
            start_item(item);
            item.c_legal.constraint_mode(0);
            if (!item.randomize() with { reset == 0; clk_en == 1; write_rd == 0; movi_lower || movi_higher; })
                `uvm_error("RAND", "randomize failed")
            finish_item(item);
        end

        repeat (10) write_then_readback(1,0); // MOVIL, then read rd
        repeat (10) write_then_readback(0,1); // MOVIH, then read rd
        repeat (5) write_then_readback(1,1); // Both set, MOVIL takes priority

        // Idle cycle
        item = rf_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with { reset == 0; clk_en == 0; write_rd == 0; })
            `uvm_error("RAND", "randomize failed")
        finish_item(item);
    endtask

    // Directed pair for checking a successful MOVI write
    task write_then_readback(bit lo, bit hi);
        rf_item item;
        bit [2:0] last_rd;

        item = rf_item::type_id::create("item");
        start_item(item);
        // Both set case
        if (lo && hi)
            item.c_legal.constraint_mode(0);
        if (!item.randomize() with {reset == 0; clk_en == 1; write_rd == 1; movi_lower == lo; movi_higher == hi;})
            `uvm_error("RAND", "randomize failed")
        finish_item(item);
        last_rd = item.rd;

        item = rf_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with {reset == 0; clk_en == 1; rs == last_rd || rt == last_rd;})
            `uvm_error("RAND", "randomize failed")
        finish_item(item);
    endtask
endclass