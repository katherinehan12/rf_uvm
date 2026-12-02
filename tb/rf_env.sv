class rf_env extends uvm_env;
    `uvm_component_utils(rf_env)
    rf_agent agent;
    rf_scoreboard scoreboard;
    rf_coverage coverage;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent = rf_agent::type_id::create("agent", this);
        scoreboard = rf_scoreboard::type_id::create("scoreboard", this);
        coverage = rf_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        agent.monitor.ap.connect(scoreboard.item_export);
        agent.monitor.ap.connect(coverage.analysis_export);
    endfunction
endclass