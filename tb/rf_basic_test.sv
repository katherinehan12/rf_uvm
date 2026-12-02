class rf_basic_test extends uvm_test;
    `uvm_component_utils(rf_basic_test)
    rf_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = rf_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        rf_seq seq = rf_seq::type_id::create("seq");
        phase.raise_objection(this);
        seq.num_items = 500;
        seq.start(env.agent.sequencer);
        #100ns;
        phase.drop_objection(this);
    endtask
endclass