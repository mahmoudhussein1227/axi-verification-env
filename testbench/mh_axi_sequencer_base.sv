`ifndef MH_AXI_SEQUENCER_BASE_SV
    `define MH_AXI_SEQUENCER_BASE_SV

    /*
     * Common typed sequencer base for channel request items. Channel
     * sequences send items through the standard UVM sequencer/driver port;
     * pending_reads and get_tr_len_r() provide a shared hook for R-channel
     * coordination, implemented by the R sequencer.
     */
    class mh_axi_sequencer_base#(type ITEM_DRV = mh_axi_item_base) extends uvm_sequencer#(ITEM_DRV) implements mh_axi_reset_handler;
        uvm_tlm_fifo#(int unsigned) pending_reads;
        `uvm_component_param_utils(mh_axi_sequencer_base#(ITEM_DRV))
        function new(string name = "" , uvm_component parent);
            super.new(name , parent);
        endfunction

        virtual function logic [7:0] get_tr_len_r();
            `uvm_fatal("ALG_ISSUE" , "must be implemented in the R-channel sqr")
        endfunction

        virtual function void handle_reset(uvm_phase phase);
            int objections_count;
            stop_sequences();

            objections_count = uvm_test_done.get_objection_count(this);

            if(objections_count > 0) begin
                uvm_test_done.drop_objection(this, $sformatf("Dropping %0d objections at reset", objections_count), objections_count);
            end

            start_phase_sequence(phase);
        endfunction
    endclass

`endif