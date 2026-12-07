`ifndef MH_AXI_SEQUENCE_BASE_VSEQ_SV
    `define MH_AXI_SEQUENCE_BASE_VSEQ_SV

    /*
     * Coordinate channel-level stimulus through the virtual sequencer. Each
     * iteration runs write address/data alongside B handling and read
     * address/data alongside R handling, allowing the two directions to overlap.
     */
    class mh_axi_sequence_base_vseq#(
        int unsigned ADDR_WIDTH = 32,
        int unsigned ID_WIDTH = 4,
        int unsigned DATA_WIDTH = 32,
        int unsigned MEM_DEPTH = 1024
    ) extends uvm_sequence;
        typedef mh_axi_virtual_sequencer#(ADDR_WIDTH, ID_WIDTH, DATA_WIDTH) virtual_sequencer_t;
        int unsigned num_bursts;
        `uvm_declare_p_sequencer(virtual_sequencer_t)
        `uvm_object_param_utils(
            mh_axi_sequence_base_vseq#(ADDR_WIDTH, ID_WIDTH, DATA_WIDTH, MEM_DEPTH)
        )

        function new(string name = "");
            super.new(name);
            num_bursts = 1;
        endfunction

        virtual task body();
            mh_axi_sequence_base_aw#(ADDR_WIDTH, ID_WIDTH) sequence_aw;
            mh_axi_sequence_base_w#(DATA_WIDTH) sequence_w;
            mh_axi_sequence_base_b sequence_b;
            mh_axi_sequence_base_ar sequence_ar;
            mh_axi_sequence_base_r sequence_r;

            `uvm_info("DEBUG", "START OF THE TEST", UVM_LOW)
            #100;
            for (int unsigned burst_index = 0; burst_index < num_bursts; burst_index++) begin
                // AW precedes its W sequence on the same thread; the B responder
                // runs concurrently. Read address and response sides are paired likewise.
                fork
                    begin
                        sequence_aw = mh_axi_sequence_base_aw#(ADDR_WIDTH, ID_WIDTH)::type_id::create(
                            $sformatf("sequence_aw_%0d", burst_index));
                        sequence_aw.mem_depth = MEM_DEPTH;
                        sequence_aw.start(p_sequencer.aw_sequencer);
                    end
                    begin
                        sequence_w = mh_axi_sequence_base_w#(DATA_WIDTH)::type_id::create(
                            $sformatf("sequence_w_%0d", burst_index));
                        sequence_w.start(p_sequencer.w_sequencer);
                    end
                    begin
                        sequence_b = mh_axi_sequence_base_b::type_id::create(
                            $sformatf("sequence_b_%0d", burst_index));
                        sequence_b.start(p_sequencer.b_sequencer);
                    end
                    begin
                        sequence_ar = mh_axi_sequence_base_ar::type_id::create(
                            $sformatf("sequence_ar_%0d", burst_index));
                        sequence_ar.mem_depth = MEM_DEPTH;
                        sequence_ar.start(p_sequencer.ar_sequencer);
                    end
                    begin
                        sequence_r = mh_axi_sequence_base_r::type_id::create(
                            $sformatf("sequence_r_%0d", burst_index));
                        sequence_r.start(p_sequencer.r_sequencer);
                    end
                join
            end

            #100;
            `uvm_info("DEBUG", "END OF THE TEST", UVM_LOW)
        endtask
    endclass

`endif
