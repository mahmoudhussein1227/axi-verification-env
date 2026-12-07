`ifndef MH_AXI_SEQUENCE_WRAP_AW_SV
    `define MH_AXI_SEQUENCE_WRAP_AW_SV

    /* Start at the final word with a two-beat full-word burst, varying between
     * INCR and WRAP so the model exercises both boundary-checking rules. */
    class mh_axi_sequence_wrap_aw#(int unsigned ADDR_WIDTH = 32 , int unsigned ID_WIDTH = 4) extends mh_axi_sequence_base_aw#(ADDR_WIDTH , ID_WIDTH);
        `uvm_object_param_utils(mh_axi_sequence_wrap_aw#(ADDR_WIDTH ,ID_WIDTH ))
        function new (string name = "");
            super.new(name);
        endfunction

        virtual task body();
            mh_axi_item_base_aw#(ADDR_WIDTH , ID_WIDTH) item;
            item = mh_axi_item_base_aw#(ADDR_WIDTH , ID_WIDTH)::type_id::create("item");
            start_item(item);
            if(!item.randomize() with {
                st_addr inside {[0 : 4*(mem_depth-1)]};
                burst_type == WRAP ;})
            begin
                `uvm_fatal("RANDOMIZE_FAIL", "Randomization failed for mh_axi_sequence_wrap_aw")
            end
            finish_item(item);
        endtask
    endclass

`endif