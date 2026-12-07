`ifndef MH_AXI_SEQUENCE_R_SV
    `define MH_AXI_SEQUENCE_R_SV

    /* Wait for the AR monitor/sequencer handoff to announce an outstanding
     * read, then create an R-channel item with a legal busy interval. */
    class mh_axi_sequence_base_r extends uvm_sequence#(mh_axi_item_drv_r);
        `uvm_declare_p_sequencer(mh_axi_sequencer_base#(mh_axi_item_drv_r))

        `uvm_object_utils(mh_axi_sequence_base_r)
        function new (string name ="");
            super.new(name);
        endfunction

        virtual task body();
            int unsigned id;
            mh_axi_item_drv_r item;
            p_sequencer.pending_reads.get(id);
            `uvm_do_with(item , {
                busy_pos < p_sequencer.get_tr_len_r();
                (busy_pos + busy_period) < p_sequencer.get_tr_len_r();
                busy_period < p_sequencer.get_tr_len_r();
            });
           
        endtask

    endclass

`endif