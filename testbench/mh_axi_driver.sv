`ifndef MH_AXI_DRIVER_SV
    `define MH_AXI_DRIVER_SV

    /*
     * Shared driver loop: run_phase repeatedly requests an item from the
     * sequencer, dispatches it to drive_transaction(), then calls item_done.
     * Channel drivers implement the task and perform their bus handshakes
     * through the virtual interface obtained from agent_config.
     */
    class mh_axi_driver#(type ITEM_TYPE = mh_axi_item_base) extends uvm_driver#(.REQ(ITEM_TYPE)) implements mh_axi_reset_handler;
        // drive_transactions process handle
        process process_drive_transactions;
        // agent_config hande
        mh_axi_agent_config agent_config;
        `uvm_component_param_utils(mh_axi_driver#(ITEM_TYPE))
        function new(string name = "" , uvm_component parent = null);
            super.new(name , parent);
        endfunction

        //drive transaction
        virtual task drive_transaction(ITEM_TYPE item);
            `uvm_fatal("ALG_ISSUE" , "the drive_transaction must be implemented")

        endtask
        //drive transactions
        virtual task drive_transactions();
            ITEM_TYPE item;
            fork
                begin
                    process_drive_transactions = process::self();
                    forever begin
                        seq_item_port.get_next_item(item);
                        drive_transaction(item);
                        seq_item_port.item_done();
                    end    
                end
            join
            
        endtask

        //run phase
        virtual task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                agent_config.wait_reset_end();
                drive_transactions();    
            end      
        endtask

        // init function
        virtual function void init_vif();
            `uvm_fatal("ALG_ISSUE" , "this function must be implemented by each ch driver class")
        endfunction

        virtual function void handle_reset(uvm_phase phase);
            if(process_drive_transactions != null)begin
                process_drive_transactions.kill();
                process_drive_transactions = null;
                init_vif();
            end

        endfunction

    endclass


`endif