`ifndef MH_AXI_DRIVER_AR_SV
    `define MH_AXI_DRIVER_AR_SV

    /*
     * AR driver converts each sequencer item into ARID/ARADDR/ARLEN/ARSIZE/
     * ARBURST. It holds ARVALID and the payload until an ACLK edge with
     * ARREADY high (the ARVALID/ARREADY acceptance), then deasserts them.
     */
    class mh_axi_driver_ar#(int unsigned ADDR_WIDTH = 32 , int unsigned ID_WIDTH = 4) extends mh_axi_driver#(.ITEM_TYPE(mh_axi_item_base_ar));
       typedef virtual mh_axi_ar_intf #(
            .ADDR_WIDTH(ADDR_WIDTH),
            .ID_WIDTH(ID_WIDTH)
        ) ar_vif_t;
        // vif handle
        ar_vif_t vif;


        `uvm_component_param_utils(mh_axi_driver_ar#(ADDR_WIDTH , ID_WIDTH))
        function new(string name = "" , uvm_component parent = null);
            super.new(name , parent);

        endfunction

        virtual task drive_transaction(mh_axi_item_base_ar item);
            mh_axi_agent_config_ar#(ADDR_WIDTH , ID_WIDTH)child;
            if($cast(child , agent_config))begin
                vif = child.get_vif();
            end
            // start bin level activity
            `uvm_info("DEBUG" , $sformatf("Driving transaction: %0s" , item.convert2string()) , UVM_LOW)
            @(posedge vif.aclk);
            vif.arvalid <= 1 ;
            vif.arid    <= item.tr_id;
            vif.araddr  <= item.st_addr;
            vif.arlen   <= item.tr_len;
            vif.arsize  <= item.beat_size;
            vif.arburst <= item.burst_type;
            @(posedge vif.aclk);
            while (vif.arready !== 1) begin
                @(posedge vif.aclk);
            end
            // end of the ar channel trasnaction
            vif.arvalid <= 0;
            vif.arid    <= 0;
            vif.araddr  <= 0;
            vif.arlen   <= 0;
            vif.arsize  <= 0;
            vif.arburst <= 0;
        endtask

        virtual function void init_vif();
            mh_axi_agent_config_ar#(ADDR_WIDTH , ID_WIDTH)child;
            if($cast(child , agent_config))begin
                vif = child.get_vif();
            end
            vif.arvalid <= 0;
            vif.arid    <= 0;
            vif.araddr  <= 0;
            vif.arlen   <= 0;
            vif.arsize  <= 0;
            vif.arburst <= 0;
        endfunction

    endclass

`endif