`ifndef MH_AXI_TEST_AR_ERR_SV
    `define MH_AXI_TEST_AR_ERR_SV

    /* Reuse the base environment and replace only its AR stimulus with the
     * boundary-crossing request, isolating read-address error handling. */
    class mh_axi_test_ar_err extends mh_axi_test_base;
        `uvm_component_utils(mh_axi_test_ar_err)

        function new(string name = "", uvm_component parent = null);
            super.new(name, parent);
            num_bursts = 1;
            mh_axi_sequence_base_ar::type_id::set_type_override(
                mh_axi_sequence_inject_err_ar::get_type()
            );
        endfunction
    endclass

`endif
