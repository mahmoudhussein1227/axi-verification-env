`ifndef MH_AXI_TEST_BASE_SV
    `define MH_AXI_TEST_BASE_SV

    /*
     * Shared test fixture: instantiate the parameterized environment and run
     * the virtual sequence for the configured number of bursts. Derived tests
     * can change that count or substitute channel stimulus without rebuilding it.
     */
    class mh_axi_test_base extends uvm_test;
        localparam int unsigned ADDR_WIDTH = `MH_AXI_ADDR_WIDTH;
        localparam int unsigned ID_WIDTH = `MH_AXI_ID_WIDTH;
        localparam int unsigned MEM_DEPTH = `MH_AXI_MEM_DEPTH;
        localparam int unsigned DATA_WIDTH = `MH_AXI_DATA_WIDTH;
        // env handle
        mh_axi_env#(ADDR_WIDTH, ID_WIDTH, DATA_WIDTH) env;
        int unsigned num_bursts;

        `uvm_component_utils(mh_axi_test_base)
        function new (string name = "" , uvm_component parent = null);
            super.new(name , parent);
            num_bursts = 100;
        endfunction

        virtual function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            // build the env
            env = mh_axi_env#(ADDR_WIDTH, ID_WIDTH, DATA_WIDTH)::type_id::create("env" , this);

        endfunction

        virtual task run_phase(uvm_phase phase);
            mh_axi_sequence_base_vseq#(ADDR_WIDTH, ID_WIDTH, DATA_WIDTH, MEM_DEPTH) base_vseq;

            super.run_phase(phase);
            // Keep the UVM run phase alive until coordinated channel traffic finishes.
            phase.raise_objection(this);
            base_vseq = mh_axi_sequence_base_vseq#(
                ADDR_WIDTH, ID_WIDTH, DATA_WIDTH, MEM_DEPTH
            )::type_id::create("base_vseq");
            base_vseq.num_bursts = num_bursts;
            base_vseq.start(env.virtual_sequencer);
            phase.drop_objection(this);
        endtask
    endclass

`endif