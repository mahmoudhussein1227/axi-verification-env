`ifndef MH_AXI_MODEL_SV
    `define MH_AXI_MODEL_SV
    `uvm_analysis_imp_decl(_in_aw)
    `uvm_analysis_imp_decl(_in_w_model)
    `uvm_analysis_imp_decl(_in_ar)
    `uvm_analysis_imp_decl(_in_r_model)
    /*
     * A lightweight reference model: the UVM register map defines legal storage,
     * while axi_mem tracks bytes written by accepted transfers. Observed address
     * and data-channel transactions drive it; it predicts response status and
     * read data for the scoreboard rather than driving DUT pins.
     */
    class mh_axi_model#(int unsigned ADDR_WIDTH = 32 , int unsigned DATA_WIDTH = 32 ,  int unsigned ID_WIDTH = 4) extends uvm_component;
        local logic [DATA_WIDTH - 1 : 0] axi_mem[logic[ADDR_WIDTH - 1 : 0]];
        mh_axi_reg_block reg_block;
        uvm_tlm_fifo#(mh_axi_item_base_aw#(ADDR_WIDTH, ID_WIDTH)) aw_fifo;
        uvm_tlm_fifo#(mh_axi_item_base_ar) ar_fifo;
        mh_axi_item_mon_w pending_w_items[$];
        response_e pending_aw_response;
        response_e pending_ar_response;
        int unsigned write_beat_index;
        int unsigned read_beat_index;

        // port to recieve the aw tr
        uvm_analysis_imp_in_aw#(
            mh_axi_item_base_aw#(ADDR_WIDTH, ID_WIDTH),
            mh_axi_model#(ADDR_WIDTH, DATA_WIDTH, ID_WIDTH)
        ) port_in_aw;
        uvm_analysis_imp_in_w_model#(
            mh_axi_item_mon_w,
            mh_axi_model#(ADDR_WIDTH, DATA_WIDTH, ID_WIDTH)
        ) port_in_w_data;
        uvm_analysis_port#(response_e) expected_wr_resp_port;

        // port to receive the ar tr (read address channel)
        uvm_analysis_imp_in_ar#(
            mh_axi_item_base_ar,
            mh_axi_model#(ADDR_WIDTH, DATA_WIDTH, ID_WIDTH)
        ) port_in_ar;
        uvm_analysis_imp_in_r_model#(
            mh_axi_item_mon_r,
            mh_axi_model#(ADDR_WIDTH, DATA_WIDTH, ID_WIDTH)
        ) port_in_r_data;
        uvm_analysis_port#(response_e) expected_rd_resp_port;
        uvm_analysis_port#(mh_axi_item_mon_r) expected_rd_data_port;

        `uvm_component_param_utils(mh_axi_model#(ADDR_WIDTH , DATA_WIDTH , ID_WIDTH))

        function new(string name = "" , uvm_component parent = null);
            super.new(name , parent);
        endfunction

        virtual function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if(reg_block == null)begin
                reg_block = mh_axi_reg_block::type_id::create("reg_block", this);
                reg_block.build();
                reg_block.lock_model();
            end

            aw_fifo = new("aw_fifo", this, 1);
            ar_fifo = new("ar_fifo", this, 1);
            port_in_aw = new("port_in_aw", this);
            port_in_w_data = new("port_in_w_data", this);
            expected_wr_resp_port = new("expected_wr_resp_port", this);
            port_in_ar = new("port_in_ar", this);
            port_in_r_data = new("port_in_r_data", this);
            expected_rd_resp_port = new("expected_rd_resp_port", this);
            expected_rd_data_port = new("expected_rd_data_port", this);

        endfunction

        // get_exp_resp
        /*
            this function is used for generating the expected response for both wr and rd accesses
            1. if the st addr is outside the memory region -> err
            2. if the len will make any beat to occur at addr outside the mem region -> err
        */
        virtual function response_e get_exp_resp(
            logic [ADDR_WIDTH-1:0]  st_addr,
            logic [7:0]             tr_len,
            logic [2:0]             beat_size,
            mh_axi_burst_type_e     burst_type
        );
            // Check the start and burst extent against the mapped memory. WRAP has
            // separate span/alignment rules because its last beat can return to its base.
            uvm_mem mem;
            int unsigned mem_size;
            mem = reg_block.default_map.get_mem_by_offset(st_addr);
            if(mem == null)begin
                return AXI_ERR;
            end
            else begin
                logic[ADDR_WIDTH - 1 : 0] aligned_addr;
                mem_size = mem.get_size();
                case (burst_type)
                    INCR : begin
                        aligned_addr = ($floor(st_addr / (DATA_WIDTH/8))) * (DATA_WIDTH/8);
                        mem = reg_block.default_map.get_mem_by_offset(
                            aligned_addr + (tr_len * (2**beat_size)));
                        if(mem == null)begin
                            return AXI_ERR;
                        end
                    end
                    WRAP: begin
                        int unsigned beats;
                        int unsigned bytes_per_beat;
                        int unsigned wrap_span;
                        logic [ADDR_WIDTH-1:0] wrap_base;
                        longint unsigned wrap_end;
                        longint unsigned mem_bytes;

                        beats = int'(tr_len) + 1;
                        if (!(beats inside {2, 4, 8, 16})) begin
                            return AXI_ERR;
                        end

                        bytes_per_beat = 1 << beat_size;
                        wrap_span = beats * bytes_per_beat;
                        wrap_base = (st_addr / wrap_span) * wrap_span;
                        wrap_end = wrap_base;
                        wrap_end += wrap_span;
                        mem_bytes = mem_size * (DATA_WIDTH / 8);
                        if (wrap_end > mem_bytes) begin
                            return AXI_ERR;
                        end
                    end
                endcase
            end
            return AXI_OK;
        endfunction

        virtual function void write_in_aw(mh_axi_item_base_aw#(ADDR_WIDTH , ID_WIDTH) item);
            mh_axi_item_base_aw#(ADDR_WIDTH, ID_WIDTH) queued_aw;
            mh_axi_item_mon_w queued_w;

            if (!aw_fifo.try_put(item)) begin
                `uvm_error("MODEL", "Received an AW item while the previous write burst is still active")
                return;
            end

            // AW and W are independent channels, so queue AW and retain its prediction
            // until the associated final W beat closes the burst.
            pending_aw_response = get_exp_resp(
                item.st_addr, item.tr_len, item.beat_size, item.burst_type);
            expected_wr_resp_port.write(pending_aw_response);
            write_beat_index = 0;
            `uvm_info("MODEL", $sformatf(
                "AW accepted: expected B response=%0s", pending_aw_response.name()), UVM_LOW)

            while (pending_w_items.size() != 0) begin
                if (!aw_fifo.try_peek(queued_aw)) begin
                    return;
                end
                queued_w = pending_w_items.pop_front();
                process_write_beat(queued_aw, queued_w);
            end
        endfunction

        virtual function void write_in_w_model(mh_axi_item_mon_w item);
            mh_axi_item_base_aw#(ADDR_WIDTH, ID_WIDTH) queued_aw;

            if (!aw_fifo.try_peek(queued_aw)) begin
                // W can arrive before AW; defer it until an address supplies the context
                // needed to calculate byte addresses and validate the beat count.
                pending_w_items.push_back(item);
                return;
            end

            process_write_beat(queued_aw, item);
        endfunction

        virtual function void process_write_beat(
            mh_axi_item_base_aw#(ADDR_WIDTH, ID_WIDTH) aw_item,
            mh_axi_item_mon_w w_item
        );
            mh_axi_item_base_aw#(ADDR_WIDTH, ID_WIDTH) completed_aw;
            int unsigned expected_beats;

            if (pending_aw_response == AXI_OK) begin
                update_mem(aw_item, w_item, write_beat_index);
            end
            write_beat_index++;
            expected_beats = int'(aw_item.tr_len) + 1;

            if (write_beat_index > expected_beats && !w_item.wlast) begin
                `uvm_error("MODEL", $sformatf(
                    "Write burst exceeded AWLEN: expected %0d beats",
                    expected_beats))
            end

            if (w_item.wlast) begin
                if (write_beat_index != expected_beats) begin
                    `uvm_error("MODEL", $sformatf(
                        "AW length expects %0d W beats, but observed %0d",
                        expected_beats, write_beat_index))
                end
                if (!aw_fifo.try_get(completed_aw)) begin
                    `uvm_error("MODEL", "WLAST arrived but the AW FIFO was empty")
                end
                else if (completed_aw != aw_item) begin
                    `uvm_error("MODEL", "Popped AW transaction did not match the active write burst")
                end
                write_beat_index = 0;
            end
        endfunction

        virtual function logic [ADDR_WIDTH-1:0] get_beat_addr(
            logic [ADDR_WIDTH-1:0] start_addr,
            logic [7:0] tr_len,
            logic [2:0] beat_size,
            mh_axi_burst_type_e burst_type,
            int unsigned beat_index
        );
            // Derive each byte-beat address according to FIXED, INCR, or WRAP rules;
            // the first INCR beat preserves the potentially unaligned start address.
            int unsigned bytes_per_beat;
            int unsigned wrap_bytes;
            logic [ADDR_WIDTH-1:0] aligned_start;
            logic [ADDR_WIDTH-1:0] wrap_base;

            bytes_per_beat = 1 << beat_size;
            case (burst_type)
                FIXED: get_beat_addr = start_addr;
                INCR: begin
                    if (beat_index == 0) begin
                        get_beat_addr = start_addr;
                    end
                    else begin
                        aligned_start = (start_addr / bytes_per_beat) * bytes_per_beat;
                        get_beat_addr = aligned_start + (beat_index * bytes_per_beat);
                    end
                end
                WRAP: begin
                    wrap_bytes = bytes_per_beat * (int'(tr_len) + 1);
                    wrap_base = (start_addr / wrap_bytes) * wrap_bytes;
                    get_beat_addr = wrap_base +
                        ((start_addr - wrap_base + beat_index * bytes_per_beat) % wrap_bytes);
                end
                default: get_beat_addr = start_addr;
            endcase
        endfunction

        virtual function void update_mem(
            mh_axi_item_base_aw#(ADDR_WIDTH, ID_WIDTH) aw_item,
            mh_axi_item_mon_w w_item,
            int unsigned beat_index
        );
            // Map the beat to its containing bus word and apply only strobed lanes.
            // Unwritten words read as zero; the address-channel size determines the
            // number of captured data bytes expected for each beat.
            int unsigned bytes_per_beat;
            int unsigned bytes_per_word;
            logic [ADDR_WIDTH - 1 : 0] beat_addr;
            logic [ADDR_WIDTH - 1 : 0] word_addr;
            logic [7:0] byte_data;

            bytes_per_beat = 1 << aw_item.beat_size;
            bytes_per_word = DATA_WIDTH / 8;
            if (aw_item.burst_type == RESERVED) begin
                `uvm_error("MODEL", $sformatf(
                    "Cannot update memory for reserved burst type %0s",
                    aw_item.burst_type.name()))
                return;
            end
            beat_addr = get_beat_addr(
                aw_item.st_addr, aw_item.tr_len, aw_item.beat_size,
                aw_item.burst_type, beat_index);

            if (w_item.data.size() != bytes_per_beat) begin
                `uvm_error("MODEL", $sformatf(
                    "AW beat size expects %0d strobed W data bytes, but observed %0d",
                    bytes_per_beat, w_item.data.size()))
                return;
            end
            if ($countones(w_item.lanes) > w_item.data.size()) begin
                `uvm_error("MODEL", $sformatf(
                    "%0d asserted strobes exceed the %0d captured W data bytes",
                    $countones(w_item.lanes),
                    w_item.data.size()))
                return;
            end

            word_addr = (beat_addr / bytes_per_word) * bytes_per_word;
            if (!axi_mem.exists(word_addr)) begin
                axi_mem[word_addr] = '0;
            end
            for (int unsigned byte_lane = 0; byte_lane < bytes_per_word; byte_lane++) begin
                if (w_item.lanes[byte_lane]) begin
                    // The W driver zero-fills bus lanes beyond the captured active-size bytes.
                    byte_data = '0;
                    if (byte_lane < w_item.data.size()) begin
                        byte_data = w_item.data[byte_lane];
                    end
                    axi_mem[word_addr][(byte_lane * 8) +: 8] =
                        byte_data;
                end
            end
        endfunction

        virtual function void write_in_ar(mh_axi_item_base_ar item);
            if (!ar_fifo.try_put(item)) begin
                `uvm_error("MODEL", "Received an AR item while the previous read burst is still active")
                return;
            end

            pending_ar_response = get_exp_resp(
                item.st_addr, item.tr_len, item.beat_size, item.burst_type);
            read_beat_index = 0;
            `uvm_info("MODEL", $sformatf(
                "AR accepted: expected R response=%0s for %0d beat(s)",
                pending_ar_response.name(), int'(item.tr_len) + 1), UVM_LOW)
        endfunction

        virtual function void write_in_r_model(mh_axi_item_mon_r item);
            mh_axi_item_base_ar ar_item;
            mh_axi_item_base_ar completed_ar;
            mh_axi_item_mon_r expected_beat;
            logic [ADDR_WIDTH-1:0] start_addr;
            logic [ADDR_WIDTH-1:0] beat_addr;
            logic [ADDR_WIDTH-1:0] word_addr;
            logic [DATA_WIDTH-1:0] expected_word;
            int unsigned bytes_per_word;

            if (item.busy) begin
                // Back-pressured observations are not transfers and must not advance
                // the expected beat index or consume the queued AR request.
                return;
            end

            if (!ar_fifo.try_peek(ar_item)) begin
                `uvm_error("MODEL", $sformatf(
                    "Received R beat for ID %0d without a queued AR transaction",
                    item.tr_id))
                return;
            end
            if (item.tr_id != ar_item.tr_id) begin
                `uvm_error("MODEL", $sformatf(
                    "R ID %0d does not match active AR ID %0d",
                    item.tr_id, ar_item.tr_id))
            end

            bytes_per_word = DATA_WIDTH / 8;
            expected_word = '0;
            if (pending_ar_response == AXI_OK) begin
                start_addr = ar_item.st_addr;
                beat_addr = get_beat_addr(
                    start_addr, ar_item.tr_len, ar_item.beat_size,
                    ar_item.burst_type, read_beat_index);
                word_addr = (beat_addr / bytes_per_word) * bytes_per_word;
                if (axi_mem.exists(word_addr)) begin
                    expected_word = axi_mem[word_addr];
                end
            end

            expected_beat = mh_axi_item_mon_r::type_id::create(
                $sformatf("expected_rd_data_%0d", read_beat_index));
            expected_beat.tr_id = ar_item.tr_id;
            expected_beat.rd_resp = pending_ar_response;
            expected_beat.busy = 0;
            for (int unsigned byte_index = 0;
                 byte_index < bytes_per_word;
                 byte_index++) begin
                expected_beat.data.push_back(
                    expected_word[byte_index * 8 +: 8]);
            end

            expected_rd_resp_port.write(pending_ar_response);
            expected_rd_data_port.write(expected_beat);

            // The ARLEN count, rather than RLAST, delimits this monitor-level stream;
            // pop the address only after emitting the final expected beat.
            if (read_beat_index == int'(ar_item.tr_len)) begin
                // R monitor items do not carry RLAST, so infer the final beat from ARLEN.
                if (!ar_fifo.try_get(completed_ar)) begin
                    `uvm_error("MODEL", "Final R beat arrived but the AR FIFO was empty")
                end
                else if (completed_ar != ar_item) begin
                    `uvm_error("MODEL", "Popped AR transaction did not match the active read burst")
                end
                read_beat_index = 0;
            end
            else begin
                read_beat_index++;
            end
        endfunction

        virtual function void check_phase(uvm_phase phase);
            super.check_phase(phase);
            if (aw_fifo.used() != 0) begin
                `uvm_error("MODEL", $sformatf(
                    "End of test with %0d unfinished AW transaction(s)",
                    aw_fifo.used()))
            end
            if (ar_fifo.used() != 0) begin
                `uvm_error("MODEL", $sformatf(
                    "End of test with %0d unfinished AR transaction(s)",
                    ar_fifo.used()))
            end
            if (pending_w_items.size() != 0) begin
                `uvm_error("MODEL", $sformatf(
                    "End of test with %0d W beat(s) lacking an AW transaction",
                    pending_w_items.size()))
            end
        endfunction

    endclass

`endif