`ifndef MH_AXI_ITEM_BASE_sV
    `define MH_AXI_ITEM_BASE_sV

    // Common sequence-item base for AXI transaction records.
    // Specialized AR/AW/W/R/B classes add channel-specific fields and constraints.
    class mh_axi_item_base extends uvm_sequence_item;
        `uvm_object_utils(mh_axi_item_base)
        function new(string name = "");
            super.new(name);
        endfunction
    endclass

`endif