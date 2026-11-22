`ifndef MH_AXI_TEST_AW_ERR_SV
    `define MH_AXI_TEST_AW_ERR_SV

    /* Reuse the common test flow but override normal AW generation to exercise
     * write-burst boundary handling with a directed final-word request. */
    class mh_axi_test_aw_err extends mh_axi_test_base;
        `uvm_component_utils(mh_axi_test_aw_err)

        function new(string name = "", uvm_component parent = null);
            super.new(name, parent);
            num_bursts = 1;
            mh_axi_sequence_base_aw#(ADDR_WIDTH, ID_WIDTH)::type_id::set_type_override(
                mh_axi_sequence_inject_err_aw#(ADDR_WIDTH, ID_WIDTH)::get_type()
            );
        endfunction
    endclass

`endif