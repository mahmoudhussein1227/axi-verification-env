`ifndef MH_AXI_SEQUENCE_RD_DATA_SV
    `define MH_AXI_SEQUENCE_RD_DATA_SV

    /*
     * Directed read-data scenario: write a known two-beat pattern at one
     * address, then read the same range with a matching ID. The virtual
     * sequence serializes write completion before issuing the read.
     */
    class mh_axi_sequence_rd_data_aw extends uvm_sequence#(mh_axi_item_base_aw#(
        `MH_AXI_ADDR_WIDTH, `MH_AXI_ID_WIDTH
    ));
        `uvm_object_utils(mh_axi_sequence_rd_data_aw)

        function new(string name = "");
            super.new(name);
        endfunction

        virtual task body();
            mh_axi_item_base_aw#(`MH_AXI_ADDR_WIDTH, `MH_AXI_ID_WIDTH) item;
            item = mh_axi_item_base_aw#(`MH_AXI_ADDR_WIDTH, `MH_AXI_ID_WIDTH)::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                st_addr == 60;
                tr_id == 1;
                tr_len == 9;
                beat_size == 2;
                burst_type == INCR;
            }) begin
                `uvm_fatal("RD_DATA_TEST", "Failed to randomize the directed AW transaction")
            end
            finish_item(item);
        endtask
    endclass

    class mh_axi_sequence_rd_data_w #(int unsigned DATA_WIDTH = 32)
        extends mh_axi_sequence_base_w#(DATA_WIDTH);
        `uvm_object_param_utils(mh_axi_sequence_rd_data_w#(DATA_WIDTH))

        function new(string name = "");
            super.new(name);
        endfunction

        virtual task body();
            logic [7:0] tr_len;
            logic [2:0] beat_size;
            int unsigned bytes_per_beat;
            mh_axi_item_drv_w item;

            p_sequencer.get_tr_len(tr_len);
            p_sequencer.get_beat_size(beat_size);
            bytes_per_beat = 1 << beat_size;

            // Use a reproducible byte pattern and enable every bus lane so the
            // reference model and DUT receive the same unambiguous writes.
            for (int unsigned beat = 0; beat <= tr_len; beat++) begin
                item = mh_axi_item_drv_w::type_id::create("item");
                start_item(item);
                item.data.delete();
                for (int unsigned byte_index = 0;
                     byte_index < bytes_per_beat;
                     byte_index++) begin
                    item.data.push_back(8'hA0 + beat * bytes_per_beat + byte_index);
                end
                item.lanes = (1 << (DATA_WIDTH / 8)) - 1;
                item.wlast = (beat == tr_len);
                finish_item(item);
            end
        endtask
    endclass

    class mh_axi_sequence_rd_data_ar extends mh_axi_sequence_base_ar;
        `uvm_object_utils(mh_axi_sequence_rd_data_ar)

        function new(string name = "");
            super.new(name);
        endfunction

        virtual task body();
            mh_axi_item_base_ar item;
            item = mh_axi_item_base_ar::type_id::create("item");
            start_item(item);
            item.active_addr_width = p_sequencer.get_addr_width();
            item.active_id_width = p_sequencer.get_id_width();

            if(!item.randomize() with {
                st_addr == 60;
                tr_id == 1;
                tr_len == 9;
                beat_size == 2;
                burst_type == INCR;
            }) begin
                `uvm_fatal("RD_DATA_TEST", "Failed to randomize the directed AR transaction")
            end
            finish_item(item);
        endtask
    endclass

    class mh_axi_sequence_rd_data_r extends mh_axi_sequence_base_r;
        `uvm_object_utils(mh_axi_sequence_rd_data_r)

        function new(string name = "");
            super.new(name);
        endfunction

        virtual task body();
            int unsigned id;
            mh_axi_item_drv_r item;
            p_sequencer.pending_reads.get(id);
            `uvm_do_with(item, {
                //busy == 0;
                busy_pos < p_sequencer.get_tr_len_r();
                (busy_pos + busy_period) < p_sequencer.get_tr_len_r();
                //busy_period < 100;
            });
        endtask
    endclass

    class mh_axi_sequence_rd_data_vseq#(
        int unsigned ADDR_WIDTH = 32,
        int unsigned ID_WIDTH = 4,
        int unsigned DATA_WIDTH = 32
    ) extends uvm_sequence;
        typedef mh_axi_virtual_sequencer#(ADDR_WIDTH, ID_WIDTH, DATA_WIDTH) virtual_sequencer_t;
        int unsigned num_bursts;
        `uvm_declare_p_sequencer(virtual_sequencer_t)
        `uvm_object_param_utils(mh_axi_sequence_rd_data_vseq#(ADDR_WIDTH, ID_WIDTH, DATA_WIDTH))

        function new(string name = "");
            super.new(name);
            num_bursts = 1;
        endfunction

        virtual task body();
            mh_axi_sequence_rd_data_aw sequence_aw;
            mh_axi_sequence_rd_data_w#(DATA_WIDTH) sequence_w;
            mh_axi_sequence_base_b sequence_b;
            mh_axi_sequence_rd_data_ar sequence_ar;
            mh_axi_sequence_rd_data_r sequence_r;

            #100;
            for (int unsigned burst_index = 0; burst_index < num_bursts; burst_index++) begin
                // Complete the directed write and response before launching its
                // dependent read, so the returned data checks the newly written bytes.
                fork
                    begin
                        sequence_aw = mh_axi_sequence_rd_data_aw::type_id::create(
                            $sformatf("sequence_aw_%0d", burst_index));
                        sequence_aw.start(p_sequencer.aw_sequencer);
                        sequence_w = mh_axi_sequence_rd_data_w#(DATA_WIDTH)::type_id::create(
                            $sformatf("sequence_w_%0d", burst_index));
                        sequence_w.start(p_sequencer.w_sequencer);
                    end
                    begin
                        sequence_b = mh_axi_sequence_base_b::type_id::create(
                            $sformatf("sequence_b_%0d", burst_index));
                        sequence_b.start(p_sequencer.b_sequencer);
                    end
                join

                fork
                    
                    begin
                        #100;
                        sequence_ar = mh_axi_sequence_rd_data_ar::type_id::create(
                            $sformatf("sequence_ar_%0d", burst_index));
                        sequence_ar.start(p_sequencer.ar_sequencer);
                    end
                    begin
                        #120;
                        sequence_r = mh_axi_sequence_rd_data_r::type_id::create(
                            $sformatf("sequence_r_%0d", burst_index));
                        sequence_r.start(p_sequencer.r_sequencer);
                    end
                join
            end
        endtask
    endclass

`endif
