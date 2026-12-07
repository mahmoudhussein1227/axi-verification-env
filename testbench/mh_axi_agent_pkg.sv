`ifndef MH_AXI_AGENT_PKG_sV
    `define MH_AXI_AGENT_PKG_sV

    `include "uvm_macros.svh"

    /*
     * The channel agents share this package so sequence items, configurations,
     * sequencers, drivers, monitors, and coverage types are declared together.
     * The channel-specific includes build on the common types and base classes;
     * sequences at the end can then use the complete agent API.
     */
    package mh_axi_agent_pkg;
        import uvm_pkg::*;
        // types file
        `include "mh_axi_types.sv"

        // reset handler 
        `include "mh_axi_reset_handler.sv"

        // sequence_items
        `include "mh_axi_item_base.sv"

        `include "mh_axi_item_base_aw.sv"

        `include "mh_axi_item_base_w.sv"
        `include "mh_axi_item_drv_w.sv"
        `include "mh_axi_item_mon_w.sv"

        `include "mh_axi_item_base_b.sv"
        `include "mh_axi_item_drv_b.sv"
        `include "mh_axi_item_mon_b.sv"

        `include "mh_axi_item_base_ar.sv"

        `include "mh_axi_item_base_r.sv"
        `include "mh_axi_item_drv_r.sv"
        `include "mh_axi_item_mon_r.sv"

       
        // agent_config components
        `include "mh_axi_agent_config.sv"
        `include "mh_axi_agent_config_aw.sv"
        `include "mh_axi_agent_config_w.sv"
        `include "mh_axi_agent_config_b.sv"
        `include "mh_axi_agent_config_ar.sv"
        `include "mh_axi_agent_config_r.sv"
        // sequencers
        `include "mh_axi_sequencer_base.sv"
        `include "mh_axi_sequencer_aw.sv"
        `include "mh_axi_sequencer_w.sv"
        `include "mh_axi_sequencer_b.sv"
        `include "mh_axi_sequencer_ar.sv"
        `include "mh_axi_sequencer_r.sv"
        `include "mh_axi_virtual_sequencer.sv"
        // drivers
        `include "mh_axi_driver.sv"
        `include "mh_axi_driver_aw.sv"
        `include "mh_axi_driver_w.sv"
        `include "mh_axi_driver_b.sv"
        `include "mh_axi_driver_ar.sv"
        `include "mh_axi_driver_r.sv"
        // monitors
        `include "mh_axi_monitor.sv"
        `include "mh_axi_monitor_aw.sv"
        `include "mh_axi_monitor_w.sv"
        `include "mh_axi_monitor_b.sv"
        `include "mh_axi_monitor_ar.sv"
        `include "mh_axi_monitor_r.sv"
        // coverage components
        `include "mh_axi_coverage.sv"
        `include "mh_axi_coverage_aw.sv"
        `include "mh_axi_coverage_w.sv"
        `include "mh_axi_coverage_ar.sv"
        `include "mh_axi_coverage_r.sv"

        // generic agent
        `include "mh_axi_agent.sv"
        // 1. agent for the aw channel
        `include "mh_axi_agent_aw.sv"
        // 2. agent for the w channel
        `include "mh_axi_agent_w.sv"
        // 3. agent for the b channel
        `include "mh_axi_agent_b.sv"
        // 4. agent for the ar channel
        `include "mh_axi_agent_ar.sv"
        // 5. agent for the r channel
        `include "mh_axi_agent_r.sv"

        // sequences
        `include "mh_axi_sequence_base_aw.sv"
        `include "mh_axi_sequence_base_w.sv"
        `include "mh_axi_sequence_base_b.sv"
        `include "mh_axi_sequence_base_ar.sv"
        `include "mh_axi_sequence_base_r.sv"
        `include "mh_axi_sequence_base_vseq.sv"
        `include "mh_axi_sequence_rd_data.sv"
        `include "mh_axi_sequence_single_beat.sv"
        `include "mh_axi_sequence_wrap_aw.sv"
        `include "mh_axi_sequence_wrap_ar.sv"

        // error injection sequences
        `include "mh_axi_sequence_inject_err_aw.sv"
        `include "mh_axi_sequence_inject_err_ar.sv"

    endpackage

`endif