`ifndef MH_AXI_SEQUENCE_BASE_AR
    `define MH_AXI_SEQUENCE_BASE_AR

    /* Generate one legal-by-address-range AR request with randomized ID,
     * length, size, and supported burst type for the read-address agent. */
    class mh_axi_sequence_base_ar extends uvm_sequence#(mh_axi_item_base_ar);
        `uvm_declare_p_sequencer(mh_axi_sequencer_ar)
        int unsigned mem_depth;

        `uvm_object_utils(mh_axi_sequence_base_ar)
        function new (string name = "");
            super.new(name);
            mem_depth = 1024;
        endfunction


        virtual task body();
            mh_axi_item_base_ar item;
            item = mh_axi_item_base_ar::type_id::create("item");
            start_item(item);
            item.active_addr_width = p_sequencer.get_addr_width();
            item.active_id_width   = p_sequencer.get_id_width();
            if(!item.randomize() with {
                st_addr inside {[0 : 4*(mem_depth-1)]};
                burst_type inside {FIXED, INCR, WRAP};
            }) begin
                `uvm_fatal("ALG_ISSUE" , "failed to randomize the ar item")
            end
            finish_item(item);
        endtask

    endclass

`endif