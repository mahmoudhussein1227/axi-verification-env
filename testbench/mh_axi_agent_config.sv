`ifndef MH_AXI_AGENT_CONFIG_SV
    `define MH_AXI_AGENT_CONFIG_SV
    
    /*
     * Common per-agent policy: is_active determines whether build_phase
     * creates stimulus components, and has_coverage controls coverage
     * construction/connection. Channel configs extend this with a virtual
     * interface that agents provide during connect_phase.
     */
    class mh_axi_agent_config extends uvm_component;
        protected uvm_active_passive_enum is_active;
        protected bit has_coverage;
        typedef virtual mh_axi_gen_intf g_vif_t;
        g_vif_t vif_gen;

        `uvm_component_utils(mh_axi_agent_config)
        function new (string name = "" , uvm_component parent = null);
            super.new(name , parent);
            is_active = UVM_ACTIVE;
            has_coverage = 1'b1;
            uvm_resource_db#(g_vif_t)::read_by_type("ANY::*", vif_gen, this);
        endfunction

        virtual function uvm_active_passive_enum get_is_active();
            return is_active;
        endfunction

        virtual function void set_is_active(uvm_active_passive_enum value);
            is_active = value;
        endfunction

        virtual function bit get_has_coverage();
            return has_coverage;
        endfunction

        virtual function void set_has_coverage(bit value);
            has_coverage = value;
        endfunction

        virtual task wait_reset_start();
            if(vif_gen.aresetn != 1'b0)begin
                @(negedge vif_gen.aresetn);
            end
        endtask

        virtual task wait_reset_end();
           while(vif_gen.aresetn != 1'b1)begin
                @(posedge vif_gen.aclk);
            end
        endtask

    endclass


`endif