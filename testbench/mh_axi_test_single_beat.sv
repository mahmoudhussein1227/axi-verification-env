`ifndef MH_AXI_TEST_SINGLE_BEAT_SV
    `define MH_AXI_TEST_SINGLE_BEAT_SV

    /* Reuse the base virtual sequence with directed one-beat channel sequences. */
    class mh_axi_test_single_beat extends mh_axi_test_base;
        `uvm_component_utils(mh_axi_test_single_beat)

        function new(string name = "", uvm_component parent = null);
            super.new(name, parent);
            num_bursts = 1;

            mh_axi_sequence_base_aw#(ADDR_WIDTH, ID_WIDTH)::type_id::set_type_override(
                mh_axi_sequence_single_beat_aw#(ADDR_WIDTH, ID_WIDTH)::get_type()
            );
            mh_axi_sequence_base_w#(DATA_WIDTH)::type_id::set_type_override(
                mh_axi_sequence_single_beat_w#(DATA_WIDTH)::get_type()
            );
            mh_axi_sequence_base_ar::type_id::set_type_override(
                mh_axi_sequence_single_beat_ar::get_type()
            );
            mh_axi_sequence_base_r::type_id::set_type_override(
                mh_axi_sequence_single_beat_r::get_type()
            );
        endfunction
    endclass

`endif
