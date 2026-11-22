`ifndef MH_AXI_AGENT_CONFIG_R_SV
    `define MH_AXI_AGENT_CONFIG_R_SV

    /*
     * R config supplies the response-data virtual interface shared by the R
     * driver and monitor. The agent sets it during connect_phase, and
     * start_of_simulation_phase ensures it is available before traffic.
     */
    class mh_axi_agent_config_r#(int unsigned DATA_WIDTH = 32 , int unsigned ID_WIDTH = 4) extends mh_axi_agent_config;
        // vif handle 
        typedef virtual mh_axi_r_intf #(
            .DATA_WIDTH(DATA_WIDTH),
            .ID_WIDTH(ID_WIDTH)
        )r_vif_t;

        local r_vif_t vif;

        `uvm_component_param_utils(mh_axi_agent_config_r#(DATA_WIDTH , ID_WIDTH))
        function new(string name = "" , uvm_component parent);
            super.new(name , parent);
            has_coverage = 1;
        endfunction

        virtual function void set_vif(r_vif_t value);
            if (vif != null)begin
                `uvm_fatal("ALG_ISSUE" , "vif can't be more than on time during the sim")
            end
            vif = value;
        endfunction

        virtual function r_vif_t get_vif();
            return vif;
        endfunction

        virtual function void start_of_simulation_phase(uvm_phase phase);
            super.start_of_simulation_phase(phase);
            if(vif == null)begin
                `uvm_fatal("ALG_ISSU" , "the vif of the r channel can't be null upon the start of sim")
            end
            else begin
                `uvm_info("DEBUG" , "the vif of the r channel is configured successfully" , UVM_LOW)
            end
        endfunction
    endclass

`endif