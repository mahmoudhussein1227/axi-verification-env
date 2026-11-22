`ifndef MH_AXI_ITEM_BASE_R_SV
    `define MH_AXI_ITEM_BASE_R_SV

    // Read-data transaction base: monitor subclasses populate beat data and status.
    class mh_axi_item_base_r extends mh_axi_item_base;
        `uvm_object_utils(mh_axi_item_base_r)
        function new(string name = "");
            super.new(name);
        endfunction

        virtual function string convert2string();
           
        endfunction

    endclass

`endif