`ifndef MH_AXI_SCOREBOARD_SV
    `define MH_AXI_SCOREBOARD_SV

    `uvm_analysis_imp_decl(_expected_wr_resp_sb)
    `uvm_analysis_imp_decl(_observed_b_resp_sb)
    `uvm_analysis_imp_decl(_expected_rd_resp_sb)
    `uvm_analysis_imp_decl(_expected_rd_data_sb)
    `uvm_analysis_imp_decl(_observed_r_resp_sb)

    /*
     * Expected predictions and monitor observations may arrive at different
     * times, so each path is buffered and compared in arrival order when both
     * sides are available. End-of-test checks catch predictions or transfers
     * that never found a counterpart.
     */
    class mh_axi_scoreboard extends uvm_scoreboard;
        // Write response ports (existing)
        uvm_analysis_imp_expected_wr_resp_sb#(response_e, mh_axi_scoreboard) expected_wr_resp_imp;
        uvm_analysis_imp_observed_b_resp_sb#(mh_axi_item_mon_b, mh_axi_scoreboard) observed_b_resp_imp;

        // Read response ports (new)
        uvm_analysis_imp_expected_rd_resp_sb#(response_e, mh_axi_scoreboard) expected_rd_resp_imp;
        uvm_analysis_imp_expected_rd_data_sb#(mh_axi_item_mon_r, mh_axi_scoreboard) expected_rd_data_imp;
        uvm_analysis_imp_observed_r_resp_sb#(mh_axi_item_mon_r, mh_axi_scoreboard) observed_r_resp_imp;

        // Write response queues
        response_e expected_responses[$];
        response_e observed_responses[$];

        // Read response queues (per-beat)
        response_e expected_rd_responses[$];
        response_e observed_rd_responses[$];
        mh_axi_item_mon_r expected_rd_data[$];
        mh_axi_item_mon_r observed_rd_data[$];

        `uvm_component_utils(mh_axi_scoreboard)

        function new(string name = "", uvm_component parent = null);
            super.new(name, parent);
            expected_wr_resp_imp = new("expected_wr_resp_imp", this);
            observed_b_resp_imp = new("observed_b_resp_imp", this);
            expected_rd_resp_imp = new("expected_rd_resp_imp", this);
            expected_rd_data_imp = new("expected_rd_data_imp", this);
            observed_r_resp_imp  = new("observed_r_resp_imp", this);
        endfunction

        // ----------------------------------------------------------------
        // Write response callbacks (unchanged)
        // ----------------------------------------------------------------
        virtual function void write_expected_wr_resp_sb(response_e response);
            expected_responses.push_back(response);
        endfunction

        virtual function void write_observed_b_resp_sb(mh_axi_item_mon_b item);
            observed_responses.push_back(item.b_resp);
            compare_wr_responses();
        endfunction

        virtual function void compare_wr_responses();
            // Match one expected burst response to one observed B response.
            response_e expected;
            response_e observed;

            while (expected_responses.size() > 0 && observed_responses.size() > 0) begin
                expected = expected_responses.pop_front();
                observed = observed_responses.pop_front();
                if (expected != observed) begin
                    `uvm_error("SCOREBOARD", $sformatf(
                        "Write response mismatch: expected %0s, observed %0s",
                        expected.name(), observed.name()))
                end
                else begin
                    `uvm_info("SCOREBOARD", $sformatf(
                        "Write response matched: %0s", expected.name()), UVM_LOW)
                end
            end
        endfunction

        // ----------------------------------------------------------------
        // Read response callbacks (new)
        // ----------------------------------------------------------------
        virtual function void write_expected_rd_resp_sb(response_e response);
            expected_rd_responses.push_back(response);
            compare_rd_responses();
        endfunction

        virtual function void write_expected_rd_data_sb(mh_axi_item_mon_r item);
            expected_rd_data.push_back(item);
            compare_rd_data();
        endfunction

        virtual function void write_observed_r_resp_sb(mh_axi_item_mon_r item);
            observed_rd_data.push_back(item);
            compare_rd_data();

            // Ignore busy beats (rvalid=1 but rready=0) – they are back-pressure,
            // not a completed response/data transfer.
            if (item.busy) return;

            observed_rd_responses.push_back(item.rd_resp);
            compare_rd_responses();
        endfunction

        virtual function void compare_rd_data();
            // Read data is checked beat by beat; the ID check helps identify a
            // stream-ordering error independently of a payload mismatch.
            mh_axi_item_mon_r expected;
            mh_axi_item_mon_r observed;

            while (expected_rd_data.size() > 0 && observed_rd_data.size() > 0) begin
                expected = expected_rd_data.pop_front();
                observed = observed_rd_data.pop_front();
                if (expected.tr_id != observed.tr_id) begin
                    `uvm_error("SCOREBOARD", $sformatf(
                        "Read ID mismatch: expected %0d, observed %0d",
                        expected.tr_id, observed.tr_id))
                end
                if (expected.rlast != observed.rlast) begin
                    `uvm_error("SCOREBOARD", $sformatf(
                        "RLAST mismatch for ID %0d: expected %0b, observed %0b",
                        observed.tr_id, expected.rlast, observed.rlast))
                end
                if (!observed.busy) begin
                    if (expected.data != observed.data) begin
                        `uvm_error("SCOREBOARD", $sformatf(
                            "Read data mismatch for ID %0d: expected %p, observed %p",
                            observed.tr_id, expected.data, observed.data))
                    end
                    else begin
                        `uvm_info("SCOREBOARD", $sformatf(
                            "Read data matched for ID %0d: %p",
                            observed.tr_id, observed.data), UVM_LOW)
                    end
                end
            end
        endfunction

        virtual function void compare_rd_responses();
            // Responses are queued per completed R beat, matching the model's
            // per-beat prediction rather than comparing only at burst end.
            response_e expected;
            response_e observed;

            while (expected_rd_responses.size() > 0 && observed_rd_responses.size() > 0) begin
                expected = expected_rd_responses.pop_front();
                observed = observed_rd_responses.pop_front();
                if (expected != observed) begin
                    `uvm_error("SCOREBOARD", $sformatf(
                        "Read response mismatch: expected %0s, observed %0s",
                        expected.name(), observed.name()))
                end
                else begin
                    `uvm_info("SCOREBOARD", $sformatf(
                        "Read response matched: %0s", expected.name()), UVM_LOW)
                end
            end
        endfunction

        // ----------------------------------------------------------------
        // End-of-test drain check
        // ----------------------------------------------------------------
        virtual function void check_phase(uvm_phase phase);
            super.check_phase(phase);
            if (expected_responses.size() > 0 || observed_responses.size() > 0) begin
                `uvm_error("SCOREBOARD", $sformatf(
                    "Unmatched write responses: %0d expected, %0d observed",
                    expected_responses.size(), observed_responses.size()))
            end
            if (expected_rd_responses.size() > 0 || observed_rd_responses.size() > 0) begin
                `uvm_error("SCOREBOARD", $sformatf(
                    "Unmatched read responses: %0d expected, %0d observed",
                    expected_rd_responses.size(), observed_rd_responses.size()))
            end
            if (expected_rd_data.size() > 0 || observed_rd_data.size() > 0) begin
                `uvm_error("SCOREBOARD", $sformatf(
                    "Unmatched read data: %0d expected, %0d observed beat(s)",
                    expected_rd_data.size(), observed_rd_data.size()))
            end
        endfunction
    endclass

`endif
