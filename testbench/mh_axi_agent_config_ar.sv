`ifndef MH_AXI_AGENT_CONFIG_AR_SV
    `define MH_AXI_AGENT_CONFIG_AR_SV
    /*
     * AR config carries the width-matched read-address virtual interface to
     * the agent's driver and monitor. The agent sets it during connect_phase;
     * start_of_simulation_phase checks that channel wiring is present.
     */
    class mh_axi_agent_config_ar#(int unsigned ADDR_WIDTH = 32 , int unsigned ID_WIDTH = 4 ) extends mh_axi_agent_config;
        typedef virtual mh_axi_ar_intf #(
            .ADDR_WIDTH(ADDR_WIDTH),
            .ID_WIDTH(ID_WIDTH)
        ) ar_vif_t;
        // vif handle
        ar_vif_t vif;
        `uvm_component_param_utils(mh_axi_agent_config_ar#(ADDR_WIDTH , ID_WIDTH))
        function new(string name = "" , uvm_component parent = null);
            super.new(name , parent);
            has_coverage = 1'b1;
            is_active = UVM_ACTIVE;
        endfunction

        virtual function ar_vif_t get_vif();
            return vif;
        endfunction

        virtual function void set_vif(ar_vif_t value);
            if(vif != null)begin
                `uvm_fatal("ALG_ISSUE" , "the ar vif can only be set once during the simulation")
            end
            vif = value;
        endfunction

         virtual function void start_of_simulation_phase(uvm_phase phase);
            super.start_of_simulation_phase(phase);
            if(vif == null)begin
                `uvm_fatal("ALG_ISSU" , "the vif of the ar channel can't be null upon the start of sim")
            end
            else begin
                `uvm_info("DEBUG" , "the vif of the ar channel is configured successfully" , UVM_LOW)
            end
        endfunction

    endclass
`endif