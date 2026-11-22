`ifndef MH_AXI_COVERAGE_R_SV
    `define MH_AXI_COVERAGE_R_SV

    /* Track successful/error response status and whether an observed R item
     * represents a busy (back-pressured) cycle. */
    class mh_axi_coverage_r extends mh_axi_coverage#(mh_axi_item_mon_r);
        covergroup cover_item with function sample(mh_axi_item_mon_r item);
            option.per_instance = 1;
            read_resp : coverpoint item.rd_resp{
                bins AXI_OKAY = {AXI_OK};
                bins AXI_ERR  = {AXI_ERR};
            } 
            busy : coverpoint item.busy{
                bins busy = {1};
                //bins free = {0};
            }
        endgroup
        `uvm_component_utils(mh_axi_coverage_r)
        function new (string name = "" , uvm_component parent = null);
            super.new(name , parent);
            cover_item = new();
        endfunction

        virtual function void write_in(mh_axi_item_mon_r item);
            cover_item.sample(item);
        endfunction
    endclass

`endif