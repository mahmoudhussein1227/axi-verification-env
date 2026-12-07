`ifndef MH_AXI_COVERAGE_W_SV
    `define MH_AXI_COVERAGE_W_SV

    /* Observe write strobe masks and inter-beat spacing. A second covergroup
     * classifies active data bytes as all ones, all zeros, or mixed/other. */
    class mh_axi_coverage_w#(int unsigned DATA_WIDTH = 32) extends mh_axi_coverage#(.ITEM_TYPE(mh_axi_item_mon_w))implements mh_axi_reset_handler;
        typedef virtual mh_axi_w_intf #(
            .DATA_WIDTH(DATA_WIDTH)
        ) w_vif_t;
        // vif handel
        w_vif_t vif;
        covergroup cover_item with function sample(mh_axi_item_mon_w item);
            option.per_instance = 1; 
            lanes : coverpoint item.lanes {
                bins value[] = {[0 : (2**(DATA_WIDTH/8)) - 1]};
            }

            beats_gap : coverpoint item.prev_item_delay {
                bins back2back = {0};
                bins gap = default;
            }
        endgroup

        covergroup cover_data with function sample(bit[1:0] value);
            option.per_instance = 1;
            data_value : coverpoint value {
                bins all_ones  = {2'b11}; 
                bins all_zeros = {2'b01};
                bins other     = {2'b00};
            }
        endgroup

        `uvm_component_utils(mh_axi_coverage_w)
        function new(string name = "" , uvm_component parent = null);
            super.new(name , parent);
            cover_item = new();
            cover_data = new();
            //cover_reset = new();

        endfunction

        virtual function void write_in(mh_axi_item_mon_w item);
            // Classify only strobed bytes so inactive lanes do not skew the
            // data-pattern sample; a transfer with no active lanes adds none.
            int unsigned ones_counter;
            int unsigned zeros_counter;
            int unsigned active_lane_count;

            ones_counter = 0;
            zeros_counter = 0;
            active_lane_count = 0;
            foreach (item.data[i]) begin
                if (item.lanes[i]) begin
                    active_lane_count++;
                    if (item.data[i] == 8'hff) begin
                        ones_counter++;
                    end
                    else if (item.data[i] == 8'h00) begin
                        zeros_counter++;
                    end
                end
            end

            if (active_lane_count > 0) begin
                if (ones_counter == active_lane_count) begin
                    cover_data.sample(2'b11);
                end
                else if (zeros_counter == active_lane_count) begin
                    cover_data.sample(2'b01);
                end
                else begin
                    cover_data.sample(2'b00);
                end
            end

            // sample the item
            cover_item.sample(item);

        endfunction

        virtual function void handle_reset(uvm_phase phase);
            bit valid;
            mh_axi_agent_config_w#(DATA_WIDTH) child;
            if(!$cast(child, agent_config))begin
                `uvm_fatal("W_CONFIG" , "W-channel agent configuration has the wrong type")
            end
            vif = child.get_vif();
            valid = vif.wvalid;
            `uvm_info("DEBUG" , $sformatf("the wvalid signal is %0b upon the reset" , valid) , UVM_LOW)
            cover_reset.sample(valid);
        endfunction
    endclass

`endif