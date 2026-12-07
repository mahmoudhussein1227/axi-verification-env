`ifndef MH_AXI_RESET_HANDLER_SV
    `define MH_AXI_RESET_HANDLER_SV

    interface class mh_axi_reset_handler;
        pure virtual function void handle_reset(uvm_phase phase);

    endclass

`endif