`ifndef MH_AXI_MONITOR_AR
    `define MH_AXI_MONITOR_AR

    /*
     * AR monitor samples the request payload only on ARVALID/ARREADY. It
     * publishes the transaction and separately broadcasts its length and ID
     * so connected analysis subscribers (including the R-side sequencer)
     * can coordinate expected response work with accepted read requests.
     */
    class mh_axi_monitor_ar#(int unsigned ADDR_WIDTH = 32 , int unsigned ID_WIDTH = 4) extends mh_axi_monitor#(mh_axi_item_base_ar);
         typedef virtual mh_axi_ar_intf #(
            .ADDR_WIDTH(ADDR_WIDTH),
            .ID_WIDTH(ID_WIDTH)
        ) ar_vif_t;

        ar_vif_t vif;

        // port to pass tr_len info the write data ch
        uvm_analysis_port#(logic [7:0]) tr_len_port;

        uvm_analysis_port#(int unsigned) port_out_id;

        `uvm_component_param_utils(mh_axi_monitor_ar#(ADDR_WIDTH , ID_WIDTH))
        function new(string name = "" , uvm_component parent = null);
            super.new(name , parent);
            tr_len_port = new("tr_len_port", this);
            port_out_id = new("port_out_id" , this);
        endfunction

        virtual task collect_transaction(mh_axi_item_base_ar item);
            mh_axi_agent_config_ar#(ADDR_WIDTH , ID_WIDTH) child;
            if (!$cast(child, agent_config)) begin
                `uvm_fatal("ar_CONFIG", "ar-channel agent configuration has the wrong type")
            end
            vif = child.get_vif();

            do begin
                @(posedge vif.aclk);
            end while (vif.arvalid !== 1'b1 || vif.arready !== 1'b1);

            item.tr_id      = vif.arid;
            item.st_addr    = vif.araddr;
            item.tr_len     = vif.arlen;
            item.beat_size  = vif.arsize;
            item.burst_type = mh_axi_burst_type_e'(vif.arburst);
            output_port.write(item);
            tr_len_port.write(item.tr_len);  
            //beat_size_port.write(item.beat_size);  
            port_out_id.write(item.tr_id);          
            `uvm_info("DEBUG", $sformatf("item_collected -> %0s" , item.convert2string()) , UVM_LOW)
            // and send it to the analysis port
            @(posedge vif.aclk);
        endtask

    endclass

`endif