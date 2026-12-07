`ifndef MH_AXI_COVERAGE_SV
    `define MH_AXI_COVERAGE_SV

    `uvm_analysis_imp_decl(_in) 
    /*
     * Common analysis subscriber for channel coverage. Concrete channel
     * classes define sampling rules; this base callback deliberately fails
     * if one is omitted so missing coverage wiring is visible immediately.
     */
    class mh_axi_coverage#(type ITEM_TYPE = mh_axi_item_base) extends uvm_component;
        uvm_analysis_imp_in#(ITEM_TYPE, mh_axi_coverage#(ITEM_TYPE)) port_in;
        mh_axi_agent_config agent_config;
        covergroup cover_reset with function sample(logic value);
            option.per_instance = 1;
            reset_cvp:coverpoint value {
                bins reset_on_idle = {1'b0};
                bins reset_on_going= {1'b1};
            }
        endgroup

        `uvm_component_param_utils( mh_axi_coverage#(ITEM_TYPE))
        function new(string name = "" , uvm_component parent = null);
            super.new(name , parent);
            port_in = new("port_in" , this);
            cover_reset = new();
        endfunction

        virtual function void write_in(ITEM_TYPE item);
            // must be implemented by each channel agent coverage component
            `uvm_fatal("ALG_ISSUE" , "write function of the converage comp. must be implemented by each agent coverage comp")
        endfunction



    endclass 

`endif