`ifndef MH_AXI_DRIVER_R_SV
    `define MH_AXI_DRIVER_R_SV
    /*
     * R driver supplies receiver-side backpressure for the response stream.
     * It waits for RVALID, uses item busy timing to lower RREADY when
     * requested, and follows the transfer through RLAST. The R monitor
     * independently publishes accepted response beats to analysis ports.
     */
    class mh_axi_driver_r#(int unsigned DATA_WIDTH = 32 , int unsigned ID_WIDTH = 4) extends mh_axi_driver#(mh_axi_item_drv_r);
        // vif handle 
        typedef virtual mh_axi_r_intf #(
            .DATA_WIDTH(DATA_WIDTH),
            .ID_WIDTH(ID_WIDTH)
        )r_vif_t;
        r_vif_t vif;
        `uvm_component_param_utils(mh_axi_driver_r#(DATA_WIDTH , ID_WIDTH))
        function new(string name = "" , uvm_component parent = null);
            super.new(name , parent);
        endfunction

        virtual task drive_transaction(mh_axi_item_drv_r item);
            mh_axi_agent_config_r#(DATA_WIDTH , ID_WIDTH)child;
            if($cast(child , agent_config))begin
                vif = child.get_vif();
            end
            // start bin level activity
            `uvm_info("DEBUG" , $sformatf("R CH Driving transaction: %0s" , item.convert2string()) , UVM_LOW)
            if(vif.rvalid !== 1)begin
                @(posedge vif.rvalid);
            end
            //@(posedge vif.aclk);
            if (vif.rlast === 1) begin
                @(posedge vif.aclk);
            end
            else begin
                //vif.rready <= 1;
                if(item.busy == 1)begin
                    for(int i =0 ; i< item.busy_pos ; i++)begin
                        @(posedge vif.aclk);
                    end

                    vif.rready <= 0;

                    for (int i=0; i<item.busy_period; i++) begin
                        @(posedge vif.aclk);
                    end
                    vif.rready <= 1;
                    @(posedge vif.aclk);
                end

                @(posedge vif.rlast);
                @(posedge vif.aclk);

            end
            
        endtask

        virtual function void init_vif();
            mh_axi_agent_config_r#(DATA_WIDTH , ID_WIDTH)child;
            if($cast(child , agent_config))begin
                vif = child.get_vif();
            end
            vif.rready <= 1;
        endfunction


    endclass
`endif