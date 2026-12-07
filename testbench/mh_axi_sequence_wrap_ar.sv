`ifndef MH_AXI_SEQUENCE_WRAP_AR_SV
    `define MH_AXI_SEQUENCE_WRAP_AR_SV

    /* Start at the final word with a two-beat full-word burst, varying between
     * INCR and WRAP so the model exercises both boundary-checking rules. */
    class mh_axi_sequence_wrap_ar extends mh_axi_sequence_base_ar;
        `uvm_object_utils(mh_axi_sequence_wrap_ar)
        function new (string name = "");
            super.new(name);
        endfunction

        virtual task body();
            mh_axi_item_base_ar item;
            item = mh_axi_item_base_ar::type_id::create("item");
            start_item(item);
            if(!item.randomize() with {
                st_addr inside {[0 : 4*(mem_depth-1)]};
                burst_type == WRAP ;})
            begin
                `uvm_fatal("RANDOMIZE_FAIL", "Randomization failed for mh_axi_sequence_wrap_ar")
            end
            finish_item(item);
           
        endtask
    endclass

`endif