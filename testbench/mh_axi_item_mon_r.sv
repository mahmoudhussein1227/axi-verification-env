`ifndef MH_AXI_ITEM_MON_R_SV
    `define MH_AXI_ITEM_MON_R_SV

    // Monitor record for observed R beats: groups ID, response, data, and busy state.
    class mh_axi_item_mon_r extends mh_axi_item_base_r;
        int unsigned tr_id;
        response_e rd_resp;
        logic [7:0] data[$];
        bit busy;
        `uvm_object_utils(mh_axi_item_mon_r)
        function new(string name = "" );
            super.new(name);
        endfunction

        virtual function string convert2string();
           string result ;
           result = $sformatf("tr_id : %0d , beat_resp : %0s , data : %p , busy : %0b" , tr_id , rd_resp.name() , data , busy);
           return result;
        endfunction
    endclass

`endif