`ifndef MH_AXI_SEQUENCER_AW_SV
    `define MH_AXI_SEQUENCER_AW_SV

    /*
     * AW sequencer is the typed request path between write-address sequences
     * and the AW driver: each sequence item carries the address-channel
     * fields that the driver presents until AWVALID/AWREADY.
     */
    class mh_axi_sequencer_aw#(int unsigned ADDR_WIDTH = 32 , int unsigned ID_WIDTH = 4) extends mh_axi_sequencer_base#(.ITEM_DRV(mh_axi_item_base_aw#(ADDR_WIDTH , ID_WIDTH)));
        `uvm_component_param_utils(mh_axi_sequencer_aw#(ADDR_WIDTH , ID_WIDTH))
        function new(string name = "" , uvm_component parent);
            super.new(name , parent);
        endfunction
    endclass

`endif