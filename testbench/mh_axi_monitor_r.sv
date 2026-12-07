`ifndef MH_AXI_MONITOR_R_SV
    `define MH_AXI_MONITOR_R_SV

    /*
     * R monitor observes each response cycle: accepted RVALID/RREADY beats
     * are published with ID, response, RLAST, and data bytes; a stalled
     * RVALID beat is marked busy and also reported so analysis subscribers
     * can check RLAST stability separately from completed data transfers.
     */
    class mh_axi_monitor_r#(int unsigned DATA_WIDTH = 32 , int unsigned ID_WIDTH = 4) extends mh_axi_monitor#(mh_axi_item_mon_r);
        // vif handle
        typedef virtual mh_axi_r_intf #(
            .DATA_WIDTH(DATA_WIDTH),
            .ID_WIDTH(ID_WIDTH)
        )r_vif_t;
        r_vif_t vif;
        
        `uvm_component_param_utils(mh_axi_monitor_r#(DATA_WIDTH , ID_WIDTH))
        function new(string name = "" , uvm_component parent = null);
            super.new(name , parent);
        endfunction

        virtual task collect_transaction(mh_axi_item_mon_r item);
            mh_axi_agent_config_r#(DATA_WIDTH , ID_WIDTH)child;
            if($cast(child , agent_config))begin
                vif = child.get_vif();
            end

            
            @(posedge vif.aclk);
            if(vif.rready === 1 && vif.rvalid === 1)begin
                item.tr_id = vif.rid;
                item.rd_resp = response_e'(vif.rresp);
                item.rlast = vif.rlast;
                item.busy = 0;
                for(int i = 0 ; i < DATA_WIDTH/8 ; i++)begin
                    item.data.push_back(vif.rdata[i*8 +: 8]);
                end
                output_port.write(item);
                `uvm_info("R_MONITOR", $sformatf("%0s", item.convert2string()), UVM_LOW)

            end
            else if(vif.rvalid === 1 && vif.rready !== 1)begin
                item.busy = 1;
                item.tr_id = vif.rid;
                item.rd_resp = response_e'(vif.rresp);
                item.rlast = vif.rlast;
                output_port.write(item);
                @(posedge vif.rready);
            end
            
           

        endtask

    endclass
`endif