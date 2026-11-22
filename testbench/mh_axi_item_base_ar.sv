`ifndef MH_AXI_ITEM_BASE_AR_SV
    `define MH_AXI_ITEM_BASE_AR_SV

    // Read-address transaction: captures the ID and burst description for an AR transfer.
    class mh_axi_item_base_ar extends mh_axi_item_base;
        
        // tr_id identifies the request; st_addr is the first address.
        // tr_len is beat count minus one, beat_size is log2(bytes/beat).
        rand logic [9:0]  tr_id;
        rand logic [63:0] st_addr;
        rand logic [7:0] tr_len;
        rand logic [2:0] beat_size;
        rand mh_axi_burst_type_e burst_type;

        int unsigned active_addr_width = 32;
        int unsigned active_id_width = 4;

        // Keep generated addresses aligned, limit beat width, and require valid
        // power-of-two WRAP lengths. Active-width fields prevent upper ID/address bits
        // from being used when the configured interface is narrower.
        constraint addr_size_d {
            soft st_addr[1:0] == 2'b00;
            soft beat_size inside {[0:2]};
            soft burst_type == WRAP -> tr_len inside{1,3,7,15};
        }

        constraint active_width {
            foreach (st_addr[i]) {
                if (i >= active_addr_width) {
                    st_addr[i] == 1'b0;
                }
            }
            foreach (tr_id[i]) {
                if (i >= active_id_width) {
                    tr_id[i] == 1'b0;
                }
            }
        }

        `uvm_object_utils(mh_axi_item_base_ar)

        function new(string name = "");
            super.new(name);
        endfunction

        virtual function string convert2string();
            string result;
            result = $sformatf("tr_id : %0x , st_addr : %0x , tr_len : %0d , beat_size : %0h , burst_type : %0s",
            tr_id , st_addr , tr_len , beat_size , burst_type.name());
            return result;
        endfunction
    endclass

`endif