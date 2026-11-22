`ifndef MH_AXI_TEST_RD_DATA_SV
    `define MH_AXI_TEST_RD_DATA_SV

    /* Select the directed write-then-read virtual sequence instead of the
     * randomized base traffic to verify modeled and DUT read payloads. */
    class mh_axi_test_rd_data extends mh_axi_test_base;
        `uvm_component_utils(mh_axi_test_rd_data)

        function new(string name = "", uvm_component parent = null);
            super.new(name, parent);
            num_bursts = 1;
        endfunction

        virtual task run_phase(uvm_phase phase);
            mh_axi_sequence_rd_data_vseq#(ADDR_WIDTH, ID_WIDTH, DATA_WIDTH) rd_data_vseq;

            phase.raise_objection(this);
            rd_data_vseq = mh_axi_sequence_rd_data_vseq#(ADDR_WIDTH, ID_WIDTH, DATA_WIDTH)::type_id::create(
                "rd_data_vseq");
            rd_data_vseq.num_bursts = num_bursts;
            rd_data_vseq.start(env.virtual_sequencer);
            phase.drop_objection(this);
        endtask
    endclass

`endif
