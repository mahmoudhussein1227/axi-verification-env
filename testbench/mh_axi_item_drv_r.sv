`ifndef MH_AXI_ITEM_DRV_R_SV
    `define MH_AXI_ITEM_DRV_R_SV

    // Driver-side R transaction: models intermittent ready/busy back-pressure.
    class mh_axi_item_drv_r extends mh_axi_item_base_r;
        rand bit busy;
        rand int unsigned busy_period;
        rand int unsigned busy_pos;

        // Prefer mostly-ready responses, but occasionally create a bounded busy
        // interval; busy_period is zero when busy is disabled.
        constraint busy_def{
            soft busy dist {
                0:= 70,
                1:= 30
            };
            
            soft busy == 0 -> busy_period == 0;
            soft busy_period inside {[1:6]};
            soft busy_pos > 1;
            
        }

        `uvm_object_utils(mh_axi_item_drv_r)
        function new(string name = "" );
            super.new(name);
        endfunction

        virtual function string convert2string();
            string result;
            result = $sformatf("%0s , busy : %0b , busy_period : %0d , busy_pos : %0d " , super.convert2string() , busy , busy_period , busy_pos);
            return result;
        endfunction
    endclass

`endif