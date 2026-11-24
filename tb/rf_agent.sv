typedef uvm_sequencer #(rf_item) rf_sequencer;

class rf_agent extends uvm_agent;
    `uvm_component_utils(rf_agent)

    rf_driver driver;
    rf_sequencer sequencer;
    rf_monitor monitor;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase); // Creates its children
        super.build_phase(phase);
        driver = rf_driver::type_id::create("driver", this);
        sequencer = rf_sequencer::type_id::create("sequencer", this);
        monitor = rf_monitor::type_id::create("monitor", this);
    endfunction

    function void connect_phase(uvm_phase phase); // Wire the driver's seq_item_port to seq's seq_item_export
        driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction
endclass