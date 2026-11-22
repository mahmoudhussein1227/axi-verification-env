`ifndef MH_AXI_SEQUENCE_INJECT_ERR_AR_SV
    `define MH_AXI_SEQUENCE_INJECT_ERR_AR_SV

    /* Deliberately place the final INCR read beat beyond the memory boundary;
     * the model should predict an error response for this otherwise shaped burst. */
    class mh_axi_sequence_inject_err_ar extends mh_axi_sequence_base_ar;
        `uvm_object_utils(mh_axi_sequence_inject_err_ar)

        function new(string name = "");
            super.new(name);
        endfunction

        virtual task body();
            mh_axi_item_base_ar item;
            item = mh_axi_item_base_ar::type_id::create("item");
            start_item(item);
            item.active_addr_width = p_sequencer.get_addr_width();
            item.active_id_width = p_sequencer.get_id_width();
            if (!item.randomize() with {
                st_addr == 4 * (mem_depth - 1);
                tr_len == 1;
                beat_size == 2;
                burst_type == INCR;
            }) begin
                `uvm_fatal("AR_ERR_SEQUENCE", "Failed to randomize the invalid AR transaction")
            end
            finish_item(item);
        endtask
    endclass

`endif
