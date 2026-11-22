`ifndef MH_AXI_AGENT_AR_SV
    `define MH_AXI_AGENT_AR_SV

    /*
     * The AR agent specializes the shared agent for read-address items and
     * the AR virtual interface. Factory overrides select the AR config,
     * sequencer, driver, and monitor; connect_phase obtains the interface
     * from the resource database and passes it through the config to them.
     */
    class mh_axi_agent_ar#(int unsigned ADDR_WIDTH = 32 , int unsigned ID_WIDTH = 4) extends mh_axi_agent#(.ITEM_DRV(mh_axi_item_base_ar) , .ITEM_MON(mh_axi_item_base_ar));
         typedef virtual mh_axi_ar_intf #(
            .ADDR_WIDTH(ADDR_WIDTH),
            .ID_WIDTH(ID_WIDTH)
        ) ar_vif_t;
        // vif handle
        ar_vif_t vif;

        `uvm_component_param_utils(mh_axi_agent_ar#(ADDR_WIDTH , ID_WIDTH))
        function new(string name = "" , uvm_component parent = null);
            super.new(name , parent);
            // override the agent components
            mh_axi_agent_config::type_id::set_inst_override(mh_axi_agent_config_ar#(ADDR_WIDTH , ID_WIDTH)::get_type() , "agent_config" ,this);
            mh_axi_sequencer_base#(mh_axi_item_base_ar)::type_id::set_inst_override(mh_axi_sequencer_ar#(ADDR_WIDTH , ID_WIDTH)::get_type() , "sequencer" , this);
            mh_axi_driver#(mh_axi_item_base_ar)::type_id::set_inst_override(mh_axi_driver_ar#(ADDR_WIDTH , ID_WIDTH)::get_type() , "driver" , this);
            mh_axi_monitor#(mh_axi_item_base_ar)::type_id::set_inst_override(mh_axi_monitor_ar#(ADDR_WIDTH , ID_WIDTH)::get_type() , "monitor" , this);
            mh_axi_coverage#(mh_axi_item_base_ar)::type_id::set_inst_override(mh_axi_coverage_ar#(ADDR_WIDTH , ID_WIDTH)::get_type() , "coverage" , this);

        endfunction

        virtual function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            if (!uvm_resource_db#(ar_vif_t)::read_by_type("ANY::*", vif, this)) begin
                `uvm_fatal("W_VIF", "No AR-channel virtual interface was set in the resource database")
            end
            begin
                mh_axi_agent_config_ar#(ADDR_WIDTH , ID_WIDTH) child;
                if($cast(child , agent_config))begin
                    child.set_vif(vif);
                end
            end
            
        endfunction
    endclass

`endif