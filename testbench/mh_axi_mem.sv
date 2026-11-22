`ifndef MH_AXI_MEM_SV
    `define MH_AXI_MEM_SV

    // UVM memory model backing/registering the AXI memory contents.
    // Resource names allow the testbench to configure width and depth.
    class mh_axi_mem extends uvm_mem;

        `uvm_object_utils(mh_axi_mem)
        function new (string name  = "");
            super.new(.name(name),
                      .size(get_mem_depth()),
                      .n_bits(get_mem_width()),
                      .access("RW"),
                      .has_coverage(UVM_NO_COVERAGE)
                    );
        endfunction

        static function int unsigned get_mem_width();
            int unsigned value = 32;
            void'(uvm_resource_db#(int unsigned)::read_by_name("ANY::*", "mem_width", value, null));
            return value;
        endfunction

        static function int unsigned get_mem_depth();
            int unsigned value = 1024;
            void'(uvm_resource_db#(int unsigned)::read_by_name("ANY::*", "mem_depth", value, null));
            return value;
        endfunction

    endclass

`endif