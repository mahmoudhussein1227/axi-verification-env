`ifndef MH_AXI_SEQUENCER_BASE_SV
    `define MH_AXI_SEQUENCER_BASE_SV

    /*
     * Common typed sequencer base for channel request items. Channel
     * sequences send items through the standard UVM sequencer/driver port;
     * pending_reads and get_tr_len_r() provide a shared hook for R-channel
     * coordination, implemented by the R sequencer.
     */
    class mh_axi_sequencer_base#(type ITEM_DRV = mh_axi_item_base) extends uvm_sequencer#(ITEM_DRV);
        uvm_tlm_fifo#(int unsigned) pending_reads;
        `uvm_component_param_utils(mh_axi_sequencer_base#(ITEM_DRV))
        function new(string name = "" , uvm_component parent);
            super.new(name , parent);
        endfunction

        virtual function logic [7:0] get_tr_len_r();
            `uvm_fatal("ALG_ISSUE" , "must be implemented in the R-channel sqr")
        endfunction
    endclass

`endif