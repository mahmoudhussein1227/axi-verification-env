`ifndef MH_AXI_AGENT_R_SV
    `define MH_AXI_AGENT_R_SV

    /*
     * The R agent specializes the common agent for read-data response and
     * backpressure items. Factory overrides select the R components;
     * connect_phase fetches the R virtual interface and stores it in the
     * shared config used by the driver and monitor.
     */
    class mh_axi_agent_r#(int unsigned DATA_WIDTH =32  , int unsigned ID_WIDTH = 4) extends mh_axi_agent#(.ITEM_DRV(mh_axi_item_drv_r) ,.ITEM_MON(mh_axi_item_mon_r) );
        
        typedef virtual mh_axi_r_intf#(
            .DATA_WIDTH(DATA_WIDTH),
            .ID_WIDTH(ID_WIDTH)
        ) r_vif_t;
        //vif handle
        r_vif_t vif;
        
        `uvm_component_param_utils(mh_axi_agent_r#(DATA_WIDTH , ID_WIDTH))

        function new(string name = "" , uvm_component parent = null);
            super.new(name , parent);
            // override to the agent components
            
            mh_axi_agent_config::type_id::set_inst_override(mh_axi_agent_config_r#(DATA_WIDTH , ID_WIDTH)::get_type() , "agent_config" , this);
            mh_axi_sequencer_base#(mh_axi_item_drv_r)::type_id::set_inst_override(mh_axi_sequencer_r#(DATA_WIDTH, ID_WIDTH)::get_type() , "sequencer" , this);
            mh_axi_driver#(mh_axi_item_drv_r)::type_id::set_inst_override(mh_axi_driver_r#(DATA_WIDTH , ID_WIDTH)::get_type() , "driver" , this);
            mh_axi_monitor#(mh_axi_item_mon_r)::type_id::set_inst_override(mh_axi_monitor_r#(DATA_WIDTH , ID_WIDTH)::get_type() , "monitor" , this);
            mh_axi_coverage#(mh_axi_item_mon_r)::type_id::set_inst_override(mh_axi_coverage_r#(DATA_WIDTH, ID_WIDTH)::get_type() , "coverage" , this);
            
        endfunction

        virtual function void connect_phase(uvm_phase phase);
            mh_axi_agent_config_r#(DATA_WIDTH , ID_WIDTH) child;

            super.connect_phase(phase);
            if (!uvm_resource_db#(r_vif_t)::read_by_type("ANY::*", vif, this)) begin
                `uvm_fatal("W_VIF", "No R-channel virtual interface was set in the resource database")
            end
            if (!$cast(child, agent_config)) begin
                `uvm_fatal("W_CONFIG", "R-channel agent configuration has the wrong type")
            end
            child.set_vif(vif);
        endfunction

    endclass

`endif