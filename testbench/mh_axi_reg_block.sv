`ifndef MH_AXI_REG_BLOCK_SV
    `define MH_AXI_REG_BLOCK_SV

/*
 * This minimal UVM register block exposes one read/write memory starting
 * at address zero. Its configured width and depth form the legal address
 * range used by the reference model.
 */
    class mh_axi_reg_block extends uvm_reg_block;
        mh_axi_mem AXI_MEM;
        int unsigned mem_width = 32;
        `uvm_object_utils(mh_axi_reg_block)
        function new (string name  = "");
            super.new(.name(name), 
                      .has_coverage(UVM_NO_COVERAGE)
                    );
            void'(uvm_resource_db#(int unsigned)::read_by_name("ANY::*" , "mem_width" , mem_width ,this));
        endfunction

        virtual function void build ();
            // Use bus-width bytes per address-map unit and little-endian layout,
            // then place the entire memory in the default map at offset zero.
            default_map = create_map(.name("axi_map"),
                                     .base_addr(0),
                                     .n_bytes(mem_width/8),
                                     .endian(UVM_LITTLE_ENDIAN)
                                     );

            AXI_MEM = mh_axi_mem::type_id::create("AXI_MEM");
            AXI_MEM.configure(.parent(this));

            default_map.add_mem(.mem(AXI_MEM),
                                .offset(0),
                                .rights("RW")
                               );
                
        endfunction
    endclass

`endif