`ifndef MH_AXI_SEQUENCER_B_SV
    `define MH_AXI_SEQUENCER_B_SV


    /*
     * B sequencer carries response-ready policy items from B-channel
     * sequences to the B driver, which applies READY behavior while the
     * interface presents a response.
     */
    class mh_axi_sequencer_b extends mh_axi_sequencer_base#(.ITEM_DRV(mh_axi_item_drv_b));
        `uvm_component_utils(mh_axi_sequencer_b)
        
        function new(string name = "" , uvm_component parent = null);
            super.new(name , parent);
        endfunction

    endclass

`endif