`ifndef MH_AXI_SEQUENCE_INJECT_ERR_AW_SV
    `define MH_AXI_SEQUENCE_INJECT_ERR_AW_SV

    /* Start at the final word with a two-beat full-word burst, varying between
     * INCR and WRAP so the model exercises both boundary-checking rules. */
    class mh_axi_sequence_inject_err_aw#(int unsigned ADDR_WIDTH = 32 , int unsigned ID_WIDTH = 4) extends mh_axi_sequence_base_aw#(ADDR_WIDTH , ID_WIDTH);
        `uvm_object_param_utils(mh_axi_sequence_inject_err_aw#(ADDR_WIDTH ,ID_WIDTH ))
        function new (string name = "");
            super.new(name);
        endfunction

        virtual task body();
            mh_axi_item_base_aw#(ADDR_WIDTH , ID_WIDTH) item;
            `uvm_do_with(item , {
                st_addr == 4 * (mem_depth - 1);
                tr_len == 1;
                beat_size == 2;
                burst_type inside {INCR, WRAP};
            })
        endtask
    endclass

`endif