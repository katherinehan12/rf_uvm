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
        rf_seq seq1 = rf_seq::type_id::create("seq1");
        rf_corner_seq seq2 = rf_corner_seq::type_id::create("seq2");
        phase.raise_objection(this);
        seq1.num_items = 500;
        seq1.start(env.agent.sequencer);
        seq2.start(env.agent.sequencer);
        #100ns;
        phase.drop_objection(this);
    endtask
endclass