`ifndef MH_AXI_ENV_SV
    `define MH_AXI_ENV_SV

/*
 * The environment keeps AXI channels as independent agents. Its virtual
 * sequencer coordinates their traffic while the model predicts behavior
 * and the scoreboard checks the DUT's responses and returned data.
 */
    class mh_axi_env#(int unsigned ADDR_WIDTH = 32 ,  int unsigned ID_WIDTH = 4 , int unsigned DATA_WIDTH = 32) extends uvm_env;
        //mh_axi_agent agent;
        // aw channel agent
        mh_axi_agent_aw#(ADDR_WIDTH, ID_WIDTH) agent_aw;
        mh_axi_agent_w#(DATA_WIDTH) agent_w;
        mh_axi_agent_b#(ID_WIDTH) agent_b;
        mh_axi_agent_ar#(ADDR_WIDTH, ID_WIDTH) agent_ar;
        mh_axi_agent_r#(DATA_WIDTH , ID_WIDTH) agent_r;
        mh_axi_virtual_sequencer#(ADDR_WIDTH, ID_WIDTH, DATA_WIDTH) virtual_sequencer;
        mh_axi_model#(ADDR_WIDTH, DATA_WIDTH, ID_WIDTH) model;
        mh_axi_scoreboard scoreboard;
        `uvm_component_param_utils(mh_axi_env#(ADDR_WIDTH , ID_WIDTH, DATA_WIDTH))
        function new(string name = "" , uvm_component parent);
            super.new(name , parent);
        endfunction

        virtual function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            // build the agents
            agent_aw = mh_axi_agent_aw#(ADDR_WIDTH, ID_WIDTH)::type_id::create("agent_aw" , this);
            agent_w  = mh_axi_agent_w#(DATA_WIDTH)::type_id::create("agent_w" , this);
            agent_b  = mh_axi_agent_b#(ID_WIDTH)::type_id::create("agent_b" , this);
            agent_ar = mh_axi_agent_ar#(ADDR_WIDTH, ID_WIDTH)::type_id::create("agent_ar" , this);
            agent_r  = mh_axi_agent_r#(DATA_WIDTH , ID_WIDTH)::type_id::create("agent_r" , this);
            virtual_sequencer = mh_axi_virtual_sequencer#(ADDR_WIDTH, ID_WIDTH, DATA_WIDTH)::type_id::create(
                "virtual_sequencer", this);
            model    = mh_axi_model#(ADDR_WIDTH, DATA_WIDTH, ID_WIDTH)::type_id::create("model", this);
            scoreboard = mh_axi_scoreboard::type_id::create("scoreboard", this);
        endfunction

        virtual function void connect_phase(uvm_phase phase);
            mh_axi_monitor_w#(DATA_WIDTH) w_mon;
            mh_axi_monitor_aw#(ADDR_WIDTH, ID_WIDTH) aw_mon;
            mh_axi_monitor_ar#(ADDR_WIDTH , ID_WIDTH) ar_mon;
            super.connect_phase(phase);
            // Give virtual sequences access to every channel sequencer; failed casts mean a
            // component was configured with an incompatible channel implementation.
            if (!$cast(virtual_sequencer.aw_sequencer, agent_aw.sequencer)) begin
                `uvm_fatal("ENV", "AW-channel sequencer cast failed")
            end
            if (!$cast(virtual_sequencer.w_sequencer, agent_w.sequencer)) begin
                `uvm_fatal("ENV", "W-channel sequencer cast failed")
            end
            if (!$cast(virtual_sequencer.b_sequencer, agent_b.sequencer)) begin
                `uvm_fatal("ENV", "B-channel sequencer cast failed")
            end
            if (!$cast(virtual_sequencer.ar_sequencer, agent_ar.sequencer)) begin
                `uvm_fatal("ENV", "AR-channel sequencer cast failed")
            end
            if (!$cast(virtual_sequencer.r_sequencer, agent_r.sequencer)) begin
                `uvm_fatal("ENV", "R-channel sequencer cast failed")
            end
            if (!$cast(w_mon, agent_w.monitor)) begin
                `uvm_fatal("ENV", "W-channel monitor cast failed")
            end
            if (!$cast(aw_mon, agent_aw.monitor)) begin
                `uvm_fatal("ENV", "AW-channel monitor cast failed")
            end
            if (!$cast(ar_mon, agent_ar.monitor)) begin
                `uvm_fatal("ENV", "AR-channel monitor cast failed")
            end
            // connect the tr_len_port from the aw ch monitor to the tr_len_port of the w ch sequencer
            aw_mon.tr_len_port.connect(virtual_sequencer.w_sequencer.port_in_tr_len);
            // connect the beat_size_port from the aw ch monitor to the beat_size_port of the w ch sequencer
            aw_mon.beat_size_port.connect(virtual_sequencer.w_sequencer.port_in_beat_size);
            // connect the beat_size port from aw ch monitor to the w channel monitor
            aw_mon.beat_size_port.connect(w_mon.port_in_beat_size);
            ar_mon.port_out_id.connect(virtual_sequencer.r_sequencer.port_in_id);
            ar_mon.tr_len_port.connect(virtual_sequencer.r_sequencer.port_in_len);

            // --- Write path: model & scoreboard ---
            // Address/data observations update the reference memory and predict B; the
            // independent B monitor supplies the DUT response for comparison.
            agent_aw.monitor.output_port.connect(model.port_in_aw);
            agent_w.monitor.output_port.connect(model.port_in_w_data);
            model.expected_wr_resp_port.connect(scoreboard.expected_wr_resp_imp);
            agent_b.monitor.output_port.connect(scoreboard.observed_b_resp_imp);

            // --- Read path: model & scoreboard ---
            // AR starts a modeled burst. Each completed R beat is checked both against
            // predicted data and against the expected response status.
            // AR monitor -> model (compute expected read response per burst)
            agent_ar.monitor.output_port.connect(model.port_in_ar);
            // Model expected read response -> scoreboard
            model.expected_rd_resp_port.connect(scoreboard.expected_rd_resp_imp);
            model.expected_rd_data_port.connect(scoreboard.expected_rd_data_imp);
            agent_r.monitor.output_port.connect(model.port_in_r_data);
            agent_r.monitor.output_port.connect(scoreboard.observed_r_resp_imp);
        endfunction

    endclass

`endif