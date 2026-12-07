`ifndef MH_AXI_SEQUENCE_SINGLE_BEAT_SV
    `define MH_AXI_SEQUENCE_SINGLE_BEAT_SV

    /*
     * Directed write address for the single-beat read/write test.
     * AXI LEN is beats-minus-one, so LEN=0 requests exactly one beat.
     */
    class mh_axi_sequence_single_beat_aw#(
        int unsigned ADDR_WIDTH = 32,
        int unsigned ID_WIDTH = 4
    ) extends mh_axi_sequence_base_aw#(ADDR_WIDTH, ID_WIDTH);
        `uvm_object_param_utils(mh_axi_sequence_single_beat_aw#(ADDR_WIDTH, ID_WIDTH))

        function new(string name = "");
            super.new(name);
        endfunction

        virtual task body();
            mh_axi_item_base_aw#(ADDR_WIDTH, ID_WIDTH) item;
            item = mh_axi_item_base_aw#(ADDR_WIDTH, ID_WIDTH)::type_id::create("item");
            start_item(item);
            item.st_addr = 'h100;
            item.tr_id = 3;
            item.tr_len = 0;
            item.beat_size = 2;
            item.burst_type = INCR;
            finish_item(item);
        endtask
    endclass

    /*
     * Send one full-word W beat with all byte lanes enabled. The W sequencer
     * receives the beat size from the AW monitor before this sequence starts.
     */
    class mh_axi_sequence_single_beat_w#(int unsigned DATA_WIDTH = 32)
        extends mh_axi_sequence_base_w#(DATA_WIDTH);
        `uvm_object_param_utils(mh_axi_sequence_single_beat_w#(DATA_WIDTH))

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
            if (tr_len != 0 || beat_size > $clog2(DATA_WIDTH / 8)) begin
                `uvm_fatal("SINGLE_BEAT", $sformatf(
                    "Expected AWLEN=0 and a supported beat size; got LEN=%0d SIZE=%0d",
                    tr_len, beat_size))
            end

            bytes_per_beat = 1 << beat_size;
            item = mh_axi_item_drv_w::type_id::create("item");
            start_item(item);
            item.data.delete();
            for (int unsigned byte_index = 0;
                 byte_index < bytes_per_beat;
                 byte_index++) begin
                item.data.push_back(8'hA0 + byte_index);
            end
            item.lanes = (1 << bytes_per_beat) - 1;
            item.wlast = 1;
            finish_item(item);
        endtask
    endclass

    /* Directed one-beat read at a separate address to avoid a read/write race. */
    class mh_axi_sequence_single_beat_ar extends mh_axi_sequence_base_ar;
        `uvm_object_utils(mh_axi_sequence_single_beat_ar)

        function new(string name = "");
            super.new(name);
        endfunction

        virtual task body();
            mh_axi_item_base_ar item;
            item = mh_axi_item_base_ar::type_id::create("item");
            start_item(item);
            item.active_addr_width = p_sequencer.get_addr_width();
            item.active_id_width = p_sequencer.get_id_width();
            item.tr_id = 3;
            item.st_addr = 'h200;
            item.tr_len = 0;
            item.beat_size = 2;
            item.burst_type = INCR;
            finish_item(item);
        endtask
    endclass

    /*
     * Keep RREADY asserted for the directed read. No randomization is used,
     * since the existing busy-position constraints require multi-beat reads.
     */
    class mh_axi_sequence_single_beat_r extends mh_axi_sequence_base_r;
        `uvm_object_utils(mh_axi_sequence_single_beat_r)

        function new(string name = "");
            super.new(name);
        endfunction

        virtual task body();
            int unsigned id;
            mh_axi_item_drv_r item;

            p_sequencer.pending_reads.get(id);
            if (id != 3) begin
                `uvm_fatal("SINGLE_BEAT", $sformatf(
                    "Expected ARID=3, but observed ARID=%0d", id))
            end

            item = mh_axi_item_drv_r::type_id::create("item");
            start_item(item);
            item.busy = 0;
            item.busy_period = 0;
            item.busy_pos = 0;
            finish_item(item);
        endtask
    endclass

`endif
