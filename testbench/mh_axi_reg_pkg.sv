`ifndef MH_AXI_REG_PKG_SV
    `define MH_AXI_REG_PKG_SV

    
    `include "uvm_macros.svh"

    /*
     * Keep the UVM memory abstraction and address map together: the model uses
     * this package to ask whether a burst address belongs to modeled storage.
     */
    package mh_axi_reg_pkg;
        import uvm_pkg::*;
        `include "mh_axi_mem.sv"
        `include "mh_axi_reg_block.sv"
    endpackage

`endif