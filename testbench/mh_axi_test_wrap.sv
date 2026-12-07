`ifndef MH_AXI_TEST_WRAP_SV
    `define MH_AXI_TEST_WRAP_SV

    
    class mh_axi_test_wrap extends mh_axi_test_base;
        `uvm_component_utils(mh_axi_test_wrap)

        function new(string name = "", uvm_component parent = null);
            super.new(name, parent);
            num_bursts = 30;
            mh_axi_sequence_base_ar::type_id::set_type_override(
                mh_axi_sequence_wrap_ar::get_type()
            );
            mh_axi_sequence_base_aw#(ADDR_WIDTH, ID_WIDTH)::type_id::set_type_override(
                mh_axi_sequence_wrap_aw#(ADDR_WIDTH, ID_WIDTH)::get_type()
            );
        endfunction
    endclass

`endif
