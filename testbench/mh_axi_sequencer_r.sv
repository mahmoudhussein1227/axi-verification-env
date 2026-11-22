`ifndef MH_AXI_SEQUENCER_R_SV
    `define MH_AXI_SEQUENCER_R_SV
    `uvm_analysis_imp_decl(_in_id)
    `uvm_analysis_imp_decl(_in_len)
    /*
     * R sequencer queues accepted AR IDs from the AR monitor's analysis
     * connection and retains the corresponding read length for response
     * sequences. R-channel items then travel by the UVM sequencer/driver
     * handshake to control response-side READY behavior.
     */
    class mh_axi_sequencer_r#(int unsigned DATA_WIDTH = 32 , int unsigned ID_WIDTH = 4) extends mh_axi_sequencer_base#(mh_axi_item_drv_r);

        logic [7:0] tr_len;
        uvm_analysis_imp_in_id#(int unsigned , mh_axi_sequencer_r#(DATA_WIDTH , ID_WIDTH))port_in_id;
        uvm_analysis_imp_in_len#(logic[7:0] ,mh_axi_sequencer_r#(DATA_WIDTH , ID_WIDTH)) port_in_len;
        `uvm_component_param_utils(mh_axi_sequencer_r#(DATA_WIDTH , ID_WIDTH))
        function new(string name = "" , uvm_component parent = null);
            super.new(name , parent);
            pending_reads = new("pending_reads" , this , 1);
            port_in_id = new("port_in_id" , this);
            port_in_len = new("port_in_len" , this);
        endfunction

        virtual function void write_in_id(int unsigned id);
            if (!pending_reads.try_put(id)) begin
                `uvm_fatal("R_SEQUENCER", "Pending-read queue is full")
            end
        endfunction

        virtual function void write_in_len(logic[7:0] tr_len);
            this.tr_len = tr_len;
        endfunction

        virtual function logic[7:0] get_tr_len_r();
            return tr_len;
        endfunction


    endclass
`endif