`ifndef MH_AXI_COVERAGE_R_SV
    `define MH_AXI_COVERAGE_R_SV

    /* Track successful/error response status and whether an observed R item
     * represents a busy (back-pressured) cycle. */
    class mh_axi_coverage_r#(int unsigned DATA_WIDTH = 32, int unsigned ID_WIDTH = 8) extends mh_axi_coverage#(mh_axi_item_mon_r) implements mh_axi_reset_handler;
        // vif handle 
        typedef virtual mh_axi_r_intf #(
            .DATA_WIDTH(DATA_WIDTH),
            .ID_WIDTH(ID_WIDTH)
        )r_vif_t;

        r_vif_t vif;
        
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
        `uvm_component_param_utils(mh_axi_coverage_r#(DATA_WIDTH, ID_WIDTH))
        function new (string name = "" , uvm_component parent = null);
            super.new(name , parent);
            cover_item = new();
            //cover_reset = new();
        endfunction

        virtual function void write_in(mh_axi_item_mon_r item);
            cover_item.sample(item);
        endfunction

        virtual function void handle_reset(uvm_phase phase);
            mh_axi_agent_config_r#(DATA_WIDTH, ID_WIDTH) child;
            if(!$cast(child, agent_config))begin
                `uvm_fatal("R_CONFIG" , "R-channel agent configuration has the wrong type")
            end
            vif = child.get_vif();
            cover_reset.sample(vif.rvalid);
        endfunction
    endclass

`endif