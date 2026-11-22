`ifndef MH_AXI_SEQUENCER_AR_SV
    `define MH_AXI_SEQUENCER_AR_SV
    /*
     * AR sequencer types read-address requests from AR sequences and hands
     * them to the AR driver through the standard UVM item handshake. Width
     * accessors expose the configured address and ID sizes to sequences.
     */
    class mh_axi_sequencer_ar#(int unsigned ADDR_WIDTH = 32 , int unsigned ID_WIDTH = 4) extends mh_axi_sequencer_base#(mh_axi_item_base_ar);
        `uvm_component_param_utils(mh_axi_sequencer_ar#(ADDR_WIDTH , ID_WIDTH))
        function new(string name = "" , uvm_component parent = null);
            super.new(name , parent);
        endfunction

        virtual function int unsigned get_addr_width();
            return ADDR_WIDTH;
        endfunction

        virtual function int unsigned get_id_width();
            return ID_WIDTH;
        endfunction

    endclass
`endif