`ifndef MH_AXI_VIRTUAL_SEQUENCER_SV
    `define MH_AXI_VIRTUAL_SEQUENCER_SV

    /*
     * The virtual sequencer holds handles to the independent AW, W, B, AR,
     * and R sequencers so a virtual sequence can coordinate traffic across
     * AXI's separate channel item streams. The environment connects these
     * handles during its UVM connect phase; channel handshakes remain in the
     * individual drivers and monitors.
     */
    class mh_axi_virtual_sequencer#(
        int unsigned ADDR_WIDTH = 32,
        int unsigned ID_WIDTH = 4,
        int unsigned DATA_WIDTH = 32
    ) extends uvm_sequencer#();
        mh_axi_sequencer_aw#(ADDR_WIDTH, ID_WIDTH) aw_sequencer;
        mh_axi_sequencer_w#(DATA_WIDTH) w_sequencer;
        mh_axi_sequencer_b b_sequencer;
        mh_axi_sequencer_ar#(ADDR_WIDTH, ID_WIDTH) ar_sequencer;
        mh_axi_sequencer_r#(DATA_WIDTH, ID_WIDTH) r_sequencer;

        `uvm_component_param_utils(mh_axi_virtual_sequencer#(ADDR_WIDTH, ID_WIDTH, DATA_WIDTH))

        function new(string name = "", uvm_component parent = null);
            super.new(name, parent);
        endfunction
    endclass

`endif
